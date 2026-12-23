{************************************************}
{                                                }
{   Turbo Vision Demo                            }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

{ Resource generator for TVRDEMO.EXE. This program generates the
  resource file that is used TVRDEMO.PAS. *** DO NOT APPLY:
  To build this program, execute the batch file, MKRDEMO.BAT. ***

  *** DO NOT APPLY: Note: This program is designed for real-mode use only. ***
}

program GENTVRDemo;

{$APPTYPE CONSOLE}

{$R *.res}

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}


uses
  System.SysUtils,
  objects,
  DRIVERS,
  MEMORY,
  VIEWS,
  DIALOGS,
  MENUS,
  APP,
  COLORSEL,
  STDDLG,
  DEMOHELP in 'SCR_TVDEMO\DEMOHELP.pas',
  DEMOCMDS in 'SCR_TVDEMO\DEMOCMDS.pas',
  DEMOSTRS in 'SCR_TVDEMO\DEMOSTRS.pas';

{ *** DO NOT APPLY: If you get a FILE NOT FOUND error when compiling this program,
  use the MKRDEMO.BAT file described above. *** }

const
  CTVRFilePath : FNameStr = '..\..\Demos\TVRDemo\resources\TVRDEMO.TVR';


type
  TReadTVRStream = class;

  PReadTVRStream = TReadTVRStream;

  TReadTVRStream = class(TBufStream)
    procedure Error(Code, Info: Integer); override;
    destructor Done; override;
  end;

var
  RezFile: PResourceFile;
  RezStream: PReadTVRStream;

{ TReadTVRStream }

procedure TReadTVRStream.Error(Code, Info: Integer);
begin
  Writeln('Error in stream: Code = ', Code, ' Info = ', Info);
  System.Write('Press Enter...');
  Readln;
  Halt(1);
end;

destructor TReadTVRStream.Done;
begin
  inherited Done;
end;

{ Resource procedures }

procedure CreateStrings;
var
  S: PStrListMaker;
