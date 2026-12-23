unit VALIDATE;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}


interface

uses Objects;

const

{ TValidator Status constants }

  vsOk     =  0;
  vsSyntax =  1;      { Error in the syntax of either a TPXPictureValidator
                        or a TDBPictureValidator }

  { Validator option flags }
  voFill     =  $0001;
  voTransfer =  $0002;
  voOnAppend =  $0004;
  voReserved =  $00F8;

{ TVTransfer constants }

type
  TVTransfer = (vtDataSize, vtSetData, vtGetData);

{ Abstract TValidator object }
  TValidator = class;
  TPXPictureValidator = class;
  TFilterValidator = class;
  TRangeValidator = class;
  TLookupValidator = class;
  TStringLookupValidator = class;



  PValidator = TValidator;
  PPXPictureValidator = TPXPictureValidator;
  PFilterValidator = TFilterValidator;
  PRangeValidator = TRangeValidator;
  PLookupValidator = TLookupValidator;
  PStringLookupValidator = TStringLookupValidator;


  TValidator = class(TVObject)
    Status: Word;
    Options: Word;
    constructor Init; reintroduce;
    constructor Load(var S: TStream); override;
    procedure Error; virtual;
    function IsValidInput(var S: shortstring; SuppressFill: Boolean): Boolean; virtual;
    function IsValid(const S: shortstring): Boolean; virtual;
    procedure Store(var S: TStream); override;
    function Transfer(var S: shortstring; Buffer: Pointer; Flag: TVTransfer): Word; virtual;
    function Valid(const S: shortstring): Boolean;
  end;

{ TPXPictureValidator result type }

  TPicResult = (prComplete, prIncomplete, prEmpty, prError, prSyntax,
    prAmbiguous, prIncompNoFill);

{ TPXPictureValidator }

  TPXPictureValidator = class(TValidator)
    Pic: PString;
    constructor Init(const APic: shortstring; AutoFill: Boolean); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Error; override;
    function IsValidInput(var S: shortstring; SuppressFill: Boolean): Boolean; override;
    function IsValid(const S: shortstring): Boolean; override;
    function Picture(var Input: shortstring; AutoFill: Boolean): TPicResult; virtual;
    procedure Store(var S: TStream); override;
  end;

{ TFilterValidator }

  TFilterValidator = class(TValidator)
    ValidChars: TCharSet;
    constructor Init(AValidChars: TCharSet); reintroduce;
    constructor Load(var S: TStream); override;
    procedure Error; override;
    function IsValid(const S: shortstring): Boolean; override;
    function IsValidInput(var S: shortstring; SuppressFill: Boolean): Boolean; override;
    procedure Store(var S: TStream); override;
  end;

{ TRangeValidator }


  TRangeValidator = class(TFilterValidator)
    Min, Max: LongInt;
    constructor Init(AMin, AMax: LongInt); reintroduce;
    constructor Load(var S: TStream); override;
    procedure Error; override;
    function IsValid(const S: shortstring): Boolean; override;
    procedure Store(var S: TStream); override;
    function Transfer(var S: shortstring; Buffer: Pointer; Flag: TVTransfer): Word; override;
  end;

{ TLookupValidator }

  TLookupValidator = class(TValidator)
    function IsValid(const S: shortstring): Boolean; override;
    function Lookup(const S: shortstring): Boolean; virtual;
  end;

{ TStringLookupValidator }

  TStringLookupValidator = class(TLookupValidator)
    Strings: PStringCollection;
    constructor Init(AStrings: PStringCollection); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Error; override;
    function Lookup(const S: shortstring): Boolean; override;
    procedure NewStringList(AStrings: PStringCollection);
    procedure Store(var S: TStream); override;
  end;

{ Validate registration procedure }


implementation

uses System.SysUtils, DRIVERS, MSGBOX;

{ --- Funciones Helpers Purgadas de Ensamblador y Optimizadas para 32/64 bits --- }

function IsNumber(Chr: AnsiChar): Boolean;
begin
  Result := Chr in ['0'..'9'];
end;

