{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Turbo Vision Unit                               }
{                                                       }
{       Copyright (c) 1992 Borland International        }
{                                                       }
{*******************************************************}

unit APP;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views, Menus, Dialogs, HistList, Memory;


const
{ TApplication palette entries }

  apColor      = 0;
  apBlackWhite = 1;
  apMonochrome = 2;

{ TApplication palettes }

  { Turbo Vision 1.0 Color Palettes }

  CColor : shortString =
        #$71#$70#$78#$74#$20#$28#$24#$17#$1F#$1A#$31#$31#$1E#$71#$1F +
    #$37#$3F#$3A#$13#$13#$3E#$21#$3F#$70#$7F#$7A#$13#$13#$70#$7F#$7E +
    #$70#$7F#$7A#$13#$13#$70#$70#$7F#$7E#$20#$2B#$2F#$78#$2E#$70#$30 +
    #$3F#$3E#$1F#$2F#$1A#$20#$72#$31#$31#$30#$2F#$3E#$31#$13#$38#$00;

  CBlackWhite : shortString =
        #$70#$70#$78#$7F#$07#$07#$0F#$07#$0F#$07#$70#$70#$07#$70#$0F +
    #$07#$0F#$07#$70#$70#$07#$70#$0F#$70#$7F#$7F#$70#$07#$70#$07#$0F +
    #$70#$7F#$7F#$70#$07#$70#$70#$7F#$7F#$07#$0F#$0F#$78#$0F#$78#$07 +
    #$0F#$0F#$0F#$70#$0F#$07#$70#$70#$70#$07#$70#$0F#$07#$07#$78#$00;

  CMonochrome : shortString =
        #$70#$07#$07#$0F#$70#$70#$70#$07#$0F#$07#$70#$70#$07#$70#$00 +
    #$07#$0F#$07#$70#$70#$07#$70#$00#$70#$70#$70#$07#$07#$70#$07#$00 +
    #$70#$70#$70#$07#$07#$70#$70#$70#$0F#$07#$07#$0F#$70#$0F#$70#$07 +
    #$0F#$0F#$07#$70#$07#$07#$70#$07#$07#$07#$70#$0F#$07#$07#$70#$00;

  //CAppColor: array[0..127] of System.AnsiChar =

  CAppColor : shortString =
        #$71#$70#$78#$74#$20#$28#$24#$17#$1F#$1A#$31#$31#$1E#$71#$1F +      //L=16 /#$7F #$70
    #$37#$3F#$3A#$13#$13#$3E#$21#$3F#$70#$7F#$7A#$13#$13#$70#$7F#$7E +      //L=16
    #$70#$7F#$7A#$13#$13#$70#$70#$7F#$7E#$20#$2B#$2F#$78#$2E#$70#$30 +      //L=16
    #$3F#$3E#$1F#$2F#$1A#$20#$72#$31#$31#$30#$2F#$3E#$31#$13#$38#$0A +      //L=16  #$0A = black and green original = $00
    #$17#$1F#$1A#$71#$71#$1E#$17#$1F#$1E#$20#$2B#$2F#$78#$2E#$10#$30 +      //L=16
    #$3F#$3E#$70#$2F#$7A#$20#$12#$31#$31#$30#$2F#$3E#$31#$13#$38#$00 +      //L=16
    #$37#$3F#$3A#$13#$13#$3E#$30#$3F#$3E#$20#$2B#$2F#$78#$2E#$30#$70 +      //L=16
    #$7F#$7E#$1F#$2F#$1A#$20#$32#$31#$71#$70#$2F#$7E#$71#$13#$38#$00;       //L=16

  //CAppBlackWhite: array[0..127] of System.AnsiChar =

  CAppBlackWhite : shortString =
        #$70#$70#$78#$7F#$07#$07#$0F#$07#$0F#$07#$70#$70#$07#$70#$0F +  //#$7F #$70
    #$07#$0F#$07#$70#$70#$07#$70#$0F#$70#$7F#$7F#$70#$07#$70#$07#$0F +
    #$70#$7F#$7F#$70#$07#$70#$70#$7F#$7F#$07#$0F#$0F#$78#$0F#$78#$07 +
    #$0F#$0F#$0F#$70#$0F#$07#$70#$70#$70#$07#$70#$0F#$07#$07#$78#$00 +
    #$07#$0F#$0F#$07#$70#$07#$07#$0F#$0F#$70#$78#$7F#$08#$7F#$08#$70 +
    #$7F#$7F#$7F#$0F#$70#$70#$07#$70#$70#$70#$07#$7F#$70#$07#$78#$00 +
    #$70#$7F#$7F#$70#$07#$70#$70#$7F#$7F#$07#$0F#$0F#$78#$0F#$78#$07 +
    #$0F#$0F#$0F#$70#$0F#$07#$70#$70#$70#$07#$70#$0F#$07#$07#$78#$00;

  //CAppMonochrome: array[0..127] of System.AnsiChar =

  CAppMonochrome: shortstring =
        #$70#$07#$07#$0F#$70#$70#$70#$07#$0F#$07#$70#$70#$07#$70#$00 +  //#$7F #$70
    #$07#$0F#$07#$70#$70#$07#$70#$00#$70#$70#$70#$07#$07#$70#$07#$00 +
    #$70#$70#$70#$07#$07#$70#$70#$70#$0F#$07#$07#$0F#$70#$0F#$70#$07 +
    #$0F#$0F#$07#$70#$07#$07#$70#$07#$07#$07#$70#$0F#$07#$07#$70#$00 +
    #$70#$70#$70#$07#$07#$70#$70#$70#$0F#$07#$07#$0F#$70#$0F#$70#$07 +
    #$0F#$0F#$07#$70#$07#$07#$70#$07#$07#$07#$70#$0F#$07#$07#$70#$00 +
    #$70#$70#$70#$07#$07#$70#$70#$70#$0F#$07#$07#$0F#$70#$0F#$70#$07 +
    #$0F#$0F#$07#$70#$07#$07#$70#$07#$07#$07#$70#$0F#$07#$07#$70#$00;


  CBackground : shortString = #1; //#1#0;
{ TBackground palette }