begin
  S := TStrListMaker.Init(10000, 100);

  S.Put(sNoMem, 'Not enough memory available to compilete operation.');
  S.Put(sErrorReading, 'Error reading file %s.');
  S.Put(sErrorWriting, 'Error writing file %s.');
  S.Put(sErrorCreating, 'Error creating file %s.');
  S.Put(sModified, '%s has been modified.'#13#3'Save?');  //#13 Line Feed / #3 Center / #5 Right
  S.Put(sSaveUntitled, 'Save untitled file?');
  S.Put(sStrNotFound, 'Search string not found.');
  S.Put(sReplace, 'Replace this occurence?');
  S.Put(sErrorHelp, 'Could not open help file.');
  S.Put(sErrorOpenDesk, 'Could not open desktop file');
  S.Put(sErrorReadingDesk, 'Error reading desktop file');
  S.Put(sDeskInvalid, 'Error: Invalid Desktop file.');
  S.Put(sErrorDeskCreate, 'Could not create TVDEMO.DSK.');

  RezFile.Put(S, 'Strings');
  S.Done;
end;

procedure CreateMenu;
var
  R: TRect;
  P: PView;
  bTemp : Boolean;
begin
  R.Assign(0, 0, 80, 1);
  bTemp :=CONVERT_STRINGS_TO_OEMPAGE;     //ð
  CONVERT_STRINGS_TO_OEMPAGE := False;
  P := TMenuBar.Init(R, NewMenu(
    NewSubMenu('~ð~', hcSystem, NewMenu(                     //'~'#173'~'
      NewItem('~A~bout', '', kbNoKey, cmAbout, hcSAbout,
      NewLine(
      NewItem('~P~uzzle', '', kbNoKey, cmPuzzle, hcSPuzzle,
      NewItem('Ca~l~endar', '', kbNoKey, cmCalendar, hcSCalendar,
      NewItem('Ascii ~t~able', '', kbNoKey, cmAsciiTab, hcSAsciiTable,
      NewItem('~C~alculator', '', kbNoKey, cmCalculator, hcCalculator,
      nil))))))),
    NewSubMenu('~F~ile', hcFile, NewMenu(
      StdFileMenuItems(nil)),
    NewSubMenu('~E~dit', hcEdit, NewMenu(
      StdEditMenuItems(
      NewLine(
      NewItem('~S~how clipboard', '', kbNoKey, cmShowClip, hcShowClip,
      nil)))),
    NewSubMenu('~S~earch', hcSearch, NewMenu(
      NewItem('~F~ind...', '', kbNoKey, cmFind, hcFind,
      NewItem('~R~eplace...', '', kbNoKey, cmReplace, hcReplace,
      NewItem('~S~earch again', '', kbNoKey, cmSearchAgain, hcSearchAgain,
      nil)))),
    NewSubMenu('~W~indow', hcWindows, NewMenu(
      StdWindowMenuItems(nil)),
    NewSubMenu('~O~ptions', hcOptions, NewMenu(
      NewItem('~M~ouse...', '', kbNoKey, cmMouse, hcOMouse,
      NewItem('~C~olors...', '', kbNoKey, cmColors, hcOColors,
      NewLine(
      NewItem('~S~ave desktop', '', kbNoKey, cmSaveDesktop, hcOSaveDesktop,
      NewItem('~R~etrieve desktop', '', kbNoKey, cmRetrieveDesktop, hcORestoreDesktop, nil)))))),
      nil))))))));

  RezFile.Put(P, 'MenuBar');
  P.Done;
  CONVERT_STRINGS_TO_OEMPAGE := bTemp;
end;

procedure CreateStatusLine;
var
  R: TRect;
  P: PView;
begin
  R.Assign(0, 24, 80, 25);
  P := TStatusLine.Init(R,
    NewStatusDef(0, $FFFF,
      NewStatusKey('~Alt-X~ Exit', kbAltX, cmQuit,
      NewStatusKey('~F1~ Help', kbF1, cmHelp,
      NewStatusKey('~F3~ Open', kbF3, cmOpen,
      NewStatusKey('~Alt-F3~ Close', kbAltF3, cmClose,
      NewStatusKey('~F5~ Zoom', kbF5, cmZoom,
      NewStatusKey('', kbF10, cmMenu,
      NewStatusKey('', kbCtrlF5, cmResize,
      nil))))))),
    nil));

  RezFile.Put(P, 'StatusLine');
  P.Done;
end;

procedure CreateFileOpenDialog;
var
  P: PView;
begin
  P := TFileDialog.Init('*.*', 'Open a File',
    '~N~ame', fdOpenButton + fdHelpButton + fdNoLoadDir, 100);
  P.HelpCtx := hcFOFileOpenDBox;

  RezFile.Put(P, 'FileOpenDialog');
  P.Done;
end;

procedure CreateAboutDialog;
var
  R: TRect;
  D: PDialog;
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
      #3'Turbo Vision Demo'#13 +
      #13 +
      #3'Copyright (c) 1992'#13 +
      #13 +
      #3'Borland International'));

    R.Assign(15, 8, 25, 10);
    Insert(TButton.Init(R, 'O~K', cmOk, bfDefault));
  end;

  RezFile.Put(D, 'AboutDialog');
  D.Done;
end;

procedure CreateColorSelDialog;
var
  //R: TRect;
  D: PDialog;
begin
  D := TColorDialog.Init('',
    ColorGroup('Desktop',       DesktopColorItems(nil),
    ColorGroup('Menus',         MenuColorItems(nil),
    ColorGroup('Dialogs/Calc',  DialogColorItems(dpGrayDialog, nil),
    ColorGroup('Editor/Puzzle', WindowColorItems(wpBlueWindow, nil),
    ColorGroup('Ascii table',   WindowColorItems(wpGrayWindow, nil),
    ColorGroup('OS Shell',      WindowColorItems(wpCyanWindow, nil),
    ColorGroup('Calendar',      WindowColorItems(wpCyanWindow,
                                ColorItem('Current day',       22, nil)),
      nil))))))));
  D.HelpCtx := hcOCColorsDBox;

  RezFile.Put(D, 'ColorSelectDialog');
  D.Done;
end;

procedure CreateChDirDialog;
var
  //R: TRect;
  D: PDialog;
begin
  D := TChDirDialog.Init(cdNormal + cdHelpButton + cdNoLoadDir, 101);
  D.HelpCtx := hcFCChDirDBox;


  RezFile.Put(D, 'ChDirDialog');
  D.Done;
end;

procedure CreateFindDialog;
var
  D: PDialog;
  Control: PView;
  R: TRect;
begin
  R.Assign(0, 0, 38, 12);
  D := TDialog.Init(R, 'Find');
  with D do
  begin
    Options := Options or ofCentered;

    R.Assign(3, 3, 32, 4);
    Control := TInputLine.Init(R, 80);
    Insert(Control);
    R.Assign(2, 2, 15, 3);
    Insert(TLabel.Init(R, '~T~ext to find', Control));
    R.Assign(32, 3, 35, 4);
    Insert(THistory.Init(R, PInputLine(Control), 10));

    R.Assign(3, 5, 35, 7);
    Insert(TCheckBoxes.Init(R,
      NewSItem('~C~ase sensitive',
      NewSItem('~W~hole words only', nil))));

    R.Assign(14, 9, 24, 11);
    Insert(TButton.Init(R, 'O~K~', cmOk, bfDefault));
    Inc(R.A.X, 12); Inc(R.B.X, 12);
    Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));

    SelectNext(False);
  end;

  RezFile.Put(D, 'FindDialog');
  D.Done;
