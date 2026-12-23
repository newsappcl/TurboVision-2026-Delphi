program TVTemplate;

{$APPTYPE CONSOLE}

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

{$R *.res}

uses
  System.SysUtils,
  Objects,
  Drivers,
  Memory,
  HistList,
  Views,
  Menus,
  Dialogs,
  App;

type
  TTVApplication = class(TApplication)
  public
    constructor Init; reintroduce;
    destructor Done; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Idle; override;
    procedure InitMenuBar; override;
    procedure InitStatusLine; override;
  end;

constructor TTVApplication.Init;
begin
  RezStream := TProtectedStream.Init('TVTemplate', TV_RT_RCDATA);
  RezFile   := TResourceFile.Init(RezStream);

  inherited Init;
  MaximizeScreen;
end;

destructor TTVApplication.Done;
begin
  inherited Done;
  if RezFile <> nil then
    RezFile.Done;
  if RezStream <> nil then
    RezStream.Done;
  if RezStrings <> nil then
    RezStrings.Done;
end;

procedure TTVApplication.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  case Event.What of
    evMouseDown:
      begin

      end;
    evKeyDown:
      begin

      end;
    evCommand:
      begin

      end;
    evBroadCast:
      begin

      end;
  end;
end;

procedure TTVApplication.Idle;
begin
  inherited Idle; // Always call the parent.
end;

procedure TTVApplication.InitMenuBar;
begin
  inherited InitMenuBar;
end;

procedure TTVApplication.InitStatusLine;
begin
  inherited InitStatusLine;
end;

{ Private methods }


var
  App: TTVApplication;


begin
  try
    App := TTVApplication.Init;
    try
      App.Run;
    finally
      App.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
