unit WSPaletteDsgn;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Memory, Views, App, Dialogs, MsgBox,
     ColorSel, OutLine, ColorTxt, Gauges, Editors, StdDlg;

type
  TWSPaletteDsgn = class;

  PWSPaletteDsgn = TWSPaletteDsgn;

  TWSPaletteDsgn = class(TDialog)
  public
    ColorSel1: PColorSelector;
    Label1: PLabel;
    ColorSel2: PColorSelector;
    Label2: PLabel;
    Label3: PLabel;
    StaticText1: PStaticText;
    Button1: PButton;
    Button2: PButton;
    Button3: PButton;
    Button4: PButton;
    Button5: PButton;
    OutLine1: POutLine;
    ColoredText1: PColoredText;
    OutLine1VS: PScrollBar;
    WG  : PGroup;
    constructor Init; reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    function GetPalette: PPalette; override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    procedure HandleEvent(var Event: TEvent); override;
  private
    APalette   : PPalette;
    CurPalFile : FNameStr;
    procedure ColorSelectorChanged;
    procedure ChangeColor(AColor : Byte);
    procedure NodeColorChanged;
    function getOffsetPalete : Byte;
    procedure SavePalette;
    procedure LoadPalette;
  end;

var
  WSPalletDesign : TWSPaletteDsgn;


implementation

uses System.SysUtils, Menus, WSGlobals;


const
{ Constant identifiers and initializers }
  ColorSel1SelType : TColorSel = csForeground;
  ColorSel2SelType : TColorSel = csBackground;
  OutLine1Foc : Integer = 0;

{ Constant identifiers and initializers }
  IdHistory1 = 1024;
  ListBox1NumCols : Integer = 2;
  Memo1BufSize : Integer = 256;
  OutLine2Foc : Integer = 0;
  BarGauge1MaxVal   : int64   = 100;
  BarGauge1ShowPerc : Boolean = True;
  BarGauge1CanSlide : Boolean = True;


{ Command Constants }
  cmSavePal = 4000;
  cmSavePalFile = 4002;
  cmResetPalette = 4001;
  cmLoadPalFile = 4003;

  AddToWin : shortString =
    #64#65#66#67#68#69#70#71#72#73#74#75#76#77#78#79 +
    #80#81#82#83#84#85#86#87#88#89#90#91#92#93#94#95 +
    #96#97#98#99#100#101#102#103#104#105#106#107#108#109#110#111 +
    #112#113#114#115#116#117#118#119#120#121#122#123#124#125#126#127;

  GrpPal : shortString =  //len = 64
    #33#34#35#36#37#38#39#40#41#42#43#44#45#46#47#48 +
    #49#50#51#52#53#54#55#56#57#58#59#60#61#62#63#64 +
    #65#66#67#68#69#70#71#72#73#74#75#76#77#78#79#80 +
    #81#82#83#84#85#86#87#88#89#90#91#92#93#94#95#96 +
    #97#98#99#100#101#102#103#104#105#106#107#108#109#110#111 +
    #112#113#114#115#116#117#118#119#120#121#122#123#124#125#126#127;

  cmNothing     = 5000;
  cmInActive    = 5001;
  cmBWindow     = 5002;
  cmCWindow     = 5003;
  cmGWindow     = 5004;
  cmBDlg        = 5005;  { Dialog Test }
  cmCDlg        = 5006;  { Dialog Test }
  cmGDlg        = 5007;  { Dialog Test }
  cmDisabled    = 5008;



