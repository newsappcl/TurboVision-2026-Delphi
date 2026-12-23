{************************************************}
{                                                }
{   Turbo Vision Demo                            }
{   Copyright (c) 1990 by Borland International  }
{                                                }
{************************************************}

{ Mouse option dialog used by TVDEMO.PAS and TVRDEMO.PAS }

unit MouseDlg;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Drivers, Objects, Views, Dialogs;

const
  CClickTester : shortstring = #7#8;

type
  TClickTester = class;
  TMouseDialog = class;

  PClickTester = TClickTester;
  PMouseDialog = TMouseDialog;

  { TClickTester }

  {Palette layout}
  { 0 = Unclicked }
  { 1 = Clicked }

  TClickTester = class(TStaticText)
    Clicked: Boolean;
    constructor Init(var Bounds: TRect; AText: shortstring); reintroduce;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Draw; override;
  end;

  { TMouseDialog }

  TMouseDialog = class(TDialog)
    MouseScrollBar: PScrollBar;
    OldDelay: Word;
    constructor Init; reintroduce;
    constructor Load(var S: TStream); override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Store(var S: TStream); override;
  end;

implementation

{ TClickTester }

constructor TClickTester.Init(var Bounds: TRect; AText: shortString);
begin
  inherited Init(Bounds, AText);
  Clicked := False;
end;

function TClickTester.GetPalette: PPalette;
const
  P: Pointer = @CClickTester;
begin
  GetPalette := P;
end;

procedure TClickTester.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if (Event.What = evMouseDown) then
  begin
    if Event.Double then
    begin
      Clicked := not Clicked;
      DrawView;
    end;
    ClearEvent(Event);
  end;
end;

procedure TClickTester.Draw;
var
  B: TDrawBuffer;
  C: Byte;
  S: shortString;
begin
  if Clicked then C := GetColor(2)
  else C := GetColor(1);
  MoveChar(B, ' ', C, Size.X);
  Self.GetText(S);
  MoveStr(B, S, C);
  WriteLine(0, 0, Size.X, 1, B);
end;

{ TMouseDialog }

constructor TMouseDialog.Init;
var
  R: TRect;
begin
  R.Assign(0, 0, 34, 12);
  inherited Init(R, 'Mouse options');
  Options := Options or ofCentered;

  R.Assign(3, 4, 30, 5);
  MouseScrollBar := TScrollBar.Init(R);
  MouseScrollBar.SetParams(1, 1, 20, 20, 1);
  MouseScrollBar.Options := MouseScrollBar.Options or ofSelectable;
  MouseScrollBar.SetValue(DoubleDelay);
  Insert(MouseScrollBar);
  R.Assign(2, 2, 21, 3);
  Insert(TLabel.Init(R, '~M~ouse double click', MouseScrollBar));

  R.Assign(3, 3, 30, 4);
  Insert(TClickTester.Init(R, 'Fast       Medium      Slow'));

  R.Assign(3, 6, 30, 7);
  Insert(TCheckBoxes.Init(R,
    NewSItem('~R~everse mouse buttons', nil)));

  OldDelay := DoubleDelay;

  R.Assign(9, 9, 19, 11);
  Insert(TButton.Init(R, 'O~K~', cmOk, bfDefault));
  Inc(R.A.X, 12); Inc(R.B.X, 12);
  Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));

  SelectNext(False);
end;

constructor TMouseDialog.Load(var S: TStream);
begin
  inherited Load(S);
  GetSubViewPtr(S, MouseScrollBar);
  MouseScrollBar.SetValue(DoubleDelay);
end;

procedure TMouseDialog.HandleEvent(var Event: TEvent);
begin
  if (Event.What = evCommand) and (Event.Command = cmCancel) then
    DoubleDelay := OldDelay;
  inherited HandleEvent(Event);
  case Event.What of
    evBroadcast:
      if Event.Command = cmScrollBarChanged then
      begin
        DoubleDelay := MouseScrollBar.Value;
        ClearEvent(Event);
      end;
  end;
end;

procedure TMouseDialog.Store(var S: TStream);
begin
  inherited Store(S);
  PutSubViewPtr(S, MouseScrollBar);
end;


end.
