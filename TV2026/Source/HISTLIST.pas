unit HISTLIST;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}


{****************************************************************************
   History buffer structure:

    Byte Byte String          Byte Byte String
    +-------------------------+-------------------------+--...--+
    | 0 | Id | History string | 0 | Id | History string |       |
    +-------------------------+-------------------------+--...--+

 ***************************************************************************}

interface

uses Objects;

const
  IdHistListResource : shortString = 'histlist';

type
  THistoryResource = class;

  PHistoryResource = THistoryResource;

  THistoryResource = class(TVObject)
    constructor Init; reintroduce;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure Store(var S : TStream); override;
  end;

var
  HistoryBlock: Pointer;
  HistorySize : Word;
  HistoryUsed : Word;

procedure HistoryAdd(Id: Word; const Str: shortstring);
function HistoryCount(Id: Word): Word;
function HistoryStr(Id: Word; Index: Integer): shortstring;
function HistoryDelete(Id: Word; Index: Integer): Boolean;
procedure ClearHistory; overload;
procedure ClearHistory(Id : Word); overload;

procedure InitHistory;
procedure DoneHistory;

procedure StoreHistory(var S: TStream);
procedure LoadHistory(var S: TStream);

implementation

uses Memory, Drivers;

type
  PIdStr = ^TIdStr;
  TIdStr = packed record
    Id : Word;
    S  : shortString;
  end;

  THistoryBlock = class;

  PHistoryBlock = THistoryBlock;

  THistoryBlock = class(TVObject)
    Id  : Word;
    HStr: shortString;
    constructor Init(AId : Word; AHStr : shortString); reintroduce;
    constructor Load(var S : TSTream); override;
    destructor Done; override;
    procedure Store(var S : TSTream); override;
  end;

const
  RHistoryBlock: TStreamRec = (
    ObjType: 28;
    VmtLink: 0;
    Load: @THistoryBlock.Load;
    Store: @THistoryBlock.Store;
    Next: nil);

  RHistoryResource: TStreamRec = (
    ObjType: 29;
    VmtLink: 0;
    Load: @THistoryResource.Load;
    Store: @THistoryResource.Store;
    Next: nil);


var
  CurId    : Byte;
  CurString: Pointer; { Mutado de PString a Pointer para un manejo seguro de bytes crudos }
  HistoryList : PCollection;

{ THistoryResource }
constructor THistoryResource.Init;
begin
  inherited Init;
end;

constructor THistoryResource.Load(var S : TStream);
begin
  LoadHistory(S);
end;

destructor THistoryResource.Done;
begin
  inherited Done;
end;

procedure THistoryResource.Store(var S : TStream);
begin
  StoreHistory(S);
end;


{ THistoryBlock }
constructor THistoryBlock.Init(AId : Word; AHStr : shortString);
begin
  inherited Init;
  Id := AId;
  HStr := AHStr;
end;

constructor THistoryBlock.Load(var S : TSTream);
begin
  inherited Init;
  S.Read(Id, SizeOf(Word));
  HStr := S.ReadShortString;
end;

destructor THistoryBlock.Done;
begin
  inherited Done;
end;

procedure THistoryBlock.Store(var S : TSTream);
begin
  S.Write(Id, SizeOf(Word));
  S.WriteStr(HStr);
end;

//************

procedure AdvanceStringPointer;
var
  P: PByte;
  iP: PByte;
