unit TVForm;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}


interface

uses System.SysUtils, Objects, Drivers, Memory, Views, Menus, Dialogs, App,
     GadGets, WSDefs;

type
  TWSBackground = class;
  TWSStatusLine = class;
  TWSMenuBar    = class;
  TTVForm       = class;

  PWSBackground = TWSBackground;
  PWSStatusLine = TWSStatusLine;
  PWSMenuBar    = TWSMenuBar;
  PTVForm       = TTVForm;

  TWSBackground = class(TBackground)
    constructor Load(var S : TStream); override;
    function CanReSizeView : Boolean; override;
    function GetPalette: PPalette; override;
    procedure Store(var S : TStream); override;
  end;

  TWSStatusLine = class(TStatusLine)
    Heap : PHeapView;
    constructor Init(var Bounds: TRect; ADefs: PStatusDef); reintroduce;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure HandleEvent(var Event: TEvent); override;
    function CanReSizeView : Boolean; override;
    procedure Store(var S : TStream); override;
    procedure EnableHeap(Enable : Boolean);
  end;

  TWSMenuBar = class(TMenuBar)
    Clock : PClockView;
    constructor Init(var Bounds: TRect; AMenu: PMenu); reintroduce;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure HandleEvent(var Event: TEvent); override;
    function CanReSizeView : Boolean; override;
    procedure Store(var S : TStream); override;
    procedure EnableClock(Enable : Boolean);
  end;

  TTVForm = class(TWindow)
    Background  : PWSBackground;
    STLine      : PWSStatusLine;
    DskMenu     : PWSMenuBar;
    FileName    : FNameStr;
    iLockPal    : Integer;
    LastSelect  : PView;
    Modif       : Boolean;

    constructor Init(var Bounds: TRect; ATitle: TTitleStr); reintroduce;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    function GetTitle(MaxSize: Integer): TTitleStr; override;
    procedure ChangeBounds(var Bounds : TRect); override;
    procedure Store(var S : TStream); override;
    procedure NewMenuBar(MB : PMenu);
    procedure NewStatusLine(StDef : PStatusDef);
    procedure ChangeGadGets(AHeap, AClock : Boolean);
    procedure LockPalette;
    procedure UnLockPalette;
  private
    procedure InitBackground;
    procedure InitStatusBar;
    procedure InitMenuBar;
    procedure CheckChgPos;
  end;

const
  CWSBackground : shortString = #1;
  CWSForm: shortString = #1#2#3#4#5#6#7#8+
                         #1#2#3#4#5#6#7#8+
                         #1#2#3#4#5#6#7#8+
                         #1#2#3#4#5#6#7#8+
                         #1#2#3#4#5#6#7#8+
                         #1#2#3#4#5#6#7#8+
                         #1#2#3#4#5#6#7#8+
                         #1#2#3#4#5#6#7#8+
                         #1#2#3#4#5#6#7#8+
                         #1#2#3#4#5#6#7#8;



implementation

uses WSGlobals, WSForms;


{ TWSBackground }
constructor TWSBackground.Load(var S : TStream);
begin
  inherited Load(S);
end;

function TWSBackground.CanReSizeView : Boolean;
begin
  Result := not inherited CanReSizeView;
end;

function TWSBackground.GetPalette: PPalette;
const
  P: Pointer = @CWSBackground;
begin
  Result := P;
end;

procedure TWSBackground.Store(var S : TStream);
begin
  inherited Store(S);
end;

{ TWSStatusLine }

constructor TWSStatusLine.Init(var Bounds: TRect; ADefs: PStatusDef);
begin
  inherited Init(Bounds, ADefs);
  Heap := nil;
end;

constructor TWSStatusLine.Load(var S : TStream);
begin
  inherited Load(S);
  GetPeerViewPtr(S, Heap);
end;

destructor TWSStatusLine.Done;
begin
  inherited Done;
end;

procedure TWSStatusLine.HandleEvent(var Event: TEvent);
begin
  if Event.What = evCommand then
  begin
    if Event.InfoPtr = Self then
      ClearEvent(Event);
  end;
  inherited HandleEvent(Event);
