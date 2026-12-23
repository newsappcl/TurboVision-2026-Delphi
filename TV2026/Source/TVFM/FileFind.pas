{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit FileFind;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects;

type
  TMaskStr = FNameStr;

  TSearchCriteria = record
    StartDir: PathStr;
    Mask: TMaskStr;         { mask to match against }
  end;

var
  XFer: TSearchCriteria;

procedure BeginSearch(const InitDir : PathStr; const APartentView : TVObject);

implementation

uses System.SysUtils, Drivers, Memory, Views, Dialogs,
     App, Equ, Globals, Tools, DragDrop, MsgBox, TreeWin,
     DirView, FileView;

type
  TFilesBox = class;
  TSearchDialog = class;

  PFilesBox = TFilesBox;
  PSearchDialog = TSearchDialog;


  PStackEntry = ^TStackEntry;
  TStackEntry = record
    Search: TSearchRec;
    Dir   : PString;
    Prev  : PStackEntry;
    First : Boolean;
    DoneWithFiles: Boolean;
  end;

  TCountRec = packed record
    FileCount   : NativeInt;
    DirCount    : NativeInt;
    H, M, S     : NativeInt;
  end;


  TFilesBox = class(TListBox)
    function GetText(Item: Integer; MaxLen: Integer): shortString; override;
  end;

  TSearchDialog = class(TDialog)
    Mask          : TMaskStr;
    CountRec      : TCountRec;
    Stack         : PStackEntry;
    Button        : PButton;
    Params        : PParamText;
    StaticP       : PStaticText;
    FilesBox      : PFilesBox;
    LenParentDir  : Byte;
    ParentTreeWin : PTreeWindow;
    ListFileFound : PCollectionFileFound;
    FOpenPath     : TArray<FNamesTR>;
    InitTime      : Double;
    PathSearch    : PathStr;
    ExtMask       : longExtStr;
    constructor Init(var Criteria: TSearchCriteria; AParentTreeWin : PTreeWindow); reintroduce;
    destructor Done; override;
    procedure HandleEvent(var Event: TEvent); override;
    function GetNextFile: PathStr;
    procedure DisposeStack;
    procedure ChangeButton;
  private
    procedure GetMoreRecursiveNodes(Node : Pointer; var mCount : Integer);
    procedure OpenFileFolder(pFile : PFileFind);
    function CreateList(const AFoc : Integer) : PFileList;
    procedure doCopyFiles(const CopyCount : Integer);
    procedure doDeleteFiles(const DeleteCount : Integer);
    procedure doMaskDelFile(const Index : Integer);
    procedure ProcSaveListPathFile;
    procedure CleanUpDelFiles;
    procedure doSaveListFile(PathFile : FNameStr);
  end;



{ TFilesBox }
function TFilesBox.GetText(Item: Integer; MaxLen: Integer): shortString;
var
  P : PFileFind;
begin
  if Item < List.Count then
  begin
    P := PFileFind(List.At(Item));
    Result := P.EllipsisFN;
  end
  else
    Result := '';
end;


{ TSearchDialog }
constructor TSearchDialog.Init(var Criteria: TSearchCriteria; AParentTreeWin : PTreeWindow);
var
  R           : TRect;
  vSB         : PScrollBar;
  sStatic     : shortString;
  TextData    : array[0..1] of NativeInt;
  sPath       : ShortString;
  sFormat     : shortString;
  sParams     : shortString;
  lDisp       : Byte;
  iPos        : Byte;
  Dir         : PathStr;
  FN          : longNameStr;
  Ext         : longExtStr;
begin
  R.Assign(0,0,60,18);
  inherited Init(R, 'File Search');
  Options := Options or ofCentered;

  InitTime := DRIVERS.NowDateTime;

  ParentTreeWin := AParentTreeWin;
  FillChar(CountRec, SizeOf(TCountRec), 0);


  sFormat := 'Search Mask         : %s'#13'Starting from       : %s';
  iPos := DRIVERS.Scan(sFormat, Length(sFormat), #13);
  sPath := Copy(sFormat, iPos + 1, Length(sFormat)- iPos - 2);
  lDisp := 58 - Length(sPath) - 2;

  sPath := Criteria.StartDir;
  if sPath[Length(sPath)] = '\' then
    Dec(sPath[0]);

  PathSearch := sPath;

  FOpenPath := DRIVERS.getOpenPath(sPath);

  LenParentDir := Length(sPath);
  sPath := DRIVERS.TextEllipsis(sPath, lDisp, TE_Path);

  TextData[0] := NativeInt(@Criteria.Mask);
  TextData[1] := NativeInt(@sPath);
  FormatStr(sStatic, sFormat, TextData);

  R.Assign(2,2,58,4);
  StaticP := TStaticText.Init(R, sStatic);
  Insert(StaticP);

  sParams := 'Files found         : %d'#13+
             'Directories searched: %d'#13+
             #5'Time: %2d:%02d:%02d';

  R.Assign(2,4,53,7);
  Params := TParamText.Init(R, sParams, 5);
  Insert(Params);
  Params.SetData(CountRec);

  R.Assign(57,8,58,14);
  vSB := TScrollBar.Init(R);
  Insert(vSB);

  ListFileFound := TCollectionFileFound.Init(20, 5); //lista con Path File Founds

  R.Assign(2,8,57,14);
  FilesBox := TFilesBox.Init(R, 1, vSB);

  FilesBox.NewList(ListFileFound);

  //FilesBox.NewList(TTextCollection.Init(20,5));

  Insert(FilesBox);
  R.Assign(2,7,20,8);
  Insert(TLabel.Init(R, '~F~iles list', FilesBox));

  R.Assign(0,15,10,17);
  Button := TButton.Init(R, '~C~ancel', cmStopSearch, bfDefault);
  Button.Options := Button.Options or ofCenterX;
  Insert(Button);

  Mask := Criteria.Mask;

  { initialize the first entry on the stack }
  Memory.NewBuffer(Pointer(Stack), SizeOf(TStackEntry));
  with Criteria do
    if StartDir[Length(StartDir)] = '\' then Dec(StartDir[0]);
  Stack^.Dir := objects.NewStr(Criteria.StartDir);
  Stack^.Prev := nil;
  Stack^.First := True;
  Stack^.DoneWithFiles := False;

  FSplit(Mask, Dir, FN, Ext);
  ExtMask := strUpper(Ext);
  if ExtMask = '.' then
    ExtMask := '';
  if Pos(shortString('*'), ExtMask) > 0 then
    ExtMask := '';

  DRIVERS.SetAppMaxSpeed(True);
end;

procedure TSearchDialog.DisposeStack;
var
  SE: PStackEntry;
begin
  if Stack <> nil then
  repeat
    SE := Stack^.Prev;
    objects.DisposeStr(Stack^.Dir);

    SearchFClose(STack^.Search);

    Memory.DisposeBuffer(Pointer(Stack));
    Stack := SE;
  until Stack = nil;
end;

destructor TSearchDialog.Done;
begin
  DisposeStack;
  FilesBox.NewList(nil); //Aqui destruye ListFileFound
  //ListFileFound.Done;
  inherited Done;
end;

function TSearchDialog.GetNextFile: PathStr;
var
  S : shortString;
  sStr : String;
begin
  with Stack^ do
  begin
    if First then
    begin
      First := False;
      if Dir <> nil then
        S := Dir^ + '\' + Mask
      else begin
        if Mask = '' then
        begin
          Result := '';
          Exit;
        end;
      end;
      sStr := String(S);
      DosError := SearchFFirst(sStr, tvfaAnyFile, Search);
    end
    else
      DosError := SearchFNext(Search);
    if DosError = 0 then
      Result := shortString(Search.Name)
    else begin
      Result := '';
      SearchFClose(Search);
    end;
  end;
end;

procedure TSearchDialog.HandleEvent(var Event: TEvent);
var
  NextItem  : PathStr;
  PopStack  : Boolean;
  SE        : PStackEntry;
  FileName  : FNameStr;
  EllipsisFN: FNameStr;
  S         : shortString;             //
  PFind     : PFileFind;
  sStr      : String;
  SCount    : Integer;
  RegFile   : Boolean;
begin
  inherited HandleEvent(Event);
  if (Event.What = evCommand) and (Event.Command = cmStopSearch) then
  begin
    DisposeStack;
    ChangeButton;
    ClearEvent(Event);
  end;
  if (Event.What = evBroadcast) then
  begin
    case Event.Command of
      cmClose:
        begin
          Event.What := evCommand;
          Event.InfoPtr := Pointer(Self);
          PutEvent(Event);
          ClearEvent(Event);
          DRIVERS.SetAppMaxSpeed(False);
        end;
      cmListItemSelected:
        begin
          if (Event.InfoPtr <> nil) and (FilesBox = PFilesBox(Event.InfoPtr)) then
          begin
            PFind := ListFileFound.At(FilesBox.Focused);
            if PFind <> nil then
            begin
              PFind.OpenPath;
              OpenFileFolder(PFind);
            end;
            ClearEvent(Event);
          end;
        end;
      cmCopyFile:
        begin
          doCopyFiles(-1);
          ClearEvent(Event);
        end;
      cmCopyAllFiles:
        begin
          doCopyFiles(FilesBox.List.Count);
          ClearEvent(Event);
        end;
      cmDeleteFile:
        begin
          doDeleteFiles(-1);
          ClearEvent(Event);
        end;
      cmDeleteAllFiles:
        begin
          doDeleteFiles(FilesBox.List.Count);
          ClearEvent(Event);
        end;
      cmDeleteFoundFile:
        begin
          doMaskDelFile(Integer(Event.InfoPtr));
          ClearEvent(Event);
        end;
      cmSaveListFileFound:
        begin
          ProcSaveListPathFile;
          ClearEvent(Event);
        end;
    end;
  end;

  if (Event.What = evIdle) and (Stack <> nil) then
  begin
    SCount := 0;
    repeat
      PopStack := False;

      if Stack^.DoneWithFiles then
      begin
        if Stack^.First then
        begin
          Stack^.First := False;
          S := Stack^.Dir^ + '\*.*';
          sStr := String(S);
          DosError := SearchFFirst(sStr, tvfaDirectory, Stack^.Search);

          S := shortString(Stack^.Search.Name);
          while (DosError = 0) and (S[1] = '.') do
          begin
            DosError := SearchFNext(Stack^.Search);
            if DosError = 0 then
              S := shortString(Stack^.Search.Name);
          end;
        end
        else
          DosError := SearchFNext(Stack^.Search);

        if (DosError <> 0) then
        begin
          PopStack := True;
          SearchFClose(Stack^.Search);
        end         //The stack moves only when it encounters directories.
        else if (Stack^.Search.Attr and tvfaDirectory) <> 0 then
        begin
          Memory.NewBuffer(Pointer(SE), SizeOf(TStackEntry));
          SE^.Prev := Stack;
          SE^.First := True;
          SE^.Dir := objects.NewStr(Stack^.Dir^ + '\' + shortString(Stack^.Search.Name));
          SE^.DoneWithFiles := False;
          Stack := SE;
        end;
        Inc(SCount);
      end
      else begin { not DoneWithFiles }
        NextItem := GetNextFile;
        if NextItem <> '' then
        begin
          if Stack^.Search.Attr <> tvfaDirectory then
          begin
            RegFile  := True;
            FileName := Stack^.Dir^ + '\' + NextItem;
            if ExtMask <> '' then
              RegFile := isFSameExt(FileName, ExtMask); //check same extension

            if RegFile then
            begin
              EllipsisFN := Copy(FileName, LenParentDir+1, Length(FileName) - LenParentDir + 1);
              EllipsisFN := DRIVERS.TextEllipsis(FileName, 52, TE_Path);

              PFind := TFileFind.Init(FileName, EllipsisFN, Stack^.Search);
              ListFileFound.Insert(PFind);

              GetTimeFrom(DeltaTime(InitTime), CountRec.H, CountRec.M, CountRec.S);
              Inc(CountRec.FileCount);
              Inc(SCount);
            end;
          end;
        end
        else begin
          Stack^.DoneWithFiles := True;
          Stack^.First := True;
        end;
      end;

      if PopStack then
      begin
        SE := Stack^.Prev;
        objects.DisposeStr(Stack^.Dir);
        Memory.DisposeBuffer(Pointer(Stack));
        GetTimeFrom(DeltaTime(InitTime), CountRec.H, CountRec.M, CountRec.S);
        Inc(CountRec.DirCount);
        Stack := SE;
      end;
    until (Stack = nil) or (SCount > 150); // <--- LÍMITE DE RÁFAGA
    FilesBox.SetRange(FilesBox.List.Count);
    FilesBox.FocusItem(FilesBox.List.Count);
    Params.SetData(CountRec);

    if Stack = nil then
      ChangeButton;  { done searching }
    App.Application.Redraw;
  end;
end;

procedure TSearchDialog.ChangeButton;
var
  R : TRect;
begin
  DRIVERS.SetAppMaxSpeed(False);
  Button.Done;

  if ListFileFound.Count = 0 then
  begin
    R.Assign(24, 15, 34, 17);
    Button := TButton.Init(R, '~C~lose', cmClose, bfBroadcast);
    Button.Options := Button.Options or ofCenterX;
    Insert(Button);
  end
  else begin
    Self.GetBounds(R);
    R.ADD(0, 0, 0 , 2);
    Self.SetBounds(R);
    App.Application.Redraw;

    R.Assign(27, 17, 36, 19);
    Button := TButton.Init(R, '~C~lose', cmClose, bfBroadcast);
    Insert(Button);

    R.Assign(1, 15, 15, 17);
    Button := TButton.Init(R, '~D~elete All', cmDeleteAllFiles, bfBroadcast);
    Insert(Button);

    R.Assign(15, 15, 25, 17);
    Button := TButton.Init(R, 'Del~e~te', cmDeleteFile, bfBroadcast);
    Insert(Button);

    R.Assign(25, 15, 38, 17);
    Button := TButton.Init(R, '~S~ave List', cmSaveListFileFound, bfBroadcast);
    Insert(Button);


    R.Assign(38, 15, 46, 17);
    Button := TButton.Init(R, 'C~o~py', cmCopyFile, bfBroadcast);
    Insert(Button);

    R.Assign(46, 15, 58, 17);
    Button := TButton.Init(R, 'Copy ~A~ll', cmCopyAllFiles, bfBroadcast);
    Insert(Button);

    FilesBox.FocusItem(0);
    FilesBox.Select;
  end;
end;

procedure TSearchDialog.GetMoreRecursiveNodes(Node : Pointer; var mCount : Integer);
var
  D : PDirectoryViewer;
  I, CountChild : Integer;
  NodeChild : Pointer;
begin
  D := ParentTreeWin.DirView;
  if D.IsExpanded(Node) then
  begin
    CountChild := D.GetNumChildren(Node);
    for I:=0 to CountChild-1 do
    begin
      Inc(mCount);
      NodeChild := D.GetChild(Node, I);
      if D.IsExpanded(NodeChild) then
        GetMoreRecursiveNodes(NodeChild, mCount);
    end;
  end;
end;

procedure TSearchDialog.OpenFileFolder(pFile : PFileFind);
var
  D         : PDirectoryViewer;
  FV        : PFileView;
  Node      : Pointer;
  NodeChild : Pointer;
  iPos      : Integer;
  Count     : Integer;
  J         : Integer;
  CountChild: Integer;
  iFocus    : Integer;
  sDir      : FNameStr;
  DirChild  : FNameStr;
  mCount    : Integer;
begin
  D := ParentTreeWin.DirView;
  FV:= ParentTreeWin.FileView;
  Node := D.GetNode(D.Foc);
  if not D.IsExpanded(Node) then
    D.Adjust(Node, True);

  iPos := Length(FOpenPath);
  iFocus := D.Foc;

  D.Focused(iFocus);
  message(D, evBroadcast, cmFindFile, @iFocus);

  Count:= Length(pFile.FollowPath);
  while (iPos < Count-1) and (D.HasChildren(Node)) do
  begin
    sDir := pFile.FollowPath[iPos];
    CountChild := D.GetNumChildren(Node);
    for J:=0 to CountChild-1 do
    begin
      NodeChild := D.GetChild(Node, J);
      Inc(iFocus);
      if NodeChild <> nil then
      begin
        DirChild := D.GetText(NodeChild);
        if DirChild = sDir then
        begin
          Node := NodeChild;
          if not D.IsExpanded(Node) then
            D.Adjust(Node, True);
          message(D, evBroadcast, cmFindFile, @iFocus);
          Break;
        end
        else begin
          mCount := 0;
          GetMoreRecursiveNodes(NodeChild, mCount);
          Inc(iFocus, mCount);
        end;
      end;
    end;
    Inc(iPOs);
  end;
  message(FV, evBroadcast, cmFileFound, @pFile.FollowPath[iPos]);
  message(Self, evBroadcast, cmClose, nil);
end;

function TSearchDialog.CreateList(const AFoc : Integer) : PFileList;
var
  PFind : PFileFind;
  F     : PFileRec;
  I     : Integer;
begin
  Result := TFileList.Init(10, 5);
  if AFoc = -1 then
  begin
    PFind      := ListFileFound.At(FilesBox.Focused);
    F          := TFileRec.Init(PFind.PathFile, PFind.Search);
    F.Tagged   := True;
    F.LoadName := PFind.PathFile;
    F.Index    := FilesBox.Focused;
    Result.InsertWithoutSorting(F);
  end
  else begin
    for I:=0 to ListFileFound.Count-1 do
    begin
      PFind      := ListFileFound.At(I);
      F          := TFileRec.Init(PFind.PathFile, PFind.Search);
      F.Tagged   := True;
      F.LoadName := PFind.PathFile;
      F.Index    := I;
      Result.InsertWithoutSorting(F);
    end;
  end;
end;

procedure TSearchDialog.doCopyFiles(const CopyCount : Integer);
var
  FL    : PFileList;
  Params: NativeInt;
  Msg   : shortString;
begin
  ShowWaitBox;
  FL := CreateList(CopyCount);
  Tools.HandleFileCopyToPaste('', FL, SElf.FilesBox.Focused);

  Params := NativeInt(FL.Count);
  FL.Done;

  KillWaitBox;

  FormatStr(Msg, RezStrings.Get(sCopySearch), Params);
  if MessageBox(Msg, nil, mfConfirmation + mfOKCancel) = cmOK then
  begin
    message(Self, evCommand, cmClose, nil);
  end;
end;

procedure TSearchDialog.doDeleteFiles(const DeleteCount : Integer);
var
  FL    : PFileList;
  Params: NativeInt;
  Msg   : shortString;
begin
  ShowWaitBox;
  FL := CreateList(DeleteCount);
  KillWaitBox;

  Params := NativeInt(FL.Count);
  FormatStr(Msg, RezStrings.Get(sAutDelSearch), Params);
  if MessageBox(Msg, nil, mfConfirmation + mfOKCancel) = cmOK then
  begin
    Tools.HandleFileDelete(Self, FL);
    ShowWaitBox;
    CleanUpDelFiles;
    KillWaitBox;
    InvalidateDir(PathSearch);
  end;
  FL.Done;

  if ListFileFound.Count = 0 then
    message(Self, evCommand, cmClose, nil);
end;

procedure TSearchDialog.doMaskDelFile(const Index : Integer);
var
  PFind : PFileFind;
begin
  if (Index > -1) and (Index < ListFileFound.Count) then
  begin
    PFind := ListFileFound.At(Index);
    PFind.PathFile[1] := '~';
    PFind.EllipsisFN[1] := '~';
    FilesBox.FocusItem(Index);
    DEC(CountRec.FileCount);
    Params.SetData(CountRec);
    App.Application.Redraw;
  end;
end;

procedure TSearchDialog.ProcSaveListPathFile;
var
  Dlg: PDialog;
  FN : FNameStr;
  Dir: PathStr;
  N  : longNameStr;
  Ext: longExtStr;
  FN1: FNameStr;
  Msg: shortString;
  L  : array[0..1] of NativeInt;
begin
  FN := '*.txt';
  Dlg  := PDialog(RezFile.Get('SaveAsDialog'));
  if Application.ExecuteDialog(Dlg, @FN) <> cmCancel then
  begin
    FSplit(FN, Dir, N, Ext);
    if Ext = '' then
      Ext := '.txt';
    FN := Dir +'\' + N + Ext;
    if isFValid(FN, Ext) then
    begin
      if DRIVERS.FExist(FN) then
      begin
        FN1 := N + Ext;
        L[0] := NativeInt(@FN1);
        FormatStr(Msg, RezStrings.Get(sFileExists), L);
        if MessageBox(Msg, nil, mfConfirmation + mfYesButton + mfNoButton) = cmNo then Exit;
      end;
      ShowWaitBox;
      doSaveListFile(FN);
      KillWaitBox;
    end
    else begin
      N := N + Ext;
      L[0] := NativeInt(@Dir);
      L[1] := NativeInt(@N);
      FormatStr(Msg, RezStrings.Get(sInvalidPathFile), L);
      MessageBox(Msg, nil, mfError + mfOKButton);
    end;
  end;
end;

procedure TSearchDialog.CleanUpDelFiles;
var
  I     : Integer;
  PFind : PFileFind;
begin
  I := 0;
  while I < ListFileFound.Count do
  begin
    PFind := ListFileFound.At(I);
    if PFind.PathFile[1] = '~' then
    begin
      FilesBox.FocusItem(I);
      ListFileFound.AtFree(I);
      FilesBox.SetRange(ListFileFound.Count);
      App.Application.Redraw;
    end
    else
      Inc(I);
  end;
end;

procedure TSearchDialog.doSaveListFile(PathFile : FNameStr);
var
  I, J  : Integer;
  PFind : PFileFind;
  FTxt  : TextFile;
  S, S1 : shortString;
  Lines : TArray<shortString>;

  function Indent : shortString;
  var
    K : Integer;
  begin
    Result := S1;
    for K:=1 to J do
      Result := ' ' + Result;
  end;

begin
  AssignFile(FTxt, String(PathFile));
  ReWrite(FTxt);
  Writeln(FTxt, ' *** TVFM List Of Files Found *** ');
  StaticP.GetText(S);
  Writeln(FTxt, '');
  Writeln(FTxt, S);
  Writeln(FTxt, '');

  Params.GetText(S);
  Lines := DRIVERS.TextToLineText(S, Params.Size.X);
  for I:=0 to Length(Lines)-1 do
  begin
    S1 := Lines[I];
    J  := 0;
    if S1[1] = #3 then
    begin
      S1 := Copy(S1, 2, Length(S1)-1);
      J  := (Params.Size.X - Length(S1)) div 2
    end
    else if S1[1] = #5 then
    begin
      S1 := Copy(S1, 2, Length(S1)-1);
      J := (Params.Size.X - Length(S1));
    end;
    S1 := Indent;
    Writeln(FTxt, S1);
  end;
  Writeln(FTxt, '');

  for I:=0 to ListFileFound.Count-1 do
  begin
    PFind := ListFileFound.At(I);
    Writeln(Ftxt, PFind.PathFile);
  end;
  CloseFile(FTxt);
end;

//////

procedure BeginSearch(const InitDir : PathStr; const APartentView : TVObject);
var
  D: PDialog;
  Params: array[0..0] of NativeInt;

  Msg : shortString;
  sPath: PathStr;
begin
  if Drivers.GetFAttr(InitDir) = tvfaInvalid then
  begin
    Params[0] := NativeInt(@InitDir);
    FormatStr(Msg, RezStrings.Get(sInvalidPath), Params);
    MessageBox(Msg, nil, mfError + mfOKButton);
    Exit;
  end;

  D := PDialog(RezFile.Get('SearchDialog'));
  //XFer.Mask := '*.*';

  sPath := InitDir;
  if sPath[Length(sPath)] = '\' then
    Dec(sPath[0]);
  sPath := DRIVERS.TextEllipsis(sPath, 26, TE_Path);    //Len InputLine=28
  XFer.StartDir := sPath;
  if Application.ExecuteDialog(D, @XFer) = cmOK then
  begin
    XFer.StartDir := InitDir;
    D := TSearchDialog.Init(XFer, PTreeWindow(APartentView));
    Desktop.Insert(D);
  end;
end;

initialization
  XFer.StartDir := '';
  XFer.Mask     := '*.*';

end.
