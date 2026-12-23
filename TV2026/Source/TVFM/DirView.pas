{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit DirView;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses System.SysUtils, Drivers, Objects, Views, Outline;

type
  TDirectory = class;
  TDirectoryViewer = class;

  PDirectory = TDirectory;
  PDirectoryViewer = TDirectoryViewer;


  TDirectory = class(TVObject)
    sRec          : TSearchRec;
    Dir           : PString;
    SubDirectories: Boolean;
    Children      : PDirectory;
    Next          : PDirectory;
    constructor Init(const ADir: shortString);  reintroduce;
    destructor Done; override;
    procedure Adjust(Expand: Boolean);
    function Expanded: Boolean;
    function GetSubdirectory(I: Integer): PDirectory;
    function GetName: shortString;
    function GetNumSubdirectories: Integer;
  end;

  TDirectoryViewer = class(TOutlineViewer)
    SearchPos, OldFoc: Integer;
    Root: PDirectory;
    LastDir : PDirectory;
    constructor Init(var Bounds: TRect; AHScrollBar, AVScrollBar: PScrollBar;
      ARoot: PDirectory);   reintroduce;
    destructor Done; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Adjust(Node: Pointer; Expand: Boolean); override;
    function GetRoot: Pointer; override;
    function GetNumChildren(Node: Pointer): Integer; override;
    function GetChild(Node: Pointer; I: Integer): Pointer; override;
    function GetText(Node: Pointer): shortString; override;
    function IsExpanded(Node: Pointer): Boolean; override;
    function HasChildren(Node: Pointer): Boolean; override;
    function GetPalette: PPalette; override;
  private
    FarItera : Pointer;
  end;

implementation

uses Memory, App, Equ, Globals, Tools;

type
  PGrpParams = ^TGrpParams;
  TGrpParams = record
    Self  : PDirectoryViewer;
    Lev   : Integer;
    Lns   : Longint;
    Pos   : Integer;
    Flgs  : Word;
    Foc   : Integer;
    SearchStr : shortString;
  end;

var
  CDirectoryViewer : shortString;

{ TDirectory }

constructor TDirectory.Init(const ADir: shortString);
var
  SR: TSearchRec;
  S : shortString;
  sStr : String;
  sDir : DirStr;
begin
  inherited Init;
  sDir := ADir;
  if IsENabledConvertANSIFileNameToOEMPage then
    ConvertOEMPAGEToAnsi(@sDir[1], Length(sDir));              //convert to ansi

  Dir := objects.NewStr(sDir);
  Next := nil;
  Children := nil;

  { See if any subdirectories exist in given directory }
  //ClearSearchRec(SR);
  sStr := String(Dir^);
  //DosError := FindFirst(sStr + '\*.*', tvfaDirectory, SR);
  DosError := SearchFFirst(sStr + '\*.*', tvfaDirectory, SR);
  while DosError = 0 do
  begin
    S := shortString(SR.Name);
    if (SR.Attr and tvfaDirectory <> 0) and (S[1] <> '.') then
    begin
      sRec := SR;
      SearchFClose(SR);
      SubDirectories := True;
      Exit;
    end;
    DosError := SearchFNext(SR); //DosError := FindNext(SR);
  end;
  SearchFClose(SR);

  SubDirectories := False;
end;

destructor TDirectory.Done;
begin
  if Children <> nil then
    Children.Done;
  if Next <> nil then
    Next.Done;
  objects.DisposeStr(Dir);
  inherited Done;
end;

procedure TDirectory.Adjust(Expand: Boolean);
var
  SR: TSearchRec;
  PCur: ^PDirectory;
  S : shortString;
  P : ^PDirectory;
  sStr : String;
begin
  if Expand then
  begin
    PCur := @Children;
    //ClearSearchRec(SR);
    sStr := String(Dir^);
    //DosError := FindFirst(sStr + '\*.*', tvfaDirectory, SR);
    DosError := SearchFFirst(sStr + '\*.*', tvfaDirectory, SR);
    while DosError = 0 do
    begin
      S := shortString(SR.Name);
      if (SR.Attr and tvfaDirectory <> 0) and (S[1] <> '.') then
      begin
        PCur^ := TDirectory.Init(Dir^ + '\' + shortString(SR.Name));

        P := @PCur^;
        PCur := @P^.Next;
        //PCur := PDirectory(P).Next; //PCur := @PCur^.Next;
      end;
      DosError := SearchFNext(SR); //DosError := FindNext(SR);
    end;
    SearchFClose(SR);
    PCur^ := nil;
  end
  else begin
    if Children <> nil then
      Children.Done;
    Children := nil;
  end;
end;

function TDirectory.GetNumSubdirectories: Integer;
var
  I: Integer;
  Cur: PDirectory;
begin
  I := 0;
  Cur := Children;
  while Cur <> nil do
  begin
    Cur := Cur.Next;
    Inc(I);
  end;
  Result := I;
end;

function TDirectory.GetSubdirectory(I: Integer): PDirectory;
var
  Cur: PDirectory;
begin
  Cur := Children;
  while (Cur <> nil) and (I <> 0) do
  begin
    Cur := Cur.Next;
    Dec(I);
  end;
  Result := Cur;
end;

function TDirectory.GetName: shortString;
var
  ADir : DirStr;
  AName: longNameStr;
  AExt : ExtStr;
begin
  FSplit(Dir^, ADir, AName, AExt);
  if (AName = '') and (AExt = '') then
    Result := ADir
  else
    Result := AName + AExt;
end;

function TDirectory.Expanded: Boolean;
begin
  Result := Children <> nil;
end;

{ TDirectoryViewer }

constructor TDirectoryViewer.Init(var Bounds: TRect; AHScrollBar,
  AVScrollBar: PScrollBar; ARoot: PDirectory);
begin
  inherited Init(Bounds, AHScrollBar, AVScrollBar);
  NewBuffer(FarItera, SizeOf(TGrpParams));
  PGrpParams(FarItera).Self := Self;
  Root := ARoot;
  LastDir := Root;
  Update;
  SearchPos := 0;
  OldFoc := 0;
  SetCursor(0, 0);
  ShowCursor;
end;

destructor TDirectoryViewer.Done;
begin
  Root.Done;
  DisposeBuffer(FarItera);
  inherited Done;
end;

  function UpStr(S: shortString): shortString;
  var
    I: Integer;
  begin
    for I := 1 to Length(S) do
      S[I] := UpCase(S[I]);
    Result := S;
  end;


  //FuncResult := ActionFunc(Cur, DataTest, Level, Position, Lines, Flags);
  function doGetGraphParams(Cur, DataTest: Pointer; Level, Position: Integer;
    Lines: LongInt; Flags: Word): Boolean;
  var
    P : PGrpParams;
  begin
    P := PGrpParams(DataTest);
    Result := False;
    if Position = P^.Foc then
    begin
      P^.Lev  := Level;
      P^.Lns  := Lines;
      P^.Flgs := Flags;
      Result  := True;
    end;
  end;

  function DoIsAMatch(Cur, DataTest: Pointer; Level, Position: Integer;
    Lines: LongInt; Flags: Word): Boolean;
  var
    P : PGrpParams;
  begin
    P := PGrpParams(DataTest);
    Result := False;
    if UpStr(Copy(P^.Self.GetText(Cur),1, Length(P^.SearchStr))) = P^.SearchStr then
    begin
      Result := True;
      P^.Pos := Position;
      P^.Lev := Level;
      P^.Lns := Lines;
      P^.Flgs := Flags;
    end;
  end;



procedure TDirectoryViewer.HandleEvent(var Event: TEvent);
var
  Dir: PDirectory;
  Mover: PFileMover;
  Where: TPoint;
  IteraDat : PGrpParams;
  CallRedraw : Boolean;

begin
  inherited HandleEvent(Event);
  if FarItera = nil then Exit;
  CallRedraw := False;

  IteraDat := PGrpParams(Self.FarItera);
  if Event.What = evBroadcast then
  begin
    case Event.Command of
      cmGetCurrentDir:
        begin
          Dir := GetNode(Foc);
          PString(Event.InfoPtr)^ := Dir.Dir^;
          ClearEvent(Event);
        end;
      cmItemDropped:
        begin
          Mover := Event.InfoPtr;
          if MouseInView(Mover.Origin) then
          begin
            ClearEvent(Event);
            MakeLocal(Mover.Origin, Where);
            Dir := GetNode(Where.Y + 1 + Delta.Y);
            DragDropCopy(Mover, Dir.Dir^);
          end;
        end;
      cmFindFile:
        begin
          Foc := PInteger(Event.InfoPtr)^;
          ClearEvent(Event);
          CallRedraw := True;
        end
      else
        Exit;
    end;
  end;

  if (Event.What <> evBroadcast) and (Foc <> OldFoc) then
    SearchPos := 0;

  IteraDat^.Pos := -1;
  case Event.What of
    evKeyDown:
      begin
        if (Event.KeyCode = kbBack) or
	  ((Event.ScanCode <> 0) and
	   (Event.CharCode in ['A'..'Z','a'..'z', '0'..'9'])) then
        begin
          if SearchPos > 0 then
          begin

            IteraDat^.SearchStr := UpStr(GetText(GetNode(Foc)));
            IteraDat^.SearchStr[0] := ansiChar(SearchPos);
          end
          else
            IteraDat^.SearchStr := '';
          if Event.KeyCode = kbBack then
          begin
            if Length(IteraDat^.SearchStr) > 0 then
              Dec(IteraDat^.SearchStr[0])
            else
              Exit;
          end
          else if Length(IteraDat^.SearchStr) < 255 then
          begin
            Inc(IteraDat^.SearchStr[0]);
            IteraDat^.SearchStr[Length(IteraDat^.SearchStr)] := UpCase(Event.CharCode);
          end;
          if FirstThat(@doIsAMatch, IteraDat) <> nil then
          begin
            Focused(IteraDat^.Pos);
            SearchPos := Length(IteraDat^.SearchStr);
            Update;
            DrawView;
          end
          else
            IteraDat^.Pos := -1;
          ClearEvent(Event);
        end;
        if Event.CharCode = '\' then
        begin
          Dir := PDirectory(GetNode(Foc));
          if (not Dir.Expanded) and HasChildren(Dir) then
          begin
            Dir.Adjust(True);
            Update;
            DrawView;
            ClearEvent(Event);
          end;
        end;
      end;
  end;

  IteraDat^.Foc := Foc;
  if (Foc <> OldFoc) or (IteraDat^.Pos <> -1) then
  begin
    if IteraDat^.Pos = -1 then
      FirstThat(@doGetGraphParams, IteraDat);

    SetCursor(Length(GetGraph(IteraDat^.Lev, IteraDat^.Lns, IteraDat^.Flgs)) + SearchPos, Foc - Delta.Y);
    Dir := GetNode(Foc);
    if Dir <> LastDir then
    begin
      LastDir := Dir;
      Message(Desktop, evBroadcast, cmNewDir, Dir.Dir);
    end;
    OldFoc := Foc;

    if CallRedraw then
    begin
      Self.Update;
      App.Application.Redraw;
    end;
  end;
end;

procedure TDirectoryViewer.Adjust(Node: Pointer; Expand: Boolean);
begin
  PDirectory(Node).Adjust(Expand);
end;

function TDirectoryViewer.GetRoot: Pointer;
begin
  Result := Root;
end;

function TDirectoryViewer.GetNumChildren(Node: Pointer): Integer;
begin
  Result := PDirectory(Node).GetNumSubDirectories;
end;

function TDirectoryViewer.GetChild(Node: Pointer; I: Integer): Pointer;
begin
  Result := PDirectory(Node).GetSubdirectory(I);
end;

function TDirectoryViewer.GetText(Node: Pointer): shortString;
begin
  Result := PDirectory(Node).GetName;
end;

function TDirectoryViewer.IsExpanded(Node: Pointer): Boolean;
begin
  Result := PDirectory(Node).Expanded;
end;

function TDirectoryViewer.HasChildren(Node: Pointer): Boolean;
begin
  Result := PDirectory(Node).SubDirectories;
end;

function TDirectoryViewer.GetPalette: PPalette;
const
  NewPal: Pointer = @CDirectoryViewer;
begin
  Result := NewPal;
end;

initialization
  CDirectoryViewer := CPackScroller + #3#8;



end.
