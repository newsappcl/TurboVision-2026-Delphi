{************************************************}
{                                                }
{   Turbo Vision Demo                            }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit HelpFile;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views;

const
  CHelpColor     : shortString  = #$37#$3F#$3A#$13#$13#$30#$3E#$1E;
  CHelpBlackWhite: shortString  = #$07#$0F#$07#$70#$70#$07#$0F#$70;
  CHelpMonochrome: shortString  = #$07#$0F#$07#$70#$70#$07#$0F#$70;
  CHelpViewer    : shortString  = #6#7#8;
  CHelpWindow    : shortString  = #128#129#130#131#132#133#134#135;

type
  THelpTopic = class;
  THelpIndex = class;
  THelpFile = class;
  THelpViewer = class;
  THelpWindow = class;

  PHelpTopic = THelpTopic;
  PHelpIndex = THelpIndex;
  PHelpFile = THelpFile;
  PHelpViewer = THelpViewer;
  PHelpWindow = THelpWindow;

{ TParagraph }

  PParagraph = ^TParagraph;
  TParagraph = packed record
    Next: PParagraph;
    Wrap: Boolean;
    Size: DWORD;
    Text: record end;
  end;

{ THelpTopic }

  TCrossRef16 = packed record
    Ref: WORD;
    Offset: smallInt;
    Length: Byte;
  end;
  PCrossRefs16 = ^TCrossRefs16;
  TCrossRefs16 = array[1..1000000] of TCrossRef16;


  TCrossRef = packed record
    Ref: DWORD;
    Offset: Integer;
    Length: Byte;
  end;

  PCrossRefs = ^TCrossRefs;
  TCrossRefs = array[1..1000000] of TCrossRef;
  TCrossRefHandler = procedure(var S: TStream; XRefValue: Integer);


  THelpTopic = class(TVObject)
    constructor Init; reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure AddCrossRef(Ref: TCrossRef);
    procedure AddParagraph(P: PParagraph);
    procedure GetCrossRef(I: DWORD; var Loc: TPoint; var Length: Byte;
      var Ref: DWORD);
    function GetLine(Line: DWORD): shortString;
    function GetNumCrossRefs: DWORD;
    function NumLines: DWORD;
    procedure SetCrossRef(I: DWORD; var Ref: TCrossRef);
    procedure SetNumCrossRefs(I: DWORD);
    procedure SetWidth(AWidth: DWORD);
    procedure Store(var S: TStream); override;
  private
    Paragraphs: PParagraph;
    NumRefs: DWORD;
    CrossRefs: PCrossRefs;
    Width: DWORD;
    LastOffset: DWORD;
    LastLine: DWORD;
    LastParagraph: PParagraph;
    function WrapText(var Text; Size: DWORD; var Offset: DWORD;
      Wrap: Boolean): shortString;
  end;

{ THelpIndex }

  PIndexArray = ^TIndexArray;
  TIndexArray = array[0..1048575] of LongInt;

  PContextArray16 = ^TContextArray16;
  TContextArray16 = array[0..16380] of Word;

  PContextArray = ^TContextArray;
  TContextArray = array[0..1048575] of DWORD;


  THelpIndex = class(TVObject)
    constructor Init; reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function Position(I: DWORD): Longint;
    procedure Add(I: DWORD; Val: Longint);
    procedure Store(var S: TStream); override;
  private
    Size: DWORD;
    Used: DWORD;
    Contexts: PContextArray;
    Index: PIndexArray;
    function Find(I: DWORD): DWORD;
  end;

{ THelpFile }


  THelpFile = class(TVObject)
    Stream: PStream;
    Modified: Boolean;
    constructor Init(S: PStream); reintroduce;
    destructor Done; override;
    function GetTopic(I: DWORD): PHelpTopic;
    function InvalidTopic: PHelpTopic;
    procedure RecordPositionInIndex(I: Integer);
    procedure PutTopic(Topic: PHelpTopic);
  private
    Index: PHelpIndex;
    IndexPos: LongInt;
  end;

{ THelpViewer }


  THelpViewer = class(TScroller)
    HFile: PHelpFile;
    Topic: PHelpTopic;
    Selected: DWORD;
    constructor Init(var Bounds: TRect; AHScrollBar,
      AVScrollBar: PScrollBar; AHelpFile: PHelpFile; Context: DWORD); reintroduce;
    destructor Done; override;
    procedure ChangeBounds(var Bounds: TRect); override;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
  end;

