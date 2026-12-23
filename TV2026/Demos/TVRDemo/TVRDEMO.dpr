{************************************************}
{                                                }
{   Turbo Vision Demo                            }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

{ Turbo Vision demo program. This program demonstrates the use of
  resource files to build a Turbo Vision application.
  This program duplicates the functionality of TVDEMO but gets the
  definition of menus, status line, and various dialogs off of a
  resource file. GENRDEMO.DPROJ generates the resource file that is
  used by this program.  Before running this program, you must
  execute GENTRVDEMO, which generates the TVRDEMO.TVR resource;
  this file is encapsulated within TVRDEMO.CR using the RCDATA
  directive. This is necessary so that "TWinResourceStream" can
  locate the TVR resource inside the TVRDEMO.EXE executable.

  Note: This program was originally designed for real-mode use only,
  but it can now be run on 32-bit and 64-bit platforms.
}

program TVRDEMO;

{$APPTYPE CONSOLE}

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}


{$R 'TVRDEMO.res' 'resources\TVRDEMO.rc'}


uses
  System.SysUtils,
  objects,
  MEMORY,
  DRIVERS,
  VIEWS,
  APP,
  MENUS,
  DIALOGS,
  STDDLG,
  HISTLIST,
  MSGBOX,
  ASCIITab,
  CALC,
  CALENDAR,
  GADGETS,
  HelpFile,
  MouseDlg,
  PUZZLE,
  COLORSEL,
  EDITORS,
  VALIDATE,
  OSshell,
  TEXTVIEW,
  winclpb,
  DEMOHELP in 'resources\DEMOHELP.PAS',
  DEMOCMDS in 'SCR_TVDEMO\DEMOCMDS.pas',
  DEMOSTRS in 'SCR_TVDEMO\DEMOSTRS.pas';

const
  HeapSize = 48 * (1024 div 16);  { Save 48k heap for main program }

  { Desktop file signature information }
  SignatureLen = 21;
  DSKSignature : string[SignatureLen] = 'TV Demo Desktop File'#26;

var
  ClipWindow: PEditWindow;

type
  TTVDemo = class;
  TProtectedStream = class;

  PTVDemo = TTVDemo;
  PProtectedStream = TProtectedStream;

  { TTVDemo }


  TTVDemo = class(TApplication)
    Clock: PClockView;
    Heap: PHeapView;
    constructor Init; reintroduce;
    destructor Done; override;
    procedure FileOpen(WildCard: PathStr);
    function OpenEditor(FileName: FNameStr; Visible: Boolean): PEditWindow;
    procedure GetEvent(var Event: TEvent); override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Idle; override;
    procedure InitMenuBar; override;
    procedure InitStatusLine; override;
    procedure InitWindowsClipBoard; override;
    procedure LoadDesktop(var S: TStream);
    procedure OutOfMemory; override;
    procedure StoreDesktop(var S: TStream);
  end;

  TProtectedStream = class(TWinResourceStream)
    procedure Error(Code, Info: Integer); override;
  end;

var
  RezFile: PResourceFile;
  RezStream: PProtectedStream;
  Strings: PStringList;


  CAddAppHlpColor      : shortString;
  CAddAppHlpBlackWhite : shortString;
  CAddAppHlpMonochrome : shortString;

{ CalcHelpName }

function CalcHelpName: PathStr;
var
  Dir: DirStr;
begin
  Dir := GetAppDirectory;
  if Dir[Length(Dir)] = '\' then
    Dec(Dir[0]);

  if DRIVERS.FExist(Dir + '\DEMOHELP.HLP') then
    Result := Dir + '\DEMOHELP.HLP'
  else
    Result := '';
end;

{ Resource MessageBox wrappers }

function RMessageBox(StrNum: Word; Param: Pointer; Flags: Word): Word;
begin
  RMessageBox := MessageBox(Strings.Get(StrNum), Param, Flags);
