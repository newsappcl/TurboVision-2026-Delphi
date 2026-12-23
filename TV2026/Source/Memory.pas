unit Memory;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses System.SysUtils, Objects;

type
  TRetMemSystemAvail = (rma_bytes, rma_kb, rma_mb, rma_gb);

  TCircularBuffer= class;

  PCircularBuffer = TCircularBuffer;

  { TCircularBuffer object }
  TCircularBuffer = class(TVObject)
  private
    FBuf     : Pointer;
    FSizeBuf : Integer;
    FBufIn   : Integer;
    FBufOut  : Integer;
    FTotByte : Integer;

    FBuffIO        : Pointer;
    FSizeBufIO     : Integer;
    FLastSizeBufIO : Integer;
    FLenBuff       : PDWord;
    FAutoInc       : Boolean;
    FBatchBuff     : Integer;
  public
    constructor Init(SizeBuf : Integer; const AAutoIncrement : Boolean = False); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function getBuffIO(Size : Integer) : Pointer;
    function addBuf(Buf : Pointer; Size : Integer) : Integer;
    function getBuf(Buf : Pointer; Size : Integer) : Integer;
    procedure ResetBuf;
    procedure Store(var S: TStream); override;
    property SizeBuffer : Integer read FSizeBuf;
    property BytesInBuffer : Integer read FTotByte;
    property PosBufferIn : Integer read FBufIn;
    property PosBufferOut : Integer read FBufOut;
    property Buffer : Pointer read FBuf;
    property BufferIO : Pointer read FBuffIO;
    property SizeBufIO : Integer read FSizeBufIO;
    property pLenBuff : PDWord read FLenBuff;
    property AutoInc : Boolean read FAutoInc write FAutoInc;
  end;


const
  { Rangos de seguridad clásicos expresados en bytes en lugar de párrafos DOS }
  LowMemSize: Cardinal = 4096; { Bloque de emergencia clásico de 4KB }
  MaxHeapSize: Cardinal = $7FFFFFFF; { Límite teórico plano en 32 bits (ajustable) }

var
  { Variables globales públicas requeridas estructuralmente por el núcleo de TV }
  LowMemBuf: Pointer = nil;
  HeapSize: Cardinal = 0;
  DosError : Integer = 0;

{ Procedimientos y funciones core del subgrupo de memoria original }
procedure InitMemory;
procedure DoneMemory;
procedure InitDosMem;
procedure DoneDosMem;
function LowMemory: Boolean;
procedure SetMemTop(MemTop: Pointer);

function BufferIsNil(P : Pointer) : Boolean;
procedure NewBuffer(var P: Pointer; Size: Integer;
                    const isGlobal : Boolean = False;
                    const MOVEABLE : Boolean = False);
procedure DisposeBuffer(var P: Pointer); overload;
function GetMemGlobalHandle(PGlobal : Pointer) : THandle;
function GetBufferSize(P: Pointer): Integer;
function SetBufferSize(var P: Pointer; Size: Integer): Boolean;
function FirstThatBuffer(AFuncFarAddr: Pointer; DataTest: Pointer): Pointer;



function MaxAvail : QWORD;
function MemAvail : QWORD; overload;
function MemAvail(const Ret : TRetMemSystemAvail) : QWORD; overload;

function CPUTime : DWORD;


function ProcedureToMethod(Self : TVObject; procAddr : pointer) : TMethod;
function MethodToProcedure(self       : TVObject;
                           methodAddr : pointer;
                           var MemAlloc : pointer) : pointer; overload;
function MethodToProcedure(method : TMethod; var MemAlloc : Pointer) : pointer; overload;



implementation

uses winapi.windows;

const
  RCircularBuffer: TStreamRec = (ObjType: 8; VmtLink: 0;
    // NativeInt(TypeOf(TCircularBuffer));
    Load: @TCircularBuffer.Load; Store: @TCircularBuffer.Store; Next: nil);

type
  PCntlMem = ^TCntlMem;
  TCntlMem = packed record
    gH   : HGlobal;
    Size : Integer;
    Buff : Pointer;
  end;

