{******************************************************* }
{ }
{ Turbo Pascal Version 7.0 }
{ Turbo Vision Unit }
{ }
{ Copyright (c) 1992 Borland International }
{ }
{ ******************************************************* }

unit Views;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers; { Excluimos momentáneamente Memory para aislar la compilación }

{$INCLUDE cmDefs.inc}

const
  { TView State masks }
  sfVisible = $0001;
  sfCursorVis = $0002;
  sfCursorIns = $0004;
  sfShadow = $0008;
  sfActive = $0010;
  sfSelected = $0020;
  sfFocused = $0040;
  sfDragging = $0080;
  sfDisabled = $0100;
  sfModal = $0200;
  sfDefault = $0400;
  sfExposed = $0800;

  { TView Option masks }
  ofNull        = $0000;
  ofSelectable  = $0001;
  ofTopSelect   = $0002;
  ofFirstClick  = $0004;
  ofFramed      = $0008;
  ofPreProcess  = $0010;
  ofPostProcess = $0020;
  ofBuffered    = $0040;
  ofTileable    = $0080;
  ofCenterX     = $0100;
  ofCenterY     = $0200;
  ofCentered    = $0300;
  ofValidate    = $0400;
  ofVersion     = $3000;
  ofVersion10   = $0000;
  ofVersion20   = $1000;
  ofReserved    = $2000;

  { TView GrowMode masks }
  gfNull    = $00;
  gfGrowLoX = $01;
  gfGrowLoY = $02;
  gfGrowHiX = $04;
  gfGrowHiY = $08;
  gfGrowAll = $0F;
  gfGrowRel = $10;

  { TView DragMode masks }
  dmNull     = $00;
  dmDragMove = $01;
  dmDragGrow = $02;
  dmLimitLoX = $10;
  dmLimitLoY = $20;
  dmLimitHiX = $40;
  dmLimitHiY = $80;
  dmLimitAll = $F0;

  { TView Help context codes }
  hcNoContext = 0;
  hcDragging = 1;

  { TScrollBar part codes }
  sbLeftArrow = 0;
  sbRightArrow = 1;
  sbPageLeft = 2;
  sbPageRight = 3;
  sbUpArrow = 4;
  sbDownArrow = 5;
  sbPageUp = 6;
  sbPageDown = 7;
  sbIndicator = 8;

  { TScrollBar options for TWindow.StandardScrollBar }
  sbHorizontal = $0000;
  sbVertical = $0001;
  sbHandleKeyboard = $0002;

  { TWindow Flags masks }
  wfNull  = $00;
  wfMove  = $01;
  wfGrow  = $02;
  wfClose = $04;
  wfZoom  = $08;

  { TWindow number constants }
  wnNoNumber = 0;

  { TWindow palette entries }
  wpBlueWindow = 0;
  wpCyanWindow = 1;
  wpGrayWindow = 2;

  { View Message }
  vmShadowRepaint = $A000;
  vmUpdate        = $A001;
  vmWindowChanged = $A002;
  vmWinClpBrd     = $A003;    // Windows Clipboard event

  { Color palettes - Declaradas como ShortString literales }

  CPackFrame     : shortString = #1#1#2#2#3; //#3#3#3#3#10;
  CPackSCrollBar : shortString = #4#5#5;
  CPackScroller  : shortString = #6#7;
  CPackListViewer: shortString = #26#26#27#28#29;
  CPackBlueWindow: shortString = #8#9#10#11#12#13#14#15;
  CPackCyanWindow: shortString = #16#17#18#19#20#21#22#23;
  CPackGrayWindow: shortString = #24#25#26#27#28#29#30#31;


  MaxViewWidth = 180; // 132;

  { Minimum window size }

  MinWinSize: TPoint = (X: 16; Y: 6);

  { MapColor error return value }

  ErrorAttr: Byte = $CF;

  { Event masks }

  PositionalEvents: Word = evMouse;
  FocusedEvents: Word = evKeyboard + evCommand;

  { Shadow definitions }

  ShadowSize: TPoint = (X: 2; Y: 1);
  ShadowAttr: Byte = $08;

  RWindowObjType : DWord = 7;

type
  { Command sets }
  PCommandSet = ^TCommandSet;
  TCommandSet = array[0..65535] of Boolean;
  TCommands = array of Word;

  TPhases = (phFocused, phPreProcess, phPostProcess);

  { Color palette type }
  PPalette = ^TPalette;
  TPalette = ShortString;

  { TDrawBuffer, buffer usado por los métodos draw }
  PDrawBuffer = ^TDrawBuffer;
  TDrawBuffer = array [0 .. MaxViewWidth - 1] of Word;

  PFixupList = ^TFixupList;
  TFixupList = array [1 .. 4096] of Pointer;

  { Forward declarations de las clases modernas }
  TPostEvent= class;
  TView = class;
  TGroup = class;
  TFrame = class;
  TScrollBar = class;
  TScroller = class;
  TListViewer = class;
  TWindow = class;

  { Redefinición plana de punteros históricos para mantener compatibilidad }
  PPostEvent = TPostEvent;
  PGroup = TGroup;
  PView = TView;
  PFrame = TFrame;
  PScrollBar = TScrollBar;
  PScroller = TScroller;
  PListViewer = TListViewer;
  PWindow = TWindow;

  TPostEvent = class(TVObject)
    Receiver  : PView;
    Event     : TEvent;
    ResultPost: Pointer;
    constructor Init(AReceiver : PView; AEvent : TEvent); reintroduce; overload;
    constructor Init(AClone : PPostEvent); reintroduce; overload;
    destructor Done; override;
    procedure ProcessEvent;
  end;

  { Redefinición moderna de la vista base }
  TView = class(TVObject)
  public
    FOwner: PGroup;
    Next: PView;
    Origin: TPoint;
    Size: TPoint;
    Cursor: TPoint;
    GrowMode: Byte;
    DragMode: Byte;
    HelpCtx: Word;
    FState: Word;
    Options: Word;
    EventMask: Word;

    constructor Init(var Bounds: TRect); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override; { Mutado desde el destructor Done virtual }

    procedure Awaken; virtual;
    procedure UpdateClipboardWin; virtual;
    procedure BlockCursor;
    procedure CalcBounds(var Bounds: TRect; Delta: TPoint); virtual;
    procedure ChangeBounds(var Bounds: TRect); virtual;
    procedure ClearEvent(var Event: TEvent);
    function CommandEnabled(Command: Word): Boolean;
    function DataSize: DWord; virtual;
    procedure DisableCommands(Commands: TCommands);
    procedure EnableCommands(Commands: TCommands; const Enable : Boolean = True);
    procedure DragView(Event: TEvent; Mode: Byte; var Limits: TRect;
      MinSize, MaxSize: TPoint);
    procedure Draw; virtual;
    procedure DrawView;
    procedure EndModal(Command: Word); virtual;
    function EventAvail: Boolean;
    function Execute: Word; virtual;
    function Exposed: Boolean;
    function Focus: Boolean; virtual;
    procedure GetBounds(var Bounds: TRect);
    procedure GetClipRect(var Clip: TRect);

    // obtiene un clipRect en base a las coordinadas originales
    // Como Result devuelve el último origen
    // NewOrigin siempre en base >= 1
    function GetOrigenAndRectToChild(var NewClip: TRect; var NewOrigin: TPoint)
      : TPoint; virtual;

    // Retorna ultimas coordenadas registras y en Bounds las nuevas calculadas
    // para repintar shadow de un view cualquiera
    // utilizar para VIEWS que son clases directas de VIEW y no
    // contien FRAME
    function GetViewChildBoundsToShadow(var Bounds: TRect): TRect; virtual;
    function GetColor(Color: Word): Word;
    procedure GetCommands(var Commands: TCommandSet);
    procedure GetData(var Rec); virtual;
    procedure GetEvent(var Event: TEvent); virtual;
    procedure GetExtent(var Extent: TRect);
    procedure GetOldExtent(var Extent: TRect);
    procedure GetOldBounds(var Bounds: TRect);
    function RePositionViewOnOwner : TRect;
    function GetHelpCtx: Word; virtual;
    function GetPalette: PPalette; virtual;
    procedure GetPeerViewPtr(var S: TStream; var P);
    function GetState(AState: Word): Boolean;
    procedure GrowTo(X, Y: Integer);
    procedure HandleEvent(var Event: TEvent); virtual;
    procedure Hide;
    procedure HideCursor;
    procedure KeyEvent(var Event: TEvent);
    procedure Locate(var Bounds: TRect);
    procedure MakeFirst;
    procedure MakeGlobal(Source: TPoint; var Dest: TPoint);
    procedure MakeGlobalRect(Source: TRect; var Dest: TRect);
    procedure MakeLocal(Source: TPoint; var Dest: TPoint);
    function MouseEvent(var Event: TEvent; Mask: Word): Boolean;
    function MouseInView(Mouse: TPoint): Boolean;
    procedure MouseEnter; virtual;
    procedure MouseLeave; virtual;
    procedure MoveTo(X, Y: Integer);
    function NextView: PView;
    procedure NormalCursor;
    function Prev: PView;
    function PrevView: PView;
    procedure PutEvent(var Event: TEvent); virtual;
    procedure PutInFrontOf(Target: PView);
    procedure PutPeerViewPtr(var S: TStream; P: PView);
    procedure Select;
    procedure SetBounds(var Bounds: TRect); virtual;
    procedure SetCommands(Commands: TCommandSet);
    procedure SetCmdState(Commands: TCommands; Enable: Boolean);
    procedure SetCursor(X, Y: Integer); virtual;
    procedure SetData(var Rec); virtual;
    procedure SetState(AState: Word; Enable: Boolean); virtual; // ok
    procedure Show;
    procedure ShowCursor;
    procedure SizeLimits(var Min, Max: TPoint); virtual;
    procedure Store(var S: TStream); override;
    function TopView: PView;
    function Valid(Command: Word): Boolean; virtual;
    procedure ReadBuf(X, Y: Integer; LineLenChars: Integer;
      var LenRead: Integer; var Buf);
    procedure WriteBuf(X, Y, W, H: Integer; var Buf);
    procedure WriteChar(X, Y: Integer; C: AnsiChar; Color: Byte;
      Count: Integer);
    procedure WriteLine(X, Y, W, H: Integer; var Buf);

    procedure WriteStr(X, Y: Integer; Str: ShortString; Color: Byte);
    procedure DrawShadow; virtual;
    function CanReSizeView: Boolean; virtual;
    procedure RepaintShadow; virtual;
    procedure WantDragDrop(var Event : TEvent; MousePos : TPoint); virtual;
    function HasMoved(P1, P2 : TPoint) : Boolean; virtual;
  private
    OldBounds : TRect;
    procedure DrawCursor;
    procedure DrawHide(LastView: PView);
    procedure DrawShow(LastView: PView);
    procedure DrawUnderRect(var R: TRect; LastView: PView);
    procedure DrawUnderView(DoShadow: Boolean; LastView: PView);
    procedure ResetCursor; virtual;
    procedure setStateView(Value: Word);
    procedure setOwnerGroup(Value: PGroup);
    function getClientRectFromBounds: TRect;
  public
    property State: Word read FState write setStateView;    //solo para depuración
    property Owner: PGroup read FOwner write setOwnerGroup; //solo para depuración
  end;

  { TGroup object }

  PVideoBuf = ^TVideoBuf;
  TVideoBuf = array [0 .. 3999] of Word;
  SelectMode = (NormalSelect, EnterSelect, LeaveSelect);

  TGroup = class(TView)
  public
    Last: PView;
    Current: PView;
    Phase: TPhases;
    Buffer: PVideoBuf;
    EndState: Word;
    LockFlag: Byte;
    Clip: TRect;
    constructor Init(var Bounds: TRect); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Store(var S: TStream); override;
    procedure Awaken; override;
    procedure ChangeBounds(var Bounds: TRect); override;
    function DataSize: DWord; override;
    procedure Delete(P: PView);
    procedure Draw; override;
    procedure EndModal(Command: Word); override;
    procedure EventError(var Event: TEvent); virtual;
    function ExecView(P: PView): Word;
    function Execute: Word; override;
    function First: PView;
    function FocusNext(Forwards: Boolean): Boolean;
    procedure ForEach(AProcFarAddr: Pointer; DataTest: Pointer);
    function FirstThat(AFuncFarAddr: Pointer; DataTest: Pointer)
      : PView; virtual;
    procedure GetData(var Rec); override;
    function GetHelpCtx: Word; override;
    procedure GetSubViewPtr(var S: TStream; var P);
    procedure HandleEvent(var Event: TEvent); override;
    procedure Insert(P: PView);
    procedure InsertBefore(P, Target: PView);
    procedure Lock;
    procedure Unlock;
    procedure PutSubViewPtr(var S: TStream; P: PView);
    procedure Redraw;
    procedure SelectNext(Forwards: Boolean);
    procedure SetData(var Rec); override;
    procedure SetState(AState: Word; Enable: Boolean); override; // ok
    function Valid(Command: Word): Boolean; override;
    // procedure GetEvent(var Event: TEvent); override;
    // procedure PutEvent(var Event: TEvent); override;
    function Focus: Boolean; override;
    procedure RepaintShadow; override;
  private
    function At(Index: Integer): PView;
    function IndexOf(P: PView): Integer;
    procedure DrawSubViews(P, Bottom: PView);
    function FirstMatch(AState: Word; AOptions: Word): PView;
    function FindNext(Forwards: Boolean): PView;
    procedure FreeBuffer;
    procedure GetBuffer;
    procedure InsertView(P, Target: PView);
    procedure RemoveView(P: PView);
    procedure ResetCurrent;
    procedure ResetCursor; override;
    procedure SetCurrent(P: PView; Mode: SelectMode);
    procedure GetExtent(var Extent: TRect);
  end;

  { TFrame types }
  TTitleStr = string[80];

  TFrame = class(TView)
  public
    FrameMode: Word;
    constructor Init(var Bounds: TRect); reintroduce;
    destructor Done; override;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure SetState(AState: Word; Enable: Boolean); override; // ok
  private
    //procedure FrameLine(var FrameBuf: TDrawBuffer; Y, N: Integer; Color: Byte);
    procedure FrameLine(var FrameBuf: TDrawBuffer; Y, N: Integer; Color: Byte);
  end;

  { ScrollBar characters }
  TScrollChars = array [0 .. 4] of AnsiChar;

  TScrollBar = class(TView)
  public
    Value: Integer;
    FMin: Integer;
    FMax: Integer;
    PgStep: Integer;
    ArStep: Integer;
    Chars: TScrollChars;

    constructor Init(var Bounds: TRect); reintroduce;
    constructor Load(var S: TStream); override;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure ScrollDraw; virtual;
    function ScrollStep(Part: Integer): Integer; virtual;
    procedure SetParams(AValue, AMin, AMax, APgStep, AArStep: Integer);
    procedure SetRange(AMin, AMax: Integer);
    procedure SetStep(APgStep, AArStep: Integer);
    procedure SetValue(AValue: Integer);
    procedure Store(var S: TStream); override;

    procedure setMin(Value: Integer);
    procedure setMax(Value: Integer);
    property Min: Integer read FMin write setMin;
    property Max: Integer read FMax write setMax;
  private
    procedure DrawPos(Pos: Integer);
    function GetPos: Integer;
    function GetSize: Integer;
  end;

  TScroller = class(TView)
  public
    HScrollBar: PScrollBar;
    VScrollBar: PScrollBar;
    Delta: TPoint;
    Limit: TPoint;
    DrawLock: Byte;
    DrawFlag: Boolean;

    constructor Init(var Bounds: TRect; AHScrollBar, AVScrollBar: PScrollBar);
      reintroduce;
    constructor Load(var S: TStream); override;
    procedure ChangeBounds(var Bounds: TRect); override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure ScrollDraw; virtual;
    procedure ScrollTo(X, Y: Integer);
    procedure SetLimit(X, Y: Integer);
    procedure SetState(AState: Word; Enable: Boolean); override; // ok
    procedure Store(var S: TStream); override;
  private
    procedure CheckDraw;
  end;

  TListViewer = class(TView)
  public
    HScrollBar  : PScrollBar;
    VScrollBar  : PScrollBar;
    NumCols     : Integer;
    TopItem     : Integer;
    Focused     : Integer;
    Range       : Integer;
    MultiSelect : Boolean;
    IsEnterSel  : Boolean;

    constructor Init(var Bounds: TRect; ANumCols: Word;
      AHScrollBar, AVScrollBar: PScrollBar); reintroduce;
    constructor Load(var S: TStream); override;
    procedure ChangeBounds(var Bounds: TRect); override;
    procedure Draw; override;
    procedure FocusItem(Item: Integer); virtual;
    function GetPalette: PPalette; override;
    function GetText(Item: Integer; MaxLen: Integer): ShortString; virtual;
    function IsSelected(Item: Integer): Boolean; virtual;
    procedure HandleEvent(var Event: TEvent); override;
    procedure SelectItem(Item: Integer); virtual;
    procedure ChangeItem(Item: Integer); virtual;
    procedure SetRange(ARange: Integer);
    procedure SetState(AState: Word; Enable: Boolean); override; // ok
    procedure Store(var S: TStream); override;
  private
    procedure FocusItemNum(Item: Integer);
  end;

  TWindow = class(TGroup)
  public
    Flags: Byte;
    ZoomRect: TRect;
    Number: Integer;
    Palette: Integer;
    Frame: PFrame;
    Title: Objects.PString;
    { PString mapea limpiamente al TString moderno de Objects.pas }

    constructor Init(var Bounds: TRect; ATitle: TTitleStr; ANumber: Integer);
      reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Close; virtual;
    function GetPalette: PPalette; override;
    function GetTitle(MaxSize: Integer): TTitleStr; virtual;
    procedure SetTitle(ATitle : TTitleStr); virtual;
    procedure HandleEvent(var Event: TEvent); override;
    procedure InitFrame; virtual;
    procedure SetState(AState: Word; Enable: Boolean); override; // ok
    procedure SizeLimits(var Min, Max: TPoint); override;
    function StandardScrollBar(AOptions: Word): PScrollBar;
    procedure Store(var S: TStream); override;
    procedure Zoom; virtual;
    procedure SetBounds(var Bounds: TRect); override;
    procedure RepaintShadow; override;
  end;

  TProcFarTestView = procedure(AView: PView; DataTest: Pointer);

  { Función global despachadora de mensajes de Turbo Vision }
function Message(Receiver: PView; What, Command: Word;
  InfoPtr: Pointer): Pointer;

function PostMessage(Receiver: PView; What, Command: Word;
  InfoPtr: Pointer): Pointer;

procedure ResetDesignPalette;

var
  OwnerGroup: PGroup;
  OwnerView: PView;
  TheTopView: PView;

  { MapColor error return value }
  CursorLines: Word;
  CurCommandSet: TCommandSet;
  CommandSetChanged: Boolean;
  ShowMarkers: Boolean;
  FixupList: TFixupList;
  ParentView: PView;
  IsDesktopVisible: Boolean;
  ListPostEvent : PCollection;
  CPaletteDesign : shortString;


  { Characters used for drawing selected and default items in }
  { monochrome color sets }