end;

function RMessageBoxRect(var Rect: TRect; StrNum: Word; Param: Pointer;
  Flags: Word): Word;
begin
  RMessageBoxRect := MessageBoxRect(Rect, Strings.Get(StrNum), Param,
    Flags);
end;

{ Editor dialog call-back }

function DoEditDialog(Dialog: Integer; Info: Pointer): Word;
var
  R: TRect;
  T: TPoint;

  function ExecDialog(const Dialog: shortString; Param: Pointer): Word;
  begin
    Result := Application.ExecuteDialog(PDialog(RezFile.Get(Dialog)),
      Param);
  end;

begin
  Result := Word(-1);
  case Dialog of
    edOutOfMemory:
      Result := RMessageBox(sNoMem, nil, mfError + mfOkButton);
    edReadError:
      Result := RMessageBox(sErrorReading, @Info, mfError + mfOkButton);
    edWriteError:
      Result := RMessageBox(sErrorWriting, @Info, mfError + mfOkButton);
    edCreateError:
      Result := RMessageBox(sErrorCreating, @Info, mfError + mfOkButton);
    edSaveModify:
      Result := RMessageBox(sModified, @Info, mfInformation + mfYesNoCancel);
    edSaveUntitled:
      Result := RMessageBox(sSaveUntitled, nil, mfInformation + mfYesNoCancel);
    edSaveAs:
      Result := ExecDialog('SaveAsDialog', Info);
    edFind:
      Result := ExecDialog('FindDialog', Info);
    edSearchFailed:
      Result := RMessageBox(sStrNotFound, nil, mfError + mfOkButton);
    edReplace:
      Result := ExecDialog('ReplaceDialog', Info);
    edReplacePrompt:
      begin
        { Avoid placing the dialog on the same line as the cursor }
        R.Assign(0, 1, 40, 8);
        R.Move((Desktop.Size.X - R.B.X) div 2, 0);
        Desktop.MakeGlobal(R.B, T);
        Inc(T.Y);
        if TPoint(Info^).Y <= T.Y then
          R.Move(0, Desktop.Size.Y - R.B.Y - 2);
        DoEditDialog := RMessageBoxRect(R, sReplace, nil,
          mfYesNoCancel + mfInformation);
      end;
  end;
end;

{ TProtectedStream }

procedure TProtectedStream.Error(Code, Info: Integer);
begin
  DoneHistory;
  DoneSysError;
  DoneEvents;
  DoneVideo;
  DoneMemory;

  Writeln('Error in stream: Code = ', Code, ' Info = ', Info);
  System.Write('Press ENTER TO FINISH...');
  Readln;
  Halt(1);
end;

{ TTVDemo }
constructor TTVDemo.Init;
var
  R       : TRect;
  I       : Integer;
  FileName: PathStr;