begin
  if CurString = nil then Exit;

  P := PByte(CurString);
  { Verificamos si llegamos al final del búfer usado }
  { (Aritmética lineal plana: distancia entre punteros en lugar de PtrRec) }
  if (NativeUInt(P) - NativeUInt(HistoryBlock)) >= HistoryUsed then
  begin
    CurString := nil;
    Exit;
  end;

  while (NativeUInt(P) - NativeUInt(HistoryBlock)) < HistoryUsed do
  begin
    { Estructura: P^[0] es el byte nulo divisor, P^[1] es el ID de la historia }
    { P^[2] es el inicio del ShortString (su byte de longitud) }
    iP := P;
    if iP^ = 0 then  //Pos = 0
    begin
      Inc(iP);
      if iP^ = CurId then //Pos = 1
      begin
        { CurString debe apuntar al inicio del ShortString real (donde está el byte de longitud) }
        Inc(iP);
        CurString := iP; //Pos = 2
        Exit;
      end;
    end;

    { Avanzamos el puntero saltando: 1 byte (#0) + 1 byte (Id) + 1 byte (Longitud) + Caracteres }
    //Inc(P, 2);          { Nos paramos en el byte de longitud del string }
    Inc(P, P^ + 1);    { Avanzamos el tamaño del string + su propio byte de longitud }
  end;

  CurString := nil;
end;

procedure DeleteString;
var
  SourcePtr, DestPtr: PByte;
  StringTotalSize: Integer;
  BytesToMove: Integer;
begin
  if CurString = nil then Exit;

  { CurString apunta al ShortString. El inicio del bloque real está 2 bytes atrás ([0]=#0, [1]=Id) }
  DestPtr := PByte(CurString) - 2;
  SourcePtr := PByte(CurString);

  { Tamaño total ocupado por el string en el búfer: longitud del texto + 1 byte de longitud }
  StringTotalSize := SourcePtr^ + 1;
  Inc(SourcePtr, StringTotalSize); { Avanzamos SourcePtr al inicio de la siguiente estructura }

  { Calculamos cuántos bytes quedan por delante en el búfer para realizar el desplazamiento }
  BytesToMove := HistoryUsed - (NativeUInt(SourcePtr) - NativeUInt(HistoryBlock));

  if BytesToMove > 0 then
  begin
    { Emulación segura y limpia del REP MOVSB en 32/64 bits }
    Move(SourcePtr^, DestPtr^, BytesToMove);
  end;

  { Ajustamos el contador global de bytes ocupados disminuyendo el bloque eliminado }
  Dec(HistoryUsed, (NativeUInt(SourcePtr) - NativeUInt(DestPtr)));
end;

procedure InsertString(Id: Byte; const Str: ShortString);
var
  RequiredSize: Word;
  StringLen: Byte;
  P : PByte;
  //EndPtr : PByte;
  ScanPtr: PByte;
begin
  StringLen := Length(Str);
  { Espacio total requerido por el nuevo registro: 1 byte(#0) + 1 byte(Id) + 1 byte(Longitud) + caracteres }
  RequiredSize := 1 + 1 + 1 + StringLen;

  { --- BUCLE DE VACIADO: Si no hay espacio, eliminamos del final --- }
  while (HistoryUsed + RequiredSize) > HistorySize do
  begin
    if HistoryUsed <= 1 then
    begin
      { Si el búfer se corrompió o está vacío pero el string es demasiado grande, }
      { simplemente reseteamos y salimos para evitar un bucle infinito. }
      HistoryUsed := 1;
      PByte(HistoryBlock)^ := 0;
      Break;
    end;

    { Buscamos hacia atrás el inicio de la última cadena (el byte #0 que la precede) }
    ScanPtr := PByte(HistoryBlock) + HistoryUsed - 1;

    { Retrocedemos hasta encontrar el separador #0 }
    while (NativeUInt(ScanPtr) > NativeUInt(HistoryBlock)) and (ScanPtr^ <> 0) do
      Dec(ScanPtr);

    { Ajustamos el tamaño usado truncando el búfer justo en ese separador }
    if NativeUInt(ScanPtr) > NativeUInt(HistoryBlock) then
    begin
      HistoryUsed := NativeUInt(ScanPtr) - NativeUInt(HistoryBlock);
    end
    else
    begin
      { Si llegamos al inicio absoluto, limpiamos el búfer por completo }
      HistoryUsed := 1;
      PByte(HistoryBlock)^ := 0;
      Break;
    end;
  end;

  { --- DESPLAZAMIENTO: Hacer espacio al inicio del búfer --- }
  if HistoryUsed > 1 then
  begin
    { Movemos todo el bloque actual hacia adelante el tamaño requerido }
    { Destino = HistoryBlock + RequiredSize, Origen = HistoryBlock, Cantidad = HistoryUsed }
    P := PByte(HistoryBlock);
    Move(P^, (P + RequiredSize)^, HistoryUsed);
  end;

  { --- ESCRITURA: Insertar el nuevo registro en la posición cero --- }
  P := PByte(HistoryBlock);

  P^ := 0;          { 1. Escribimos el byte separador #0 (Pos 0) }
  Inc(P);

  P^ := Id;         { 2. Escribimos el identificador de historial (Pos 1) }
  Inc(P);

  P^ := StringLen;  { 3. Escribimos el byte de longitud del ShortString (Pos 2) }
  Inc(P);

  if StringLen > 0 then
  begin
    { 4. Copiamos los caracteres de la cadena ShortString de forma directa }
    Move(Str[1], P^, StringLen);
  end;

  { Actualizamos el contador global sumando los bytes inyectados }
  Inc(HistoryUsed, RequiredSize);
end;

procedure StartId(Id: Byte);
begin
  CurId := Id;
  CurString := HistoryBlock;
end;

function HistoryCount(Id: Word): Word;
var
  Count: Word;
  bId  : Byte;
  I    : Integer;
  P    : PHistoryBlock;
begin
  if IsWin16 then
  begin
    bId := TWord(Id).WordLo;
    StartId(bId);
    Count := 0;
    AdvanceStringPointer;
    while CurString <> nil do
    begin
      Inc(Count);
      AdvanceStringPointer;
    end;
    Result := Count;
  end
  else begin
    Count := 0;
    for I:=0 to HistoryList.Count-1 do
    begin
      P := HistoryList.At(I);
      if P.Id = Id then
        Inc(Count);
    end;
    Result := Count;
  end;
end;

function FindFirstIdStr(Item : PHistoryBlock; DataTest : Pointer) : Boolean;
var
  Data : TIdStr;
begin
  Data := PIdStr(DataTest)^;
  Result := (Item.Id = Data.Id) and
            (DRIVERS.strUpper(Item.HStr) = DRIVERS.strUpper(Data.S));
end;

procedure HistoryAdd(Id: Word; const Str: ShortString);
var
  bId  : Byte;
  P    : PHistoryBlock;
  Data : TIdStr;
begin
  if Str = '' then Exit;
  if IsWin16 then
  begin
    bId := TWord(Id).WordLo;
    StartId(bId);

    { Eliminar duplicados existentes antes de insertar }
    AdvanceStringPointer;
    while CurString <> nil do
    begin
      { Moldeamos CurString (Pointer) de forma segura a PString para la comparación clásica }
      if Str = PString(CurString)^ then
        DeleteString;
      AdvanceStringPointer;
    end;

    InsertString(bId, Str);
  end
  else begin
    if HistoryList.Count > 0 then
    begin
      Data.Id := Id;
      Data.S  := Str;
      P := HistoryList.FirstThat(@FindFirstIdStr, @Data);
      if P <> nil then
        Exit;
    end;
    P := THistoryBlock.Init(Id, Str);
    HistoryList.Insert(P);
  end;
end;

function HistoryDelete(Id: Word; Index: Integer): Boolean;
var
  I    : Integer;
  Indx : Integer;
  P    : PHistoryBlock;
begin
  Result := False;
  if IsWin16 then Exit;
  Indx := 0;
  for I:=0 to HistoryList.Count-1 do
  begin
    P := HistoryList.At(I);
    if P.Id = Id then
    begin
      Result := Indx = Index;
      if Result then
      begin
        HistoryList.AtFree(I);;
        Break;
      end;
      Inc(Indx);
    end;
  end;
end;

function HistoryStr(Id: Word; Index: Integer): ShortString;
var
  I    : Integer;
  Indx : Integer;
  P    : PHistoryBlock;
  bId  : Byte;
begin
  if IsWin16 then
  begin
    bId := TWord(Id).WordLo;
    StartId(bId);
    for I := 0 to Index do
      AdvanceStringPointer;

    if CurString <> nil then
      Result := PString(CurString)^
    else
      Result := '';
  end
  else begin
    Indx := 0;
    Result := '';
    for I:=0 to HistoryList.Count-1 do
    begin
      P := HistoryList.At(I);
      if P.Id = Id then
      begin
        if Indx = Index then
        begin
          Result := P.HStr;
          Break;
        end;
        Inc(Indx);
      end;
    end;
  end;
end;

procedure ClearHistory;
begin
  if HistoryBlock <> nil then
  begin
    PAnsiChar(HistoryBlock)^ := #0;
    { En 32/64 bits, eliminamos PtrRec.Ofs. La distancia inicial usada tras limpiar es de 1 byte }
    HistoryUsed := 1;

    HistoryList.FreeAll;
  end;
end;

function FindFirstId(Item : PHistoryBlock; DataTest : Pointer) : Boolean;
begin
  Result := Item.Id = PWord(DataTest)^;
end;

procedure ClearHistory(Id : Word);
var
  Count : Word;
  Item  : PHistoryBlock;
begin
  if IsWin16 then Exit;
  Count := HistoryCount(Id);
  while Count > 0 do
  begin
    Item := HistoryList.FirstThat(@FindFirstId, @Id);
    if Item <> nil then
    begin
      HistoryList.Free(Item);
      Dec(Count);
    end
    else
      Break;
  end;
end;

procedure StoreHistory(var S: TStream);
begin
  if IsWin16 then
  begin
    S.Write(HistoryUsed, SizeOf(Word));
    if HistoryUsed > 0 then
      S.Write(HistoryBlock^, HistoryUsed);
  end
  else begin
    S.Put(HistoryList);
  end;
end;

procedure LoadHistory(var S: TStream);
var
  Size : Word;
  PList: PCollection;
begin
  if isWin16 then
  begin
    S.Read(Size, SizeOf(Word));
    HistorySize := Size;
    if HistorySize > 1024 then
      HistorySize := 1024; { Salvaguarda de consistencia estructural }

    S.Read(HistoryBlock^, Size);
    HistoryUsed := Size;
  end
  else begin
    PList := PCollection(S.Get);
    if (HistoryList <> nil) and (PList <> nil) then
      HistoryList.Done;
    if PLIst <> nil then
      HistoryList := PList;
  end;
end;

procedure InitHistory;
begin
  Memory.NewBuffer(Pointer(HistoryBlock), HistorySize);
  ClearHistory;
end;

procedure DoneHistory;
begin
  if HistoryBlock <> nil then
  begin
    Memory.DisposeBuffer(Pointer(HistoryBlock));
    HistoryBlock := nil;
  end;
end;

procedure InitHistList;
begin
  if HistoryList <> nil then
    HistoryList.Done;
  HistoryBlock:= nil;
  HistorySize := 1024;
  HistoryUsed := 0;
  HistoryList := nil;

  RHistoryBlock.VmtLink    := NativeInt(THistoryBlock);
  RHistoryResource.VmtLink := NativeInt(THistoryResource);
  RegisterType(RHistoryBlock);
  RegisterType(RHistoryResource);

  HistoryList := TCollection.Init(10, 5);
end;

procedure DoneHistList;
begin
  HistoryList.Done;
end;


initialization
  HistoryList := nil;
  InitHistList;

finalization
  DoneHistList;



end.
