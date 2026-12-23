{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Turbo Vision Unit                               }
{                                                       }
{       Copyright (c) 1992 Borland International        }
{                                                       }
{*******************************************************}

unit TextView;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Memory, Drivers, Views;

type
  TTextBuf = TextBuf;

  TTextDevice = class;
  TTerminal = class;

  PTextDevice = TTextDevice;
  PTerminal = TTerminal;

  { TTextDevice Class }
  TTextDevice = class(TScroller)
  public
    function StrRead(var S: TextBuf): Byte; virtual;
    procedure StrWrite(var S: TextBuf; Count: Byte); overload; virtual;
    procedure StrWrite(var S: shortString); overload; virtual;
  end;

  { TTerminal Class }

  TTerminal = class(TTextDevice)
  public
    BufSize: DWord;
    Buffer: PAnsiChar; { Puntero directo a bloque lineal de AnsiChar en el Heap }
    QueFront, QueBack: DWord;

    FCircBuf : TCircularBuffer;    //Used by osShell
    constructor Init(var Bounds: TRect; AHScrollBar, AVScrollBar: TScrollBar; ABufSize: DWord); reintroduce;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure BufDec(var Val: DWord);
    procedure BufInc(var Val: DWord);
    function CalcWidth: Integer;
    function CanInsert(Amount: DWord): Boolean;
    procedure Draw; override;
    function NextLine(Pos: DWord): DWord;
    function PrevLines(Pos: DWord; Lines: DWord): DWord;
    function StrRead(var S: TextBuf): Byte; override;
    procedure StrWrite(var S: TextBuf; Count: Byte); override;
    procedure StrWrite(var S: shortString); override;
    function QueEmpty: Boolean;
    function GetUsedBytes : DWord;
    procedure TerminalClear; virtual;
    function CountLines: Integer;
    function ReadTerminalLine(const Line : DWord) : shortString;
    procedure ResizeBuffer(NewSize: DWord);
    procedure InitBuffer(ABuff : PAnsiChar);
    procedure Store(var S : TStream); override;
  end;

const
  MAX_TERMINAL_BUFF16   = 65520;
  MAX_TERMINAL_BUFF3264 = 1 * 1024 * 1024;


procedure AssignDevice(var T: Text; Screen: TTextDevice);

implementation

uses App;

const
  RTerminal: TStreamRec = (
     ObjType: 8;
     VmtLink: 0; //Ofs(TypeOf(TTerminal)^);
     Load:    @TTerminal.Load;
     Store:   @TTerminal.Store;
     Next:    nil);

type
  PWindowData = ^TWindowData;
  TWindowData = record
    Screen: TTextDevice;
    Filler: array[1..12] of AnsiChar;
  end;



{ ******************************************************* }
{ TTextDevice Implementation                              }
{ ******************************************************* }

function TTextDevice.StrRead(var S: TextBuf): Byte;
begin
  Result := 0;
end;

procedure TTextDevice.StrWrite(var S: TextBuf; Count: Byte);
begin
  { Virtual vacío en la base }
end;

procedure TTextDevice.StrWrite(var S: shortString);
begin
  { Virtual vacío en la base }
end;

{ ******************************************************* }
{ TTerminal Implementation                                }
{ ******************************************************* }

constructor TTerminal.Init(var Bounds: TRect; AHScrollBar, AVScrollBar: TScrollBar; ABufSize: DWord);
begin
  inherited Init(Bounds, AHScrollBar, AVScrollBar); { Invoca TScroller.Init }
  GrowMode := gfGrowHiX or gfGrowHiY;
  BufSize := ABufSize;
  if objects.isWin16 then
  begin
    if (BufSize > MAX_TERMINAL_BUFF16) or (BufSize = 0) then
      BufSize := MAX_TERMINAL_BUFF16;
  end
  else begin
    if BufSize = 0 then
      BufSize := MAX_TERMINAL_BUFF3264;
  end;

  Memory.NewBuffer(Pointer(Buffer), BufSize);
  TerminalClear;

  FCircBuf := TCircularBuffer.Init(BufSize);
end;

