{ ******************************************************* }
{ }
{ Turbo Pascal Version 7.0 }
{ Turbo Vision Unit }
{ }
{ Copyright (c) 1992 Borland International }
{ }
{ ******************************************************* }

unit DIALOGS;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views, Validate;

const

  { Color palettes }

  CGrayDialog: shortString = #32#33#34#35#36#37#38#39#40#41#42#43#44#45#46#47 +
    #48#49#50#51#52#53#54#55#56#57#58#59#60#61#62#63;

  CBlueDialog: shortString = #64#65#66#67#68#69#70#71#72#73#74#75#76#77#78#79 +
    #80#81#82#83#84#85#86#87#88#89#90#91#92#92#94#95;

  CCyanDialog: shortString = #96#97#98#99#100#101#102#103#104#105#106#107#108 +
    #109#110#111#112#113#114#115#116#117#118#119#120 +
    #121#122#123#124#125#126#127;

  // CDialog     = CGrayDialog;

  // son válidos si owner es TDialog
  CStaticText: shortString = #6;
  CLabel: shortString = #7#8#9#9;
  CButton: shortString = #10#11#12#13#14#14#14#15;
  CCluster: shortString = #16#17#18#18#31;
  CClusterCyan: shortString = #8#3#4#4#31;
  CInputLine: shortString = #19#19#20#21;
  CHistory: shortString = #22#23;
  CHistoryWindow: shortString = #19#19#21#24#25#19#20;
  CHistoryViewer: shortString = #6#6#7#6#6;

  // son válidos si owner es TWindow
  CInputLineOnWindow: shortString = #3#3#5#6;
  CLabelOnWindow: shortString = #3#3#3#3; // #4#2#2#5#5#0;

  { TDialog palette entires }

  dpBlueDialog = 0;
  dpCyanDialog = 1;
  dpGrayDialog = 2;

  { TButton flags }

  bfNormal = $00;
  bfDefault = $01;
  bfLeftJust = $02;
  bfBroadcast = $04;
  bfGrabFocus = $08;

  { TMultiCheckboxes flags }
  { hibyte = number of bits }
  { lobyte = bit mask }

  cfOneBit = $0101;
  cfTwoBits = $0203;
  cfFourBits = $040F;
  cfEightBits = $08FF;

  RDialogObjType : DWord = 10;

type
  TDialog = class; // probado
  TInputLine = class; // probado
  TButton = class; // probado
  TCluster = class;  //probado
  TRadioButtons = class; //probado
  TCheckBoxes = class; // probado
  TMultiCheckBoxes = class; //probado
  TListBox = class; // probado
  TStaticText = class; // probado
  TParamText = class; //probado
  TLabel = class; // probado
  THistoryViewer = class; //probado
  THistoryWindow = class; //probado
  THistory = class; //probado

  PDialog = TDialog;
  PInputLine = TInputLine;
  PButton = TButton;
  PCluster = TCluster;
  PRadioButtons = TRadioButtons;
  PCheckBoxes = TCheckBoxes;
  PMultiCheckBoxes = TMultiCheckBoxes;
  PListBox = TListBox;
  PStaticText = TStaticText;
  PParamText = TParamText;
  PLabel = TLabel;
  PHistoryViewer = THistoryViewer;
  PHistoryWindow = THistoryWindow;
  PHistory = THistory;

  { TDialog object }

  { Palette layout }
  { 1 = Frame passive }
  { 2 = Frame active }
  { 3 = Frame icon }
  { 4 = ScrollBar page area }
  { 5 = ScrollBar controls }
  { 6 = StaticText }
  { 7 = Label normal }
  { 8 = Label selected }
  { 9 = Label shortcut }
  { 10 = Button normal }
  { 11 = Button default }
  { 12 = Button selected }
  { 13 = Button disabled }
  { 14 = Button shortcut }
  { 15 = Button shadow }
  { 16 = Cluster normal }
  { 17 = Cluster selected }
  { 18 = Cluster shortcut }
  { 19 = InputLine normal text }
  { 20 = InputLine selected text }
  { 21 = InputLine arrows }
  { 22 = History arrow }
  { 23 = History sides }
  { 24 = HistoryWindow scrollbar page area }
  { 25 = HistoryWindow scrollbar controls }
  { 26 = ListViewer normal }
  { 27 = ListViewer focused }
  { 28 = ListViewer selected }
  { 29 = ListViewer divider }
  { 30 = InfoPane }
  { 31 = Cluster disabled }
  { 32 = Reserved }

  TDialog = class(TWindow)
    constructor Init(var Bounds: TRect; ATitle: TTitleStr); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette: PPalette; override;
    procedure SetBounds(var Bounds: TRect); override;
    procedure HandleEvent(var Event: TEvent); override;
    function Valid(Command: Word): Boolean; override;
  end;

  { TSItem and PSItem: It is now in objects.pas }

  { TInputLine class }

  { Palette layout }
  { 1 = Passive }
  { 2 = Active }
  { 3 = Selected }
  { 4 = Arrows }

  TInputLine = class(TView)
    MaxLen: Integer;
    CurPos: Integer;
    FirstPos: Integer;
    SelStart: Integer;
    SelEnd: Integer;
    Validator: PValidator;
    EnterPressed: Boolean;
    constructor Init(var Bounds: TRect; AMaxLen: Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function DataSize: DWord; override;
    procedure Draw; override;
    procedure GetData(var Rec); override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure SelectAll(Enable: Boolean);
    procedure SetData(var Rec); override;
    procedure ChangeDataInput(const NewData: shortString); virtual;
    function GetDataInput: shortString; virtual;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure SetCursor(X, Y: Integer); override;
    procedure SetValidator(AValid: PValidator);
    procedure Store(var S: TStream); override;
    function Valid(Command: Word): Boolean; override;
  private
    Data: PString;
    function CanScroll(Delta: Integer): Boolean;
  end;

  { TButton class }

  { Palette layout }
  { 1 = Normal text }
  { 2 = Default text }
  { 3 = Selected text }
  { 4 = Disabled text }
  { 5 = Normal shortcut }
  { 6 = Default shortcut }
  { 7 = Selected shortcut }
  { 8 = Shadow }

  TButton = class(TView)
    Command: Word;
    Flags: Byte;
    AmDefault: Boolean;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr; ACommand: Word;
      AFlags: Word); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Draw; override;
    procedure DrawState(Down: Boolean);
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure MakeDefault(Enable: Boolean);
    procedure Press; virtual;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure Store(var S: TStream); override;
    procedure SetTitle(newTitle: shortString); virtual;
    function GetTitle: shortString; virtual;
  private
    Title: PString;
    ButtonIsPressed: Boolean;
  end;

  { TCluster }

  { Palette layout }
  { 1 = Normal text }
  { 2 = Selected text }
  { 3 = Normal shortcut }
  { 4 = Selected shortcut }
  { 5 = Disabled text }

  TCluster = class(TView)
    Value: LongInt;
    Sel: Integer;
    EnableMask: LongInt;
    Strings: TStringCollection;
    constructor Init(var Bounds: TRect; AStrings: PSItem); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function ButtonState(Item: Integer): Boolean;
    function DataSize: DWord; override;
    procedure DrawBox(const Icon: shortString; Marker: ansichar);
    procedure DrawMultiBox(const Icon, Marker: shortString);
    procedure GetData(var Rec); override;
    function GetHelpCtx: Word; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    function Mark(Item: Integer): Boolean; virtual;
    function MultiMark(Item: Integer): Byte; virtual;
    procedure Press(Item: Integer); virtual;
    procedure MovedTo(Item: Integer); virtual;
    procedure SetButtonState(AMask: LongInt; Enable: Boolean);
    procedure SetData(var Rec); override;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure Store(var S: TStream); override;
  private
    function Column(Item: Integer): Integer;
    function FindSel(P: TPoint): Integer;
    function Row(Item: Integer): Integer;
  end;

  { TRadioButtons }

  { Palette layout }
  { 1 = Normal text }
  { 2 = Selected text }
  { 3 = Normal shortcut }
  { 4 = Selected shortcut }

  TRadioButtons = class(TCluster)
    destructor Done; override;
    procedure Draw; override;
    function Mark(Item: Integer): Boolean; override;
    procedure MovedTo(Item: Integer); override;
    procedure Press(Item: Integer); override;
    procedure SetData(var Rec); override;
  end;

  { TCheckBoxes }

  { Palette layout }
  { 1 = Normal text }
  { 2 = Selected text }
  { 3 = Normal shortcut }
  { 4 = Selected shortcut }

  TCheckBoxes = class(TCluster)
    destructor Done; override;
    procedure Draw; override;
    function Mark(Item: Integer): Boolean; override;
    procedure Press(Item: Integer); override;
  end;

  { TMultiCheckBoxes }

  { Palette layout }
  { 1 = Normal text }
  { 2 = Selected text }
  { 3 = Normal shortcut }
  { 4 = Selected shortcut }

  TMultiCheckBoxes = class(TCluster)
    SelRange: Byte;
    Flags: Word;
    States: PString;
    constructor Init(var Bounds: TRect; AStrings: PSItem; ASelRange: Byte;
      AFlags: Word; const AStates: shortString); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function DataSize: DWord; override;
    procedure Draw; override;
    procedure GetData(var Rec); override;
    function MultiMark(Item: Integer): Byte; override;
    procedure Press(Item: Integer); override;
    procedure SetData(var Rec); override;
    procedure Store(var S: TStream); override;
  end;

  { TListBox }

  { Palette layout }
  { 1 = Active }
  { 2 = Inactive }
  { 3 = Focused }
  { 4 = Selected }
  { 5 = Divider }

  PListBoxRec = ^TListBoxRec;
  TListBoxRec = record
    List: PCollection;
    Selection: Integer;
  end;

  TListBox = class(TListViewer)
    List: PCollection;
    constructor Init(var Bounds: TRect; ANumCols: Word; AScrollBar: PScrollBar);
      reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function DataSize: DWord; override;
    procedure GetData(var Rec); override;
    function GetText(Item: Integer; MaxLen: Integer): shortString; override;
    procedure NewList(AList: PCollection); virtual;
    procedure SetData(var Rec); override;
    procedure Store(var S: TStream); override;
  end;

  { TStaticText }

  { Palette layout }
  { 1 = Text }

  //

  TStaticText = class(TView)
    constructor Init(var Bounds: TRect; const AText: shortString); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure GetText(var S: shortString); virtual;
    procedure SetText(S: shortString; const ConvertChar : Boolean = True); virtual;
    procedure Store(var S: TStream); override;
  private
    Text: PString;
  end;

  { TParamText }

  { Palette layout }
  { 1 = Text }

  TParamText = class(TStaticText)
    ParamCount: Integer;
    ParamList: Pointer;
    constructor Init(var Bounds: TRect; const AText: shortString;
      AParamCount: Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function DataSize: DWord; override;
    procedure GetText(var S: shortString); override;
    procedure SetData(var Rec); override;
    function GetUnformattedText : shortString;
    procedure Store(var S: TStream); override;
  end;

  { TLabel }

  { Palette layout }
  { 1 = Normal text }
  { 2 = Selected text }
  { 3 = Normal shortcut }
  { 4 = Selected shortcut }

  TLabel = class(TStaticText)
    Link: PView;
    Light: Boolean;
    constructor Init(var Bounds: TRect; const AText: shortString; ALink: PView);
      reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Store(var S: TStream); override;
  end;

  { THistoryViewer }

  { Palette layout }
  { 1 = Active }
  { 2 = Inactive }
  { 3 = Focused }
  { 4 = Selected }
  { 5 = Divider }

  THistoryViewer = class(TListViewer)
    HistoryId: Word;
    constructor Init(var Bounds: TRect; AHScrollBar, AVScrollBar: PScrollBar;
      AHistoryId: Word); reintroduce;
    destructor Done; override;
    function GetPalette: PPalette; override;
    function GetText(Item: Integer; MaxLen: Integer): shortString; override;
    procedure HandleEvent(var Event: TEvent); override;
    function HistoryWidth: Integer;
  end;

  { THistoryWindow }

  { Palette layout }
  { 1 = Frame passive }
  { 2 = Frame active }
  { 3 = Frame icon }
  { 4 = ScrollBar page area }
  { 5 = ScrollBar controls }
  { 6 = HistoryViewer normal text }
  { 7 = HistoryViewer selected text }

  THistoryWindow = class(TWindow)
    Viewer: PListViewer;
    constructor Init(var Bounds: TRect; HistoryId: Word); reintroduce;
    destructor Done; override;
    function GetPalette: PPalette; override;
    function GetSelection: shortString; virtual;
    procedure InitViewer(HistoryId: Word); virtual;
  end;

  { THistory }

  { Palette layout }
  { 1 = Arrow }
  { 2 = Sides }

  THistory = class(TView)
    Link: PInputLine;
    HistoryId: Word;
    AddRecToHistory : Boolean;
    constructor Init(var Bounds: TRect; ALink: PInputLine; AHistoryId: Word);
      reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    function InitHistoryWindow(var Bounds: TRect): PHistoryWindow; virtual;
    procedure RecordHistory(const S: shortString); virtual;
    procedure Store(var S: TStream); override;
    procedure setEnableKbEnter(Enable: Boolean);
  private
    EnableKbEnter: Boolean;
  end;

  { SItem routines }

function NewSItem(const Str: shortString; ANext: PSItem): PSItem;

{ Dialogs registration procedure }


implementation

uses system.SysUtils, Memory, HistList, Menus, App, winclpb;

  { Utility functions }

  { --- Funciones Utilitarias en Pascal Puro --- }

const
  cmCopyIL = 700;
  cmCutIL  = 701;
  cmPasteIL= 702;

var
  ACntlMenu : PMenu;

function OpenMenuPopUp(Cntl : PView) : Word;
var
  MenuPopUp : PMenuPopup;
  ILine     : PInputLine;
  R         : TRect;
  P1, P2    : TPoint;
  EnableMenu: Boolean;
begin
  Result := cmValid;
  if Cntl = nil then Exit;
  if Cntl is PInputLine then
  begin
    ILine := PInputLine(Cntl);
    EnableMenu := ILine.SelStart <> ILine.SelEnd;
    ACntlMenu^.Items^.Disabled       := not EnableMenu;
    ACntlMenu^.Items^.Next^.Disabled := not EnableMenu;

    EnableMenu := WinClipboard.HasFormat(1);
    ACntlMenu^.Items^.Next^.Next^.Next.Disabled := not EnableMenu;

    Cntl.Owner.SetState(sfShadow, False);
    ACntlMenu^.Default := ACntlMenu^.Items;

    P1.X := Cntl.Origin.X + 1;
    P1.Y := Cntl.Origin.Y + Cntl.Size.Y; // + 1;
    P2.X := P1.X + 20;
    P2.Y := P1.Y + 5;

    R.Assign(P1, P2);

    Cntl.Owner.MakeGlobalRect(R, R);
    MenuPopUp := TMenuPopup.Init(R, ACntlMenu);
    Result := Desktop.ExecView(MenuPopUp);
    MenuPopUp.Done;
    Cntl.Owner.SetState(sfShadow, True);
  end;
end;



function Max(A, B: Integer): Integer;
begin
  if A > B then
    Result := A
  else
    Result := B;
end;

function NewSItem(const Str: shortString; ANext: PSItem): PSItem;
var
  Item: PSItem;
begin
  Memory.NewBuffer(Pointer(Item), SizeOf(TSItem));
  if Item <> nil then
  begin
    Item^.Value := Objects.NewStr(Str);
    Item^.Next := ANext;
  end;
  Result := Item;
end;

{ ******************************************************* }
{ TDialog Implementation }
{ ******************************************************* }

constructor TDialog.Init(var Bounds: TRect; ATitle: TTitleStr);
begin
  { wnNoNumber es una constante de Views.pas. Invocamos TWindow.Init nativo }
  inherited Init(Bounds, ATitle, wnNoNumber);
  Options := Options or ofVersion20;
  GrowMode := 0;
  Flags := wfMove or wfClose;
  Palette := dpGrayDialog;
end;

constructor TDialog.Load(var S: TStream);
begin
  inherited Load(S);
  if (Options and ofVersion) = ofVersion10 then
  begin
    Palette := dpGrayDialog;
    Inc(Options, ofVersion20);
  end;
end;

destructor TDialog.Done;
begin
  inherited Done;
end;

function TDialog.GetPalette: PPalette;
const
  P: array [dpBlueDialog .. dpGrayDialog] of Pointer = (@CBlueDialog,
    @CCyanDialog, @CGrayDialog);
begin
  Result := P[Palette];
end;

procedure TDialog.SetBounds(var Bounds: TRect);
var
  R: TRect;
begin
  if Self.CanReSizeView then
  begin
    inherited SetBounds(Bounds);
    if Frame <> nil then
    begin
      GetExtent(R);
      Frame.SetBounds(R);
    end;
  end;
end;

procedure TDialog.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event); { Delega nativamente a TWindow.HandleEvent }
  case Event.What of
    evKeyDown:
      case Event.KeyCode of
        kbEsc:
          begin
            Event.What := evCommand;
            Event.Command := cmCancel;
            Event.InfoPtr := nil;
            PutEvent(Event);
            ClearEvent(Event);
          end;
        kbEnter:
          begin
            Event.What := evBroadcast;
            Event.Command := cmDefault;
            Event.InfoPtr := nil;
            PutEvent(Event);
            ClearEvent(Event);
          end;
      end;
    evCommand:
      begin
        case Event.Command of
          cmOk, cmCancel, cmYes, cmNo:
            if (State and sfModal) <> 0 then
            begin
              EndModal(Event.Command);
              ClearEvent(Event);
            end;
        end;
      end;
    evBroadcast:
      begin
        case Event.Command of
          vmUpdate:
            begin
              if IsDesktopVisible then
              begin
                if Self.Owner <> nil then
                  Message(Self.Owner, evBroadcast, vmShadowRepaint, nil);
              end;
            end;
        end;
      end;
  end;