function IsLetter(Chr: AnsiChar): Boolean;
begin
  Result := Chr in ['A'..'Z', 'a'..'z'];
end;

function IsSpecial(Chr: AnsiChar; const Special: ShortString): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to Length(Special) do
  begin
    if Special[I] = Chr then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

function NumChar(Chr: AnsiChar; const S: ShortString): Byte;
var
  I: Integer;
  Count: Byte;
begin
  Count := 0;
  for I := 1 to Length(S) do
  begin
    if S[I] = Chr then
      Inc(Count);
  end;
  Result := Count;
end;

function IsComplete(Rslt: TPicResult): Boolean;
begin
  Result := Rslt in [prComplete, prAmbiguous];
end;

function IsIncomplete(Rslt: TPicResult): Boolean;
begin
  Result := Rslt in [prIncomplete, prIncompNoFill];
end;

{ ******************************************************* }
{ TValidator Base Class Implementation                     }
{ ******************************************************* }

constructor TValidator.Init;
begin
  inherited Init; { Inicialización en la raíz de TVObject }
  Status := 0;
  Options := 0;
end;

constructor TValidator.Load(var S: TStream);
begin
  inherited Init;
  Status := 0;
  S.Read(Options, SizeOf(Word));
end;

procedure TValidator.Error;
begin
  { Método abstracto virtual vacío }
end;

function TValidator.IsValidInput(var S: ShortString; SuppressFill: Boolean): Boolean;
begin
  Result := True;
end;

function TValidator.IsValid(const S: ShortString): Boolean;
begin
  Result := True;
end;

procedure TValidator.Store(var S: TStream);
begin
  S.Write(Options, SizeOf(Word));
end;

function TValidator.Transfer(var S: ShortString; Buffer: Pointer; Flag: TVTransfer): Word;
begin
  Result := 0;
end;

function TValidator.Valid(const S: ShortString): Boolean;
begin
  Result := False;
  if not IsValid(S) then
  begin
    Error;
    Exit;
  end;
  Result := True;
end;

{ ******************************************************* }
{ TPXPictureValidator Implementation                      }
{ ******************************************************* }

constructor TPXPictureValidator.Init(const APic: ShortString; AutoFill: Boolean);
var
  S: ShortString;
begin
  inherited Init; { Inicializa la clase base TValidator }
  Pic := Objects.NewStr(APic); { Asignación en el Heap como puntero estructural }
  Options := voOnAppend;
  if AutoFill then
    Options := Options or voFill;

  S := '';
  if Picture(S, False) <> prEmpty then
    Status := vsSyntax;
end;

constructor TPXPictureValidator.Load(var S: TStream);
begin
  inherited Load(S);
  Pic := S.ReadStr; { Lee el ShortString persistido desde el Stream nativo }
end;

destructor TPXPictureValidator.Done;
begin
  Objects.DisposeStr(Pic); { Libera de forma limpia la memoria del ShortString del Heap }
  inherited Done;   { Destrucción segura en la jerarquía de clases }
end;

procedure TPXPictureValidator.Error;
var
  Msg: ShortString;
begin
  { Remoción de directivas condicionales antiguas de 16 bits }
  { Emitimos el reporte mediante el subsistema de cadenas nativo de Drivers.pas }
  if Pic <> nil then
    Msg := 'Input does not conform to picture: ' + Pic^
  else
    Msg := 'Input does not conform to picture.';

  MessageBox('Input does not conform to picture:'#13' %s', @Pic,
    mfError + mfOKButton);
  //PrintStr(Msg); { Uso nativo de la rutina OEM/DOS convertida en Drivers.pas }
end;

function TPXPictureValidator.IsValidInput(var S: ShortString; SuppressFill: Boolean): Boolean;
begin
  Result := (Pic = nil) or
            (Picture(S, (Options and voFill <> 0) and not SuppressFill) <> prError);
end;

function TPXPictureValidator.IsValid(const S: ShortString): Boolean;
var
  Str: ShortString;
  Rslt: TPicResult;
begin
  Str := S;
  Rslt := Picture(Str, False);
  Result := (Pic = nil) or (Rslt = prComplete) or (Rslt = prEmpty);