begin
  CAddAppHlpColor      := CAppColor + CHelpColor;
  CAddAppHlpBlackWhite := CAppBlackWhite + CHelpBlackWhite;
  CAddAppHlpMonochrome := CAppMonochrome + CHelpMonochrome;

  { Initalize editor heap }
  MaxHeapSize := HeapSize;

  { Initialize resource file }
  RezStream := TProtectedStream.Init('TVRDEMO', TV_RT_RCDATA);
  RezFile := TResourceFile.Init(RezStream);

  RegisterType(RStringList);
  Strings := PStringList(RezFile.Get('Strings'));

  SaveEmbeddedFileFromResource('HELP16', 'DEMOHELP.HLP');
  //SaveEmbeddedFileFromResource('HELP3264', 'DEMOHELP.HLP');

  if not DRIVERS.FExist('TVRDEMO.DSK') then
    SaveEmbeddedFileFromResource('DSK', 'TVRDEMO.DSK');

  if not DRIVERS.FExist('HelloWorld.txt') then
    SaveEmbeddedFileFromResource('TXT', 'HelloWorld.txt');

  inherited Init;

  { Initialize demo gadgets }

  //AppPalette:= apMonochrome;

  GetExtent(R);
  R.A.X := R.B.X - 9; R.B.Y := R.A.Y + 1;
  Clock := TClockView.Init(R);
  Insert(Clock);

  GetExtent(R);
  Dec(R.B.X);
  R.A.X := R.B.X - 9; R.A.Y := R.B.Y - 1;
  Heap := THeapView.Init(R);
  Insert(Heap);

  DisableCommands([cmSave, cmSaveAs, cmCut, cmCopy, cmPaste, cmClear,
    cmUndo, cmFind, cmReplace, cmSearchAgain, cmCloseAll]);
  EditorDialog := DoEditDialog;
  ClipWindow := OpenEditor('', False);
  if ClipWindow <> nil then
  begin
    Editors.SetClipboardEditor(ClipWindow.Editor);
    ClipWindow.Editor.CanUndo := False;
  end;

  for I := 1 to ParamCount do
  begin
    FileName := PathStr(ParamStr(I));
    if FileName[Length(FileName)] = '\' then
      FileName := FileName + '*.*';
    if (Pos('?', String(FileName)) = 0) and (Pos('*', String(FileName)) = 0) then
      OpenEditor(FExpand(FileName), True)
    else
      FileOpen(FileName);
  end;
end;

destructor TTVDemo.Done;
begin
  if RezFile <> nil then
    RezFile.Done;
  if RezStream <> nil then
    RezStream.Done;
  if Strings <> nil then
    Strings.Done;
  inherited Done;
end;

function TTVDemo.OpenEditor(FileName: FNameStr; Visible: Boolean): PEditWindow;
var
  P: PView;
  R: TRect;
begin
  DeskTop.GetExtent(R);
  P := Application.ValidView(TEditWindow.Init(R, FileName, wnNoNumber));
  if not Visible then
    P.Hide;
  DeskTop.Insert(P);
  OpenEditor := PEditWindow(P);
end;

procedure TTVDemo.FileOpen(WildCard: PathStr);
var
  FileName: PathStr;
  Dlg : PDialog;
begin
  if WildCard = '' then
    FileName := '*.*'
  else
    FileName := WildCard;
  Dlg := PDialog(RezFile.Get('FileOpenDialog'));
  if ExecuteDialog(Dlg, @FileName) <> cmCancel then
    OpenEditor(FileName, True);
end;

procedure TTVDemo.GetEvent(var Event: TEvent);
var
  W: PWindow;
  HFile: PHelpFile;
  HelpStrm: PDosStream;
const
  HelpInUse: Boolean = False;
begin
  inherited GetEvent(Event);
  case Event.What of
    evCommand:
      if (Event.Command = cmHelp) and not HelpInUse then
      begin
        HelpInUse := True;
        HelpStrm := TDosStream.Init(CalcHelpName, stOpenRead);
        HFile := THelpFile.Init(HelpStrm);
        if HelpStrm.Status <> stOk then
        begin
          RMessageBox(sErrorHelp, nil, mfError + mfOkButton);
          HFile.Done;
        end
        else
        begin
          W := THelpWindow.Init(HFile, GetHelpCtx);
          if ValidView(W) <> nil then
          begin
            ExecView(W);
            W.Done;
          end;
          ClearEvent(Event);
        end;
        HelpInUse := False;
      end;
    evMouseDown:
      if Event.Buttons <> 1 then Event.What := evNothing;
  end;
end;

function TTVDemo.GetPalette: PPalette;
const
  CNewColor      : Pointer = @CAddAppHlpColor;
  CNewBlackWhite : Pointer = @CAddAppHlpBlackWhite;
  CNewMonochrome : Pointer = @CAddAppHlpMonochrome;
  P: array[apColor..apMonochrome] of Pointer = (@CNewColor, @CNewBlackWhite, @CNewMonochrome);