end;

function TWSStatusLine.CanReSizeView : Boolean;
begin
  Result := not inherited CanReSizeView;
end;

procedure TWSStatusLine.Store(var S : TStream);
begin
  inherited Store(S);
  PutPeerViewPtr(S, Heap);
end;

procedure TWSStatusLine.EnableHeap(Enable : Boolean);
var
  R : TRect;
begin
  case Enable of
    False:
      begin
        if Heap <> nil then
        begin
          Owner.Delete(Heap);
          Heap.Done;
          Heap := nil;
        end;
      end;
    True:
      begin
        if Heap = nil then
        begin
          GetBounds(R);
          R.A.X := R.B.X - 10;
          R.A.Y := R.B.Y -  1;
          Heap := THeapView.Init(R);
          Owner.Insert(Heap);
        end;
      end;
  end;
end;


{ TWSMenuBar }
constructor TWSMenuBar.Init(var Bounds: TRect; AMenu: PMenu);
begin
  inherited Init(Bounds, AMenu);
  Clock := nil;
end;

constructor TWSMenuBar.Load(var S : TStream);
begin
  inherited Load(S);
  GetPeerViewPtr(S, Clock);
end;

destructor TWSMenuBar.Done;
begin
  inherited Done;
end;

procedure TWSMenuBar.HandleEvent(var Event: TEvent);
begin
  if Event.What = evCommand then
  begin
    if Event.InfoPtr = Self then
      ClearEvent(Event);
  end;
  inherited HandleEvent(Event);
end;

function TWSMenuBar.CanReSizeView : Boolean;
begin
  Result := not inherited CanReSizeView;
end;

procedure TWSMenuBar.Store(var S : TStream);
begin
  inherited Store(S);
  PutPeerViewPtr(S, Clock);
end;

procedure TWSMenuBar.EnableClock(Enable : Boolean);
var
  R : TRect;
begin
  case Enable of
    False:
      begin
        if Clock <> nil then
        begin
          Owner.Delete(Clock);
          Clock.Done;
          Clock := nil;
        end;
      end;
    True:
      begin
        if Clock = nil then
        begin
          //GetBounds(R);
          GetExtent(R);
          R.A.X := R.B.X - 9;
          if not IsDesignTime then
          begin
            R.B.Y := R.A.Y + 1;
          end
          else begin
            R.A.Y := 1;
            R.B.Y := R.A.Y + 1;
          end;

          Clock := TClockView.Init(R);
          Owner.Insert(Clock);
        end;
      end;
  end;
end;


{ TTVForm }
constructor TTVForm.Init(var Bounds: TRect; ATitle: TTitleStr);
var
  R: Objects.TRect;
begin
  R.Copy(Bounds);
  inherited Init(R, ATitle, wnNoNumber);
  Options := Options or ofTileable;
  Flags := Flags - wfClose;
  DragMode :=   dmLimitLoX + dmLimitLoY +  dmLimitHiX + dmLimitHiY;

  iLockPal := 0;

  InitBackground;
  InitStatusBar;
  InitMenuBar;
  FileName := '';
  LastSelect := nil;
  Modif := False;
end;

constructor TTVForm.Load(var S : TStream);
begin
  inherited Load(S);
  GetSubViewPtr(S, Background);
  GetSubViewPtr(S, STLine);
  GetSubViewPtr(S, DskMenu);
  FileName := S.ReadShortString;
  if STLine.Heap <> nil then
    STLine.Heap.PutInFrontOf(STLine);
  if DskMenu.Clock <> nil then
    DskMenu.Clock.PutInFrontOf(DskMenu);
  if (Options and ofCentered) <> 0 then
    Options := Options - ofCentered;

  Modif := False;
end;

destructor TTVForm.Done;
begin
  inherited Done;
end;

function TTVForm.GetPalette: PPalette;
const
  P: Pointer = @CWSForm;
begin
  if iLockPal = 0 then
    Result := P
  else
    Result := nil;
end;