{ THelpWindow }


  THelpWindow = class(TWindow)
    constructor Init(HFile: PHelpFile; Context: DWORD); reintroduce;
    function GetPalette: PPalette; override;
  end;

procedure NotAssigned(var S: TStream; Value: Integer);

const
  CrossRefHandler: TCrossRefHandler = NotAssigned;


implementation

uses Memory;

var
  Is16Bits : Boolean = False;

{ THelpTopic }

constructor THelpTopic.Init;
begin
  inherited Init;
  if HelpFile.Is16Bits then
    LastLine := 32767
  else
    LastLine := 2147483647;
end;

constructor THelpTopic.Load(var S: TStream);

  procedure ReadParagraphs;
  var
    I, Size: Integer;
    PP: ^PParagraph;
  begin
    if not HelpFile.Is16Bits then
      S.Read(I, SizeOf(Integer))
    else begin
      TLong(I).LongHi := 0;
      S.Read(TLong(I).LongLo, SizeOf(smallInt));
    end;
    PP := @Paragraphs;
    while I > 0 do
    begin
      if not HelpFile.Is16Bits then
        S.Read(Size, SizeOf(Integer))
      else begin
        TLong(Size).LongHi := 0;
        S.Read(TLong(Size).LongLo, SizeOf(smallInt));
      end;
      Memory.NewBuffer(Pointer(PP^), SizeOf(TParagraph) + Size);
      PP^^.Size := Size;
      S.Read(PP^^.Wrap, SizeOf(Boolean));
      S.Read(PP^^.Text, Size);       //Read bytes
      PP := @PP^^.Next;
      Dec(I);
    end;
    PP^ := nil;
  end;

  procedure ReadCrossRefs;
  var
    CrossRefs16: PCrossRefs16;
    K, NumRefs16 : Word;
  begin
    if not HelpFile.Is16Bits then
      S.Read(NumRefs, SizeOf(DWORD))
    else begin
      TDWord(NumRefs).DWordHi := nullTWord;
      S.Read(TDWord(NumRefs).DWordLo, SizeOf(WORD));
    end;
    Memory.NewBuffer(Pointer(CrossRefs), SizeOf(TCrossRef) * NumRefs);
    if CrossRefs <> nil then
    begin
      if not HelpFile.Is16Bits then
        S.Read(CrossRefs^, SizeOf(TCrossRef) * NumRefs)
      else begin
        NumRefs16 := Word(TDWord(NumRefs).DWordLo);
        Memory.NewBuffer(Pointer(CrossRefs16), SizeOf(TCrossRef16) * NumRefs16);
        S.Read(CrossRefs16^, SizeOf(TCrossRef16) * NumRefs16);

        for K:=1 to NumRefs16 do
        begin
          CrossRefs^[K].Ref := CrossRefs16^[K].Ref;
          CrossRefs^[K].Offset := CrossRefs16^[K].Offset;
          CrossRefs^[K].Length := CrossRefs16^[K].Length;
        end;
        Memory.DisposeBuffer(Pointer(CrossRefs16));
      end;
    end;
  end;

begin
  inherited Load(S);
  ReadParagraphs;
  ReadCrossRefs;
  Width := 0;
  if HelpFile.Is16Bits then
    LastLine := 32767
  else
    LastLine := 2147483647;
end;

destructor THelpTopic.Done;

  procedure DisposeParagraphs;
  var
    P, T: PParagraph;
  begin
    P := Paragraphs;
    while P <> nil do
    begin
      T := P;
      P := P^.Next;
      Memory.DisposeBuffer(Pointer(T));
    end;
  end;

begin
  DisposeParagraphs;
  Memory.DisposeBuffer(Pointer(CrossRefs));
  inherited Done
end;

procedure THelpTopic.AddCrossRef(Ref: TCrossRef);
var
  P: PCrossRefs;
begin
  Memory.NewBuffer(Pointer(P), (NumRefs+1) * SizeOf(TCrossRef));
  if NumRefs > 0 then
  begin
    Move(CrossRefs^, P^, NumRefs * SizeOf(TCrossRef));
    Memory.DisposeBuffer(Pointer(CrossRefs));
  end;
  CrossRefs := P;
  CrossRefs^[NumRefs] := Ref;
  Inc(NumRefs);
end;

procedure THelpTopic.AddParagraph(P: PParagraph);
var
  PP: ^PParagraph;