{ Standard application help contexts }

{ Note: range $FF00 - $FFFF of help contexts are reserved by Borland }

  hcNew          = $FF01;
  hcOpen         = $FF02;
  hcSave         = $FF03;
  hcSaveAs       = $FF04;
  hcSaveAll      = $FF05;
  hcChangeDir    = $FF06;
  hcDosShell     = $FF07;
  hcExit         = $FF08;

  hcUndo         = $FF10;
  hcCut          = $FF11;
  hcCopy         = $FF12;
  hcPaste        = $FF13;
  hcClear        = $FF14;
  hcRedo         = $FF15;

  hcTile         = $FF20;
  hcCascade      = $FF21;
  hcCloseAll     = $FF22;
  hcResize       = $FF23;
  hcZoom         = $FF24;
  hcNext         = $FF25;
  hcPrev         = $FF26;
  hcClose        = $FF27;


type
  TBackground = class;
  TDesktop = class;
  TProgram = class;
  TApplication = class;

  PBackground = TBackground;
  PDesktop = TDesktop;
  PProgram = TProgram;
  PApplication = TApplication;


{ TBackground object }

  TBackground = class(TView)
    Pattern: ansichar;
    constructor Init(var Bounds: TRect; APattern: ansiChar); overload;
    constructor Load(var S: TStream); override;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure Store(var S: TStream); override;
    procedure SetBounds(var Bounds : TRect); override;
    function CanReSizeView : Boolean; override;
  end;


{ TDesktop object }

  TDesktop = class(TGroup)
    Background: PBackground;
    TileColumnsFirst: Boolean;
    constructor Init(var Bounds: TRect);
    constructor Load(var S: TStream); override;
    procedure Cascade(var R: TRect);
    procedure HandleEvent(var Event: TEvent); override;
    procedure InitBackground; virtual;
    procedure Store(var S: TStream); override;
    procedure Tile(var R: TRect);
    procedure TileError; virtual;
  end;


{ TProgram object }

  { Palette layout }
  {     1 = TBackground }
  {  2- 7 = TMenuView and TStatusLine }
  {  8-15 = TWindow(Blue) }
  { 16-23 = TWindow(Cyan) }
  { 24-31 = TWindow(Gray) }
  { 32-63 = TDialog }

  TProgram = class(TGroup)
  public
    constructor Init; reintroduce;
    destructor Done; override;
    function CanMoveFocus: Boolean;
    function ExecuteDialog(P: PDialog; Data: Pointer): Word;
    procedure GetEvent(var Event: TEvent); override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Idle; virtual;
    procedure InitDesktop; virtual;
    procedure InitMenuBar; virtual;
    procedure InitScreen; virtual;
    procedure InitStatusLine; virtual;
    procedure InitWindowsClipBoard; virtual;
    function InsertWindow(P: PWindow): PWindow;
    procedure OutOfMemory; virtual;
    procedure PutEvent(var Event: TEvent); override;
    procedure Run; virtual;
    procedure SetScreenMode(Mode: Word);
    function ValidView(P: PView): PView;
    procedure Redraw; virtual;
    procedure ShowCursor(Enable : Boolean);
    procedure UpdateClipboardWin; override;

  private
    CursorEnabled : Boolean;
    procedure ReSizeConsole;
    procedure CheckRestoreShadow;
    procedure ProcessPostEvents;
  end;

{ TApplication object }

  TApplication = class(TProgram)
    constructor Init; reintroduce;
    destructor Done; override;
    procedure Cascade;
    procedure DosShell; virtual;
    procedure GetTileRect(var R: TRect); virtual;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Tile;
    procedure WriteShellMsg; virtual;
    procedure SetTitleApp(ATitle : ShortString); virtual;
    function getTitleApp : shortString; virtual;
    procedure EnableWindowsClipboard;
    procedure MaximizeScreen;
  private
    TitleApp : shortString;
    procedure OpenOSShellEmulator;
  end;

{ Standard menus and status lines }

function StdStatusKeys(Next: PStatusItem): PStatusItem;