type
  TColorWindowType = (wcBlue, wcCyan, wcGray);

  TWSWorkDesktop = class;
  TWSWinInterior = class;
  TWSColorWindow = class;
  TWSWorkGroup = class;
  TWSDlgTest = class;

  PWSWorkDesktop = TWSWorkDesktop;
  PWSWinInterior = TWSWinInterior;
  PWSColorWindow = TWSColorWindow;
  PWSWorkGroup   = TWSWorkGroup;
  PWSDlgTest     = TWSDlgTest;

  PRec_DlgTest = ^TRec_DlgTest;
  TRec_DlgTest = packed record
    RRadioButton1 : Longint;
    RCheckBoxes1 : Longint;
    RInputLine1 : String[11];
    RListBox1 : TListBoxRec;
    RMemo1 : TMemoData;
    RBarGauge1 : Gauges.TRecGauge;
  end;

  TWSWorkDesktop = class(TDesktop)
    procedure HandleEvent(var Event: TEvent); override;
  end;

  TWSWinInterior = class(TScroller)
    Lines: PStringCollection;
    constructor Init(var Bounds : TRect; AHScrollBar, AVScrollBar : PScrollBar); reintroduce;
    procedure Draw; override;
    destructor Done; override;
  end;

  TWSColorWindow = class(TWindow)
    ThePalette: PPalette;
    constructor Init(ATitle: TTitleStr; AColorType : TColorWindowType); reintroduce;
    function GetPalette: PPalette; override;
    procedure ChangeBounds(var Bounds: TRect); override;
    procedure RepaintShadow; override;
  end;

  TWSWorkGroup = class(TGroup)
    DT  : PWSWorkDeskTop;
    MB  : PMenuBar;
    SL  : PStatusLine;
    DLG : PDialog;
    constructor Init(var Bounds : TRect); reintroduce;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
  private
    procedure OpenDlgTest(ColorType : TColorWindowType);
  end;


  TWSDlgTest = class(TDialog)
  public
    RadioButton1: PRadioButtons;
    CheckBoxes1: PCheckBoxes;
    Label1: PLabel;
    Label2: PLabel;
    StaticText1: PStaticText;
    Button1: PButton;
    Button2: PButton;
    Button3: PButton;
    InputLine1: PInputLine;
    History1: PHistory;
    Label3: PLabel;
    ListBox1: PListBox;
    Label4: PLabel;
    Memo1: PMemo;
    Label5: PLabel;
    OutLine1: POutLine;
    BarGauge1: PProgressBar;
    Label6: PLabel;
    OutLine1VS: PScrollBar;
    OutLine1HS: PScrollBar;

    TestDlgRec : TRec_DlgTest;
    constructor Init(const APalette : Integer); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    function GetPalette: PPalette; override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure ChangeBounds(var Bounds: TRect); override;
    procedure RepaintShadow; override;
  private
    procedure paletteChange(CT : TColorWindowType);
  end;




{ TWSWorkDesktop }
procedure TWSWorkDesktop.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
end;


{ TWSWinInterior }
constructor TWSWinInterior.Init(var Bounds : TRect; AHScrollBar, AVScrollBar : PScrollBar);
begin
  inherited Init(Bounds, AHScrollBar, AVScrollBar);
  //GrowMode := gfGrowLoX or gfGrowLoY or gfGrowHiX or gfGrowHiY or gfGrowRel;
  GrowMode := gfGrowAll or gfGrowRel;
  DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;

  Lines := TStringCollection.Init(10, 0);
  Lines.Sorted := False;
  Lines.Duplicates := True;

  Lines.Insert(objects.NewStr('This is line 1 of 10'));
  Lines.Insert(objects.NewStr('This line is selected'));
  Lines.Insert(objects.NewStr('This line is normal'));
  Lines.Insert(objects.NewStr('This is line 4 of 10'));
  Lines.Insert(objects.NewStr('This is line 5 of 10'));
  Lines.Insert(objects.NewStr('This is line 6 of 10'));
  Lines.Insert(objects.NewStr('This is line 7 of 10'));
  Lines.Insert(objects.NewStr('This is line 8 of 10'));
  Lines.Insert(objects.NewStr('This is line 9 of 10'));
  Lines.Insert(objects.NewStr('This is line 10 of 10'));
end;

procedure TWSWinInterior.Draw;
var
  B: TDrawBuffer;
  C: Byte;
  I: Integer;
  S: shortString;
  P: PString;
begin
  for I := 0 to Size.Y - 1 do
  begin
    if (Delta.Y + I) = 1 then
      C := GetColor(2)
    else
      C := GetColor(1);
    MoveChar(B, ' ', C, Size.X);
    if Delta.Y + I < Lines.Count then
    begin
      P := Lines.At(Delta.Y + I);
      if P <> nil then
        S := Copy(P^, Delta.X + 1, Size.X)
      else
        S := '';
      MoveStr(B, S, C);
    end;
    WriteLine(0, I, Size.X, 1, B);
  end;
end;

destructor TWSWinInterior.Done;
begin
  if Lines <> nil then
    Lines.Done;
  inherited Done;
end;

{ TWSColorWindow }
//ThePalette: PPalette;
constructor TWSColorWindow.Init(ATitle: TTitleStr; AColorType : TColorWindowType);
var
  R : TRect;
  SV: PScrollBar;
  Interior : PWSWinInterior;
begin
  R.Assign(1, 1, 28, 8);
  case AColorType of
    wcBlue:
      begin

      end;
    wcCyan:
      begin
        R.Assign(3, 3, 30, 10);
      end;
    wcGray:
      begin
        R.Assign(5, 5, 32, 12);
      end;
  end;
  inherited Init(R, ATitle, wnNoNumber);
  Options := Options and (not ofBuffered);
  GrowMode := gfGrowLoX or gfGrowLoY or gfGrowHiX or gfGrowHiY or gfGrowRel;
  DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;

  Self.Palette := Integer(AColorType);
  SV := StandardScrollBar(sbVertical);
  Insert(SV);
  GetExtent(R);
  R.Grow(-1,-1);

  Interior := TWSWinInterior.Init(R, nil, SV);
  Insert(Interior);
