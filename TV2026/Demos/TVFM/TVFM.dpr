program TVFM;

{$APPTYPE CONSOLE}

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}
{$W+}

{$R 'TVFM.res' 'resources\TVFM.rc'}

uses
  System.SysUtils,
  Objects,
  Drivers,
  Memory,
  App,
  Views,
  Menus,
  Dialogs,
  StdDlg,
  Globals,
  MsgBox,
  Equ,
  Tools,
  TreeWin,
  Colors,
  Assoc,
  Trash,
  FileFind,
  DirView,
  WinClpB;

type
  TTVApplication = class(TApplication)
  public
    TrashCan: PTrashCan;
    ExitDir: shortString;
    constructor Init; reintroduce;
    destructor Done; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Idle; override;
    procedure InitMenuBar; override;
    procedure InitStatusLine; override;
    procedure InitWindowsClipBoard; override;
    procedure UpdateClipboardWin; override;
    procedure ToggleVideoMode;
    procedure GetPalleteResource;
  end;

constructor TTVApplication.Init;
var
  R: TRect;
  CurDir: PathStr;
begin
  RezStream := TReadTVRStream.Init('TVFM', TV_RT_RCDATA);
  RezFile := TResourceFile.Init(RezStream);

  if not DRIVERS.FExist('TVFM.CFG') then
    SaveEmbeddedFileFromResource('CFG', 'TVFM.CFG');

  RegisterType(RStringList);
  RegisterGlobals;
  RegisterAssociations;

  RezStrings := PStringList(RezFile.Get('Strings'));

  GetPalleteResource;

  inherited Init;
  InitAssociations;


  Desktop.GetExtent(R);
  Dec(R.B.Y); Inc(R.A.X);
  R.A.Y := R.B.Y - 3;
  R.B.X := R.A.X + 5;
  TrashCan := TTrashCan.Init(R);
  Desktop.Insert(TrashCan);

  ExitDir := '';

  ConfigRec.Video := ScreenMode and smFont8x8;
  ReadConfig;

  { by defaut, open a directory window to the current drive }
  GetDir(0, CurDir);
  InsertTreeWindow(CurDir[1]);
end;

destructor TTVApplication.Done;
begin
  Tools.SaveConfig;
  DoneAssociations;
  TrashCan.Done;
  {$I-}
    if ExitDir <> '' then
    begin
      if ExitDir[Length(ExitDir)] = ':' then
        ExitDir := ExitDir + '\';
     ChDir(String(ExitDir));
    end ;
  {$I+}

  inherited Done;
  if RezFile <> nil then
    RezFile.Done;
  if RezStream <> nil then
    RezStream.Done;
  if RezStrings <> nil then
    RezStrings.Done;
end;

procedure TTVApplication.HandleEvent(var Event: TEvent);
var
  NewDrive: ansiChar;
  TopWindow: PWindow;
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmNewWindow:
        begin
          NewDrive := SelectDrive;
          if NewDrive <> ' ' then
            InsertTreeWindow(NewDrive);
          ClearEvent(Event);
        end;
      cmBeginSearch:
        begin
          TopWindow := Message(Desktop, evBroadcast, cmTopWindow, nil);
          if TopWindow <> nil then
            Message(TopWindow, evBroadcast, cmExecSearch, nil);
        end;
      cmInstallViewer : InstallViewer;
      cmDisplayOptions : SetDisplayPrefs;
      cmSaveConfig : SaveConfig;
      cmTile : Tile;
      cmCascade : Cascade;
      cmCloseAll: Message(Desktop, evBroadcast, cmCloseAll, nil);
      cmDosShell : DosShell;
      cmRun : RunDosCommand('');
      cmVideoMode: ToggleVideoMode;
      cmExitHere:
        begin
          Message(Desktop, evBroadcast, cmGetCurrentDir, @ExitDir);
          EndModal(cmQuit);
          ClearEvent(Event);
        end;
      cmColorChange: SelectNewColors;
    end;
  end;
end;

procedure TTVApplication.Idle;
const
  FileListCmds : TCommands =
    [cmExecute, cmViewAsHex, cmViewAsText, cmViewCustom, cmCopy, cmPaste, cmDelete,
     cmRename, cmChangeAttr, cmReverseTags, cmClearTags, cmTagPerCard,
     cmAssociate];
var
  TopWindow: PWindow;
  pTree    : Pointer;
  S: String;
begin
  inherited Idle; // Always call the parent.

  TopWindow := Message(Desktop, evBroadcast, cmTopWindow, nil);
  if (TopWindow = nil) or (not TopWindow.GetState(sfActive)) then
  begin
    DisableCommands(FileListCmds);
    DisableCommands([cmExitHere]);
  end
  else begin
    EnableCommands([cmExitHere]);
    pTree := Message(TopWindow, evBroadcast, cmFileListFocused, nil);
    if pTree <> nil then
    begin
      EnableCommands(FileListCmds);
    end
    else
      DisableCommands(FileListCmds);

    pTree := Message(TopWindow, evBroadcast, cmCanPaste, nil);
    if pTree = nil then
      DisableCommands([cmPaste])
    else
      EnableCommands([cmPaste]);
  end;

  if TopWindow <> nil then
  begin
    S := TopWindow.ClassName;
  end;


  { This app defines a new type of event, evIdle.  This event type is }
  { generated once every idle cycle.                                  }
  Message(Desktop, evIdle, 0, nil);
end;

procedure TTVApplication.InitMenuBar;
var
  R: Objects.TRect;
  B : Boolean;
begin
  B := CONVERT_STRINGS_TO_OEMPAGE;
  CONVERT_STRINGS_TO_OEMPAGE := False;
  GetExtent(R);
  R.B.Y := R.A.Y + 1; // Barra superior de 1 línea de alto
  MenuBar := PMenuBar(RezFile.Get('MainMenu'));
  MenuBar.ChangeBounds(R);
  CONVERT_STRINGS_TO_OEMPAGE := B;
end;

procedure TTVApplication.InitStatusLine;
var
  R: Objects.TRect;
begin
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  StatusLine := PStatusLine(RezFile.Get('StatusLine'));
  StatusLine.ChangeBounds(R);
end;

procedure TTVApplication.InitWindowsClipBoard;
begin
  EnableWindowsClipboard;
end;

procedure TTVApplication.UpdateClipboardWin;
begin
  if WinClipboard.HasFormat(TVCF_HDROP) then
  begin
    HandleFileCopyWinClpb;
  end;
end;

procedure TTVApplication.ToggleVideoMode;
begin
  if App.AppPalette = apBlackWhite  then
    App.AppPalette := apColor
  else
    App.AppPalette := apBlackWhite;
end;

procedure TTVApplication.GetPalleteResource;
begin
  DRIVERS.SaveEmbeddedFileFromResource('PAL_0', 'DEFAULT.PAL');
  DRIVERS.SaveEmbeddedFileFromResource('PAL_1', 'CYAN.PAL');
  DRIVERS.SaveEmbeddedFileFromResource('PAL_2', 'ROSE.PAL');
end;


var
  App: TTVApplication;
  ExeDir : shortString;

begin
  ExeDir := '';
  try
    App := TTVApplication.Init;
    try
      App.Run;
    finally
      ExeDir := App.ExitDir;
      App.Done;
    end;

    if ExeDir <> '' then
    begin
      DRIVERS.EXEC_CMD(ExeDir);
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