function StdFileMenuItems(Next: PMenuItem): PMenuItem;
function StdEditMenuItems(Next: PMenuItem): PMenuItem;
function StdWindowMenuItems(Next: PMenuItem): PMenuItem;

{ App registration procedure }

//procedure RegisterApp;


var
{ Public variables }

  Application: PProgram;
  Desktop: PDesktop;
  StatusLine: PStatusLine;
  MenuBar: PMenuView;
  AppPalette: Integer;


implementation

uses OSshell, winclpb;

var
  Pending: TEvent; { Private variables }


{*******************************************************}
{ TBackground Implementation                           }
{*******************************************************}

constructor TBackground.Init(var Bounds: TRect; APattern: AnsiChar);
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  GrowMode := gfGrowHiX or gfGrowHiY;
  Pattern := APattern;
end;

constructor TBackground.Load(var S: TStream);
begin
  inherited Load(S); { Invoca TView.Load nativo }
  S.Read(Pattern, SizeOf(Pattern));
end;

procedure TBackground.Draw;
var
  B: TDrawBuffer;
  AColor : Word;
begin
  AColor := GetColor($0001);
  MoveChar(B, Pattern, WordRec(AColor).Lo, Size.X);
  WriteLine(0, 0, Size.X, Size.Y, B);
end;

function TBackground.GetPalette: PPalette;
const
  P: Pointer = @CBackground;
begin
  GetPalette := P;
end;

procedure TBackground.Store(var S: TStream);
begin
  inherited Store(S); { Invoca TView.Store nativo }
  S.Write(Pattern, SizeOf(Pattern));
end;

procedure TBackground.SetBounds(var Bounds : TRect);
begin
  inherited SetBounds(Bounds);
end;

function TBackground.CanReSizeView : Boolean;
begin
  Result := not inherited CanReSizeView;
end;

{*******************************************************}
{ TDesktop Implementation                               }
{*******************************************************}

constructor TDesktop.Init(var Bounds: TRect);
begin
  inherited Init(Bounds); { Invoca a TGroup.Init }

  ///***** ojo actualizamos "OwnerGroup"
  ///
  ///
  ///
  ParentView:= Self;

  GrowMode := gfGrowHiX or gfGrowHiY;
  Background := nil;
  InitBackground;
  if Background <> nil then
    Insert(Background); { Inserción directa de la referencia de la clase }
end;

constructor TDesktop.Load(var S: TStream);
begin
  inherited Load(S);
  { Asumiendo que GetSubViewPtr fue refacturado para leer la referencia de la clase }
  GetSubViewPtr(S, Background);
  S.Read(TileColumnsFirst, SizeOf(TileColumnsFirst));
end;

procedure TDesktop.InitBackground;
var
  R: TRect;
begin
  GetExtent(R);
  { Instanciación moderna de la clase TBackground asignada directamente }
  if Background = nil then
    Background := TBackground.Init(R, #176)
  else begin
    Background.SetBounds(R);
  end;
end;

procedure TDesktop.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event); { Llama a TGroup.HandleEvent }
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmNext: FocusNext(False);
      cmPrev:
        if Valid(cmReleasedFocus) then
          Current.PutInFrontOf(Background); { Purgado '^' en referencias de clases }
    else
      Exit;
    end;
    ClearEvent(Event);
  end;
end;

procedure TDesktop.Store(var S: TStream);
begin
  inherited Store(S);
  PutSubViewPtr(S, Background);
  S.Write(TileColumnsFirst, SizeOf(TileColumnsFirst));
end;

procedure TDesktop.TileError;
begin
  { Stub de compatibilidad estructural }
end;

{ --- Funciones Auxiliares de Ordenamiento en Pascal Puro 32/64 bits --- }

function Tileable(P: TView): Boolean;
begin
  Result := (P.Options and ofTileable <> 0) and (P.State and sfVisible <> 0);
end;

function ISqr(X: Integer): Integer;
begin
  { Reemplazo seguro de la rutina ASM de 16 bits por Pascal puro optimizado }
  Result := Trunc(Sqrt(X));
end;

procedure MostEqualDivisors(N: Integer; var X, Y: Integer; FavorY: Boolean);
var
  I: Integer;
begin
  I := ISqr(N);
  if ((N mod I) <> 0) then
    if (N mod (I + 1)) = 0 then
      Inc(I);
  if I < (N div I) then
    I := N div I;

  if FavorY then
  begin
    X := N div I;
    Y := I;
  end
  else
  begin
    Y := N div I;
    X := I;
  end;
end;