end;

function TWSColorWindow.GetPalette: PPalette;
begin
  Result := inherited GetPalette;
end;

procedure TWSColorWindow.ChangeBounds(var Bounds: TRect);
var
  R        : TRect;
  SizeY    : Integer;
begin
  if Owner = nil then Exit;

  Owner.GetBounds(R);
  if Bounds.A.Y < 1 then
  begin
    Bounds.A.Y := 1;
    Bounds.B.Y := Self.Size.Y + 1;
  end;
  SizeY := Bounds.B.Y - Bounds.A.Y;
  if SizeY > Owner.Size.Y -2 then
  begin
    Dec(Bounds.B.Y);
  end;

  if (Bounds.B.Y > (R.B.Y - R.A.Y) - 1) then
  begin
    Dec(Bounds.A.Y);
    Dec(Bounds.B.Y);
  end;
  inherited ChangeBounds(Bounds);
end;

procedure TWSColorWindow.RepaintShadow;
begin
  if Self.Owner.State and sfShadow = 0 then Exit;
  if Self.Owner.State and sfActive = 0 then Exit;
  inherited RepaintShadow;
end;


{ TWSWorkGroup }
constructor TWSWorkGroup.Init(var Bounds : TRect);
var
  R : TRect;
  PSL : PStatusDef;
  PME : PMenu;
begin
  inherited Init(Bounds);
  GrowMode := gfGrowHiX + gfGrowHiY;
  Options := Options or ofFramed;

  GetExtent(R); R.Grow(0,-1);
  DT := TWSWorkDesktop.Init(R);
  DT.Options := DT.Options and (not ofBuffered);
  Insert(DT);

  PSL := NewStatusDef(0, 0,
          NewStatusKey('~F1~ Active', 0, cmNothing,
          NewStatusKey('~F2~ Inactive', 0, cmInactive,
          nil)), nil);

  PME := NewMenu(
             NewSubMenu('Fi~l~e', 0, NewMenu(
               NewItem('~A~ctive', 'F1', 0, cmNothing, 0,
               NewItem('~I~nactive', 'F2', 0, cmInactive, 0,
               nil))),
             NewSubMenu('~V~iews', 0, NewMenu(
               NewSubMenu('~W~indows...', 0, NewMenu(
                 NewItem('~B~lue Window', '', 0, cmBWindow, 0,
                 NewItem('~C~yan Window', '', 0, cmCWindow, 0,
                 NewItem('~G~ray Window', '', 0, cmGWindow, 0,
                 nil)))),
               NewSubMenu('~D~ialogs', 0, NewMenu(
                 NewItem('~B~lue Dialog','', 0, cmBDlg, 0,
                 NewItem('~C~yan Dialog','', 0, cmCDlg, 0,
                 NewItem('~G~ray Dialog','', 0, cmGDlg, 0,
                 nil)))),
             nil))),
           nil)));

  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  SL := TStatusLine.Init(R, PSL);
  Insert(SL);

  GetExtent(R); R.B.Y := R.A.Y + 1;
  MB := TMenuBar.Init(R, PME);
  Insert(MB);

  DLG := nil;
end;

function TWSWorkGroup.GetPalette: PPalette;
const
  P : Pointer = @CPaletteDesign;// @GrpPal;
begin
  Result := P;
end;

procedure TWSWorkGroup.HandleEvent(var Event: TEvent);
var
  CT : TColorWindowType;
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmCWindow: Insert(TWSColorWindow.Init('Cyan Window', wcCyan));
      cmBWindow: Insert(TWSColorWindow.Init('Blue Window', wcBlue));
      cmGWindow: Insert(TWSColorWindow.Init('Gray Window', wcGray));
      cmBDlg, cmCDlg, cmGDlg:
        begin
          CT := TColorWindowType(Event.Command - cmBDlg);
          if DLG = nil then
          begin
            OpenDlgTest(CT);
          end
          else begin
            PWSDlgTest(DLG).paletteChange(CT);
            //DLG.Palette := Integer(CT);
          end;
          ClearEvent(Event);
        end;
    end;
    //ClearEvent(Event);
  end
  else if Event.What = evBroadcast then
  begin
    if Event.Command = cmClose then
    begin
      if (Event.InfoPtr <> nil) and (Event.InfoPtr = DLG) then
      begin
        Self.Delete(DLG);
        DLG.Done;
        DLG := nil;
      end;
    end;
  end;
end;

{ private }

procedure TWSWorkGroup.OpenDlgTest(ColorType : TColorWindowType);
var
  Data : TRec_DlgTest;
  AForm : PWSDlgTest;