end;

function TDialog.Valid(Command: Word): Boolean;
begin
  if Command = cmCancel then
    Result := True
  else
    Result := inherited Valid(Command); { Delega a TGroup.Valid nativo }
end;

{ ******************************************************* }
{ TInputLine Implementation (Parte 1) }
{ ******************************************************* }

constructor TInputLine.Init(var Bounds: TRect; AMaxLen: Integer);
var
  ACount : Integer;
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  SetState(sfCursorVis, getStateKeyIns);
  SetState(sfCursorIns, not getStateKeyIns);
  Options := Options or (ofSelectable or ofFirstClick or ofVersion20);

  { Asignación dinámica en el Heap del ShortString estructural }
  MaxLen := AMaxLen;
  Data := Objects.NewStr(255, ACount);
  //Data := Objects.NewStr(AMaxLen, MaxLen);
  if Data <> nil then
    Data^ := '';

  Validator := nil;
end;

constructor TInputLine.Load(var S: TStream);
var
  LenByte: Byte;
  VerV   : Boolean;
  ACount : Integer;
begin
  inherited Load(S);

  if not Objects.isWin16 then
  begin
    S.Read(MaxLen, SizeOf(Integer));
    S.Read(CurPos, SizeOf(Integer));
    S.Read(FirstPos, SizeOf(Integer));
    S.Read(SelStart, SizeOf(Integer));
    S.Read(SelEnd, SizeOf(Integer));
  end
  else
  begin
    MaxLen := 0;
    CurPos := 0;
    FirstPos := 0;
    SelStart := 0;
    SelEnd := 0;
    S.Read(MaxLen, SizeOf(smallInt));
    S.Read(CurPos, SizeOf(smallInt));
    S.Read(FirstPos, SizeOf(smallInt));
    S.Read(SelStart, SizeOf(smallInt));
    S.Read(SelEnd, SizeOf(smallInt));
  end;

  //Data := Objects.NewStr(MaxLen, MaxLen);
  Data := Objects.NewStr(255, ACount);
  if Data <> nil then
  begin
    S.Read(LenByte, 1);
    Data^[0] := ansichar(LenByte);
    if LenByte > 0 then
      S.Read(Data^[1], LenByte);
  end;

  Validator := nil;
  S.Read(VerV, SizeOf(Boolean));
  if VerV then
  begin
    if (Options and ofVersion) >= ofVersion20 then
      Validator := TValidator(S.Get)
    else
      Validator := nil;
  end;
  Options := Options or ofVersion20;
  SetState(sfCursorIns, not getStateKeyIns);
end;

destructor TInputLine.Done;
begin
  if Data <> nil then
    Objects.DisposeStr(Data);
  SetValidator(nil);
  inherited Done; { Destrucción segura en cascada hacia TView.Done }
end;

function TInputLine.CanScroll(Delta: Integer): Boolean;
begin
  Result := False;
  if Data = nil then
    Exit;

  if Delta < 0 then
    Result := FirstPos > 0
  else if Delta > 0 then
    Result := Length(Data^) - FirstPos + 2 > Size.X;
end;

procedure TInputLine.Draw;
var
  Color: Word;
  L, R: Integer;
  B: TDrawBuffer;
  SubStr: shortString;
