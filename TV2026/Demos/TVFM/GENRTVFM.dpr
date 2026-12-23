{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

{equ = MakeRes OF TVFM}
program GENRTVFM;

{$APPTYPE CONSOLE}

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}


{$R *.res}

uses
  System.SysUtils,
  Objects, Drivers, App, Views, Menus, Dialogs, StdDlg,
  Globals, Equ;

const
  CTVRFilePath : FNameStr = '..\..\Demos\TVFM\resources\TVFM.TVR';

{ ---------------  Generate Resources  ------------------ }

procedure MakeMenuBar;
var
  R: TRect;
  M: PMenuBar;
begin
  R.Assign(0,0,80,1);
  M := TMenuBar.Init(R, NewMenu(
    NewSubMenu('~F~ile', hcFileMenu, NewMenu(
      NewItem('~N~ew window...', 'F3', kbF3, cmNewWindow, hcNewWindow,
      NewLine(
      NewItem('~E~xecute file...', '', 0, cmExecute, hcExecute,
      NewSubMenu('~V~iew', hcViewSubMenu, NewMenu(
        NewItem('View as ~t~ext', 'Ctrl+F4', kbCtrlF4, cmViewAsText, hcViewAsText,
        NewItem('View as ~h~ex', 'Alt+F4', kbAltF4, cmViewAsHex, hcViewAsHex,
        NewItem('~C~ustom viewer', 'F4', kbF4, cmViewCustom, hcViewCustom,
        nil)))),
      NewLine(
      NewItem('~A~ssociate...', '', 0, cmAssociate, hcAssociate,
      NewItem('~C~opy...', 'F7', kbF7, cmCopy, hcCopy,
      NewItem('~P~aste...', 'Ctrl+F7', kbCtrlF7, cmPaste, hcPaste,
      NewItem('~D~elete...', '', 0, cmDelete, hcDelete,
      NewItem('~R~ename...', '', 0, cmRename, hcRename,
      NewItem('Chan~g~e attr...', '', 0, cmChangeAttr, hcChangeAttr,
      NewItem('~S~earch for files...', '', 0, cmBeginSearch, hcBeginSearch,
      NewLine(
      NewSubMenu('~T~ags', hcTagSubMenu, NewMenu(
        NewItem('~R~everse all tags', '', 0, cmReverseTags, hcReverseTags,
        NewItem('~C~lear tags', '', 0, cmClearTags, hcClearTags,
        NewItem('Tag per ~w~ildcard...', '',0, cmTagPerCard, hcTagPerCard,
        nil)))),
      NewLine(
      NewItem('R~u~n DOS command...', '', 0, cmRun, hcRun,
      NewItem('D~O~S shell', '', 0, cmDosShell, hcDosShell,
      NewLine(
      NewItem('E~x~it', 'Alt-X', kbAltX, cmQuit, hcQuit,
      NewItem('Exit to c~u~rrent dir', 'Alt-C', kbAltC, cmExitHere, hcExitHere,
      nil))))))))))))))))))))),
    NewSubMenu('~O~ptions', hcOptionsMenu, NewMenu(
      NewItem('Toggle ~v~ideo mode', 'Alt-F10', kbAltF10, cmVideoMode, hcVideoMode,
      NewItem('~I~nstall custom viewer...', '', 0, cmInstallViewer, hcInstallViewer,
      NewItem('~D~isplay preferences...', '', 0, cmDisplayOptions, hcDisplayOptions,
      NewItem('~C~hange colors', '', 0, cmColorChange, hcColorChange,
      NewLine(
      NewItem('~S~ave configuration', '', 0, cmSaveConfig, hcSaveConfig,
      nil))))))),
    NewSubMenu('~W~indows', hcWindowMenu, NewMenu(
      StdWindowMenuItems(nil)
      ),
    nil)))));
  RezFile.Put(M, 'MainMenu');
  M.Done;
end;

procedure MakeStatusLine;
var
  R: TRect;
  P: PView;