var
  ACntlMem : PCollection;
  SafetyBlock: Pointer = nil; { Búfer de respaldo real asignado en el Heap moderno }

//********************************
//**** CONTROL MEM ***************
//********************************

procedure CreateCntlMem;
begin
  ACntlMem := TCollection.Init(10, 5);
end;

procedure FreeCntlMem;
var
  P : PCntlMem;
begin
  while ACntlMem.Count > 0 do
  begin
    P := ACntlMem.At(0);
    if P <> nil then
    begin
      if (P^.Buff <> nil) then
      begin
        try
          if P^.gH = 0 then
          begin
            FreeMem(P^.Buff, P^.Size)
          end
          else begin
            GlobalUnLock(P^.gH);
            GlobalFree(P^.gH);
          end;
        except
          on E:Exception do
          begin

          end;
        end;
        P^.gH   := 0;
        P^.Buff := nil;
        P^.Size := 0;
      end;
      FreeMem(P, SizeOf(TCntlMem));
    end;
    ACntlMem.AtDelete(0);
  end;
  ACntlMem.Done;
end;

function IndexOfPointer(P: Pointer) : Integer; overload;
var
  I : Integer;
  pMem : PCntlMem;
begin
  Result := -1;
  if P = nil then Exit;

  for I:=0 to ACntlMem.Count-1 do
  begin
    pMem := ACntlMem.At(I);
    if pMem^.Buff = P then
    begin
      Result := I;
      Break;
    end;
  end;
end;

function IndexOfPointer(P: Pointer; var Indx : Integer) : PCntlMem; overload;
var
  I : Integer;
  pMem : PCntlMem;
begin
  Result := nil;
  Indx := -1;
  if P = nil then Exit;

  for I:=0 to ACntlMem.Count-1 do
  begin
    pMem := ACntlMem.At(I);
    if pMem^.Buff = P then
    begin
      Result := pMem;
      Indx :=I;
      Break;
    end;
  end;
end;

function BufferIsNil(P : Pointer) : Boolean;
begin
  Result := IndexOfPointer(P) = -1;
end;

procedure NewBuffer(var P: Pointer; Size: Integer;
                    const isGlobal : Boolean = False;
                    const MOVEABLE : Boolean = False);
var
  pMem : PCntlMem;
begin
  if Size < 1 then
    P := nil
  else begin
    GetMem(pMem, SizeOf(TCntlMem));
    pMem^.Size := Size;
    if not isGlobal then
    begin
      pMem^.gH:= 0;
      GetMem(P, Size);
    end
    else begin
      if not MOVEABLE then
        pMem^.gH := GlobalAlloc(GPTR, Size)  //Combina GMEM_FIXED y GMEM_ZEROINIT.
      else
        pMem^.gH := GlobalAlloc(GHND, Size); //GHND=Combina GMEM_MOVEABLE y GMEM_ZEROINIT.
      P := GlobalLock(pMem^.gH);
    end;
    pMem^.Buff := P;
    FillChar(pMem^.Buff^, pMem^.Size, 0);
    ACntlMem.Insert(pMem);
  end;
end;

procedure DisposeBuffer(var P: Pointer);
var
  Indx : Integer;
  pMem : PCntlMem;
begin
  if P <> nil then
  begin
    pMem := IndexOfPointer(P, Indx);
    if Indx > -1 then
    begin
      if pMem^.Size > 0 then
      begin
        if pMem^.gH = 0 then
        begin
          try
            FreeMem(pMem^.Buff, pMem^.Size);
          except
            on E:Exception do
            begin
              pMem^.Size := 0;
            end;
          end;
        end
        else begin
          GlobalUnLock(pMem^.gH);
          GlobalFree(pMem^.gH);
        end;
        pMem^.Buff := nil;
        pMem^.gH   := 0;
        pMem^.Size := 0;
      end;
      FreeMem(pMem, SizeOf(TCntlMem));
      ACntlMem.AtDelete(Indx);
      ACntlMem.Pack;
    end;
    P := nil;
  end;
end;

function GetMemGlobalHandle(PGlobal : Pointer) : THandle;
var
  Indx : Integer;
  pMem : PCntlMem;
