{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit FileView;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses System.SysUtils, Drivers, Objects, Views, App, Dialogs, Memory,
  Globals, Equ, Tools, DragDrop;

type
  TFileView = class;

  PFileView = TFileView;

  TFileView = class(TDDList)
    Foc: Integer;
    Dir: PathStr;
    List: PFileList;
    DoneScanning: Boolean;
    Search: TSearchRec;
    constructor Init(var Bounds: TRect; AHScrollBar, AVScrollBar: PScrollBar); reintroduce;
    destructor Done; override;
    procedure HandleEvent(var Event: TEvent); override;
    function SearchForFiles(First: Boolean): Boolean;
    procedure ScanSingleFile(FileName: PathStr);
    function GetPalette : PPalette; override;
    procedure Draw; override;
    function GetText(Item: Integer; MaxLen: Integer): shortString; override;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure PickUpItem(Item: Integer; Where: TPoint); override;
  private
    pDataExeHandle : Pointer;
    DlgWait        : PDialog;
    FileFound      : PString;
    pWatcher       : Pointer;
    Ending         : Boolean;
    procedure doPrivateDraw;
    procedure doShowDlgWait;
    procedure SendScanProgress(const CMD : Word);
    procedure SelectFileFound;
    procedure DoneWatcher;
    procedure RunWatcher;
  end;

const
  CFileView : shortString = #6#6#7#6#3;

implementation

uses MsgBox, Assoc;

type
  TDirectoryWatcher = class;

  PDirectoryWatcher = TDirectoryWatcher;

  PDataAddIfTagged = ^TDataAddIfTagged;
  TDataAddIfTagged = record
    Self    : TFileView;
    NewList : PCollection;
    S       : TSearchRec;
  end;

  PDataExecuteHandle = ^TDataExecuteHandle;
  TDataExecuteHandle = record
    Self    : TFileView;
    ScanInfo: TScanInfo;
    WildCard: longNameStr;
  end;

  TDirectoryWatcher = class(objects.TTVThead)
  private
    FWatchHandle: THandle;
    FDirectory  : shortstring;
    ParentView  : PFileView;
    Waiting     : Boolean;
  protected
    procedure Execute; override;
    procedure DoChangeNotify;
  public
    constructor Create(const ADirectory: shortstring; AView : PFileView); reintroduce;
    destructor Destroy; override;
    procedure WakeUpAndTerminate;
  end;

procedure TDirectoryWatcher.DoChangeNotify;
begin
  message(ParentView, evBroadcast, cmRescan, @FDirectory);
end;

procedure TDirectoryWatcher.Execute;
var
  WaitResult : DWord;
begin
  FWatchHandle := DRIVERS.FWatchDirFirst(FDirectory);
  if FWatchHandle <> INVALID_HANDLE_VALUE then
  begin
    try
      while not Terminated do
      begin
        Waiting := not Waiting;
        WaitResult := DRIVERS.SingleWait(FWatchHandle, 500);
        Waiting := not Waiting;

        if Terminated then
          Break;

        if (WaitResult = TVWAIT_OBJECT_0) then
        begin
          Synchronize(DoChangeNotify);
          if not DRIVERS.FWatchDirNext(FWatchHandle) then
            Break;
        end;
      end;
    finally
      DRIVERS.FWatchDirClose(FWatchHandle);
      FWatchHandle := INVALID_HANDLE_VALUE;
    end;
  end;
end;

constructor TDirectoryWatcher.Create(const ADirectory: shortstring; AView : PFileView);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FDirectory  := ADirectory;
  ParentView  := AView;
  Waiting     := False;
  FWatchHandle := INVALID_HANDLE_VALUE;
end;

destructor TDirectoryWatcher.Destroy;
begin
  inherited Destroy;
end;

procedure TDirectoryWatcher.WakeUpAndTerminate;
begin
  if Waiting then
    DRIVERS.ForceEvent(FWatchHandle);
  Terminate;
end;


{ TFileView }
constructor TFileView.Init(var Bounds: TRect; AHScrollBar,
  AVScrollBar: PScrollBar);
begin
  inherited Init(Bounds, 1, AHScrollBar, AVScrollBar);
  Memory.NewBuffer(pDataExeHandle, SizeOf(TDataExecuteHandle));
  PDataExecuteHandle(pDataExeHandle).Self := Self;
  List := TFileList.Init(30,10);
  Dir := '';
  DoneScanning := True;
  EventMask := EventMask or evIdle;
  Foc := 0;
  DlgWait := nil;
  FileFound := nil;
  Self.MultiSelect := True;
  pWatcher := nil;
  Ending := False;
end;

destructor TFileView.Done;
begin
  if List <> nil then
    List.Done;
  Memory.DisposeBuffer(pDataExeHandle);
  objects.DisposeStr(FileFound);
  Ending := True;
  DoneWatcher;
  inherited Done;
end;

function TFileView.GetPalette: PPalette;
const
  MyPal : Pointer = @CFileView;
begin
  Result := MyPal;
end;

procedure TFileView.Draw;
var
  B: TDrawBuffer;
  C: Word;
begin
  if List.Count = 0 then
  begin
    inherited Draw;
    C := GetColor(1);
    MoveChar(B, ' ', C, Size.X);
    MoveStr(B, RezStrings.Get(sNoFiles), C);
    WriteLine(0, 0, Size.X, 1, B);
  end
  else begin
    doPrivateDraw;
  end;
end;

function TFileView.GetText(Item: Integer; MaxLen: Integer): shortString;
var
  F: PFileRec;
  S: shortString;
  Params: array[0..3] of NativeInt;
  DOpt: Word;
  sExt: ExtStr;
begin
  if Item < List.Count then
  begin
    F := List.At(Item);

    sExt := F.Ext;
    Params[0] := NativeInt(@F.shortName);
    Params[1] := NativeInt(@sExt);


    with ConfigRec do
    begin
      if DisplayFields and $4 <> 0 then
      begin
        if F.Size > 4294967295 then
        begin
          Params[2] := NativeInt(F.Size div 1024);
          FormatStr(S, ' %-8s%-4s  %10d kb', Params);
        end
        else begin
          Params[2] := NativeInt(F.Size);
          FormatStr(S, ' %-8s%-4s  %10d _b', Params);
        end;
      end
      else
        FormatStr(S, ' %-8s%-4s', Params);

      if F.Tagged then
        S[1] := TagChar;

               //DATE                     //TIME
      DOpt := ((DisplayFields and $2) SHR 1) or ((DisplayFields and $8) SHR 2);

      { 0=none, 1=Date, 2=Time, 3=Date and Time }
      if DOpt > 0 then
        S := S + ' ' + FormatDateTime(F.Time, DOpt);

      if (DisplayFields and $1) <> 0 then
        S := S + ' ' + FormatAttr(F.Attr);
    end;

    if Length(S) > MaxLen then
      S[0] := ansiChar(MaxLen);

    if ConfigRec.DisplayCase = 0 then
      LowerCase(S);
    Result := S;
  end
  else
    Result := '';
end;

function TFileView.SearchForFiles(First: Boolean): Boolean;
var
  F: PFileRec;
  S : shortString;
  sStr : String;
  CFiles : Integer;
begin
  DRIVERS.SetAppMaxSpeed(True);
  Result := False;
  if First then
  begin
    S := Dir + '\' + ConfigRec.FileMask;
    sStr := String(S);
    DosError := SearchFFirst(sStr, tvfaAnyFile, Search);

    if DosError = 0 then
    begin
      if Search.Attr and UnwantedFiles = 0 then
      begin
        F := TFileRec.Init(Search);
        List.InsertWithoutSorting(F);
      end;
      doShowDlgWait;
    end;
  end
  else begin
    CFiles := 0;
    repeat
      DosError := SearchFNext(Search);
      if DosError = 0 then
      begin
        if Search.Attr and UnwantedFiles = 0 then
        begin
          F := TFileRec.Init(Search);
          List.InsertWithoutSorting(F);
        end;
        Inc(CFiles);
      end
      else if CFiles > 0 then
      begin
        SendScanProgress(cmScanning);
      end;
    until (DosError <> 0) or (CFiles > 300);
    if DosError = 0 then
      SendScanProgress(cmScanning);
  end;
  if DosError <> 0 then
  begin
    SearchFClose(Search);
    Result := True;  { done searching }

    if DlgWait <> nil then
    begin
      DlgWait.Done;
      DlgWait := nil;
    end;
    DRIVERS.SetAppMaxSpeed(False);
  end;
end;

procedure TFileView.ScanSingleFile(FileName: PathStr);
var
  F: PFileRec;
  sStr : String;
begin
  sStr := String(FileName);
  DosError := SearchFFirst(sStr, tvfaAnyFile, Search);
  if DosError = 0 then
  begin
    if (Search.Attr and UnwantedFiles = 0) then
    begin
      F := TFileRec.Init(Search);
      List.Insert(F);
      SetRange(List.Count);
      DrawView;
    end;
  end;
  SearchFClose(Search);
end;

  procedure doCountBytes(F: PFileRec; DataTest: Pointer);
  var
    pData : PDataExecuteHandle;
  begin
    pData := PDataExecuteHandle(DataTest);
    Inc(pData^.ScanInfo.ScanBytes, F.Size);
  end;

  procedure doReverseTags(F: PFileRec; DataTest: Pointer);
  var
    pData : PDataExecuteHandle;
  begin
    pData := PDataExecuteHandle(DataTest);
    F.Toggle;
    Message(pData^.Self.Owner, evBroadcast, cmTagChanged, F);
  end;

  procedure doClearTags(F: PFileRec; DataTest: Pointer);
  var
    pData : PDataExecuteHandle;
  begin
    pData := PDataExecuteHandle(DataTest);
    if F.Tagged then
    begin
      F.Toggle;
      Message(pData^.Self.Owner, evBroadcast, cmTagChanged, F);
    end;
  end;

  procedure doTagPerCard(F: PFileRec; DataTest: Pointer);
  var
    pData : PDataExecuteHandle;
    Name, CARD : FNameStr;
  begin
    pData := PDataExecuteHandle(DataTest);
    Name := DRIVERS.strUpper(F.LongName + F.Ext);
    CARD := DRIVERS.strUpper(pData^.WildCard);
    if WildCardMatch(Name, CARD) then
    begin
      F.Tagged := True;
      Message(pData^.Self.Owner, evBroadcast, cmTagChanged, F);
    end
    else if F.Tagged then
    begin
      F.Tagged := False;
      Message(pData^.Self.Owner, evBroadcast, cmTagChanged, F);
    end;
  end;


procedure TFileView.HandleEvent(var Event: TEvent);
var
  F       : PFileRec;
  pData   : PDataExecuteHandle;
  Where   : TPoint;
  Mover   : PFileMover;
  R       : TRect;
  PS      : PString;
  CanOpen : Boolean;
begin
  inherited HandleEvent(Event);
  if pDataExeHandle = nil then Exit;
  pData := PDataExecuteHandle(pDataExeHandle);


  if Event.What = evBroadcast then
  begin
    case Event.Command of

      { Scan a new directory, or rescan current directory }
      cmNewDir,
      cmRescan :
        begin
          if Event.Command = cmNewDir then
          begin
            Dir := PString(Event.InfoPtr)^;
            RunWatcher;
          end;
          Owner.Last.DrawView; {Force the frame to redraw }
          DoneScanning := False;
          List.FreeAll;
          DoneScanning := SearchForFiles(True); { search for the first file }
          if (not DoneScanning) and LowMemory then
          begin
            DoneScanning := True;
            Application.OutOfMemory;
          end;
          if DoneScanning then
          begin
            SetRange(List.Count);
            DrawView;
            SendScanProgress(cmScanComplete);
          end;
          if Event.Command = cmNewDir then
            ClearEvent(Event);
        end;

      { Mark the current file as tagged }
      cmListItemSelected:
        begin
          if List.Count > 0 then
          begin
            F := List.At(Focused);
            CanOpen := Self.IsEnterSel;

            if CanOpen then
              CanOpen := Message(Owner, evCommand, cmOpenFile, F) <> nil;

            if not CanOpen then
            begin
              F.Toggle;
              Message(Owner, evBroadcast, cmTagChanged, F);
            end;
            //DrawView;
            ClearEvent(Event);
          end;
        end;

      { Reorder and redraw the list since the sort order may have changed }
      cmRefreshDisplay:
        begin
          PFileList(List).Reorder;
          App.Application.Redraw;
          if FileFound <> nil then
          begin
            SelectFileFound;
            objects.DisposeStr(FileFound);
          end;
        end;

      cmItemDropped:
        begin
          Mover := Event.InfoPtr;
          Desktop.MakeGlobal(Mover.Origin, Where);
          if MouseInView(Where) then
          begin
            ClearEvent(Event);
            DragDropCopy(Mover, Dir);
          end;
        end;

      cmFileFound:
        begin
          PS := PString(Event.InfoPtr);
          FileFound := objects.NewStr(PS^, False);
          ClearEvent(Event);
          if DoneScanning then  //then search same dir
          begin
            message(Self, evBroadcast, cmRefreshDisplay, nil);
          end;
        end;

    end; { case }
  end;

  if Event.What = evIdle then
  begin
    if not DoneScanning then
    begin
      DoneScanning := SearchForFiles(False);
      if DoneScanning then
      begin
        SetRange(List.Count);
        DrawView;
        SendScanProgress(cmScanComplete);
        Message(Self, evBroadcast, cmRefreshDisplay, nil);
      end;
    end;
  end;

  if Event.What = evCommand then
  begin
    case Event.Command of
      cmReverseTags : List.ForEach(@doReverseTags, pData);
      cmClearTags: List.ForEach(@doClearTags, pData);
      cmTagPerCard:
        begin
          R.Assign(0,0,35,8);
          R.Move((Desktop.Size.X - R.B.X) div 2, (Desktop.Size.Y - R.B.Y) div 2);
          pData^.WildCard := '*.*';
          if InputBoxRect(R, 'Tag per wildcard', 'Wildcard', pData^.WildCard, 32) = cmOK then
          begin

            UpperCase(pData^.WildCard);
            List.ForEach(@doTagPerCard, pData);
          end;
        end;
      else Exit;
    end;
    DrawView;
    ClearEvent(Event);
  end;
end;

{$WARN SYMBOL_PLATFORM OFF}
{$WARN SYMBOL_DEPRECATED OFF}
  function doCloneFileRec(Orig: PFileRec; P : PDataAddIfTagged): PFileRec;
  var
    SName       : String;
    sShortExt   : objects.ExtStr;
    FN          : FNameStr;
    sWide       : TArray<System.Char>;
    Size        : Integer;
  begin
    DRIVERS.ClearSearchRec(P^.S);
    SName := String(Orig.LoadName);
    P^.S.Name := SName;
    P^.S.Attr := Orig.Attr;
    P^.S.Size := Orig.Size;
    P^.S.Time := Orig.Time;

    sWide := sName.ToCharArray;
    Size := Length(sWide)*SizeOf(System.Char);
    Move(sWide[0], P^.S.FindData.cFileName[0], Size);
    setLength(sWide, 0);

    sShortExt := Orig.Ext;
    FN := Orig.ShortName + sShortExt;
    sName := String(FN);

    sWide := sName.ToCharArray;
    Size := Length(sWide)*SizeOf(System.Char);

    if Size > ((Length(P^.S.FindData.cAlternateFileName)-1) * SizeOf(System.Char)) then
      Size := ((Length(P^.S.FindData.cAlternateFileName)-1) * SizeOf(System.Char));
    Move(sWide[0], P^.S.FindData.cAlternateFileName[0], Size);

    Result := TFileRec.Init(P^.S);
    DRIVERS.ClearSearchRec(P^.S);
    setLength(sWide, 0);
  end;
{$WARN SYMBOL_DEPRECATED ON}
{$WARN SYMBOL_PLATFORM ON}

  procedure doAddIfTagged(FileRec: PFileRec; DataTest : Pointer);
  var
    P : PDataAddIfTagged;
  begin
    P := PDataAddIfTagged(DataTest);
    if FileRec.Tagged then
      P^.NewList.Insert(doCloneFileRec(FileRec, P));
  end;


procedure TFileView.PickUpItem(Item: Integer; Where: TPoint);
var
  R: TRect;
  Mover: PMover;
  E: TEvent;
  Min, Max: TPoint;
  F: PFileRec;
  PData : PDataAddIfTagged;
begin
  Memory.NewBuffer(Pointer(pData), SizeOf(TDataAddIfTagged));
  pData^.NewList := TCollection.Init(10, 5);

  F := List.At(Item);  { are we dragging the tagged files? }
  if F.Tagged then
    List.ForEach(@doAddIfTagged, pData)
  else
    pData^.NewList.Insert(doCloneFileRec(F, pData));

  Dec(Where.Y);
  Mover := TFileMover.Init(Where, Dir, pData^.NewList);
  Inc(Where.Y);
  Desktop.Insert(Mover);
  Desktop.GetExtent(R);

  E.What := evMouseDown;
  E.Where := Where;
  Min := Mover.Size;
  Max := Min;
  Mover.DragView(E, dmDragMove, R, Min, Max);
  Message(Desktop, evBroadcast, cmItemDropped, Mover);
  Mover.Done;
  pData^.NewList.Done;
  Memory.DisposeBuffer(Pointer(pData));
end;

procedure TFileView.SetState(AState: Word; Enable: Boolean);

  procedure ShowScrollBar(SBar: PScrollBar);
  begin
    if (SBar <> nil) then
      if GetState(sfActive + sfSelected) then
        SBar.Show
      else
        SBar.Hide;
  end;

begin
  inherited SetState(AState, Enable);
  if AState and (sfActive + sfSelected) <> 0 then
  begin
    ShowScrollBar(HScrollBar);
    ShowScrollBar(VScrollBar);
  end;
end;

//CFileView : shortString      = #6#6#7#6#1;
//CPackListViewer: shortString = #26#26#27#28#29;

procedure TFileView.doPrivateDraw;
var
  I, J, Item: Integer;
  NormalColor, SelectedColor, FocusedColor, TagColor, Color: Word;
  ColWidth, CurCol, Indent: Integer;
  B: TDrawBuffer;
  Text: ShortString;
  SCOff: Byte;
begin
  if State and (sfSelected + sfActive) = (sfSelected + sfActive) then
  begin
    NormalColor := GetColor(1);
    SelectedColor := GetColor(4);
  end
  else
  begin
    NormalColor := GetColor(2);
    SelectedColor := GetColor(4);
  end;
  FocusedColor := GetColor(3);
  TagColor := GetColor(5);
  if TagColor = NormalColor then
    TagColor := GetColor(6);

  if HScrollBar <> nil then
    Indent := HScrollBar.Value
  else
    Indent := 0;
  ColWidth := Size.X div NumCols + 1;
  for I := 0 to Size.Y - 1 do
  begin
    for J := 0 to NumCols - 1 do
    begin
      Item := J * Size.Y + I + TopItem;
      CurCol := J * ColWidth;
      if (State and (sfSelected + sfActive) = (sfSelected + sfActive)) and
        (Focused = Item) and (Range > 0) then
      begin
        Color := FocusedColor;
        SetCursor(CurCol + 1, I);
        SCOff := 0;
      end
      else if (Item < Range) and IsSelected(Item) then
      begin
        Color := SelectedColor;
        SCOff := 2;
      end
      else begin
        Color := NormalColor;
        SCOff := 4;
      end;
      MoveChar(B[CurCol], ' ', Color, ColWidth);
      if Item < Range then
      begin
        Text := GetText(Item, ColWidth + Indent);
        if (Color = NormalColor) and (Text[1] = TagChar) then
          Color := TagColor;

        Text := Copy(Text, Indent, ColWidth);
        MoveStr(B[CurCol + 1], Text, Color);
        if ShowMarkers then
        begin
          WordRec(B[CurCol]).Lo := Byte(SpecialChars[SCOff]);
          WordRec(B[CurCol + ColWidth - 2]).Lo := Byte(SpecialChars[SCOff + 1]);
        end;
      end;
      MoveChar(B[CurCol + ColWidth - 1], #179, GetColor(5), 1);
    end;
    WriteLine(0, I, Size.X, 1, B);
  end;
end;

procedure TFileView.doShowDlgWait;
var
  Spath: FNameStr;
  sMsg : shortString;
  Params : array[0..0] of NativeInt;
begin
  Exit;
  if DlgWait <> nil then Exit;
  Spath := Dir + '\' + ConfigRec.FileMask;
  Params[0] := NativeInt(@Spath);

  FormatStr(sMsg, RezStrings.Get(sScanning), Params);
  DlgWait := WaitDialog(sMsg);
  Desktop.Insert(DlgWait);

  App.Application.Redraw; //force redraw screen
end;

procedure TFileView.SendScanProgress(const CMD : Word);
var
  pData : PDataExecuteHandle;
begin
  pData := PDataExecuteHandle(pDataExeHandle);
  pData^.ScanInfo.ScanCount := List.Count;
  pData^.ScanInfo.ScanBytes := 0;
  List.ForEach(@doCountBytes, pData);
  Message(Owner, evBroadcast, CMD, @pData^.ScanInfo);
end;

  function doMatchFound(F : PFileRec; DataTest : Pointer) : Boolean;
  var
    PS : PString;
  begin
    PS := PString(DataTest);
    Result := F.LoadName = PS^;
  end;

procedure TFileView.SelectFileFound;
var
  F : PFileRec;
  Indx : Integer;
begin
  F := List.FirstThat(@doMatchFound, FileFound);
  Indx := List.IndexOf(F);

  FocusItem(Indx);
  if not F.Tagged then
    SelectItem(Indx);

  PView(Self).Select;
end;

procedure TFileView.DoneWatcher;
var
  PW : PDirectoryWatcher;
begin
  if pWatcher <> nil then
  begin
    PW := PDirectoryWatcher(pWatcher);
    PW.WakeUpAndTerminate;
    if Ending then
      objects.WaitTime(200);
    pWatcher := nil;
  end;
end;

procedure TFileView.RunWatcher;
var
  PW : PDirectoryWatcher;
begin
  DoneWatcher;
  PW := TDirectoryWatcher.Create(Self.Dir, Self);
  pWatcher := PW;
  PW.Start;
end;


end.