constructor TTerminal.Load(var S : TStream);
begin
  inherited Load(S);
  if not objects.isWin16 then
  begin
    S.Read(BufSize, SizeOf(DWord));
    Memory.NewBuffer(Pointer(Buffer), BufSize);
    S.Read(Buffer^, BufSize);
    S.Read(QueFront, SizeOf(DWord));
    S.Read(QueBack, SizeOf(DWord));
  end
  else begin
    BufSize := 0;
    QueFront:= 0;
    QueBack := 0;
    S.Read(BufSize, SizeOf(Word));
    Memory.NewBuffer(Pointer(Buffer), BufSize);
    S.Read(Buffer^, BufSize);
    S.Read(QueFront, SizeOf(Word));
    S.Read(QueBack, SizeOf(Word));
  end;
  FCircBuf := TCircularBuffer.Init(BufSize);
end;

destructor TTerminal.Done;
begin
  Memory.DisposeBuffer(Pointer(Buffer));
  FCircBuf.Done;
  inherited Done;
end;

procedure TTerminal.BufDec(var Val: DWord);
begin
  if Val = 0 then
    Val := BufSize - 1
  else
    Dec(Val);
end;

procedure TTerminal.BufInc(var Val: DWord);
begin
  Inc(Val);
  if Val >= BufSize then
    Val := 0;
end;

function TTerminal.CalcWidth: Integer;
var
  I, Len, WidthVal: Integer;
  CurPos, EndPos: DWord;
begin
  WidthVal := 0;
  CurPos := QueBack;
  for I := 1 to Limit.Y do
  begin
    EndPos := NextLine(CurPos);
    if EndPos >= CurPos then
      Len := EndPos - CurPos
    else
      Len := BufSize - CurPos + EndPos;

    if Buffer[EndPos - 1] = #10 then
      Dec(Len)
    else
      Inc(Len);

    if Len > WidthVal then
      WidthVal := Len;

    CurPos := EndPos;
  end;
  Result := WidthVal;
end;

function TTerminal.CanInsert(Amount: DWord): Boolean;
var
  T: Longint;
begin
  if QueFront < QueBack then
    T := QueFront + Amount
  else
    T := Longint(QueFront) - Longint(BufSize) + Longint(Amount);

  Result := Longint(QueBack) > T;
end;

procedure TTerminal.Draw;
var
  I, J: Integer;
  BegLine, EndLine: DWord;
  S: ShortString;
  T: Longint;
  L: Longint;
  BottomLine: DWord;
  Color : Word;
  Count : Integer;

  //pAnsi : pansichar;
begin
  Color := Self.GetColor($0001);
  BottomLine := Size.Y + Delta.Y;
  if Limit.Y > Integer(BottomLine) then
  begin
    EndLine := PrevLines(QueFront, DWord(Limit.Y) - BottomLine);
    BufDec(EndLine);
  end
  else
    EndLine := QueFront;

  if (Limit.Y - 1) >= Size.Y then
  begin
    if (Options and ofFramed) = 0 then
      I := Size.Y - 1
    else
      I := Size.Y;
  end
  else begin
    for I := Limit.Y to Size.Y - 1 do
      WriteChar(0, I, ' ', WordRec(Color).Lo, Size.X);
    I := Limit.Y - 1;
  end;

  for J := I downto 0 do
  begin
    BegLine := PrevLines(EndLine, 1);
    if EndLine >= BegLine then
    begin
      T := EndLine - BegLine;
      if T > 255 then
        T := 255;
      Move(Buffer[BegLine], S[1], T);
      S[0] := AnsiChar(T);
    end
    else begin
      T := BufSize - BegLine;
      if T > 255 then
        T := 255;
      Move(Buffer[BegLine], S[1], T);
      if T < 255 then
      begin
        L := T + 1 + Longint(EndLine);
        if L > 255 then
        begin
          L := Longint(EndLine) - (L - 255);
          Move(Buffer[0], S[T + 1], L);
        end
        else begin
          Move(Buffer[0], S[T + 1], EndLine);
        end;
      end;
      if T + Longint(EndLine) > 255 then
        S[0] := Ansichar(255)
      else
        S[0] := AnsiChar(T + Longint(EndLine));
    end;

    if T > 254 then
    begin
      //T := T;
    end;

    if Delta.X >= Length(S) then
      S := ''
    else
      S := Copy(S, Delta.X + 1, 255);

    if Length(S) > Size.X then
    begin
      S := Copy(S, 1, Size.X);
      WriteStr(0, J, S, WordRec(Color).Lo);
    end
    else
      WriteStr(0, J, S, WordRec(Color).Lo);
    Count := Size.X - Length(S);
    if Count > 0 then
      WriteChar(Length(S), J, ' ', WordRec(Color).Lo, Count);
    EndLine := BegLine;
    BufDec(EndLine);
  end;
  //pAnsi := Self.FCircBuf.Buffer;