begin
  Result := 0;
  if PGlobal <> nil then
  begin
    pMem := IndexOfPointer(PGlobal, Indx);
    if Indx > -1 then
    begin
      if (pMem^.Size > 0) and (pMem^.gH <> 0) then
        Result := pMem^.gH;
    end;
  end;
end;

procedure DisposeBuffer(const Indx : Integer); overload;
var
  pMem : PCntlMem;
begin
  if (Indx > -1) and (Indx < ACntlMem.Count) then
  begin
    pMem := ACntlMem.At(Indx);
    if pMem^.Size > 0 then
    begin
      if pMem^.gH = 0 then
      begin
        try
          FreeMem(pMem^.Buff, pMem^.Size)
        except
          on E:Exception do
          begin
            pMem^.Size := 0;
          end;
        end;
      end
      else begin
        GlobalUnLock(pMem^.gH);
        GlobalFree(pMem^.gH);
      end;
      pMem^.gH   := 0;
      pMem^.Buff := nil;
      pMem^.Size := 0;
    end;
    FreeMem(pMem, SizeOf(TCntlMem));
    ACntlMem.AtDelete(Indx);
    ACntlMem.Pack;
  end;
end;

function GetBufferSize(P: Pointer): Integer;
var
  Indx : Integer;
  pMem : PCntlMem;
begin
  Result := 0;
  if P <> nil then
  begin
    pMem := IndexOfPointer(P, Indx);
    if Indx > -1 then
    begin
      Result := pMem^.Size;
    end;
  end;
end;

function SetBufferSize(var P: Pointer; Size: Integer): Boolean;
var
  NewPtr: Pointer;
  Indx : Integer;
  pMem : PCntlMem;
  NewgH: HGLOBAL;
  oldSize: Integer;
  PClean : PByte;
  //SizeMove : Integer;
begin
  Result := False;
  if Size < 1 then
  begin
    if P <> nil then
      DisposeBuffer(P);
    Result := True;
    Exit;
  end;

  if P = nil then
  begin
    NewBuffer(P, Size);
    Result := (P <> nil);
    Exit;
  end;

  pMem := IndexOfPointer(P, Indx);
  if Indx > -1 then
  begin
    NewPtr := pMem^.Buff;
    try
      if pMem^.gH = 0 then
      begin
        oldSize := pMem^.Size;
        ReallocMem(NewPtr, Size);
        pMem^.Buff := NewPtr;
        pMem^.Size := Size;
        P := NewPtr; { Actualiza la referencia externa de la clase }
        if Size > oldSize then
        begin
          PClean := PByte(NewPtr);
          Inc(PClean, oldSize);
          FillChar(PClean^, Size - OldSize, 0);
        end;
        Result := True;
      end
      else begin
        GlobalUnLock(pMem^.gH);
        NewgH:= winapi.windows.GlobalReAlloc(pMem^.gH, Size, GMEM_ZEROINIT);
        Result := NewgH <> 0;
        if Result then
          pMem^.gH := NewgH;
        pMem^.Buff := GlobalLock(pMem^.gH);
      end;
    except
      Result := False;
    end;
  end;
end;

function FirstThatBuffer(AFuncFarAddr: Pointer; DataTest: Pointer): Pointer;
var
  I : Integer;
  pMem : PCntlMem;
  FuncFar: TFuncFarTest;
begin
  Result := nil;
  if (AFuncFarAddr = nil) then Exit;

  FuncFar:= TFuncFarTest(AFuncFarAddr);
  for I:=0 to ACntlMem.Count-1 do
  begin
    pMem := ACntlMem.At(I);

    if FuncFar(pMem^.Buff, DataTest) then
    begin
      Result := pMem^.Buff;
      Break;
    end;
  end;
end;

//******************* OBJECT PASCAL MEMORY
//****************************************

procedure InitMemory;
begin
  { En lugar de interrumpir el DOS, reservamos un bloque de control en el Heap de Delphi }
  if SafetyBlock = nil then
  begin
    Memory.NewBuffer(SafetyBlock, LowMemSize);
    LowMemBuf := SafetyBlock;
  end;
  HeapSize := MaxHeapSize;
