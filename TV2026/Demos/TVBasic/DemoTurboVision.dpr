program DemoTurboVision;

{$APPTYPE CONSOLE}
{$R *.res}

uses
  System.SysUtils,
  objects,
  DRIVERS,
  VIEWS,
  MENUS,
  DIALOGS,
  APP,
  MSGBOX,
  MEMORY,
  EDITORS,
  VALIDATE,
  HISTLIST,
  STDDLG,
  OSshell,
  TEXTVIEW,
  CALC,
  PUZZLE,
  ASCIITab,
  CALENDAR,
  GADGETS,
  MouseDlg;


const
  // Comandos personalizados para el menú
  cmDlgTest = 1000;
  cmCalc = 1001;
  cmPuzzle = 1002;
  cmASCII = 1003;
  cmCalendar = 1004;
  cmMouseTest = 1005;
  cmAbout = 1099;

  hcDlgTest = 1100;
  hcCalc = 1101;
  hcPuzzle = 1102;
  hcASCII = 1103;
  hcCalendar = 1104;
  hcMouseTest = 1105;
  hcOpen = 1106;
  hcAbout = 1199;

  cmOpenAdvancedDialog = 1010;
  cmClusterChanged = 1011;
  cmVerifyParams = 1012;

type
  TTutorApp = class(TApplication)
    WinCount: Integer;
    Heap: PHeapView;
    Clock: PClockView;
    constructor Init; reintroduce;
    destructor Done; override;
    procedure Idle; override;
    procedure ShowAboutDialog;
    procedure HandleEvent(var Event: TEvent); override;
    procedure InitMenuBar; override;
    procedure InitStatusLine; override;
  private
    IdleTime: DWord;
    function getToolsMenu(Next: PMenuItem): PMenuItem;
    procedure InsertNewWindow;
    procedure DoAdvancedDialog;
    procedure DoCalc;
    procedure DoPuzzle;
    procedure DoASCII;
    procedure DoCalendar;
    procedure DoTestMouse;
    procedure DoOpenDlgFile;
  end;

  TAdvDlgDat = packed record
    DataRadioButton: DWord;
    DataMultiChkBox: DWord;
    DataParam: array [0 .. 2] of NativeInt;
    DataInputLine: shortString;
    hCount: Integer;
    hDataStr: TArray<shortString>;
  end;

var
  DataDlg: TAdvDlgDat;

constructor TTutorApp.Init;
var
  R: objects.TRect;
begin
  inherited Init;

  { Initialization of the history list. }
  HISTLIST.InitHistory;

  { Integration of a clock display and monitoring of heap activity at runtime. }
  GetExtent(R);
  R.A.X := R.B.X - 9;
  R.B.Y := R.A.Y + 1;
  Clock := TClockView.Init(R);
  Insert(Clock);

  GetExtent(R);
  Dec(R.B.X);
  R.A.X := R.B.X - 9;
  R.A.Y := R.B.Y - 1;
  Heap := THeapView.Init(R);
  Insert(Heap);

  IdleTime := 0;

  { Initialization of data for the test dialog. }
  FillChar(DataDlg, SizeOf(TAdvDlgDat), 0);
  DataDlg.DataRadioButton := 2;
  DataDlg.DataMultiChkBox := $00000018;
  DataDlg.DataParam[0] := 65535;
  DataDlg.DataParam[1] := 4;
  DataDlg.DataParam[2] := 24;
end;

destructor TTutorApp.Done;
begin
  HISTLIST.DoneHistory;
  inherited Done;
end;

procedure TTutorApp.Idle;
begin
  inherited Idle;    //In the `Idle` override, the parent method must always be called.
  if CPUTime - IdleTime > 250 then
  begin
    IdleTime := CPUTime;
    Clock.Update;
    Heap.Update;
  end;
end;

procedure TTutorApp.ShowAboutDialog;
var
  Dialog: PDialog;
  R: objects.TRect;
  Control: TView;
  sTitle: shortString;
