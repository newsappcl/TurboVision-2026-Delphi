program PickList;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  objects,
  DRIVERS,
  MEMORY,
  VIEWS,
  APP,
  DIALOGS;

const
  cmChangeCol = 99;

type
  TCityColl = class;
  TPickLine = class;
  TPickWindow = class;

  PCityColl = TCityColl;
  PPickLine = TPickLine;
  PPickWindow = TPickWindow;

  TCityColl = class(TStringCollection)
    constructor Init; reintroduce;
  end;


  TPickLine = class(TInputLine)
    procedure HandleEvent(var Event: TEvent); override;
  end;


  TPickWindow = class(TDialog)
    LB : PListBox;
    constructor Init; reintroduce;
    procedure HandleEvent(var Event: TEvent); override;
  end;

  TPickApp = class(TApplication)
    PickWindow: PPickWindow;
    constructor Init; reintroduce;
  end;

constructor TCityColl.Init;
begin
  inherited Init(10, 10);
  Insert(NewStr('Scotts Valley'));
  Insert(NewStr('Sydney'));
  Insert(NewStr('Copenhagen'));
  Insert(NewStr('London'));
  Insert(NewStr('Paris'));
  Insert(NewStr('Munich'));
  Insert(NewStr('Milan'));
  Insert(NewStr('Tokyo'));
  Insert(NewStr('Stockholm'));
  Insert(NewStr('Santiago de Chile'));
  Insert(NewStr('Río'));
  Insert(NewStr('Lima'));
  Insert(NewStr('Valparaiso'));
end;

procedure TPickLine.HandleEvent(var Event: TEvent);
var
  pLB : PListBox;
begin
  inherited HandleEvent(Event);
  if Event.What = evBroadcast then
  begin
    case Event.Command of
      cmListItemSelected:
        begin
          pLB := PListBox(Event.InfoPtr);
          if pLB <> nil then
          begin
            Self.ChangeDataInput(pLB.GetText(pLB.Focused, 30));
            Self.Select;
          end;
          DrawView;
          ClearEvent(Event);
        end;
    end;
  end;
end;

constructor TPickWindow.Init;
var
  R: TRect;
  Control: PView;
  ScrollBar: PScrollBar;
begin
  R.Assign(0, 0, 40, 15);
  inherited Init(R, 'Pick List Window');
  Options := Options or ofCentered;
  R.Assign(5, 2, 35, 3);
  Control := PPickLine.Init(R, 30);
  Control.EventMask := Control.EventMask or evBroadcast;
  Insert(Control);

  R.Assign(4, 1, 13, 2);
  Insert(PLabel.Init(R, 'Picked:', Control));

  R.Assign(34, 5, 35, 11);
  ScrollBar:= PScrollBar.Init(R);
  Insert(ScrollBar);

  R.Assign(5, 5, 34, 11);
  LB := PListBox.Init(R, 1, ScrollBar);
  Insert(LB);
  LB.NewList(PCityColl.Init);


  R.Assign(4, 4, 12, 5);
  Insert(PLabel.Init(R, 'Items:', Control));

  //cmChangeCol
  R.Assign(5, 12, 15, 14);
  Insert(PButton.Init(R, '~2~ Col', cmChangeCol, bfNormal));


  R.Assign(25, 12, 35, 14);
  Insert(PButton.Init(R, '~Q~uit', cmQuit, bfDefault));
end;

procedure TPickWindow.HandleEvent(var Event: TEvent);
var
  pB : PButton;
  sTitle: shortString;
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmChangeCol:
        begin
          pB := PButton(Event.InfoPtr);
          sTitle := pB.GetTitle;
          if Pos(shortString('1'), sTitle) > 0 then
          begin
            if LB.NumCols = 2 then
            begin
              LB.NumCols := 1;
              pB.SetTitle('~2~ Col');
            end;
          end
          else begin
            if LB.NumCols = 1then
            begin
              LB.NumCols := 2;
              pB.SetTitle('~1~ Col');
            end;
          end;
          ClearEvent(Event);
        end;
    end;
  end;
end;

constructor TPickApp.Init;
begin
  inherited Init;
  PickWindow := PPickWindow.Init;
  InsertWindow(PickWindow);
end;

var
  PickApp: TPickApp;

begin
  try
    PickApp := TPickApp.Init;
    try
      PickApp.Run;
    finally
      PickApp.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