begin
  PP := @Paragraphs;
  while PP^ <> nil do
    PP := @PP^^.Next;
  PP^ := P;
  P^.Next := nil;
end;

procedure THelpTopic.GetCrossRef(I: DWORD; var Loc: TPoint;
  var Length: Byte; var Ref: DWORD);
var
  OldOffset, CurOffset, Offset, ParaOffset: DWORD;
  P: PParagraph;
  Line: Integer;
begin
  ParaOffset := 0;
  CurOffset := 0;
  OldOffset := 0;
  Line := 0;
  Offset := CrossRefs^[I].Offset;
  P := Paragraphs;
  while ParaOffset+CurOffset < Offset do
  begin
    OldOffset := ParaOffset + CurOffset;
    WrapText(P^.Text, P^.Size, CurOffset, P^.Wrap);
    Inc(Line);
    if CurOffset >= P^.Size then
    begin
      Inc(ParaOffset, P^.Size);
      P := P^.Next;
      if P = nil then
        P := nil;
      CurOffset := 0;
    end;
  end;
  Loc.X := Offset - OldOffset - 1;
  Loc.Y := Line;
  Length := CrossRefs^[I].Length;
  Ref := CrossRefs^[I].Ref;
end;

function THelpTopic.GetLine(Line: DWORD): shortString;
var
  Offset, I: DWORD;
  P: PParagraph;
begin
  if LastLine < Line then
  begin
    I := Line;
    Dec(Line, LastLine);
    LastLine := I;
    Offset := LastOffset;
    P := LastParagraph;
  end
  else
  begin
    P := Paragraphs;
    Offset := 0;
    LastLine := Line;
  end;
  Result := '';
  while (P <> nil) do
  begin
    while Offset < P^.Size do
    begin
      Dec(Line);
      Result := WrapText(P^.Text, P^.Size, Offset, P^.Wrap);
      if Result <> '' then
      begin
        if Result[Length(Result)] = #13 then
          Result := Result + #10;

      end;
      if Line = 0 then
      begin
        LastOffset := Offset;
        LastParagraph := P;
        Exit;
      end;
    end;
    P := P^.Next;
    Offset := 0;
  end;
  Result := '';
end;

function THelpTopic.GetNumCrossRefs: DWORD;
begin
  Result := NumRefs;
end;

function THelpTopic.NumLines: DWORD;
var
  Offset, Lines: DWORD;
  P: PParagraph;
begin
  Offset := 0;
  Lines := 0;
  P := Paragraphs;
  while P <> nil do
  begin
    Offset := 0;
    while Offset < P^.Size do
    begin
      Inc(Lines);
      WrapText(P^.Text, P^.Size, Offset, P^.Wrap);
    end;
    P := P^.Next;
  end;
  Result := Lines;
end;

procedure THelpTopic.SetCrossRef(I: DWORD; var Ref: TCrossRef);
begin
  if I <= NumRefs then CrossRefs^[I] := Ref;
end;

procedure THelpTopic.SetNumCrossRefs(I: DWORD);
var
  P: PCrossRefs;
begin
  if NumRefs = I then Exit;
  Memory.NewBuffer(Pointer(P), I * SizeOf(TCrossRef));
  if NumRefs > 0 then
  begin
    if I > NumRefs then
      Move(CrossRefs^, P^, NumRefs * SizeOf(TCrossRef))
    else
      Move(CrossRefs^, P^, I * SizeOf(TCrossRef));
    Memory.DisposeBuffer(Pointer(CrossRefs));
  end;
  CrossRefs := P;
  NumRefs := I;
end;

procedure THelpTopic.SetWidth(AWidth: DWORD);
begin
  Width := AWidth;
end;

procedure THelpTopic.Store(var S: TStream);

  procedure WriteParagraphs;
  var
    I: DWORD;
    P: PParagraph;
  begin
    P := Paragraphs;
    I := 0;
    while P <> nil do
    begin
      Inc(I);
      P := P^.Next;
    end;
    S.Write(I, SizeOf(DWORD));
    P := Paragraphs;
    while P <> nil do
    begin
      S.Write(P^.Size, SizeOf(DWORD));
      S.Write(P^.Wrap, SizeOf(Boolean));
      S.Write(P^.Text, P^.Size);
      P := P^.Next;
    end;
  end;

  procedure WriteCrossRefs;
  var
    I: DWORD;
  begin
    S.Write(NumRefs, SizeOf(DWORD));
    if @CrossRefHandler = @NotAssigned then
      S.Write(CrossRefs^, SizeOf(TCrossRef) * NumRefs)
    else
      for I := 1 to NumRefs do
      begin
        CrossRefHandler(S, CrossRefs^[I].Ref);
        S.Write(CrossRefs^[I].Offset, SizeOf(DWORD) + SizeOf(Byte));
      end;
  end;