begin
  FillChar(Data, SizeOf(TRec_DlgTest), 0);

  Data.RRadioButton1 := 2;
  Data.RCheckBoxes1 := 0;
  Data.RInputLine1 := 'Hello World';
  Data.RListBox1.List := TStringCollection.Init(9, 0);
  PStringCollection(  Data.RListBox1.List).Sorted := False;
  Data.RListBox1.List.Insert(objects.NewStr('Apple'));
  Data.RListBox1.List.Insert(objects.NewStr('Orange'));
  Data.RListBox1.List.Insert(objects.NewStr('Banana'));
  Data.RListBox1.List.Insert(objects.NewStr('Grape'));
  Data.RListBox1.List.Insert(objects.NewStr('Peach'));
  Data.RListBox1.List.Insert(objects.NewStr('Mango'));
  Data.RListBox1.List.Insert(objects.NewStr('Lemon'));
  Data.RListBox1.List.Insert(objects.NewStr('Lime'));
  Data.RListBox1.List.Insert(objects.NewStr('Raisin'));
  Data.RListBox1.Selection := 0;
  Data.RMemo1.Length := 18;
  setLength(Data.RMemo1.Buffer, Data.RMemo1.Length + 1);
  Data.RMemo1.Buffer := ['Y','o','u',' ','c','a','n',' ','w','r','i','t','e',' ',
                         'h','e','r','e',#0];
  Data.RBarGauge1.MaxVal := 100;
  Data.RBarGauge1.CurVal := 25;

  AForm := TWSDlgTest.Init(Integer(ColorType));
  AForm.SetData(Data);
  Self.Insert(AForm);
  Self.DLG := AForm;
end;

{ TWSDlgTest }
constructor TWSDlgTest.Init(const APalette : Integer);
var
  R : objects.TRect;
  PRootOutLine1: PNodeResource;
  ARoot : PNode;
  ARezStream   : TWinResourceStream;
  ARezFile     : TResourceFile;
  CT : TColorWindowType;
begin
  ARezStream := TWinResourceStream.Init('TVWS', TV_RT_RCDATA);
  ARezFile   := TResourceFile.Init(ARezStream);

  CT := TColorWindowType(APalette);

  R.Assign(33, 9, 90, 25);
  inherited Init(R, 'Test Dialog Palette Design');
  Options := ofSelectable or ofTopSelect or ofBuffered or ofCenterX or
             ofCenterY or ofCentered or ofVersion20;

  Flags := wfMove or wfClose;
  GrowMode := gfNull;
  DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Palette := APalette; //dpGrayDialog;

{ **** Instantiating components **** }

  R.Assign(2, 5, 19, 8);
  RadioButton1 := TRadioButtons.Init(R, NewSItem('Radio ~1~',
                                        NewSItem('Radio ~2~',
                                        NewSItem('Radio ~3~',
                                        nil))));
  RadioButton1.Options := ofSelectable or ofFirstClick or ofFramed or
             ofPreProcess or ofPostProcess or ofVersion20;
  RadioButton1.GrowMode := gfNull;
  RadioButton1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(RadioButton1);

  R.Assign(2, 10, 19, 13);
  CheckBoxes1 := TCheckBoxes.Init(R, NewSItem('Check ~X~',
                                     NewSItem('Check ~Y~',
                                     NewSItem('Check ~Z~',
                                     nil))));
  CheckBoxes1.Options := ofSelectable or ofFirstClick or ofFramed or
             ofPreProcess or ofPostProcess or ofVersion20;
  CheckBoxes1.GrowMode := gfNull;
  CheckBoxes1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(CheckBoxes1);

  R.Assign(3, 4, 18, 5);
  Label1 := TLabel.Init(R, '~R~adio Buttons', nil);
  Label1.Options := ofPreProcess or ofPostProcess;
  Label1.GrowMode := gfNull;
  Label1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label1);

  R.Assign(2, 9, 16, 10);
  Label2 := TLabel.Init(R, '~C~heck Boxes', nil);
  Label2.Options := ofPreProcess or ofPostProcess;
  Label2.GrowMode := gfNull;
  Label2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label2);

  R.Assign(2, 14, 19, 15);
  StaticText1 := TStaticText.Init(R, #03'StaticText');
  StaticText1.Options := ofFramed;
  StaticText1.GrowMode := gfNull;
  StaticText1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(StaticText1);

  R.Assign(20, 13, 31, 15);
  Button1 := TButton.Init(R, '~D~efault', cmValid, bfDefault);
  Button1.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button1.GrowMode := gfNull;
  Button1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button1.AmDefault := True;
  Insert(Button1);

  R.Assign(31, 13, 43, 15);
  Button2 := TButton.Init(R, '~N~ormal', cmValid, bfNormal);
  Button2.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button2.GrowMode := gfNull;
  Button2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button2.AmDefault := False;
  Insert(Button2);

  R.Assign(43, 13, 55, 15);
  Button3 := TButton.Init(R, 'Disabled', cmInactive, bfNormal);
  Button3.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button3.GrowMode := gfNull;
  Button3.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button3.AmDefault := False;
  Insert(Button3);

  R.Assign(2, 2, 15, 3);
  InputLine1 := TInputLine.Init(R, 11);
  InputLine1.Options := ofSelectable or ofFirstClick or ofFramed or ofVersion20;
  InputLine1.GrowMode := gfNull;
  InputLine1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(InputLine1);
  InputLine1.ChangeDataInput('Hello World');

  R.Assign(16, 2, 19, 3);
  History1 := THistory.Init(R, nil, IdHistory1);
  History1.Options := ofFramed or ofPostProcess;
  History1.GrowMode := gfNull;
  History1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  History1.RecordHistory('Hello World');
  Insert(History1);

  R.Assign(3, 1, 15, 2);
  Label3 := TLabel.Init(R, '~I~nput Line', nil);
  Label3.Options := ofPreProcess or ofPostProcess;
  Label3.GrowMode := gfNull;
  Label3.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label3);


  R.Assign(21, 2, 40, 7);
  ListBox1 := TListBox.Init(R, ListBox1NumCols, nil);
  ListBox1.Options := ofSelectable or ofFirstClick or ofFramed;
  ListBox1.GrowMode := gfNull;
  ListBox1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(ListBox1);

  R.Assign(22, 1, 32, 2);
  Label4 := TLabel.Init(R, '~L~ist Box', nil);
  Label4.Options := ofPreProcess or ofPostProcess;
  Label4.GrowMode := gfNull;
  Label4.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label4);


  R.Assign(21, 8, 40, 12);
  Memo1 := TMemo.Init(R, nil, nil, nil, Memo1BufSize);
  Memo1.Options := ofSelectable or ofFramed;
  Memo1.GrowMode := gfGrowHiX or gfGrowHiY;
  Memo1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Memo1);

  R.Assign(22, 7, 30, 8);
  Label5 := TLabel.Init(R, '~M~emo', nil);
  Label5.Options := ofPreProcess or ofPostProcess;
  Label5.GrowMode := gfNull;
  Label5.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label5);


  R.Assign(55, 2, 56, 9);
  OutLine1VS := TScrollBar.Init(R);
  Insert(OutLine1VS);

  R.Assign(42, 9, 55, 10);
  OutLine1HS := TScrollBar.Init(R);
  Insert(OutLine1HS);

  PRootOutLine1 := PNodeResource(ARezFile.Get('TVWS.DlgPaletteNode'));
  if PRootOutLine1 <> nil then
  begin
    ARoot := PRootOutLine1.Root;
    PRootOutLine1.Done;
  end
  else
    ARoot := nil;

  R.Assign(42, 2, 55, 9);
  OutLine1 := TOutLine.Init(R, OutLine1HS, OutLine1VS, ARoot);
  OutLine1.Options := ofSelectable or ofFramed;
  OutLine1.GrowMode := gfGrowHiX or gfGrowHiY;
  OutLine1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(OutLine1);

  OutLine1.Foc := OutLine2Foc;
  OutLine1.Update;

  R.Assign(42, 10, 55, 12);
  BarGauge1 := TProgressBar.Init(R, BarGauge1MaxVal, BarGauge1ShowPerc, BarGauge1CanSlide);
  BarGauge1.Options := ofNull;
  BarGauge1.GrowMode := gfNull;
  BarGauge1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(BarGauge1);

  R.Assign(43, 1, 53, 2);
  Label6 := TLabel.Init(R, '~O~ut Line', nil);
  Label6.Options := ofPreProcess or ofPostProcess;
  Label6.GrowMode := gfNull;
  Label6.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label6);

  Label1.link := RadioButton1;
  Label2.link := CheckBoxes1;
  History1.link := InputLine1;
  Label3.link := InputLine1;
  Label4.link := ListBox1;
  Label5.link := Memo1;
  //Label6.link := OutLine1;
  SelectNext(False);

  ARezFile.Done;
  ARezStream.Done;

  Self.paletteChange(CT);