end;

procedure DoneMemory;
begin
  { Liberación limpia y segura de la memoria asignada }
  if SafetyBlock <> nil then
  begin
    Memory.DisposeBuffer(SafetyBlock);
    SafetyBlock := nil;
    LowMemBuf := nil;
  end;
end;

procedure InitDosMem;
begin
  { En Windows, la memoria de DOS convencional no existe. }
  { Dejamos el método operativo como puente de compatibilidad estructural. }
end;

procedure DoneDosMem;
begin
  { Mismo criterio que InitDosMem }
end;

function LowMemory: Boolean;
begin
  { El sistema operativo moderno maneja memoria virtual paginada en disco. }
  { A menos que el Heap de Delphi colapse, siempre reportaremos que hay espacio suficiente. }
  Result := False;
end;

procedure SetMemTop(MemTop: Pointer);
begin
  { En modo protegido de 16 bits, esto alteraba el límite superior del Heap segmentado. }
  { En arquitecturas planas de 32/64 bits, modificar el tope de memoria de forma directa }
  { causaría una violación de acceso inmediata por parte del S.O. Queda como un stub inofensivo. }
end;

//retorna la memorua disponibles en bytes
function MemAvail : QWORD; overload;
var
  M : winapi.windows._MEMORYSTATUSEX;
begin
  FillChar(M, sizeof(winapi.windows._MEMORYSTATUSEX), 0);
  M.dwLength := sizeof(winapi.windows._MEMORYSTATUSEX);
  if winapi.windows.GlobalMemoryStatusEx(M) then
  begin
    Result := M.ullAvailPhys;
  end
  else
    Result := QWORD(-1);
end;

//retorna la memorua disponibles según la unidad ingresada
function MemAvail(const Ret : TRetMemSystemAvail) : QWORD;
begin
  Result := MemAvail;
  if Result <> QWORD(-1) then
  begin
    case ret of
      rma_kb:
        begin
          Result := Result div 1024;
        end;
      rma_mb:
        begin
          Result := (Result div 1024) div 1024;
        end;
     rma_gb:
       begin
         Result := ((Result div 1024) div 1024) div 1024;
       end;
    end;
  end;
end;

//Por compatibilidad se considerará MemAvail div 10
function MaxAvail : QWORD;
begin
  //Result := (64 * 1024) - 1;
  Result := MemAvail div 10;
end;


function CPUTime : DWORD;
begin
  Result := GetTickCount;
end;

{ ******************************************************* }
{ TCircular Buffer Implementation }
{ ******************************************************* }

constructor TCircularBuffer.Init(SizeBuf : Integer;
                                 const AAutoIncrement : Boolean = False);
begin
  inherited Init;
  if (SizeBuf > MAX_SIZE_QUEUE) or (SizeBuf <= 0) then
    SizeBuf := MAX_SIZE_QUEUE;
  FSizeBuf   := SizeBuf;
  FBatchBuff := SizeBuf;
  FBufIn   := 0;
  FBufOut  := 0;
  FTotByte := 0;
  FBuffIO  := nil;
  FBuf     := nil;
  FSizeBufIO := 0;
  FAutoInc := AAutoIncrement;
  FLastSizeBufIO := MAX_SIZE_QUEUE;

  if FSizeBuf > 0 then
    Memory.NewBuffer(FBuf, FSizeBuf);

  Memory.NewBuffer(Pointer(FLenBuff), SizeOf(DWord));
end;

constructor TCircularBuffer.Load(var S : TStream);
var
  aFlag : Boolean;