{ --- Métodos de Posicionamiento de Ventanas --- }
type
  PDataFarTileCascade = ^TDataFarTileCascade;
  TDataFarTileCascade = record
    RR : TRect;
    RNum: Integer;
    RNumCols : Integer;
    RNumRows : Integer;
    RLeftOver: Integer;
  end;

  PDataFarTileCascadeCount = ^TDataFarTileCascadeCount;
  TDataFarTileCascadeCount = record
    pCount : PInteger;
    pLastView : PView;
  end;

  procedure DoCount(P: PView; DataTest : Pointer);
  var
    pData : PDataFarTileCascadeCount;
    pInt : PInteger;
  begin
    if Tileable(P) then
    begin
      pData := PDataFarTileCascadeCount(DataTest);
      pInt  := pData^.pCount;
      Inc(pInt^);            //Inc(CascadeNum);
      pData^.pLastView := P;  //LastView := P;
    end;
  end;

  procedure DoCountTileable(P: PView; DataTest : Pointer);
  var
    pData : PDataFarTileCascadeCount;
    pInt : PInteger;
  begin
    if Tileable(P) then
    begin
      pData := PDataFarTileCascadeCount(DataTest);
      pInt  := pData^.pCount;
      Inc(pInt^);  //Inc(NumTileable);
      pData^.pLastView := P;  //LastView := P;
    end;
  end;

  procedure DoCascade(P: PView; DataTest : Pointer);
  var
    NR: TRect;
    RDFC : PDataFarTileCascade;
  begin
    RDFC := PDataFarTileCascade(DataTest);
    if Tileable(P) and (RDFC.RNum >= 0) then
    begin
      NR.Copy(RDFC^.RR);
      Inc(NR.A.X, RDFC^.RNum);
      Inc(NR.A.Y, RDFC^.RNum);
      P.Locate(NR); { Acceso sin '^' }
      Dec(RDFC^.RNum);
    end;
  end;

  function DividerLoc(Lo, Hi, Num, Pos: Integer): Integer;
  begin
    { Reemplazo directo de LongDiv(LongMul(...)) por aritmética nativa de 32/64 bits }
    Result := ((Hi - Lo) * Pos) div Num + Lo;
  end;

  procedure CalcTileRect(Pos: Integer; var NR: TRect;
                                       PData: PDataFarTileCascade);
  var
    X, Y, D: Integer;
  begin
    D := (PData^.RNumCols - PData^.RLeftOver) * PData^.RNumRows;
    if Pos < D then
    begin
      X := Pos div PData^.RNumRows;
      Y := Pos mod PData^.RNumRows;
    end
    else begin
      X := (Pos - D) div (PData^.RNumRows + 1) + (PData^.RNumCols - PData^.RLeftOver);
      Y := (Pos - D) mod (PData^.RNumRows + 1);
    end;

    NR.A.X := DividerLoc(PData^.RR.A.X, PData^.RR.B.X, PData^.RNumCols, X);
    NR.B.X := DividerLoc(PData^.RR.A.X, PData^.RR.B.X, PData^.RNumCols, X + 1);

    if Pos >= D then
    begin
      NR.A.Y := DividerLoc(PData^.RR.A.Y, PData^.RR.B.Y, PData^.RNumRows + 1, Y);
      NR.B.Y := DividerLoc(PData^.RR.A.Y, PData^.RR.B.Y, PData^.RNumRows + 1, Y + 1);
    end
    else begin
      NR.A.Y := DividerLoc(PData^.RR.A.Y, PData^.RR.B.Y, PData^.RNumRows, Y);
      NR.B.Y := DividerLoc(PData^.RR.A.Y, PData^.RR.B.Y, PData^.RNumRows, Y + 1);
    end;
  end;


  procedure DoTile(P: PView; DataTest : Pointer);
  var
    TileRect: TRect;
    PData: PDataFarTileCascade;
  begin
    if Tileable(P) then
    begin
      PData := PDataFarTileCascade(DataTest);
      CalcTileRect(PData^.RNum, TileRect, PData); //CalcTileRect(TileNum, TileRect);
      P.Locate(TileRect);
      Dec(PData^.RNum); //Dec(TileNum);
    end;
  end;


procedure TDesktop.Cascade(var R: TRect);
var
  CascadeNum: Integer;
  LastView: TView;
  Min, Max: TPoint;
  RDataFarTileCascade: TDataFarTileCascade;
  RDataFarTileCascadeCount: TDataFarTileCascadeCount;
begin
  CascadeNum := 0;
  LastView := nil;

  FillChar(RDataFarTileCascade, SizeOf(TDataFarTileCascade), 0);
  RDataFarTileCascadeCount.pCount := @CascadeNum;
  RDataFarTileCascadeCount.pLastView := LastView;
  ForEach(@DoCount, @RDataFarTileCascadeCount);
  if CascadeNum > 0 then
  begin
    LastView := RDataFarTileCascadeCount.pLastView;
    LastView.SizeLimits(Min, Max);
    if (Min.X > R.B.X - R.A.X - CascadeNum) or
       (Min.Y > R.B.Y - R.A.Y - CascadeNum) then
      TileError
    else begin
      Dec(CascadeNum);
      Lock;
      RDataFarTileCascade.RR.Copy(R);
      RDataFarTileCascade.RNum := CascadeNum;

      ForEach(@DoCascade, @RDataFarTileCascade);
      R.Copy(RDataFarTileCascade.RR);
      Unlock;
    end;
  end;
end;

procedure TDesktop.Tile(var R: TRect);
var
  NumCols, NumRows, NumTileable, LeftOver, TileNum: Integer;
  RDataFarTileCascade: TDataFarTileCascade;
  RDataFarTileCascadeCount : TDataFarTileCascadeCount;