procedure TTVForm.HandleEvent(var Event: TEvent);
var
  D : PWSFormDesign;
  bTemp : PBoolean;
begin
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmWSQuit:
        begin
          ClearEvent(Event);
        end;
      cmReloadForms:
        begin
          ReloadFormsProject;
          ClearEvent(Event);
        end;
      cmFormFocused:
        begin
          D := GetFocusFormDesign;
          bTemp := Event.InfoPtr;
          bTemp^ := D <> nil;
        end;
    end;
  end;
  inherited HandleEvent(Event);
  if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmFreeForm:
        begin
          D := PWSFormDesign(Event.InfoPtr);
          Delete(D);
        end;
      cmInsForm:
        begin
          D := PWSFormDesign(Event.InfoPtr);
          Insert(D);
          D.Show;
          D.Select;
          D.FormDat.IsOpen := True;
        end;
      cmBeginSave:
        begin
          LastSelect := Self.First;
          FormShowHide(True);
        end;
      cmEndSave:
        begin
          FormShowHide(False);
          if LastSelect <> nil then
            LastSelect.Select;
          LastSelect := nil;
        end;
      cmClosing:
        begin
          FormShowHide(True);
        end;
      cmBoundsTVForm:
        begin
          ClearEvent(Event);
        end;
      cmGetTVRName:
        begin
          ClearEvent(Event);
          Event.InfoPtr := @Self.FileName;
        end;
    end;
  end;
end;

function TTVForm.GetTitle(MaxSize: Integer): TTitleStr;
begin
  if (FileName = '') and (Self.Title <> nil) then
    Result := Self.Title^
  else
    Result := FileName;
end;

procedure TTVForm.ChangeBounds(var Bounds : TRect);
begin
  inherited ChangeBounds(Bounds);
  CheckChgPos;
end;

procedure TTVForm.Store(var S : TStream);
begin
  inherited Store(S);
  PutSubViewPtr(S, Background);
  PutSubViewPtr(S, STLine);
  PutSubViewPtr(S, DskMenu);
  S.WriteStr(FileName);
end;

procedure TTVForm.NewMenuBar(MB : PMenu);
var
  LastMenu : PMenu;
begin
  LastMenu := DskMenu.Menu;
  if LastMenu <> nil then
  begin
    DisposeMenu(LastMenu);
    DskMenu.Current := nil;
    DskMenu.LastSelect := nil;
  end;
  DskMenu.Menu := MB;
end;

procedure TTVForm.NewStatusLine(StDef : PStatusDef);
begin
  STLine.SetDefs(StDef);
end;

procedure TTVForm.ChangeGadGets(AHeap, AClock : Boolean);
begin
  DskMenu.EnableClock(AClock);
  StLine.EnableHeap(AHeap);
end;

procedure TTVForm.LockPalette;
begin
  Inc(iLockPal);
end;

procedure TTVForm.UnLockPalette;
begin
  Dec(iLockPal);
  if iLockPal < 0 then
    iLockPal := 0;
end;

{ private }

procedure TTVForm.InitBackground;
var
  R: TRect;
begin
  GetExtent(R);
  R.Grow(-1, -2);
  Background := TWSBackground.Init(R, #176);
  Insert(Background);
end;

procedure TTVForm.InitStatusBar;
var
  R: TRect;
begin
  GetExtent(R);
  R.Grow(-1, -1);
  R.A.Y := R.B.Y - 1;

  STLine := TWSStatusLine.Init(R,
                               NewStatusDef(0, $FFFF,
                                 NewStatusKey('~Alt-X~ Exit', kbAltX, cmWSQuit,
                                 StdStatusKeys(nil)), nil));
  Insert(STLine);
end;

procedure TTVForm.InitMenuBar;
var
  R: TRect;
begin
  GetExtent(R);
  R.Grow(-1, -1);
  R.B.Y := R.A.Y + 1;
  DskMenu := TWSMenuBar.Init(R, nil);
  Insert(DskMenu);
end;

procedure TTVForm.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    Modif := True;
end;


end.