begin
  inherited Load(S);
  S.Read(Self.FSizeBuf, SizeOf(Integer));
  S.Read(Self.FBufIn, SizeOf(Integer));
  S.Read(Self.FBufOut, SizeOf(Integer));
  S.Read(Self.FTotByte, SizeOf(Integer));
  S.Read(Self.FSizeBufIO, SizeOf(Integer));
  S.Read(Self.FLastSizeBufIO, SizeOf(Integer));

  S.Read(aFlag, SizeOf(Boolean));
  if aFlag then
  begin
    Memory.NewBuffer(Pointer(FLenBuff), SizeOf(DWord));
    S.Read(Self.FLenBuff^, SizeOf(DWord));
  end;

  if FSizeBuf > 0 then
  begin
    Memory.NewBuffer(FBuf, FSizeBuf);
    S.Read(Self.FBuf^, FSizeBuf);
  end;
  if FLastSizeBufIO > 0 then
  begin
    Memory.NewBuffer(FBuffIO, FLastSizeBufIO);
    S.Read(Self.FBuffIO^, FSizeBufIO);
  end;
  S.Read(FAutoInc, SizeOf(Boolean));
  S.Read(FBatchBuff, SizeOf(Integer));
end;

destructor TCircularBuffer.Done;
begin
   if FBuf <> nil then
     Memory.DisposeBuffer(FBuf);
   if FBuffIO <> nil then
     Memory.DisposeBuffer(FBuffIO);
   if FLenBuff <> nil then
     Memory.DisposeBuffer(Pointer(FLenBuff));

  ResetBuf;
  FBuf     := nil;
  FBuffIO  := nil;
  FLenBuff := nil;
  inherited Done;
end;

function TCircularBuffer.getBuffIO(Size : Integer) : Pointer;
begin
  if Size > FLastSizeBufIO then
  begin
    FLastSizeBufIO := Size;
    if FBuffIO <> nil then
      Memory.SetBufferSize(FBuffIO, FLastSizeBufIO)
    else
      Memory.NewBuffer(FBuffIO, FLastSizeBufIO);
  end;
  if Size > 0 then
    FSizeBufIO := Size;
  Result := FBuffIO;
end;

function TCircularBuffer.addBuf(Buf : Pointer; Size : Integer) : Integer;
var
  P1, P2 : PByte;
  I      : Integer;
begin
  Result := 0;
  if ((FTotByte + Size) > FSizeBuf) and (Self.FAutoInc)  then
  begin
    if FSizeBuf < MAX_SIZE_QUEUE then
    begin
      Inc(FSizeBuf, FBatchBuff);
      if FSizeBuf > MAX_SIZE_QUEUE then
        FSizeBuf := MAX_SIZE_QUEUE;
       Memory.SetBufferSize(FBuf, FSizeBuf);
    end;
  end;

  if FTotByte < FSizeBuf then
  begin
    if (Buf <> nil) and (FBuf <> nil) and (Size > 0) then
    begin
      P1 := FBuf;
      Inc(P1, FBufIn);
      P2 := Buf;
      for I:=0 to Size-1 do
      begin
        P1^ := P2^;

        Inc(FBufIn, 1);
        if FBufIn < FSizeBuf then
          Inc(P1, 1)
        else begin
          P1 := FBuf;
          FBufIn := 0;
        end;

        Inc(P2, 1);
        Inc(FTotByte, 1);

        Inc(Result, 1);
        if FTotByte = FSizeBuf then
          Break;
      end;
    end
    else begin
      Result := objects.stInitError;
    end;
  end
  else
    Result := objects.stMemory;
end;

function TCircularBuffer.getBuf(Buf : Pointer; Size : Integer) : Integer;
var
  P1, P2 : PByte;
  I      : Integer;
begin
  Result := 0;
  if FTotByte > 0 then
  begin
    if  (Buf <> nil) and (FBuf <> nil) and (Size > 0) then
    begin
      P1 := FBuf;
      Inc(P1, FBufOut);
      P2 := Buf;
      for I:=0 to Size-1 do
      begin
        P2^ := P1^;
        Inc(FBufOut, 1);
        if FBufOut < FSizeBuf then
          Inc(P1, 1)
        else begin
          FBufOut := 0;
          P1 := FBuf;
        end;

        Inc(P2, 1);
        Dec(FTotByte, 1);

        Inc(Result, 1);
        if FTotByte = 0 then
          Break;
      end;
    end
    else begin
      Result := objects.stInitError;
    end;
  end;
end;