begin
  R.Assign(0, 24, 80, 25);
  P := THCStatusLine.Init(R,
    NewStatusDef(0, 0,
      NewStatusKey('~Alt-X~ Exit', kbAltX, cmQuit,
      NewStatusKey('~F3~ New window', kbF3, cmNewWindow,
      NewStatusKey('~F4~ View custom', kbF4, cmViewCustom,
      NewStatusKey('~F7~ Copy', kbF7, cmCopy,
      NewStatusKey('~Ctrl+F7~ Paste', kbCtrlF7, cmPaste,
      NewStatusKey('', kbAltF3, cmClose,
      NewStatusKey('', kbDel, cmDelete,
      NewStatusKey('', kbCtrlEnter, cmExecute,
      NewStatusKey('', kbAltC, cmExitHere,
      NewStatusKey('', kbF10, cmMenu,
      NewStatusKey('', kbCtrlBack, cmClearTags,
      nil))))))))))),
    NewStatusDef(1, $FFFF,
      NewStatusKey('~Alt-X~ Exit', kbAltX, cmQuit,
      nil),
    nil)));
  RezFile.Put(P, 'StatusLine');
  P.Done;
end;

procedure MakeStrings;
var
  P : PStrListMaker;
begin
  p := TStrListMaker.Init(16384,100);
  with p do
  begin
    { menu hint strings }
    Put(hcFileMenu, 'File related commands');
    Put(hcNewWindow, 'Open a new file tree window');
    Put(hcExecute,'Execute the highlighted file');
    Put(hcViewSubMenu,'Commands to view highlighted file');
    Put(hcViewAsText,'View highlighted file in a text window');
    Put(hcViewAsHex,'View highlighted file in a hex window');
    Put(hcViewCustom,'View highlighted file using your custom viewer');
    Put(hcAssociate, 'Associate a program with highlighted file');
    Put(hcCopy,'Copy the tagged files to save them to another drive/dir');
    Put(hcPaste,'Record the files previously registered using the `copy` cmd');
    Put(hcDelete,'Delete highlighted or tagged file(s)');
    Put(hcRename,'Rename highlighted file');
    Put(hcChangeAttr,'Change highlighted file''s attributes');
    Put(hcBeginSearch,'Search for files matching a wildcard');
    Put(hcTagSubMenu,'Commands to tag/untag files');
    Put(hcReverseTags,'Reverse the tagged status of all files');
    Put(hcClearTags,'Remove all tags from files');
    Put(hcTagPerCard,'Tag files per a wildcard you specify');
    Put(hcRun, 'Enter a DOS command to run');
    Put(hcDosShell, 'Temporarily exit to the command processor');
    Put(hcQuit, 'Exit this program');
    Put(hcExitHere, 'Exit to the currently highlighted directory');

    Put(hcOptionsMenu,'Program options');
    Put(hcVideoMode,'Toggle between 25 and 42/50 line mode (EGA or better)');
    Put(hcInstallViewer,'Install your custom file viewer');
    Put(hcDisplayOptions,'Set file display options');
    Put(hcColorChange,'Select a new color palette');
    Put(hcSaveConfig,'Save current configuration for future use');

    Put(hcCopyFile, 'Copy the file selected from the list and found in the search');
    Put(hcCopyAllFiles, 'Copy all the files from the list that were found during the search');
    Put(hcDeleteFile, 'Delete the file selected from the list and found in the search');
    Put(hcDeleteAllFiles, 'Delete all the files in the list that were found during the search');

    Put(hcWindowMenu, 'Standard window manipulation commands');
    Put(hcTile,'Arrange all windows on desktop without overlap');
    Put(hcCascade,'Arrange all windows by overlapping');
    Put(hcCloseAll,'Close all open windows on desktop');
    Put(hcResize,'Resize or move the current window');
    Put(hcZoom,'Grow current window to cover desktop');
    Put(hcNext,'Move focus to the next window on the desktop');
    Put(hcPrev,'Move focus to the previous window on the desktop');
    Put(hcClose,'Close the current window');

    Put(hcDisplayFields, 'This is a test of the help context');

    { other assorted program strings }
    Put(sNoFiles, '<no files>');
    Put(sPleaseWait, 'Please wait...');
    Put(sSameNameErr, 'You may not use the same name!');
    Put(sRenameErr, 'Error %d renaming file');
    Put(sSetAttrErr, 'Error %d setting attributes on %s');
    Put(sNoAssociation, '%s has no association.');
    Put(sPressAnyKey, 'Press any key to return...');
    Put(sExecErr, 'Error %d (%s) executing '#13'%s');
    Put(sExecRetCode, 'An exit code of %d was returned');
    Put(sNoViewerErr, 'No custom viewer set.');
    Put(sInvokeErr, 'Error %d invoking %s');
    Put(sNoDrivesErr, 'Unable to detect any valid drives!');
    Put(sAccessErr, 'Error %d accessing %s');
    Put(sFileIsReadOnly, '(File marked as Read-Only)');
    Put(sDeleteErr, 'Error %d deleting %s');
    Put(sDeleting, 'Deleting ');
    Put(sReadAttrErr, 'Unable to read attributes from this file!');
    Put(sCustomViewer, 'Custom Viewer');
    Put(sPathAndName, 'Path and/or file name APP.');
    Put(sCantLocateOnPath, 'Unable to locate file on path');
    Put(sFileNotAnExe, '%s is not an executable file.');
    Put(sWriteCfgErr, 'Error %d writing config file');
    Put(sInvalidCfgErr, 'Invalid configuration file.');
    Put(sReading, 'Reading ');
    Put(sWriting, 'Writing ');
    Put(sScanning, 'Scanning %s drive');
    Put(sDelSingle, 'Delete this file?');
    Put(sDelMult, 'Delete these files?');
    Put(sInvalidPath, 'Path %s is invalid');
    Put(sWarnPaste, 'Paste %d files into the %s directory');

    Put(sAssocValid, 'Enter an valid file extension in the form ".xxx"');
    Put(sAssocValid, 'Field can not be blank');
    Put(sAssocDelAssoc, 'Delete association for %s?');
    Put(sAssocAutoAdd, 'Associations will be added from the Windows registry.' +
                       'If you wish to proceed, click OK.');
    Put(sFailOSCmd, 'Could not execute command in Turbo Vision DOS emulator');

    Put(sCopySearch, '%d file(s) copied.'#13'Press OK to exit the search dialog');
    Put(sAutDelSearch, '%d file(s) will be deleted.'#13'To continue, press OK');

    Put(sCopyPasteFault, 'The file %s cannot be'#13'pasted into the same directory ' +
                         'from'#13'which it was copied.'#13'Press YES to avoid being ' +
                         'asked again.');

    Put(sDupliFiles, 'There are %d duplicate files. Do you want to overwrite them?');

    Put(sDragFault, 'Files cannot be copied to same'#13'directory');
    Put(sDragConfirm,  'Copy files to %s');

    Put(sStatusWait, 'Please wait. This process may take'#13'some time');

    Put(sOverWriteProt, 'The file:'#13#3'"%s"'#13#3'already exists at the destination.'+
                        ' Select an option'#13'to continue.');

    Put(sInvalidPathFile, #3'Invalid path or filename:'#13#3'%s'#13#3'%s');
    Put(sFileExists, 'File %s already exists; do you want to overwrite it?');

    Put(sCanNotWriteFile, 'Cannot overwrite the file "%s" because it has System, '+
                          'Hidden, or Read-only attributes');

    //Could not execute command in Turbo Vision DOS emulator
  end;

  RezFile.Put(P, 'Strings');
  P.Done;
end;


procedure MakeAboutBox;
var
  D: PDialog;
  //Control: PView;
  R: TRect;
begin
  R.Assign(0, 0, 40, 11);
  D := TDialog.Init(R, 'About');
  with D do
  begin
    Options := Options or ofCentered;

    R.Grow(-1, -1);
    Dec(R.B.Y, 3);
    Insert(TStaticText.Init(R,
      #13 +
      ^C'TV File Manager Demo'#13 +
      #13 +
      ^C'Copyright (c) 1992'#13 +
      #13 +
      ^C'Borland International'));

    R.Assign(15, 8, 25, 10);
    Insert(TButton.Init(R, 'O~K', cmOk, bfDefault));
  end;
  RezFile.Put(D, 'AboutBox');
  D.Done;
end;

procedure MakeDeleteWhichDialog;
var
  D: PDialog;
  R: TRect;
begin
  R.Assign(0,0,41,10);
  D:=TDialog.Init(R, 'Delete Which?');
  with D do
  begin
    Options := Options or ofCentered;
    R.Assign(2,2,38,4);
    Insert(TStaticText.Init(R, 'Delete all Tagged files or just the Current file?'));
    R.Assign(1,7,13,9);
    Insert(TButton.Init(R, '~T~agged', cmYes, bfNormal));
    R.Move(13,0);
    Insert(TButton.Init(R, 'C~u~rrent', cmNo, bfNormal));
    R.Move(13,0);
    Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));
    SelectNext(False);
  end;
  RezFile.Put(D, 'DeleteWhich');
  D.Done;
end;

procedure MakeConfirmDelDialog;
var
  D: PDialog;
  R: TRect;
begin
  R.Assign(0,0,60,8);
  D:=TDialog.Init(R, 'Confirm Deletion');
  with D do
  begin
    Options := Options or ofCentered;
    R.Assign(2,2,58,4);
    Insert(TParamText.Init(R, 'Please confirm deletion of: %s'#13'%s',2));
    R.Assign(32,5,44,7);
    Insert(TButton.Init(R, '~Y~es', cmYes, bfNormal));
    R.Move(14,0);
    Insert(TButton.Init(R, '~N~o', cmNo, bfNormal));
    SelectNext(False);
  end;
  RezFile.Put(D, 'ConfirmDelete');
  D.Done;
end;

procedure MakeDisplayPrefDialog;
var
  D: PDialog;
  R: TRect;
  P: PView;
begin
  R.Assign(0,0,43,21);
  D := TDialog.Init(R, 'Display Preferences');

  with D do
  begin
    Options := Options or ofCentered;
    { file mask }
    R.Assign(13,2,27,3);
    P := TInputLine.Init(R, SizeOf(longNameStr)-1);
    Insert(P);
    R.Assign(2,2,12,3);
    Insert(TLabel.Init(R, 'File ~M~ask', P));

    R.Assign(2,4,32,6);
    P := TCheckboxes.Init(R, NewSItem('Con~v~ert Ansi Name to OEM',
                             NewSItem('Show ~H~idden/System',
                             nil)));
    Insert(P);

    { sort by }
    R.Assign(2,8,17,12);
    P := TRadioButtons.Init(R, NewSItem('~N~ame',
                               NewSItem('~E~xtension',
                               NewSItem('~S~ize',
                               NewSItem('~D~ate/Time',
                               nil)))));
    Insert(P);
    R.Assign(2,7,10,8);
    Insert(TLabel.Init(R, 'Sort By', P));

    { sort dir }
    R.Assign(2,14,18,16);
    P := TRadioButtons.Init(R, NewSItem('As~c~ending',
                               NewSItem('Descendin~g~',
                               nil)));
    Insert(P);

    R.Assign(2,13,17,14);
    Insert(TLabel.Init(R, 'Sort Direction', P));

    { display case }
    R.Assign(23,8,39,10);
    P := TRadioButtons.Init(R, NewSItem('~L~ower Case',
                               NewSItem('~U~pper Case',
                               nil)));
    Insert(P);
    R.Assign(23,7,36,8);
    Insert(TLabel.Init(R, 'Display Case', P));

    { display fields }
    R.Assign(23,12,39,16);
    P := TCheckboxes.Init(R, NewSItem('S~i~ze',
                             NewSItem('D~a~te',
                             NewSItem('T~i~me',
                             NewSItem('A~t~tributes',
                             nil)))));
    Insert(P);

    R.Assign(23,11,38,12);
    Insert(TLabel.Init(R, 'Display Fields', P));

    R.Assign(7,18,19,20);
    Insert(TButton.Init(R, '~O~K', cmOK, bfDefault));
    R.Assign(22,18,34,20);
    Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));
    SelectNext(False);
  end;
  RezFile.Put(D, 'DisplayPref');
  D.Done;
end;

procedure MakeRunDialog;
var
  D: PDialog;
  R: TRect;
  P: PView;
begin
  R.Assign(0,0,70,7);
  D := TDialog.Init(R, 'Run DOS Program');
  with D do
  begin
    Options := Options or ofCentered;
    R.Assign(15,2,66,3);
    P := TInputLine.Init(R, 255);
    Insert(P);
    R.Assign(1,2,15,3);
    Insert(TLabel.Init(R, 'Command ~L~ine', P));
    R.Assign(66,2,69,3);
    Insert(THistory.Init(R, PInputLine(P), cmRun));
    R.Assign(30,4,43,6);
    Insert(TButton.Init(R, '~O~K', cmOK, bfDefault));
    R.Move(14,0);
    Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));
    SelectNext(False);
  end;
  RezFile.Put(D, 'RunDialog');
  D.Done;
end;

procedure MakeCopyDialog;
var
  D: PDialog;
  R: TRect;
  P: PView;
begin
  R.Assign(0,0,60,7);
  D:=TDialog.Init(R, 'Paste File(s)');
  with D do
  begin
    Options := Options or ofCentered;
    R.Assign(14,2,56,3);
    P := TInputLine.Init(R, 80);
    Insert(P);
    R.Assign(1,2,14,3);
    Insert(TLabel.Init(R, '~D~estination', P));
    R.Assign(56,2,59,3);
    Insert(THistory.Init(R, PInputLine(P), cmPaste));

    R.Assign(31,4,43,6);
    Insert(TButton.Init(R, '~O~K', cmOK, bfDefault));
    R.Move(14,0);
    Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));
    SelectNext(False);
  end;
  RezFile.Put(D, 'PasteDialog');
  D.Done;
end;

procedure MakeSearchDialog;
var
  D: PDialog;
  R: TRect;
  P: PView;
begin
  R.Assign(0,0,50,8);
  D := TDialog.Init(R, 'Search Criteria');
  with D do
  begin
    Options := Options or ofCentered;
    R.Assign(20,2,34,3);
    P := TInputLine.Init(R, 12);
    Insert(P);
    R.Assign(2,2,20,3);
    Insert(TLabel.Init(R, '~F~ile mask', P));

    R.Assign(20,3,48,4);
    P := TInputLine.Init(R, SizeOf(PathStr) - 1);
    Insert(P);
    R.Assign(2,3,20,4);
    Insert(TLabel.Init(R, '~S~tarting from', P));
    P.SetState(sfDisabled, True);

    R.Assign(10,5,20,7);
    Insert(TButton.Init(R, '~B~egin', cmOK, bfDefault));
    R.Move(14,0);
    Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));
    SelectNext(False);
  end;
  RezFile.Put(D, 'SearchDialog');
  D.Done;