begin
  NumTileable := 0;
  FillChar(RDataFarTileCascade, SizeOf(TDataFarTileCascade), 0);
  RDataFarTileCascadeCount.pCount := @NumTileable;
  RDataFarTileCascadeCount.pLastView := nil;
  ForEach(@DoCountTileable, @RDataFarTileCascadeCount);
  if NumTileable > 0 then
  begin
    MostEqualDivisors(NumTileable, NumCols, NumRows, not TileColumnsFirst);
    if ((R.B.X - R.A.X) div NumCols = 0) or
       ((R.B.Y - R.A.Y) div NumRows = 0) then
    begin
      TileError;
    end
    else begin
      LeftOver := NumTileable mod NumCols;
      TileNum := NumTileable - 1;
      Lock;
      RDataFarTileCascade.RR.Copy(R);
      RDataFarTileCascade.RNum := TileNum;
      RDataFarTileCascade.RNumCols := NumCols;
      RDataFarTileCascade.RNumRows := NumRows;
      RDataFarTileCascade.RLeftOver:= LeftOver;
      ForEach(@DoTile, @RDataFarTileCascade);
      R.Copy(RDataFarTileCascade.RR);
      Unlock;
    end;
  end;
end;



{*******************************************************}
{ TProgram Implementation                               }
{*******************************************************}

constructor TProgram.Init;
var
  R: TRect;
begin
  Application := Self; { Asignación directa de la referencia de clase }
  InitScreen;
  R.Assign(0, 0, ScreenWidth, ScreenHeight);
  inherited Init(R); { Invoca al constructor base TGroup.Init }

  State := sfVisible + sfSelected + sfFocused + sfModal + sfExposed;
  Options := 0;
  Buffer := ScreenBuffer;
  CursorEnabled:= False;

  InitDesktop;
  InitStatusLine;
  InitMenuBar;

  if Desktop <> nil then Insert(Desktop);
  if StatusLine <> nil then Insert(StatusLine);
  if MenuBar <> nil then Insert(MenuBar);

  InitWindowsClipBoard;
end;

destructor TProgram.Done;
begin
  if Desktop <> nil then Desktop.Done;// .Free;    { Mutado al modelo de clases nativo }
  if MenuBar <> nil then MenuBar.Done;// .Free;
  if StatusLine <> nil then StatusLine.Done;// .Free;
  Application := nil;
  ParentView:= nil;
  inherited Done;
end;

function TProgram.CanMoveFocus: Boolean;
begin
  Result := Desktop.Valid(cmReleasedFocus);
end;

function TProgram.ExecuteDialog(P: PDialog; Data: Pointer): Word;
var
  C: Word;
begin
  Result := cmCancel;
  if ValidView(P) <> nil then
  begin
    if Data <> nil then P.SetData(Data^);

    { --- ASEGURA VISUALIZACIÓN MODAL --- }
    Redraw;

    C := Desktop.ExecView(P);
    if (C <> cmCancel) and (Data <> nil) then P.GetData(Data^);
    P.Done;
    Result := C;
    Message(Desktop, evBroadcast, vmShadowRepaint, nil);
    Redraw;
  end;
end;

procedure TProgram.GetEvent(var Event: TEvent);
var
  PView: TView;
  IsMouseInStatus: Boolean;
begin

  if Event.Command = cmResizeConsole then
  begin
    //ReSizeConsole;
    ClearEvent(Event);
    Event.Command := cmValid;
  end;

  ProcessPostEvents;
  if Pending.What <> evNothing then
  begin
    Event := Pending;
    Pending.What := evNothing;
  end
  else begin
    GetMouseEvent(Event);
    if Event.What = evNothing then
    begin
      GetKeyEvent(Event);
      if Event.What = evNothing then
      begin
        ReSizeConsole;
        CheckRestoreShadow;
        Idle;
      end;
    end;
  end;

  if StatusLine <> nil then
  begin
    { Evaluamos si el evento requiere al StatusLine }
    if (Event.What and evKeyDown <> 0) then
      StatusLine.HandleEvent(Event)
    else if (Event.What and evMouseDown <> 0) then
    begin
      { Desenrollamos el comportamiento de FirstThat para ContainsMouse de forma lineal }
      IsMouseInStatus := False;

      { Comenzamos el recorrido desde la primera vista del grupo (heredado de TGroup) }
      PView := First;
      while PView <> nil do
      begin
        { Condición original de ContainsMouse trasladada de forma segura }
        if (PView.State and sfVisible <> 0) and PView.MouseInView(Event.Where) then
        begin
          if PView = StatusLine then
            IsMouseInStatus := True;
          Break; { Encontró la vista superior bajo el mouse }
        end;
        PView := PView.Next; { Avanza por la lista enlazada plana de sub-vistas }
        if PView = First then
          Break;
      end;

      if IsMouseInStatus then
        StatusLine.HandleEvent(Event);
    end;
  end;
end;