procedure TCircularBuffer.ResetBuf;
begin
  FBufIn   := 0;
  FBufOut  := 0;
  FTotByte := 0;
  FSizeBufIO := 0;
  if (FSizeBuf > 0) and (FBuf <> nil) then
    FillChar(FBuf^, FSizeBuf, 0);
end;

procedure TCircularBuffer.Store(var S : TStream);
var
  aFlag : Boolean;
begin
  inherited Store(S);
  S.Write(Self.FSizeBuf, SizeOf(Integer));
  S.Write(Self.FBufIn, SizeOf(Integer));
  S.Write(Self.FBufOut, SizeOf(Integer));
  S.Write(Self.FTotByte, SizeOf(Integer));
  S.Write(Self.FSizeBufIO, SizeOf(Integer));
  S.Write(Self.FLastSizeBufIO, SizeOf(Integer));

  aFlag := Self.FLenBuff <> nil;
  S.Write(aFlag, SizeOf(Boolean));
  if aFlag then
    S.Write(Self.FLenBuff^, SizeOf(DWord));
  if FSizeBuf > 0 then
    S.Write(Self.FBuf^, FSizeBuf);
  if FLastSizeBufIO > 0 then
    S.Write(Self.FBuffIO^, FLastSizeBufIO);
  S.Write(FAutoInc, SizeOf(Boolean));
  S.Write(FBatchBuff, SizeOf(Integer));
end;

function ProcedureToMethod(Self : TVObject; procAddr : pointer) : TMethod;
begin
  result.Data := self;
  result.Code := procAddr;
end;


// converts a method to a procedure/function
// CAUTION: this works only for stdcall methods!!
// you should free the procedure pointer (FreeMem), when you don't need it anymore

function MethodToProcedure(self       : TVObject;
                           methodAddr : pointer;
                           var MemAlloc : pointer) : pointer; overload;

{$IFDEF WIN64}
type
  {$A1}
  TMethodToProc64 = packed record
    SubRSP: array[0..3] of Byte;      // 48 83 EC 28    -> sub rsp, 40
    MovStackTmp: array[0..4] of Byte; // 4C 89 4C 24 20 -> mov [rsp+32], r9
    MovR9R8: array[0..2] of Byte;     // 4D 89 C1       -> mov r9, r8
    MovR8RDX: array[0..2] of Byte;    // 4C 89 D0       -> mov r8, rdx
    MovRDXRCX: array[0..2] of Byte;   // 48 89 CA       -> mov rdx, rcx
    MovRCX: array[0..1] of Byte;      // 48 B9          -> mov rcx, <Self>
    SelfPtr: Pointer;
    MovRAXTmp: array[0..4] of Byte;   // 48 8B 44 24 20 -> mov rax, [rsp+32]
    MovStackDelphi: array[0..4] of Byte;// 48 89 44 24 28 -> mov [rsp+40], rax
    MovRAXCode: array[0..1] of Byte;  // 48 B8          -> mov rax, <Code>
    CodePtr: Pointer;
    CallRAX: array[0..1] of Byte;    // FF D0          -> call rax
    AddRSP: array[0..3] of Byte;      // 48 83 C4 28    -> add rsp, 40
    RetInstr: Byte;                   // C3             -> ret
  end;
  {$A+}
var
  mtp : ^TMethodToProc64 absolute result;