end;

procedure CreateReplaceDialog;
var
  D: PDialog;
  Control: PView;
  R: TRect;
begin
  R.Assign(0, 0, 40, 16);
  D := TDialog.Init(R, 'Replace');
  with D do
  begin
    Options := Options or ofCentered;

    R.Assign(3, 3, 34, 4);
    Control := TInputLine.Init(R, 80);
    Insert(Control);
    R.Assign(2, 2, 15, 3);
    Insert(TLabel.Init(R, '~T~ext to find', Control));
    R.Assign(34, 3, 37, 4);
    Insert(THistory.Init(R, PInputLine(Control), 10));

    R.Assign(3, 6, 34, 7);
    Control := TInputLine.Init(R, 80);
    Insert(Control);
    R.Assign(2, 5, 12, 6);
    Insert(TLabel.Init(R, '~N~ew text', Control));
    R.Assign(34, 6, 37, 7);
    Insert(THistory.Init(R, PInputLine(Control), 11));

    R.Assign(3, 8, 37, 12);
    Insert(TCheckBoxes.Init(R,
      NewSItem('~C~ase sensitive',
      NewSItem('~W~hole words only',
      NewSItem('~P~rompt on replace',
      NewSItem('~R~eplace all', nil))))));

    R.Assign(17, 13, 27, 15);
    Insert(TButton.Init(R, 'O~K~', cmOk, bfDefault));
    R.Assign(28, 13, 38, 15);
    Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));

    SelectNext(False);
  end;

  RezFile.Put(D, 'ReplaceDialog');
  D.Done;
end;

procedure CreateSaveAsDialog;
var
  D: PDialog;
begin
  D := TFileDialog.Init('*.*', 'Save file as', '~N~ame',
    fdOkButton + fdHelpButton + fdNoLoadDir, 101);
  RezFile.Put(D, 'SaveAsDialog');
  D.Done;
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
  Writeln(F, 'HELP16 RCDATA DEMOHELP16bits.HLP');
  Writeln(F, 'HELP3264 RCDATA DEMOHELP.HLP');
  Writeln(F, 'TVRDEMO_ICO ICON Turbo.Ico');
  Writeln(F, 'DSK RCDATA TVRDEMO.DSK');
  Writeln(F, 'TXT RCDATA HelloWorld.txt');
  CloseFile(F);
end;


begin
  try
    { Set to True if you want to generate the resource in 16-bit format }
    DRIVERS.SetTextAndBGDColor(TCRTColor.crtcl_Blue, TCRTColor.crtcl_White);
    GotoXY(0, 0);
    PrintStr('***** Please Wait...Generating resources TVRDEMO.TVR. *****');
    objects.IsWin16 := False;
    RezStream := TReadTVRStream.Init(CTVRFilePath, stCreate, 4096);
    RezFile := TResourceFile.Init(RezStream);
    try
      CreateStrings;
      CreateMenu;
      CreateStatusLine;
      CreateFileOpenDialog;
      CreateAboutDialog;
      CreateColorSelDialog;
      CreateChDirDialog;
      CreateFindDialog;
      CreateReplaceDialog;
      CreateSaveAsDialog;
    finally
      CreateRCFile(RezStream.FN);
      RezFile.Done;
      RezStream.Done;
      GotoXY(0, 1);
      PrintStr('***** Resource TVRDEMO.TVR generated successfully *****');
      Objects.WaitTime(1500);
    end;

  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