function TProgram.GetPalette: PPalette;
const
  { Mapeo estricto a las matrices de AnsiChar de las paletas de la aplicación }
  P: array[apColor..apMonochrome] of Pointer = (@CAppColor, @CAppBlackWhite, @CAppMonochrome);
begin
  Result := P[AppPalette];
end;

procedure TProgram.InitScreen;
begin
  if Lo(ScreenMode) <> smMono then
  begin
    if (ScreenMode and smFont8x8) <> 0 then
      ShadowSize.X := 1
    else
      ShadowSize.X := 2;
    ShadowSize.Y := 1;
    ShowMarkers := False;
    if Lo(ScreenMode) = smBW80 then
      AppPalette := apBlackWhite
    else
      AppPalette := apColor;
  end
  else begin
    ShadowSize.X := 0;
    ShadowSize.Y := 0;
    ShowMarkers := True;
    AppPalette := apMonochrome;
  end;
end;

procedure TProgram.InitDesktop;
var
  R: TRect;
begin
  GetExtent(R);
  Inc(R.A.Y);
  Dec(R.B.Y);
  { Asignación e instanciación directa de la clase moderna TDesktop }
  Desktop := TDesktop.Init(R);
end;

procedure TProgram.InitMenuBar;
var
  R: TRect;
begin
  GetExtent(R);
  R.B.Y := R.A.Y + 1;
  { Instanciación nativa de la clase TMenuBar (que hereda de TMenuView) }
  MenuBar := TMenuBar.Init(R, nil);
end;

procedure TProgram.InitStatusLine;
var
  R: TRect;
begin
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  { Instanciación nativa de la clase TStatusLine con las estructuras packed records de soporte }
  StatusLine := TStatusLine.Init(R,
    NewStatusDef(0, $FFFF,
      NewStatusKey('~Alt-X~ Exit', kbAltX, cmQuit,
        StdStatusKeys(nil)), nil));
end;

procedure TProgram.InitWindowsClipBoard;
begin
  { If the Windows clipboard is required, this method must be overridden }
end;

procedure TProgram.HandleEvent(var Event: TEvent);
var
  C: AnsiChar;
begin
 if Event.What = evKeyDown then
  begin
    C := GetAltChar(Event.KeyCode);
    if (C >= '1') and (C <= '9') then
    begin
      { Message se despacha de forma directa hacia la referencia de la clase Desktop }
      if Message(Desktop, evBroadcast, cmSelectWindowNum, Pointer(NativeInt(Byte(C) - $30))) <> nil then
        ClearEvent(Event);
    end;
  end;

  inherited HandleEvent(Event); { Invoca nativamente a TGroup.HandleEvent }

  if Event.What = evCommand then
  begin
    if Event.Command = cmQuit then
    begin
      EndModal(cmQuit);
      ClearEvent(Event);
    end;
  end;
end;

procedure TProgram.Idle;
const
  GUARD_CPU_TIME = 41;  //41 == 24 CPS
begin
  if StatusLine <> nil then
  begin
    if MenuBar <> nil  then
      StatusLine.Update(MenuBar)
    else
      StatusLine.Update;
  end;

  if CommandSetChanged then
  begin
    Message(Self, evBroadcast, cmCommandSetChanged, nil);
    CommandSetChanged := False;
  end;

  if winclpb.GetClipWin <> nil then
    DRIVERS.WindowsaQueue;

  // --- ACTUALIZACIÓN DINÁMICA DE HARDWARE ---
  if not DRIVERS.GetStateMaxSpeed then
    WaitTime(GUARD_CPU_TIME); //guard cpu time
  Redraw;
end;

procedure TProgram.PutEvent(var Event: TEvent);
begin
  Pending := Event;
end;

procedure TProgram.Run;
begin
  Execute; { Llama al método virtual heredado que inicia el bucle de eventos general }
end;

function TProgram.InsertWindow(P: PWindow): PWindow;
begin
  Result := nil;
  if ValidView(P) <> nil then
  begin
    if CanMoveFocus then
    begin
      Desktop.Insert(P); { Inserción directa de la referencia de la clase }
      Result := P;
    end
    else
    begin
      P.Done;// .Free; { Gestión VCL moderna: reemplaza a Dispose(P, Done) }
    end;
  end;
end;

procedure TProgram.OutOfMemory;
begin
  { Virtual vacío en la base de la arquitectura Borland, }
  { diseñado para ser sobreescrito por la aplicación cliente si se desea. }
end;

procedure TProgram.SetScreenMode(Mode: Word);
var
  R: TRect;
begin
  HideMouse;
  SetVideoMode(Mode);

  { Sincronizado con la unit Memory.pas compatible con 32/64 bits que acabamos de blindar }
  DoneMemory;
  InitMemory;

  InitScreen;
  Buffer := ScreenBuffer;
  R.Assign(0, 0, ScreenWidth, ScreenHeight);
  ChangeBounds(R); { Notifica el cambio geométrico a la terminal }
  ShowMouse;
end;

