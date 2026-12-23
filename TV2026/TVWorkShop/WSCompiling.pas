unit WSCompiling;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Memory, Views, App, Dialogs, MsgBox,
  Gauges;

type
  TWSCompiling = class;

  PWSCompiling = TWSCompiling;

  PRec_ParamText1 = ^TRec_ParamText1;

  TRec_ParamText1 = packed record
    ProjName: NativeInt; // objects.PString parameter type
    DesktopMenu: NativeInt; // objects.PString parameter type
    ItemsMenu: NativeInt;
    stLine: NativeInt; // objects.PString parameter type
    ItemsStLine: NativeInt;
    AForms: NativeInt; // objects.PString parameter type
    CountForm: NativeInt;
    Controls: NativeInt; // objects.PString parameter type
    CountCntl: NativeInt;
  end;

  PRec_ParamText2 = ^TRec_ParamText2;
  TRec_ParamText2 = packed record
    Process : NativeInt; // objects.PString parameter type
    WNG : NativeInt;
  end;

  PRec_WSCompiling = ^TRec_WSCompiling;
  TRec_WSCompiling = packed record
    RParamText1: TRec_ParamText1;
    RBarGauge1: Gauges.TRecGauge;
    RParamText2 : TRec_ParamText2;
  end;

  TWSCompiling = class(TWindow)
  public
    ParamText1: PParamText;
    Button1: PButton;
    Button2: PButton;
    BarGauge1: PProgressBar;
    Label1: PLabel;
    ParamText2: PParamText;
    DataWSCompiling: TRec_WSCompiling;
    ParentView: PView;
    constructor Init; reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    function GetPalette: PPalette; override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    procedure SizeLimits(var Min, Max: TPoint); override;
    procedure HandleEvent(var Event: TEvent); override;
    function Execute: Word; override;
  private
    procedure InitData;
    function LimitText(MaxLen: Integer; S: shortString): shortString;
  public
    procedure setParentView(AParent: PView);
    procedure setProject(const AName: shortString);
    procedure setMenu(const AName: shortString);
    procedure setStatusLine(const AName: shortString);
    procedure setForms(const AName: shortString);
    procedure setControls(const AName: shortString);
    procedure setProcess(const AName: shortString);
    procedure setWarning;
    procedure setMaxProgressBar(Value: int64);
    procedure setCurrProgressBar;
    procedure DoneCompiling;
  end;

var
  CompilingForm: PWSCompiling;

implementation

const

  { Constant identifiers and initializers }
  BarGauge1MaxVal: int64 = 1;
  BarGauge1ShowPerc: Boolean = True;
  BarGauge1CanSlide: Boolean = False;

  { Command Constants }
  cmCompilingTerminate = 1098;
  cmDoCompiling = 1099;
  cmShowLog = 1100;
  cmTerminate = 1101;

  { TWSCompiling }
constructor TWSCompiling.Init;
var
  R: Objects.TRect;