end;

procedure MakeSaveAsDialog;
var
  D: PDialog;
begin
  D := TFileDialog.Init('*.*', 'Save file as', '~N~ame',
    fdOkButton + fdHelpButton + fdNoLoadDir, 101);
  RezFile.Put(D, 'SaveAsDialog');
  D.Done;
end;

procedure MakeFileOpenDialog;
var
  P: PView;
begin
  P := TFileDialog.Init('*.*', 'Open a File',
    '~N~ame', fdOpenButton + fdHelpButton + fdNoLoadDir, 100);

  RezFile.Put(P, 'FileOpenDialog');
  P.Done;
end;

procedure CreateRCFile(TVFName : FNameStr);
var
  Dir    : PathStr;
  FN     : longNameStr;
  Ext    : longExtStr;
  RCName : FNameStr;
  F      : TextFile;
begin
  FSplit(TVFName, Dir, FN, Ext);
  RCName := Dir + '\' + FN + '.rc';

  AssignFile(F, String(RCName));
  ReWrite(F);
  Writeln(F, FN + ' RCDATA ' + FN + Ext);
  Writeln(F, 'PAL_0 RCDATA DEFAULT.PAL');
  Writeln(F, 'PAL_1 RCDATA CYAN.PAL');
  Writeln(F, 'PAL_2 RCDATA ROSE.PAL');
  Writeln(F, 'ICO   ICON   Turbo.Ico');
  Writeln(F, 'CFG   RCDATA TVFM.CFG');
  CloseFile(F);
end;

begin
  try
    Writeln('Resource File Maker for TVFM.DPR,  version 1.0');
    Writeln;

    RezStream := TProtectedStream.Init(CTVRFilePath, stCreate, 4096);
    RezFile   := TResourceFile.Init(RezStream);



    RegisterGlobals;
    RegisterType(RStrListMaker);

    MakeMenuBar;
    MakeStatusLine;
    MakeStrings;
    MakeAboutBox;
    MakeDeleteWhichDialog;
    MakeConfirmDelDialog;
    MakeDisplayPrefDialog;
    MakeRunDialog;
    MakeCopyDialog;
    MakeSearchDialog;
    MakeSaveAsDialog;
    MakeFileOpenDialog;

    CreateRCFile(PProtectedStream(RezStream).FN);

    RezFile.Done;
    Writeln;
    Writeln('Resource Ok.');
    Write('PRESS ENTER TO EXIT...');
    Readln;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