function TProgram.ValidView(P: TView): TView;
begin
  Result := nil;
  if P <> nil then
  begin
    { Cambiado LowMemory a función directa sincrónica con Memory.pas }
    if LowMemory then
    begin
      P.Done;// .Free; { Liberación segura estilo Delphi }
      OutOfMemory;
      Exit;
    end;

    { cmValid es una constante de Views.pas }
    if not P.Valid(cmValid) then
    begin
      P.Done; // .Free;
      Exit;
    end;
    Result := P;
  end;
end;

procedure TProgram.Redraw;
begin
  //Exit;
  if ScreenBuffer = nil then Exit;

  inherited Draw;
  Drivers.UpdateScreenRect(0, 0, ScreenWidth - 1, ScreenHeight - 1);

  if not IsDesktopVisible then
  begin
    IsDesktopVisible := True;
    Message(Self, evBroadcast, vmUpdate, nil);
  end;
end;

procedure TProgram.ShowCursor(Enable : Boolean);
begin
  CursorEnabled := Enable;
  if CursorIsShow <> CursorEnabled then
    ShowHideCursor(CursorEnabled);
end;

procedure TProgram.ReSizeConsole;
var
  R: TRect;
begin
  DRIVERS.IsConsoleResizing := ReSizeScreen;
  if DRIVERS.IsConsoleResizing then
  begin
    try
      ResetScreenBuffer;
      HideMouse;
      R.Assign(0, 0, ScreenWidth, ScreenHeight);
      ChangeBounds(R);
      ShowMouse;
      Buffer := ScreenBuffer;
    finally
      BackGroundScreen;
      ShowCursor(CursorEnabled);
    end;
  end;
end;

procedure TProgram.CheckRestoreShadow;
begin
  if IsRestoring then
  begin
    Inc(RestoreCount);
    IsRestoring := RestoreCount < 2;
  end;
end;

procedure TProgram.UpdateClipboardWin;
begin
  inherited UpdateClipboardWin;
end;

procedure TProgram.ProcessPostEvents;
var
  P : PPostEvent;
  P1: PPostEvent;
begin
  if DRIVERS.IsConsoleResizing then Exit;
  while Views.ListPostEvent.Count > 0 do
  begin
    P := Views.ListPostEvent.At(0);
    P1 := TPostEvent.Init(P);
    Views.ListPostEvent.AtFree(0);
    P1.ProcessEvent;
    P1.Done;
  end;
end;


{*******************************************************}
{ TApplication Implementation                           }
{*******************************************************}

constructor TApplication.Init;
begin
  InitMemory;
  InitVideo;
  InitEvents;
  InitSysError;
  InitHistory;
  inherited Init; { Invoca nativamente a TProgram.Init }

  ShowHideCursor(False);
  SetTitleApp(DefaultAppTitle);
end;

destructor TApplication.Done;
begin
  ShowHideCursor(True);
  inherited Done; { Destrucción en cascada de la jerarquía de TProgram }
  DoneHistory;
  DoneSysError;
  DoneEvents;
  DoneVideo;
  DoneMemory;
end;

procedure TApplication.Cascade;
var
  R: TRect;
begin
  GetTileRect(R);
  if Desktop <> nil then
    Desktop.Cascade(R); { Acceso directo de clase sin '^' }
end;

procedure TApplication.DosShell;
begin
  if Desktop <> nil then
    OpenOSShellEmulator
  else begin
    DoneSysError;
    DoneEvents;
    DoneVideo;
    DoneDosMem;
    WriteShellMsg;

    { En Delphi para Windows Consola moderno, SwapVectors y Exec de la unidad Dos }
    { clásica se mapean mediante llamadas al sistema o CreateProcess/WinExec. }
    { Mantenemos la estructura nativa asumiendo tus envoltorios del sistema. }
    // SwapVectors;
    // Exec(GetEnv('COMSPEC'), '');
    // SwapVectors;
    OBJECTS.WaitTime(1500);


    InitDosMem;
    InitVideo;
    InitEvents;
    InitSysError;
    ShowHideCursor(False);
    Redraw; { Redibuja todo el entorno gráfico de la aplicación }
  end;
end;

procedure TApplication.GetTileRect(var R: TRect);
begin
  Desktop.GetExtent(R);
end;

procedure TApplication.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event); { Delega a TProgram.HandleEvent }
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmTile: Tile;
      cmCascade: Cascade;
      cmDosShell: DosShell;
    else
      Exit;
    end;
    ClearEvent(Event);
  end;
end;

procedure TApplication.Tile;
var
  R: TRect;
begin
  GetTileRect(R);
  if Desktop <> nil then
    Desktop.Tile(R);
end;

procedure TApplication.EnableWindowsClipboard;
var
  AClipWin : TWinTVClpb;
begin
  AClipWin := winclpb.GetClipWin;
  if AClipWin = nil then
  begin
    AClipWin := TWinTVClpb.Init;
    winclpb.SetClipWin(AClipWin);
  end;
  if AClipWin <> nil then
    AClipWin.SetTVClipboard(Self);
end;

procedure TApplication.MaximizeScreen;
begin
  MaximizeConsole;
  ReSizeConsole;
end;

procedure TApplication.WriteShellMsg;
begin
  { Imprime en la consola respetando el set de caracteres OEM }
  GotoXY(0, 0);
  PrintStr('To implement it, use the OSSHELL unit....');
