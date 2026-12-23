{************************************************}
{                                                }
{   Turbo Vision 2.0 Demo                        }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}
program InsWin;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  objects,
  APP,
  DRIVERS,
  MENUS,
  VIEWS,
  DIALOGS,
  VALIDATE,
  HISTLIST,
  MEMORY;


const
  cmNewWin = 2000;

type
  TInsApp = class(TApplication)
    WinCount: Integer;
    constructor Init; reintroduce;
    procedure HandleEvent(var Event: TEvent); override;
    procedure InitMenuBar; override;
  end;


constructor TInsApp.Init;
begin
  inherited Init;
end;

procedure TInsApp.HandleEvent(var Event: TEvent);
var
  R: TRect;
  ANewWin : PWindow;
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    if Event.Command = cmNewWin then
    begin
      Inc(WinCount);
      Desktop.GetExtent(R);
      ANewWin := PWindow.Init(R, 'Test window', WinCount);
      ANewWin.Palette := WinCount mod 3;
      InsertWindow(ANewWin);
    end;
  end;
end;

procedure TInsApp.InitMenuBar;
var
  R: TRect;
begin
  GetExtent(R);
  R.B.Y := R.A.Y + 1;
  MenuBar := PMenuBar.Init(R, NewMenu(
    NewItem('~A~dd window', 'F3', kbF3, cmNewWin, hcNoContext, nil)));
end;


var
  InsApp: TInsApp;


begin
  try
    InsApp := TInsApp.Init;
    try
      InsApp.Run;
    finally
      InsApp.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