end;

destructor TWSDlgTest.Done;
var
  Data  : TRec_DlgTest;
begin
  Data := TestDlgRec;
  inherited Done;
  setLength(Data.RMemo1.Buffer, 0);
  Data.RListBox1.List.Done;
end;

function TWSDlgTest.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmClose then
  begin
    Result := False;
    postmessage(Owner, evBroadCast, cmClose, Self);
  end;
end;

function TWSDlgTest.GetPalette: PPalette;
begin
  Result := inherited GetPalette;
end;

procedure TWSDlgTest.SetData(var Rec);
var
  Data  : TRec_DlgTest absolute Rec;
begin
  inherited SetData(Data);
  TestDlgRec := Data;
end;

procedure TWSDlgTest.GetData(var Rec);
var
  Data  : TRec_DlgTest absolute Rec;
begin
  //inherited GetData(Data);
end;

procedure TWSDlgTest.HandleEvent(var Event: TEvent);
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

procedure TWSDlgTest.ChangeBounds(var Bounds: TRect);
var
  R        : TRect;
  SizeY    : Integer;
begin
  if Owner = nil then Exit;

  Owner.GetBounds(R);
  if Bounds.A.Y < 1 then
  begin
    Bounds.A.Y := 1;
    Bounds.B.Y := Self.Size.Y + 1;
  end;
  SizeY := Bounds.B.Y - Bounds.A.Y;
  if SizeY > Owner.Size.Y -2 then
  begin
    Dec(Bounds.B.Y);
  end;

  if (Bounds.B.Y > (R.B.Y - R.A.Y) - 1) then
  begin
    Dec(Bounds.A.Y);
    Dec(Bounds.B.Y);
  end;
  inherited ChangeBounds(Bounds);