end;

procedure TApplication.SetTitleApp(ATitle : ShortString);
begin
  if ATitle = '' then
    Self.TitleApp := 'NONAME'
  else
    Self.TitleApp := ATitle;

  setConsoleName(Self.TitleApp);
end;

function TApplication.getTitleApp : shortString;
begin
  Result := Self.TitleApp;
end;

procedure TApplication.OpenOSShellEmulator;
var
  R: objects.TRect;
  OSTerminal: POSShellEmulated;
begin
  R.Assign(0, 0, 72, 20);
  OSTerminal := TOSShellEmulated.Init(R, '<OS Shell - Turbo Vision DOS Emulator>');
  OSTerminal.Options := OSTerminal.Options or ofCentered;
  InsertWindow(OSTerminal);
end;


{*******************************************************}
{ Standard Menus and Status Lines Global Routines       }
{*******************************************************}

function StdStatusKeys(Next: PStatusItem): PStatusItem;
begin
  { Estructuras packed record dinámicas, conservan la sintaxis nativa }
  Result :=
    NewStatusKey('', kbAltX, cmQuit,
      NewStatusKey('', kbF10, cmMenu,
        NewStatusKey('', kbAltF3, cmClose,
          NewStatusKey('', kbF5, cmZoom,
            NewStatusKey('', kbCtrlF5, cmResize,
              NewStatusKey('', kbF6, cmNext,
                NewStatusKey('', kbShiftF6, cmPrev,
                  Next)))))));
end;

function StdFileMenuItems(Next: PMenuItem): PMenuItem;
begin
  Result :=
    NewItem('~N~ew', '', kbNoKey, cmNew, hcNew,
      NewItem('~O~pen...', 'F3', kbF3, cmOpen, hcOpen,
        NewItem('~S~ave', 'F2', kbF2, cmSave, hcSave,
          NewItem('S~a~ve as...', '', kbNoKey, cmSaveAs, hcSaveAs,
            NewItem('Save a~l~l', '', kbNoKey, cmSaveAll, hcSaveAll,
              NewLine(
                NewItem('~C~hange dir...', '', kbNoKey, cmChangeDir, hcChangeDir,
                  NewItem('~D~OS shell', '', kbNoKey, cmDosShell, hcDosShell,
                    NewItem('E~x~it', 'Alt+X', kbAltX, cmQuit, hcExit,
                      Next)))))))));
end;

function StdEditMenuItems(Next: PMenuItem): PMenuItem;
begin
  Result :=
    NewItem('~U~ndo', '', kbAltBack, cmUndo, hcUndo,
      NewLine(
        NewItem('Cu~t~', 'Shift+Del', kbShiftDel, cmCut, hcCut,
          NewItem('~C~opy', 'Ctrl+Ins', kbCtrlIns, cmCopy, hcCopy,
            NewItem('~P~aste', 'Shift+Ins', kbShiftIns, cmPaste, hcPaste,
              NewItem('C~l~ear', 'Ctrl+Del', kbCtrlDel, cmClear, hcClear,
                Next))))));
end;

function StdWindowMenuItems(Next: PMenuItem): PMenuItem;
begin
  Result :=
    NewItem('~T~ile', '', kbNoKey, cmTile, hcTile,
      NewItem('C~a~scade', '', kbNoKey, cmCascade, hcCascade,
        NewItem('Cl~o~se all', '', kbNoKey, cmCloseAll, hcCloseAll,
          NewLine(
            NewItem('~S~ize/Move', 'Ctrl+F5', kbCtrlF5, cmResize, hcResize,
              NewItem('~Z~oom', 'F5', kbF5, cmZoom, hcZoom,
                NewItem('~N~ext', 'F6', kbF6, cmNext, hcNext,
                  NewItem('~P~revious', 'Shift+F6', kbShiftF6, cmPrev, hcPrev,
                    NewItem('~C~lose', 'Alt+F3', kbAltF3, cmClose, hcClose,
                      Next)))))))));
end;

{*******************************************************}
{ App registration procedure                            }
{*******************************************************}

const
  RBackground: TStreamRec = (
    ObjType: 30;
    VmtLink: 0; //Ofs(TypeOf(TBackground)^);
    Load: @TBackground.Load;
    Store: @TBackground.Store;
    Next: nil);

const
  RDesktop: TStreamRec = (
    ObjType: 31;
    VmtLink: 0; //Ofs(TypeOf(TDesktop)^);
    Load: @TDesktop.Load;
    Store: @TDesktop.Store;
    Next: nil);



procedure RegisterApp;
begin
  Application:= nil;
  Desktop:= nil;
  StatusLine:= nil;
  MenuBar:= nil;
  IsDesktopVisible := False;
  AppPalette:= apColor;
  Pending.What := evNothing;

  RBackground.VmtLink := NativeInt(TBackground);
  RDesktop.VmtLink := NativeInt(TDesktop);

  RegisterType(RBackground);
  RegisterType(RDesktop);
end;

initialization
  RegisterApp;


end.