const
  SpecialChars: array [0 .. 5] of AnsiChar = (#175, #174, #26, #27, ' ', ' ');

  { shadow restore }
  IsRestoring: Boolean = False;
  RestoreCount: Integer = 0;

  { DesignTime Status }
  IsDesignTime : Boolean = False;

implementation

uses Memory;

{ ******** IMPLEMENTACIÓN DE TFRAME (BORDES Y DECORACIONES) ******** }

const
  { Bit flags to determine how to draw the frame icons }

  fmCloseClicked = $0001;
  fmZoomClicked = $0002;

  { DataTest types: far call used by `forEach` and `firstThat` methods }
type
  THandleDatafar = packed record
    RPhase: TPhases;
    REvent: PEvent;
  end;

  TDataSetStateFar = record
    RState: Word;
    REnable: Boolean;
  end;

  TDatMatchesFar = record
    RState: Word;
    ROptions: Word;
  end;

function Message(Receiver: PView; What, Command: Word;
  InfoPtr: Pointer): Pointer;
var
  Event: TEvent;
begin
  Result := nil;
  if Receiver = nil then
    Exit;

  FillChar(Event, SizeOf(TEvent), 0);
  Event.What := What;

  if What = evBroadcast then
  begin
    Event.Command := Command;
    Event.InfoPtr := InfoPtr;
  end
  else if What = evCommand then
  begin
    Event.Command := Command;
    Event.InfoPtr := InfoPtr;
  end;

  Receiver.HandleEvent(Event);

  if Event.What = evNothing then
    Result := Event.InfoPtr;
end;

function PostMessage(Receiver: PView; What, Command: Word;
  InfoPtr: Pointer): Pointer;
var
  Event: TEvent;
  P : PPostEvent;
begin
  Result := nil;
  if Receiver = nil then
    Exit;

  FillChar(Event, SizeOf(TEvent), 0);
  Event.What := What;
  Event.Command := Command;
  Event.InfoPtr := InfoPtr;
  //Receiver.PutEvent(Event);
  P := TPostEvent.Init(Receiver, Event);
  Views.ListPostEvent.Insert(P);
  Result := Receiver;
end;

procedure ResetDesignPalette;
begin
  CPaletteDesign:=
        #$71#$70#$78#$74#$20#$28#$24#$17#$1F#$1A#$31#$31#$1E#$71#$1F +
    #$37#$3F#$3A#$13#$13#$3E#$21#$3F#$70#$7F#$7A#$13#$13#$70#$7F#$7E +
    #$70#$7F#$7A#$13#$13#$70#$70#$7F#$7E#$20#$2B#$2F#$78#$2E#$70#$30 +
    #$3F#$3E#$1F#$2F#$1A#$20#$72#$31#$31#$30#$2F#$3E#$31#$13#$38#$0A +
    #$17#$1F#$1A#$71#$71#$1E#$17#$1F#$1E#$20#$2B#$2F#$78#$2E#$10#$30 +
    #$3F#$3E#$70#$2F#$7A#$20#$12#$31#$31#$30#$2F#$3E#$31#$13#$38#$00 +
    #$37#$3F#$3A#$13#$13#$3E#$30#$3F#$3E#$20#$2B#$2F#$78#$2E#$30#$70 +
    #$7F#$7E#$1F#$2F#$1A#$20#$32#$31#$71#$70#$2F#$7E#$71#$13#$38#$00;
end;

{ TPostEvent }


constructor TPostEvent.Init(AReceiver : PView; AEvent : TEvent);
begin
  inherited Init;
  Receiver   := AReceiver;
  Event      := AEvent;
  ResultPost := nil;
end;

constructor TPostEvent.Init(AClone : PPostEvent);
begin
  inherited Init;
  Receiver   := AClone.Receiver;
  Event      := AClone.Event;
  ResultPost := AClone.ResultPost;
end;

destructor TPostEvent.Done;
begin
  inherited Done;
end;

procedure TPostEvent.ProcessEvent;
begin
  if Receiver = nil then Exit;
  ResultPost := Message(Receiver, Event.What, Event.Command, Event.InfoPtr);
end;


{ Emulación de funciones auxiliares que antes eran ensamblador }
{ ******** ALGORITMOS NATIVOS DE COLOR Y TRADUCCIÓN DE BUFFERS ******** }

function MapColor(IndxColor: Byte): Byte;
var
  Cur: PView;
  ColorPal: PString; // PString en Delphi apunta nativamente a un ShortString
  subIndxColor: Byte;
  L: Byte;
begin
  if IndxColor = 0 then
  begin
    Result := ErrorAttr; // $4F; // ErrorAttr por defecto (Blanco sobre Rojo)
    Exit;
  end;

  subIndxColor := IndxColor;
  Cur := Views.OwnerView;

  while Cur <> nil do
  begin
    ColorPal := PString(Cur.GetPalette);

    if (ColorPal <> nil) then
    begin
      L := Ord(ColorPal^[0]);
      if L > 0 then
      begin
        if subIndxColor <= L then
        begin
          subIndxColor := Ord(ColorPal^[subIndxColor]);
          if subIndxColor = 0 then
          begin
            Result := ErrorAttr; // $4F;
            Exit;
          end;
        end
        else
        begin
          // Si el índice supera el tamaño de la paleta actual: JA/JG @@3
          Result := ErrorAttr; // $4F;
          Exit;
        end;
      end;
    end;

    // Avanzamos al contenedor de arriba (Owner)
    Cur := Cur.Owner;
  end;
  // Si superó toda la jerarquía con éxito, subIndxColor tiene el atributo final
  Result := subIndxColor;
end;

procedure asmMapColor(var AL: Byte);
var
  AX, SI, DI: TASMReg;
  pESDI: TSegOfs; // Emula ES:DI (Puntero a la vista actual en el bucle)
  PPalette: PString; // Puntero a la paleta devuelta por GetPalette
  Etiqueta: Integer;
  pSelf: PView;
begin
  PPalette := nil;
  pSelf := Views.OwnerView;
  // Views.OwnerView debe apuntar al VIEW que solicita el color

  AX.AReg.DataLo := AL;
  // AX contendrá nuestro color de entrada en Lo Byte (==AL reg)
  if AX.AReg.DataLo = 0 then // OR AL, AL
  begin // JE @@3
    Etiqueta := 3; // @@3
  end
  else if pSelf = nil then
  begin
    Etiqueta := 3; // @@3
  end
  else
  begin
    pESDI := TSegOfs(pSelf); // LES DI, [BP].Self
    Etiqueta := 1; // @@1
  end;

  repeat
    case Etiqueta of
      1: // @@1:
        begin
          // PUSH(pESDI.RSeg.Data);                        // PUSH ES
          // PUSH(pESDI.ROfs.Data);                        // PUSH DI
          // PUSH(AX.AReg.Data);                           // PUSH AX
          // PUSH(pESDI.RSeg.Data);                        // PUSH ES
          // PUSH(pESDI.ROfs.Data);                        // PUSH DI
          // MOV DI,ES:[DI]
          PPalette := PString(PView(pESDI).GetPalette);
          // CALL DWORD PTR [DI].TView_GetPalette
          // MOV BX,AX
          // MOV ES,DX
          // OR AX,DX
          // POP(AX.AReg.Data);                            // POP AX
          // POP(DI.AReg.Data);                            // POP DI
          // POP(DX.AReg.Data);                            // POP DX
          if (PPalette = nil) or (PPalette^[0] = #0) then
          begin
            Etiqueta := 2; // JE @@2
          end
          else
          begin
            if AX.AReg.DataLo > Ord(PPalette^[0]) then // CMP AL,ES:[BX]
            begin
              Etiqueta := 3; // JA  @@3
            end
            else
            begin
              AX.AReg.DataLo := // SEGES XLAT
                Ord(PPalette^[AX.AReg.DataLo]);
              if AX.AReg.DataLo = 0 then // OR AL,AL
              begin
                Etiqueta := 3; // JE @@3
              end
              else
              begin
                Etiqueta := 2; // continúa búsqueda en siguiente owner.
              end;
            end;
          end;
        end;
      2: // @@2:
        begin
          // seguimos con el siguiente owner si existe     // MOV ES,DX
          pESDI := TSegOfs(PView(pESDI).Owner); // LES DI,ES:[DI].TView.Owner
          SI.AReg.Data := pESDI.RSeg.Data; // MOV SI,ES
          DI.AReg.Data := pESDI.ROfs.Data;
          if (SI.AReg.Data + DI.AReg.Data <> 0) then // OR SI,DI
          begin
            if (PPalette <> nil) and (PPalette = @CPaletteDesign) then
              Etiqueta := 4
            else
              Etiqueta := 1; // Sig. OWNER <> nil         // JNE @@1
          end
          else
          begin
            Etiqueta := 4; // Sig. OWNER = nil ==> THE END// JMP @@4
          end;
        end;
      3: // @@3:
        begin
          AL := ErrorAttr; // $4F;                          // MOV AL,ErrorAttr
          Etiqueta := 5;
        end;
      4: // @@4:
        begin
          AL := AX.AReg.DataLo;
          Etiqueta := 5;
        end;
    end;
  until (Etiqueta = 5);
end;

function asmMapCPair(ColorPair: Word): Word;
var
  AX: TASMReg;
begin
  // El par viene en AX (AH = Color 2, AL = Color 1)
{$IFDEF WIN32}
  AX.AReg.Data := ColorPair;
  if AX.AReg.DataHi <> 0 then // OR AH,AH
  begin // JE @@1
    SwapWord(AX.AReg.Data); // XCHG AL,AH
    asmMapColor(AX.AReg.DataLo); // CALL MapColor
    SwapWord(AX.AReg.Data); // XCHG AL,AH
  end;
  asmMapColor(AX.AReg.DataLo); // @@1: CALL MapColor
  Result := AX.AReg.Data;
{$ELSE}
  AX.AReg.DataLo := ColorPair;
  if AX.AReg.DataLoHi <> 0 then // OR AH,AH
  begin // JE @@1
    SwapWord(AX.AReg.DataLo); // XCHG AL,AH
    asmMapColor(AX.AReg.DataLoLo); // CALL MapColor
    SwapWord(AX.AReg.DataLo); // XCHG AL,AH
  end;
  asmMapColor(AX.AReg.DataLoLo); // @@1: CALL MapColor
  Result := AX.AReg.DataLo;
{$ENDIF}
end;

procedure MapCPair(var ColorPair: Word);
begin
  if WordRec(ColorPair).Lo > 0 then
    WordRec(ColorPair).Lo := MapColor(WordRec(ColorPair).Lo);
  if WordRec(ColorPair).Hi > 0 then
    WordRec(ColorPair).Hi := MapColor(WordRec(ColorPair).Hi);
end;

procedure WriteView(X, Y, W, H: Integer; var Buf; View: TView);
var
  LocalOrigin, GlobalPos: Objects.TPoint;
  ScreenLineOffset: Integer;
  SourcePtr, DestPtr: PWord;
  RowIdx: Integer;
  LeftClip: Integer; { Cantidad de caracteres truncados a la izquierda }
begin
  if (H <= 0) or (W <= 0) then
    Exit;
  if (View.State and sfShadow) <> 0 then
  begin
    if (Y < 0) or (Y - ShadowSize.Y >= View.Size.Y) then
      Exit;
    if (X < 0) or (X - ShadowSize.X >= View.Size.X) then
      Exit;
  end
  else
  begin
    if (Y < 0) or (Y >= View.Size.Y) then
      Exit;
    if (X < 0) or (X >= View.Size.X) then
      Exit;
  end;

  if ((View.State and sfVisible) = 0) or (View.Owner = nil) then
    Exit;
  if Drivers.ScreenBuffer = nil then
    Exit;

  LocalOrigin.X := 0;
  LocalOrigin.Y := 0;
  View.MakeGlobal(LocalOrigin, GlobalPos);

  Inc(GlobalPos.X, X);
  Inc(GlobalPos.Y, Y);

  { --- CONTROL MÁSTER DE CLIPPING COMPATIBLE 32/64 BITS --- }
  LeftClip := 0;
  if GlobalPos.X < 0 then
  begin
    LeftClip := -GlobalPos.X; { Si es -1, recortamos 1 carácter }
    GlobalPos.X := 0; { Forzamos el inicio visual en la columna 0 }
    Dec(W, LeftClip); { Reducimos el ancho de la línea a pintar }
  end;

  { Si tras el recorte izquierdo la línea se queda sin ancho visible, salimos }
  if W <= 0 then
    Exit;

  for RowIdx := 0 to H - 1 do
  begin
    { Validamos límites verticales y horizontales de la fila actual }
    if (GlobalPos.Y >= 0) and (GlobalPos.Y < Drivers.ScreenHeight) and
      (GlobalPos.X < Drivers.ScreenWidth) then
    begin
      { Ajustamos el ancho si la línea desborda el extremo derecho de la consola }
      if (GlobalPos.X + W > Drivers.ScreenWidth) then
        W := Drivers.ScreenWidth - GlobalPos.X;

      if W > 0 then
      begin
        { Inicializamos el puntero al buffer original de la fila }
        SourcePtr := @Buf;
        { --- DESPLAZAMIENTO DEL PUNTERO DE ORIGEN --- }
        { Si hubo recorte izquierdo, avanzamos el puntero para saltarnos las celdas ocultas }
        Inc(SourcePtr, LeftClip);

        { Calculamos el offset lineal directo sobre el ScreenBuffer de Drivers.pas }
        ScreenLineOffset := (GlobalPos.Y * Drivers.ScreenWidth) + GlobalPos.X;

        DestPtr := PWord(Drivers.ScreenBuffer);
        Inc(DestPtr, ScreenLineOffset);

        { Volcamos la porción visible de la línea de forma contigua }
        Move(SourcePtr^, DestPtr^, W * SizeOf(Word));
      end;
    end;
    Inc(GlobalPos.Y);
    // NOTA HISTÓRICA: Si la vista es TBackground o un TScroller bufferizado,
    // Borland reusaba la misma línea de buffer para todas las filas.
    // Si la vista tuviera líneas distintas (como un diálogo), el puntero SourcePtr
    // debería avanzar, pero en TV el búfer de WriteLine se pasa por renglón individual.

  end;
end;

// obtenemnos datos de screen ya impresos
procedure ReadCharsView(X, Y: Integer; LineLenChars: Integer;
  var LenRead: Integer; var Buf; View: TView);
var
  pBuff: PWord;
  pBuffScrn: PByte;
  LocalOrigin: Objects.TPoint;
  GlobalPos: Objects.TPoint;
  posScreen: Integer;
  posX: Integer;
  I: Integer;
begin
  pBuffScrn := Drivers.LastScreenBuffer;
  LenRead := 0;
  if pBuffScrn = nil then
    Exit;
  if LineLenChars < 1 then
    Exit;
  if (Y < 0) or (Y > Drivers.ScreenHeight) then
    Exit;
  if (X < 0) or (X > Drivers.ScreenWidth) then
    Exit;

  LocalOrigin.X := 0;
  LocalOrigin.Y := 0;
  View.MakeGlobal(LocalOrigin, GlobalPos);

  { Sumamos el desplazamiento inicial X e Y solicitado por el componente }
  Inc(GlobalPos.X, X);
  Inc(GlobalPos.Y, Y);
  if GlobalPos.X < 0 then
    GlobalPos.X := 0;
  if GlobalPos.Y < 0 then
    GlobalPos.Y := 0;

  if (GlobalPos.Y >= 0) and (GlobalPos.Y < Drivers.ScreenHeight) and
    (GlobalPos.X >= 0) and (GlobalPos.X < Drivers.ScreenWidth) then
  begin
    posScreen := (GlobalPos.Y * Drivers.ScreenWidth) + GlobalPos.X; // + 1;
    Inc(pBuffScrn, posScreen * SizeOf(Word));

    pBuff := PWord(@Buf);
    posX := GlobalPos.X;
    I := 0;
    while (I < LineLenChars) and (posX < Drivers.ScreenWidth) do
    begin
      // WordRec(pBuff^).Lo := WordRec(pBuffScrn^).Lo; //Letter
      // WordRec(pBuff^).Hi := WordRec(pBuffScrn^).Hi; //Attribute
      Move(pBuffScrn^, pBuff^, SizeOf(Word));
      Inc(I);
      Inc(posX);
      Inc(pBuffScrn, SizeOf(Word));
      Inc(pBuff);
      Inc(LenRead);
    end;
  end;
end;

{ ******** IMPLEMENTACIÓN DE TVIEW ******** }

constructor TView.Init(var Bounds: TRect);
begin
  inherited Init;
  Owner := nil;
  State := sfVisible;
  SetBounds(Bounds);
  DragMode := dmLimitLoY;
  HelpCtx := hcNoContext;
  EventMask := evMouseDown + evKeyDown + evCommand;
  OldBounds.Copy(Bounds);
end;

constructor TView.Load(var S: TStream);
var
  pTemp: TPoint16;
begin
  inherited Init;

  if not Objects.isWin16 then
  begin
    S.Read(Origin, SizeOf(TPoint));
    S.Read(Size, SizeOf(TPoint));
    S.Read(Cursor, SizeOf(TPoint));
  end
  else
  begin
    S.Read(pTemp, SizeOf(TPoint16));
    Origin.Assign(pTemp.X, pTemp.Y);
    S.Read(pTemp, SizeOf(TPoint16));
    Size.Assign(pTemp.X, pTemp.Y);
    S.Read(pTemp, SizeOf(TPoint16));
    Cursor.Assign(pTemp.X, pTemp.Y);
  end;

  S.Read(GrowMode, SizeOf(Byte));
  S.Read(DragMode, SizeOf(Byte));
  S.Read(HelpCtx, SizeOf(Word));
  S.Read(FState, SizeOf(Word));
  S.Read(Options, SizeOf(Word));
  S.Read(EventMask, SizeOf(Word));
end;

destructor TView.Done;
begin
  Hide;
  if Owner <> nil then
    Owner.Delete(Self);
  inherited Done;
end;

procedure TView.Awaken;
begin
  { El método base queda vacío, pero las clases hijas como TGroup lo sobreescribirán }
end;

procedure TView.UpdateClipboardWin;
begin
  { implementar por herederos }
end;

procedure TView.BlockCursor;
begin
  SetState(sfCursorIns, True); // ok
end;

procedure TView.CalcBounds(var Bounds: TRect; Delta: TPoint);
var
  S, D: Integer;
  MinLen, MaxLen: TPoint;

  procedure Grow(var I: Integer);
  begin
    if (GrowMode and gfGrowRel) = 0 then
      Inc(I, D)
    else if (S - D) <> 0 then
      I := (I * S + (S - D) shr 1) div (S - D);
  end;

  function Range(Val, MinVal, MaxVal: Integer): Integer;
  begin
    if Val < MinVal then
      Result := MinVal
    else if Val > MaxVal then
      Result := MaxVal
    else
      Result := Val;
  end;

begin
  GetBounds(Bounds);
  if Owner <> nil then
  begin
    { Cálculo e interpolación en el eje X }
    S := Owner.Size.X;
    D := Delta.X;
    if (GrowMode and gfGrowLoX) <> 0 then
      Grow(Bounds.A.X);
    if (GrowMode and gfGrowHiX) <> 0 then
      Grow(Bounds.B.X);

    if (Bounds.B.X - Bounds.A.X) > MaxViewWidth then
      Bounds.B.X := Bounds.A.X + MaxViewWidth;

    { Cálculo e interpolación en el eje Y }
    S := Owner.Size.Y;
    D := Delta.Y;
    if (GrowMode and gfGrowLoY) <> 0 then
      Grow(Bounds.A.Y);
    if (GrowMode and gfGrowHiY) <> 0 then
      Grow(Bounds.B.Y);

    SizeLimits(MinLen, MaxLen);
    Bounds.B.X := Bounds.A.X + Range(Bounds.B.X - Bounds.A.X, MinLen.X,
      MaxLen.X);
    Bounds.B.Y := Bounds.A.Y + Range(Bounds.B.Y - Bounds.A.Y, MinLen.Y,
      MaxLen.Y);
  end;
end;

procedure TView.ChangeBounds(var Bounds: TRect);
begin
  SetBounds(Bounds);
  DrawView;
end;

procedure TView.ClearEvent(var Event: TEvent);
begin
  Event.What := evNothing;
  Event.InfoPtr := Self;
end;

function TView.CommandEnabled(Command: Word): Boolean;
begin
  Result := CurCommandSet[Command];
end;

function TView.DataSize: DWord;
begin
  Result := 0; { El objeto vista base no transporta buffers de datos }
end;

procedure TView.DisableCommands(Commands: TCommands);
begin
  EnableCommands(Commands, False);
end;

procedure TView.EnableCommands(Commands: TCommands; const Enable : Boolean = True);
var
  I, Len : Integer;
begin
  CommandSetChanged := False;
  Len := Length(Commands);
  for I:=0 to Len-1 do
  begin
    if CurCommandSet[Commands[I]] <> Enable then
    begin
      CurCommandSet[Commands[I]] := Enable;
      CommandSetChanged := True;
    end;
  end;
end;

procedure TView.DragView(Event: TEvent; Mode: Byte; var Limits: TRect;
  MinSize, MaxSize: TPoint);
var
  P: TPoint;
  S: TPoint;
  SaveBounds: TRect;

  function Min(I, J: Integer): Integer;
  begin
    if I < J then
      Result := I
    else
      Result := J;
  end;

  function Max(I, J: Integer): Integer;
  begin
    if I > J then
      Result := I
    else
      Result := J;
  end;

  procedure MoveGrow(Pt, Sz: TPoint);
  var
    R: TRect;
  begin
    Sz.X := Min(Max(Sz.X, MinSize.X), MaxSize.X);
    Sz.Y := Min(Max(Sz.Y, MinSize.Y), MaxSize.Y);
    Pt.X := Min(Max(Pt.X, Limits.A.X - Sz.X + 1), Limits.B.X - 1);
    Pt.Y := Min(Max(Pt.Y, Limits.A.Y - Sz.Y + 1), Limits.B.Y - 1);
    if (Mode and dmLimitLoX) <> 0 then
      Pt.X := Max(Pt.X, Limits.A.X);
    if (Mode and dmLimitLoY) <> 0 then
      Pt.Y := Max(Pt.Y, Limits.A.Y);
    if (Mode and dmLimitHiX) <> 0 then
      Pt.X := Min(Pt.X, Limits.B.X - Sz.X);
    if (Mode and dmLimitHiY) <> 0 then
      Pt.Y := Min(Pt.Y, Limits.B.Y - Sz.Y);
    R.Assign(Pt.X, Pt.Y, Pt.X + Sz.X, Pt.Y + Sz.Y);
    Locate(R);
    if Self.Owner <> nil then
      message(Self.Owner, evBroadcast, vmWindowChanged, Pointer(Self));
  end;

  procedure Change(DX, DY: Integer);
  begin
    if (Mode and dmDragMove <> 0) and (GetShiftState and $03 = 0) then
    begin
      Inc(P.X, DX);
      Inc(P.Y, DY);
    end
    else if (Mode and dmDragGrow <> 0) and (GetShiftState and $03 <> 0) then
    begin
      Inc(S.X, DX);
      Inc(S.Y, DY);
    end;
  end;

  procedure Update(X, Y: Integer);
  begin
    if Mode and dmDragMove <> 0 then
    begin
      P.X := X;
      P.Y := Y;
    end;
  end;

begin
  SetState(sfDragging, True); // ok
  if Event.What = evMouseDown then
  begin
    if (Mode and dmDragMove) <> 0 then
    begin
      P.X := Origin.X - Event.Where.X;
      P.Y := Origin.Y - Event.Where.Y;
      repeat
        Inc(Event.Where.X, P.X);
        Inc(Event.Where.Y, P.Y);
        MoveGrow(Event.Where, Size);
      until not MouseEvent(Event, evMouseMove);
    end
    else begin
      P.X := Size.X - Event.Where.X;
      P.Y := Size.Y - Event.Where.Y;
      repeat
        Inc(Event.Where.X, P.X);
        Inc(Event.Where.Y, P.Y);
        MoveGrow(Origin, Event.Where);
      until not MouseEvent(Event, evMouseMove);
    end;
  end
  else begin
    GetBounds(SaveBounds);
    repeat
      P := Origin;
      S := Size;
      KeyEvent(Event);
      case Event.KeyCode and $FF00 of
        kbLeft:
          Change(-1, 0);
        kbRight:
          Change(1, 0);
        kbUp:
          Change(0, -1);
        kbDown:
          Change(0, 1);
        kbCtrlLeft:
          Change(-8, 0);
        kbCtrlRight:
          Change(8, 0);
        kbHome:
          Update(Limits.A.X, P.Y);
        kbEnd:
          Update(Limits.B.X - S.X, P.Y);
        kbPgUp:
          Update(P.X, Limits.A.Y);
        kbPgDn:
          Update(P.X, Limits.B.Y - S.Y);
      end;
      MoveGrow(P, S);
    until (Event.KeyCode = kbEnter) or (Event.KeyCode = kbEsc);
    if Event.KeyCode = kbEsc then
    begin
      Locate(SaveBounds);
    end;
  end;
  SetState(sfDragging, False); // ok
  Message(Self, evBroadcast, vmShadowRepaint, nil);
end;

procedure TView.Draw;
var
  B: TDrawBuffer;
  AColor: Word;
begin

  { Implementación base por defecto de un TView: Limpiar su área visible con espacios }
  AColor := GetColor($0001); // 1
  MoveChar(B, ' ', WordRec(AColor).Lo, Size.X);
  WriteLine(0, 0, Size.X, Size.Y, B);
end;

procedure TView.DrawView;
begin
  if (State and sfVisible) <> 0 then
  // if Exposed then
  begin
    CriticalAcquire;
    try
      Draw; // Llama al método virtual de dibujo (ej. TMenuBar.Draw, TDesktop.Draw)
      DrawCursor; // Dibuja el cursor de texto
      RepaintShadow;
    finally
      CriticalRelease;
    end;
  end;
end;

procedure TView.WantDragDrop(var Event : TEvent; MousePos : TPoint);
begin
  { build the descendant }
end;

function TView.HasMoved(P1, P2 : TPoint) : Boolean;
begin
  Result := (P1.X <> P2.X) or (P1.Y <> P2.Y);
end;

procedure TView.EndModal(Command: Word);
var
  P: PView;
begin
  P := TopView;
  if P <> nil then
    P.EndModal(Command);
end;

function TView.EventAvail: Boolean;
var
  Event: TEvent;
begin
  // Obtiene el evento actual de la cola. Si hay algo, lo devuelve al buffer para no perderlo
  GetEvent(Event);
  if Event.What <> evNothing then
    PutEvent(Event);
  Result := (Event.What <> evNothing);
end;

function TView.Execute: Word;
begin
  Result := cmCancel;
end;

function TView.Exposed: Boolean;
var
  // AX, BX, CX, DX, SI, DI: TASMReg;
  AX, BX, CX, SI: TASMReg;
  pESDI, pTarget: Pointer;
  CF: Boolean;
  Etiqueta: Integer;

  // Pilas de software para emular el comportamiento de la CPU de 16 bits
  CallStack: array [0 .. 63] of Integer;
  CSP: Integer; // Call Stack Pointer

  DataStack: array [0 .. 1024] of Int64;
  DSP: Integer; // Data Stack Pointer

  // Métodos auxiliares de la máquina de estados
  procedure PUSH(Value: Int64);
  begin
    Inc(DSP);
    DataStack[DSP] := Value;
  end;

  function POP: Int64;
  begin
    Result := DataStack[DSP];
    Dec(DSP);
  end;

  procedure Call(DestState, ReturnState: Integer);
  begin
    Inc(CSP);
    CallStack[CSP] := ReturnState;
    Etiqueta := DestState;
  end;

  procedure RETN;
  begin
    if CSP > 0 then
    begin
      Etiqueta := CallStack[CSP];
      Dec(CSP);
    end;
  end;

  function wiADD(AReg: TASMReg; Value: Integer): TASMReg;
  begin
{$IFDEF WIN64}
    Result.AReg.DataLo := AReg.AReg.DataLo + Word(TInt(Value).intLo);
{$ELSE}
    Result.AReg.Data := AReg.AReg.Data + Word(TInt(Value).intLo);
{$ENDIF}
  end;

begin
  CSP := 0;
  DSP := 0;
  CF := False;
  pTarget := nil;

  pESDI := Self; // LES DI, Self
  if (PView(pESDI).State and sfExposed) = 0 then
  // TEST ES:[DI].TView.State, sfExposed / JE @@2
  begin
    Etiqueta := 2; // JE @@2
  end
  else
  begin
    AX.AReg.Data := 0; // XOR AX, AX
    Etiqueta := 1; // @@1
  end;

  repeat
    case Etiqueta of
      1:
        begin // INICIO
          if TASMSigned(AX.AReg) >= PView(Self).Size.Y then
          // CMP AX, ES:[DI].TView.Size.Y / JGE @@2
          begin
            Etiqueta := 2; // JGE @@2
          end
          else
          begin
            BX.AReg.Data := 0; // XOR BX, BX
            CX.AReg.Data := PView(Self).Size.X; // MOV CX, ES:[DI].TView.Size.X
            PUSH(AX.AReg.Data); // PUSH AX
            // Saltamos a @@11, retornará al estado 4
            Call(11, 4); // CALL @@11
          end;
        end;
      2: // @@2:
        begin
{$IFDEF WIN64}
          AX.AReg.DataLoLo := 0;
{$ELSE}                                                    // MOV AL, 0
          AX.AReg.DataLo := 0;
{$ENDIF}
          // Result := False;
          Etiqueta := 30; // JMP @@30
          // Exit;
        end;
      3: // @@3:
        begin // MOV AL, 1
{$IFDEF WIN64}
          AX.AReg.DataLoLo := 1;
{$ELSE}
          AX.AReg.DataLo := 1;
{$ENDIF}
          // Result := True;
          Etiqueta := 30; // JMP @@30
          // Exit;
        end;
      4: // @@4:
        begin // Punto de retorno del primer CALL @@11 en @@1
          AX.AReg.Data := POP; // POP AX
          if not CF then
          begin
            Etiqueta := 3; // JNC @@3
          end
          else
          begin
            pESDI := Self; // LES DI, Self
            AX.AReg.Data := AX.AReg.Data + 1; // INC AX

            // Etiqueta := 1; //para ahorrar tiempo que la etiqueta 1 se encargue

            if TASMSigned(AX.AReg) < PView(pESDI).Size.Y then
            // CMP AX, ES:[DI].TView.Size.Y
              Etiqueta := 1 // JL @@1
            else
              Etiqueta := 2;
          end;
        end;
      8: // @@8:
        begin
          CF := True; // STC
          RETN; // RETN
        end;
      9: // @@9:
        begin
          RETN; // RETN
        end;
      10: // @@10:
        begin
          pESDI := PView(pESDI).Owner; // LES DI, ES:[DI].TView.Owner

          if (pESDI = nil) or (PGroup(pESDI).Buffer <> nil) then
          // CMP ES:[DI].TGroup.Buffer.Word[2], 0 / JNE @@9
          begin
            Etiqueta := 9; // JNE     @@9
          end
          else
          begin
            Etiqueta := 11; // Sigue a @@11
          end;
        end;
      11: // @@11:
        begin
          pTarget := pESDI; // MOV Target, DI/ES
          // AX.AReg.Data := AX.AReg.Data + PView(pESDI).Origin.Y;
          AX := wiADD(AX, PView(pESDI).Origin.Y);
          // ADD AX, ES:[DI].TView.Origin.Y
          SI.AReg.Data := PView(pESDI).Origin.X;
          // MOV SI, ES:[DI].TView.Origin.X
          BX.AReg.Data := BX.AReg.Data + SI.AReg.Data; // ADD BX,SI
          CX.AReg.Data := CX.AReg.Data + SI.AReg.Data; // ADD CX, SI
          pESDI := PView(pESDI).Owner; // LES DI, ES:[DI].TView.Owner
          if pESDI = nil then
          // (Verif. si Owner=Nil)               // MOV SI,ES y OR SI, DI
          begin
            Etiqueta := 9; // JL @@9
          end
          else
          begin
            if TASMSigned(AX.AReg) < PGroup(pESDI).Clip.A.Y then
            // CMP AX, ES:[DI].TGroup.Clip.A.Y
            begin
              Etiqueta := 8; // JL @@8
            end
            else if TASMSigned(AX.AReg) >= PGroup(pESDI).Clip.B.Y then
            // CMP AX, ES:[DI].TGroup.Clip.B.Y
            begin
              Etiqueta := 8; // JGE @@8
            end
            else
            begin
              if TASMSigned(BX.AReg) >= PGroup(pESDI).Clip.A.X then
              // CMP BX, ES:[DI].TGroup.Clip.A.X
              begin
                Etiqueta := 12; // JGE @@12
              end
              else
              begin
                BX.AReg.Data := PGroup(pESDI).Clip.A.X;
                // MOV BX,ES:[DI].TGroup.Clip.A.X
                Etiqueta := 12;
              end;
            end;
          end;
        end;
      12: // @@12:
        begin
          if TASMSigned(CX.AReg) <= PGroup(pESDI).Clip.B.X then
          // CMP CX,ES:[DI].TGroup.Clip.B.X
          begin
            Etiqueta := 13; // JLE @@13
          end
          else
          begin
            CX.AReg.Data := PGroup(pESDI).Clip.B.X;
            // MOV CX,ES:[DI].TGroup.Clip.B.X
            Etiqueta := 13;
          end;
        end;
      13: // @@13:
        begin
          if TASMSigned(BX.AReg) >= TASMSigned(CX.AReg) then // CMP BX,CX
          begin
            Etiqueta := 8; // JGE @@8
          end
          else
          begin
            pESDI := PGroup(pESDI).Last; // LES DI,ES:[DI].TGroup.Last
            Etiqueta := 20; // @@20
          end;
        end;
      20: // @@20:
        begin
          pESDI := PView(pESDI).Next; // LES DI, ES:[DI].TView.Next
          if pESDI <> pTarget then // CMP DI,Target.Word[0]
          begin // JNE @@21
            Etiqueta := 21; // MOV SI,ES
          end // CMP SI,Target.Word[2]
          else
          begin // JE @@10
            Etiqueta := 10;
          end;
        end;
      21: // @@21:
        begin
          if (PView(pESDI).State and sfVisible) = 0 then
          // TEST ES:[DI].TView.State, sfVisible
          begin
            Etiqueta := 20; // JE @@20
          end
          else
          begin
            SI.AReg.Data := PView(pESDI).Origin.Y;
            // MOV SI,ES:[DI].TView.Origin.Y
            if TASMSigned(AX.AReg) < TASMSigned(SI.AReg) then // CMP AX,SI
            begin
              Etiqueta := 20; // JL  @@20
            end
            else
            begin
              // SI.AReg.Data := SI.AReg.Data + PView(pESDI).Size.Y;
              SI := wiADD(SI, PView(pESDI).Size.Y);
              // ADD SI,ES:[DI].TView.Size.Y
              if TASMSigned(AX.AReg) >= TASMSigned(SI.AReg) then // CMP AX,SI
              begin
                Etiqueta := 20; // JGE @@20
              end
              else
              begin
                SI.AReg.Data := PView(pESDI).Origin.X;
                // MOV SI,ES:[DI].TView.Origin.X
                if TASMSigned(BX.AReg) < TASMSigned(SI.AReg) then // CMP BX,SI
                begin
                  Etiqueta := 22; // JL @@22
                end
                else
                begin
                  // SI.AReg.Data := SI.AReg.Data + PView(pESDI).Size.X;
                  SI := wiADD(SI, PView(pESDI).Size.X);
                  // ADD SI,ES:[DI].TView.Size.X
                  if TASMSigned(BX.AReg) >= TASMSigned(SI.AReg) then
                  // CMP BX,SI
                  begin
                    Etiqueta := 20; // JGE @@20
                  end
                  else
                  begin
                    BX.AReg := SI.AReg; // MOV BX,SI
                    if TASMSigned(BX.AReg) < TASMSigned(CX.AReg) then
                    // CMP BX,CX
                    begin
                      Etiqueta := 20; // JL @@20
                    end
                    else
                    begin
                      CF := True; // STC
                      RETN; // RETN
                      // Lo mismo que Etiqueta 8
                    end;
                  end;
                end;
              end;
            end;
          end;
        end;
      22: // @@22:
        begin
          if TASMSigned(CX.AReg) <= TASMSigned(SI.AReg) then // CMP CX,SI
          begin
            Etiqueta := 20; // JLE @@20
          end
          else
          begin
            // SI.AReg.Data := SI.AReg.Data + PView(pESDI).Size.X;
            SI := wiADD(SI, PView(pESDI).Size.X); // ADD SI,ES:[DI].TView.Size.X
            if TASMSigned(CX.AReg) > TASMSigned(SI.AReg) then // CMP CX,SI
            begin
              Etiqueta := 23; // JG @@23
            end
            else
            begin
              CX.AReg.Data := PView(pESDI).Origin.X;
              // MOV CX,ES:[DI].TView.Origin.X
              Etiqueta := 20; // JMP @@20
            end;
          end;
        end;
      23: // @@23:
        begin
          // Antes de hacer llamada recursiva "análoga" se deben guardar las
          // variables del entorno actual en el STACK Virtual
          PUSH(Int64(pTarget)); // PUSH Target.Word[2] y PUSH Target.Word[0]
          PUSH(Int64(pESDI)); // PUSH ES y PUSH DI
          PUSH(SI.AReg.Data); // PUSH SI
          PUSH(CX.AReg.Data); // PUSH CX
          PUSH(AX.AReg.Data); // PUSH CAX
          PUSH(BX.AReg.Data); // Se preserva BX para el fragmento derecho

          CX.AReg.Data := PView(pESDI).Origin.X;
          // MOV CX,ES:[DI].TView.Origin.X

          // Ejecuta recursión en @@20, regresa al estado 24 que es creado
          // como retorno de la recursión
          Call(20, 24); // CALL @@20
        end;
      24:
        begin
          BX.AReg.Data := POP;
          // Recupera el BX original para evaluar la sección restante
          AX.AReg.Data := POP; // POP AX
          CX.AReg.Data := POP; // POP CX
          SI.AReg.Data := POP; //
          pESDI := Pointer(POP); // POP DI y POP ES
          pTarget := Pointer(POP); // POP Target.Word[0] y  POP Target.Word[2]

          // (Si el carrier Flag (CF) regresó activado, entonces salta a @@20)
          if CF then
          begin
            Etiqueta := 20; // JC @@20
          end
          else
          begin
            RETN; // Etiqueta := 9;                                   // RETN
          end;
        end;
    end;
  until (False) or (Etiqueta = 30);
{$IFDEF WIN64}
  Result := AX.AReg.DataLoLo = 1;
{$ELSE}
  Result := AX.AReg.DataLo = 1;
{$ENDIF}
end;

function TView.Focus: Boolean;

var
  ResultFocus: Boolean;
begin
  ResultFocus := True;
  if (State and (sfSelected or sfModal)) = 0 then
  begin
    if Owner <> nil then
    begin
      ResultFocus := Owner.Focus;
      if ResultFocus then
      begin
        if (Owner.Current = nil) or ((Owner.Current.Options and ofValidate) = 0)
          or (Owner.Current.Valid(cmReleasedFocus)) then
          Select
        else
          ResultFocus := False;
      end;
    end;
  end;
  Result := ResultFocus;
end;

procedure TView.GetBounds(var Bounds: TRect);
begin
  // Reemplaza de forma plana el antiguo bloque 'assembler' con LDS SI, Self
  Bounds.Assign(Origin.X, Origin.Y, Origin.X + Size.X, Origin.Y + Size.Y);
end;

procedure TView.GetClipRect(var Clip: TRect);
begin
  GetBounds(Clip);
  if Owner <> nil then
    Clip.Intersect(Owner.Clip);
  Clip.Move(-Origin.X, -Origin.Y);
end;

function TView.GetOrigenAndRectToChild(var NewClip: TRect;
  var NewOrigin: TPoint): TPoint;
var
  R, ROwner: TRect;
  P: TPoint;
begin
  Result.Copy(Self.Origin);
  if Self.Owner = nil then
    Exit;

  Self.GetExtent(R);
  Self.Owner.GetExtent(ROwner);
  P := Self.Origin;

  if P.X < 1 then
  begin
    R.B.X := R.B.X + P.X;
    P.X := 1;
    R.A.X := P.X;
  end
  else
  begin
    if P.X + Self.Size.X >= ROwner.B.X then
    begin
      R.B.X := R.B.X - (P.X + Self.Size.X - ROwner.B.X) - 1;
    end;
  end;
  if P.Y < 1 then
  begin
    R.B.Y := R.B.Y + P.Y;
    P.Y := 1;
    R.A.Y := P.Y;
  end
  else if (P.Y + Self.Size.Y >= ROwner.B.Y) then
  begin
    R.B.Y := R.B.Y - (P.Y + Self.Size.Y - ROwner.B.Y) - 1;
  end;

  NewClip.Copy(R);
  NewOrigin.Copy(P);
end;

function TView.GetViewChildBoundsToShadow(var Bounds: TRect): TRect;
var
  P, pTemp: TPoint;
  R, RTemp: TRect;
  RB: TRect;
begin
  GetBounds(Result);
  pTemp := Self.GetOrigenAndRectToChild(R, P);
  Self.GetExtent(RTemp);
  RB.Copy(Result);
  Bounds.Copy(RB);
  if not pTemp.Equals(P) then
  begin
    Bounds.A.Copy(P);
    Bounds.B.Copy(RB.B);
    if P.X = 1 then
      Inc(Bounds.B.X, P.X);
    if P.Y = 1 then
      Inc(Bounds.B.Y, P.Y);

    // Self.SetBounds(Bounds);
  end;
  if not RTemp.B.Equals(R.B) then
  begin
    Bounds.B.X := P.X + R.B.X;
    Bounds.B.Y := P.Y + R.B.Y;
    // Self.SetBounds(RBTemp);
  end;
end;

function TView.GetColor(Color: Word): Word;
var
  SaveOwnerView: PView; // OwnerView
  ColorPair: Word;
begin
  SaveOwnerView := Views.OwnerView;
  Views.OwnerView := Self;
  try
    ColorPair := Color;
    ColorPair := asmMapCPair(ColorPair);
    // MapCPair(ColorPair); // Llama a MapCPair para obtener par de colores
    Result := ColorPair;
  finally
    Views.OwnerView := SaveOwnerView;
  end;
end;

procedure TView.GetCommands(var Commands: TCommandSet);
var
  Size : Integer;
begin
  Size := SizeOf(TCommandSet);
  Move(CurCommandSet[0], Commands[0], Size);
end;

procedure TView.GetData(var Rec);
begin
  // Base stub: No realiza transferencias
end;

procedure TView.GetEvent(var Event: TEvent);
begin
  if Owner <> nil then
    Owner.GetEvent(Event);
end;

procedure TView.GetExtent(var Extent: TRect);
begin
  // Sustituye limpiamente la carga física de MOVSW de los registros de Size
  Extent.Assign(0, 0, Size.X, Size.Y);
end;

procedure TView.GetOldExtent(var Extent: TRect);
begin
  Extent.Assign(0, 0, OldBounds.B.X - OldBounds.A.X, OldBounds.B.Y - OldBounds.A.Y);
end;

procedure TView.GetOldBounds(var Bounds: TRect);
begin
  Bounds.Copy(Self.OldBounds);
end;

function TView.RePositionViewOnOwner : TRect;
var
  RNew, ROld: TRect;
  pReSize : TPoint;
begin
  if Owner <> nil then
  begin
    Result.Assign(0, 0, 0, 0);
    TView(Owner).GetExtent(RNew);
    TView(Owner).GetOldExtent(ROld);

    pResize.X := RNew.B.X - ROld.B.X;
    pResize.Y := RNew.B.Y - ROld.B.Y;

    if Self.Origin.X <> 0 then
      Result.A.X := Self.Origin.X + pResize.X;

    if Self.Origin.Y <> 0 then
      Result.A.Y := Self.Origin.Y + pResize.Y;

    Result.B.X := Result.A.X + Self.Size.X;
    Result.B.Y := Result.A.Y + Self.Size.Y;
  end
  else
    Result.Assign(Origin.X, Origin.Y, Origin.X+Size.X, Origin.Y+Size.Y);
end;

function TView.GetHelpCtx: Word;
begin
  if State and sfDragging <> 0 then
    Result := hcDragging
  else
    Result := HelpCtx;
end;

function TView.GetPalette: PPalette;
begin
  Result := nil;
end;

procedure TView.GetPeerViewPtr(var S: TStream; var P);
var
  Index: Word;
begin
  S.Read(Index, SizeOf(Word));
  if (Index = 0) or (OwnerGroup = nil) then
    Pointer(P) := nil
  else
  begin
    //Pointer(P) := OwnerGroup.At(Index);
    Pointer(P) := FixupList[Index];
    FixupList[Index] := @P;
  end;
end;

function TView.GetState(AState: Word): Boolean;
begin
  Result := (State and AState = AState);
end;

procedure TView.GrowTo(X, Y: Integer);
var
  R: TRect;
begin
  R.Assign(Origin.X, Origin.Y, Origin.X + X, Origin.Y + Y);
  Locate(R);
end;

procedure TView.HandleEvent(var Event: TEvent);
begin
  if Event.What = evMouseDown then
  begin
    if ((State and (sfSelected or sfDisabled)) = 0) and
      ((Options and ofSelectable) <> 0) then
    begin
      if not Focus or ((Options and ofFirstClick) = 0) then
        ClearEvent(Event);
    end;
  end
  else if Event.What = evBroadcast then
  begin
    case Event.Command of
      vmShadowRepaint:
        begin
          RestoreCount := 0;
          IsRestoring := True;
          ClearEvent(Event);
        end;
      vmWinClpBrd:
        begin
          SElf.UpdateClipboardWin;
        end;
    end;
  end;
end;

procedure TView.Hide;
begin
  if State and sfVisible <> 0 then
    SetState(sfVisible, False); // ok
end;

procedure TView.HideCursor;
begin
  SetState(sfCursorVis, False); // ok
end;

procedure TView.KeyEvent(var Event: TEvent);
begin
  repeat
    GetEvent(Event)
  until Event.What = evKeyDown;
end;

procedure TView.Locate(var Bounds: TRect);
var
  R: TRect;
  MinLen, MaxLen: TPoint;

  function Range(Val, MinVal, MaxVal: Integer): Integer;
  begin
    if Val < MinVal then
      Result := MinVal
    else if Val > MaxVal then
      Result := MaxVal
    else
      Result := Val;
  end;

begin
  SizeLimits(MinLen, MaxLen);
  Bounds.B.X := Bounds.A.X + Range(Bounds.B.X - Bounds.A.X, MinLen.X, MaxLen.X);
  Bounds.B.Y := Bounds.A.Y + Range(Bounds.B.Y - Bounds.A.Y, MinLen.Y, MaxLen.Y);

  GetBounds(R);
  if not Bounds.Equals(R) then
  begin
    ChangeBounds(Bounds);
    if (Owner <> nil) and ((State and sfVisible) <> 0) then
    begin
      if (State and sfShadow) <> 0 then
      begin
        R.Union(Bounds);
        Inc(R.B.X, ShadowSize.X);
        Inc(R.B.Y, ShadowSize.Y);
      end;
      DrawUnderRect(R, nil);
    end;
  end;
end;

procedure TView.MakeFirst;
begin
  if Owner <> nil then
    PutInFrontOf(Owner.First);
end;

procedure TView.MakeGlobal(Source: TPoint; var Dest: TPoint);
var
  CurrentView: TView;
begin
  Dest.X := Source.X;
  Dest.Y := Source.Y;

  // Ascendemos por la jerarquía acumulando los desplazamientos de los Owners
  CurrentView := Self;
  while CurrentView <> nil do
  begin
    Inc(Dest.X, CurrentView.Origin.X);
    Inc(Dest.Y, CurrentView.Origin.Y);
    if CurrentView.Owner <> nil then
      CurrentView := TView(CurrentView.Owner)
    else
      CurrentView := nil;
  end;
end;

procedure TView.MakeGlobalRect(Source: TRect; var Dest: TRect);
begin
  MakeGlobal(Source.A, Dest.A);
  MakeGlobal(Source.B, Dest.B);
end;

procedure TView.MakeLocal(Source: TPoint; var Dest: TPoint);
var
  CurrentView: TView;
begin
  Dest.X := Source.X;
  Dest.Y := Source.Y;

  // Ascendemos por la jerarquía restando los desplazamientos de los Owners
  CurrentView := Self;
  while CurrentView <> nil do
  begin
    Dec(Dest.X, CurrentView.Origin.X);
    Dec(Dest.Y, CurrentView.Origin.Y);

    if CurrentView.Owner <> nil then
      CurrentView := TView(CurrentView.Owner)
    else
      CurrentView := nil;
  end;
end;

function TView.MouseEvent(var Event: TEvent; Mask: Word): Boolean;
var
  Ret : Boolean;
begin
  repeat
    GetEvent(Event);
    Ret := (Event.What and (Mask or evMouseUp) <> 0);
  until Ret;
  Result := (Event.What <> evMouseUp);
end;

function TView.MouseInView(Mouse: TPoint): Boolean;
var
  Extent: TRect;
begin
  // Traduce las coordenadas globales del mouse a las coordenadas relativas locales de esta vista
  MakeLocal(Mouse, Mouse);
  GetExtent(Extent);
  Result := Extent.Contains(Mouse);
end;

procedure TView.MouseEnter;
begin
  // Para usar por herederos
end;

procedure TView.MouseLeave;
begin
  // Para usar por herederos
end;

procedure TView.MoveTo(X, Y: Integer);
var
  R: TRect;
begin
  R.Assign(X, Y, X + Size.X, Y + Size.Y);
  Locate(R);
end;

function TView.NextView: PView;
begin
  // Si somos la última vista del grupo contenedor, no hay siguiente
  if (Owner <> nil) and (Self = Owner.Last) then
    Result := nil
  else
    Result := Next;
end;

procedure TView.NormalCursor;
begin
  SetState(sfCursorIns, False); // ok
end;

function TView.Prev: PView;
var
  CurrentView: PView;
begin
  Result := nil;
  if (Owner = nil) then Exit;
  if (Owner.Last = nil) then Exit;

  // Buscamos en la lista circular cuál vista apunta a 'Self' a través de su campo 'Next'
  CurrentView := Owner.Last;
  repeat
    if CurrentView.Next = Self then
    begin
      Result := CurrentView;
      Exit;
    end;
    if CurrentView.Next <> nil then
      CurrentView := CurrentView.Next
    else
      CurrentView := nil;
  until (CurrentView = nil) or (CurrentView = Owner.Last);
end;

function TView.PrevView: PView;
begin
  // Si somos la primera vista del grupo contenedor, no hay previa
  if (Owner <> nil) and (Self = Owner.First) then
    Result := nil
  else
    Result := Prev;
end;

procedure TView.PutEvent(var Event: TEvent);
begin
  if Owner <> nil then
    Owner.PutEvent(Event);
end;

procedure TView.PutInFrontOf(Target: PView);
var
  P, LastView: PView;

  procedure MoveView;
  begin
    Owner.RemoveView(Self);
    Owner.InsertView(Self, Target);
  end;

begin
  if (Owner <> nil) and (Target <> Self) and (Target <> NextView) and
    ((Target = nil) or (Target.Owner = Owner)) then
  begin
    if (State and sfVisible) = 0 then
      MoveView
    else
    begin
      LastView := NextView;
      if LastView <> nil then
      begin
        P := Target;
        while (P <> nil) and (P <> LastView) do
          P := P.NextView;
        if P = nil then
          LastView := Target;
      end;

      State := State and not sfVisible;
      if LastView = Target then
        DrawHide(LastView);

      MoveView;
      State := State or sfVisible;

      if LastView <> Target then
        DrawShow(LastView);

      if Owner <> nil then
      begin
        if (Options and ofSelectable) <> 0 then
        begin
          Owner.ResetCurrent;
          Owner.ResetCursor;
        end;
      end
      else
      begin
        Owner := nil;
      end;
    end;
  end;
end;

procedure TView.PutPeerViewPtr(var S: TStream; P: PView);
var
  Index: Word;
begin
  if (P = nil) or (OwnerGroup = nil) then
    Index := 0
  else
    Index := OwnerGroup.IndexOf(P);
  S.Write(Index, SizeOf(Word));
end;

procedure TView.Select;
begin
  if (Options and ofSelectable) <> 0 then
  begin
    if (Options and ofTopSelect) <> 0 then
      MakeFirst
    else if Owner <> nil then
      Owner.SetCurrent(Self, NormalSelect);
  end;
end;

procedure TView.SetBounds(var Bounds: TRect);
var
  ASize: TPoint;
begin
  Self.GetBounds(OldBounds);    //guarda último Bounds antes de cambiar
  ASize := Size;
  Origin.X := Bounds.A.X;
  Origin.Y := Bounds.A.Y;
  Size.X := Bounds.B.X - Bounds.A.X;
  Size.Y := Bounds.B.Y - Bounds.A.Y;

  if (ASize.X <> Size.X) or (ASize.Y <> Size.Y) then
  begin
    if Self is PWindow then
      ASize := Size;          // debug only
  end;
end;

procedure TView.SetCmdState(Commands: TCommands; Enable: Boolean);
begin
  if Enable then
    EnableCommands(Commands)
  else
    DisableCommands(Commands);
end;

procedure TView.SetCommands(Commands: TCommandSet);
var
  Size : Integer;
begin
  Size := SizeOf(TCommandSet);
  Move(Commands[0], CurCommandSet[0], Size);
end;

procedure TView.SetCursor(X, Y: Integer);
begin
  Cursor.X := X;
  Cursor.Y := Y;
  DrawCursor;
end;

procedure TView.SetData(var Rec);
begin
  { Base stub: No realiza transferencias }
end;

procedure TView.SetState(AState: Word; Enable: Boolean); // ok
var
  Command: Word;
begin
  if Enable then
    State := State or AState
  else
    State := State and not AState;

  if Owner <> nil then
  begin
    case AState of
      sfVisible:
        begin
          if (Owner.State and sfExposed) <> 0 then
            SetState(sfExposed, Enable); // ok
          if Enable then
            DrawShow(nil)
          else
            DrawHide(nil);
          if (Options and ofSelectable) <> 0 then
            Owner.ResetCurrent;
        end;
      sfCursorVis, sfCursorIns:
        DrawCursor;
      sfShadow:
        begin
          DrawUnderView(True, nil);
        end;
      sfFocused:
        begin
          ResetCursor;
          if Enable then
            Command := cmReceivedFocus
          else
            Command := cmReleasedFocus;
          // Despacho del mensaje de foco de forma global en la jerarquía del contenedor
          Message(PView(Owner), evBroadcast, Command, Self);
        end;
    end;
  end;
end;

procedure TView.Show;
begin
  if State and sfVisible = 0 then
    SetState(sfVisible, True); // ok
end;

procedure TView.ShowCursor;
begin
  SetState(sfCursorVis, True); // ok
end;

procedure TView.SizeLimits(var Min, Max: TPoint);
begin
  Min.X := 0;
  Min.Y := 0;
  if Owner <> nil then
    Max := Owner.Size
  else
  begin
    Max.X := $7FFF;
    Max.Y := $7FFF;
  end;
end;

procedure TView.Store(var S: TStream);
var
  SaveState: Word;
  pTemp: TPoint16;
begin
  SaveState := State;
  // Enmascaramos estados transitorios de ejecución antes de persistir en disco
  State := State and not(sfActive or sfSelected or sfFocused or sfExposed);

  if not Objects.isWin16 then
  begin
    S.Write(Origin, SizeOf(TPoint));
    S.Write(Size, SizeOf(TPoint));
    S.Write(Cursor, SizeOf(TPoint));
  end
  else
  begin
    pTemp.Assign(Origin.X, Origin.Y);
    S.Write(pTemp, SizeOf(TPoint16));
    pTemp.Assign(Size.X, Size.Y);
    S.Write(pTemp, SizeOf(TPoint16));
    pTemp.Assign(Cursor.X, Cursor.Y);
    S.Write(pTemp, SizeOf(TPoint16));
  end;
  S.Write(GrowMode, SizeOf(Byte));
  S.Write(DragMode, SizeOf(Byte));
  S.Write(HelpCtx, SizeOf(Word));
  S.Write(FState, SizeOf(Word));
  S.Write(Options, SizeOf(Word));
  S.Write(EventMask, SizeOf(Word));

  State := SaveState;
end;

function TView.TopView: PView;
var
  P: PView;
begin
  if TheTopView = nil then
  begin
    P := Self;
    while (P <> nil) and ((P.State and sfModal) = 0) do
      P := P.Owner;
    Result := P;
  end
  else
    Result := TheTopView;
end;

function TView.Valid(Command: Word): Boolean;
begin
  Result := True;
end;

procedure TView.ReadBuf(X, Y: Integer; LineLenChars: Integer;
  var LenRead: Integer; var Buf);
begin
  ReadCharsView(X, Y, LineLenChars, LenRead, Buf, Self);
end;

procedure TView.WriteBuf(X, Y, W, H: Integer; var Buf);
begin
  WriteView(X, Y, W, H, Buf, Self);
end;

procedure TView.WriteChar(X, Y: Integer; C: AnsiChar; Color: Byte;
  Count: Integer);
var
  BufferLine: TDrawBuffer;
  I: Integer;
begin
  if (Count <= 0) or (Y < 0) or (Y >= Size.Y) then
    Exit;

  // Si el conteo supera el ancho máximo de la vista, lo recortamos por seguridad
  if Count > MaxViewWidth then
    Count := MaxViewWidth;

  // Mapeamos el color clásico a través del motor que ya estabilizamos
  Color := MapColor(Color);

  // Rellenamos el búfer entrelazando el carácter con el atributo empaquetado (Word)
  for I := 0 to Count - 1 do
    BufferLine[I] := (Color shl 8) or Byte(C);

  // Volcamos la línea simulada hacia el sistema de buffers del Owner
  WriteView(X, Y, Count, 1, BufferLine, Self);
end;

procedure TView.WriteLine(X, Y, W, H: Integer; var Buf);
begin
  WriteView(X, Y, W, H, Buf, Self);
end;

procedure TView.WriteStr(X, Y: Integer; Str: ShortString; Color: Byte);
var
  BufferLine: TDrawBuffer;
  I, Len: Integer;
begin
  Len := Length(Str);
  if (Len <= 0) or (Y < 0) or (Y >= Size.Y) then
    Exit;

  if Len > MaxViewWidth then
    Len := MaxViewWidth;

  Color := MapColor(Color);

  // Convertimos la cadena de texto ShortString en un búfer compatible de Words de pantalla
  for I := 0 to Len - 1 do
    BufferLine[I] := (Color shl 8) or Byte(Str[I + 1]);
  // Indexado base 1 de ShortString

  WriteView(X, Y, Len, 1, BufferLine, Self);
end;

procedure TView.DrawShadow;
var
  BRect: TRect;
  R: TRect;
  ColorShadow: Word;
  B: TDrawBuffer;
  bufShadow: TDrawBuffer;
  X, Y: Integer;
  YShadow: Integer;
  XShadow: Integer;
  SizeYShadow, SizeXShadow: Integer;
  YGlbMax, YB, XB: Integer;
  Len: Integer;
begin
  if not CanReSizeView then
    Exit;

  YShadow := 0;
  XShadow := 0;
  SizeXShadow := 0;
  SizeYShadow := 0;
  Self.GetBounds(BRect);

  if BRect.B.X + ShadowSize.X <= Drivers.ScreenWidth then
    XShadow := BRect.B.X + ShadowSize.X
  else if ((BRect.B.X + ShadowSize.X - 1) <= Drivers.ScreenWidth) and
    (ShadowSize.X > 0) then
    XShadow := BRect.B.X + ShadowSize.X - 1;

  if BRect.B.Y + ShadowSize.Y < Drivers.ScreenHeight - 1 then
    YShadow := BRect.B.Y + ShadowSize.Y;

  if (XShadow = 0) and (YShadow = 0) then // sale, hayb espacio para shadow.
    Exit;

  if XShadow - BRect.B.X > 0 then
    SizeXShadow := XShadow - BRect.B.X;
  if YShadow - BRect.B.Y > 0 then
    SizeYShadow := YShadow - BRect.B.Y;

  ColorShadow := ShadowAttr;
  // El color de Shadow es por defecto no se obtiene del mapcolor
  FillChar(B, SizeOf(TDrawBuffer), 0);

  if YShadow > 0 then
    YGlbMax := YShadow - SizeYShadow - 1
  else
    YGlbMax := Drivers.ScreenHeight - 3;
  // 0..DRIVERS.ScreenHeight-1-1(Menu)-1(StatusLine)

  YB := 0;
  R := getClientRectFromBounds;

  if SizeXShadow > 0 then
  begin
    for Y := BRect.A.Y to YGlbMax do
    begin
      FillChar(bufShadow, SizeOf(bufShadow), $FF);
      // solo para efectos de depuración

      Self.ReadBuf(R.B.X, YB, SizeXShadow, Len, bufShadow[0]);
      if Len > 0 then
      begin
        for X := 0 to Len - 1 do
        begin
          if Y = BRect.A.Y then
          begin
            MoveChar(B[X], AnsiChar(WordRec(bufShadow[X]).Lo),
              WordRec(bufShadow[X]).Hi, 1)
          end
          else
          begin
            MoveChar(B[X], AnsiChar(WordRec(bufShadow[X]).Lo),
              WordRec(ColorShadow).Lo, 1);
          end;
        end;
        Self.WriteBuf(R.B.X, YB, Len, 1, B[0]);
      end;
      Inc(YB);
    end;
  end
  else
  begin
    YB := YGlbMax - BRect.A.Y + 1;
  end;

  if SizeYShadow > 0 then
  begin
    if R.A.X > ShadowSize.X then
      XB := R.A.X
    else
      XB := ShadowSize.X;

    Self.ReadBuf(XB, YB, R.B.X - (XB - ShadowSize.X), Len, bufShadow[0]);
    if Len > 0 then
    begin
      for X := 0 to Len - 1 do
      begin
        MoveChar(B[X], AnsiChar(WordRec(bufShadow[X]).Lo),
          WordRec(ColorShadow).Lo, 1);
      end;
      Self.WriteBuf(XB, YB, Len, 1, B[0]);
    end;
  end;
end;

function TView.CanReSizeView: Boolean;
begin
  Result := not Drivers.IsConsoleResizing;
end;

procedure TView.RepaintShadow;
var
  CanDrawShadow: Boolean;
begin
  if (not IsRestoring) and ((Self.State and sfShadow) <> 0) and
    ((Self.State and sfVisible) <> 0) then
  begin
    CanDrawShadow := (Self.State and sfDragging) = 0;
    if (TheTopView <> nil) and (TheTopView <> Self) then
    begin
      CanDrawShadow := ((TheTopView.State and sfDragging) = 0);
    end;
    if CanDrawShadow then
    begin
      CanDrawShadow := ((Self.State and sfActive) <> 0) or
        ((Self.State and sfSelected) <> 0);
    end;

    if CanDrawShadow then
      Self.DrawShadow;
  end;
end;

/// /////////////////////////////////////////////////////
/// ////////////////////   PRIVATE   ////////////////////
/// /////////////////////////////////////////////////////

procedure TView.DrawCursor;
begin
  if (State and sfFocused <> 0) then
    ResetCursor;
end;

procedure TView.setStateView(Value: Word); // debug propósito
begin
  if Self is PWindow then
  begin
    if (Self.FState and sfActive) = 0 then
    begin
      Self.FState := Value;
    end;
  end;
  Self.FState := Value;
  if Self is PWindow then
  begin
    if (Self.FState and sfActive) <> 0 then
    begin
      Self.FState := Value;
    end;
  end;
end;

procedure TView.setOwnerGroup(Value: PGroup);
begin
  Self.FOwner := Value;
end;

function TView.getClientRectFromBounds: TRect;
var
  Bnds: TRect;
begin
  Self.GetBounds(Bnds);
  Result.Assign(0, 0, Bnds.B.X - Bnds.A.X, Bnds.B.Y - Bnds.A.Y);
end;

procedure TView.DrawHide(LastView: PView);
begin
  DrawCursor;
  DrawUnderView(State and sfShadow <> 0, LastView);
end;

procedure TView.DrawShow(LastView: PView);
begin
  DrawView;
  if State and sfShadow <> 0 then
    DrawUnderView(True, LastView);
end;

procedure TView.DrawUnderRect(var R: TRect; LastView: PView);
var
  vNext: PView;
begin
  if Owner <> nil then
  begin
    Owner.Clip.Intersect(R);
    vNext := NextView;
    Owner.DrawSubViews(vNext, LastView);
    Owner.GetExtent(Owner.Clip);
  end;
end;

procedure TView.DrawUnderView(DoShadow: Boolean; LastView: PView);
var
  R: TRect;
begin
  GetBounds(R);
  if DoShadow then
  begin
    Inc(R.B.X, ShadowSize.X);
    Inc(R.B.Y, ShadowSize.Y);
  end;
  DrawUnderRect(R, LastView);
end;

procedure TView.ResetCursor;
begin
  { El Turbo Vision clásico controlaba el cursor mediante la interrupción INT 10h (Línea 51 del PDF) }
  { En nuestra consola Windows de 32/64 bits, redirigimos el cursor de texto usando la API }
  if (State and (sfVisible or sfCursorVis or sfFocused))
    = (sfVisible or sfCursorVis or sfFocused) then
  begin
    if (Cursor.X >= 0) and (Cursor.X < Size.X) and (Cursor.Y >= 0) and
      (Cursor.Y < Size.Y) then
    begin
      { Posiciona físicamente el cursor mediante la API mapeada desde Drivers }
      Drivers.SetVideoMode((Cursor.Y + Origin.Y) shl 8 or
        (Cursor.X + Origin.X));
    end;
  end;
end;

{ ******** STUBS DE COMPATIBILIDAD PARA TGROUP ******** }

constructor TGroup.Init(var Bounds: TRect);
begin
  inherited Init(Bounds);
  Options := Options or (ofSelectable + ofBuffered);
  GetExtent(Clip);
  EventMask := $FFFF;
end;


constructor TGroup.Load(var S: TStream);
var
  OwnerSave: PGroup;
  FixupSave: PFixupList;
  I, ACount: Integer;
  wCount : Word;
  V: PView;
  P, Q: ^Pointer;
begin
  inherited Load(S);
  GetExtent(Clip);
  OwnerSave := OwnerGroup;
  OwnerGroup := Self;
  FixupSave := @FixupList;

  S.Read(wCount, SizeOf(Word));
  ACount := wCount;
  FillChar(FixupList[1], SizeOf(Pointer)*ACount, 0);

  for I := 1 to ACount do
  begin
    V := PView(S.Get);
    if V <> nil then
      InsertView(V, First); //SE REQUIERE ASEGURAR EL Z-ORDER //InsertView(V, nil);
  end;
  //V := Last;
  //for I := 1 to ACount do
  //begin
    //V := V.Next;
    //P := FixupList[I];
    //while P <> nil do       ******algoritmo original  16 bits
    //begin
      //Q := P;
      //P := P^;
      //Q^ := V;
    //end;
  //end;

  for I:=1 to ACount do
  begin
    P := FixupList[I];
    if P <> nil then
    begin
      V := Self.At(I);
      while P <> nil do
      begin
        Q := P;
        P := P^;
        Q^ := V;
      end;
    end;
  end;

  OwnerGroup := OwnerSave;
  FixupList := FixupSave^;

  GetSubViewPtr(S, V);
  SetCurrent(V, NormalSelect);
  if OwnerGroup = nil then
    Awaken;
end;

destructor TGroup.Done;
var
  P, T: PView;
begin
  Hide;
  P := Last;
  if P <> nil then
  begin
    repeat
      P.Hide;
      P := P.Prev;
    until (P = Last) or (P = nil);
    repeat
      T := P.Prev;
      P.Done;
      P := T;
    until Last = nil;
  end;
  FreeBuffer;
  inherited Done;
end;

// proc far put data stream
procedure DoPut(P: PView; DataTest: Pointer);
begin
  PStream(DataTest^).Put(P);
end;

procedure TGroup.Store(var S: TStream);
var
  Count: Integer;
  OwnerSave: PGroup;
begin
  inherited Store(S);
  OwnerSave := OwnerGroup;
  OwnerGroup := Self;
  Count := IndexOf(Last);
  S.Write(Count, SizeOf(Word));
  ForEach(@DoPut, @S);
  PutSubViewPtr(S, Current);
  OwnerGroup := OwnerSave;
end;

procedure DoAwaken(P: PView; DataTest: Pointer);
begin
  P.Awaken;
end;

procedure TGroup.Awaken;
begin
  ForEach(@DoAwaken, nil);
end;

procedure DoCalcChange(P: PView; DataTest: Pointer);
var
  R: TRect;
  DTemp: TPoint;
begin
  DTemp := TPoint(DataTest^);
  P.CalcBounds(R, DTemp);
  if P is PGroup then
  begin
    P.ChangeBounds(R);
  end
  else
  begin
    if P.CanReSizeView then
      P.ChangeBounds(R);
    // P.SetBounds(R);
  end;
end;

// ojo que esto no se había hecho un override del método
procedure TGroup.ChangeBounds(var Bounds: TRect);
var
  D: TPoint;
begin
  D.X := Bounds.B.X - Bounds.A.X - Size.X;
  D.Y := Bounds.B.Y - Bounds.A.Y - Size.Y;
  if (D.X = 0) and (D.Y = 0) then
  begin
    SetBounds(Bounds);
    DrawView;
  end
  else
  begin
    FreeBuffer;
    SetBounds(Bounds);
    GetExtent(Clip);
    GetBuffer;
    Lock;
    ForEach(@DoCalcChange, @D);
    Unlock;
  end;
end;

procedure AddSubviewDataSize(P: PView; DataTest: Pointer);
var
  pW: PDWORD;
begin
  pW := PDWORD(DataTest);
  Inc(pW^, P.DataSize);
end;

function TGroup.DataSize: DWord;
var
  T: DWord;
begin
  T := 0;
  ForEach(@AddSubviewDataSize, @T);
  Result := T;
end;

procedure TGroup.Delete(P: PView);
var
  SaveState: Word;
begin
  // Remueve físicamente la vista de la lista enlazada del contenedor
  if P <> nil then
  begin
    SaveState := P.State;
    P.Hide;
    RemoveView(P);
    P.Owner := nil;
    P.Next := nil;
    if SaveState and sfVisible <> 0 then
      P.Show;
  end;
end;

procedure TGroup.Draw;
begin
  if (Buffer = nil) and ((Options and ofBuffered) <> 0) then
    GetBuffer;
  DrawSubViews(Last, nil);
end;

procedure TGroup.EndModal(Command: Word);
begin
  // Si el grupo está operando bajo un estado modal, rompe su bucle asignando el comando
  if (State and sfModal) <> 0 then
    EndState := Command
  else
    inherited EndModal(Command);
end;

procedure TGroup.EventError(var Event: TEvent);
begin
  // Si un comando crítico o una transmisión de sistema no fue procesada por ningún hijo,
  // lo mutamos a evNothing para limpiar la cola y liberar al despachador de TGroup.Execute
  if Event.What <> evNothing then
  begin
    Event.What := evNothing;
    Event.InfoPtr := Self;
  end;
end;

function TGroup.ExecView(P: PView): Word;
var
  SaveOptions: Word;
  SaveOwner: PGroup;
  SaveTopView: PView;
  SaveCurrent: PView;
  SaveCommands: TCommandSet;
begin
  if P <> nil then
  begin
    // Preservamos el estado original con la misma rigurosidad de Borland }
    SaveOptions := P.Options;
    SaveOwner := P.Owner;
    SaveTopView := TheTopView;
    SaveCurrent := Current;
    GetCommands(SaveCommands);

    TheTopView := P;
    P.Options := P.Options and not ofSelectable;
    P.SetState(sfModal, True); // ok

    { Mapeo correcto de estados de selección }
    SetCurrent(P, EnterSelect);

    if SaveOwner = nil then
      Insert(P);

    Result := P.Execute;

    if SaveOwner = nil then
      Delete(P);

    SetCurrent(SaveCurrent, LeaveSelect);
    P.SetState(sfModal, False); // ok
    P.Options := SaveOptions;
    TheTopView := SaveTopView;
    SetCommands(SaveCommands);
  end
  else
    Result := cmCancel;
end;

function TGroup.Execute: Word;
var
  E: TEvent;
begin
  repeat
    EndState := 0;
    repeat
      GetEvent(E);
      HandleEvent(E);
      if E.What <> evNothing then
        EventError(E);
    until EndState <> 0;
  until Valid(EndState);
  Result := EndState;
  Message(Self, evBroadcast, vmShadowRepaint, nil);
end;

function TGroup.First: PView;
begin
  // En la lista circular de TV, el primer elemento insertado
  // s siempre el apuntado por el Next del último elemento
  if Last = nil then
    Result := nil
  else
    Result := Last.Next;
end;

procedure TGroup.ForEach(AProcFarAddr: Pointer; DataTest: Pointer);
var
  Cur, NextView: PView;
  ProcFar: TProcFarTestView;
begin
  if (Last = nil) or (AProcFarAddr = nil) then
    Exit;

  ProcFar := TProcFarTestView(AProcFarAddr);

  Cur := Last;
  repeat
    if Cur <> nil then
    begin
      NextView := Cur.Next;
      ProcFar(Cur, DataTest);
      Cur := NextView;
    end;
  until (Cur = nil) or (Last = nil) or (Cur = Last);
end;

function TGroup.FirstThat(AFuncFarAddr: Pointer; DataTest: Pointer): PView;
var
  Cur, PrevView: PView;
  FuncFar: TFuncFarTest;
begin
  Result := nil;
  if (Last = nil) or (AFuncFarAddr = nil) then
    Exit;

  FuncFar := TFuncFarTest(AFuncFarAddr);
  Cur := Last.Next;

  if Cur = nil then
    Exit;

  repeat
    PrevView := Cur.Next;

    if FuncFar(Cur, DataTest) then
    begin
      Result := Cur;
      Exit;
    end;
    Cur := PrevView;
  until (Cur = nil) or (Last = nil) or (Cur = Last.Next);
end;

procedure TGroup.GetData(var Rec);
type
  Bytes = array [0 .. 65534] of Byte;
var
  I: Word;
  V: PView;
begin
  I := 0;
  if Last <> nil then
  begin
    V := Last;
    repeat
      V.GetData(Bytes(Rec)[I]);
      Inc(I, V.DataSize);
      V := V.Prev;
    until V = Last;
  end;
end;

function TGroup.GetHelpCtx: Word;
var
  H: Word;
begin
  H := hcNoContext;
  if Current <> nil then
    H := Current.GetHelpCtx;
  if H = hcNoContext then
    H := inherited GetHelpCtx;
  Result := H;
end;

procedure TGroup.GetSubViewPtr(var S: TStream; var P);
var
  Index: Word;
  PR   : PView;
begin
  S.Read(Index, SizeOf(Word));
  PR := Self;
  if (PR <> nil) and (Index > 0) then
    Pointer(P) := At(Index)
  else
    Pointer(P) := nil;
end;

procedure DoHandleEvent(P: PView; DataTest: Pointer);
var
  ADatafar: THandleDatafar;
begin
  ADatafar := THandleDatafar(DataTest^);
  if (P = nil) or ((P.State and sfDisabled <> 0) and (ADatafar.REvent^.What and
    (PositionalEvents or FocusedEvents) <> 0)) then
  begin
    Exit;
  end;
  case ADatafar.RPhase of
    phPreProcess:
      begin
        if P.Options and ofPreProcess = 0 then
          Exit;
      end;
    phPostProcess:
      begin
        if P.Options and ofPostProcess = 0 then
          Exit;
      end;
  end;
  if ADatafar.REvent^.What and P.EventMask <> 0 then
  begin
    P.HandleEvent(ADatafar.REvent^);
  end;
end;

function ContainsMouse(P: PView; DataTest: Pointer): Boolean;
var
  AEvent: PEvent;
begin
  AEvent := PEvent(DataTest);
  Result := (P.State and sfVisible <> 0) and P.MouseInView(AEvent^.Where);
  if Result then
  begin
    P.HandleEvent(AEvent^);
    P.MouseEnter;
  end
  else if (P <> nil) and (P.FOwner <> nil) then
    P.MouseLeave;
end;

// método original TGroup.HandleEvent de TV
procedure TGroup.HandleEvent(var Event: TEvent);
var
  RDataFar: THandleDatafar;
begin
  inherited HandleEvent(Event);

  RDataFar.REvent := @Event;
  if Event.What and FocusedEvents <> 0 then
  begin
    RDataFar.RPhase := phPreProcess;
    ForEach(@DoHandleEvent, @RDataFar);

    RDataFar.RPhase := phFocused;
    DoHandleEvent(Current, @RDataFar);

    RDataFar.RPhase := phPostProcess;
    ForEach(@DoHandleEvent, @RDataFar);
  end
  else
  begin
    RDataFar.RPhase := phFocused;
    if (Event.What and PositionalEvents <> 0) then
    begin
      DoHandleEvent(FirstThat(@ContainsMouse, RDataFar.REvent), @RDataFar);
      ForEach(@DoHandleEvent, @RDataFar);
    end
    else
      ForEach(@DoHandleEvent, @RDataFar);
  end;
  Phase := RDataFar.RPhase;
end;

procedure TGroup.Insert(P: PView);
begin
  InsertBefore(P, First);
end;

procedure TGroup.InsertBefore(P, Target: PView);
var
  SaveState: Word;
begin
  if (P <> nil) and (P.Owner = nil) and ((Target = nil) or (Target.Owner = Self))
  then
  begin
    if (P.Options and ofCenterX) <> 0 then
      P.Origin.X := (Size.X - P.Size.X) div 2;
    if (P.Options and ofCenterY) <> 0 then
      P.Origin.Y := (Size.Y - P.Size.Y) div 2;
    SaveState := P.State;
    P.Hide;
    InsertView(P, Target);
    if (SaveState and sfVisible) <> 0 then
      P.Show;
    if (State and sfActive) <> 0 then
      P.SetState(sfActive, True); // ok
  end;
end;

procedure TGroup.Lock;
begin
  if (Buffer <> nil) or (LockFlag <> 0) then
    Inc(LockFlag);
end;

procedure TGroup.Unlock;
begin
  if LockFlag <> 0 then
  begin
    Dec(LockFlag);
    if LockFlag = 0 then
      DrawView;
  end;
end;

procedure TGroup.PutSubViewPtr(var S: TStream; P: PView);
var
  Index: Word;
begin
  // Delega la escritura de índices de colecciones al motor de TView
  //PutPeerViewPtr(S, P);
  if P = nil then
    Index := 0
  else
    Index := IndexOf(P);
  S.Write(Index, SizeOf(Word));
end;

procedure TGroup.Redraw;
begin
  // Fuerza un redibujado completo recalculando los límites de visualización
  GetExtent(Clip);
  Draw;
end;

procedure TGroup.SelectNext(Forwards: Boolean);
begin
  FocusNext(Forwards);
end;

procedure TGroup.SetData(var Rec);
type
  Bytes = array [0 .. 65534] of Byte;
var
  I: Word;
  V: PView;
begin
  I := 0;
  if Last <> nil then
  begin
    V := Last;
    repeat
      V.SetData(Bytes(Rec)[I]);
      Inc(I, V.DataSize);
      V := V.Prev;
    until V = Last;
  end;
end;

procedure DoSetState(P: TView; DataTest: Pointer); far;
var
  RData: TDataSetStateFar;
begin
  RData := TDataSetStateFar(DataTest^);
  P.SetState(RData.RState, RData.REnable); // ok
end;

procedure DoExpose(P: TView; DataTest: Pointer); far;
var
  RData: TDataSetStateFar;
begin
  RData := TDataSetStateFar(DataTest^);
  if P.State and sfVisible <> 0 then
    P.SetState(sfExposed, RData.REnable); // ok
end;

procedure TGroup.SetState(AState: Word; Enable: Boolean); // ok
var
  RDataFar: TDataSetStateFar;
begin
  RDataFar.RState := AState;
  RDataFar.REnable := Enable;
  inherited SetState(AState, Enable); // ok
  case AState of
    sfActive, sfDragging:
      begin
        Lock;
        ForEach(@DoSetState, @RDataFar);
        Unlock;
      end;
    sfFocused:
      if Current <> nil then
        Current.SetState(sfFocused, Enable); // ok
    sfExposed:
      begin
        ForEach(@DoExpose, @RDataFar);
        if not Enable then
          FreeBuffer;
      end;
  end;
end;

function TGroup.Valid(Command: Word): Boolean;
var
  P: PView;
begin
  Result := True;
  P := First;
  if P <> nil then
  begin
    repeat
      if not P.Valid(Command) then
      begin
        Result := False;
        Exit;
      end;
      P := P.Next;
    until (P = First);
  end;
end;

function TGroup.Focus: Boolean;
begin
  // El foco en un grupo es exitoso si su herencia base lo acepta y
  // logra propagarse de forma efectiva hacia la sub-vista actual
  Result := inherited Focus;
  if Result and (Current <> nil) and (Owner <> nil) then
    Result := Current.Focus;
end;

procedure TGroup.RepaintShadow;
begin
  inherited RepaintShadow;
end;

/// // private
/// /


function TGroup.At(Index: Integer): PView;
var
  ESDI : TSegOfs;
  CX   : Integer;
  pPrev: PView;
begin
  //Z-ORDER
  ESDI := TSegOfs(Self);                               // LES     DI,Self
  ESDI := TSegOfs(PGroup(ESDI).Last.Next); // FIRST    // LES     DI,ES:[DI].TGroup.Last
  CX := Index;                                         // MOV     CX,Index
  INC(CX);
  //Recorremos la lista de forma inversa
  repeat                                               // @@1:
    pPrev := PVIEW(ESDI).Prev;                         // LES     DI,ES:[DI].TView.Next
    ESDI := TSegOfs(pPrev);
    //ESDI := TSegOfs(PVIEW(ESDI).Next);
    DEC(CX);
  until (CX = 0);                                      // LOOP    @@1
                                                       // MOV     AX,DI
  Result := PVIEW(ESDI);                               // MOV     DX,ES
end;

function TGroup.IndexOf(P: PView): Integer;
var
  ESDI, BXCX : TSegOfs;
  AX   : Integer;
  Etiqueta : Integer;
begin
  Result := 0;
  if P = nil then Exit;
  AX   := Result;
  ESDI := TSegOfs(Self);                                   // LES     DI,Self
  ESDI := TSegOfs(TGroup(ESDI).Last);                      // LES     DI,ES:[DI].TGroup.Last
                                                           // MOV     AX,ES
  if ESDI.Addr = 0 then                                    // OR      AX,DI
  begin
                                                           // JE      @@3
  end
  else begin
    Etiqueta := 1;
    BXCX := ESDI;                                          // MOV     CX,DI
                                                           // MOV     BX,ES
    AX   := 0;                                             // XOR     AX,AX
    repeat
      case Etiqueta of
        1:  //@@1:
          begin
            INC(AX);                                       // INC     AX
            ESDI := TSegOfs(TView(ESDI).Next);             // LES     DI,ES:[DI].TView.Next
            if ESDI.Addr <> TSegOfs(P).Addr then           // MOV     DX,ES
            begin                                          // CMP     DI,P.Word[0]
              Etiqueta := 2;                               // JNE     @@2
            end
            else begin                                     // CMP     DX,P.Word[2]
              Etiqueta := 3;                               // JE      @@3
            end;
          end;
        2:  //@@2:
          begin
            if ESDI.Addr <> BXCX.Addr then                 // CMP     DI,CX
            begin                                          // JNE     @@1
              Etiqueta := 1;                               // CMP     DX,BX
            end                                            // JNE     @@1
            else begin
              AX := 0;                                     // XOR     AX,AX
              Etiqueta := 3;
            end;
          end;
      end;
    until (Etiqueta = 3);
  end;
  Result := AX;
end;

// DrawSubViews Itera desde Prev, no desde Next
procedure TGroup.DrawSubViews(P, Bottom: PView);
var
  Cur: PView;
begin
  Cur := P;
  if Cur = nil then
    Exit;
  repeat
    if (Cur.State and sfVisible <> 0) then
    begin
      if (Cur <> Bottom) then
        Cur.DrawView;
    end;
    Cur := Cur.Prev;
  until (Cur = Last) or (Cur = Bottom);
end;

function Matches(P: PView; DataTest: Pointer): Boolean;
var
  RD: TDatMatchesFar;
begin
  RD := TDatMatchesFar(DataTest^);
  Result := (P.State and RD.RState = RD.RState) and
    (P.Options and RD.ROptions = RD.ROptions);

  // Result := (P.State and AState = AState) and (P.Options and AOptions = AOptions);
end;

function TGroup.FirstMatch(AState: Word; AOptions: Word): PView;
var
  RDatFar: TDatMatchesFar;
begin
  RDatFar.RState := AState;
  RDatFar.ROptions := AOptions;
  Result := FirstThat(@Matches, @RDatFar);
end;

function TGroup.FindNext(Forwards: Boolean): PView;
var
  P: PView;
begin
  Result := nil;
  if Current <> nil then
  begin
    P := Current;
    repeat
      if Forwards then
        P := P.Next
      else
        P := P.Prev;
    until ((P.State and (sfVisible + sfDisabled) = sfVisible) and
      (P.Options and ofSelectable <> 0)) or (P = Current);
    if P <> Current then
      Result := P;
  end;
end;

function TGroup.FocusNext(Forwards: Boolean): Boolean;
var
  P: PView;
begin
  P := FindNext(Forwards);
  Result := True;
  if P <> nil then
    Result := P.Focus;
end;

procedure TGroup.FreeBuffer;
begin
  if (Options and ofBuffered <> 0) and (Buffer <> nil) then
  begin
    Memory.DisposeBuffer(Pointer(Buffer));
    Buffer := nil;
  end;
end;

procedure TGroup.GetBuffer;
begin
  if (Buffer = nil) and ((Options and ofBuffered) <> 0) then
    Memory.NewBuffer(Pointer(Buffer), SizeOf(TVideoBuf));
end;

procedure TGroup.InsertView(P, Target: PView);
begin
  if (P = nil) then Exit;
  if (P = Self) then Exit;

  P.Owner := Self;

  /// Se mantiene la lógica de lista enlasada similar a TV original
  if Target = nil then
  begin
    if Last = nil then
      P.Next := P
    else begin
      P.Next := Last.Next;
      Last.Next := P;
    end;
    Last := P;
  end
  else begin
    Target := Target.Prev;
    P.Next := Target.Next;
    Target.Next := P;
  end;
end;

procedure TGroup.RemoveView(P: PView);
var
  DSSI, ESDI, DXAX, CXBX, BP: TSegOfs;
  Etiqueta: Integer;
begin
  DSSI := TSegOfs(Self);                             // LDS SI,Self
  ESDI := TSegOfs(P);                                // LES DI,P
  DSSI := TSegOfs(PGroup(DSSI).Last);                // LDS SI,DS:[SI].TGroup.Last

                                                     // PUSH BP
                                                     // MOV AX,DS
  if DSSI.Addr = 0 then                              // OR AX,SI
    Exit; // si last es nil exit                     // JE @@7
  DXAX.Addr := DSSI.Addr;                            // MOV AX,SI
                                                     // MOV DX,DS
  BP.Addr := ESDI.Addr;                              // MOV BP,ES

  Etiqueta := 1;
  repeat
    CXBX.Addr := TSegOfs(PView(DSSI).Next).Addr;     // MOV  BX,WORD PTR DS:[SI].TView.Next[0]
    repeat                                           // MOV  CX,WORD PTR DS:[SI].TView.Next[2]
      case Etiqueta of
        1:  // @@1:
          begin
            if CXBX.Addr = BP.Addr then              // CMP CX,BP
              Etiqueta := 5                          // JE  @@5
            else
              Etiqueta := 2; // continua a 2
          end;
        2:  // @@2:
          begin
            if CXBX.Addr = DXAX.Addr then            // CMP CX,DX
              Etiqueta := 4                          // JE @@4
            else
              Etiqueta := 3; // continua a 3
          end;
        3:  // @@3:
          begin
            DSSI.Addr := CXBX.Addr;                  // MOV SI,BX
                                                     // MOV DS,CX
            Etiqueta := 1;                           // JMP @@1
          end;
        4:  // @@4:
          begin
            if CXBX.Addr <> DXAX.Addr then           // CMP BX,AX
              Etiqueta := 3                          // JNE @@3
            else
              Etiqueta := 7;                         // JMP @@7
          end;
        5:  // @@5:
          begin
            if CXBX.Addr <> ESDI.Addr then           // CMP BX,DI   si bx-di<>0 ==> @@2
              Etiqueta := 2                          // JNE @@2
            else begin
                CXBX := TSegOfs(PView(ESDI).Next);   // MOV BX,WORD PTR ES:[DI].TView.Next[0]
                                                     // MOV CX,WORD PTR ES:[DI].TView.Next[2]
                PView(DSSI).Next := PView(CXBX);     // MOV DS:WORD PTR [SI].TView.Next[0],BX
                                                     // MOV DS:WORD PTR [SI].TView.Next[2],CX
                if DXAX.Addr <> BP.Addr then         // CMP DX,BP
                  Etiqueta := 7                      // JNE @@7
                else begin
                  if DXAX.Addr <> ESDI.Addr then     // CMP AX,DI
                    Etiqueta := 7                    // JNE @@7
                  else begin
                    if CXBX.Addr <> BP.Addr then     // CMP CX,BP
                      Etiqueta := 6                  // JNE @@6
                    else begin
                      if CXBX.Addr <> ESDI.Addr then // CMP BX,DI
                        Etiqueta := 6                // JNE @@6
                      else begin
                        DSSI.Addr := 0;              // XOR SI,SI
                                                     // MOV DS,SI
                        Etiqueta := 6;
                      end;
                    end;
                  end;
                end;
            end;
          end;
        6:  // @@6:
          begin                                      // POP BP
                                                     // PUSH BP
            ESDI := TSegOfs(Self);                   // LES DI,Self
            PGroup(ESDI).Last := PView(DSSI);        // MOV WORD PTR ES:[DI].TView.Last[0],SI
                                                     // MOV WORD PTR ES:[DI].TView.Last[2],DS
            Etiqueta := 7;
          end;
        7:  // @@7:
          begin                                      // POP BP
            Exit;                                    // POP DS
          end;
      end;

    until (Etiqueta = 7) or (Etiqueta = 1);
  until (Etiqueta = 7);
end;

procedure TGroup.ResetCurrent;
var
  P: PView;
begin
  P := FirstMatch(sfVisible, ofSelectable);
  SetCurrent(P, NormalSelect);
end;

procedure TGroup.ResetCursor;
begin
  inherited ResetCursor;
end;

procedure TGroup.SetCurrent(P: PView; Mode: SelectMode);

  procedure SelectView(P: PView; Enable: Boolean);
  begin
    if P <> nil then
      P.SetState(sfSelected, Enable); // ok
  end;

  procedure FocusView(P: PView; Enable: Boolean);
  begin
    if (State and sfFocused <> 0) and (P <> nil) then
      P.SetState(sfFocused, Enable); // ok
  end;

begin
  if Current <> P then
  begin
    Lock;
    FocusView(Current, False);
    if Mode <> EnterSelect then
      SelectView(Current, False);
    if Mode <> LeaveSelect then
      SelectView(P, True);
    FocusView(P, True);
    Current := P;
    Unlock;
  end;
end;

procedure TGroup.GetExtent(var Extent: TRect);
begin
  // El tamaño de un grupo se autodefine por sus dimensiones de Size heredadas
  Extent.Assign(0, 0, Size.X, Size.Y);
end;

/// //
/// // TFRAME
/// //

constructor TFrame.Init(var Bounds: TRect);
begin
  inherited Init(Bounds);
  GrowMode := gfGrowHiX + gfGrowHiY;
  EventMask := EventMask or evBroadcast;
  FrameMode := 0;
end;

destructor TFrame.Done;
begin
  inherited Done;
end;

function TFrame.GetPalette: PPalette;
const
  P: Pointer = @CPackFrame;
begin
  Result := P;
end;

procedure TFrame.SetState(AState: Word; Enable: Boolean); // ok
begin
  inherited SetState(AState, Enable); // ok
  if (AState and (sfActive or sfDragging)) <> 0 then
    DrawView;
end;

procedure TFrame.FrameLine(var FrameBuf: TDrawBuffer; Y, N: Integer; Color: Byte);
const
  InitFrame: array [0 .. 17] of Byte = ($06, $0A, $0C, $05, $00, $05, $03, $0A,
    $09, $16, $1A, $1C, $15, $00, $15, $13, $1A, $19);

  // FrameChars: AnsiString = ' À ³ÚÃ ÙÄÁ¿´ÂÅ È ºÉÇ ¼ÍÏ»¶Ñ ';
  // '   À ³ÚÃ ÙÄÁ¿´ÂÅ   È ºÉÇ ¼ÍÏ»¶Ñ ';
  FrameChars: array [0 .. 31] of AnsiChar = (' ', ' ', ' ', 'À', ' ', '³', 'Ú',
    'Ã', ' ', 'Ù', 'Ä', 'Á', '¿', '´', 'Â', 'Å', ' ', ' ', ' ', 'È', ' ', 'º',
    'É', 'Ç', ' ', '¼', 'Í', 'Ï', '»', '¶', 'Ñ', ' ');
var
  Width, I: Integer;
  FrameMask: array [0 .. MaxViewWidth - 1] of Byte;
  MaskAttr: Byte;
  WR: WordRec;

  ESBX, SSSI, ESDI, AAX, ABX, ACX, ADX, ASI, ADI : TSegOfs;
  AX : Word;
  pIdx1   : PByte;
  DistY: smallInt;
  Etiqueta: Integer;
begin
  ESBX.Addr:= 0;
  AAX.Addr := 0;
  ABX.Addr := 0;
  ACX.Addr := 0;
  ADX.Addr := 0;
  ASI.Addr := 0;
  ADI.Addr := 0;
  SSSI.Addr:= 0;
  ESDI.Addr:= 0;

  Etiqueta := 1;

  Width := Size.X;
  if Width > MaxViewWidth then
    Width := MaxViewWidth;

  // Inicialización básica de la máscara de dibujo emulando el REP STOSB

  ESBX := TSegOfs(Self);                                   // LES BX,Self
  ADX.Addr := TFrame(ESBX).Size.X;                         // MOV DX,ES:[BX].TFrame.Size.X
  ACX.Addr :=ADX.Addr;                                     // MOV CX,DX
  DEC(ACX.Addr);                                           // DEC CX
  DEC(ACX.Addr);                                           // DEC CX
  ASI      := TSegOfs(@InitFrame[0]);                      // MOV SI,OFFSET InitFrame
  ASI.Addr := ASI.Addr + Word(N);                          // ADD SI,N
                                                           // LEA DI,FrameMask
                                                           // PUSH SS
  FrameMask[0] := InitFrame[N];                            // POP ES
  MaskAttr := InitFrame[N + 1];                            // CLD
  for I := 1 to Width - 2 do                               // MOVSB
    FrameMask[I] := MaskAttr;                              // LODSB
  FrameMask[Width - 1] := InitFrame[N + 2];                // REP STOSB
                                                           // MOVSB
  ESBX := TSegOfs(Self);                                   // LES BX,Self
  ESBX := TSegOfs(TView(ESBX).Owner);                      // LES BX,ES:[BX].TFrame.Owner
  ESBX := TSegOfs(TGroup(ESBX).Last);                      // LES BX,ES:[BX].TGroup.Last
  DEC(ADX.Addr);                                           // DEC DX
  repeat
    case Etiqueta of
      1:  // @1:
        begin
          ESBX := TSegOfs(TView(ESBX).Next);               // LES BX,ES:[BX].TView.Next
          if ESBX.Addr <> TSegOfs(Self).Addr then          // CMP BX,WORD PTR Self[0]
            Etiqueta := 2                                  // JNE @2
          else                                             // MOV AX,ES
            Etiqueta := 10;                                // CMP AX,WORD PTR Self[2]
        end;
      2:  // @2:
        begin
          if (TView(ESBX).Options and ofFramed) = 0 then   // TEST ES:[BX].TView.Options,ofFramed
            Etiqueta := 1                                  // JE @1
          else begin
            if (TView(ESBX).State and sfVisible) = 0 then  // TEST ES:[BX].TView.State,sfVisible
              Etiqueta := 1                                // JE @1
            else begin
              AAX.Addr := Y;                               // MOV AX,Y

              DistY := SmallInt(AAX.Addr) -
                       SmallInt(TView(ESBX).Origin.Y);     // SUB AX,ES:[BX].TView.Origin.Y
              if DistY < 0 then
                Etiqueta := 3                              // JL @3
              else if DistY >
                      SmallInt(TView(ESBX).Size.Y) then    // CMP AX,ES:[BX].TView.Size.Y
              begin
                Etiqueta := 1                              // JG @1
              end
              else begin
                if DistY <
                   SmallInt(TView(ESBX).Size.Y) then
                begin
                  AAX.Addr := $0005;                       // MOV AX,0005H si era menor
                  Etiqueta := 4;                           // JL @4
                end
                else begin
                  AAX.Addr := $0A03;                       // MOV AX,0A03H
                  Etiqueta := 4;                           // JMP @4
                end;
              end;
            end;
          end;
        end;
      3:  // @3:
        begin
          DistY:= SmallInt(Y) -
                  SmallInt(TView(ESBX).Origin.Y);
          INC(DistY);    //INC(AAX.Addr);                  // INC AX
          if DistY <> 0 then
            Etiqueta := 1                                 // JNE @1
          else begin
            AAX.Addr := $0A06;                            // MOV AX,0A06H
            Etiqueta := 4;                                // JMP @4
          end;
        end;
      4:  // @4:
        begin
          ASI.Addr := TView(ESBX).Origin.X;                // MOV SI,ES:[BX].TView.Origin.X
          ADI.Addr := TView(ESBX).Size.X;                  // MOV DI,ES:[BX].TView.Size.X
          ADI.Addr := ADI.Addr + ASI.Addr;                 // ADD DI,SI
          if ASI.Addr > 1 then                             // CMP SI,1
            Etiqueta := 5                                  // JG @5
          else begin
            ASI.Addr := 1;                                 // MOV SI,1
            Etiqueta := 5;
          end;
        end;
      5:  // @5:
        begin
          if ADI.Addr < ADX.Addr then                      // CMP  DI,DX
            Etiqueta := 6                                  // JL @6
          else begin
            ADI.Addr := ADX.Addr;                          // MOV DI,DX
            Etiqueta := 6;
          end;
        end;
      6:
        begin
          if ASI.Addr >= ADI.Addr then                     // CMP SI,DI
            Etiqueta := 1                                  // JGE @1
          else begin
            AX := AAX.Addr;
          {
            $IFDEF WIN64
              AX := AAX.ROfs.DataLo; //aux word
            $ELSE
              AX := AAX.RSeg.Data;
            $ENDIF
          }
            FrameMask[ASI.Addr-1] :=
                               FrameMask[ASI.Addr-1] or    // OR BYTE PTR FrameMask[SI-1],AL
                               WordRec(AX).Lo;
            WordRec(AX).Lo := WordRec(AX).Lo XOR           // XOR AL,AH
                              WordRec(AX).Hi;

            FrameMask[ADI.Addr] :=
                               FrameMask[ADI.Addr] or      // OR BYTE PTR FrameMask[DI],AL
                               WordRec(AX).Lo;
            if WordRec(AX).Hi = 0 then                     // OR AH,AH
              Etiqueta := 1
            else begin
              ACX.Addr := ADI.Addr;                        // MOV CX,DI
              ACX.Addr := ACX.Addr - ASI.Addr;             // SUB CX,SI
              Etiqueta := 8;
            end;
          end;
        end;
      8:  //@8:
        begin
          repeat
            FrameMask[ASI.Addr] := FrameMask[ASI.Addr] or  // OR BYTE PTR FrameMask[SI],AH
                                   WordRec(AX).Hi;
            INC(ASI.Addr);                                 // INC SI
            DEC(ACX.Addr);
          until (ACX.Addr = 0);                            // LOOP @8
          Etiqueta := 1;                                   // JMP @1
        end;
      10:
        begin
          INC(ADX.Addr);                                   // INC DX
          WordRec(AX).Hi := Color;                         // MOV AH,Color
          ABX      := TSegOfs(@FrameChars[0]);             // MOV BX,OFFSET FrameChars
          ACX.Addr := ADX.Addr;                            // MOV CX,DX
          SSSI     := TSegOfs(@FrameMask[0]);              // LEA SI,FrameMask
          ESDI     := TSegOfs(@FrameBuf[0]);               // LES DI,FrameBuf
          Etiqueta := 11;
        end;
      11:
        begin
          repeat
            ASI.Addr := ADX.Addr - ACX.Addr; //iterator
            pIdx1 := PByte(SSSI.Addr + ASI.Addr);         //==FrameMask[ASI.Addr]
            if pIdx1^ in [0..31] then
            begin
              WR.Hi := Color;
              WR.Lo := PByte(ABX.Addr + pIdx1^)^;         //==FrameChars[pIdx1^]
              PWord(ESDI.Addr +
                    ASI.Addr*sizeOf(Word))^ := Word(WR);  //==FrameBuf[ASI.Addr]
            end
            else begin
              PWord(ESDI.Addr + ASI.Addr)^ := (Color shl 8) or Byte(' ');
            end;
            DEC(ACX.Addr);
          until (ACX.Addr = 0);                            // LOOP @11
          Etiqueta := 12;
        end;
    end;
  until (ETiqueta = 12);
end;


procedure TFrame.Draw;
var
  CFrame, CTitle: Word;
  F, I, L, Width: Integer;
  B: TDrawBuffer;
  Title: TTitleStr;
  MinLen, MaxLen: TPoint;
begin
  FillChar(B[0], SizeOf(TDrawBuffer), 0);
  if (State and sfDragging) <> 0 then
  begin
    CFrame := $0505;
    CTitle := $0005;
    F := 0;
  end
  else if (State and sfActive) = 0 then
  begin
    CFrame := $0101;
    CTitle := $0002;
    F := 0;
  end
  else
  begin
    CFrame := $0503;
    CTitle := $0004;
    F := 9;
  end;

  CFrame := GetColor(CFrame);
  CTitle := GetColor(CTitle);
  Width := Size.X;

  if (Width <= 0) or (Width > 180) then Exit;


  L := Width - 10;
  Title := ''; // En TWindow se conectará con GetTitle(L)
  if Owner <> nil then
  begin
    if PWindow(Owner).Flags and (wfClose + wfZoom) <> 0 then
      Dec(L, 6);

    FrameLine(B, 0, F, WordRec(CFrame).Lo);

    if (PWindow(Owner).Number <> wnNoNumber) and (PWindow(Owner).Number < 10)
    then
    begin
      Dec(L, 4);
      if PWindow(Owner).Flags and wfZoom <> 0 then
        I := 7
      else
        I := 3;
      WordRec(B[Width - I]).Lo := PWindow(Owner).Number + $30;
    end;

    Title := PWindow(Owner).GetTitle(L);
    //if Title = '' then
      //Title := 'NONAME';
  end;

  // 2. Renderizado con recorte dinámico consumiendo la variable L

  if Title <> '' then
  begin
    { Consumimos L para evitar desbordar los marcos de la ventana }
    if Length(Title) > L then
      Title := Copy(Title, 1, L);

    L := Length(Title);

    if L > Width - 10 then
      L := Width - 10;

    if L < 0 then
      L := 0;

    I := (Width - L) shr 1;
    MoveChar(B[I - 1], ' ', WordRec(CTitle).Lo, 1);
    MoveBuf(B[I], Title[1], WordRec(CTitle).Lo, L);
    MoveChar(B[I + L], ' ', WordRec(CTitle).Lo, 1);
  end;

  if State and sfActive <> 0 then
  begin
    if PWindow(Owner).Flags and wfClose <> 0 then
    begin
      if FrameMode and fmCloseClicked = 0 then
        MoveCStr(B[2], '[~þ~]', CFrame)
      else
        MoveCStr(B[2], '[~'#15'~]', CFrame);
    end;
    if PWindow(Owner).Flags and wfZoom <> 0 then
    begin
      MoveCStr(B[Width - 5], '[~'#24'~]', CFrame);
      Owner.SizeLimits(MinLen, MaxLen);
      if FrameMode and fmZoomClicked <> 0 then
        WordRec(B[Width - 4]).Lo := 15
      else if uint64(Owner.Size) = uint64(MaxLen) then
        WordRec(B[Width - 4]).Lo := 18;
    end;
  end;

  WriteLine(0, 0, Size.X, 1, B);
  for I := 1 to Size.Y - 2 do
  begin
    FrameLine(B, I, F + 3, WordRec(CFrame).Lo);
    WriteLine(0, I, Size.X, 1, B);
  end;

  FrameLine(B, Size.Y - 1, F + 6, WordRec(CFrame).Lo);

  if State and sfActive <> 0 then
    if PWindow(Owner).Flags and wfGrow <> 0 then
      MoveCStr(B[Width - 2], '~ÄÙ~', CFrame);

  WriteLine(0, Size.Y - 1, Size.X, 1, B);
end;

procedure TFrame.HandleEvent(var Event: TEvent);
var
  Mouse: TPoint;
  Width: Integer;

  procedure DragWindow(Mode: Byte);
  var
    Limits: TRect;
    MinLen, MaxLen: TPoint;
  begin
    if Owner <> nil then
    begin
      if Owner.Owner <> nil then
        Owner.Owner.GetExtent(Limits);
      Owner.SizeLimits(MinLen, MaxLen);
      Owner.DragView(Event, Owner.DragMode or Mode, Limits, MinLen, MaxLen);
      ClearEvent(Event);
    end;
  end;

begin
  inherited HandleEvent(Event);

  if Event.What = evMouseDown then
  begin
    MakeLocal(Event.Where, Mouse);
    Width := Size.X;

    if Owner <> nil then
    begin
      // Leemos los flags de control del TWindow contenedor mediante aritmética plana
      // Clic en la barra superior (Línea Y = 0)
      if Mouse.Y = 0 then
      begin
        // Botón de Cerrar: Posición física entre X = 2 y X = 4
        if (PWindow(Owner).Flags and wfClose <> 0) and (State and sfActive <> 0)
          and (Mouse.X >= 2) and (Mouse.X <= 4) then
        begin
          repeat
            MakeLocal(Event.Where, Mouse);
            if (Mouse.X >= 2) and (Mouse.X <= 4) and (Mouse.Y = 0) then
              FrameMode := fmCloseClicked
            else
              FrameMode := 0;
            DrawView;
          until not MouseEvent(Event, evMouseMove + evMouseAuto);

          FrameMode := 0;
          if (Mouse.X >= 2) and (Mouse.X <= 4) and (Mouse.Y = 0) then
          begin
            Event.What := evCommand;
            Event.Command := cmClose;
            Event.InfoPtr := Owner;
            PutEvent(Event);
          end;
          ClearEvent(Event);
          DrawView;
        end
        // Botón de Zoom: Posición física en el extremo derecho
        else if (PWindow(Owner).Flags and wfZoom <> 0) and
          (State and sfActive <> 0) and
          (Event.Double or (Mouse.X >= Size.X - 5) and (Mouse.X <= Size.X - 3))
        then
        begin
          if not Event.Double then
          begin
            repeat
              MakeLocal(Event.Where, Mouse);
              if (Mouse.X >= Width - 5) and (Mouse.X <= Width - 3) and
                (Mouse.Y = 0) then
                FrameMode := fmZoomClicked
              else
                FrameMode := 0;
              DrawView;
            until not MouseEvent(Event, evMouseMove + evMouseAuto);
          end;

          FrameMode := 0;
          if ((Mouse.X >= Width - 5) and (Mouse.X <= Width - 3) and
            (Mouse.Y = 0)) or Event.Double then
          begin
            Event.What := evCommand;
            Event.Command := cmZoom;
            Event.InfoPtr := Owner;
            PutEvent(Event);
          end;
          ClearEvent(Event);
          DrawView;
        end

        // Arrastre normal de la ventana si se hace clic en cualquier otra parte de la barra
        else if PWindow(Owner).Flags and wfMove <> 0 then
        begin
          DragWindow(dmDragMove);
          // message(Self.Owner, evBroadcast, vmWindowChanged, Pointer(Self));
        end;
      end

      // Redimensionamiento inferior derecho (wfGrow / Esquina inferior de arrastre)
      else if ((State and sfActive) <> 0) and (Mouse.X >= Width - 2) and
        (Mouse.Y >= Size.Y - 1) then
      begin
        if PWindow(Owner).Flags and wfGrow <> 0 then
        begin
          DragWindow(dmDragGrow);
          // message(Self.Owner, evBroadcast, vmWindowChanged, Pointer(Self));
        end;
      end;
    end;
  end;
end;

/// /
/// / TScrollBar
/// /

{ ******** IMPLEMENTACIÓN DE TSCROLLBAR (BARRAS DE DESPLAZAMIENTO) ******** }

constructor TScrollBar.Init(var Bounds: TRect);
const
  VChars: TScrollChars = (#30, #31, #177, #254, #178);
  { Flechas Arriba/Abajo en OEM }
  HChars: TScrollChars = (#17, #16, #177, #254, #178);
  { Flechas Izquierda/Derecha }
begin
  inherited Init(Bounds);
  Value := 0;
  Min := 0;
  Max := 0;
  PgStep := 1;
  ArStep := 1;

  if Size.X = 1 then
  begin
    GrowMode := gfGrowLoX + gfGrowHiX + gfGrowHiY;
    Chars := VChars;
  end
  else
  begin
    GrowMode := gfGrowLoY + gfGrowHiX + gfGrowHiY;
    Chars := HChars;
  end;
end;

constructor TScrollBar.Load(var S: TStream);
begin
  inherited Load(S);
  if not Objects.isWin16 then
  begin
    S.Read(Value, SizeOf(Integer));
    S.Read(FMin, SizeOf(Integer));
    S.Read(FMax, SizeOf(Integer));
    S.Read(PgStep, SizeOf(Integer));
    S.Read(ArStep, SizeOf(Integer));
  end
  else
  begin
    Value := 0;
    FMin := 0;
    FMax := 0;
    PgStep := 0;
    ArStep := 0;
    S.Read(Value, SizeOf(smallInt));
    S.Read(FMin, SizeOf(smallInt));
    S.Read(FMax, SizeOf(smallInt));
    S.Read(PgStep, SizeOf(smallInt));
    S.Read(ArStep, SizeOf(smallInt));
  end;
  S.Read(Chars, SizeOf(TScrollChars));
end;

procedure TScrollBar.Store(var S: TStream);
begin
  inherited Store(S);
  if not Objects.isWin16 then
  begin
    S.Write(Value, SizeOf(Integer));
    S.Write(FMin, SizeOf(Integer));
    S.Write(FMax, SizeOf(Integer));
    S.Write(PgStep, SizeOf(Integer));
    S.Write(ArStep, SizeOf(Integer));
  end
  else
  begin
    S.Write(TLong(Value).LongLo, SizeOf(smallInt));
    S.Write(TLong(FMin).LongLo, SizeOf(smallInt));
    S.Write(TLong(FMax).LongLo, SizeOf(smallInt));
    S.Write(TLong(PgStep).LongLo, SizeOf(smallInt));
    S.Write(TLong(ArStep).LongLo, SizeOf(smallInt));
  end;
  S.Write(Chars, SizeOf(TScrollChars));
end;

function TScrollBar.GetPalette: PPalette;
const
  P: Pointer = @CPackSCrollBar;
begin
  Result := P;
end;

function TScrollBar.GetSize: Integer;
var
  S: Integer;
begin
  if Size.X = 1 then
    S := Size.Y
  else
    S := Size.X;
  if S < 3 then
    Result := 3
  else
    Result := S;
end;

function TScrollBar.GetPos: Integer;
var
  R: Integer;
begin
  R := Max - Min;
  if R = 0 then
    Result := 1
  else
    // Reemplaza limpiamente las rutinas LongMul y LongDiv de 16-bits
    Result := ((Value - Min) * (GetSize - 3) + (R shr 1)) div R + 1;
end;

procedure TScrollBar.setMin(Value: Integer);
begin
  Self.FMin := Value;
end;

procedure TScrollBar.setMax(Value: Integer);
begin
  Self.FMax := Value;
end;

procedure TScrollBar.DrawPos(Pos: Integer);
var
  S: Integer;
  B: TDrawBuffer;
  C1, C2, C3: Word;
  Y: Integer;
begin
  C1 := GetColor(1);
  C2 := GetColor(2);
  C3 := GetColor(3);

  S := GetSize - 1;
  MoveChar(B[0], Chars[0], WordRec(C2).Lo, 1);
  if Max = Min then
    MoveChar(B[1], Chars[4], WordRec(C1).Lo, S - 1)
  else
  begin
    MoveChar(B[1], Chars[2], WordRec(C1).Lo, S - 1);
    MoveChar(B[Pos], Chars[3], WordRec(C3).Lo, 1);
  end;
  MoveChar(B[S], Chars[1], WordRec(C2).Lo, 1);
  if Size.X > 1 then
    WriteBuf(0, 0, Size.X, Size.Y, B)
  else
  begin
    for Y := 0 to Size.Y - 1 do
    begin
      WriteBuf(0, Y, Size.X, 1, B[Y]);
    end;
  end;
end;

procedure TScrollBar.Draw;
begin
  DrawPos(GetPos);
end;

procedure TScrollBar.ScrollDraw;
begin
  // Informa mediante un evBroadcast que el ascensor se ha movido
  Message(Owner, evBroadcast, cmScrollBarChanged, Self);
end;

function TScrollBar.ScrollStep(Part: Integer): Integer;
var
  Step: Integer;
begin
  if (Part and 2) = 0 then
    Step := ArStep
  else
    Step := PgStep;
  if (Part and 1) = 0 then
    Result := -Step
  else
    Result := Step;
end;

procedure TScrollBar.SetParams(AValue, AMin, AMax, APgStep, AArStep: Integer);
var
  SValue: Integer;
begin
  if AMax < AMin then
    AMax := AMin;
  if AValue < AMin then
    AValue := AMin;
  if AValue > AMax then
    AValue := AMax;

  SValue := Value;
  if (SValue <> AValue) or (Min <> AMin) or (Max <> AMax) then
  begin
    Value := AValue;
    Min := AMin;
    Max := AMax;
    DrawView;
    if SValue <> AValue then
      ScrollDraw;
  end;
  PgStep := APgStep;
  ArStep := AArStep;
end;

procedure TScrollBar.SetRange(AMin, AMax: Integer);
begin
  SetParams(Value, AMin, AMax, PgStep, ArStep);
end;

procedure TScrollBar.SetStep(APgStep, AArStep: Integer);
begin
  SetParams(Value, Min, Max, APgStep, AArStep);
end;

procedure TScrollBar.SetValue(AValue: Integer);
begin
  SetParams(AValue, Min, Max, PgStep, ArStep);
end;

procedure TScrollBar.HandleEvent(var Event: TEvent);
var
  Tracking: Boolean;
  I, P, S, ClickPart: Integer;
  Mouse: TPoint;
  Extent: TRect;

  // Función auxiliar local que emula el cálculo de bloques del Pascal original
  function GetPartCode: Integer;
  var
    Mark, Part: Integer;
  begin
    Part := -1;
    if Extent.Contains(Mouse) then
    begin
      if Size.X = 1 then
        Mark := Mouse.Y
      else
        Mark := Mouse.X;
      if Mark = P then
        Part := sbIndicator
      else
      begin
        if Mark < 1 then
          Part := sbLeftArrow
        else if Mark < P then
          Part := sbPageLeft
        else if Mark < S then
          Part := sbPageRight
        else
          Part := sbRightArrow;

        if Size.X = 1 then
          Inc(Part, 4); // Ajuste para mapear a sbUpArrow, sbDownArrow, etc.
      end;
    end;
    GetPartCode := Part;
  end;

  procedure Clicked;
  begin
    Message(Owner, evBroadcast, cmScrollBarClicked, Self);
  end;

begin
  inherited HandleEvent(Event);

  case Event.What of
    evMouseDown:
      begin
        Clicked;
        MakeLocal(Event.Where, Mouse);
        GetExtent(Extent);
        Extent.Grow(1, 1);
        P := GetPos;
        S := GetSize - 1;
        ClickPart := GetPartCode;

        // Clic en las flechas o áreas de página (Movimiento paso a paso)
        if ClickPart <> sbIndicator then
        begin
          repeat
            MakeLocal(Event.Where, Mouse);
            if GetPartCode = ClickPart then
              SetValue(Value + ScrollStep(ClickPart));
          until not MouseEvent(Event, evMouseAuto);
        end
        // Clic directo en el ascensor (Arrastre continuo del scroll)
        else
        begin
          repeat
            MakeLocal(Event.Where, Mouse);
            Tracking := Extent.Contains(Mouse);
            if Tracking then
            begin
              if Size.X = 1 then
                I := Mouse.Y
              else
                I := Mouse.X;
              if I <= 0 then
                I := 1;
              if I >= S then
                I := S - 1;
            end
            else
              I := GetPos;

            if I <> P then
            begin
              DrawPos(I);
              P := I;
            end;
          until not MouseEvent(Event, evMouseMove);

          if Tracking and (S > 2) then
          begin
            Dec(S, 2);
            // Transfiere el cálculo proporcional al Value nativo de la barra
            SetValue(((P - 1) * (Max - Min) + (S shr 1)) div S + Min);
          end;
        end;
        ClearEvent(Event);
      end;

    evKeyDown:
      if (State and sfVisible) <> 0 then
      begin
        // Inicialización crítica para limpiar el Warning W1036
        I := Value;
        ClickPart := sbIndicator;

        if Size.Y = 1 then
        begin
          case CtrlToArrow(Event.KeyCode) of
            kbLeft:
              ClickPart := sbLeftArrow;
            kbRight:
              ClickPart := sbRightArrow;
            kbCtrlLeft:
              ClickPart := sbPageLeft;
            kbCtrlRight:
              ClickPart := sbPageRight;
            kbHome:
              I := Min;
            kbEnd:
              I := Max;
          else
            Exit;
          end;
        end
        else
        begin
          case CtrlToArrow(Event.KeyCode) of
            kbUp:
              ClickPart := sbUpArrow;
            kbDown:
              ClickPart := sbDownArrow;
            kbPgUp:
              ClickPart := sbPageUp;
            kbPgDn:
              ClickPart := sbPageDown;
            kbCtrlPgUp:
              I := Min;
            kbCtrlPgDn:
              I := Max;
          else
            Exit;
          end;
        end;

        Clicked;
        if ClickPart <> sbIndicator then
          I := Value + ScrollStep(ClickPart);

        SetValue(I);
        //ClearEvent(Event);
      end;
  end;
end;

/// /
/// / TSCroller
/// /

{ ******** IMPLEMENTACIÓN DE TSCROLLER (LIENZO CON SCROLL) ******** }

constructor TScroller.Init(var Bounds: TRect;
  AHScrollBar, AVScrollBar: PScrollBar);
begin
  inherited Init(Bounds);
  Options := Options or ofSelectable;
  EventMask := EventMask or evBroadcast;
  HScrollBar := AHScrollBar;
  VScrollBar := AVScrollBar;
  Delta.X := 0;
  Delta.Y := 0;
  Limit.X := 0;
  Limit.Y := 0;
  DrawLock := 0;
  DrawFlag := False;
end;

constructor TScroller.Load(var S: TStream);
var
  pTemp: TPoint16;
begin
  inherited Load(S);
  GetPeerViewPtr(S, HScrollBar);
  GetPeerViewPtr(S, VScrollBar);

  if NOT Objects.isWin16 then
  begin
    S.Read(Delta, SizeOf(TPoint));
    S.Read(Limit, SizeOf(TPoint));
  end
  else
  begin
    S.Read(pTemp, SizeOf(TPoint16));
    Delta.Assign(pTemp.X, pTemp.Y);
    S.Read(pTemp, SizeOf(TPoint16));
    Limit.Assign(pTemp.X, pTemp.Y);
  end;

  DrawLock := 0;
  DrawFlag := False;
end;

procedure TScroller.Store(var S: TStream);
var
  pTemp: TPoint16;
begin
  inherited Store(S);
  PutPeerViewPtr(S, HScrollBar);
  PutPeerViewPtr(S, VScrollBar);
  if not Objects.isWin16 then
  begin
    S.Write(Delta, SizeOf(TPoint));
    S.Write(Limit, SizeOf(TPoint));
  end
  else
  begin
    pTemp.Assign(Delta.X, Delta.Y);
    S.Write(pTemp, SizeOf(TPoint16));
    pTemp.Assign(Limit.X, Limit.Y);
    S.Write(pTemp, SizeOf(TPoint16));
  end;
end;

function TScroller.GetPalette: PPalette;
const
  P: Pointer = @CPackScroller;
begin
  Result := P;
end;

procedure TScroller.CheckDraw;
begin
  if (DrawLock = 0) and DrawFlag then
  begin
    DrawFlag := False;
    DrawView;
  end;
end;

procedure TScroller.ChangeBounds(var Bounds: TRect);
begin
  SetBounds(Bounds);
  Inc(DrawLock);
  SetLimit(Limit.X, Limit.Y);
  Dec(DrawLock);
  DrawFlag := False;
  DrawView;
end;

procedure TScroller.ScrollDraw;
var
  D: TPoint;
begin
  if HScrollBar <> nil then
    D.X := HScrollBar.Value
  else
    D.X := 0;
  if VScrollBar <> nil then
    D.Y := VScrollBar.Value
  else
    D.Y := 0;

  if (D.X <> Delta.X) or (D.Y <> Delta.Y) then
  begin
    // Desplaza el cursor de texto de la vista en proporción al movimiento del scroll
    SetCursor(Cursor.X + Delta.X - D.X, Cursor.Y + Delta.Y - D.Y);
    Delta := D;
    if DrawLock <> 0 then
      DrawFlag := True
    else
      DrawView;
  end;
end;

procedure TScroller.ScrollTo(X, Y: Integer);
begin
  Inc(DrawLock);
  if HScrollBar <> nil then
    HScrollBar.SetValue(X);
  if VScrollBar <> nil then
    VScrollBar.SetValue(Y);
  Dec(DrawLock);
  CheckDraw;
end;

procedure TScroller.SetLimit(X, Y: Integer);
begin
  Limit.X := X;
  Limit.Y := Y;
  Inc(DrawLock);

  if HScrollBar <> nil then
    HScrollBar.SetParams(HScrollBar.Value, 0, X - Size.X, Size.X - 1,
      HScrollBar.ArStep);

  if VScrollBar <> nil then
    VScrollBar.SetParams(VScrollBar.Value, 0, Y - Size.Y, Size.Y - 1,
      VScrollBar.ArStep);

  Dec(DrawLock);
  CheckDraw;
end;

procedure TScroller.SetState(AState: Word; Enable: Boolean); // ok
  procedure ShowSBar(SBar: PScrollBar);
  begin
    if (SBar <> nil) then
    begin
      if GetState(sfActive or sfSelected) then
        SBar.Show
      else
        SBar.Hide;
    end;
  end;

begin
  inherited SetState(AState, Enable); // ok
  if (AState and (sfActive or sfSelected)) <> 0 then
  begin
    ShowSBar(HScrollBar);
    ShowSBar(VScrollBar);
  end;
end;

procedure TScroller.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);

  // Intercepta transmisiones globales de cambios en las barras asociadas
  if (Event.What = evBroadcast) and (Event.Command = cmScrollBarChanged) and
    ((Event.InfoPtr = HScrollBar) or (Event.InfoPtr = VScrollBar)) then
  begin
    ScrollDraw;
  end;

  if Event.What = evKeyDown then
  begin
    if VScrollBar <> nil then
    begin
      case Event.KeyCode of
        kbUp, kbDown:
          begin
            VScrollBar.HandleEvent(Event);
          end;
      end;
    end;
    if HScrollBar <> nil then
    begin
      case Event.KeyCode of
        kbLeft, kbRight:
          begin
            HScrollBar.HandleEvent(Event);
          end;
      end;
    end;
  end;
end;

/// /
/// / TListViewer
/// /

{ ******** IMPLEMENTACIÓN DE TLISTVIEWER (VISOR DE LISTAS) ******** }

constructor TListViewer.Init(var Bounds: TRect; ANumCols: Word;
  AHScrollBar, AVScrollBar: PScrollBar);
var
  A_PgStep, A_ArStep: Integer;
begin
  inherited Init(Bounds);
  Options := Options or (ofFirstClick or ofSelectable);
  EventMask := EventMask or evBroadcast;
  Range := 0;
  NumCols := ANumCols;
  Focused := 0;
  TopItem := 0;
  MultiSelect := False;
  IsEnterSel  := False;

  if AVScrollBar <> nil then
  begin
    if NumCols = 1 then
    begin
      A_PgStep := Size.Y - 1;
      A_ArStep := 1;
    end
    else
    begin
      A_PgStep := Size.Y * NumCols;
      A_ArStep := Size.Y;
    end;
    AVScrollBar.SetStep(A_PgStep, A_ArStep);
  end;

  if AHScrollBar <> nil then
    AHScrollBar.SetStep(Size.X div NumCols, 1);

  HScrollBar := AHScrollBar;
  VScrollBar := AVScrollBar;
end;

constructor TListViewer.Load(var S: TStream);
begin
  inherited Load(S);
  GetPeerViewPtr(S, HScrollBar);
  GetPeerViewPtr(S, VScrollBar);
  if not Objects.isWin16 then
  begin
    S.Read(NumCols, SizeOf(Integer));
    S.Read(TopItem, SizeOf(Integer));
    S.Read(Focused, SizeOf(Integer));
    S.Read(Range, SizeOf(Integer));
    S.Read(MultiSelect, SizeOf(Boolean));
  end
  else begin
    NumCols := 0;
    TopItem := 0;
    Focused := 0;
    Range := 0;
    S.Read(NumCols, SizeOf(smallInt));
    S.Read(TopItem, SizeOf(smallInt));
    S.Read(Focused, SizeOf(smallInt));
    S.Read(Range, SizeOf(smallInt));
    MultiSelect := False;
  end;
end;

procedure TListViewer.Store(var S: TStream);
begin
  inherited Store(S);
  PutPeerViewPtr(S, HScrollBar);
  PutPeerViewPtr(S, VScrollBar);
  if not Objects.isWin16 then
  begin
    S.Write(NumCols, SizeOf(Integer));
    S.Write(TopItem, SizeOf(Integer));
    S.Write(Focused, SizeOf(Integer));
    S.Write(Range, SizeOf(Integer));
    S.Write(MultiSelect, SizeOf(Boolean));
  end
  else
  begin
    S.Write(TLong(NumCols).LongLo, SizeOf(smallInt));
    S.Write(TLong(TopItem).LongLo, SizeOf(smallInt));
    S.Write(TLong(Focused).LongLo, SizeOf(smallInt));
    S.Write(TLong(Range).LongLo, SizeOf(smallInt));
  end;
end;

function TListViewer.GetPalette: PPalette;
const
  P: Pointer = @CPackListViewer;
begin
  Result := P;
end;

function TListViewer.GetText(Item: Integer; MaxLen: Integer): ShortString;
begin
  Result := ''; // Stub base: se sobreescribirá para inyectar los strings reales
end;

function TListViewer.IsSelected(Item: Integer): Boolean;
begin
  Result := (Item = Focused);
end;

procedure TListViewer.ChangeBounds(var Bounds: TRect);
begin
  SetBounds(Bounds);
  SetRange(Range);
end;

procedure TListViewer.ChangeItem(Item: Integer);
begin
  if (ErrorAttr <> 0) and (Owner <> nil) then
    Message(Owner, evBroadcast, cmListItemChange, Self);
end;

procedure TListViewer.FocusItem(Item: Integer);
begin
  Focused := Item;
  if VScrollBar <> nil then
    VScrollBar.SetValue(Item);
  if Item < TopItem then
  begin
    if NumCols = 1 then
      TopItem := Item
    else
      TopItem := Item - Item mod Size.Y
  end
  else if Item >= TopItem + (Size.Y * NumCols) then
  begin
    if NumCols = 1 then
      TopItem := Item - Size.Y + 1
    else
      TopItem := Item - Item mod Size.Y - (Size.Y * (NumCols - 1));
  end;
end;

procedure TListViewer.FocusItemNum(Item: Integer);
begin
  if Item < 0 then
    Item := 0
  else if (Item >= Range) and (Range > 0) then
    Item := Range - 1;
  if Range <> 0 then
    FocusItem(Item);
end;

procedure TListViewer.SelectItem(Item: Integer);
begin
  if (Owner <> nil) then
    Message(Owner, evBroadcast, cmListItemSelected, Self);
end;

procedure TListViewer.SetRange(ARange: Integer);
begin
  Range := ARange;
  if VScrollBar <> nil then
  begin
    if Focused > ARange then
      Focused := 0;
    VScrollBar.SetParams(Focused, 0, ARange - 1, VScrollBar.PgStep,
      VScrollBar.ArStep);
  end;
end;

procedure TListViewer.SetState(AState: Word; Enable: Boolean); // ok

  procedure ShowSBar(SBar: PScrollBar);
  begin
    if SBar <> nil then
    begin
      if GetState(sfActive or sfSelected) then
        SBar.Show
      else
        SBar.Hide;
    end;
  end;

begin
  inherited SetState(AState, Enable); // ok
  if (AState and (sfActive or sfSelected)) <> 0 then
  begin
    ShowSBar(HScrollBar);
    ShowSBar(VScrollBar);
    DrawView;
  end;
end;

procedure TListViewer.Draw;
var
  I, J, Item: Integer;
  NormalColor, SelectedColor, FocusedColor, Color: Word;
  ColWidth, CurCol, Indent: Integer;
  B: TDrawBuffer;
  Text: ShortString;
  SCOff: Byte;
begin
  if State and (sfSelected + sfActive) = (sfSelected + sfActive) then
  begin
    NormalColor := GetColor(1);
    SelectedColor := GetColor(4);
  end
  else
  begin
    NormalColor := GetColor(2);
    SelectedColor := GetColor(4);
  end;
  FocusedColor := GetColor(3);
  if HScrollBar <> nil then
    Indent := HScrollBar.Value
  else
    Indent := 0;
  ColWidth := Size.X div NumCols + 1;
  for I := 0 to Size.Y - 1 do
  begin
    for J := 0 to NumCols - 1 do
    begin
      Item := J * Size.Y + I + TopItem;
      CurCol := J * ColWidth;
      if (State and (sfSelected + sfActive) = (sfSelected + sfActive)) and
        (Focused = Item) and (Range > 0) then
      begin
        Color := FocusedColor;
        SetCursor(CurCol + 1, I);
        SCOff := 0;
      end
      else if (Item < Range) and IsSelected(Item) then
      begin
        Color := SelectedColor;
        SCOff := 2;
      end
      else
      begin
        Color := NormalColor;
        SCOff := 4;
      end;
      MoveChar(B[CurCol], ' ', Color, ColWidth);
      if Item < Range then
      begin
        Text := GetText(Item, ColWidth + Indent);
        Text := Copy(Text, Indent, ColWidth);
        MoveStr(B[CurCol + 1], Text, Color);
        if ShowMarkers then
        begin
          WordRec(B[CurCol]).Lo := Byte(SpecialChars[SCOff]);
          WordRec(B[CurCol + ColWidth - 2]).Lo := Byte(SpecialChars[SCOff + 1]);
        end;
      end;
      MoveChar(B[CurCol + ColWidth - 1], #179, GetColor(5), 1);
    end;
    WriteLine(0, I, Size.X, 1, B);
  end;
end;

procedure TListViewer.HandleEvent(var Event: TEvent);
type
  TPropSelUnSel =(Down, Up);
const
  MouseAutosToSkip = 4;
var
  Mouse     : TPoint;
  LastPos   : TPoint;
  ColWidth  : Word;
  OldItem   : Integer;
  NewItem   : Integer;
  Count     : Word;
  IsDouble  : Boolean;
  LastFocus : Integer;
  oEvent    : TEvent;
  isFirst   : Boolean;

  function CheckSelUnSel(const Item : Integer) : Boolean;
  begin
    Result := (Item > -1) and (Item < Range);
    if Result then
    begin
      FocusItemNum(Item);
      SelectItem(Item);
    end;
  end;

  procedure SelUnSelPage(Dir : TPropSelUnSel; iFrom, iTo : Integer);
  var
    iFoc : Integer;
    LastSel : Integer;
  begin
    LastSel := Focused;
    case Dir of
      Down:
        begin
          for iFoc:=iFrom+1 to iTo do
          begin
            if not CheckSelUnSel(iFoc) then
              Break;
          end;
        end;
      Up:
        begin
          for iFoc:=iFrom-1 downto iTo do
          begin
            if not CheckSelUnSel(iFoc) then
              Break;
          end;
        end;
    end;
    CheckSelUnSel(LastSel);
  end;

begin
  oEvent := Event;
  isFirst:= True;
  inherited HandleEvent(Event);
  OldItem   := Focused;
  NewItem   := OldItem;
  LastFocus := NewItem;
  if Event.What = evMouseDown then
  begin
    Count := 0;
    IsDouble := Event.Double;
    ColWidth := Size.X div NumCols + 1;
    MakeLocal(Event.Where, Mouse);
    if MouseInView(Event.Where) then
      NewItem := Mouse.Y + (Size.Y * (Mouse.X div ColWidth)) + TopItem
    else
      NewItem := OldItem;
    repeat
      if NewItem <> OldItem then
      begin
        FocusItemNum(NewItem);
        DrawView;
        ChangeItem(NewItem);
      end;
      OldItem := NewItem;
      MakeLocal(Event.Where, Mouse);
      if MouseInView(Event.Where) then
      begin
        NewItem := Mouse.Y + (Size.Y * (Mouse.X div ColWidth)) + TopItem;
        if (Event.Buttons = mbLeftButton) then
        begin
          if not isFirst then
          begin
            if HasMoved(Mouse, LastPos) then
            begin
              WantDragDrop(Event, Mouse);
            end;
          end
          else begin
            LastPos := Mouse;
          end;
          isFirst := False;
        end;
      end
      else begin
        if NumCols = 1 then
        begin
          if Event.What = evMouseAuto then
            Inc(Count);
          if Count = MouseAutosToSkip then
          begin
            Count := 0;
            if Mouse.Y < 0 then
              NewItem := Focused - 1
            else if Mouse.Y >= Size.Y then
              NewItem := Focused + 1;
          end;
        end
        else begin
          if Event.What = evMouseAuto then
            Inc(Count);
          if Count = MouseAutosToSkip then
          begin
            Count := 0;
            if Mouse.X < 0 then
              NewItem := Focused - Size.Y
            else if Mouse.X >= Size.X then
              NewItem := Focused + Size.Y
            else if Mouse.Y < 0 then
              NewItem := Focused - Focused mod Size.Y
            else if Mouse.Y > Size.Y then
              NewItem := Focused - Focused mod Size.Y + Size.Y - 1;
          end
        end;
      end;
    until (Event.What = evNothing) or
          (not MouseEvent(Event, evMouseMove));

    if Event.What = evNothing then
      Exit;
    FocusItemNum(NewItem);
    ChangeItem(NewItem);
    if (IsDouble) and (Range > Focused) then
    begin
      IsEnterSel := True;
      SelectItem(Focused);
      IsEnterSel := False;
    end;
    if (MultiSelect) and (oEvent.MouseKey = MW_SHIFT) then
    begin
      if LastFocus > -1 then
      begin
        if LastFocus < Focused then
          SelUnSelPage(TPropSelUnSel.Down, LastFocus-1, Focused)
        else
          SelUnSelPage(TPropSelUnSel.Up, LastFocus+1, Focused);
        CheckSelUnSel(Focused);
      end;
    end;
    ClearEvent(Event);
  end
  else if Event.What = evKeyDown then
  begin
    if (Event.CharCode = ' ') and (Focused < Range) then
    begin
      SelectItem(Focused);
      NewItem := Focused;
    end
    else if (Event.KeyCode = kbEnter) and (Focused < Range) then
    begin
      IsEnterSel := True;
      NewItem := Focused;
      SelectItem(Focused);
      IsEnterSel := False;
    end
    else begin
      case CtrlToArrow(Event.KeyCode) of
        kbUp:
          begin
            NewItem := Focused - 1;
          end;
        kbDown:
          begin
            NewItem := Focused + 1;
          end;
        kbRight:
          begin
            if NumCols > 1 then
              NewItem := Focused + Size.Y
            else
              Exit;
          end;
        kbLeft:
          begin
            if NumCols > 1 then
              NewItem := Focused - Size.Y
            else
              Exit;
          end;
        kbPgDn:
          begin
            NewItem := Focused + Size.Y * NumCols;
          end;
        kbPgUp:
          begin
            NewItem := Focused - Size.Y * NumCols;
          end;
        kbHome:
          begin
            NewItem := TopItem;
          end;
        kbEnd:
          begin
            NewItem := TopItem + (Size.Y * NumCols) - 1;
          end;
        kbCtrlPgDn:
          begin
            NewItem := Range - 1;
          end;
        kbCtrlPgUp:
          begin
            NewItem := 0;
          end;
        kbShiftDown:
          begin
            if (Focused < Range) and (MultiSelect) then
            begin
              SelectItem(Focused);
              NewItem := Focused + 1;
            end;
          end;
        kbShiftUp:
          begin
            if (Focused < Range) and (MultiSelect) then
            begin
              SelectItem(Focused);
              NewItem := Focused - 1;
            end;
          end;
        kbShiftPgDn:
          begin
            if MultiSelect then
            begin
              SelUnSelPage(TPropSelUnSel.Down, Focused, Focused + Size.Y * NumCols);
              NewItem := Focused + Size.Y * NumCols;
            end;
          end;
        kbShiftPgUp:
          begin
            if MultiSelect then
            begin
              SelUnSelPage(TPropSelUnSel.up, Focused, Focused - Size.Y * NumCols);
              NewItem := Focused - Size.Y * NumCols;
            end;
          end
      else
        Exit;
      end;
    end;
    FocusItemNum(NewItem);
    ChangeItem(NewItem);
    ClearEvent(Event);
  end
  else if Event.What = evBroadcast then
  begin
    if Options and ofSelectable <> 0 then
    begin
      if (Event.Command = cmScrollBarClicked) and
        ((Event.InfoPtr = HScrollBar) or (Event.InfoPtr = VScrollBar)) then
      begin
        Select;
      end
      else if (Event.Command = cmScrollBarChanged) then
      begin
        if (VScrollBar = Event.InfoPtr) then
        begin
          FocusItemNum(VScrollBar.Value);
          ChangeItem(VScrollBar.Value);
        end
        else if (HScrollBar = Event.InfoPtr) then
        begin
        end;
      end;
    end;
  end;
end;

/// /
/// / TWindow
/// /

{ ******** IMPLEMENTACIÓN DE TWINDOW (VENTANAS DE COMPONENTES) ******** }

constructor TWindow.Init(var Bounds: TRect; ATitle: TTitleStr;
  ANumber: Integer);
begin
  inherited Init(Bounds);
  State := State or sfShadow;
  Options := Options or (ofSelectable + ofTopSelect);
  GrowMode := gfGrowAll + gfGrowRel;
  Flags := wfMove + wfGrow + wfClose + wfZoom;
  Number := ANumber;

  Palette := wpBlueWindow;
  ZoomRect.Assign(0, 0, 0, 0);

  // Instanciamos el título usando el modelo de cadenas dinámicas de Objects.pas
  Title := Objects.NewStr(ShortString(ATitle));

  InitFrame;
  if Frame <> nil then
    Insert(Frame);
  GetBounds(ZoomRect);
end;

constructor TWindow.Load(var S: TStream);
var
  RTemp: TRect16;
begin
  inherited Load(S);
  S.Read(Flags, SizeOf(Byte));
  if not Objects.isWin16 then
  begin
    S.Read(ZoomRect, SizeOf(TRect));
    S.Read(Number, SizeOf(Integer));
    S.Read(Palette, SizeOf(Integer));
  end
  else
  begin
    ZoomRect.Assign(0, 0, 0, 0);
    Number := 0;
    Palette := 0;
    S.Read(RTemp, SizeOf(TRect16));
    ZoomRect.Assign(RTemp.A.X, RTemp.A.Y, RTemp.B.X, RTemp.B.Y);
    S.Read(Number, SizeOf(smallInt));
    S.Read(Palette, SizeOf(smallInt));
  end;
  GetSubViewPtr(S, Frame);
  Title := S.ReadStr;
end;

destructor TWindow.Done;
begin
  if Title <> nil then
    Objects.DisposeStr(Title);
  Title := nil;
  inherited Done;
end;

procedure TWindow.Store(var S: TStream);
var
  RTemp: TRect16;
begin
  inherited Store(S);
  S.Write(Flags, SizeOf(Byte));
  if not Objects.isWin16 then
  begin
    S.Write(ZoomRect, SizeOf(TRect));
    S.Write(Number, SizeOf(Integer));
    S.Write(Palette, SizeOf(Integer));
  end
  else
  begin
    RTemp.Assign(ZoomRect.A.X, ZoomRect.A.Y, ZoomRect.B.X, ZoomRect.B.Y);
    S.Write(RTemp, SizeOf(TRect16));
    S.Write(TLong(Number).LongLo, SizeOf(smallInt));
    S.Write(TLong(Palette).LongLo, SizeOf(smallInt));
  end;
  PutSubViewPtr(S, Frame);
  S.WriteStr(Title);
end;

procedure TWindow.Close;
begin
  if Valid(cmClose) then
    Self.Done;
end;

function TWindow.GetPalette: PPalette; // , ,
const
  P: array [wpBlueWindow .. wpGrayWindow] of Pointer = (@CPackBlueWindow,
    @CPackCyanWindow, @CPackGrayWindow);
begin
  Result := P[Palette];
end;

function TWindow.GetTitle(MaxSize: Integer): TTitleStr;
begin
  if (Title <> nil) and (Title^ <> '') then
    Result := TTitleStr(Copy(Title^, 1, MaxSize))
  else
    Result := '';
end;

procedure TWindow.SetTitle(ATitle : TTitleStr);
begin
  objects.DisposeStr(Title);
  Title := Objects.NewStr(ShortString(ATitle));
end;

procedure TWindow.InitFrame;
var
  R: TRect;
begin
  GetExtent(R);
  Frame := TFrame.Init(R);
end;

procedure TWindow.SizeLimits(var Min, Max: TPoint);
begin
  inherited SizeLimits(Min, Max);
  Min := MinWinSize;
end;

procedure TWindow.SetState(AState: Word; Enable: Boolean); // ok
var
  WindowCommands: TCommands;
begin
  inherited SetState(AState, Enable); // ok
  if AState = sfSelected then
    SetState(sfActive, Enable); // ok

  if (AState = sfSelected) or
    ((AState = sfExposed) and (State and sfSelected <> 0)) then
  begin
    WindowCommands := [cmNext, cmPrev];
    if (Flags and (wfGrow + wfMove)) <> 0 then
      WindowCommands := WindowCommands + [cmResize];

    if Flags and wfClose <> 0 then
      WindowCommands := WindowCommands + [cmClose];

    if Flags and wfZoom <> 0 then
      WindowCommands := WindowCommands + [cmZoom];

    if Enable then
      EnableCommands(WindowCommands)
    else
      DisableCommands(WindowCommands);
    if Enable then
      Message(Self, evBroadcast, vmShadowRepaint, nil);
  end;
end;

function TWindow.StandardScrollBar(AOptions: Word): PScrollBar;
var
  R: TRect;
  S: PScrollBar;
begin
  GetExtent(R);
  if AOptions and sbVertical = 0 then
    R.Assign(R.A.X + 2, R.B.Y - 1, R.B.X - 2, R.B.Y)
  else
    R.Assign(R.B.X - 1, R.A.Y + 1, R.B.X, R.B.Y - 1);

  S := PScrollBar.Init(R);
  Insert(S);

  if AOptions and sbHandleKeyboard <> 0 then
    S.Options := S.Options or ofPostProcess;
  Result := S;
end;

procedure TWindow.SetBounds(var Bounds: TRect);
begin
  if Self.CanReSizeView then
    inherited SetBounds(Bounds);
end;

procedure TWindow.Zoom;
var
  R: TRect;
  Max, Min: TPoint;
begin
  SizeLimits(Min, Max);
  if uint64(Size) <> uint64(Max) then
  begin
    GetBounds(ZoomRect);
    FillChar(R.A, SizeOf(Objects.TPoint), 0);
    R.B := Max;
    Locate(R);
  end
  else
  begin
    Locate(ZoomRect);
  end;
  Message(Self, evBroadcast, vmShadowRepaint, nil);
end;

procedure TWindow.RepaintShadow;
begin
  inherited RepaintShadow;
end;

procedure TWindow.HandleEvent(var Event: TEvent);
var
  Limits: Objects.TRect;
  Min, Max: Objects.TPoint;
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmResize:
        begin
          if Flags and (wfMove + wfGrow) <> 0 then
          begin
            Owner.GetExtent(Limits);
            SizeLimits(Min, Max);
            DragView(Event, DragMode or (Flags and (wfMove + wfGrow)), Limits,
              Min, Max);
            ClearEvent(Event);
          end;
        end;
      cmClose:
        begin
          if (Flags and wfClose <> 0) and
            ((Event.InfoPtr = nil) or (Event.InfoPtr = Self)) then
          begin
            ClearEvent(Event);
            if State and sfModal = 0 then
              Close
            else
            begin
              Event.What := evCommand;
              Event.Command := cmCancel;
              PutEvent(Event);
              ClearEvent(Event);
            end;
          end;
        end;
      cmZoom:
        begin
          if (Flags and wfZoom <> 0) and
            ((Event.InfoPtr = nil) or (Event.InfoPtr = Self)) then
          begin
            Zoom;
            ClearEvent(Event);
          end;
        end;
    end;
  end
  else if Event.What = evKeyDown then
  begin
    case Event.KeyCode of
      kbTab:
        begin
          FocusNext(False);
          ClearEvent(Event);
        end;
      kbShiftTab:
        begin
          FocusNext(True);
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadcast then
  begin
    case Event.Command of
      cmSelectWindowNum:
        begin
          if (Event.InfoInt = Number) and (Options and ofSelectable <> 0) then
          begin
            Select;
            ClearEvent(Event);
          end;
        end;
      vmWindowChanged:
        begin
          ClearEvent(Event);
        end;
    end;
  end;
end;

{ Stream Registration Records }

const
  RView: TStreamRec = (ObjType: 1; VmtLink: 0; // Ofs(TypeOf(TView)^);
    Load: @TView.Load; Store: @TView.Store; Next: nil);

  RFrame: TStreamRec = (ObjType: 2; VmtLink: 0; // Ofs(TypeOf(TFrame)^);
    Load: @TFrame.Load; Store: @TFrame.Store; Next: nil);

  RScrollBar: TStreamRec = (ObjType: 3; VmtLink: 0; // Ofs(TypeOf(TScrollBar)^);
    Load: @TScrollBar.Load; Store: @TScrollBar.Store; Next: nil);

  RScroller: TStreamRec = (ObjType: 4; VmtLink: 0; // Ofs(TypeOf(TScroller)^);
    Load: @TScroller.Load; Store: @TScroller.Store; Next: nil);

  RListViewer: TStreamRec = (ObjType: 5; VmtLink: 0;
    // Ofs(TypeOf(TListViewer)^);
    Load: @TListViewer.Load; Store: @TListViewer.Store; Next: nil);

  RGroup: TStreamRec = (ObjType: 6; VmtLink: 0; // Ofs(TypeOf(TGroup)^);
    Load: @TGroup.Load; Store: @TGroup.Store; Next: nil);

  RWindow: TStreamRec = (ObjType: 7; VmtLink: 0; // Ofs(TypeOf(TWindow)^);
    Load: @TWindow.Load; Store: @TWindow.Store; Next: nil);

  { Procedimientos globales finales de VIEWS.PAS }
procedure RegisterViews;

  procedure InitCommandsSet(CmdDis : array of Word);
  var
    I, Len : Integer;
  begin
    FillChar(CurCommandSet, SizeOf(TCommandSet), Byte(1));
    Len := Length(CmdDis);
    for I:=0 to Len-1 do
      CurCommandSet[CmdDis[I]] := False;
  end;

begin
  OwnerGroup := nil;
  OwnerView := nil;
  TheTopView := nil;
  ParentView := nil;
  CursorLines := $0007;

  InitCommandsSet([cmZoom, cmClose, cmResize, cmNext, cmPrev]);

  //CurCommandSet := [0 .. 255] - [cmZoom, cmClose, cmResize, cmNext, cmPrev];

  CommandSetChanged := False;
  ShowMarkers := False;
  IsDesktopVisible := False;
  FillChar(FixupList, SizeOf(TFixupList), 0);
  // FixupList:= nil;

  RView.VmtLink := NativeInt(TView);
  RFrame.VmtLink := NativeInt(TFrame);
  RScrollBar.VmtLink := NativeInt(TScrollBar);
  RScroller.VmtLink := NativeInt(TScroller);
  RListViewer.VmtLink := NativeInt(TListViewer);
  RGroup.VmtLink := NativeInt(TGroup);
  RWindow.VmtLink := NativeInt(TWindow);
  RWindow.ObjType := RWindowObjType;

  RegisterType(RView);
  RegisterType(RFrame);
  RegisterType(RScrollBar);
  RegisterType(RScroller);
  RegisterType(RListViewer);
  RegisterType(RGroup);
  RegisterType(RWindow);

  ListPostEvent := TCollection.Init(5, 2);
  ResetDesignPalette;
end;

initialization
  RegisterViews;

finalization
  ListPostEvent.Done;

end.