begin
  { Definition of a centered dialog box, 48 columns by 10 rows }
  R.Assign(0, 0, 48, 11);
  Dialog := TDialog.Init(R, 'About Turbo Vision');
  Dialog.Options := Dialog.Options or ofCentered;

  { We insert static text that will be part of the dialog. }
  sTitle := #3'¡ ***** HISTORY IS MADE ***** !';
  R.Assign(2, 2, Dialog.Size.X - 2, 3);
  Dialog.Insert(TStaticText.Init(R, sTitle));

  R.Assign(2, 4, Dialog.Size.X - 2, 7);
  Dialog.Insert(TStaticText.Init(R, #3'After 34 years, Turbo Vision is'#13
      + #3'resurrected from the Chilean Patagonia'#13 + #3'with the help of the AI GEMINI.'));
  R.Assign((Dialog.Size.X div 2) - 5, 8, (Dialog.Size.X div 2) + 5, 10);

  { Inserting a default button for the user to close the dialog. }
  Control := TButton.Init(R, 'O~K~', cmOk, bfDefault);
  Dialog.Insert(Control);

  Dialog.SelectNext(False);

  { Execution of the modal window on the desktop }
  Self.ExecuteDialog(Dialog, nil);
end;

{ Capture of event cycles. }
procedure TTutorApp.HandleEvent(var Event: TEvent);
begin
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmDlgTest:
        begin
          DoAdvancedDialog;
          ClearEvent(Event);
        end;
      cmCalc:
        begin
          DoCalc;
          ClearEvent(Event);
        end;
      cmPuzzle:
        begin
          DoPuzzle;
          ClearEvent(Event);
        end;
      cmASCII:
        begin
          DoASCII;
          ClearEvent(Event);
        end;
      cmCalendar:
        begin
          DoCalendar;
          ClearEvent(Event);
        end;
      cmMouseTest:
        begin
          DoTestMouse;
          ClearEvent(Event);
        end;
      cmAbout:
        begin
          ShowAboutDialog;
          ClearEvent(Event);
        end;
      cmOpen:
        begin
          DoOpenDlgFile;
          ClearEvent(Event);
        end;
      cmNew:
        begin
          ClearEvent(Event);
          InsertNewWindow;
        end;
      cmDosShell:
        begin
         // TApplication automatically executes the `OsShell` emulator;
         // the `cmOsShell` command simply needs to be included in the menu
         // or status line.
        end;
    end;
  end;
  inherited HandleEvent(Event); { Delegates base behaviors, such as cmQuit. }
end;

{ Construction of the menu bar upon application startup. }
procedure TTutorApp.InitMenuBar;
var
  R: objects.TRect;
  pFileMenu: PMenu;
  pToolsMenu: PMenu;
  pFileItemsMenu: PMenuItem;
  pDlgTestItemMenu: PMenuItem;
  pTootsMenuiItems: PMenuItem;
  pParentMenu: PMenu;
begin
  WinCount := 0;
  GetExtent(R);
  R.B.Y := R.A.Y + 1; // Barra superior de 1 línea de alto

  pFileMenu := NewMenu(StdFileMenuItems(nil));
  pToolsMenu := NewMenu(getToolsMenu(nil));

  pFileItemsMenu := NewSubMenu('~F~ile', hcNoContext, pFileMenu, nil);
  pDlgTestItemMenu := NewItem('~D~lgTest', '', kbNoKey, cmDlgTest,
    hcDlgTest, nil);
  pTootsMenuiItems := NewSubMenu('~T~ools', hcNoContext, pToolsMenu, nil);

  pFileItemsMenu.Next := pDlgTestItemMenu;
  pDlgTestItemMenu.Next := pTootsMenuiItems;

  pParentMenu := NewMenu(pFileItemsMenu);
  MenuBar := TMenuBar.Init(R, pParentMenu);
end;

{ Construction of the status line upon application startup. }
procedure TTutorApp.InitStatusLine;
begin
  inherited InitStatusLine;
end;

function TTutorApp.getToolsMenu(Next: PMenuItem): PMenuItem;
begin
  Result := NewItem('~C~alc', '', kbNoKey, cmCalc, hcCalc,
    NewItem('~P~uzzle', '', kbNoKey, cmPuzzle, hcPuzzle,
    NewItem('ASC~I~I Table', '', kbNoKey, cmASCII, hcASCII,
    NewItem('Ca~l~endar', '', kbNoKey, cmCalendar, hcCalendar,
    NewItem('Mouse ~T~est', '', kbNoKey, cmMouseTest, hcMouseTest,
    NewLine(NewItem('~A~bout', '', kbNoKey, cmAbout, hcAbout, Next)))))));
end;

{ General method for inserting a `TWindow` into the desktop. }
procedure TTutorApp.InsertNewWindow;
var
  R: TRect;
  ANewWin: PWindow;
begin
  Inc(WinCount);
  Desktop.GetExtent(R);
  { Use `wnNoNumber` if you do not wish to number the windows. }
  ANewWin := PWindow.Init(R, 'Test window', WinCount);
  InsertWindow(ANewWin);
end;

procedure TTutorApp.DoAdvancedDialog;
var
  D: PDialog;
  R: TRect;
  ControlRadio: PRadioButtons;
  ControlMulti: PMultiCheckBoxes;
  ControlParam: PParamText;
  ControlInput: PInputLine;
  ControlHistory: PHistory;
  sItem: PSItem;
  sItemNext: PSItem;

  procedure LoadDataHistory;
  var
    I: Integer;
  begin
    DataDlg.hCount := HISTLIST.HistoryCount(1);
    setLength(DataDlg.hDataStr, DataDlg.hCount);

    for I := 0 to DataDlg.hCount - 1 do
      DataDlg.hDataStr[I] := HISTLIST.HistoryStr(1, I);
  end;

begin
  R.Assign(5, 2, 76, 22);
  D := TDialog.Init(R, 'Advanced TV Component Audit');
  if D = nil then
    Exit;
  D.Options := D.Options or ofCentered;
  // "~" = ALT+126   ==== ~%c~ = ShortCut

  R.Assign(3, 3, 25, 6);
  sItem := objects.addSItem(nil, 'OS Architecture');
  sItemNext := objects.addSItem(sItem, 'Win32 (x86)');
  objects.addSItem(sItemNext, 'Win64 (x64)');
  ControlRadio := TRadioButtons.Init(R, sItem);
  D.Insert(ControlRadio);
  R.Assign(3, 2, 25, 3);
  D.Insert(TLabel.Init(R, '~T~arget Platform', ControlRadio));


  R.Assign(3, 10, 32, 14);
  sItem := objects.addSItem(nil, 'Cache Modes');
  sItemNext := objects.addSItem(sItem, 'Level L1 (Data)');
  sItemNext := objects.addSItem(sItemNext, 'Level L2 (Core)');
  objects.addSItem(sItemNext, 'Level L3 (Global)');
  ControlMulti := TMultiCheckBoxes.Init(R, sItem, 3, cfTwoBits, 'ABC');
  D.Insert(ControlMulti);
  R.Assign(3, 9, 32, 10);
  D.Insert(TLabel.Init(R, 'Comple~x~ BitMask States', ControlMulti));

  R.Assign(35, 3, 68, 7);
  ControlParam := TParamText.Init(R,
    #3'System Metrics:'#13#10'RAM Cells: %d'#13#10#3+
    'Pipe Threads: %d'#13#10#5'FPS Cycles: %d', 3);
  D.Insert(ControlParam);

  LoadDataHistory;
  if DataDlg.hCount > 0 then
    DataDlg.DataInputLine := DataDlg.hDataStr[0]
  else
    DataDlg.DataInputLine := 'No History';
  R.Assign(35, 10, 66, 11);
  ControlInput := TInputLine.Init(R, 64);
  D.Insert(ControlInput);
  R.Assign(35, 9, 66, 10);
  D.Insert(TLabel.Init(R, '~H~istorical Command Log', ControlInput));

  R.Assign(65, 10, 68, 11);
  ControlHistory := THistory.Init(R, ControlInput, 1);
  D.Insert(ControlHistory);

  R.Assign(35, 17, 48, 19);
  D.Insert(TButton.Init(R, '~O~k', cmOk, bfNormal)); // bfDefault));

  R.Assign(52, 17, 65, 19);
  D.Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));

  if Application.ExecuteDialog(D, @DataDlg) <> cmCancel then
  begin
    // If the user presses "OK", the "DataDlg" structure is updated
    // with the latest data captured from the dialog components.
    // This approach is crucial, because when the dialog closes, TV calls
    // the destructors for all its components, making it impossible to
    // retrieve their final data once the dialog has been closed.
    // RadioData := DataDlg.DataRadioButton;
    // MultiData := DataDlg.DataMultiChkBox;
    // sTxt      := DataDlg.DataInputLine;
    LoadDataHistory;
  end;
end;

procedure TTutorApp.DoCalc;
begin
  InsertWindow(TCalculator.Init);
end;

procedure TTutorApp.DoPuzzle;
begin
  InsertWindow(TPuzzleWindow.Init);
end;

procedure TTutorApp.DoASCII;
begin
  InsertWindow(TASCIIChart.Init);
end;

procedure TTutorApp.DoCalendar;
begin
  InsertWindow(TCalendarWindow.Init);
end;

procedure TTutorApp.DoTestMouse;
var
  pTM: PMouseDialog;
begin
  pTM := TMouseDialog.Init;
  if Application.ExecuteDialog(pTM, nil) <> cmCancel then
  begin

  end;
end;

procedure TTutorApp.DoOpenDlgFile;
var
  FileName: PathStr;
  Dlg : PDialog;
begin
  FileName := '*.*';
  Dlg := TFileDialog.Init(FileName, 'Open a File', '~N~ame',
         fdOpenButton + fdHelpButton + fdNoLoadDir, 100);
  if ExecuteDialog(Dlg, @FileName) <> cmCancel then
  begin
    //OpenEditor(FileName, True);
  end;

  //P.HelpCtx := hcOpen;

end;

var
  TutorApp: TTutorApp;

begin
  try
    TutorApp := TTutorApp.Init;
    try
      TutorApp.Run;
    finally
      TutorApp.Done;
    end;

  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;

end.