end;

procedure TWSDlgTest.RepaintShadow;
begin
  if Self.Owner.State and sfShadow = 0 then Exit;
  if Self.Owner.State and sfActive = 0 then Exit;
  inherited RepaintShadow;
end;

procedure TWSDlgTest.paletteChange(CT : TColorWindowType);
var
  sTitle : TTitleStr;
begin
  sTitle := 'Test Dialog Palette Design';
  case CT of
    wcBlue:
      begin
        sTitle := sTitle + ' [Blue]';
      end;
    wcCyan:
      begin
        sTitle := sTitle + ' [Cyan]';
      end;
    wcGray:
      begin
        sTitle := sTitle + ' [Gray]';
      end;
  end;
  Self.Palette:= Integer(CT);
  Self.SetTitle(sTitle);
end;




{ TWSPaletteDsgn }
constructor TWSPaletteDsgn.Init;
var
  R            : objects.TRect;
  PRootOutLine1: PNodeResource;
  PL           : PStringLine;
  ARoot        : PNode;
  ARezStream   : TWinResourceStream;
  ARezFile     : TResourceFile;
begin
  ARezStream := TWinResourceStream.Init('TVWS', TV_RT_RCDATA);
  ARezFile   := TResourceFile.Init(ARezStream);


  R.Assign(4, 4, 113, 31);
  inherited Init(R, 'TV Color Palette Design');
  Options := ofSelectable or ofTopSelect or ofBuffered or ofCenterX or
             ofCenterY or ofCentered or ofVersion20;
  Flags := wfMove or wfClose;
  GrowMode := gfNull;
  DragMode := dmLimitLoY;
  //Palette := dpGrayDialog;
  Palette := dpBlueDialog;