end;

function TPXPictureValidator.Picture(var Input: ShortString; AutoFill: Boolean): TPicResult;
var
  I, J: Byte;
  Rslt: TPicResult;
  Reprocess: Boolean;

  function Process(TermCh: Byte): TPicResult;
  var
    Incomp: Boolean;
    OldI, OldJ, IncompJ, IncompI: Byte;
    LocalRslt: TPicResult;

    procedure Consume(Ch: AnsiChar);
    begin
      Input[J] := Ch;
      Inc(J);
      Inc(I);
    end;

    procedure ToGroupEnd(var Idx: Byte);
    var
      BrkLevel, BrcLevel: Integer;
    begin
      BrkLevel := 0;
      BrcLevel := 0;
      repeat
        if Idx = TermCh then Exit;
        case Pic^[Idx] of
          '[': Inc(BrkLevel);
          ']': Dec(BrkLevel);
          '{': Inc(BrcLevel);
          '}': Dec(BrcLevel);
          ';': Inc(Idx);
          '*':
            begin
              Inc(Idx);
              while IsNumber(Pic^[Idx]) do Inc(Idx);
              ToGroupEnd(Idx);
              Continue;
            end;
        end;
        Inc(Idx);
      until (BrkLevel = 0) and (BrcLevel = 0);
    end;

    function SkipToComma: Boolean;
    begin
      repeat
        ToGroupEnd(I);
      until (I = TermCh) or (Pic^[I] = ',');
      if Pic^[I] = ',' then
        Inc(I);
      SkipToComma := I < TermCh;
    end;

    function CalcTerm: Byte;
    var
      K: Byte;
    begin
      K := I;
      ToGroupEnd(K);
      CalcTerm := K;
    end;

    function Iteration: TPicResult;
    var
      Itr, K, L: Byte;
      SubRslt: TPicResult;
      NewTermCh: Byte;
    begin
      Itr := 0;
      SubRslt := prEmpty;
      //Result := prError;
      Inc(I);
      while IsNumber(Pic^[I]) do
      begin
        Itr := Itr * 10 + Byte(Pic^[I]) - Byte('0');
        Inc(I);
      end;
      if I > TermCh then
      begin
        Result := prSyntax;
        Exit;
      end;
      K := I;
      NewTermCh := CalcTerm;
      if Itr <> 0 then
      begin
        for L := 1 to Itr do
        begin
          I := K;
          SubRslt := Process(NewTermCh);
          if not IsComplete(SubRslt) then
          begin
            if SubRslt = prEmpty then
              SubRslt := prIncomplete;
            Result := SubRslt;
            Exit;
          end;
        end;
      end
      else
      begin
        repeat
          I := K;
          SubRslt := Process(NewTermCh);
        until not IsComplete(SubRslt);
        if (SubRslt = prEmpty) or (SubRslt = prError) then
        begin
          Inc(I);
          SubRslt := prAmbiguous;
        end;
      end;
      I := NewTermCh;
      Result := SubRslt;
    end;

    function Group: TPicResult;
    var
      SubRslt: TPicResult;
      LocalTermCh: Byte;
    begin
      LocalTermCh := CalcTerm;
      Inc(I);
      SubRslt := Process(LocalTermCh - 1);
      if not IsIncomplete(SubRslt) then
        I := LocalTermCh;
      Group := SubRslt;
    end;

    function CheckComplete(RsltVal: TPicResult): TPicResult;
    var
      LocalJ: Byte;
    begin
      LocalJ := I;
      if IsIncomplete(RsltVal) then
      begin
        while True do
          case Pic^[LocalJ] of
            '[': ToGroupEnd(LocalJ);
            '*':
              if not IsNumber(Pic^[LocalJ + 1]) then
              begin
                Inc(LocalJ);
                ToGroupEnd(LocalJ);
              end
              else
                Break;
          else
            Break;
          end;
        if LocalJ = TermCh then
          RsltVal := prAmbiguous;
      end;
      CheckComplete := RsltVal;
    end;

    function Scan: TPicResult;
    var
      Ch: AnsiChar;
      SubRslt: TPicResult;
    begin
      Scan := prError;
      SubRslt := prEmpty;
      while (I <> TermCh) and (Pic^[I] <> ',') do
      begin
        if J > Length(Input) then
        begin
          Scan := CheckComplete(SubRslt);
          Exit;
        end;
        Ch := AnsiChar(Input[J]);
        case Pic^[I] of
          '#': if not IsNumber(Ch) then Exit else Consume(Ch);
          '?': if not IsLetter(Ch) then Exit else Consume(Ch);
          '&': if not IsLetter(Ch) then Exit else Consume(AnsiChar(UpCase(Char(Ch))));
          '!': Consume(AnsiChar(UpCase(Char(Ch))));
          '@': Consume(Ch);
          '*':
            begin
              SubRslt := Iteration;
              if not IsComplete(SubRslt) then
              begin
                Scan := SubRslt;
                Exit;
              end;
              if SubRslt = prError then
                SubRslt := prAmbiguous;
            end;
          '{':
            begin
              SubRslt := Group;
              if not IsComplete(SubRslt) then
              begin
                Scan := SubRslt;
                Exit;
              end;
            end;
          '[':
            begin
              SubRslt := Group;
              if IsIncomplete(SubRslt) then
              begin
                Scan := SubRslt;
                Exit;
              end;
              if SubRslt = prError then
                SubRslt := prAmbiguous;
            end;
        else
          if Pic^[I] = ';' then
            Inc(I);
          if UpCase(Pic^[I]) <> UpCase(Ch) then
            if Ch <> ' ' then
              Exit;
            //if Ch = ' ' then
              //Ch := Pic^[I]
            //else
              //Exit;
          Consume(Pic^[I]);
        end;
        if SubRslt = prAmbiguous then
          SubRslt := prIncompNoFill
        else
          SubRslt := prIncomplete;
      end;
      if SubRslt = prIncompNoFill then
        Scan := prAmbiguous
      else
        Scan := prComplete;
    end;

  begin { Cuerpo de Process }
    Incomp := False;
    OldI := I;
    OldJ := J;
    IncompI := I;
    IncompJ := J;
    repeat
      LocalRslt := Scan;
      if (LocalRslt in [prComplete, prAmbiguous]) and Incomp and (J < IncompJ) then
      begin
        LocalRslt := prIncomplete;
        J := IncompJ;
      end;
      if (LocalRslt = prError) or (LocalRslt = prIncomplete) then
      begin
        Process := LocalRslt;
        if not Incomp and (LocalRslt = prIncomplete) then
        begin
          Incomp := True;
          IncompI := I;
          IncompJ := J;
        end;
        I := OldI;
        J := OldJ;
        if not SkipToComma then
        begin
          if Incomp then
          begin
            Process := prIncomplete;
            I := IncompI;
            J := IncompJ;
          end;
          Exit;
        end;
        OldI := I;
      end;
    until (LocalRslt <> prError) and (LocalRslt <> prIncomplete);

    if (LocalRslt = prComplete) and Incomp then
      Process := prAmbiguous
    else
      Process := LocalRslt;
  end;

  function SyntaxCheck: Boolean;
  var
    Idx: Integer;
    BrkLevel, BrcLevel: Integer;
  begin
    SyntaxCheck := False;
    if Pic^ = '' then Exit;
    if Pic^[Length(Pic^)] = ';' then Exit;
    if (Pic^[Length(Pic^)] = '*') and (Pic^[Length(Pic^) - 1] <> ';') then
      Exit;
    Idx := 1;
    BrkLevel := 0;
    BrcLevel := 0;
    while Idx <= Length(Pic^) do
    begin
      case Pic^[Idx] of
        '[': Inc(BrkLevel);
        ']': Dec(BrkLevel);
        '{': Inc(BrcLevel);
        '}': Dec(BrcLevel);
        ';': Inc(Idx);
      end;
      Inc(Idx);
    end;
    if (BrkLevel <> 0) or (BrcLevel <> 0) then Exit;
    SyntaxCheck := True;
  end;

