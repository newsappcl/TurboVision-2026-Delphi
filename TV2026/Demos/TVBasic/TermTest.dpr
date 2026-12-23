{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Turbo Vision Unit                               }
{                                                       }
{       Copyright (c) 1992 Borland International        }
{                                                       }
{*******************************************************}

program TermTest;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  objects,
  DRIVERS,
  MEMORY,
  VIEWS,
  APP,
  DIALOGS,
  MENUS,
  TEXTVIEW;


type
  TTermWin = class;

  PTermWin = TTermWin;

  TTermWin = class(TWindow)
    TermText: Text;
    Terminal: PTerminal;
    constructor Init;  reintroduce;
    procedure HandleEvent(var Event: TEvent); override;
  end;

  TTermApp = class(TApplication)
    constructor Init;
    procedure InitStatusLine; override;
  end;

constructor TTermWin.Init;
var
  R: TRect;
  HScrollBar, VScrollBar: PScrollBar;
begin
  Desktop.GetExtent(R);
  inherited Init(R, 'Terminal test window', wnNoNumber);
  R.Grow(-1, -1);
  HScrollBar := StandardScrollBar(sbHorizontal or sbHandleKeyboard);
  Insert(HScrollBar);
  VScrollBar := StandardScrollBar(sbVertical or sbHandleKeyboard);
  Insert(VScrollBar);

  Terminal := TTerminal.Init(R, HScrollBar, VScrollBar, 8192);
  if Application.ValidView(Terminal) <> nil then
  begin
    AssignDevice(TermText, Terminal);
    Rewrite(TermText);
    Insert(Terminal);
  end;
end;

procedure TTermWin.HandleEvent(var Event: TEvent);
var
  LocalPt : Objects.TPoint;
begin
  if Event.What and evMouseDown <> 0 then
  begin
    Self.MakeLocal(Event.Where, LocalPt);
    if Event.Buttons and mbLeftButton <> 0 then
      Write(TermText, 'Left  ')
    else
      Write(TermText, 'Right ');
    Write(TermText, 'GLB(',Event.Where.X, ',', Event.Where.Y, ') - ');
    Write(TermText, 'LOC(',LocalPt.X, ',', LocalPt.Y, ')');
    Writeln(TermText);
  end;
  inherited HandleEvent(Event);
end;

constructor TTermApp.Init;
var
  TextWin: PTermWin;
begin
  inherited Init;
  TextWin:= PTermWin.Init;
  if ValidView(TextWin) <> nil then
    InsertWindow(TextWin);
end;

procedure TTermApp.InitStatusLine;
var
  R: TRect;
begin
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  StatusLine := PStatusLine.Init(R, NewStatusDef(0, $FFFF,
    NewStatusKey('Click mouse in window, or ~Alt+X~ to exit', kbAltX, cmQuit,
    StdStatusKeys(nil)), nil));
end;

var
  TermApp: TTermApp;


begin
  try
    TermApp := TTermApp.Init;
    try
      TermApp.Run;
    finally
      TermApp.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