begin
  Result := PPalette(P[AppPalette]^);
end;

procedure TTVDemo.HandleEvent(var Event: TEvent);

procedure ChangeDir;
begin
  ExecuteDialog(PDialog(RezFile.Get('ChDirDialog')), nil);
end;

procedure Puzzle;
var
  P: PPuzzleWindow;
begin
  P := TPuzzleWindow.Init;
  P.HelpCtx := hcPuzzle;
  InsertWindow(P);
end;

procedure Calendar;
var
  P: PCalendarWindow;
begin
  P := TCalendarWindow.Init;
  P.HelpCtx := hcCalendar;
  InsertWindow(P);
end;

procedure About;
var
  D: PDialog;
  Control: PView;
  //R: TRect;
begin
  Control := PView(RezFile.Get('AboutDialog'));
  D := PDialog(Control);
  ExecuteDialog(D, nil);
end;

procedure AsciiTab;
var
  P: PAsciiChart;
begin
  P := TAsciiChart.Init;
  P.HelpCtx := hcAsciiTable;
  InsertWindow(P);
end;

procedure Calculator;
var
  P: PCalculator;
begin
  P := TCalculator.Init;
  P.HelpCtx := hcCalculator;
  InsertWindow(P);
end;

procedure Colors;
begin
  if ExecuteDialog(PDialog(RezFile.Get('ColorSelectDialog')),
    Application.GetPalette) <> cmCancel then
  begin
    DoneMemory;
    ReDraw;
  end;
end;

procedure Mouse;
var
  D: PDialog;
begin
  D := TMouseDialog.Init;
  D.HelpCtx := hcOMMouseDBox;
  ExecuteDialog(D, @MouseReverse);
end;

procedure RetrieveDesktop;
var
  S: PStream;
  Signature: string[SignatureLen];
  P : PView;
begin
  S := TBufStream.Init('TVRDEMO.DSK', stOpenRead, 1024);
  if LowMemory then OutOfMemory
  else if S.Status <> stOk then
    RMessageBox(sErrorOpenDesk, nil, mfOkButton + mfError)
  else
  begin
    Signature[0] := Char(SignatureLen);
    S.Read(Signature[1], SignatureLen);
    if Signature = DSKSignature then
    begin
      LoadDesktop(S);
      LoadIndexes(S);
      LoadHistory(S);
      if S.Status <> stOk then
        RMessageBox(sErrorReadingDesk, nil, mfOkButton + mfError)
      else begin
        Drivers.ShowHideCursor(False);
        P := Self.Current;
        if (P <> nil) and (P <> Self) then
        begin
          P := PGroup(P).Current;
          if (P <> nil) and (P is PWindow) then
          begin
            P := PWindow(P).Current;
            if P <> nil then
              P.SetState(sfCursorVis, True);
          end;
        end;
      end;
    end
    else
      RMessageBox(sDeskInvalid, nil, mfOkButton + mfError);
  end;
  S.Done;
end;

procedure SaveDesktop;
var
  S: PStream;
  F: File;
begin
  S := TBufStream.Init('TVRDEMO.DSK', stCreate, 1024);
  if not LowMemory and (S.Status = stOk) then
  begin
    S.Write(DSKSignature[1], SignatureLen);
    StoreDesktop(S);
    StoreIndexes(S);
    StoreHistory(S);
    if S.Status <> stOk then
    begin
      RMessageBox(sErrorDeskCreate, nil, mfOkButton + mfError);
      {$I-}
      S.Done;
      Assign(F, 'TVRDEMO.DSK');
      Erase(F);
      Exit;
    end;
  end;
  S.Done;
end;

procedure FileNew;
begin
  OpenEditor('', True);
end;

procedure ShowClip;
begin
  ClipWindow.Select;
  ClipWindow.Show;
end;

