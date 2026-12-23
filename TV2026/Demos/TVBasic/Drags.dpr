{************************************************}
{                                                }
{   Turbo Vision 2.0 Demo                        }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}
program Drags;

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
  MEMORY;

const
  cmOpenDragWin = 1100;

type
  TFlagRecord = packed record
    DragFlags, GrowFlags, Shadow: DWord;
  end;


  TDragDialog = class;
  TDragBlock = class;
  TDragWindow = class;

  PDragDialog = TDragDialog;
  PDragBlock = TDragBlock;
  PDragWindow = TDragWindow;

  TDragDialog = class(TDialog)
    constructor Init;  reintroduce;
  end;

  TDragBlock = class(TView)
    Flags: TFlagRecord;
    constructor Init; reintroduce;
    procedure Draw; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure RepaintShadow; override;
  end;

  TDragWindow = class(TWindow)
    constructor Init; reintroduce;
  end;

  TDragApp = class(TApplication)
    constructor Init;  reintroduce;
    procedure InitStatusLine; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure OpenDragWin;
  end;

procedure GetMinMaxMove(View : PView; var Min, Max : TPoint);
var
  R : TRect;
begin
  View.Owner.GetExtent(R);
  R.Grow(-1, -1);
  Min.Assign(1, 1);
  Max.Assign(View.Owner.Size.X-1, View.Owner.Size.Y-1);
end;

procedure GetDimMinMaxGrow(View : PView; var Min, Max : TPoint);
begin
  Min := MinWinSize;
  Max := View.Owner.Size;
end;


constructor TDragDialog.Init;
var
  R: TRect;
  DragFlags, GrowFlags: PCheckBoxes;
  FlagShadow : PCheckBoxes;
begin
  R.Assign(0, 0, 41, 13);
  inherited Init(R, 'Set drag/grow/shadow flags');
  Options := Options or ofCentered;
  R.Assign(2, 3, 19, 7);
  DragFlags := TCheckBoxes.Init(R, NewSItem('dmLimitLoX',
                                   NewSItem('dmLimitLoY',
                                   NewSItem('dmLimitHiX',
                                   NewSItem('dmLimitHiY', nil)))));
  Insert(DragFlags);

  R.Assign(1, 2, 12, 3);
  Insert(TLabel.Init(R, '~D~rag mode', DragFlags));

  R.Assign(22, 3, 39, 7);
  GrowFlags := TCheckBoxes.Init(R, NewSItem('gfGrowLoX',
                                   NewSItem('gfGrowLoY',
                                   NewSItem('gfGrowHiX',
                                   NewSItem('gfGrowHiY', nil)))));
  Insert(GrowFlags);

  R.Assign(21, 2, 32, 3);
  Insert(TLabel.Init(R, '~G~row mode', GrowFlags));

  R.Assign(22, 8, 39, 9);
  FlagShadow := TCheckBoxes.Init(R, NewSItem('sfShadow', nil));
  Insert(FlagShadow);
  R.Assign(7, 8, 19, 9);
  Insert(TLabel.Init(R, 'Draw ~S~hadow', FlagShadow));


  R.Assign(5, 10, 15, 12);
  Insert(TButton.Init(R, 'O~k~', cmOK, bfDefault));

  R.Assign(24, 10, 34, 12);
  Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));

  SelectNext(False);
end;

constructor TDragBlock.Init;
var
  R: TRect;
begin
  R.Assign(5, 5, 25, 10);
  inherited Init(R);
  DragMode := dmLimitAll;
  Flags.DragFlags := (DragMode shr 4) and $0F;
  Flags.GrowFlags := GrowMode and gfGrowAll;
  Flags.Shadow    := State and sfShadow;
end;

procedure TDragBlock.Draw;
var
  B: TDrawBuffer;
  P, PTemp : TPoint;
  R : TRect;
begin
  PTemp := Self.GetOrigenAndRectToChild(R, P);

  Self.Origin.Copy(P);
  MoveChar(B, #176, GetColor(4), Size.X);
  WriteLine(0, 0, R.B.X, R.B.Y, B);
  Self.Origin.Copy(PTemp);
end;

procedure TDragBlock.HandleEvent(var Event: TEvent);
var
  R: TRect;
  Min, Max: TPoint;
  Diag : PDragDialog;
  AShadow : Word;
begin
  inherited HandleEvent(Event);
  if Event.What and evMouseDown = evMouseDown then
  begin
    if Event.Double then
    begin
      Diag := TDragDialog.Init;
      if Application.ExecuteDialog(Diag, @Flags) <> cmCancel then
      begin
        DragMode := Flags.DragFlags shl 4;
        GrowMode := Flags.GrowFlags;
        AShadow  := Flags.Shadow shl 3;
        Self.SetState(sfShadow, AShadow = sfShadow);
      end;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      SizeLimits(Min, Max);
      case Event.Buttons of
        mbLeftButton:
          begin
            if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxGrow(Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            { If required, enter the code }
            ClearEvent(Event);
          end;
      end;
    end;
  end;
end;

procedure TDragBlock.RepaintShadow;
var
  RB, RBTemp : TRect;
begin
  if Self.State and sfShadow = 0 then Exit;
  RB := GetViewChildBoundsToShadow(RBTemp);
  if RB.Equals(RBTemp) then
    inherited RepaintShadow
  else begin
    Self.SetBounds(RBTemp);
    inherited RepaintShadow;
    Self.SetBounds(RB);
  end;
end;


constructor TDragWindow.Init;
var
  R: TRect;
  DragBlock: PDragBlock;
begin
  Desktop.GetExtent(R);
  inherited Init(R, 'Drag Window', wnNoNumber);
  DragBlock := PDragBlock.Init;
  if Application.ValidView(DragBlock) <> nil then
    Insert(DragBlock);
end;

constructor TDragApp.Init;
begin
  inherited Init;
  MaximizeScreen;
  postMessage(Self, evBroadCast, cmOpenDragWin, nil);
end;

procedure TDragApp.InitStatusLine;
var
  R: TRect;
  AText: shortString;
begin
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  AText := 'Click Drag block, Shift+Click Resize, double-click to change flags, or ~Alt+X~ to exit';
  StatusLine := PStatusLine.Init(R, NewStatusDef(0, $FFFF,
                                    NewStatusKey(AText, kbAltX, cmQuit,
                                    StdStatusKeys(nil)), nil));
end;

procedure TDragApp.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evBroadCast then
  begin
    if Event.Command = cmOpenDragWin then
    begin
      OpenDragWin;
      ClearEvent(Event);
    end;
  end;
end;

procedure TDragApp.OpenDragWin;
var
  DragWindow: PDragWindow;
begin
  DragWindow := TDragWindow.Init;
  InsertWindow(DragWindow);
  DragWindow.Zoom;
end;

var
  DragApp: TDragApp;


begin
  try
    DragApp := TDragApp.Init;
    try
      DragApp.Run;
    finally
      DragApp.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