begin
  if Data = nil then
    Exit;

  if (State and sfFocused) = 0 then
    Color := GetColor(1)
  else
    Color := GetColor(2);

  MoveChar(B[0], ' ', WordRec(Color).Lo, Size.X);

  // Copy nativo de ShortStrings operando sobre el búfer
  SubStr := Copy(Data^, FirstPos + 1, Size.X - 2);
  MoveStr(B[1], SubStr, WordRec(Color).Lo);

  Color := GetColor(4); // color scroll si text scroll
  if CanScroll(1) then
    MoveChar(B[Size.X - 1], #16, WordRec(Color).Lo, 1);

  if (State and sfFocused) <> 0 then
  begin
    if CanScroll(-1) then // color scroll si text scroll
      MoveChar(B[0], #17, WordRec(Color).Lo, 1);

    L := SelStart - FirstPos;
    R := SelEnd - FirstPos;
    if L < 0 then
      L := 0;
    if R > Size.X - 2 then
      R := Size.X - 2;

    Color := GetColor(3); // select color
    if L < R then
    begin
      MoveChar(B[L + 1], #0, WordRec(Color).Lo, R - L);
    end;
  end;

  WriteLine(0, 0, Size.X, Size.Y, B);
  SetCursor(CurPos - FirstPos + 1, 0);
end;

function TInputLine.DataSize: DWord;
var
  DSize: DWord;
begin
  DSize := 0;
  if Validator <> nil then
    DSize := Validator.Transfer(Data^, nil, vtDataSize);
  { Acceso directo sin '^' }

  if DSize <> 0 then
    Result := DSize
  else if Data <> nil then
    Result := MaxLen + 1
  else
    Result := 0;
end;

procedure TInputLine.GetData(var Rec);
begin
  if Data = nil then
    Exit;

  if (Validator = nil) or (Validator.Transfer(Data^, @Rec, vtGetData) = 0) then
  begin
    FillChar(Rec, DataSize, #0);
    Move(Data^, Rec, Length(Data^) + 1);
  end;
end;

procedure TInputLine.ChangeDataInput(const NewData: shortString);
var
  L : Integer;
  S : shortString;
begin
  S := NewData;
  L := Length(S);
  if L > MaxLen then
    S := Copy(S, 1, MaxLen);

  if Data <> nil then
  begin
    Data^ := S;
    if Self.Focus then
      CurPos := Length(Data^);

    if S = '' then
    begin
      CurPos := 0;
      FirstPos := 0;
      SelStart := 0;
      SelEnd := 0;
    end;
  end;
end;

function TInputLine.GetDataInput: shortString;
begin
  Result := '';
  if Data <> nil then
    Result := Data^;
end;

function TInputLine.GetPalette: PPalette;
const
  PDlg: Pointer = @CInputLine; // --> Paleta que apunta a TDialog
  PWin: Pointer = @CInputLineOnWindow;
begin
  if Self.Owner is PDialog then
    Result := PDlg
  else
    Result := PWin;
end;

{ ******************************************************* }
{ TInputLine Implementation (Parte 2: Eventos e Interacción) }
{ ******************************************************* }

procedure TInputLine.HandleEvent(var Event: TEvent);
const
  PadKeys: set of Byte = [$47, $4B, $4D, $4F, $73, $74];
var
  Delta, Anchor, I, L: Integer;
  ExtendBlock: Boolean;
  OldData: shortString;
  OldCurPos, OldFirstPos, OldSelStart, OldSelEnd: Integer;
  WasAppending: Boolean;
  sAux: ansiString;
  resPopUp : Word;

  function MouseDelta: Integer;
  var
    Mouse: TPoint;
  begin
    MakeLocal(Event.Where, Mouse);
    if Mouse.X <= 0 then
      Result := -1
    else if Mouse.X >= Size.X - 1 then
      Result := 1
    else
      Result := 0;
  end;

  function MousePos: Integer;
  var
    PosIdx: Integer;
    Mouse: TPoint;
  begin
    MakeLocal(Event.Where, Mouse);
    if Mouse.X < 1 then
      Mouse.X := 1;
    PosIdx := Mouse.X + FirstPos - 1;
    if PosIdx < 0 then
      PosIdx := 0;
    if Data <> nil then
    begin
      if PosIdx > Length(Data^) then
        PosIdx := Length(Data^);
    end;
    Result := PosIdx;
  end;

  procedure DeleteSelect;
  begin
    if (Data <> nil) and (SelStart <> SelEnd) then
    begin
      Delete(Data^, SelStart + 1, SelEnd - SelStart);
      CurPos := SelStart;
    end;
  end;

  procedure AdjustSelectBlock;
  begin
    if CurPos < Anchor then
    begin
      SelStart := CurPos;
      SelEnd := Anchor;
    end
    else
    begin
      SelStart := Anchor;
      SelEnd := CurPos;
    end;
  end;

  procedure SaveState;
  begin
    if (Validator <> nil) and (Data <> nil) then
    begin
      OldData := Data^;
      OldCurPos := CurPos;
      OldFirstPos := FirstPos;
      OldSelStart := SelStart;
      OldSelEnd := SelEnd;
      WasAppending := Length(Data^) = CurPos;
    end;
  end;

  procedure RestoreState;
  begin
    if (Validator <> nil) and (Data <> nil) then
    begin
      Data^ := OldData;
      CurPos := OldCurPos;
      FirstPos := OldFirstPos;
      SelStart := OldSelStart;
      SelEnd := OldSelEnd;
    end;
  end;

  function CheckValid(NoAutoFill: Boolean): Boolean;
  var
    OldLen: Integer;
    NewData: shortString;
  begin
    Result := True;
    if (Validator <> nil) and (Data <> nil) then
    begin
      Result := False;
      OldLen := Length(Data^);
      if (Validator.Options and voOnAppend = 0) or
        (WasAppending and (CurPos = OldLen)) then
      begin
        NewData := Data^;
        if not Validator.IsValidInput(NewData, NoAutoFill) then
          RestoreState
        else
        begin
          if Length(NewData) > MaxLen then
            NewData[0] := ansichar(MaxLen);
          Data^ := NewData;
          if (CurPos >= OldLen) and (Length(Data^) > OldLen) then
            CurPos := Length(Data^);
          Result := True;
        end;
      end
      else
      begin
        Result := True;
        if CurPos = OldLen then
        begin
          if not Validator.IsValidInput(Data^, False) then
          begin
            Validator.Error;
            Result := False;
          end;
        end;
      end;
    end;
  end;

  function CheckPadKeys: Boolean;
  begin
    Result := Event.ScanCode in PadKeys;
    if not Result then
      Result := (Event.KeyCode = kbShiftEnd) or (Event.KeyCode = kbShiftHome) or
        (Event.KeyCode = kbShiftLeft) or (Event.KeyCode = kbShiftRight);
  end;

  procedure CopyToClipBoard;
  var
    SCopy : shortString;
  begin
    if (Data <> nil) and (SelStart <> SelEnd) then
    begin
      sCopy := Copy(Data^, SelStart + 1, SelEnd - SelStart);
      WinClipboard.SetAsText(sCopy, False);
    end;
  end;

  procedure CutToClipBoard;
  var
    SCut : shortString;
  begin
    if (Data <> nil) and (SelStart <> SelEnd) then
    begin
      sCut := Copy(Data^, SelStart + 1, SelEnd - SelStart);
      WinClipboard.SetAsText(sCut, True);
      DeleteSelect;
      SelEnd := SelStart;
    end;
  end;

  function GetNewText(addText : shortString) : shortString;
  var
    sText1 : shortString;
    sText2 : shortString;
  begin
    sText1 := Copy(Data^, 1, CurPos);
    sText2 := Copy(Data^, CurPos+1, Length(Data^) - CurPos);
    Result := sText1 + addText + sText2;
    if Length(Result) > MaxLen then
    begin
      Result := Copy(Result, 1, MaxLen);
      CurPos := MaxLen
    end
    else
      CurPos := Length(sText1) + Length(addText);
  end;

  procedure PasteFromClipBoard;
  const
    CF_TEXT= 1;
  var
    sPaste : shortString;
  begin
    if Data <> nil then
    begin
      if WinClipboard.HasFormat(CF_TEXT) then
      begin
        sPaste := WinClipboard.GetAsText(True);
        if Length(sPaste) > 0 then
        begin
          if sPaste[Length(sPaste)] = #0 then
            Dec(sPaste[0]);
          if Length(sPaste) > 0 then
          begin
            DeleteSelect;
            Data^:= GetNewText(sPaste);
          end;

          if ExtendBlock then
            AdjustSelectBlock
          else
          begin
            SelStart := CurPos;
            SelEnd := CurPos;
          end;

          if FirstPos > CurPos then
            FirstPos := CurPos;
          I := CurPos - Size.X + 2;
          if FirstPos < I then
            FirstPos := I;
        end;
      end;
    end;
  end;


begin
  inherited HandleEvent(Event); { Invoca TView.HandleEvent nativo }
  if Data = nil then
    Exit;

  if (State and sfSelected) <> 0 then
  begin
    case Event.What of
      evMouseDown:
        begin
          if Event.Buttons = mbRightButton then
          begin
            ClearEvent(Event);
            resPopUp := OpenMenuPopUp(Self);
            case resPopUp of
              cmCopyIL:
                begin
                  CopyToClipBoard;
                end;
              cmCutIL:
                begin
                  CutToClipBoard;
                end;
              cmPasteIL:
                begin
                  PasteFromClipBoard;
                end;
            end;
            Exit;
          end;
          Delta := MouseDelta;
          if CanScroll(Delta) then
          begin
            repeat
              if CanScroll(Delta) then
              begin
                Inc(FirstPos, Delta);
                // DrawView;
              end;
            until not MouseEvent(Event, evMouseAuto);
          end
          else if Event.Double then
            SelectAll(True)
          else
          begin
            Anchor := MousePos;
            repeat
              if Event.What = evMouseAuto then
              begin
                Delta := MouseDelta;
                if CanScroll(Delta) then
                  Inc(FirstPos, Delta);
              end;
              if Event.What <> evMouseAuto then
                CurPos := MousePos;
              AdjustSelectBlock;
              Self.SetCursor(CurPos - FirstPos + 1, 0);
              // DrawView;
            until not MouseEvent(Event, evMouseMove or evMouseAuto);
          end;
          ClearEvent(Event);
        end;
      evKeyDown:
        begin
          EnterPressed := False;
          if State and sfActive = 0 then
          begin
            ClearEvent(Event);
            Exit;
          end;

          SaveState;
          Event.KeyCode := CtrlToArrow(Event.KeyCode);
          if (CheckPadKeys) and ((GetShiftState and $03) <> 0) then
          begin
            Event.CharCode := #0;
            if CurPos = SelEnd then
              Anchor := SelStart
            else
              Anchor := SelEnd;
            ExtendBlock := True;
          end
          else
            ExtendBlock := False;

          case Event.KeyCode of
            kbLeft:
              begin
                if CurPos > 0 then
                  Dec(CurPos);
              end;
            kbRight:
              begin
                if CurPos < Length(Data^) then
                begin
                  Inc(CurPos);
                  CheckValid(True);
                end;
              end;
            kbHome:
              begin
                CurPos := 0;
              end;
            kbEnd:
              begin
                CurPos := Length(Data^);
                CheckValid(True);
              end;
            kbBack:
              begin
                if CurPos > 0 then
                begin
                  Delete(Data^, CurPos, 1);
                  Dec(CurPos);
                  if FirstPos > 0 then
                    Dec(FirstPos);
                  CheckValid(True);
                end;
              end;
            kbEnter:
              begin
                EnterPressed := True;
                Exit;
              end;
            kbDel:
              begin
                if SelStart = SelEnd then
                begin
                  if CurPos < Length(Data^) then
                  begin
                    SelStart := CurPos;
                    SelEnd := CurPos + 1;
                  end;
                end;
                DeleteSelect;
                CheckValid(True);
              end;
            kbIns:
              begin
                Drivers.InvertStateINSkey;
                SetState(sfCursorVis, True); // getStateKeyIns);
                SetState(sfCursorIns, not getStateKeyIns);
              end;
            kbCtrlLeft: // salto palabra a la izquierda
              begin
                if CurPos > 0 then
                begin
                  while (CurPos > 0) and (Data^[CurPos] = ' ') do
                    Dec(CurPos);
                  while (CurPos > 0) and (Data^[CurPos] <> ' ') do
                    Dec(CurPos);

                  // if (CurPos < Length(Data^)) and (Data^[CurPos + 1] <> ' ') and
                  if (CurPos < Length(Data^)) and (Data^[CurPos] <> ' ') and
                    (CurPos <> 0) then
                  begin
                    Inc(CurPos);
                  end;

                  if (Drivers.GetShiftState and (kbLeftShift or kbRightShift)) = 0
                  then
                  begin
                    SelStart := CurPos;
                    SelEnd := CurPos;
                  end
                  else
                    SelStart := CurPos;

                  Self.SetCursor(CurPos - FirstPos, 0);
                  // DrawView;
                end;
                ClearEvent(Event);
                Exit;
              end;
            kbCtrlRight: // salto palabra a la derecha
              begin
                L := Length(Data^);
                if CurPos < L then
                begin
                  while (CurPos < L) and (Data^[CurPos + 1] <> ' ') do
                    Inc(CurPos);

                  while (CurPos < L) and (Data^[CurPos + 1] = ' ') do
                    Inc(CurPos);

                  if (Drivers.GetShiftState and (kbLeftShift or kbRightShift)) = 0
                  then
                  begin
                    SelStart := CurPos;
                    SelEnd := CurPos;
                  end
                  else
                    SelEnd := CurPos;

                  Self.SetCursor(CurPos - FirstPos, 0);
                  // DrawView;
                end;
                ClearEvent(Event);
                Exit;
              end;
            kbShiftIns:     //Paste
              begin
                PasteFromClipBoard;
                ClearEvent(Event);
                Exit;
              end;
            kbCtrlIns:   //copy
              begin
                CopyToClipBoard;
                ClearEvent(Event);
                Exit;
              end;
            kbShiftDel:   //cut
              begin
                CutToClipBoard;
                ClearEvent(Event);
                Exit;
              end
          else
            begin
              case Event.CharCode of
                ' ' .. #255:
                  begin
                    if (State and sfCursorIns) <> 0 then
                      Delete(Data^, CurPos + 1, 1)
                    else
                      DeleteSelect;

                    if CheckValid(True) then
                    begin
                      if Length(Data^) < MaxLen then
                      begin
                        if FirstPos > CurPos then
                          FirstPos := CurPos;
                        Inc(CurPos);
                        sAux := Event.CharCode;
                        Insert(sAux, Data^, CurPos);
                        // Insert(Char(Event.CharCode), ansiString(Data^), CurPos);
                      end;
                      CheckValid(False);
                    end;
                  end;
                { Emulación de Ctrl+Y para limpiar línea }
                #25:
                  begin
                    Data^ := '';
                    CurPos := 0;
                  end;
              else
                Exit;
              end;
            end;
          end;

          if ExtendBlock then
            AdjustSelectBlock
          else
          begin
            SelStart := CurPos;
            SelEnd := CurPos;
          end;

          if FirstPos > CurPos then
            FirstPos := CurPos;
          I := CurPos - Size.X + 2;
          if FirstPos < I then
            FirstPos := I;

          // DrawView;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TInputLine.SelectAll(Enable: Boolean);
begin
  CurPos := 0;
  FirstPos := 0;
  SelStart := 0;
  if Enable and (Data <> nil) then
    SelEnd := Length(Data^)
  else
    SelEnd := 0;
  // DrawView;
end;

procedure TInputLine.SetData(var Rec);
var
  sStr: shortString;
  Verif: Boolean;
begin
  Verif := False;
  if Data = nil then
    Exit;
  if Validator <> nil then
    Verif := not(Validator.Transfer(Data^, @Rec, vtSetData) = 0);

  if not Verif then
  begin
    sStr := shortString(Rec);
    Self.ChangeDataInput(sStr);
    // Move(Rec, Data^[0], DataSize);
  end;
  SelectAll(True);
end;

procedure TInputLine.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable); { Invoca TView.SetState nativo }
  if (AState = sfSelected) or
    ((AState = sfActive) and ((State and sfSelected) <> 0)) then
  begin
    SelectAll(Enable);
  end
  else if (AState = sfFocused) or (AState = sfCursorVis) then
  begin
    Enable := (Enable) and ((State and sfSelected) <> 0) and
                           ((State and sfDisabled) = 0);
    Drivers.ShowHideCursor(Enable);
    if Enable then
    begin
      SetCursor(CurPos - FirstPos, 0);
    end;
  end;
end;

procedure TInputLine.SetCursor(X, Y: Integer);
var
  LocalPoint: Objects.TPoint;
  GlobalPoint: Objects.TPoint;
begin
  inherited SetCursor(X, Y);
  if Self.State and sfFocused <> 0 then
  begin
    LocalPoint.X := CurPos - FirstPos + 1;
    LocalPoint.Y := 0;

    Self.MakeGlobal(LocalPoint, GlobalPoint);
    Drivers.GotoXY(GlobalPoint.X, GlobalPoint.Y);
  end;
end;

procedure TInputLine.SetValidator(AValid: TValidator);
begin
  if Validator <> nil then
    Validator.Done;
  Validator := AValid;
end;

procedure TInputLine.Store(var S: TStream);
var
  VerV: Boolean;
begin
  inherited Store(S);
  if not Objects.isWin16 then
  begin
    S.Write(MaxLen, SizeOf(Integer));
    S.Write(CurPos, SizeOf(Integer));
    S.Write(FirstPos, SizeOf(Integer));
    S.Write(SelStart, SizeOf(Integer));
    S.Write(SelEnd, SizeOf(Integer));
  end
  else
  begin
    S.Write(TLong(MaxLen).LongLo, SizeOf(smallInt));
    S.Write(TLong(CurPos).LongLo, SizeOf(smallInt));
    S.Write(TLong(FirstPos).LongLo, SizeOf(smallInt));
    S.Write(TLong(SelStart).LongLo, SizeOf(smallInt));
    S.Write(TLong(SelEnd).LongLo, SizeOf(smallInt));
  end;
  S.WriteStr(Data);
  VerV := Validator <> nil;
  S.Write(VerV, SizeOf(Boolean));
  if VerV then
    S.Put(Validator);
  { Nota: Asegúrate de tener registrado RValidator en tu Objects/Validate si usas Streams }
end;

function TInputLine.Valid(Command: Word): Boolean;
begin
  Result := inherited Valid(Command);
  if (Validator <> nil) and ((State and sfDisabled) = 0) and (Data <> nil) then
  begin
    if Command = cmValid then
      Result := Validator.Status = vsOk
    else if Command <> cmCancel then
    begin
      if not Validator.Valid(Data^) then
      begin
        Select;
        Result := False;
      end;
    end;
  end;
end;

{ ******************************************************* }
{ TButton Implementation }
{ ******************************************************* }

constructor TButton.Init(var Bounds: TRect; ATitle: TTitleStr; ACommand: Word;
  AFlags: Word);
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  Options := Options or (ofSelectable or ofFirstClick or ofPreProcess or
    ofPostProcess);
  EventMask := EventMask or evBroadcast;

  if not CommandEnabled(ACommand) then
    State := State or sfDisabled;

  Flags := AFlags;
  if (AFlags and bfDefault) <> 0 then
    AmDefault := True
  else
    AmDefault := False;

  Title := nil;
  Self.SetTitle(ATitle);
  Command := ACommand;
  ButtonIsPressed := False;
end;

constructor TButton.Load(var S: TStream);
begin
  inherited Load(S);
  Title := S.ReadStr;
  S.Read(Command, SizeOf(Word));
  S.Read(Flags, SizeOf(Byte));
  S.Read(AmDefault, SizeOf(Boolean));

  if not CommandEnabled(Command) then
    State := State or sfDisabled
  else
    State := State and not sfDisabled;
end;

destructor TButton.Done;
begin
  if Title <> nil then
    Objects.DisposeStr(Title);
  inherited Done; { Destrucción segura en cascada }
end;

procedure TButton.Draw;
begin
  DrawState(ButtonIsPressed);
end;

procedure TButton.DrawState(Down: Boolean);
var
  CButton, CShadow: Word;
  Ch: ansichar;
  I, S, Y, T: Integer;
  B: TDrawBuffer;
  pColor1, pColor2: WordRec;

  procedure DrawTitle;
  var
    L, SCOff: Integer;
  begin
    if (Flags and bfLeftJust) <> 0 then
      L := 1
    else
    begin
      L := (S - CStrLen(Title^) - 1) div 2;
      if L < 1 then
        L := 1;
    end;

    MoveCStr(B[I + L], Title^, CButton);

    if ShowMarkers and not Down then
    begin
      if (State and sfSelected) <> 0 then
        SCOff := 0
      else if AmDefault then
        SCOff := 2
      else
        SCOff := 4;

      WordRec(B[0]).Lo := Byte(SpecialChars[SCOff]);
      WordRec(B[S]).Lo := Byte(SpecialChars[SCOff + 1]);
    end;
  end;

begin
  ButtonIsPressed := Down;
  Ch := #0;
  if (State and sfDisabled) <> 0 then
    CButton := GetColor($0404)
  else
  begin
    CButton := GetColor($0501);
    if (State and sfActive) <> 0 then
    begin
      if (State and sfSelected) <> 0 then
        CButton := GetColor($0703)
      else if AmDefault then
        CButton := GetColor($0602);
    end;
  end;

  CShadow := GetColor(8);
  S := Size.X - 1;
  T := Size.Y div 2 - 1;

  pColor1 := WordRec(CButton);
  pColor2 := WordRec(CShadow);
  for Y := 0 to Size.Y - 2 do
  begin
    MoveChar(B[0], ' ', pColor1.Lo, Size.X);
    WordRec(B[0]).Hi := pColor2.Lo;

    if Down then
    begin
      WordRec(B[1]).Hi := pColor2.Lo;
      Ch := ' ';
      I := 2;
    end
    else
    begin
      WordRec(B[S]).Hi := pColor2.Lo;
      if ShowMarkers then
        Ch := ' '
      else
      begin
        { Forzamos mapeo de caracteres extendidos DOS (OEM) }
        if Y = 0 then
          WordRec(B[S]).Lo := Byte('Ü')
        else
          WordRec(B[S]).Lo := Byte('Û');
        Ch := 'ß';
      end;
      I := 1;
    end;

    if (Y = T) and (Title <> nil) then
      DrawTitle;

    if ShowMarkers and not Down then
    begin
      WordRec(B[1]).Lo := Byte('[');
      WordRec(B[S - 1]).Lo := Byte(']');
    end;

    WriteLine(0, Y, Size.X, 1, B);
  end;

  MoveChar(B[0], ' ', pColor2.Lo, 2);
  MoveChar(B[2], Ch, pColor2.Lo, S - 1);
  WriteLine(0, Size.Y - 1, Size.X, 1, B);
end;

function TButton.GetPalette: PPalette;
const
  P: Pointer = @CButton;
begin
  Result := P;
end;

procedure TButton.HandleEvent(var Event: TEvent);
var
  Down: Boolean;
  C: ansichar;
  Mouse: TPoint;
  ClickRect: TRect;
begin
  GetExtent(ClickRect);
  Inc(ClickRect.A.X);
  Dec(ClickRect.B.X);
  Dec(ClickRect.B.Y);

  if Event.What = evMouseDown then
  begin
    MakeLocal(Event.Where, Mouse);
    if not ClickRect.Contains(Mouse) then
      ClearEvent(Event);
  end;

  if (Flags and bfGrabFocus) <> 0 then
    inherited HandleEvent(Event); { Delega a TView.HandleEvent nativo }

  case Event.What of
    evMouseDown:
      begin
        if (State and sfDisabled) = 0 then
        begin
          Inc(ClickRect.B.X);
          Down := False;
          repeat
            MakeLocal(Event.Where, Mouse);
            if Down <> ClickRect.Contains(Mouse) then
            begin
              Down := not Down;
              DrawState(Down);
            end;
          until not MouseEvent(Event, evMouseMove);

          if Down then
          begin
            Press;
            DrawState(False);
          end;
        end;
        ClearEvent(Event);
      end;

    evKeyDown:
      begin
        C := TVHotKey(Title^);
        if (Event.MouseKey = MW_ALT) and ((Event.KeyCode = GetAltCode(C)) or
          ((Owner.Phase = phPostProcess) and (C <> #0) and
          (ansichar(UpCase(Char(Event.CharCode))) = C)) or
          (((State and sfFocused) <> 0) and (Event.CharCode = ' '))) then
        begin
          Press;
          ClearEvent(Event);
        end;
      end;
    evBroadcast:
      case Event.Command of
        cmDefault:
          if AmDefault then
          begin
            Press;
            ClearEvent(Event);
          end;

        cmGrabDefault, cmReleaseDefault:
          if (Flags and bfDefault) <> 0 then
          begin
            AmDefault := Event.Command = cmReleaseDefault;
            // DrawView;
          end;

        cmCommandSetChanged:
          begin
            SetState(sfDisabled, not CommandEnabled(Command));
            // DrawView;
          end;
      end;
  end;
end;

procedure TButton.MakeDefault(Enable: Boolean);
var
  C: Word;
begin
  if (Flags and bfDefault) = 0 then
  begin
    if Enable then
      C := cmGrabDefault
    else
      C := cmReleaseDefault;

    Message(Owner, evBroadcast, C, Self);
    AmDefault := Enable;
    // DrawView;
  end;
end;

procedure TButton.Press;
var
  E: TEvent;
begin
  Message(Owner, evBroadcast, cmRecordHistory, nil);
  if (Flags and bfBroadcast) <> 0 then
    Message(Owner, evBroadcast, Command, Self)
  else
  begin
    E.What := evCommand;
    E.Command := Command;
    E.InfoPtr := Self;
    PutEvent(E);
  end;
end;

procedure TButton.SetTitle(newTitle: shortString);
var
  pData: PString;
begin
  if Title = nil then
  begin
    Title := Objects.NewStr(newTitle);
    Title^ := newTitle;
  end
  else if Length(newTitle) > Length(Title^) then
  begin
    pData := Objects.NewStr(newTitle);
    Objects.DisposeStr(Title);
    Title := pData;
    Title^ := newTitle;
  end
  else
    Title^ := newTitle;
end;

function TButton.GetTitle: shortString;
begin
  Result := '';
  if Title <> nil then
    Result := Title^;
end;

procedure TButton.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  // if (AState and (sfSelected or sfActive)) <> 0 then
  // DrawView;
  if (AState and sfFocused) <> 0 then
    MakeDefault(Enable);
end;

procedure TButton.Store(var S: TStream);
begin
  inherited Store(S);
  S.WriteStr(Title);
  S.Write(Command, SizeOf(Word));
  S.Write(Flags, SizeOf(Byte));
  S.Write(AmDefault, SizeOf(Boolean));
end;

{ ******************************************************* }
{ TCluster Implementation (Parte 1) }
{ ******************************************************* }

constructor TCluster.Init(var Bounds: TRect; AStrings: PSItem);
var
  I: Integer;
  P: PSItem;
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  Options := Options or (ofSelectable or ofFirstClick or ofPreProcess or
    ofPostProcess or ofVersion20);

  { Contamos los ítems en la lista enlazada clásica de registros }
  I := 0;
  P := AStrings;
  while P <> nil do
  begin
    Inc(I);
    P := P^.Next;
  end;

  { Instanciación e inicialización directa de la clase de colección moderna }
  Strings := TStringCollection.Init(I, 0);

  P := AStrings;
  while P <> nil do
  begin
    Strings.AtInsert(Strings.Count, P^.Value);
    P := P^.Next;
  end;
  Objects.DisposeAllSItems(AStrings);

  Value := 0;
  Sel := 0;
  SetCursor(2, 0);
  ShowCursor;
  EnableMask := Integer($FFFFFFFF);
end;

constructor TCluster.Load(var S: TStream);
begin
  inherited Load(S);
  if (Options and ofVersion) >= ofVersion20 then
  begin
    S.Read(Value, SizeOf(LongInt));
    S.Read(Sel, SizeOf(Integer));
    if NOT Objects.isWin16 then
      S.Read(EnableMask, SizeOf(LongInt))
    else
    begin
      EnableMask := 0;
      S.Read(EnableMask, SizeOf(smallInt))
    end;
  end
  else
  begin
    Value := 0;
    Sel := 0;
    S.Read(Value, SizeOf(Word));
    S.Read(Sel, SizeOf(smallInt));
    EnableMask := Integer($FFFFFFFF);
    Options := Options or ofVersion20;
  end;
  Strings := PStringCollection(S.Get);
  //Strings := TStringCollection.Load(S);
  SetButtonState(0, True);
end;

destructor TCluster.Done;
begin
  if Strings <> nil then
  begin
    Strings.Done;
    Strings := nil;
  end;
  inherited Done; { Destrucción segura en cascada }
end;

function TCluster.ButtonState(Item: Integer): Boolean;
begin
  Result := False;
  if (Item < 0) or (Item > 31) then
    Exit;

  { Reemplazo directo y limpio del bloque asm de 16 bits mediante lógica booleana plana }
  if (EnableMask and (LongInt(1) shl Item)) <> 0 then
    Result := True;
end;

procedure TCluster.SetButtonState(AMask: LongInt; Enable: Boolean);
var
  Count: Integer;
begin
  { Traducción matemática del algoritmo de deshabilitación masiva en Pascal puro }
  if not Enable then
    EnableMask := EnableMask and (not AMask)
  else
    EnableMask := EnableMask or AMask;

  if Strings <> nil then
  begin
    Count := Strings.Count;
    if Count <= 32 then
    begin
      { Si no hay ningún bit activo permitido en el rango ocupado, quitamos ofSelectable }
      if (EnableMask and ((LongInt(1) shl Count) - 1)) = 0 then
        Options := Options and (not ofSelectable)
      else
        Options := Options or ofSelectable;
    end;
  end;
end;

function TCluster.DataSize: DWord;
begin
  Result := SizeOf(DWord);
end;

procedure TCluster.GetData(var Rec);
begin
  DWord(Rec) := DWord(Value);
end;

procedure TCluster.SetData(var Rec);
begin
  Value := LongInt(Rec);
  // DrawView;
end;

function TCluster.GetHelpCtx: Word;
begin
  if HelpCtx = hcNoContext then
    Result := hcNoContext
  else
    Result := HelpCtx + Sel;
end;

function TCluster.GetPalette: PPalette;
const
  P1: Pointer = @CCluster;
  P2: Pointer = @CClusterCyan;
begin
  Result := P1;
  if (Self.Owner <> nil) and (Self.Owner is PWindow) then
  begin
    if PWindow(Owner).Palette = dpCyanDialog then
      Result := P2;
  end;
end;

{ ******************************************************* }
{ TCluster Implementation (Parte 2: Geometría y Dibujo) }
{ ******************************************************* }

procedure TCluster.DrawBox(const Icon: shortString; Marker: ansichar);
begin
  DrawMultiBox(Icon, shortString(' ' + Marker));
end;

procedure TCluster.DrawMultiBox(const Icon, Marker: shortString);
var
  I, J, Cur, Col: Integer;
  CNorm, CSel, CDis, Color: Word;
  B: TDrawBuffer;
  ADiv : Integer;
begin
  if (State and sfVisible) = 0 then Exit;

  CNorm := GetColor($0301);
  CSel := GetColor($0402);
  CDis := GetColor($0505);

  for I := 0 to Size.Y - 1 do
  begin
    MoveChar(B, ' ', WordRec(CNorm).Lo, Size.X);
    if Strings <> nil then
    begin
      if Size.Y > 0 then
        ADiv := Size.Y
      else
        ADiv := 1;
      for J := 0 to (Strings.Count - 1) div ADiv do
      begin
        Cur := J * Size.Y + I;
        if Cur < Strings.Count then
        begin
          Col := Column(Cur);
          if (Col + CStrLen(PString(Strings.At(Cur))^) + 5 < MaxViewWidth) and
            (Col < Size.X) then
          begin
            if not ButtonState(Cur) then
              Color := CDis
            else if (Cur = Sel) and ((State and sfFocused) <> 0) then
              Color := CSel
            else
              Color := CNorm;

            MoveChar(B[Col], ' ', WordRec(Color).Lo, Size.X - Col);
            MoveStr(B[Col], Icon, WordRec(Color).Lo);

            WordRec(B[Col + 2]).Lo := Byte(Marker[MultiMark(Cur) + 1]);
            MoveCStr(B[Col + 5], PString(Strings.At(Cur))^, Color);

            if ShowMarkers and ((State and sfFocused) <> 0) and (Cur = Sel) then
            begin
              WordRec(B[Col]).Lo := Byte(SpecialChars[0]);
              WordRec(B[Column(Cur + Size.Y) - 1]).Lo := Byte(SpecialChars[1]);
            end;
          end;
        end;
      end;
    end;
    WriteBuf(0, I, Size.X, 1, B);
  end;
  SetCursor(Column(Sel) + 2, Row(Sel));
end;

procedure TCluster.HandleEvent(var Event: TEvent);
var
  Mouse: TPoint;
  I, S: Integer;
  C: ansichar;

  procedure MoveSel;
  begin
    if (Strings <> nil) and (I <= Strings.Count) then
    begin
      Sel := S;
      MovedTo(Sel);
      // DrawView;
    end;
  end;

begin
  inherited HandleEvent(Event);
  if (Options and ofSelectable) = 0 then
    Exit;
  if Strings = nil then
    Exit;

  if Event.What = evMouseDown then
  begin
    MakeLocal(Event.Where, Mouse);
    I := FindSel(Mouse);
    if (I <> -1) and ButtonState(I) then
      Sel := I;
    // DrawView;

    repeat
      MakeLocal(Event.Where, Mouse);
      if FindSel(Mouse) = Sel then
        ShowCursor
      else
        HideCursor;
    until not MouseEvent(Event, evMouseMove);

    ShowCursor;
    MakeLocal(Event.Where, Mouse);
    if (FindSel(Mouse) = Sel) and ButtonState(Sel) then
    begin
      Press(Sel);
      // DrawView;
    end;
    ClearEvent(Event);
  end
  else if Event.What = evKeyDown then
  begin
    S := Sel;
    case CtrlToArrow(Event.KeyCode) of
      kbUp:
        if (State and sfFocused) <> 0 then
        begin
          I := 0;
          repeat
            Inc(I);
            Dec(S);
            if S < 0 then
              S := Strings.Count - 1;
          until ButtonState(S) or (I > Strings.Count);
          MoveSel;
          ClearEvent(Event);
        end;

      kbDown:
        if (State and sfFocused) <> 0 then
        begin
          I := 0;
          repeat
            Inc(I);
            Inc(S);
            if S >= Strings.Count then
              S := 0;
          until ButtonState(S) or (I > Strings.Count);
          MoveSel;
          ClearEvent(Event);
        end;

      kbRight:
        if (State and sfFocused) <> 0 then
        begin
          I := 0;
          repeat
            Inc(I);
            Inc(S, Size.Y);
            if S >= Strings.Count then
            begin
              if Size.Y > 0 then
                S := (S + 1) mod Size.Y
              else
                S := 0;
              if S >= Strings.Count then
                S := 0;
            end;
          until ButtonState(S) or (I > Strings.Count);
          MoveSel;
          ClearEvent(Event);
        end;

      kbLeft:
        if (State and sfFocused) <> 0 then
        begin
          I := 0;
          repeat
            Inc(I);
            if S > 0 then
            begin
              Dec(S, Size.Y);
              if S < 0 then
              begin
                S := ((Strings.Count + Size.Y - 1) div Size.Y) * Size.Y + S - 1;
                if S >= Strings.Count then
                  S := Strings.Count - 1;
              end;
            end
            else
              S := Strings.Count - 1;
          until ButtonState(S) or (I > Strings.Count);
          MoveSel;
          ClearEvent(Event);
        end;
    else
      for I := 0 to Strings.Count - 1 do
      begin
        C := TVHotKey(PString(Strings.At(I))^);
        if (GetAltCode(C) = Event.KeyCode) or
          (((Owner.Phase = phPostProcess) or ((State and sfFocused) <> 0)) and
          (C <> #0) and (ansichar(UpCase(Char(Event.CharCode))) = C)) then
        begin
          if ButtonState(I) then
          begin
            if Focus then
            begin
              Sel := I;
              MovedTo(Sel);
              Press(Sel);
              // DrawView;
            end;
            ClearEvent(Event);
          end;
          Exit;
        end;
      end;

      if (Event.CharCode = ' ') and ((State and sfFocused) <> 0) and
        ButtonState(Sel) then
      begin
        Press(Sel);
        // DrawView;
        ClearEvent(Event);
      end;
    end;
  end;
end;

function TCluster.Mark(Item: Integer): Boolean;
begin
  Result := False;
end;

function TCluster.MultiMark(Item: Integer): Byte;
begin
  if Mark(Item) then
    Result := 1
  else
    Result := 0;
end;

procedure TCluster.MovedTo(Item: Integer);
begin
  { Virtual vacío en la base }
end;

procedure TCluster.Press(Item: Integer);
begin
  message(Self.Owner, evBroadCast, cmClick, Self)
  { Virtual vacío en la base }
end;

procedure TCluster.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  // if AState = sfFocused then
  // DrawView;
end;

procedure TCluster.Store(var S: TStream);
begin
  inherited Store(S);
  S.Write(Value, SizeOf(LongInt));
  S.Write(Sel, SizeOf(Integer));

  if NOT Objects.isWin16 then
  begin
    S.Write(EnableMask, SizeOf(LongInt))
  end
  else
  begin
    S.Write(TLong(EnableMask).LongLo, SizeOf(smallInt));
  end;
  S.Put(Strings);
  //if Strings <> nil then
    //Strings.Store(S);
end;

function TCluster.Column(Item: Integer): Integer;
var
  I, Col, Width, L: Integer;
begin
  if Item < Size.Y then
    Result := 0
  else
  begin
    Width := 0;
    Col := -6;
    L := 0;
    if Strings <> nil then
    begin
      for I := 0 to Item do
      begin
        if Size.Y > 0 then
        begin
          if (I mod Size.Y) = 0 then
          begin
            Inc(Col, Width + 6);
            Width := 0;
          end;
        end
        else
          Col := 0;
        if I < Strings.Count then
          L := CStrLen(PString(Strings.At(I))^);
        if L > Width then
          Width := L;
      end;
    end;
    Result := Col;
  end;
end;

function TCluster.FindSel(P: TPoint): Integer;
var
  I, S: Integer;
  R: TRect;
begin
  GetExtent(R);
  if not R.Contains(P) then
    Result := -1
  else
  begin
    I := 0;
    while P.X >= Column(I + Size.Y) do
      Inc(I, Size.Y);
    S := I + P.Y;
    if (Strings <> nil) and (S >= Strings.Count) then
      Result := -1
    else
      Result := S;
  end;
end;

function TCluster.Row(Item: Integer): Integer;
begin
  if Size.Y > 0 then
    Result := Item mod Size.Y
  else
    Result := Item;
end;

{ ******************************************************* }
{ TRadioButtons Implementation }
{ ******************************************************* }

destructor TRadioButtons.Done;
begin
  inherited Done;
end;

procedure TRadioButtons.Draw;
const
  ButtonIcon: shortString = ' ( ) ';
  MarkerChar: shortString = #32#7;
  { Espacio y el carácter circular de selección (ASCII 7) }
begin
  DrawMultiBox(ButtonIcon, MarkerChar);
end;

function TRadioButtons.Mark(Item: Integer): Boolean;
begin
  Result := (Item = Value);
end;

procedure TRadioButtons.Press(Item: Integer);
var
  LastVal : Longint;
begin
  LastVal := Value;
  Value := Item;
  if LastVal <> Value then
    inherited Press(Item);
end;

procedure TRadioButtons.MovedTo(Item: Integer);
begin
  Value := Item;
end;

procedure TRadioButtons.SetData(var Rec);
begin
  inherited SetData(Rec); { Invoca TCluster.SetData nativo }
  Sel := Integer(Value);
end;

{ ******************************************************* }
{ TCheckBoxes Implementation }
{ ******************************************************* }

destructor TCheckBoxes.Done;
begin
  inherited Done;
end;

procedure TCheckBoxes.Draw;
const
  ButtonIcon: shortString = ' [ ] ';
  MarkerChar: shortString = ' X'; { Espacio y la cruz 'X' de marcado }
begin
  DrawMultiBox(ButtonIcon, MarkerChar);
end;

function TCheckBoxes.Mark(Item: Integer): Boolean;
begin
  { Evaluación de máscara de bits plana en Pascal puro de 32/64 bits }
  Result := (Value and (LongInt(1) shl Item)) <> 0;
end;

procedure TCheckBoxes.Press(Item: Integer);
var
  LastVal : Longint;
begin
  { Inversión del bit correspondiente mediante la operación lógica XOR }
  LastVal := Value;
  Value := Value xor (LongInt(1) shl Item);
  if LastVal <> Value then
    inherited Press(Item);
end;

{ ******************************************************* }
{ TMultiCheckBoxes Implementation }
{ ******************************************************* }

// Tabla de Límites Máximos de TMultiCheckBoxes
// Máscara_(AFlags)    Bits_por_Ítem  Estados_Máx_por_Ítem Glifos_en_AStates Cantidad_Máxima_de_Ítem
// cfOneBit   ($0101)  1 bit          2 (0 a 1)              Ej: ' X'          32 ítem
// cfTwoBits  ($0203)  2 bits         4 (0 a 3)              Ej: ' .o*'        16 ítems
// cfFourBits ($040F)  4 bits         16 (0 a 15)            16 caracteres      8 ítems
// cfEightBits($08FF)  8 bits         256 (0 a 255)          256 caracteres     4 ítems

constructor TMultiCheckBoxes.Init(var Bounds: TRect; AStrings: PSItem;
  ASelRange: Byte; AFlags: Word; const AStates: shortString);
begin
  inherited Init(Bounds, AStrings); { Invoca TCluster.Init nativo }
  SelRange := ASelRange;
  Flags := AFlags;
  // cfOneBit= $0101; cfTwoBits = $0203; cfFourBits = $040F; cfEightBits = $08FF;
  States := Objects.NewStr(AStates);
  { Asignación en el Heap del ShortString de estados }
end;

constructor TMultiCheckBoxes.Load(var S: TStream);
begin
  inherited Load(S); { Invoca TCluster.Load nativo }
  S.Read(SelRange, SizeOf(Byte));
  S.Read(Flags, SizeOf(Word));
  States := S.ReadStr;
end;

destructor TMultiCheckBoxes.Done;
begin
  if States <> nil then
  begin
    Objects.DisposeStr(States);
    States := nil;
  end;
  inherited Done; { Destrucción segura en cascada hacia TCluster.Done }
end;

procedure TMultiCheckBoxes.Draw;
const
  ButtonIcon: shortString = ' [ ] ';
begin
  if States <> nil then
    DrawMultiBox(ButtonIcon, States^)
  else
    DrawMultiBox(ButtonIcon, ' ');
end;

function TMultiCheckBoxes.DataSize: DWord;
begin
  Result := SizeOf(DWord);
end;

function TMultiCheckBoxes.MultiMark(Item: Integer): Byte;
begin
  { Extraemos los bytes empaquetados usando el registro variante WordRec de Objects.pas }
  Result := (Value shr (Word(TLong(Item).LongLo) * WordRec(Flags).Hi)) and
    WordRec(Flags).Lo;
end;

procedure TMultiCheckBoxes.GetData(var Rec);
begin
  LongInt(Rec) := DWord(Value);
end;

procedure TMultiCheckBoxes.Press(Item: Integer);
var
  ShiftCount: Byte;
  Mask: DWord;
  CurState: DWord;
  LocalFlags: Word;
  LastVal : Longint;
begin
  LastVal := Value;
  LocalFlags := Flags; // Atributo de la clase
  ShiftCount := Item * WordRec(LocalFlags).Hi;
  Mask := WordRec(LocalFlags).Lo;
  // Aislamos el byte bajo (ej: 3 para cfTwoBits)

  CurState := (Value shr ShiftCount) and Mask;
  CurState := (CurState + 1) mod SelRange;
  Value := (Value and (not(Mask shl ShiftCount) and $FFFFFFFF)) or
    (CurState shl ShiftCount);
  if LastVal <> Value then
    inherited Press(Item);
end;

procedure TMultiCheckBoxes.SetData(var Rec);
begin
  Value := LongInt(Rec);
  // DrawView;
end;

procedure TMultiCheckBoxes.Store(var S: TStream);
begin
  inherited Store(S); { Invoca TCluster.Store nativo }
  S.Write(SelRange, SizeOf(Byte));
  S.Write(Flags, SizeOf(Word));
  S.WriteStr(States);
end;

{ ******************************************************* }

{ TListBox Implementation }
{ ******************************************************* }

constructor TListBox.Init(var Bounds: TRect; ANumCols: Word;
  AScrollBar: TScrollBar);
begin
  { Invocamos TListViewer.Init nativo pasando nil en el scrollbar horizontal }
  inherited Init(Bounds, ANumCols, nil, AScrollBar);
  List := nil;
  SetRange(0);
end;

constructor TListBox.Load(var S: TStream);
var
  ListNotNil: Boolean;
begin
  inherited Load(S);
  S.Read(ListNotNil, SizeOf(Boolean));
  if ListNotNil then
    List := TCollection(S.Get);
  { Obtiene e inicializa el puntero de la clase de colección }
end;

destructor TListBox.Done;
begin
  inherited Done;
end;

function TListBox.DataSize: DWord;
begin
  Result := SizeOf(TListBoxRec);
end;

procedure TListBox.GetData(var Rec);
var
  Data  : TListBoxRec absolute Rec;
begin
  Data.List := List;
  Data.Selection := Focused;
end;

function TListBox.GetText(Item: Integer; MaxLen: Integer): shortString;
begin
  if List <> nil then
    Result := PString(List.At(Item))^
  else
    Result := '';
end;

procedure TListBox.NewList(AList: PCollection);
begin
  { Al mutar a clases en Objects.pas, destruimos usando de forma limpia .Done }
  if List <> nil then
    List.Done;
  List := AList;
  if AList <> nil then
    SetRange(AList.Count)
    { Usamos la propiedad directa Count mapeada en tu Objects.pas }
  else
    SetRange(0);

  if Range > 0 then
    FocusItem(0);
end;

procedure TListBox.SetData(var Rec);
var
  Data  : TListBoxRec absolute Rec;
begin
  NewList(Data.List);
  FocusItem(Data.Selection);
end;

procedure TListBox.Store(var S: TStream);
var
  ListNotNil: Boolean;
begin
  inherited Store(S);
  ListNotNil := List <> nil;
  S.Write(ListNotNil, SizeOf(Boolean));
  if ListNotNil then
    S.Put(List); { Serialización nativa mediante RTTI en el Stream }
end;

{ ******************************************************* }
{ TStaticText Implementation }
{ ******************************************************* }

constructor TStaticText.Init(var Bounds: TRect; const AText: shortString);
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  Text := Objects.NewStr(AText); { Asignación limpia en el Heap moderno }
end;

constructor TStaticText.Load(var S: TStream);
begin
  inherited Load(S);
  Text := S.ReadStr; { Recupera el ShortString persistido desde el stream }
end;

destructor TStaticText.Done;
begin
  if Text <> nil then
  begin
    Objects.DisposeStr(Text);
    Text := nil;
  end;
  inherited Done; { Destrucción segura en cascada hacia TView.Done }
end;

procedure TStaticText.Draw;
var
  Color: Word;
  Center: Boolean;
  Right: Boolean;
  Y, J: Integer;
  Len: Integer;
  B: TDrawBuffer;
  S, S1: shortString;
  Lines: TArray<shortString>;
begin
  Color := GetColor(1);
  GetText(S);
  Lines := Drivers.TextToLineText(S, Size.X);
  Len := Length(Lines);
  Y := 0;
  while Y < Size.Y do
  begin
    MoveChar(B[0], ' ', WordRec(Color).Lo, Size.X);

    if Y < Len then
    begin
      S1 := Lines[Y];

      Right := False;
      Center := S1[1] = #3;
      if not Center then
        Right := S1[1] = #5;

      if (Center) or (Right) then
        S1 := Copy(S1, 2, Length(S1) - 1);

      if Center then
        J := (Size.X - Length(S1)) div 2
      else if Right then
        J := (Size.X - Length(S1))
      else
        J := 0;
      MoveBuf(B[J], S1[1], WordRec(Color).Lo, Length(S1));
    end;

    WriteLine(0, Y, Size.X, 1, B);
    Inc(Y);
  end;
  if Len > 0 then
    setLength(Lines, 0);
end;

function TStaticText.GetPalette: PPalette;
const
  P: Pointer = @CStaticText;
begin
  Result := P;
end;

procedure TStaticText.GetText(var S: shortString);
begin
  if Text <> nil then
    S := Text^
  else
    S := '';
end;

procedure TStaticText.SetText(S: shortString; const ConvertChar : Boolean = True);
var
  pText: PString;
begin
  pText := Objects.NewStr(S, ConvertChar);
  if Text <> nil then
    Objects.DisposeStr(Text);
  Text := pText;
end;

procedure TStaticText.Store(var S: TStream);
begin
  inherited Store(S);
  S.WriteStr(Text);
end;

{ ******************************************************* }
{ TParamText Implementation }
{ ******************************************************* }

constructor TParamText.Init(var Bounds: TRect; const AText: shortString;
  AParamCount: Integer);
begin
  inherited Init(Bounds, AText); { Invoca al constructor base TStaticText.Init }
  ParamCount := AParamCount;
  ParamList := nil;
end;

constructor TParamText.Load(var S: TStream);
begin
  inherited Load(S); { Invoca a TStaticText.Load }
  if NOT Objects.isWin16 then
    S.Read(ParamCount, SizeOf(Integer))
  else
  begin
    ParamCount := 0;
    S.Read(ParamCount, SizeOf(smallInt));
  end;
  ParamList := nil;
end;

destructor TParamText.Done;
begin
  ParamList := nil; //Memory must be released by the owner of this control
  ParamCount := 0;
  inherited Done;
end;

function TParamText.DataSize: DWord;
begin
  { Los parámetros deben ir encapsulados en arreglo de tipo Entero Nativo }
  Result := ParamCount * SizeOf(NativeInt);
end;

procedure TParamText.GetText(var S: shortString);
begin
  if (Text <> nil) and (ParamList <> nil) then
  begin
    S := '';
    FormatStr(S, Text^, ParamList^);
  end
  else if Text <> nil then
    S := Text^
  else
    S := '';
end;

procedure TParamText.SetData(var Rec);
begin
  { Mapeo directo de la dirección de memoria de los datos }
  ParamList := Pointer(@Rec);
  // DrawView;
end;

function TParamText.GetUnformattedText : shortString;
begin
  Result := '';
  if Text <> nil then
    Result := Text^;
end;

procedure TParamText.Store(var S: TStream);
begin
  inherited Store(S); { Invoca a TStaticText.Store }
  if NOT Objects.isWin16 then
    S.Write(ParamCount, SizeOf(Integer))
  else
    S.Write(TLong(ParamCount).LongLo, SizeOf(smallInt));
end;

{ ******************************************************* }
{ TLabel Implementation }
{ ******************************************************* }

constructor TLabel.Init(var Bounds: TRect; const AText: shortString;
  ALink: TView);
begin
  inherited Init(Bounds, AText); { Invoca TStaticText.Init nativo }
  Link := ALink; { Asignación de clase directa plano de 32/64 bits }
  Options := Options or (ofPreProcess or ofPostProcess);
  EventMask := EventMask or evBroadcast;
end;

constructor TLabel.Load(var S: TStream);
begin
  inherited Load(S); { Invoca a TStaticText.Load }
  { Asumiendo que GetPeerViewPtr fue refacturado para leer la referencia de la clase }
  GetPeerViewPtr(S, Link);
end;

destructor TLabel.Done;
begin
  inherited Done;
end;

procedure TLabel.Draw;
var
  Color: Word;
  B: TDrawBuffer;
  SCOff: Byte;
begin
  if Light then
  begin
    Color := GetColor($0402);
    SCOff := 0;
  end
  else
  begin
    Color := GetColor($0301);
    SCOff := 4;
  end;

  MoveChar(B[0], ' ', WordRec(Color).Lo, Size.X);
  if Text <> nil then
    MoveCStr(B[1], Text^, Color);

  if ShowMarkers then
    Objects.WordRec(B[0]).Lo := Byte(SpecialChars[SCOff]);

  WriteLine(0, 0, Size.X, 1, B);
end;

function TLabel.GetPalette: PPalette;
const
  PDlg: Pointer = @CLabel;
  PWin: Pointer = @CLabelOnWindow;
begin
  if Self.Owner is PDialog then
    Result := PDlg
  else
    Result := PWin;
end;

procedure TLabel.HandleEvent(var Event: TEvent);
var
  C: ansichar;

  procedure FocusLink;
  begin
    if (Link <> nil) and ((Link.Options and ofSelectable) <> 0) then
      Link.Focus; { Invocación directa sobre la clase Link }
    ClearEvent(Event);
  end;

begin
  inherited HandleEvent(Event); { Delega nativamente a TStaticText.HandleEvent }

  if Event.What = evMouseDown then
    FocusLink
  else if Event.What = evKeyDown then
  begin
    if Event.MouseKey = MW_ALT then
    begin
      C := TVHotKey(Text^);
      if (GetAltCode(C) = Event.KeyCode) or
        ((C <> #0) and (Owner.Phase = phPostProcess) and
        (ansichar(UpCase(Char(Event.CharCode))) = C)) then
      begin
        FocusLink;
      end;
    end;
  end
  else if Event.What = evBroadcast then
  begin
    if ((Event.Command = cmReceivedFocus) or (Event.Command = cmReleasedFocus))
      and (Link <> nil) then
    begin
      Light := (Link.State and sfFocused) <> 0;
      // DrawView;
    end;
  end;
end;

procedure TLabel.Store(var S: TStream);
begin
  inherited Store(S); { Invoca a TStaticText.Store }
  PutPeerViewPtr(S, Link);
end;

{ ******************************************************* }
{ THistoryViewer Implementation }
{ ******************************************************* }

constructor THistoryViewer.Init(var Bounds: TRect;
  AHScrollBar, AVScrollBar: TScrollBar; AHistoryId: Word);
begin
  inherited Init(Bounds, 1, AHScrollBar, AVScrollBar);
  { Invoca TListViewer.Init nativo }
  HistoryId := AHistoryId;
  SetRange(HistoryCount(AHistoryId));
  if Range > 1 then
    FocusItem(1);

  if HScrollBar <> nil then
    HScrollBar.SetRange(1, HistoryWidth - Size.X + 3);
end;

destructor THistoryViewer.Done;
begin
  inherited Done;
end;

function THistoryViewer.GetPalette: PPalette;
const
  P: Pointer = @CHistoryViewer;
begin
  Result := P;
end;

function THistoryViewer.GetText(Item: Integer; MaxLen: Integer): shortString;
begin
  { Consume la rutina de la unidad HistList.pas refacturada }
  Result := HistoryStr(HistoryId, Item);
end;

procedure THistoryViewer.HandleEvent(var Event: TEvent);
begin
  if ((Event.What = evMouseDown) and Event.Double) or
    ((Event.What = evKeyDown) and (Event.KeyCode = kbEnter)) then
  begin
    EndModal(cmOk);
    ClearEvent(Event);
  end
  else if ((Event.What = evKeyDown) and (Event.KeyCode = kbEsc)) or
    ((Event.What = evCommand) and (Event.Command = cmCancel)) then
  begin
    EndModal(cmCancel);
    ClearEvent(Event);
  end
  else
    inherited HandleEvent(Event);
  { Delega nativamente a TListViewer.HandleEvent }
end;

function THistoryViewer.HistoryWidth: Integer;
var
  Width, T, Count, I: Integer;
begin
  Width := 0;
  Count := HistoryCount(HistoryId);
  for I := 0 to Count - 1 do
  begin
    T := Length(HistoryStr(HistoryId, I));
    if T > Width then
      Width := T;
  end;
  HistoryWidth := Width;
end;

{ ******************************************************* }
{ THistoryWindow Implementation }
{ ******************************************************* }

constructor THistoryWindow.Init(var Bounds: TRect; HistoryId: Word);
begin
  inherited Init(Bounds, '', wnNoNumber); { Invoca TWindow.Init nativo }
  Flags := wfClose;
  InitViewer(HistoryId);
end;

destructor THistoryWindow.Done;
begin
  inherited Done;
end;

function THistoryWindow.GetPalette: PPalette;
const
  P: Pointer = @CHistoryWindow;
begin
  Result := P;
end;

function THistoryWindow.GetSelection: shortString;
begin
  if Viewer <> nil then
    Result := Viewer.GetText(Viewer.Focused, 255)
  else
    Result := '';
end;

procedure THistoryWindow.InitViewer(HistoryId: Word);
var
  R: TRect;
begin
  GetExtent(R);
  R.Grow(-1, -1);

  { Instanciación moderna de la sub-vista de historial }
  Viewer := THistoryViewer.Init(R, StandardScrollBar(sbHorizontal or
    sbHandleKeyboard), StandardScrollBar(sbVertical or sbHandleKeyboard),
    HistoryId);

  Insert(Viewer);
end;

{ ******************************************************* }
{ THistory Implementation }
{ ******************************************************* }

constructor THistory.Init(var Bounds: TRect; ALink: TInputLine;
  AHistoryId: Word);
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  Options := Options or ofPostProcess;
  EventMask := EventMask or evBroadcast;
  Link := ALink;
  HistoryId := AHistoryId;
  EnableKbEnter := False;
  AddRecToHistory := True;
end;

constructor THistory.Load(var S: TStream);
begin
  inherited Load(S);
  GetPeerViewPtr(S, Link);
  S.Read(HistoryId, SizeOf(Word));
  S.Read(EnableKbEnter, SizeOf(Boolean));
  S.Read(AddRecToHistory, SizeOf(Boolean));
end;

destructor THistory.Done;
begin
  inherited Done;
end;

procedure THistory.Draw;
var
  B: TDrawBuffer;
begin
  { El dibujo del control de flecha desplegable vertical utiliza caracteres de bloque }
  // MoveCStr(B, #222'~'#25'~'#221, GetColor($0102));
  MoveCStr(B, '~['#25']~', GetColor($0102));
  WriteLine(0, 0, Size.X, Size.Y, B);
end;

function THistory.GetPalette: PPalette;
const
  P: Pointer = @CHistory;
begin
  Result := P;
end;

procedure THistory.HandleEvent(var Event: TEvent);
var
  HistoryWindow: THistoryWindow;
  R, P: TRect;
  C: Word;
  Pt: TPoint;
  Rslt: shortString;
begin
  inherited HandleEvent(Event);
  if Link = nil then
    Exit;

  if (Event.What = evMouseDown) or
    ((Event.What = evKeyDown) and ((CtrlToArrow(Event.KeyCode) = kbDown) or
    ((Link.EnterPressed) and EnableKbEnter)) and
    ((Link.State and sfFocused) <> 0)) then
  begin
    if Event.What = evMouseDown then
    begin
      Self.GetBounds(R);
      Self.Owner.MakeLocal(Event.Where, Pt);
      if not R.Contains(Pt) then
      begin
        ClearEvent(Event);
        Exit;
      end;
    end;

    if not Link.Focus then
    begin
      ClearEvent(Event);
      Exit;
    end;

    if Link.Data <> nil then
      RecordHistory(Link.Data^);

    Link.GetBounds(R);
    Dec(R.A.X);
    Inc(R.B.X);
    Inc(R.B.Y, 7);
    Dec(R.A.Y, 1);
    Owner.GetExtent(P);

    R.Intersect(P);
    Inc(R.A.Y, 2);
    Inc(R.B.Y, 1);

    HistoryWindow := InitHistoryWindow(R);
    if HistoryWindow <> nil then
    begin
      C := Owner.ExecView(HistoryWindow);
      if C = cmOk then
      begin
        Rslt := HistoryWindow.GetSelection;
        if Length(Rslt) > Link.MaxLen then
          Rslt := Copy(Rslt, 1, Link.MaxLen);

        if Link.Data <> nil then
        begin
          Link.Data^ := Rslt;
          Link.SelectAll(True);
          message(Owner, evBroadCast, cmSelectedHistory, Self);
        end;
      end;
      HistoryWindow.Done; { Destrucción segura en el Heap de la clase }
    end;
    ClearEvent(Event);
  end
  else if (Event.What = evBroadcast) then
  begin
    if ((Event.Command = cmReleasedFocus) and (Event.InfoPtr = Link)) or
      (Event.Command = cmRecordHistory) then
    begin
      if (Link.Data <> nil) and (Self.AddRecToHistory) then
        RecordHistory(Link.Data^);
    end;
  end;
end;

function THistory.InitHistoryWindow(var Bounds: TRect): THistoryWindow;
var
  P: THistoryWindow;
begin
  P := THistoryWindow.Init(Bounds, HistoryId);
  if P <> nil then
    P.HelpCtx := Link.HelpCtx;
  Result := P;
end;

procedure THistory.RecordHistory(const S: shortString);
begin
  HistoryAdd(HistoryId, S);
end;

procedure THistory.setEnableKbEnter(Enable: Boolean);
begin
  EnableKbEnter := Enable;
end;

procedure THistory.Store(var S: TStream);
begin
  inherited Store(S);
  PutPeerViewPtr(S, Link);
  S.Write(HistoryId, SizeOf(Word));
  S.Write(EnableKbEnter, SizeOf(Boolean));
  S.Write(AddRecToHistory, SizeOf(Boolean));
end;

{ ******************************************************* }
{ Dialogs stream registration records }
{ ******************************************************* }
{ Stream Registration Records }

const
  RDialog: TStreamRec = (ObjType: 10; VmtLink: 0; // Ofs(TypeOf(TDialog)^);
    Load: @TDialog.Load; Store: @TDialog.Store; Next: nil;);

  //RDialogObjType = 10;

  RInputLine: TStreamRec = (ObjType: 11; VmtLink: 0;
    // Ofs(TypeOf(TInputLine)^);
    Load: @TInputLine.Load; Store: @TInputLine.Store; Next: nil;);

  RButton: TStreamRec = (ObjType: 12; VmtLink: 0; // Ofs(TypeOf(TButton)^);
    Load: @TButton.Load; Store: @TButton.Store; Next: nil;);

  RCluster: TStreamRec = (ObjType: 13; VmtLink: 0; // Ofs(TypeOf(TCluster)^);
    Load: @TCluster.Load; Store: @TCluster.Store; Next: nil;);

  RRadioButtons: TStreamRec = (ObjType: 14; VmtLink: 0;
    // Ofs(TypeOf(TRadioButtons)^);
    Load: @TRadioButtons.Load; Store: @TRadioButtons.Store; Next: nil;);

  RCheckBoxes: TStreamRec = (ObjType: 15; VmtLink: 0;
    // Ofs(TypeOf(TCheckBoxes)^);
    Load: @TCheckBoxes.Load; Store: @TCheckBoxes.Store; Next: nil;);

  RMultiCheckBoxes: TStreamRec = (ObjType: 27; VmtLink: 0;
    // Ofs(TypeOf(TMultiCheckBoxes)^);
    Load: @TMultiCheckBoxes.Load; Store: @TMultiCheckBoxes.Store; Next: nil;);

  RListBox: TStreamRec = (ObjType: 16; VmtLink: 0; // Ofs(TypeOf(TListBox)^);
    Load: @TListBox.Load; Store: @TListBox.Store; Next: nil;);

  RStaticText: TStreamRec = (ObjType: 17; VmtLink: 0;
    // Ofs(TypeOf(TStaticText)^);
    Load: @TStaticText.Load; Store: @TStaticText.Store; Next: nil;);

  RLabel: TStreamRec = (ObjType: 18; VmtLink: 0; // Ofs(TypeOf(TLabel)^);
    Load: @TLabel.Load; Store: @TLabel.Store; Next: nil;);

  RHistory: TStreamRec = (ObjType: 19; VmtLink: 0; // Ofs(TypeOf(THistory)^);
    Load: @THistory.Load; Store: @THistory.Store; Next: nil;);

  RParamText: TStreamRec = (ObjType: 20; VmtLink: 0;
    // Ofs(TypeOf(TParamText)^);
    Load: @TParamText.Load; Store: @TParamText.Store; Next: nil;);

procedure RegisterDialogs;
begin
  RDialog.ObjType := RDialogObjType;
  RDialog.VmtLink := NativeInt(TDialog);

  RInputLine.VmtLink := NativeInt(TInputLine);
  RButton.VmtLink := NativeInt(TButton);
  RCluster.VmtLink := NativeInt(TCluster);
  RRadioButtons.VmtLink := NativeInt(TRadioButtons);
  RCheckBoxes.VmtLink := NativeInt(TCheckBoxes);
  RMultiCheckBoxes.VmtLink := NativeInt(TMultiCheckBoxes);
  RListBox.VmtLink := NativeInt(TListBox);
  RStaticText.VmtLink := NativeInt(TStaticText);
  RLabel.VmtLink := NativeInt(TLabel);
  RHistory.VmtLink := NativeInt(THistory);
  RParamText.VmtLink := NativeInt(TParamText);

  RegisterType(RDialog);
  RegisterType(RInputLine);
  RegisterType(RButton);
  RegisterType(RCluster);
  RegisterType(RRadioButtons);
  RegisterType(RCheckBoxes);
  RegisterType(RMultiCheckBoxes);
  RegisterType(RListBox);
  RegisterType(RStaticText);
  RegisterType(RLabel);
  RegisterType(RHistory);
  RegisterType(RParamText);
end;

procedure CreatemenuPopUp;
begin
  ACntlMenu := NewMenu(NewItem('~C~opy ', 'Ctrl+Ins', kbCtrlIns, cmCopyIL, hcNoContext,
                       NewItem('Cu~t~ ', 'Shift+Del', kbShiftDel, cmCutIL, hcNoContext,
                       NewLine(
                       NewItem('~P~aste ', 'Shift+Ins', kbShiftIns, cmPasteIL, hcNoContext,
                       nil)))));
  ACntlMenu^.Default := ACntlMenu^.Items;
end;


initialization
  RegisterDialogs;
  CreatemenuPopUp;

finalization
  DisposeMenu(ACntlMenu);

end.