{ **** Instantiating components **** }

  R.Assign(57, 22, 69, 26);
  ColorSel1 := TColorSelector.Init(R, ColorSel1SelType); //csForeground;
  ColorSel1.Options := ofSelectable or ofFirstClick or ofFramed;
  ColorSel1.GrowMode := gfNull;
  ColorSel1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  ColorSel1.Color := 10;
  Insert(ColorSel1);

  R.Assign(58, 21, 68, 22);
  Label1 := TLabel.Init(R, '~F~oreGrnd', nil);
  Label1.Options := ofPreProcess or ofPostProcess;
  Label1.GrowMode := gfNull;
  Label1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label1);

  R.Assign(76, 22, 88, 26);
  ColorSel2 := TColorSelector.Init(R, ColorSel2SelType);  //csBackground;
  ColorSel2.Options := ofSelectable or ofFirstClick or ofFramed;
  ColorSel2.GrowMode := gfNull;
  ColorSel2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  ColorSel2.Color := 0;
  Insert(ColorSel2);

  R.Assign(77, 21, 87, 22);
  Label2 := TLabel.Init(R, '~B~ackgrnd', nil);
  Label2.Options := ofPreProcess or ofPostProcess;
  Label2.GrowMode := gfNull;
  Label2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label2);

  R.Assign(10, 1, 22, 2);
  Label3 := TLabel.Init(R, '~I~tems View', nil);
  Label3.Options := ofPreProcess or ofPostProcess;
  Label3.GrowMode := gfNull;
  Label3.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label3);

  R.Assign(43, 2, 44, 21);
  OutLine1VS := TScrollBar.Init(R);
  Insert(OutLine1VS);

  PRootOutLine1 := PNodeResource(ARezFile.Get('TVWS.PaletteNode'));
  if PRootOutLine1 <> nil then
  begin
    ARoot := PRootOutLine1.Root;
    PRootOutLine1.Done;
  end
  else
    ARoot := nil;

  R.Assign(1, 2, 43, 21);
  OutLine1 := TOutLine.Init(R, nil, OutLine1VS, ARoot);
  OutLine1.Options := ofSelectable or ofFramed;
  OutLine1.GrowMode := gfGrowHiX or gfGrowHiY;
  OutLine1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(OutLine1);

  OutLine1.Foc := OutLine1Foc;
  OutLine1.Update;

  PL := PStringLine(ARezFile.Get('TVWS.StaticTextPalette'));
  R.Assign(71, 22, 74, 25);
  ColoredText1 := TColoredText.Init(R, PL.Line, $0A);
  ColoredText1.Options := ofNull;
  ColoredText1.GrowMode := gfNull;
  ColoredText1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;

  ColoredText1.SetText(PL.Line, False);
  Insert(ColoredText1);

  R.Assign(2, 22, 15, 24);
  Button1 := TButton.Init(R, '~S~ave', cmOK, bfDefault); //cmSavePal, bfDefault);
  Button1.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button1.GrowMode := gfNull;
  Button1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button1.AmDefault := True;
  Insert(Button1);

  R.Assign(10, 24, 27, 26);
  Button2 := TButton.Init(R, 'Save PAL File', cmSavePalFile, bfNormal);
  Button2.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button2.GrowMode := gfNull;
  Button2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button2.AmDefault := False;
  Insert(Button2);

  R.Assign(93, 22, 104, 26);
  Button3 := TButton.Init(R, '~E~xit', cmCancel, bfNormal);
  Button3.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button3.GrowMode := gfNull;
  Button3.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button3.AmDefault := False;
  Insert(Button3);

  R.Assign(20, 22, 37, 24);
  Button4 := TButton.Init(R, '~R~eset Palette', cmResetPalette, bfNormal);
  Button4.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button4.GrowMode := gfNull;
  Button4.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button4.AmDefault := False;
  Insert(Button4);

  R.Assign(33, 24, 53, 26);
  Button5 := TButton.Init(R, '~L~oad PAL File', cmLoadPalFile, bfNormal);
  Button5.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button5.GrowMode := gfNull;
  Button5.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button5.AmDefault := False;
  Insert(Button5);


  //zona windows test
  R.Assign(44, 2, 108, 21);
  WG := TWSWorkGroup.Init(R);
  Insert(WG);

  Label1.link := ColorSel1;
  Label2.link := ColorSel2;
  Label3.link := OutLine1;
  SelectNext(False);

  ARezFile.Done;
  ARezStream.Done;
  PL.Done;

  Self.DisableCommands([cmInactive]);

  CurPalFile := '';
end;

destructor TWSPaletteDsgn.Done;
begin
  Self.EnableCommands([cmInactive]);
  inherited Done;
end;

function TWSPaletteDsgn.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
end;

function TWSPaletteDsgn.GetPalette: PPalette;
begin
  Result := inherited GetPalette;
end;

procedure TWSPaletteDsgn.SetData(var Rec);
var
  Data  : TWSProj absolute Rec;
begin
  APalette := @CPaletteDesign;
  Move(Data.Palette^[0], APalette^[0], Length(APalette^)+1);
end;

procedure TWSPaletteDsgn.GetData(var Rec);
var
  Data  : TWSProj absolute Rec;
begin
  Move(APalette^[0], Data.Palette^[0], Length(APalette^)+1);
end;

procedure TWSPaletteDsgn.HandleEvent(var Event: TEvent);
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
          cmSavePal:
            begin
              { cmOK }
              ClearEvent(Event);
            end;
          cmSavePalFile:
            begin
              SavePalette;
              ClearEvent(Event);
            end;
          cmResetPalette:
            begin
              if MsgBox.MessageBox('If you reset the palette, the changes '+
                                  'you have made will be lost. Press YES to reset.', nil,
                                  mfConfirmation + mfYesButton + mfCancelButton) = cmYes then
              begin
                VIEWS.ResetDesignPalette;
                NodeColorChanged;
              end;
              ClearEvent(Event);
            end;
          cmLoadPalFile:
            begin
              LoadPalette;
              ClearEvent(Event);
            end;
        end;
      end;
    evBroadCast:
      begin
        case Event.Command of
          cmReceivedFocus:
            begin
              if Event.InfoPtr = ColorSel1 then  ////csForeground;
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = ColorSel2 then  //csBackground;
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = OutLine1 then
              begin
                if WG <> nil then
                begin
                  if PWSWorkGroup(WG).DLG <> nil then
                  begin
                    {PWSWorkGroup(WG).DLG.SetState(sfSelected, False);
                    PWSWorkGroup(WG).DLG.SetState(sfFocused, False);
                    ClearEvent(Event);}
                  end;
                end;
              end;
            end;
          cmReleasedFocus:
            begin
              if Event.InfoPtr = ColorSel1 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = ColorSel2 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = OutLine1 then
              begin
                { If required, enter the code }
              end;
            end;
          cmGrabDefault:
            begin
              if Event.InfoPtr = Button1 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = Button2 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = Button3 then
              begin
                { If required, enter the code }
              end;
            end;
          cmReleaseDefault:
            begin
              if Event.InfoPtr = Button1 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = Button2 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = Button3 then
              begin
                { If required, enter the code }
              end;
            end;
          cmOutLineNodeChange:
            begin
              if Event.InfoPtr = OutLine1 then
              begin
                if (WG <> nil) and (PWSWorkGroup(WG).DLG <> nil) then
                begin
                  postmessage(OutLine1, evBroadcast, cmScrollBarChanged, OutLine1.VScrollBar);
                end;
                NodeColorChanged;
              end;
              //ClearEvent(Event);
            end;
          cmOutLineNodeSelected:
            begin
              if Event.InfoPtr = OutLine1 then
              begin
                { If required, enter the code }
              end;
              //ClearEvent(Event);
            end;
          cmOutLineNodeExpanded:
            begin
              if Event.InfoPtr = OutLine1 then
              begin
                { If required, enter the code }
              end;
              //ClearEvent(Event);
            end;
          cmColorChanged:
            begin
              if Event.InfoPtr = ColorSel1 then  //csForeground;
              begin
                ColorSelectorChanged;
              end
              else if Event.InfoPtr = ColorSel2 then  //csBackground;
              begin
                ColorSelectorChanged;
              end;
              ClearEvent(Event);
            end;
        end;
      end;
  end;
