{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit ViewHex;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Drivers, Objects, Memory, Views;

type
  THexViewer = class;
  THexWindow = class;

  PHexViewer = THexViewer;
  PHexWindow = THexWindow;


  THexViewer = class(TScroller)
    FileBuf : Pointer;
    BufSize : int64;
    MaxLines: Integer;
    IsValid : Boolean;
    constructor Init(var Bounds:TRect; AVScrollBar: PScrollBar;
                     const Name: FNameStr); reintroduce;
    destructor Done; override;
    procedure Draw; override;
  end;

  THexWindow = class(TWindow)
    Interior: PHexViewer;
    IsValidFile : Boolean;
    constructor Init(var Bounds: TRect; Filename: FNameStr); reintroduce;
    destructor Done; override;
    procedure SizeLimits(var Min, Max: TPoint); override;
    function GetPalette: PPalette; override;
  end;

implementation

uses MsgBox;

type
  String2 = String[2];

  PByteBuffer = ^TByteBuffer;
  TByteBuffer = array[0..MAX_SIZE_FILE_VIEW-1] of Byte;   //


{ Store hex characters directly into the string location pointed to by P }
{ No bounds checking done! }
procedure AddHexByte(B: Byte; P: Pointer);
type
  P2Char = ^T2Char;
  T2Char = array[0..1] of ansiChar;
var
  sHex : shortString;
begin
  sHex := objects.BH(B);
  P2Char(P)^[0] := sHex[1];
  P2Char(P)^[1] := sHex[2];
end;


{ THexViewer }

constructor THexViewer.Init(var Bounds:TRect; AVScrollBar: PScrollBar;
  const Name: FNameStr);
var
  Msg: shortString;
begin
  inherited Init(Bounds, nil, AVScrollBar);
  GrowMode := gfGrowHiX + gfGrowHiY;
  Options  := Options or ofTileable;
  FileBuf  := nil;
  BufSize  := 0;
  Msg      := '';     { no errors encountered   }

  { open the file }

  FileBuf := FileToBuffer(Name, BufSize, Msg);

  IsValid := FileBuf <> nil;

  { Display any message that was generated }
  if Msg <> '' then
    MessageBox(Msg, nil, mfInformation + mfOKButton);

  MaxLines := BufSize div 16;
  if BufSize mod 16 > 0 then
    Inc(MaxLines);
  SetLimit(0, MaxLines);
end;

destructor THexViewer.Done;
begin
  if (BufSize > 0) and (FileBuf <> nil) then
    Memory.DisposeBuffer(FileBuf);
  inherited Done;
end;

procedure THexViewer.Draw;
const
  VWidth = 76; //69;      { total width of view }
  HStart = 12;       { starting column of hex dump }
  CStart = 61;      { starting column of character dump }
  LineChar = #179;  { vertical line character }
var
  B: TDrawBuffer;
  S: shortString;
  C: Word;
  Offset: DWORD;
  x,y : Byte;
  i,byt: Byte;
  L: array[0..1] of NativeInt;
  Addr : DWord;
begin
  C := GetColor(1);
  for y := 0 to Size.Y-1 do
  begin
    FillChar(S[1], VWidth, 32);
    S[0] := ansiChar(VWidth);
    MoveChar(B, #32, C, Size.X);
    Offset := (Delta.Y + Y) * 16;
    if (Delta.Y + Y) < MaxLines then
    begin
      //L := (Delta.Y + Y) * 16;

      Addr := (Delta.Y + Y) * 16;
      L[0] := Word(TDWord(Addr).DWordHi);
      L[1] := Word(TDWord(Addr).DWordLo);
      //FormatStr(S, '%04x:', L);
      FormatStr(S, '%04x_%04x:', L);
      S[0] := ansiChar(VWidth);
      i := HStart;
      if FileBuf <> nil then
      begin
        for x := 0 to 15 do
        begin
          if Offset + x < BufSize then
          begin
            byt := PByteBuffer(FileBuf)^[Offset+x];
            AddHexByte(byt, @S[i]);
            S[CStart + x] := ansiChar(byt);
            Inc(i,3);
          end;
        end;
      end;
    end;
    S[CStart - 1] := LineChar;
    MoveStr(B, S, C);
    WriteLine(0,Y,Size.X,1,B);
  end;
end;


{ THexWindow }
constructor THexWindow.Init(var Bounds: TRect; Filename: FNameStr);
var
  R: TRect;
  SB: PScrollBar;
begin
  inherited Init(Bounds, Filename, wnNoNumber);
  GetExtent(R);
  SB := StandardScrollBar(sbVertical + sbHandleKeyboard);
  Insert(SB);
  R.Grow(-1,-1);
  Interior := THexViewer.Init(R, SB, Filename);
  Insert(Interior);
  IsValidFile := Interior.IsValid;
end;

destructor THexWindow.Done;
begin
  if Interior <> nil then
    Interior.Done;
  inherited Done;
end;

procedure THexWindow.SizeLimits(var Min, Max: TPoint);
begin
  inherited SizeLimits(Min, Max);
  Max.X := 78;
end;

function THexWindow.GetPalette: PPalette;
const
  MyPal : Pointer = @CPackCyanWindow;
begin
  Result := MyPal;
end;


end.