end;

function TTerminal.NextLine(Pos: DWord): DWord;
begin
  if Pos <> QueFront then
  begin
    while (Buffer[Pos] <> #10) and (Pos <> QueFront) do
      BufInc(Pos);
    if Pos <> QueFront then
      BufInc(Pos);
  end;
  Result := Pos;
end;

function TTerminal.PrevLines(Pos: DWord; Lines: DWord): DWord;
var
  pDSSI, pESDI, AX, BX, CX, DX, DI, SI   : TSegOfs;
  AL: Byte;
  Etiqueta : Integer;
  FoundFeedLine: Boolean;
  P: PByte;

  // Subrutina local: Emula 'DecDi' (Retroceso en búfer circular)
  procedure DecDi;
  begin
    if not (DI.Addr > pESDI.Addr) then                     // CMP	DI,WORD PTR [SI].TTerminal.Buffer
    begin
      DI.Addr := DI.Addr +  TTerminal(pDSSI).BufSize;      // ADD	DI,WORD PTR [SI].TTerminal.BufSize
    end
    else begin
                                                           // JA	@@1
    end;
    DEC(DI.Addr);                                          // DEC	DI
  end;

  // Subrutina local: Emula 'IncDi' (Avance en búfer circular)
  procedure IncDi;
  begin
    INC(DI.Addr);                                          // INC	DI
    AX.Addr := pESDI.Addr;                                 // MOV	AX,WORD PTR [SI].TTerminal.Buffer
    AX.Addr := AX.Addr + TTerminal(pDSSI).BufSize;         // ADD	AX,[SI].TTerminal.BufSize
    if not (DI.Addr < AX.Addr) then                        // CMP	DI,AX
    begin
      DI.Addr := pESDI.Addr;     //addr buffer             // MOV	DI,WORD PTR [SI].TTerminal.Buffer
    end
    else begin
                                                           // JB	@@1
    end;
  end;

begin
  Etiqueta := 1;

  AX.Addr := 0;
  BX.Addr := 0;
  CX.Addr := 0;
  DX.Addr := 0;

	pDSSI := TSegOfs(Self);                           // LDS	SI,Self
	pESDI := TSegOfs(Self.Buffer);                    // LES	DI,[SI].TTerminal.Buffer

  DI.Addr := pESDI.Addr;     //addr buffer
  SI.Addr := pDSSI.Addr;

  //addr Buffer desplazado <<pos>> bytes
	DI.Addr := DI.Addr + Pos;                         // ADD	DI,Pos
  repeat
    case Etiqueta of
      1:  // @@1:
        begin
          CX.Addr := Lines;                         // MOV	CX,Lines
          if CX.Addr = 0 then                       // JCXZ	@@6
          begin
            Etiqueta := 6;
          end
          else begin
            AX.Addr := SElf.QueBack;                // MOV	AX,[SI].TTerminal.QueBack
            AX.Addr := AX.Addr + pESDI.Addr;        // ADD	AX,WORD PTR [SI].TTerminal.Buffer
            if DI.Addr = AX.Addr then               // CMP	DI,AX
            begin
              Etiqueta := 7;                        // JE	@@7
            end
            else begin
              DecDI;                                // CALL	DecDI
              Etiqueta := 2;
            end;
          end;
        end;
      2:  // @@2:
        begin
          AX.Addr := SElf.QueBack;                  // MOV	AX,[SI].TTerminal.QueBack
          AX.Addr := AX.Addr + pESDI.Addr;          // ADD	AX,WORD PTR [SI].TTerminal.Buffer
          if DI.Addr > AX.Addr then                 // CMP	DI,AX
          begin
            Etiqueta := 3;
          end
          else begin
            CX.Addr := DI.Addr;                     // MOV	CX,DI
            if pESDI.Addr > CX.Addr then
              CX.Addr := pESDI.Addr - CX.Addr
            else
              CX.Addr := CX.Addr - pESDI.Addr;      // SUB	CX,WORD PTR [SI].TTerminal.Buffer
            Etiqueta := 4;                          // JMP	@@4
          end;
        end;
      3:  // @@3:
        begin
          CX.Addr := DI.Addr;                       // MOV	CX,DI
          CX.Addr := CX.Addr - AX.Addr;             // SUB	CX,AX
          Etiqueta := 4;
        end;
      4:  // @@4:
        begin
          AL := 10;                                 // MOV	AL,LineSeparator
          INC(CX.Addr);                             // INC	CX

          FoundFeedLine := False;                   // STD
          while CX.Addr <> 0 do                     // REPNE	SCASB
          begin
            P := Pointer(DI.Addr);
            DEC(CX.Addr);
            if P^ = AL then
            begin
              DEC(DI.Addr);
              FoundFeedLine := True;
              Break;
            end;
            DEC(DI.Addr);
          end;

          if FoundFeedLine then
          begin
            Etiqueta := 5;                          // JE	@@5
          end
          else begin
            AX.Addr := DI.Addr;                     // MOV	AX,DI
            //AX.Addr := (AX.Addr + 1) - pESDI.Addr;
                                                    // SUB	AX,WORD PTR [SI].TTerminal.Buffer
            {$IFDEF WIN64}                          // INC	AX
               AX.Addr := QWORD(Int64(AX.Addr) - Int64(pESDI.Addr) + 1);
            {$ELSE}
               if pESDI.Addr > (AX.Addr + 1) then
                 AX.Addr := pESDI.Addr - (AX.Addr + 1)
               else
                 AX.Addr := (AX.Addr + 1) - pESDI.Addr;
            {$ENDIF}

            //INC(AX.Addr);  //eliminada por generar INT OVERFLOW
            if AX.Addr = Self.QueBack then          // CMP	AX,[SI].TTerminal.QueBack
            begin
              Etiqueta := 8;                        // JE	@@8
            end
            else begin
              DI.Addr := pESDI.Addr;//addr buffer   // MOV	DI,WORD PTR [SI].TTerminal.Buffer
              DI.Addr := DI.Addr +                  // ADD	DI,WORD PTR [SI].TTerminal.BufSize
                         TTerminal(pDSSI).BufSize;
              DEC(DI.Addr);                         // DEC	DI
              Etiqueta := 2;
            end;
          end;
        end;
      5:  // @@5:
        begin
          DEC(Lines);                               // DEC	Lines
          if Lines <> 0 then
          begin
            Etiqueta := 2;                          // JNZ	@@2
          end
          else begin
            Etiqueta := 6;
          end;
        end;
      6:  // @@6:
        begin
          IncDI;                                    // CALL	IncDI
          IncDI;                                    // CALL	IncDI
          AX.Addr := DI.Addr;                       // MOV	AX,DI
          Etiqueta := 7;
        end;
      7:
        begin
          AX.Addr := AX.Addr - pESDI.Addr;          // SUB	AX,WORD PTR [SI].TTerminal.Buffer
          //Result := AX.Addr;
          Etiqueta := 8;
        end;
      8:
        begin

        end;
    end;
  until (Etiqueta = 8);
  Result := AX.Addr;
end;

function TTerminal.StrRead(var S: TextBuf): Byte;
begin
  Result := 0;
end;

procedure TTerminal.StrWrite(var S: TextBuf; Count: Byte);
var
  I, J: DWord;
  ScreenLines: DWord;
  WriteCount: DWord;
begin
  Self.FCircBuf.addBuf(@S[0], Count);
  WriteCount := Count;
  if WriteCount = 0 then
    Exit
  else if WriteCount >= BufSize then
    WriteCount := BufSize - 1;

  ScreenLines := Limit.Y;
  J := 0;

  for I := 0 to WriteCount - 1 do
  begin
    if S[I] = #13 then
      Dec(WriteCount)
    else begin
      if S[I] = #10 then
        Inc(ScreenLines);
      S[J] := S[I];
      Inc(J);
    end;
  end;

  while not CanInsert(WriteCount) do
  begin
    QueBack := NextLine(QueBack);
    Dec(ScreenLines);
  end;

  if Longint(QueFront) + Longint(WriteCount) >= Longint(BufSize) then
  begin
    I := BufSize - QueFront;
    Move(S[0], Buffer[QueFront], I);
    Move(S[I], Buffer[0], WriteCount - I);
    QueFront := WriteCount - I;
  end
  else
  begin
    Move(S[0], Buffer[QueFront], WriteCount);
    Inc(QueFront, WriteCount);
  end;

  SetLimit(CalcWidth, ScreenLines);
  ScrollTo(0, ScreenLines + 1);

  I := PrevLines(QueFront, 1);
  if I <= QueFront then
    I := QueFront - I
  else
    I := BufSize - (I - QueFront);

  SetCursor(Integer(I), Integer(ScreenLines) - Delta.Y - 1);
  //DrawView;
end;

procedure TTerminal.StrWrite(var S: shortString);
var
  sTXT : TextBuf;
  Len : Byte;
begin
  FillChar(sTXT, SizeOf(TextBuf), 0);
  Len := Length(S);
  if Len > 0 then
  begin
    Move(S[1], sTXT[0], Len);
  end;
  StrWrite(sTXT, Len);
end;

function TTerminal.QueEmpty: Boolean;
begin
  Result := (QueBack = QueFront);
end;

function TTerminal.GetUsedBytes : DWord;
begin
  if QueFront = QueBack then
    Result := 0
  else if QueFront > QueBack then
    Result := QueFront - QueBack
  else
    Result := (BufSize - QueBack) + QueFront;
end;

procedure TTerminal.TerminalClear;
begin
  FillChar(Buffer^, BufSize, 0);
  QueFront := 0;
  QueBack := 0;
  SetLimit(0, 1);
  SetCursor(0, 0);
  ShowCursor;
end;

function TTerminal.CountLines: Integer;
var
  I: DWord;
begin
  Result := 0;
  if GetUsedBytes > 0 then
  begin
    for I := 0 to QueFront - 1 do
    begin
      if Buffer[I] = #10 then
        Inc(Result);
    end;
    // Si hay texto al final sin un #10 de cierre, cuenta como la línea activa actual
    if (QueFront > 0) and (Buffer[QueFront - 1] <> #10) then
      Inc(Result);
  end;
end;

function TTerminal.ReadTerminalLine(const Line : DWord) : shortString;
var
  I: DWord;
  iLine : DWord;
begin
  Result := '';
  iLine  := 0;
  if GetUsedBytes > 0 then
  begin
    for I := 0 to QueFront - 1 do
    begin
      if iLine = Line then
      begin
        Result := Result + Buffer[I];
      end;
      if Buffer[I] = #10 then
      begin
        if iLine = Line then
          Break;
        Inc(iLine);
      end;
    end;
  end;
end;

procedure TTerminal.ResizeBuffer(NewSize: DWord);
var
  NewBuf    : PAnsiChar;
  UsedBytes : DWord;
  Part1Len  : DWord;
  Part2Len  : DWord;
  DropBytes : DWord;
  MaxKeep   : DWord;
begin
  if NewSize < 2 then NewSize := MAX_TERMINAL_BUFF16;
  if objects.isWin16 then
  begin
    if (NewSize > MAX_TERMINAL_BUFF16)  then
      NewSize := MAX_TERMINAL_BUFF16
  end;
  if NewSize = BufSize then Exit;

  UsedBytes := GetUsedBytes;

  Memory.NewBuffer(Pointer(NewBuf), NewSize);

  MaxKeep := NewSize - 1;

  if UsedBytes > 0 then
  begin
    if UsedBytes > MaxKeep then
    begin
      DropBytes := UsedBytes - MaxKeep;
      QueBack   := (QueBack + DropBytes) mod BufSize;
      UsedBytes := MaxKeep;
    end;

    if QueFront > QueBack then
    begin
      // Tramo único continuo: desde QueBack hasta QueBack + UsedBytes - 1
      Move(Buffer[QueBack], NewBuf[0], UsedBytes);
    end
    else begin
      // Tramo partido en dos segmentos:
      // Segmento 1: desde QueBack hasta el final del búfer viejo
      Part1Len := BufSize - QueBack;
      if Part1Len >= UsedBytes then
      begin
        // Con el primer tramo alcanza (ocurre si recortamos todo el tramo 2)
        Move(Buffer[QueBack], NewBuf[0], UsedBytes);
      end
      else begin
        Move(Buffer[QueBack], NewBuf[0], Part1Len);
        // Segmento 2: desde el inicio (0) del búfer viejo hasta completar UsedBytes
        Part2Len := UsedBytes - Part1Len;
        Move(Buffer[0], NewBuf[Part1Len], Part2Len);
      end;
    end;
  end;

  Memory.DisposeBuffer(Pointer(Buffer));
  Buffer   := NewBuf;
  BufSize  := NewSize;
  QueBack  := 0;
  QueFront := UsedBytes;

  SetLimit(Limit.X, CountLines);
  ScrollTo(0, Limit.Y);         // Posiciona el scroll al final del texto conservado
  DrawView;
end;

procedure TTerminal.InitBuffer(ABuff : PAnsiChar);
var
  L : DWord;
  I : DWord;
  S : shortString;
  P : PAnsiChar;
begin
  Self.TerminalClear;
  L := Length(ABuff);
  if L > 0 then
  begin
    P := ABuff;
    S := '';
    for I:=0 to L-1 do
    begin
      S := S + P^;
      if I < L-1 then
        Inc(P)
      else begin
        Self.StrWrite(S);
        S := '';
      end;
      if Length(S) = 255 then
      begin
        Self.StrWrite(S);
        S := '';
      end;
    end;
  end;
end;

procedure TTerminal.Store(var S : TStream);
begin
  inherited Store(S);
  S.Write(BufSize, SizeOf(DWord));
  S.Write(Buffer^, BufSize);
  S.Write(QueFront, SizeOf(DWord));
  S.Write(QueBack, SizeOf(DWord));
end;

{ --- GESTIÓN MODERNA DEL DISPOSITIVO TEXT DE DELPHI --- }

function WindowWrite(var F: TextRec): Integer;
var
  P: PWindowData;
  S: TextBuf;
begin
  S := PTextBuf(F.BufPtr)^;
  P := PWindowData(@F.UserData);
  P^.Screen.StrWrite(S, F.BufPos);
  F.BufPos := 0;
  FillChar(F.BufPtr^, F.BufSize, 0);
  Result := 0;
end;

function WindowRead(var F: TextRec): Integer;
var
  P: PWindowData;
begin
  P := PWindowData(@F.UserData);
  F.BufPos := 0;
  F.BufEnd := P^.Screen.StrRead(PTextBuf(F.BufPtr)^);
  Result := 0;
end;

function WindowFlush(var F: TextRec): Integer;
begin
  F.BufPos := 0;
  F.BufEnd := 0;
  Result := 0;
end;

function WindowOpen(var F: TextRec): Integer;
begin
  if F.Mode = $D7B1 then { fmInput clásico mapeado en hexadecimal }
  begin
    F.InOutFunc := @WindowRead;
    F.FlushFunc := @WindowFlush;
  end
  else
  begin
    F.InOutFunc := @WindowWrite;
    F.FlushFunc := @WindowWrite;
  end;
  Result := 0;
end;

function WindowClose(var F: TextRec): Integer;
begin
  Result := 0;
  Memory.DisposeBuffer(Pointer(F.BufPtr));
end;

//var
  //DeviceBuffer: TextBuf;

procedure AssignDevice(var T: Text; Screen: TTextDevice);
var
  FilePtr: ^TextRec; { Puntero tipado a nuestra estructura de control }
  DataPtr: PWindowData;
  ABuffer: PTextBuf;
begin
  { Tomamos la dirección de memoria de la variable Text y la tratamos como TextRec }
  FilePtr := @T;
  FillChar(FilePtr^, SizeOf(TextRec), 0);

  Memory.NewBuffer(POinter(ABuffer), objects.LenBufTxtFile);

  FilePtr^.Handle := $FFFF;
  FilePtr^.Mode   := System.fmClosed; //$D7B0: Constante fmClosed clásica de Borland
  FilePtr^.Flags  := System.tfCRLF;   // $01: Dos compatibility flag, for CR+LF line breaks and EOF checks
  FilePtr^.BufSize:= objects.LenBufTxtFile; //TXTBufLen; //SizeOf(TextBuf);
  FilePtr^.BufPos := 0;
  FilePtr^.BufEnd := 0;
  FilePtr^.BufPtr := PAnsiChar(ABuffer); //@DeviceBuffer;
  FilePtr^.OpenFunc := @WindowOpen;
  FilePtr^.InOutFunc:= nil;
  FilePtr^.FlushFunc:= nil;
  FilePtr^.CloseFunc:= @WindowClose;
  //FilePtr^.UserData := //0 only
  FilePtr^.Name := WideString('TURBO_VISION_TERMINAL.TXT');
  //FilePtr^.Buffer := //0 init
  FilePtr^.CodePage := 850;
  FilePtr^.MBCSLength:= 0;
  FilePtr^.MBCSBufPos:= 0;
  //FilePtr^.MBCSBuffer:=0;
  //FilePtr^.UTF16Buffer:= 0;

  DataPtr := PWindowData(@FilePtr^.UserData);
  DataPtr^.Screen := Screen;
end;

procedure RegisterTerminal;
begin
  RTerminal.VmtLink := NativeInt(TTerminal);
  RegisterType(RTerminal);
end;

initialization
  RegisterTerminal;


end.