begin
  WriteParagraphs;
  WriteCrossRefs;
end;

function THelpTopic.WrapText(var Text; Size: DWORD;
  var Offset: DWORD; Wrap: Boolean): shortString;
type
  PCArray = ^CArray;
  CArray = array[0..32767] of ansichar;
var
  Line: shortString;
  I: DWORD;
begin
  I := ScanChar(Text, Offset, Size, #13);
  if (I >= Width) and Wrap then
  begin
    I := Offset + Width;
    if I > Size then
      I := Size
    else begin
      while (I > Offset) and not IsBlank(PCArray(@Text)^[I]) do
        Dec(I);
      if I = Offset then
        I := Offset + Width
      else
        Inc(I);
    end;
    if I = Offset then
      I := Offset + Width;
    Dec(I, Offset);
  end;
  TextToLine(Text, Offset, I, Line);
  if Line[Length(Line)] = #13 then
    Dec(Line[0]);
  Inc(Offset, I);
  Result := Line;
end;

{ THelpIndex }

constructor THelpIndex.Init;
begin
  inherited Init;
  Size := 0;
  Contexts := nil;
  Index := nil;
end;

constructor THelpIndex.Load(var S: TStream);
var
  Contexts16: PContextArray16;
  J : DWORD;
begin
  if not HelpFile.Is16Bits then
  begin
    S.Read(Used, SizeOf(DWORD));
    S.Read(Size, SizeOf(DWORD));
  end
  else begin
    TDWord(Used).DWordHi := nullTWord;
    TDWord(Size).DWordHi := nullTWord;
    S.Read(TDWord(Used).DWordLo, SizeOf(WORD));
    S.Read(TDWord(Size).DWordLo, SizeOf(WORD));
  end;
  if Size = 0 then
  begin
    Contexts := nil;
    Index := nil;
  end
  else begin
    Memory.NewBuffer(Pointer(Contexts), SizeOf(DWORD) * Size);
    Memory.NewBuffer(Pointer(Index), SizeOf(DWORD) * Size);
    if not HelpFile.Is16Bits then
    begin
      S.Read(Contexts^, SizeOf(DWORD) * Size);
      S.Read(Index^, SizeOf(DWORD) * Size);
    end
    else begin
      Memory.NewBuffer(Pointer(Contexts16), SizeOf(WORD) * Size);
      S.Read(Contexts16^, SizeOf(WORD) * Size);
      for J:=0 to Size-1 do
        Contexts^[J] := Contexts16^[J];
      S.Read(Index^, SizeOf(DWORD) * Size);
      Memory.DisposeBuffer(Pointer(Contexts16));
    end;
  end;
end;

destructor THelpIndex.Done;
begin
  Memory.DisposeBuffer(Pointer(Index));
  Memory.DisposeBuffer(Pointer(Contexts));
  inherited Done;
end;

function THelpIndex.Find(I: DWORD): DWORD;
var
  Hi, Lo, Pos: Integer;
begin
  Lo := 0;
  if Used > 0 then
  begin
    Hi := Used - 1;
    while Lo <= Hi do
    begin
      Pos := (Lo + Hi) div 2;
      if I > Contexts^[Pos] then
        Lo := Pos + 1
      else
      begin
        Hi := Pos - 1;
        if I = Contexts^[Pos] then
          Lo := Pos;
      end;
    end;
  end;
  Result := Lo;
end;

function THelpIndex.Position(I: DWORD): Longint;
begin
  Result := Index^[Find(I)];
end;

procedure THelpIndex.Add(I: DWORD; Val: Longint);
const
  Delta = 10;
var
  NewSize: Integer;
  Pos: DWORD;

  function Grow(P: Pointer; OldSize, NewSize, ElemSize: Integer): Pointer;
  var
    NewP: PByteArray;
  begin
    Memory.NewBuffer(Pointer(NewP), NewSize * ElemSize);
    if NewP <> nil then
    begin
      if P <> nil then
        Move(P^, NewP^, OldSize * ElemSize);
      FillChar(NewP^[OldSize * ElemSize], (NewSize - Integer(Size)) * ElemSize, $FF);
    end;
    if OldSize > 0 then
      Memory.DisposeBuffer(Pointer(P));
    Result := NewP;
  end;

begin
  Pos := Find(I);
  if (Contexts = nil) or (Contexts^[Pos] <> I) then
  begin
    Inc(Used);
    if Used >= Size then
    begin
      NewSize := (Used + Delta) div Delta * Delta;
      Contexts := Grow(Contexts, Size, NewSize, SizeOf(Contexts^[0]));
      Index := Grow(Index, Size, NewSize, SizeOf(Index^[0]));
      Size := NewSize;
    end;
    if Pos < Used then
    begin
      Move(Contexts^[Pos], Contexts^[Pos + 1], (Used - Pos - 1) * SizeOf(Contexts^[0]));
      Move(Index^[Pos], Index^[Pos + 1], (Used - Pos - 1) * SizeOf(Index^[0]));
    end;
  end;
  Contexts^[Pos] := I;
  Index^[Pos] := Val;
end;

procedure THelpIndex.Store(var S: TStream);
begin
  S.Write(Used, SizeOf(DWORD));
  S.Write(Size, SizeOf(DWORD));
  S.Write(Contexts^, SizeOf(DWORD) * Size); // SizeOf(Contexts^[0]) * Size);
  S.Write(Index^, SizeOf(DWORD) * Size); // SizeOf(Index^[0]) * Size);
end;

{ THelpFile }

const
  MagicHeader : DWORD = $46484246; {'FBHF'}
  Magic3264 : WORD = $3264;

constructor THelpFile.Init(S: PStream);
var
  Magic: DWORD;
  MagicCore : Word;
  bTemp : Boolean;
begin
  Magic := 0;
  S.Seek(0);
  if S.GetSize > SizeOf(DWORD) then
    S.Read(Magic, SizeOf(DWORD));
  if Magic <> MagicHeader then
  begin
    IndexPos := 14;     // original 12 -> old 16 bits help
    S.Seek(IndexPos);
    Index := THelpIndex.Init;
    Modified := True;
  end
  else begin
    S.Read(MagicCore, SizeOf(Word));
    Is16Bits := MagicCore <> Magic3264;
    if not Is16Bits then
      S.Seek(10)      //Stream Position = 10
    else
      S.Seek(8);      //Stream Position = 8 //Read 16bits Help
    S.Read(IndexPos, SizeOf(DWORD));
    S.Seek(IndexPos);

    bTemp := objects.isWin16;
    objects.isWin16 := Is16Bits;
    Index := PHelpIndex(S.Get);
    Modified := False;
    objects.isWin16 := bTemp;
  end;
  Stream := S;
end;

destructor THelpFile.Done;
var
  Magic, Size: Longint;
begin
  if Modified then
  begin
    Stream.Seek(IndexPos);
    Stream.Put(Index);
    Stream.Seek(0);
    Magic := MagicHeader;
    Size := Stream.GetSize - 10; //8;
    Stream.Write(Magic, SizeOf(DWORD));      //0..3
    STream.Write(Magic3264, SizeOf(WORD));   //4..5
    Stream.Write(Size, SizeOf(DWORD));       //6..9
    Stream.Write(IndexPos, SizeOf(DWORD));   //10..13
  end;
  Stream.Done;
  Index.Done;
  inherited Done;
end;

function THelpFile.GetTopic(I: DWORD): PHelpTopic;
var
  Pos: Longint;
  bTemp: Boolean;
begin
  Pos := Index.Position(I);
  if Pos > 0 then
  begin
    Stream.Seek(Pos);
    bTemp := objects.isWin16;
    objects.isWin16 := Is16Bits;
    Result := PHelpTopic(Stream.Get);
    objects.isWin16 := bTemp;
  end
  else
    Result := InvalidTopic;
end;

function THelpFile.InvalidTopic: PHelpTopic;
var
  Topic: PHelpTopic;
  Para: PParagraph;
const
  InvalidStr = #13' No help available in this context.';
  InvalidText: array[1..Length(InvalidStr)] of ansichar = InvalidStr;
begin
  Topic := THelpTopic.Init;
  Memory.NewBuffer(Pointer(Para), SizeOf(TParagraph) + SizeOf(InvalidText));
  Para.Size := SizeOf(InvalidText);
  Para.Wrap := False;
  Para.Next := nil;
  Move(InvalidText, Para.Text, SizeOf(InvalidText));
  Topic.AddParagraph(Para);
  Result := Topic;
end;

procedure THelpFile.RecordPositionInIndex(I: Integer);
begin
  Index.Add(I, IndexPos);
  Modified := True;
end;

procedure THelpFile.PutTopic(Topic: PHelpTopic);
begin
  Stream.Seek(IndexPos);
  Stream.Put(Topic);
  IndexPos := Stream.GetPos;
  Modified := True;
end;

{ THelpViewer }

constructor THelpViewer.Init(var Bounds: TRect; AHScrollBar,
  AVScrollBar: PScrollBar; AHelpFile: PHelpFile; Context: DWORD);
begin
  inherited Init(Bounds, AHScrollBar, AVScrollBar);
  Options := Options or ofSelectable;
  GrowMode := gfGrowHiX + gfGrowHiY;
  HFile := AHelpFile;
  Topic := HFile.GetTopic(Context);
  Topic.SetWidth(Size.X);
  SetLimit(78, Topic.NumLines);
  Selected := 1;
end;

destructor THelpViewer.Done;
begin
  HFile.Done;
  Topic.Done;
  inherited Done;
end;

procedure THelpViewer.ChangeBounds(var Bounds: TRect);
begin
  inherited ChangeBounds(Bounds);
  Topic.SetWidth(Size.X);
  SetLimit(Limit.X, Topic.NumLines);
end;

procedure THelpViewer.Draw;
var
  B: TDrawBuffer;
  Line: shortString;
  I, J, L: Integer;
  KeyCount: DWORD;
  Normal, Keyword, SelKeyword, C: Byte;
  KeyPoint: TPoint;
  KeyLength: Byte;
  KeyRef: DWORD;
begin
  Normal := GetColor(1);
  Keyword := GetColor(2);
  SelKeyword := GetColor(3);
  KeyCount := 0;
  KeyPoint.X := 0;
  KeyPoint.Y := 0;
  Topic.SetWidth(Size.X);

  if Topic.GetNumCrossRefs > 0 then
  begin
    repeat
      Inc(KeyCount);
      Topic.GetCrossRef(KeyCount, KeyPoint, KeyLength, KeyRef);
    until (KeyCount >= Topic.GetNumCrossRefs) or (KeyPoint.Y > Delta.Y);
  end;

  for I := 1 to Size.Y do
  begin
    MoveChar(B, ' ', Normal, Size.X);
    Line := Topic.GetLine(I + Delta.Y);
    MoveStr(B, Copy(Line, Delta.X+1, Size.X), Normal);
    while I + Delta.Y = KeyPoint.Y do
    begin
      L := KeyLength;

      if KeyPoint.X < Delta.X then
      begin
        Dec(L, Delta.X - KeyPoint.X);
        KeyPoint.X := Delta.X;
      end;

      if KeyCount = Selected then
        C := SelKeyword
      else
        C := Keyword;

      for J := 0 to L-1 do
        WordRec(B[KeyPoint.X - Delta.X + J]).Hi := C;

      Inc(KeyCount);

      if KeyCount <= Topic.GetNumCrossRefs then
        Topic.GetCrossRef(KeyCount, KeyPoint, KeyLength, KeyRef)
      else
        KeyPoint.Y := 0;
    end;
    WriteLine(0, I-1, Size.X, 1, B);
  end;
end;

function THelpViewer.GetPalette: PPalette;
const
  P: Pointer = @CHelpViewer;
begin
  Result := P;
end;

procedure THelpViewer.HandleEvent(var Event: TEvent);
var
  KeyPoint, Mouse: TPoint;
  KeyLength: Byte;
  KeyRef: DWORD;
  KeyCount: DWORD;

  procedure MakeSelectVisible;
  var
    D: TPoint;
  begin
    Topic.GetCrossRef(Selected, KeyPoint, KeyLength, KeyRef);
    D := Delta;
    if KeyPoint.X < D.X then
      D.X := KeyPoint.X
    else if KeyPoint.X + KeyLength > D.X + Size.X then
      D.X := KeyPoint.X + KeyLength - Size.X + 1;
    if KeyPoint.Y <= D.Y then
      D.Y := KeyPoint.Y - 1;
    if KeyPoint.Y > D.Y + Size.Y then
      D.Y := KeyPoint.Y - Size.Y;
    if (D.X <> Delta.X) or (D.Y <> Delta.Y) then
      ScrollTo(D.X, D.Y);
  end;

  procedure SwitchToTopic(KeyRef: DWORD);
  begin
    if Topic <> nil then
      Topic.Done;
    Topic := HFile.GetTopic(KeyRef);
    Topic.SetWidth(Size.X);
    ScrollTo(0, 0);
    SetLimit(Limit.X, Topic.NumLines);
    Selected := 1;
    DrawView;
  end;

begin
  inherited HandleEvent(Event);
  case Event.What of
    evKeyDown:
      begin
        case Event.KeyCode of
          kbTab:
            if Topic.GetNumCrossRefs > 0 then
            begin
              Inc(Selected);
              if Selected > Topic.GetNumCrossRefs then Selected := 1;
              MakeSelectVisible;
            end;
          kbShiftTab:
            if Topic.GetNumCrossRefs > 0 then
            begin
              Dec(Selected);
              if Selected = 0 then Selected := Topic.GetNumCrossRefs;
              MakeSelectVisible;
            end;
          kbEnter:
            if Selected <= Topic.GetNumCrossRefs then
            begin
              Topic.GetCrossRef(Selected, KeyPoint, KeyLength, KeyRef);
              SwitchToTopic(KeyRef);
            end;
          kbEsc:
            begin
              Event.What := evCommand;
              Event.Command := cmClose;
              PutEvent(Event);
            end;
        else
          Exit;
        end;
        DrawView;
        ClearEvent(Event);
      end;
    evMouseDown:
      begin
        MakeLocal(Event.Where, Mouse);
        Inc(Mouse.X, Delta.X); Inc(Mouse.Y, Delta.Y);
        KeyCount := 0;
        repeat
          Inc(KeyCount);
          if KeyCount > Topic.GetNumCrossRefs then Exit;
          Topic.GetCrossRef(KeyCount, KeyPoint, KeyLength, KeyRef);
        until (KeyPoint.Y = Mouse.Y+1) and (Mouse.X >= KeyPoint.X) and
          (Mouse.X < KeyPoint.X + KeyLength);
        Selected := KeyCount;
        DrawView;
        if Event.Double then SwitchToTopic(KeyRef);
        ClearEvent(Event);
      end;
    evCommand:
      if (Event.Command = cmClose) and (Owner.State and sfModal <> 0) then
      begin
        EndModal(cmClose);
        ClearEvent(Event);
      end;
  end;
end;

{ THelpWindow }

constructor THelpWindow.Init(HFile: PHelpFile; Context: DWORD);
var
  R: TRect;
  ATitle : shortString;
begin
  if HelpFile.Is16Bits then
    ATitle := 'HELP [Compiled 16-bit]'
  else
    ATitle := 'HELP [Compiled 32/64-bit]';
  R.Assign(0, 0, 50, 18);
  inherited Init(R, ATitle, wnNoNumber);
  Options := Options or ofCentered;
  R.Grow(-2,-1);
  Insert(THelpViewer.Init(R,
    StandardScrollBar(sbHorizontal + sbHandleKeyboard),
    StandardScrollBar(sbVertical + sbHandleKeyboard), HFile, Context));
end;

function THelpWindow.GetPalette: PPalette;
const
  P: Pointer = @CHelpWindow;
begin
  Result := P;
end;

procedure NotAssigned(var S: TStream; Value: Integer);
begin
end;


const
  RHelpTopic: TStreamRec = (
     ObjType: 10000;
     VmtLink: 0; //Ofs(TypeOf(THelpTopic)^);
     Load:    @THelpTopic.Load;
     Store:   @THelpTopic.Store
  );

const
  RHelpIndex: TStreamRec = (
     ObjType: 10001;
     VmtLink: 0; //Ofs(TypeOf(THelpIndex)^);
     Load:    @THelpIndex.Load;
     Store:   @THelpIndex.Store
  );

procedure RegisterHelpFile;
begin
  RHelpTopic.VmtLink := NativeInt(THelpTopic);
  RHelpIndex.VmtLink := NativeInt(THelpIndex);

  RegisterType(RHelpTopic);
  RegisterType(RHelpIndex);
end;

initialization
  RegisterHelpFile;


end.