begin
  R.Assign(28, 11, 88, 27);
  inherited Init(R, 'TV WorkShop Compiler', wnNoNumber);
  Options := ofSelectable or ofTopSelect or ofBuffered or ofCenterX or
    ofCenterY or ofCentered or ofVersion20;
  Flags := wfMove;
  GrowMode := gfGrowLoX or gfGrowLoY or gfGrowHiX or gfGrowHiY or gfGrowRel;
  DragMode := dmLimitLoY;
  Palette := wpCyanWindow;

  { **** Instantiating components **** }

  R.Assign(1, 1, 59, 12);
  ParamText1 := TParamText.Init(R,
    #03'Compiling Project: "%s"'#13'->'#13#03'Des' +
    'ktop Menu: "%s" - Items: %d'#13'->'#13#03'Status Line: "%s" - Items: %d'#13'-'
    + '>'#13#03'Forms: "%s" - Count: %d'#13'->'#13#03'Controls: "%s" - Count: %d',
    9);
  ParamText1.Options := ofFramed;
  ParamText1.GrowMode := gfGrowLoX or gfGrowLoY or gfGrowHiX or gfGrowHiY or
    gfGrowRel;
  ParamText1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(ParamText1);

  R.Assign(1, 13, 16, 15);
  Button1 := TButton.Init(R, 'Show LOG', cmShowLog, bfDefault);
  Button1.Options := ofSelectable or ofFirstClick or ofFramed or ofPreProcess or
    ofPostProcess;
  Button1.GrowMode := gfNull;
  Button1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button1.AmDefault := True;
  Insert(Button1);

  R.Assign(45, 13, 59, 15);
  Button2 := TButton.Init(R, 'Terminate', cmTerminate, bfNormal);
  Button2.Options := ofSelectable or ofFirstClick or ofFramed or ofPreProcess or
    ofPostProcess;
  Button2.GrowMode := gfNull;
  Button2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button2.AmDefault := False;
  Insert(Button2);

  R.Assign(17, 13, 44, 15);
  BarGauge1 := TProgressBar.Init(R, BarGauge1MaxVal, BarGauge1ShowPerc,
    BarGauge1CanSlide);
  BarGauge1.Options := ofFramed;
  BarGauge1.GrowMode := gfNull;
  BarGauge1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(BarGauge1);

  R.Assign(1, 10, 59, 12);
  ParamText2 := TParamText.Init(R, '->'#13#05'Compiling: "%s"  <WNG: %d>', 2);
  ParamText2.Options := ofNull;
  ParamText2.GrowMode := gfNull;
  ParamText2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(ParamText2);

  SelectNext(False);
  InitData;
end;

destructor TWSCompiling.Done;
var
  P: PString;
begin
  P := PString(DataWSCompiling.RParamText1.ProjName);
  Objects.DisposeStr(P);
  P := PString(DataWSCompiling.RParamText1.DesktopMenu);
  Objects.DisposeStr(P);
  P := PString(DataWSCompiling.RParamText1.stLine);
  Objects.DisposeStr(P);
  P := PString(DataWSCompiling.RParamText1.AForms);
  Objects.DisposeStr(P);
  P := PString(DataWSCompiling.RParamText1.Controls);
  Objects.DisposeStr(P);
  P := PString(DataWSCompiling.RParamText2.Process);
  Objects.DisposeStr(P);
  inherited Done;
end;

function TWSCompiling.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then
    Exit;
end;

function TWSCompiling.GetPalette: PPalette;
const
  P: array [dpBlueDialog .. dpGrayDialog] of Pointer = (@CBlueDialog,
    @CCyanDialog, @CGrayDialog);
begin
  Result := P[Palette];
end;

procedure TWSCompiling.SetData(var Rec);
var
  Data: TRec_WSCompiling absolute Rec;
begin
  DataWSCompiling := Data;
  inherited SetData(DataWSCompiling);
end;

procedure TWSCompiling.GetData(var Rec);
var
  Data: TRec_WSCompiling absolute Rec;
begin
  inherited GetData(DataWSCompiling);
  Data := DataWSCompiling;
end;

procedure TWSCompiling.SizeLimits(var Min, Max: TPoint);
begin
  inherited SizeLimits(Min, Max);
end;

procedure TWSCompiling.HandleEvent(var Event: TEvent);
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
        case Event.Command of
          cmShowLog:
            begin
              ClearEvent(Event);
              postMessage(Self.ParentView, evBroadCast, cmShowLog, Self);
              // postMessage(App.Application, evBroadCast, cmShowLog, Self);
            end;
          cmTerminate:
            begin
              ClearEvent(Event);
              postMessage(Self.ParentView, evBroadCast, cmTerminate, Self);
              // postMessage(App.Application, evBroadCast, cmTerminate, Self);
            end;
        end;
      end;
    evBroadCast:
      begin
        case Event.Command of
          cmGaugeChanged:
            begin
              if Event.InfoPtr = BarGauge1 then
              begin
                { If required, enter the code }
              end;
              ClearEvent(Event);
            end;
        end;
      end;
  end;
end;

function TWSCompiling.Execute: Word;
begin
  Self.Show;
  App.Application.Idle;
  // message(Self.ParentView, evBroadCast, cmDoCompiling, Self);
  postMessage(Self.ParentView, evBroadCast, cmDoCompiling, Self);
  Result := inherited Execute;
  postMessage(Self.ParentView, evBroadCast, cmCompilingTerminate, Self);
end;

{ private }

procedure TWSCompiling.InitData;
begin
  ParentView := nil;
  DataWSCompiling.RParamText1.ProjName := NativeInt(NewStr(24));
  DataWSCompiling.RParamText1.DesktopMenu := NativeInt(NewStr(24));
  DataWSCompiling.RParamText1.ItemsMenu := NativeInt(0);
  DataWSCompiling.RParamText1.stLine := NativeInt(NewStr(24));
  DataWSCompiling.RParamText1.ItemsStLine := NativeInt(0);
  DataWSCompiling.RParamText1.AForms := NativeInt(NewStr(24));
  DataWSCompiling.RParamText1.CountForm := NativeInt(0);
  DataWSCompiling.RParamText1.Controls := NativeInt(NewStr(24));
  DataWSCompiling.RParamText1.CountCntl := NativeInt(0);
  DataWSCompiling.RParamText2.Process := NativeInt(NewStr(24));
  DataWSCompiling.RParamText2.WNG := NativeInt(0);
  DataWSCompiling.RBarGauge1.MaxVal := 1;
  DataWSCompiling.RBarGauge1.CurVal := 0;

  ParamText1.SetData(DataWSCompiling.RParamText1);
  ParamText2.SetData(DataWSCompiling.RParamText2);
  Button1.SetState(sfActive, False);
  Button2.SetState(sfActive, False);
end;

function TWSCompiling.LimitText(MaxLen: Integer; S: shortString): shortString;
begin
  Result := S;
  if Length(Result) > MaxLen then
    Result := Copy(Result, 1, MaxLen - 3) + '...';
end;

{ public }

procedure TWSCompiling.setParentView(AParent: PView);
begin
  Self.ParentView := AParent;
end;

procedure TWSCompiling.setProject(const AName: shortString);
var
  pS: PString;
begin
  pS := PString(DataWSCompiling.RParamText1.ProjName);
  pS^ := LimitText(24, AName);
  App.Application.Idle;
end;

procedure TWSCompiling.setMenu(const AName: shortString);
var
  pS: PString;
begin
  pS := PString(DataWSCompiling.RParamText1.DesktopMenu);
  pS^ := LimitText(24, AName);
  Inc(DataWSCompiling.RParamText1.ItemsMenu);
  App.Application.Idle;
end;

procedure TWSCompiling.setStatusLine(const AName: shortString);
var
  pS: PString;
begin
  pS := PString(DataWSCompiling.RParamText1.stLine);
  pS^ := LimitText(24, AName);
  Inc(DataWSCompiling.RParamText1.ItemsStLine);
  App.Application.Idle;
end;

procedure TWSCompiling.setForms(const AName: shortString);
var
  pS: PString;
begin
  pS := PString(DataWSCompiling.RParamText1.AForms);
  pS^ := LimitText(24, AName);
  Inc(DataWSCompiling.RParamText1.CountForm);
  App.Application.Idle;
end;

procedure TWSCompiling.setControls(const AName: shortString);
var
  pS: PString;
begin
  pS := PString(DataWSCompiling.RParamText1.Controls);
  pS^ := LimitText(24, AName);
  Inc(DataWSCompiling.RParamText1.CountCntl);
  App.Application.Idle;
end;

procedure TWSCompiling.setProcess(const AName: shortString);
var
  pS: PString;
begin
  pS := PString(DataWSCompiling.RParamText2.Process);
  pS^ := LimitText(24, AName);
  App.Application.Idle;
end;

procedure TWSCompiling.setWarning;
begin
  Inc(DataWSCompiling.RParamText2.WNG);
  App.Application.Idle;
end;

procedure TWSCompiling.setMaxProgressBar(Value: int64);
begin
  DataWSCompiling.RBarGauge1.MaxVal := Value;
  Self.BarGauge1.MaxValue := DataWSCompiling.RBarGauge1.MaxVal;
  App.Application.Idle;
end;

procedure TWSCompiling.setCurrProgressBar;
begin
  Inc(Self.BarGauge1.CurValue);
  App.Application.Idle;
end;

procedure TWSCompiling.DoneCompiling;
begin
  MsgBox.MessageBox('Compilation finished', nil, mfInformation + mfOKButton);
  Button1.SetState(sfActive, True);
  Button2.SetState(sfActive, True);
end;

end.
