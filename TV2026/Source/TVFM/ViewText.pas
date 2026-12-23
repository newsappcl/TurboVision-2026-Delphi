{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit ViewText;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Views;

type
  TLineCollection = class;
  TFileViewer = class;
  TTextWindow = class;

  PLineCollection = TLineCollection;
  PFileViewer = TFileViewer;
  PTextWindow = TTextWindow;

  { TLineCollection }

  TLineCollection = class(TCollection)
    procedure FreeItem(P: Pointer); override;
  end;

  { TFileViewer }

  TFileViewer = class(TScroller)
    FileName : PString;
    FileLines: PCollection;
    IsValid  : Boolean;
    SizeFile : int64;
    OEMConvert : Boolean;
    constructor Init(var Bounds: TRect; AHScrollBar, AVScrollBar: PScrollBar;
      const AFileName: PathStr; const AOEMConvert : Boolean = False); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Draw; override;
    procedure ReadFile(const FName: PathStr);
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure Store(var S: TStream); override;
    function Valid(Command: Word): Boolean; override;
  end;

  { TTextWindow }

  TTextWindow = class(TWindow)
    IsValidFile : Boolean;
    constructor Init(R: TRect; const FileName: PathStr;
                     const AOEMConvert : Boolean = False); reintroduce;
  end;

const
  RFileViewer: TStreamRec = (
     ObjType: 10080;
     VmtLink: 0; //Ofs(TypeOf(TFileViewer)^);
     Load   : @TFileViewer.Load;
     Store  : @TFileViewer.Store;
     Next   : nil
  );
  RTextWindow: TStreamRec = (
     ObjType: 10081;
     VmtLink: 0; //Ofs(TypeOf(TTextWindow)^);
     Load   : @TTextWindow.Load;
     Store  : @TTextWindow.Store;
     Next   : nil
  );

procedure RegisterFViewer;


implementation

uses Drivers, Memory, MsgBox, App;

{ TLineCollection }
procedure TLineCollection.FreeItem(P: Pointer);
begin
  objects.DisposeStr(PString(P));
end;

{ TFileViewer }
constructor TFileViewer.Init(var Bounds: TRect; AHScrollBar,
  AVScrollBar: PScrollBar; const AFileName: PathStr; const AOEMConvert : Boolean = False);
begin
  inherited Init(Bounds, AHScrollbar, AVScrollBar);
  GrowMode  := gfGrowHiX + gfGrowHiY;
  FileName  := nil;
  FileLines := nil;
  OEMConvert:= AOEMConvert;

  ReadFile(AFileName);
end;

constructor TFileViewer.Load(var S: TStream);
var
  FName: PathStr;
begin
  inherited Load(S);
  FileLines:= nil;
  FileName := S.ReadStr;
  S.Read(OEMConvert, SizeOf(Boolean));
  FName    := FileName^;
  ReadFile(FName);
end;

destructor TFileViewer.Done;
begin
  if FileLines <> nil then
    FileLines.Done;
  DisposeStr(FileName);
  inherited Done;
end;

procedure TFileViewer.Draw;
var
  B: TDrawBuffer;
  C: Byte;
  I: Integer;
  S: shortString;
  P: PString;
begin
  C := GetColor(1);
  for I := 0 to Size.Y - 1 do
  begin
    MoveChar(B, ' ', C, Size.X);
    if (FileLines <> nil) and (Delta.Y + I < FileLines.Count) then
    begin
      P := FileLines.At(Delta.Y + I);
      if P <> nil then
        S := Copy(P^, Delta.X + 1, Size.X)
      else
        S := '';
      MoveStr(B, S, C);
    end;
    WriteLine(0, I, Size.X, 1, B);
  end;
end;

procedure TFileViewer.ReadFile(const FName: PathStr);
var
  Msg       : shortString;
  MaxWidth  : Integer;
  FileBuf   : Pointer;
  FileSize  : int64;
  Ofs       : int64;
  iOfs      : DWOrd;
  L         : shortString;
begin
  Msg := '';
  if FileName <> nil then
    objects.DisposeStr(FileName);
  FileName := objects.NewStr(FName, False);

  FileBuf := FileToBuffer(FileName^, FileSize, Msg);
  IsValid := (FileBuf <> nil);

  if FileLines <> nil then
  begin
    FileLines.Done;
    FileLines := nil;
  end;

  if IsValid then
  begin
    FileLines := TLineCollection.Init(5, 5);
    Ofs := 0;
    MaxWidth:= 0;

    while Ofs < FileSize do
    begin
      iOfs := DRIVERS.ScanChar(FileBuf^, Ofs, FileSize, #10);
      if iOFS = $FFFFFF00 then
        Break
      else begin
        TextToLine(FileBuf^, Ofs, iOfs, L);
        if L[Length(L)] = #10 then
          Dec(L[0]);
        if L[Length(L)] = #13 then
          Dec(L[0]);
        if Length(L) > MaxWidth then
          MaxWidth := Length(L);
        FileLines.Insert(objects.NewStr(L, OEMConvert));
        Inc(Ofs, iOfs);
      end;
    end;

    Memory.DisposeBuffer(FileBuf);

    Limit.X := MaxWidth;
    Limit.Y := FileLines.Count;
  end
  else begin
    Limit.X := 0;
    Limit.Y := 0;
  end;
  if Msg <> '' then
    MessageBox(Msg, nil, mfInformation + mfOKButton);
end;

procedure TFileViewer.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  if Enable and (AState and sfExposed <> 0) then
     SetLimit(Limit.X, Limit.Y);
end;

procedure TFileViewer.Store(var S: TStream);
begin
  inherited Store(S);
  S.WriteStr(FileName);
  S.Write(OEMConvert, SizeOf(Boolean));
end;

function TFileViewer.Valid(Command: Word): Boolean;
begin
  Valid := IsValid;
end;

{ TTextWindow }
constructor TTextWindow.Init(R: TRect; const FileName: PathStr;
                             const AOEMConvert : Boolean = False);
var
  FTxtView : PFileViewer;
begin
  inherited Init(R, Filename, wnNoNumber);
  Options := Options or ofTileable;
  GetExtent(R);
  R.Grow(-1, -1);
  FTxtView := TFileViewer.Init(R,
    StandardScrollBar(sbHorizontal + sbHandleKeyboard),
    StandardScrollBar(sbVertical + sbHandleKeyboard), Filename, AOEMConvert);
  Insert(FTxtView);
  IsValidFile := FTxtView.IsValid;
end;

procedure RegisterFViewer;
begin
  RFileViewer.VmtLink := NativeInt(TFileViewer);
  RTextWindow.VmtLink := NativeInt(TTextWindow);

  RegisterType(RFileViewer);
  RegisterType(RTextWindow);
end;

end.