begin { Cuerpo principal de TPXPictureValidator.Picture }
  Picture := prSyntax;
  if not SyntaxCheck then Exit;
  Picture := prEmpty;
  if Input = '' then Exit;
  J := 1;
  I := 1;
  Rslt := Process(Length(Pic^) + 1);
  if (Rslt <> prError) and (Rslt <> prSyntax) and (J <= Length(Input)) then
    Rslt := prError;

  if (Rslt = prIncomplete) and AutoFill then
  begin
    Reprocess := False;
    while (I <= Length(Pic^)) and not IsSpecial(Pic^[I], '#?&!@*{}[],'#0) do
    begin
      if Pic^[I] = ';' then Inc(I);
      Input := Input + ansiChar(Pic^[I]);
      Inc(I);
      Reprocess := True;
    end;
    J := 1;
    I := 1;
    if Reprocess then
      Rslt := Process(Length(Pic^) + 1);
  end;

  if Rslt = prAmbiguous then
    Picture := prComplete
  else if Rslt = prIncompNoFill then
    Picture := prIncomplete
  else
    Picture := Rslt;
end;

procedure TPXPictureValidator.Store(var S: TStream);
begin
  inherited Store(S);
  S.WriteStr(Pic);
end;

{ ******************************************************* }
{ TFilterValidator Implementation                         }
{ ******************************************************* }

constructor TFilterValidator.Init(AValidChars: TCharSet);
begin
  inherited Init;
  ValidChars := AValidChars;
end;

constructor TFilterValidator.Load(var S: TStream);
begin
  inherited Load(S);
  S.Read(ValidChars, SizeOf(TCharSet));
end;

procedure TFilterValidator.Error;
begin
  //PrintStr('Invalid character in input'); { Desacoplado de MessageBox clásicos }
  MessageBox('Invalid character in input', nil, mfError + mfOKButton);
end;

function TFilterValidator.IsValid(const S: ShortString): Boolean;
var
  I: Integer;
begin
  I := 1;
  while (I <= Length(S)) and (S[I] in ValidChars) do
    Inc(I);
  Result := I > Length(S);
end;

function TFilterValidator.IsValidInput(var S: ShortString; SuppressFill: Boolean): Boolean;
var
  I: Integer;
begin
  I := 1;
  while (I <= Length(S)) and (S[I] in ValidChars) do
    Inc(I);
  Result := I > Length(S);
end;

procedure TFilterValidator.Store(var S: TStream);
begin
  inherited Store(S);
  S.Write(ValidChars, SizeOf(TCharSet));
end;

{ ******************************************************* }
{ TRangeValidator Implementation                          }
{ ******************************************************* }

constructor TRangeValidator.Init(AMin, AMax: LongInt);
begin
  inherited Init(['0'..'9', '+', '-']);
  if AMin >= 0 then
    ValidChars := ValidChars - ['-'];
  Min := AMin;
  Max := AMax;
end;

constructor TRangeValidator.Load(var S: TStream);
begin
  inherited Load(S);
  S.Read(Min, SizeOf(Longint));
  S.Read(Max, SizeOf(Longint));
end;

procedure TRangeValidator.Error;
var
  Params: array[0..1] of NativeInt;
  Msg: ShortString;
begin
  Params[0] := Min;
  Params[1] := Max;
  DRIVERS.FormatStr(Msg, 'Value not in the range %d to %d', Params);
  MessageBox(Msg, nil, mfError + mfOKButton);
end;

function TRangeValidator.IsValid(const S: ShortString): Boolean;
var
  Value: LongInt;
  Code: Integer;
begin
  Result := False;
  if inherited IsValid(S) then
  begin
    Val(String(S), Value, Code); { Cast temporal a string nativo para la rutina intrínseca Val }
    if (Code = 0) and (Value >= Min) and (Value <= Max) then
      Result := True;
  end;
end;

procedure TRangeValidator.Store(var S: TStream);
begin
  inherited Store(S);
  S.Write(Min, SizeOf(Longint));
  S.Write(Max, SizeOf(Longint));
end;

function TRangeValidator.Transfer(var S: ShortString; Buffer: Pointer; Flag: TVTransfer): Word;
var
  Value: LongInt;
  Code: Integer;
begin
  if (Options and voTransfer) <> 0 then
  begin
    Result := SizeOf(Value);
    case Flag of
      vtGetData:
        begin
          Val(String(S), Value, Code);
          PLongint(Buffer)^ := Value; { Cast limpio de puntero tipado nativo }
        end;
      vtSetData:
        begin
          Str(PLongint(Buffer)^, S);
        end;
    end;
  end
  else
    Result := 0;
end;

{ ******************************************************* }
{ TLookupValidator Implementation                         }
{ ******************************************************* }

function TLookupValidator.IsValid(const S: ShortString): Boolean;
begin
  Result := Lookup(S);
end;

function TLookupValidator.Lookup(const S: ShortString): Boolean;
begin
  Result := True;
end;

{ ******************************************************* }
{ TStringLookupValidator Implementation                   }
{ ******************************************************* }

constructor TStringLookupValidator.Init(AStrings: TStringCollection);
begin
  inherited Init;
  Strings := AStrings;
end;

constructor TStringLookupValidator.Load(var S: TStream);
begin
  inherited Load(S);
  Strings := TStringCollection(S.Get); { Retorna la referencia de clase directamente }
end;

destructor TStringLookupValidator.Done;
begin
  NewStringList(nil);
  inherited Done;
end;

procedure TStringLookupValidator.Error;
begin
  MessageBox('Input not in valid-list', nil, mfError + mfOKButton);
end;

function TStringLookupValidator.Lookup(const S: ShortString): Boolean;
var
  Index: Integer;
  StrPtr: PString;
begin
  Result := False;
  if Strings <> nil then
  begin
    { Purgado absoluto del bloque asm de 16 bits }
    { Obtenemos la dirección del ShortString local de forma segura mediante asignación }
    StrPtr := @S;
    Result := Strings.Search(StrPtr, Index); { Uso plano de la clase sin '^' }
  end;
end;

procedure TStringLookupValidator.NewStringList(AStrings: TStringCollection);
begin
  if Strings <> nil then
    Strings.Done;
  Strings := AStrings;
end;

procedure TStringLookupValidator.Store(var S: TStream);
begin
  inherited Store(S);
  S.Put(Strings);
end;

{ Stream registration records }

const
  RPXPictureValidator: TStreamRec = (
    ObjType: 80;
    VmtLink: 0; //Ofs(TypeOf(TPXPictureValidator)^);
    Load: @TPXPictureValidator.Load;
    Store: @TPXPictureValidator.Store;
    Next: nil
  );

  RFilterValidator: TStreamRec = (
    ObjType: 81;
    VmtLink: 0; //Ofs(TypeOf(TFilterValidator)^);
    Load: @TFilterValidator.Load;
    Store: @TFilterValidator.Store;
    Next: nil
  );

  RRangeValidator: TStreamRec = (
    ObjType: 82;
    VmtLink: 0; //Ofs(TypeOf(TRangeValidator)^);
    Load: @TRangeValidator.Load;
    Store: @TRangeValidator.Store;
    Next: nil
  );

  RStringLookupValidator: TStreamRec = (
    ObjType: 83;
    VmtLink: 0; //Ofs(TypeOf(TStringLookupValidator)^);
    Load: @TStringLookupValidator.Load;
    Store: @TStringLookupValidator.Store;
    Next: nil
  );

  { Validate registration procedure }

procedure RegisterValidate;
begin
  RPXPictureValidator.VmtLink := NativeInt(TPXPictureValidator);
  RFilterValidator.VmtLink := NativeInt(TFilterValidator);
  RRangeValidator.VmtLink := NativeInt(TRangeValidator);
  RStringLookupValidator.VmtLink := NativeInt(TStringLookupValidator);

  RegisterType(RPXPictureValidator);
  RegisterType(RFilterValidator);
  RegisterType(RRangeValidator);
  RegisterType(RStringLookupValidator);
end;

initialization
  RegisterValidate;

end.
