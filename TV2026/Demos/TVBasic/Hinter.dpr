program Hinter;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  objects,
  DRIVERS,
  MEMORY,
  VIEWS,
  MENUS,
  APP;


const
  hcFile = 1001; hcFileNew = 1002; hcFileOpen = 1003;
  hcFileExit = 1004; hcTest = 1005; hcWindow = 1100;
  cmFileNew = 98; cmFileOpen = 99;

type
  THintStatusLine = class;
  THintApp = class;

  PHintStatusLine = THintStatusLine;


  THintStatusLine = class(TStatusLine)
    function Hint(AHelpCtx: Word): shortString; override;
  end;

  THintApp = class(TApplication)
    constructor Init;
    procedure InitMenuBar; override;
    procedure InitStatusLine; override;
  end;

function THintStatusLine.Hint(AHelpCtx: Word): shortString;
begin
  case AHelpCtx of
    hcDragging: Hint := 'You''re dragging me!';
    hcFile: Hint := 'This is the File menu';
    hcFileNew: Hint := 'Create a new file';
    hcFileOpen: Hint := 'Open an existing file';
    hcFileExit: Hint := 'Terminate the application';
    hcTest: Hint := 'This is a test. This is only a test.';
    hcWindow: Hint := 'This is a window';
  else
    Hint := '';
  end;
end;

constructor THintApp.Init;
var
  R: TRect;
  Window: PWindow;
begin
  inherited Init;
  Desktop.GetExtent(R);
  Window := PWindow.Init(R, 'A window', wnNoNumber);
  Window.HelpCtx := hcWindow;
  InsertWindow(Window);
end;

procedure THintApp.InitMenuBar;
var
  R: TRect;
begin
  GetExtent(R);
  R.B.Y := R.A.Y + 1;
  MenuBar := PMenuBar.Init(R, NewMenu(
    NewSubMenu('~F~ile', hcFile, NewMenu(
      NewItem('~N~ew', '', kbNoKey, cmFileNew, hcFileNew,
      NewItem('~O~pen...', 'F3', kbF3, cmFileOpen, hcFileOpen,
      NewLine(
      NewItem('E~x~it', 'Alt+X', kbAltX, cmQuit, hcFileExit,
      nil))))),
      NewItem('~T~est', '', kbNoKey, cmError, hcTest, nil))));
end;

procedure THintApp.InitStatusLine;
var
  R: TRect;
begin
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  StatusLine := PHintStatusLine.Init(R,
    NewStatusDef(0, $FFFF, StdStatusKeys(nil), nil));
end;

var
  HintApp: THintApp;


begin
  try
    HintApp := THintApp.Init;
    try
      HintApp.Run;
    finally
      HintApp.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