begin
  inherited HandleEvent(Event);
  case Event.What of
    evCommand:
      begin
        case Event.Command of
          cmOpen: FileOpen('*.txt');
          cmNew: FileNew;
          cmShowClip: ShowClip;
          cmChangeDir: ChangeDir;
          cmAbout: About;
          cmPuzzle: Puzzle;
          cmCalendar: Calendar;
          cmAsciiTab: AsciiTab;
          cmCalculator: Calculator;
          cmColors: Colors;
          cmMouse: Mouse;
          cmSaveDesktop: SaveDesktop;
          cmRetrieveDesktop:
            begin
              RetrieveDesktop;
            end
        else
          Exit;
        end;
        ClearEvent(Event);
      end;
  end;
end;

function IsTileable(P: PView; DataTest : Pointer): Boolean;
begin
  IsTileable := (P.Options and ofTileable <> 0) and
    (P.State and sfVisible <> 0);
end;

procedure TTVDemo.Idle;
begin
  inherited Idle;
  if Desktop.FirstThat(@IsTileable, nil) <> nil then
    EnableCommands([cmTile, cmCascade])
  else
    DisableCommands([cmTile, cmCascade]);

  //DisableCommands([cmClose]);
end;

procedure TTVDemo.InitMenuBar;
var
  R: Objects.TRect;
  B : Boolean;
begin
  B := CONVERT_STRINGS_TO_OEMPAGE;
  CONVERT_STRINGS_TO_OEMPAGE := False;
  GetExtent(R);
  R.B.Y := R.A.Y + 1; // Barra superior de 1 línea de alto
  MenuBar := PMenuBar(RezFile.Get('MenuBar'));
  MenuBar.ChangeBounds(R);
  CONVERT_STRINGS_TO_OEMPAGE := B;
end;

procedure TTVDemo.InitStatusLine;
var
  R: Objects.TRect;
begin
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  StatusLine := PStatusLine(RezFile.Get('StatusLine'));
  StatusLine.ChangeBounds(R);
end;

procedure TTVDemo.InitWindowsClipBoard;
begin
  EnableWindowsClipboard;
end;

procedure TTVDemo.OutOfMemory;
begin
  RMessageBox(sNoMem, nil, mfError + mfOkButton);
end;

{ Since the safety pool is only large enough to guarantee that allocating
  a window will not run out of memory, loading the entire desktop without
  checking LowMemory could cause a heap error.  This means that each
  window should be read individually, instead of using Desktop's Load.
}

procedure CloseView(P: PView; DataTest : Pointer);
begin
  Message(P, evCommand, cmClose, nil);
end;

procedure TTVDemo.LoadDesktop(var S: TStream);
var
  P: PView;
  Pal: PString;
  ActualPal: PString;
begin
  if Desktop.Valid(cmClose) then
  begin
    Desktop.ForEach(@CloseView, nil); { Clear the desktop }
    repeat
      P := PView(S.Get);
      Desktop.InsertBefore(ValidView(P), Desktop.Last);
    until P = nil;
    Pal := S.ReadStr;
    if Pal <> nil then
    begin
      ActualPal := PString(Application.GetPalette);
      Move(Pal^, ActualPal^, Length(Pal^) + 1);
      DoneMemory;
      Application.ReDraw;
      DisposeStr(Pal);
    end;
  end;
end;

procedure WriteView(P: PView; DataTest : Pointer);
var
  S : PStream;
begin
  S := PStream(DataTest^);
  if P <> Desktop.Last then
    S.Put(P);
end;


procedure TTVDemo.StoreDesktop(var S: TStream);
var
  Pal: PString;
begin
  Desktop.ForEach(@WriteView, @S);
  S.Put(nil);
  Pal := PString(Application.GetPalette);
  S.WriteStr(Pal);
end;


var
  PDemo : PTVDemo;

begin
  try
    PDemo := TTVDemo.Init;
    try
      PDemo.Run;
    finally
      PDemo.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.