{$ELSE}
  type
    TMethodToProc = packed record
      popEax   : byte;                  // $58      pop EAX
      pushSelf : record                 //          push self
                   opcode  : byte;      // $B8
                   self    : pointer;   // self
                 end;
      pushEax  : byte;                  // $50      push EAX
      jump     : record                 //          jmp [target]
                   opcode  : byte;      // $FF
                   modRm   : byte;      // $25
                   pTarget : ^pointer;  // @target
                   target  : pointer;   //          @MethodAddr
                 end;
    end;
  var
    mtp : ^TMethodToProc absolute result;
{$ENDIF}
begin
  {$IFDEF WIN64}
    mtp := VirtualAlloc(nil, SizeOf(TMethodToProc64), MEM_COMMIT or MEM_RESERVE, PAGE_EXECUTE_READWRITE);

    if mtp <> nil then
    begin
      // 48 83 EC 28    -> sub rsp, 40
      mtp^.SubRSP[0] := $48;
      mtp^.SubRSP[1] := $83;
      mtp^.SubRSP[2] := $EC;
      mtp^.SubRSP[3] := $28;
      // 4C 89 4C 24 20 -> mov [rsp+32], r9
      mtp^.MovStackTmp[0] := $4C;
      mtp^.MovStackTmp[1] := $89;
      mtp^.MovStackTmp[2] := $4C;
      mtp^.MovStackTmp[3] := $24;
      mtp^.MovStackTmp[4] := $20;

      // 4D 89 C1       -> mov r9, r8
      mtp^.MovR9R8[0] := $4D;
      mtp^.MovR9R8[1] := $89;
      mtp^.MovR9R8[2] := $C1;

      // 49 89 D0       -> mov r8, rdx
      mtp^.MovR8RDX[0] := $49;
      mtp^.MovR8RDX[1] := $89;
      mtp^.MovR8RDX[2] := $D0;

      // 48 89 CA       -> mov rdx, rcx
      mtp^.MovRDXRCX[0] := $48;
      mtp^.MovRDXRCX[1] := $89;
      mtp^.MovRDXRCX[2] := $CA;

      // 48 B9          -> mov rcx, <Self>
      mtp^.MovRCX[0] := $48;
      mtp^.MovRCX[1] := $B9;
      mtp^.SelfPtr := Self;

      // 48 8B 44 24 20 -> mov rax, [rsp+32]
      mtp^.MovRAXTmp[0] := $48;
      mtp^.MovRAXTmp[1] := $8B;
      mtp^.MovRAXTmp[2] := $44;
      mtp^.MovRAXTmp[3] := $24;
      mtp^.MovRAXTmp[4] := $20;

      // 48 89 44 24 28 -> mov [rsp+40], rax
      mtp^.MovStackDelphi[0] := $48;
      mtp^.MovStackDelphi[1] := $89;
      mtp^.MovStackDelphi[2] := $44;
      mtp^.MovStackDelphi[3] := $24;
      mtp^.MovStackDelphi[4] := $28;

      // 48 B8          -> mov rax, <Code>
      mtp^.MovRAXCode[0] := $48;
      mtp^.MovRAXCode[1] := $B8;
      mtp^.CodePtr := methodAddr;

      // FF D0          -> call rax
      mtp^.CallRAX[0] := $FF;
      mtp^.CallRAX[1] := $D0;

      // 48 83 C4 28    -> add rsp, 40
      mtp^.AddRSP[0] := $48;
      mtp^.AddRSP[1] := $83;
      mtp^.AddRSP[2] := $C4;
      mtp^.AddRSP[3] := $28;

      // C3             -> ret
      mtp^.RetInstr := $C3;

      // Opcional pero recomendado: Vaciar la caché de instrucciones del CPU
      //FlushInstructionCache(GetCurrentProcess, Thunk, SizeOf(TX64Thunk));
    end;

    MemAlloc := mtp;
  {$ELSE}
    mtp := VirtualAlloc(nil, sizeOf(mtp^), MEM_COMMIT, PAGE_EXECUTE_READWRITE);
    with mtp^ do begin
      popEax          := $58;
      pushSelf.opcode := $68;
      pushSelf.self   := self;
      pushEax         := $50;
      jump.opcode     := $FF;
      jump.modRm      := $25;
      jump.pTarget    := @jump.target;
      jump.target     := methodAddr;
    end;
    MemAlloc := mtp;
  {$ENDIF}
end;

function MethodToProcedure(method : TMethod; var MemAlloc : Pointer) : pointer;
begin
  Result := MethodToProcedure(TVObject(method.data), method.code, MemAlloc);
end;

procedure RegisterObjects;
begin
  RCircularBuffer.VmtLink := NativeInt(TCircularBuffer);
end;


initialization
  LowMemBuf := nil;
  HeapSize := 0;
  CreateCntlMem;

  RegisterObjects;

finalization
  FreeCntlMem;

end.