end;

{ private }

procedure TWSPaletteDsgn.ColorSelectorChanged;
var
  OffPal: Byte;
begin
  ColoredText1.Attr := getTextAttribute(TCRTCOLOR(ColorSel1.Color),
                                        TCRTCOLOR(ColorSel2.Color));
  OffPal := getOffsetPalete;
  if OffPal <> $FF then
    Self.APalette^[OffPal] := ansichar(ColoredText1.Attr);
end;

procedure TWSPaletteDsgn.ChangeColor(AColor : Byte);
var
  BKGround : TCRTCOLOR;
  FRGround : TCRTCOLOR;
begin
  GetBkFrGoundColors(AColor, BKGround, FRGround);
  ColorSel1.Color := Byte(FRGround);
  ColorSel2.Color := Byte(BKGround);
  ColorSelectorChanged;
end;

procedure TWSPaletteDsgn.NodeColorChanged;
var
  OffPal: Byte;
begin
  OffPal := getOffsetPalete;
  if OffPal <> $FF then
    ChangeColor(Byte(Self.APalette^[OffPal]))
  else
    ChangeColor(Byte(Self.APalette^[1]));
end;

function TWSPaletteDsgn.getOffsetPalete : Byte;
var
  Node : PNode;
  S    : String;
  S1   : shortString;          //GetBkFrGoundColors(Color : Byte; var BKGround, FRGround : TCRTCOLOR);
  Ix   : Integer;
  B    : Byte;
begin
  Result := $FF;
  Node := OutLine1.GetNode(OutLine1.Foc);
  if Node <> nil then
  begin
    S := String(Node^.Text^);
    Ix := S.IndexOf(']');
    if Ix > -1 then
    begin
      S := S.Substring(0, Ix);
      S := S.Replace('[', '');
      S1:= shortString(S);
      if DRIVERS.shortToVal(S1, B) then
        Result := B;
    end;
  end;
end;

procedure TWSPaletteDsgn.SavePalette;
var
  D: PFileDialog;
  Dir, FN, Ext : FNameStr;
  DOS : PDosStream;
begin
  if CurPalFile <> '' then
  begin
    FSplit(CurPalFile, Dir, FN, Ext);
    FN := FN + Ext;
  end
  else
    FN := 'NONAME';
  D := TFileDialog.Init('*.PAL', 'Save As', FN, fdOKButton, 100);
  if Desktop.ExecView(D) <> cmCancel then
  begin
    D.GetFileName(CurPalFile);
    DOS := TDosStream.Init(CurPalFile, stCreate);
    DOS.Write(APalette^[0], Length(APalette^)+1);
    DOS.Done;
  end;
  D.Done;
end;

procedure TWSPaletteDsgn.LoadPalette;
var
  D: PFileDialog;
  DOS : PDosStream;
begin
  D := TFileDialog.Init('*.PAL', 'Open Palette', '~N~ame', fdOKButton, 100);
  if Desktop.ExecView(D) <> cmCancel then
    D.GetFileName(CurPalFile);
  D.Done;
  if CurPalFile = '' then Exit;

  DOS := TDosStream.Init(CurPalFile, stOpenRead);
  if DOS.Status = stOK then
  begin
    DOS.Read(APalette^[0], Length(APalette^)+1);
  end;
  DOS.Done;
end;


initialization
  WSPalletDesign := nil;

end.
