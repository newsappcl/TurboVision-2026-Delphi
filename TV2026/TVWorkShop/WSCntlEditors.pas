unit WSCntlEditors;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses System.SysUtils, Objects, Drivers, Memory, Views, Menus, Dialogs, App,
     MsgBox, Validate, COLORTXT, Editors, ColorSel, HISTLIST, OutLine,
     WSGlobals, WSDefs, WSForms, WSControls;

type
  TWSLabelEditor = class;
  TWSSetupView = class;
  TWSButtonEditor = class;
  TWSInputLineEditor = class;
  TWSCntlLabelEditor = class;
  TWSCntlStTxtEditor = class;
  TWSCntlColorTxtEditor = class;
  TWSCntlParamTextEditor = class;
  TWSCntlHistoryEditor = class;
  TWSCntlBarGaugeEditor = class;
  TWSCntlRadioButtonsEditor = class;
  TWSCntlCheckBoxEditor = class;
  TWSCntlMultiCheckEditor = class;
  TWSCntlMemoEditor = class;
  TWSCntlListBoxEditor = class;
  TWSCntlTerminalEditor = class;
  TWSCntlOutLineEditor = class;
  TWSColorSelEditor = class;

  PWSLabelEditor = TWSLabelEditor;
  PWSSetupView = TWSSetupView;
  PWSButtonEditor = TWSButtonEditor;
  PWSInputLineEditor = TWSInputLineEditor;
  PWSCntlLabelEditor = TWSCntlLabelEditor;
  PWSCntlStTxtEditor = TWSCntlStTxtEditor;
  PWSCntlColorTxtEditor = TWSCntlColorTxtEditor;
  PWSCntlParamTextEditor = TWSCntlParamTextEditor;
  PWSCntlHistoryEditor = TWSCntlHistoryEditor;
  PWSCntlBarGaugeEditor = TWSCntlBarGaugeEditor;
  PWSCntlRadioButtonsEditor = TWSCntlRadioButtonsEditor;
  PWSCntlCheckBoxEditor = TWSCntlCheckBoxEditor;
  PWSCntlMultiCheckEditor = TWSCntlMultiCheckEditor;
  PWSCntlMemoEditor = TWSCntlMemoEditor;
  PWSCntlListBoxEditor = TWSCntlListBoxEditor;
  PWSCntlTerminalEditor = TWSCntlTerminalEditor;
  PWSCntlOutLineEditor = TWSCntlOutLineEditor;
  PWSColorSelEditor = TWSColorSelEditor;

  TLinkList = array of PView;
  THCCMD = (hccmd_null, hccmd_ok, hccmd_error, hccmd_error_no_show);

  TWSLabelEditor = class(TLabel)
    LLinks     : TLinkList;
    LinkedRect : TRect;
    constructor Init(var Bounds: TRect; const AText: shortString; ALLinks : TLinkList);
      reintroduce;
    destructor Done; override;
    procedure HandleEvent(var Event: TEvent); override;
  end;

  PCommonSetUp = ^TCommonSetUp;
  TCommonSetUp = packed record
    CbtlType     : TChildsForm;
    ViewCntl     : PView;
    ParentBounds : TRect;
    hcName       : ThcName;
    IdView       : TIdControl;
    Modified     : Boolean;
  end;

  TWSSetupView = class(TDialog)
    Common       : TCommonSetUp;
    OwnerRect    : TRect;

    InputhcName  : PInputLine;
    InputhcVal   : PInputLine;
    IOX, IOY     : PInputLine; //origin
    SOX, SOY     : PInputLine; //Size
    Grow         : PCheckBoxes;
    Drag         : PCheckBoxes;
    Opts         : PCheckBoxes;
    IdCntlTxt    : PColoredText;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetLimitsOriginSize(OriginPos : TPoint);
  end;


  PWSButtonEdDat = ^TWSButtonEdDat;
  TWSButtonEdDat = packed record
    Indx     : Integer;
    Button   : PWSButton;
    IdButton : TIdControl;
    cmName   : TcmName;
    hcName   : ThcName;
  end;

  TWSButtonEditor = class(TDialog)
    DataCntl   : PWSButtonEdDat;
    InputName  : PInputLine;
    InputTitle : PInputLine;
    InputcmName: PInputLine;
    InputcmVal : PInputLine;
    ButtonFlags: PCheckBoxes;
    AmDefault  : PCheckBoxes;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSButtonEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
  end;

  PWSInputLineEdDat = ^TWSInputLineEdDat;
  TWSInputLineEdDat = packed record
    Indx     : Integer;
    InputLine: PWSInputLine;
    IdILine  : TIdControl;
    hcName   : ThcName;
  end;

  TWSInputLineEditor = class(TDialog)
    DataCntl   : PWSInputLineEdDat;
    InputName  : PInputLine;
    InputText  : PInputLine;
    InputMaxLen: PInputLine;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSInputLineEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
  end;

  PWSLabelEdDat = ^TWSLabelEdDat;
  TWSLabelEdDat = packed record
    Indx     : Integer;
    LabelCntl: PWSLabel;
    Idlabel  : TIdControl;
    LinkId   : TIdControl;
    LinkType : TChildsForm;
    hcName   : ThcName;
  end;

  TWSCntlLabelEditor = class(TDialog)
    DataCntl   : PWSLabelEdDat;
    InputName  : PInputLine;
    InputText  : PInputLine;
    IdLinkTxt  : PColoredText;
    LinkView   : PWSLinksList;
    LinkList   : PCollection;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSLabelEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
    procedure SelectLink;
    function IndexOfLink(Id : TIdControl; var P : PWSCntlsToLink) : Integer;
  end;

  PWSStaticTxtEdDat = ^TWSStaticTxtEdDat;
  TWSStaticTxtEdDat = packed record
    Indx     : Integer;
    StTxtCntl: PWSStaticTxt;
    IdStatic : TIdControl;
    hcName   : ThcName;
    MemoData : TMemoData;
  end;

  TWSCntlStTxtEditor = class(TDialog)
    DataCntl   : PWSStaticTxtEdDat;
    InputName  : PInputLine;
    InputText  : PWSFormMemo;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSStaticTxtEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
  end;

  PWSColorTxtEdDat = ^TWSColorTxtEdDat;
  TWSColorTxtEdDat = packed record
    Indx        : Integer;
    ColorTxtCntl: PWSColoredTxt;
    IdColor     : TIdControl;
    hcName      : ThcName;
    MemoData    : TMemoData;
    Color       : Byte;
  end;

  TWSCntlColorTxtEditor = class(TDialog)
    DataCntl    : PWSColorTxtEdDat;
    InputName   : PInputLine;
    InputText   : PWSFormMemo;

    ForegrSel   : PColorSelector;
    BackgrSel   : PColorSelector;
    ColorDisplay: PColorDisplay;
    BakSel      : PColorSelector;
    Attrib      : Byte;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSColorTxtEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
  end;

  PWSParamTxtEdDat = ^TWSParamTxtEdDat;
  TWSParamTxtEdDat = packed record
    Indx        : Integer;
    ParamTxtCntl: PWSParamTxt;
    IdParamTxt  : TIdControl;
    hcName      : ThcName;
    MemoData    : TMemoData;
    ParamCount  : Integer;
    ListParams  : PCollection;
  end;

  TWSCntlParamTextEditor = class(TDialog)
    DataCntl    : PWSParamTxtEdDat;
    InputName   : PInputLine;
    InputText   : PWSFormMemo;
    CountParam  : PParamText;
    ParamType   : PWSFormRadioButton;
    ParamName   : PInputLine;
    ParamVal    : PInputLine;
    ParamsView  : PWSParamsList;
    ParamCount  : Integer;
    LocParamList: PCollection;
    PEdit       : PWSDataParams;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSParamTxtEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
    procedure ParamTypeChanged(AType : TWSParamType);
    procedure AddParam;
    procedure CanEdit;
    procedure DeleteParam;
  end;

  PWSHistoryEdDat = ^TWSHistoryEdDat;
  TWSHistoryEdDat = packed record
    Indx       : Integer;
    HistoryCntl: PWSHistory;
    IdHistory  : TIdControl;
    LinkInputId: TIdControl;
    LinkType   : TChildsForm;
    hcName     : ThcName;
  end;

  TWSCntlHistoryEditor = class(TDialog)
    DataCntl   : PWSHistoryEdDat;
    InputName  : PInputLine;
    InputText  : PInputLine;
    IdLinkTxt  : PColoredText;
    LinkView   : PWSLinksList;
    LinkList   : PCollection;
    LastId     : Word;
    InputHist  : PInputLine;
    HistView   : PWSHistList;
    CheckRec   : PCheckBoxes;
    ListHist   : PCollection;
    PEdit      : PStringLine;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSHistoryEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
    procedure SelectLink;
    function IndexOfLink(Id : TIdControl; var P : PWSCntlsToLink) : Integer;
    procedure AddHist;
    procedure EditHist;
    procedure DeleteHist;
  end;

  PWSBarGaugeEdDat = ^TWSBarGaugeEdDat;
  TWSBarGaugeEdDat = packed record
    Indx         : Integer;
    BGaugeCntl   : PWSBarGauge;
    IdBGauge     : TIdControl;
    hcName       : ThcName;
  end;

  TWSCntlBarGaugeEditor = class(TDialog)
    DataCntl    : PWSBarGaugeEdDat;
    InputName   : PInputLine;
    InputMax    : PInputLine;
    InputCurrent: PInputLine;
    CheckShow   : PCheckBoxes;
    LastSizeY   : Integer;
    LastShow    : Boolean;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSBarGaugeEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
  end;

  PWSRadioBttEdDat = ^TWSRadioBttEdDat;
  TWSRadioBttEdDat = packed record
    Indx         : Integer;
    RadioButtCntl: PWSRadioButtons;
    IdRadioButt  : TIdControl;
    hcName       : ThcName;
  end;

  TWSCntlRadioButtonsEditor = class(TDialog)
    DataCntl    : PWSRadioBttEdDat;
    InputName   : PInputLine;
    InputText   : PInputLine;
    ItemView    : PWSClustersList;
    ClusterList : PStringCollection;
    PEdit       : PString;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSRadioBttEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
    procedure InsertItem;
    procedure EditItem;
    procedure DeleteItem;
  end;

  PWSChkBoxEdDat = ^TWSChkBoxEdDat;
  TWSChkBoxEdDat = packed record
    Indx       : Integer;
    ChkBoxCntl : PWSCheckBoxes;
    IdChkBox   : TIdControl;
    hcName     : ThcName;
  end;

  TWSCntlCheckBoxEditor = class(TDialog)
    DataCntl    : PWSChkBoxEdDat;
    InputName   : PInputLine;
    InputText   : PInputLine;
    ItemView    : PWSClustersList;
    ClusterList : PStringCollection;
    PEdit       : PString;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSChkBoxEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
    procedure InsertItem;
    procedure EditItem;
    procedure DeleteItem;
  end;

  PWSMultiChkEdDat = ^TWSMultiChkEdDat;
  TWSMultiChkEdDat = packed record
    Indx         : Integer;
    MultiChkCntl : PWSMultiCheck;
    IdMultiChk   : TIdControl;
    hcName       : ThcName;
  end;

  TWSCntlMultiCheckEditor = class(TDialog)
    DataCntl    : PWSMultiChkEdDat;
    InputName   : PInputLine;
    InputText   : PInputLine;
    InputGlyph  : PInputLine;
    RadioFlags  : PRadioButtons;
    ItemView    : PWSClustersList;
    ClusterList : PStringCollection;
    PEdit       : PString;
    LastFlag    : Integer;
    MaxItems    : Integer;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSMultiChkEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
    procedure InsertItem;
    procedure EditItem;
    procedure DeleteItem;
    procedure ChangedFlags;
  end;

  PWSMemoEdDat = ^TWSMemoEdDat;
  TWSMemoEdDat = packed record
    Indx      : Integer;
    MemoCntl  : PWSMemo;
    IdMemo    : TIdControl;
    hcName    : ThcName;
    MemoData  : TMemoData;
    SCrollBars: Integer;
  end;

  TWSCntlMemoEditor = class(TDialog)
    DataCntl   : PWSMemoEdDat;
    InputName  : PInputLine;
    InputLen   : PInputLine;
    InputText  : PWSFormMemo;
    ChkScrolls : PCheckBoxes;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSMemoEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
  end;

  PWSListBoxEdDat = ^TWSListBoxEdDat;
  TWSListBoxEdDat = packed record
    Indx       : Integer;
    LBoxCntl   : PWSListBox;
    IdListBox  : TIdControl;
    hcName     : ThcName;
    SCrollBars : Integer;
  end;

  TWSCntlListBoxEditor = class(TDialog)
    DataCntl    : PWSListBoxEdDat;
    InputName   : PInputLine;
    InputText   : PInputLine;
    InputColumns: PInputLine;
    ItemView    : PWSListBoxList;
    ChkScrolls  : PCheckBoxes;
    LBoxList    : PStringCollection;
    PEdit       : PString;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSListBoxEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
    procedure InsertItem;
    procedure EditItem;
    procedure DeleteItem;
  end;

  PWSTerminalEdDat = ^TWSTerminalEdDat;
  TWSTerminalEdDat = packed record
    Indx       : Integer;
    Terminal   : PWSTerminal;
    IdTerminal : TIdControl;
    hcName     : ThcName;
    MemoData   : TMemoData;
    SCrollBars : Integer;
    DeviceTxt  : Text;
  end;

  TWSCntlTerminalEditor = class(TDialog)
    DataCntl   : PWSTerminalEdDat;
    InputName  : PInputLine;
    InputLen   : PInputLine;
    InputText  : PWSFormMemo;
    ChkScrolls : PCheckBoxes;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSTerminalEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
  end;

  PWSOutLineEdDat = ^TWSOutLineEdDat;
  TWSOutLineEdDat = packed record
    Indx       : Integer;
    OutLCntl   : PWSOutLine;
    IdOutL     : TIdControl;
    hcName     : ThcName;
    SCrollBars : Integer;
    Root       : PNode;
  end;

  TWSCntlOutLineEditor = class(TDialog)
    DataCntl    : PWSOutLineEdDat;
    InputName   : PInputLine;
    InputText   : PInputLine;
    ChkScrolls  : PCheckBoxes;
    OLine       : POutLine;
    PEdit       : PNode;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSOutLineEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
    procedure AddNode(const JustAdd : Boolean = True);
    procedure EditNode;
    procedure DeleteNode;
  end;

  PWSColorSelEdDat = ^TWSColorSelEdDat;
  TWSColorSelEdDat = packed record
    Indx       : Integer;
    ColorSel   : PWSColorSel;
    IdColorSel : TIdControl;
    hcName     : ThcName;
  end;

  TWSColorSelEditor = class(TDialog)
    DataCntl    : PWSColorSelEdDat;
    InputName   : PInputLine;
    ColorSelType: PRadioButtons;
    AColorSel   : PColorSelector;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSColorSelEdDat); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function ValidData : Boolean;
  private
    procedure SetUpView;
  end;




procedure doSetUpView(Data : PCommonSetUp);
function CheckCommand(IcmName, IcmVal : PInputLine) : THCCMD;

implementation

uses WSMenus;

// GLOBAL FUNCTIONS

function CheckDuplcated(ID : TIdControl; Cntl : PView) : Boolean;
var
  Parent : PWSFormDesign;
  P      : PWSFormCntlDat;
  I      : Integer;
  N      : shortString;
begin
  Result := False;
  if ID = '' then Exit;
  if (Cntl = nil) then Exit;
  if (Cntl.Owner = nil) then Exit;

  Parent := PWSFormDesign(Cntl.Owner);
  if Parent.FormDat.Childs = nil then Exit;
  if Parent.FormDat.Childs.Count = 0 then Exit;
  N := strUpper(ID);
  for I:=0 to Parent.FormDat.Childs.Count-1 do
  begin
    P := Parent.FormDat.Childs.At(I);
    if P.Child <> Cntl then
    begin
      Result := strUpper(P.IdCntl) = N;
      if Result then
        Break;
    end;
  end;
end;

function CheckCommand(IcmName, IcmVal : PInputLine) : THCCMD;
var
  S1, S2 : shortString;
  Res    : Boolean;
  Value  : Word;
  Istrkey: Integer;
  IValKey: Integer;
  Msg    : shortString;
  L      : array[0..1] of NativeInt;
begin
  Result := hccmd_null;
  S1 := IcmName.GetDataInput;
  S2 := IcmVal.GetDataInput;
  Res := CheckCMVALID(S1, S2);
  if not Res then
  begin
    Result := hccmd_error;
    Res := shortToVal(S2, Value);
    Res := IcmVal.Validator.IsValid(S2) and Res;
    if Res then
    begin
      S2 := strUpper(Copy(S1, 1, 2));
      Res := (S2 = 'CM') and (strUpper(S1) <> 'CMVALID') and (Length(S1) > 2);
      if Res then
      begin
        IstrKey := IndexOfCMDPair(S1);
        IValKey := IndexOfCMDPair(Value);
        Res := (IstrKey = -1) and (IValKey = -1);
        if Res then
          Result := hccmd_ok
        else begin
          Msg := 'The value and/or name of the command constant is already reserved ' +
                 'with the following parameters: "%s = %d". ' +
                 'Press "YES" to use the reserved value';
          if IstrKey > -1 then
            IValKey := IstrKey;

          L[0] := NativeInt(@CPairCMDCode[IValKey].KeyStr);
          L[1] := NativeInt(CPairCMDCode[IValKey].KeyCode);
          Value := MsgBox.MessageBox(Msg, @L, mfInformation + mfYesButton + mfNoButton);
          if Value = cmYes then
          begin
            S1 := CPairCMDCode[IValKey].KeyStr;
            ValToshort(S2, CPairCMDCode[IValKey].KeyCode);
            IcmName.ChangeDataInput(S1);
            IcmVal.ChangeDataInput(S2);
            Result := hccmd_ok;
          end
          else
            Result := hccmd_error_no_show;
        end;
      end;
    end;
  end;
end;

function CheckHelpCtx(IhcName, IhcVal : PInputLine) : THCCMD;
var
  S1, S2 : shortString;
  Res    : Boolean;
  Value  : Word;
  Istrkey: Integer;
  IValKey: Integer;
  Msg    : shortString;
  L      : array[0..1] of NativeInt;
begin
  Result := hccmd_null;
  S1 := IhcName.GetDataInput;
  S2 := IhcVal.GetDataInput;
  Res := CheckHCNOCONTEXT(S1, S2);
  if not Res then
  begin
    Result := hccmd_error;
    Res := shortToVal(S2, Value);
    Res := IhcVal.Validator.IsValid(S2) and Res;
    if Res then
    begin
      S2 := strUpper(Copy(S1, 1, 2));
      Res := (S2 = 'HC') and (strUpper(S1) <> 'HCNOCONTEXT') and (Length(S1) > 2);
      if Res then
      begin
        IstrKey := IndexOfHCPair(S1);
        IValKey := IndexOfHCPair(Value);
        Res := (IstrKey = -1) and (IValKey = -1);
        if Res then
          Result := hccmd_ok
        else begin
            Msg := 'The value and/or name of the help context constant is already ' +
                   'reserved with the following parameters: "%s = %d". ' +
                   'Press "Yes" to use it, or "No" to change it.';

          if IstrKey > -1 then
            IValKey := IstrKey;

          L[0] := NativeInt(@CPairHCCode[IValKey].KeyStr);
          L[1] := NativeInt(CPairHCCode[IValKey].KeyCode);
          Value := MsgBox.MessageBox(Msg, @L, mfInformation + mfYesButton + mfNoButton);
          if Value = cmYes then
          begin
            S1 := CPairHCCode[IValKey].KeyStr;
            ValToshort(S2, CPairHCCode[IValKey].KeyCode);
            IhcName.ChangeDataInput(S1);
            IhcVal.ChangeDataInput(S2);
            Result := hccmd_ok;
          end
          else
            Result := hccmd_error_no_show;
        end;
      end;
    end;
  end;
end;

procedure doSetUpView(Data : PCommonSetUp);
var
  D : PWSSetupView;
  R : TRect;
begin
  Data^.Modified := False;
  R.Assign(0, 0, 54, 20);
  D := TWSSetupView.Init(R, 'TV Cntl SetUp View');
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, Data) = cmOK then
  begin
    Data^.Modified := True;
    if Data^.CbtlType <> chd_reserved then
    begin
      PWSFormDesign(Data^.ViewCntl.Owner).Modif := True;
      if Data^.CbtlType in [chd_ListBox, chd_Memo, chd_Outline, chd_Terminal] then
        message(Data^.ViewCntl, evBroadCast, cmCommonChg, nil);
    end;
  end;
end;

function CheckIdParam(NameParam : shortString; AList : PCollection) : Boolean;
var
  I : Integer;
  S1, S2 : shortString;
  P   : PWSDataParams;
begin
  Result := True;
  S1 := DRIVERS.strUpper(NameParam);
  for I:=0 to AList.Count-1 do
  begin
    P  := AList.At(I);
    S2 := DRIVERS.strUpper(P.ParamName);
    Result := S1 <> S2;
    if not Result then
      Break;
  end;
end;

function CkeckAndCreateParamItem(sVal, sName : shortString; AType : TWSParamType;
                                 var P : PWSDataParams) : Boolean;
var
  S    : shortString;
  sAnsi: TStrAnsi;
  iVal : Integer;
  nVal : NativeInt;
begin
  Result := False;
  P := nil;
  case AType of
    wsdt_ansichar:
      begin
        Result := Length(sVal) = 1;
        if not Result then
        begin
          Result := sVal[1] = ansichar('#');
          if Result then
          begin
            S := Copy(sVal, 2, Length(sVal)-1);
            Result := DRIVERS.shortToVal(S, iVal);
          end;
        end;
        if Result then
        begin
          sAnsi := sVal;
          P := TWSDataParams.Init(wsdt_ansichar, sName, sAnsi);
        end;
      end;
    wsdt_pstring:
      begin
        Result := Length(sVal) > 0;
        if Result then
          P := TWSDataParams.Init(wsdt_pstring, sName, sVal);
      end;
    wsdt_dec:
      begin
        Result := DRIVERS.shortToVal(sVal, nVal);
        if Result then
          P := TWSDataParams.Init(wsdt_dec, sName, nVal);
      end;
    wsdt_hex:
      begin
        Result := DRIVERS.shortToVal(sVal, nVal);
        if Result then
          P := TWSDataParams.Init(wsdt_hex, sName, nVal);
      end;
  end;
end;

{ TWSLabelEditor }

constructor TWSLabelEditor.Init(var Bounds: TRect; const AText: shortString; ALLinks : TLinkList);
var
  I : Integer;
  P : PView;
  R : TRect;
begin
  inherited Init(Bounds, AText, nil);
  LLinks := ALLinks;
  GetBounds(LinkedRect);
  for I:=0 to Length(LLinks) - 1 do
  begin
    P := LLinks[I];
    P.GetBounds(R);

    if R.A.X < LinkedRect.A.X then
      LinkedRect.A.X := R.A.X;
    if R.A.Y < LinkedRect.A.Y then
      LinkedRect.A.Y := R.A.Y;

    if R.B.X > LinkedRect.B.X then
      LinkedRect.B.X := R.B.X;

    if R.B.Y > LinkedRect.B.Y then
      LinkedRect.B.Y := R.B.Y;
  end;
end;

destructor TWSLabelEditor.Done;
begin
  setLength(LLinks, 0);
  inherited Done;
end;

procedure TWSLabelEditor.HandleEvent(var Event: TEvent);
var
  C: ansichar;
  cCode : ansiChar;
  AText : shortString;

  function Distance(P1, P2 : TPoint) :Integer;
  begin
    Result := ((P1.X - P2.X)*(P1.X - P2.X)) + ((P1.Y - P2.Y)*(P1.Y - P2.Y));
  end;

  procedure FocusLink;
  var
    I       : Integer;
    ALink   : PView;
    SelLink : PView;
    PM      : TPoint;
    P1, P2  : TPoint;
    P3, P4  : TPoint;
    R       : TRect;
    Count   : Integer;
    D1, D2  : Integer;
    D3, D4  : Integer;
    DRun    : Integer;
    DLow    : Integer;
  begin
    if Event.What = evMouseDown then
    begin
      Count := Length(LLinks);
      if Count = 1 then
      begin
        ALink := LLinks[0];
        if (ALink <> nil) and ((ALink.Options and ofSelectable) <> 0) then
        begin
          ALink.Focus;
          ClearEvent(Event);
        end;
      end
      else begin
        Owner.MakeLocal(Event.Where, PM);
        SelLink := nil;
        DLow := 0;
        for I:=0 to Length(LLinks)-1 do
        begin
          ALink := LLinks[I];
          if (ALink <> nil) and ((ALink.Options and ofSelectable) <> 0) then
          begin
            Alink.GetBounds(R);
            P1 := R.A;
            P4 := R.B;
            P2.Assign(P4.X, P1.Y);
            P3.Assign(P1.X, P4.Y);
            D1 := Distance(PM, P1);
            DRun := D1;
            D2 := Distance(PM, P2);
            if D2 < DRun then
              DRun := D2;
            D3 := Distance(PM, P3);
            if D3 < DRun then
              DRun := D3;
            D4 := Distance(PM, P4);
            if D4 < DRun then
              DRun := D4;
            if I = 0 then
            begin
              DLow := DRun;
              SelLink := ALink;
            end
            else if DRun < DLow then
            begin
              DLow := DRun;
              SelLink := ALink;
            end;
          end;
        end;
        if (SelLink <> nil) then
        begin
          SelLink.Focus;
          ClearEvent(Event);
        end;
      end;
    end
    else if Event.What = evKeyDown then
    begin
      for I:=0 to Length(LLinks)-1 do
      begin
        ALink := LLinks[I];
        if (ALink <> nil) and ((ALink.Options and ofSelectable) <> 0) then
        begin
          ALink.Focus;
          ClearEvent(Event);
          Break;
        end;
      end;
    end;
  end;

  function IsLighth : Boolean;
  var
    I : Integer;
  begin
    Result := False;
    for I:=0 to Length(LLinks)-1 do
    begin
      Result := (LLinks[I].State and sfFocused) <> 0;
      if Result then
      begin
        Result := Result;
        Break;
      end;
    end;
  end;

begin
  //inherited HandleEvent(Event); { Delega nativamente a TStaticText.HandleEvent }
  if Event.What = evMouseDown then
    FocusLink
  else if Event.What = evKeyDown then
  begin
    Self.GetText(AText);
    C := DRIVERS.TVHotKey(AText);
    if (GetAltCode(C) = Event.KeyCode) then
      FocusLink
    else if (C <> #0) and (Owner.Phase = phPostProcess) then
    begin
      cCode := UpCase(Event.CharCode);
      if cCode = C then
        FocusLink;
    end;
  end
  else if Event.What = evBroadcast then
  begin
    if ((Event.Command = cmReceivedFocus) or (Event.Command = cmReleasedFocus))
      and (Length(LLinks) > 0) then
    begin
      Light := IsLighth;
    end;
  end;
end;


{ TWSSetupView }
constructor TWSSetupView.Init(var Bounds: TRect; ATitle: TTitleStr);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
begin
  inherited Init(Bounds, ATitle);
  FillChar(Common, SizeOf(TCommonSetUp), 0);
  OwnerRect.Assign(0, 0, 0, 0);

  Y := 2;
  R.Assign(2, Y, 26, Y+1);
  P := TInputLine.Init(R, 30);
  Insert(P);
  InputhcName := PInputLine(P);
  F := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputhcName.Validator := F;
  InputhcName.ChangeDataInput('hcNoContext');
  InputhcName.Options := InputhcName.Options or ofFramed;

  R.Assign(27, Y, 33, Y+1);
  P := TInputLine.Init(R, 5);
  Insert(P);
  InputhcVal := PInputLine(P);
  F := TRangeValidatorConstMenu.Init(1, 65535, 0);
  InputhcVal.Validator := F;
  InputhcVal.ChangeDataInput('0');
  R.Assign(3, Y-1, 23, Y);
  P := TWSLabelEditor.Init(R, '~H~elp Ctx. & Value:', [InputhcName,InputhcVal]);
  Insert(P);
  InputhcVal.Options := InputhcVal.Options or ofFramed;

  Y := 6;
  R.Assign(2, Y, 9, Y+1);
  IOX := TInputLine.Init(R, 3);
  Insert(IOX);
  F := TRangeValidator.Init(1, 1);
  IOX.Validator := F;
  IOX.ChangeDataInput('1');
  IOX.Options := IOX.Options or ofFramed;

  R.Assign(10, Y, 17, Y+1);
  IOY := TInputLine.Init(R, 3);
  Insert(IOY);
  F := TRangeValidator.Init(1, 1);
  IOY.Validator := F;
  IOY.ChangeDataInput('1');
  IOY.Options := IOY.Options or ofFramed;

  R.Assign(3, Y-2, 17, Y-1);
  P := TWSLabelEditor.Init(R, '~O~rigin (X,Y)', [IOX, IOY]);
  Insert(P);
  P.Options := P.Options or ofFramed;

  R.Assign(18, Y, 25, Y+1);
  SOX := TInputLine.Init(R, 3);
  Insert(SOX);
  F := TRangeValidator.Init(1, 1);
  SOX.Validator := F;
  SOX.ChangeDataInput('1');
  SOX.Options := SOX.Options or ofFramed;

  R.Assign(26, Y, 33, Y+1);
  SOY := TInputLine.Init(R, 3);
  Insert(SOY);
  F := TRangeValidator.Init(1, 1);
  SOY.Validator := F;
  SOY.ChangeDataInput('1');
  SOY.Options := SOY.Options or ofFramed;

  R.Assign(18, Y-2, 33, Y+1);
  P := TWSLabelEditor.Init(R, 'Si~z~e (X,Y)', [SOX, SOY]);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 9;
  R.Assign(2, Y, 16, Y+5);
  Grow := TCheckBoxes.Init(R, NewSItem('GrowLoX',  //gfGrowLoX = $01;
                              NewSItem('GrowLoY',  //gfGrowLoY = $02;
                              NewSItem('GrowHiX',  //gfGrowHiX = $04;
                              NewSItem('GrowHiY',  //gfGrowHiY = $08;
                              NewSItem('GrowRel',  //gfGrowRel = $10;
                              nil))))));

  //gfGrowAll = $0F = gfGrowLoX + gfGrowLoY + gfGrowHiX + gfGrowHiY

  Grow.Options := Grow.Options or ofFramed;
  Insert(Grow);
  R.Assign(3, Y-1, 14, Y);
  P := TLabel.Init(R, 'G~r~ow Mode:', Grow);
  Insert(P);

  R.Assign(17, Y, 33, Y+6);
  Drag := TCheckBoxes.Init(R, NewSItem('DragMove',  //dmDragMove = $01;
                              NewSItem('DragGrow',  //dmDragGrow = $02;
                              NewSItem('LimitLoX',  //dmLimitLoX = $10;
                              NewSItem('LimitLoY',  //dmLimitLoY = $20;
                              NewSItem('LimitHiX',  //dmLimitHiX = $40;
                              NewSItem('LimitHiY',  //dmLimitHiY = $80;
                              nil)))))));

  //dmLimitAll = $F0 = dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY

  Drag.Options := Grow.Options or ofFramed;
  Insert(Drag);
  R.Assign(18, Y-1, 30, Y);
  P := TLabel.Init(R, '~D~rag Mode:', Drag);
  Insert(P);

  Y := 2;
  R.Assign(34, Y, 52, Y+14);
  Opts := TCheckBoxes.Init(R, NewSItem('Selectable',
                              NewSItem('TopSelect',
                              NewSItem('FirstClick',
                              NewSItem('Framed',
                              NewSItem('PreProcess',
                              NewSItem('PostProcess',
                              NewSItem('Buffered',
                              NewSItem('Tileable',
                              NewSItem('CenterX',
                              NewSItem('CenterY',
                              NewSItem('Centered',
                              NewSItem('Validate',
                              NewSItem('Version20',
                              NewSItem('Reserved', nil)))))))))))))));
  Opts.Options := Opts.Options or ofFramed;
  Insert(Opts);
  R.Assign(35, Y-1, 44, Y);
  P := TLabel.Init(R, 'Op~t~ions:', Opts);
  Insert(P);

  R.Assign(31, 17, 41, 19);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(42, 17, 52, 19);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  R.Assign(2, 17, 29, 18);
  IdCntlTxt := TColoredText.Init(R, #3'', $4F); //$4F); //$0A);
  Insert(IdCntlTxt);
  IdCntlTxt.Options := IdCntlTxt.Options or ofFramed;

  InputhcName.Select;
end;

destructor TWSSetupView.Done;
begin
  inherited Done;
end;

function TWSSetupView.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSSetupView.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
end;

procedure TWSSetupView.SetData(var Rec);
var
  Data    : TCommonSetUp absolute Rec;
  S       : shortString;
  AGrow   : Byte;
  ADrag   : Byte;
  AOpts   : Word;
begin
  Common := Data;

  if Common.CbtlType <> chd_reserved then
  begin
    Common.ViewCntl.Owner.GetExtent(OwnerRect);
    OwnerRect.Grow(-1, -1);
  end
  else begin
    OwnerRect.Assign(Common.ParentBounds.A, Common.ParentBounds.B);
    //Common.ViewCntl.GetExtent(OwnerRect);
  end;

  DRIVERS.ValToshort(S, Common.ViewCntl.HelpCtx);
  InputhcName.ChangeDataInput(Common.hcName);
  InputhcVal.ChangeDataInput(S);

  DRIVERS.ValToshort(S, Common.ViewCntl.Origin.X);
  IOX.ChangeDataInput(S);

  DRIVERS.ValToshort(S, Common.ViewCntl.Origin.Y);
  IOY.ChangeDataInput(S);

  DRIVERS.ValToshort(S, Common.ViewCntl.Size.X);
  SOX.ChangeDataInput(S);

  DRIVERS.ValToshort(S, Common.ViewCntl.Size.Y);
  SOY.ChangeDataInput(S);

  IdCntlTxt.SetText(#3+'View: '+Common.IdView);
  SetLimitsOriginSize(Common.ViewCntl.Origin);

  InputhcName.Select;

  Grow.Value := 0;
  AGrow := Common.ViewCntl.GrowMode;
  if (AGrow and gfGrowLoX) <> 0  then
    Grow.Press(0);
  if (AGrow and gfGrowLoY) <> 0  then
    Grow.Press(1);
  if (AGrow and gfGrowHiX) <> 0  then
    Grow.Press(2);
  if (AGrow and gfGrowHiY) <> 0  then
    Grow.Press(3);
  if (AGrow and gfGrowRel) <> 0  then
    Grow.Press(4);

  Drag.Value := 0;
  ADrag := Common.ViewCntl.DragMode;
  if (ADrag and dmDragMove) <> 0  then
    Drag.Press(0);
  if (ADrag and dmDragGrow) <> 0  then
    Drag.Press(1);
  if (ADrag and dmLimitLoX) <> 0  then
    Drag.Press(2);
  if (ADrag and dmLimitLoY) <> 0  then
    Drag.Press(3);
  if (ADrag and dmLimitHiX) <> 0  then
    Drag.Press(4);
  if (ADrag and dmLimitHiY) <> 0  then
    Drag.Press(5);

  Opts.Value := 0;
  AOpts := Common.ViewCntl.Options;

  if (AOpts and ofSelectable) <> 0  then
    Opts.Press(0);
  if (AOpts and ofTopSelect) <> 0  then
    Opts.Press(1);
  if (AOpts and ofFirstClick) <> 0  then
    Opts.Press(2);
  if (AOpts and ofFramed) <> 0  then
    Opts.Press(3);
  if (AOpts and ofPreProcess) <> 0  then
    Opts.Press(4);
  if (AOpts and ofPostProcess) <> 0  then
    Opts.Press(5);
  if (AOpts and ofBuffered) <> 0  then
    Opts.Press(6);
  if (AOpts and ofTileable) <> 0  then
    Opts.Press(7);
  if (AOpts and ofCenterX) <> 0  then
    Opts.Press(8);
  if (AOpts and ofCenterY) <> 0  then
    Opts.Press(9);
  if (AOpts and ofCentered) <> 0  then
    Opts.Press(10);
  if (AOpts and ofValidate) <> 0  then
    Opts.Press(11);
  if (AOpts and ofVersion20) <> 0  then
    Opts.Press(12);
  if (AOpts and ofReserved) <> 0  then
    Opts.Press(13);
end;

procedure TWSSetupView.GetData(var Rec);
var
  Data  : TCommonSetUp absolute Rec;
  I     : Integer;
  AGrow : Byte;
  ADrag : Byte;
  AOpts : Word;
begin
  Data.hcName := InputhcName.GetDataInput;
  DRIVERS.shortToVal(InputhcVal.GetDataInput, Data.ViewCntl.HelpCtx);

  DRIVERS.shortToVal(IOX.GetDataInput, Data.ViewCntl.Origin.X);
  DRIVERS.shortToVal(IOY.GetDataInput, Data.ViewCntl.Origin.Y);

  DRIVERS.shortToVal(SOX.GetDataInput, Data.ViewCntl.Size.X);
  DRIVERS.shortToVal(SOY.GetDataInput, Data.ViewCntl.Size.Y);

  AGrow := 0;
  for I:=0 to 4 do
  begin
    if Grow.Mark(I) then
    begin
      case I of
        0: AGrow := AGrow or gfGrowLoX;
        1: AGrow := AGrow or gfGrowLoY;
        2: AGrow := AGrow or gfGrowHiX;
        3: AGrow := AGrow or gfGrowHiY;
        4: AGrow := AGrow or gfGrowRel;
      end;
    end;
  end;
  Data.ViewCntl.GrowMode := AGrow;

  ADrag := 0;
  for I:=0 to 5 do
  begin
    if Drag.Mark(I) then
    begin
      case I of
        0: ADrag := ADrag or dmDragMove;
        1: ADrag := ADrag or dmDragGrow;
        2: ADrag := ADrag or dmLimitLoX;
        3: ADrag := ADrag or dmLimitLoY;
        4: ADrag := ADrag or dmLimitHiX;
        5: ADrag := ADrag or dmLimitHiY;
      end;
    end;
  end;
  Data.ViewCntl.DragMode := ADrag;

  AOpts := 0;
  for I:=0 to 13 do
  begin
    if Opts.Mark(I) then
    begin
      case I of
        0: AOpts := AOpts or ofSelectable;
        1: AOpts := AOpts or ofTopSelect;
        2: AOpts := AOpts or ofFirstClick;
        3: AOpts := AOpts or ofFramed;
        4: AOpts := AOpts or ofPreProcess;
        5: AOpts := AOpts or ofPostProcess;
        6: AOpts := AOpts or ofBuffered;
        7: AOpts := AOpts or ofTileable;
        8: AOpts := AOpts or ofCenterX;
        9: AOpts := AOpts or ofCenterY;
        10: AOpts := AOpts or ofCentered;
        11: AOpts := AOpts or ofValidate;
        12: AOpts := AOpts or ofVersion20;
        13: AOpts := AOpts or ofReserved;
      end;
    end;
  end;
  Data.ViewCntl.Options  := AOpts;
end;

function TWSSetupView.ValidData : Boolean;
var
  pOrigin : TPoint;
  Msg     : shortString;

  function CheckNulls : Boolean;
  begin
    Result := (IOX.GetDataInput <> '') and (IOY.GetDataInput <> '') and
              (SOX.GetDataInput <> '') and (SOY.GetDataInput <> '');
  end;

begin
  Msg := '';
  Result := not (CheckHelpCtx(InputhcName, InputhcVal) in [hccmd_error_no_show, hccmd_error]);
  if Result then
  begin
    Result := CheckNulls;
    if Result then
    begin
      Result := PRangeValidator(IOX.Validator).IsValid(IOX.GetDataInput) and
                PRangeValidator(IOY.Validator).IsValid(IOY.GetDataInput);
      if Result then
      begin
        DRIVERS.shortToVal(IOX.GetDataInput, pOrigin.X);
        DRIVERS.shortToVal(IOY.GetDataInput, pOrigin.Y);
        SetLimitsOriginSize(pOrigin);
        Result := PRangeValidator(SOX.Validator).IsValid(SOX.GetDataInput) and
                  PRangeValidator(SOY.Validator).IsValid(SOY.GetDataInput);
        if Result then
        begin

        end
        else begin
          Msg := 'Control size out of range';
        end;
      end
      else begin
        Msg := 'Origin coordinates out of range';
      end;
    end
    else begin
      Msg := 'The X and Y values for the origin coordinates and size cannot be null.';
    end;
  end
  else
    EditError(eme_hcconst);

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ private }

procedure TWSSetupView.SetLimitsOriginSize(OriginPos : TPoint);
var
  Dims    : TDimCntls;
  SizeLim : TPoint;
begin
  Dims   := GetCntlDim(Common.CbtlType);
  GetLimitSize(OwnerRect, OriginPos, SizeLim);

  PRangeValidator(IOX.Validator).Min := OwnerRect.A.X;
  PRangeValidator(IOX.Validator).Max := OwnerRect.B.X - Dims.Min.X;

  PRangeValidator(IOY.Validator).Min := OwnerRect.A.Y;
  PRangeValidator(IOY.Validator).Max := OwnerRect.B.Y - Dims.Min.Y;

  PRangeValidator(SOX.Validator).Min := Dims.Min.X;
  if Dims.Max.X = -1 then
    PRangeValidator(SOX.Validator).Max := SizeLim.X //- Dims.Min.X
  else
    PRangeValidator(SOX.Validator).Max := Dims.Max.X;

  PRangeValidator(SOY.Validator).Min := Dims.Min.Y;
  if Dims.Max.Y = -1 then
    PRangeValidator(SOY.Validator).Max := SizeLim.Y //- Dims.Min.Y
  else
    PRangeValidator(SOY.Validator).Max := Dims.Max.Y;
end;

{ TWSButtonEditor }

constructor TWSButtonEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                 ADataCntl : PWSButtonEdDat);

var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 2;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdButton);
  InputName.Options := InputName.Options or ofFramed;

  R.Assign(20, Y, 38, Y+1);
  P := TInputLine.Init(R, SizeOf(TTitleStr)-1);
  Insert(P);
  InputTitle := PInputLine(P);
  InputTitle.ChangeDataInput(DataCntl^.Button.GetTitle);
  R.Assign(3, Y-1, 18, Y);
  P := TLabel.Init(R, '~N~ame & Title:', InputName);
  Insert(P);
  InputTitle.Options := InputTitle.Options or ofFramed;

  Y := 5;
  R.Assign(2, Y, 30, Y+1);
  P := TInputLine.Init(R, 30);
  Insert(P);
  InputcmName := PInputLine(P);
  F := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputcmName.Validator := F;
  InputcmName.ChangeDataInput('cmValid');
  InputcmName.Options := InputcmName.Options or ofFramed;

  R.Assign(31, Y, 38, Y+1);
  P := TInputLine.Init(R, 5);
  Insert(P);
  InputcmVal := PInputLine(P);
  F := TRangeValidatorConstMenu.Init(1, 65535, 0);
  InputcmVal.Validator := F;
  InputcmVal.ChangeDataInput('0');
  R.Assign(3, Y-1, 26, Y);
  P := TLabel.Init(R, 'Co~m~mand Name & Value:', InputcmName);
  Insert(P);
  InputcmVal.Options := InputcmVal.Options or ofFramed;

  Y := 8;
  R.Assign(2, Y, 19, Y+4);
  ButtonFlags := TCheckBoxes.Init(R, NewSItem('bf~D~efault',
                                     NewSItem('bf~L~eftJust',
                                     NewSItem('bf~B~roadcast',
                                     NewSItem('bf~G~rabFocus',
                                     nil)))));
  Insert(ButtonFlags);

  R.Assign(3, Y-1, 10, Y);
  Insert(TLabel.Init(R, '~F~lags:', ButtonFlags));
  ButtonFlags.Options := ButtonFlags.Options or ofFramed;

  //

  R.Assign(22, Y, 38, Y+1);
  AmDefault := TCheckBoxes.Init(R, NewSItem('~A~mDefault',
                                     nil));
  Insert(AmDefault);

  R.Assign(23, Y-1, 39, Y);
  Insert(TLabel.Init(R, '~C~onfirm:', AmDefault));
  AmDefault.Options := AmDefault.Options or ofFramed;

  Y := 10;
  R.Assign(22, Y, 38, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;


  R.Assign(17, 14, 27, 16);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(28, 14, 38, 16);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
end;

destructor TWSButtonEditor.Done;
begin
  inherited Done;
end;

function TWSButtonEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSButtonEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSButtonEditor.SetData(var Rec);
var
  Data  : TWSButtonEdDat absolute Rec;
  S1    : shortString;
begin
  InputName.ChangeDataInput(Data.IdButton);
  InputTitle.ChangeDataInput(Data.Button.GetTitle);
  InputcmName.ChangeDataInput(Data.cmName);

  DRIVERS.ValToshort(S1, Data.Button.Command);
  InputcmVal.ChangeDataInput(S1);

  ButtonFlags.Value := Data.Button.Flags;

  if Data.Button.AmDefault then
    AmDefault.Press(0);

  InputName.Select;
end;

procedure TWSButtonEditor.GetData(var Rec);
var
  Data  : TWSButtonEdDat absolute Rec;
begin
  Data.IdButton := InputName.GetDataInput;
  Data.Button.SetTitle(InputTitle.GetDataInput);
  Data.cmName := InputcmName.GetDataInput;
  DRIVERS.shortToVal(InputcmVal.GetDataInput, Data.Button.Command);

  Data.Button.Flags := ButtonFlags.Value;
  Data.Button.AmDefault := AmDefault.Mark(0);
end;

function TWSButtonEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The button identifier name must be ' +
                        'unique and must not be null.';
var
  Msg      : shortString;
  RDat     : THCCMD;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.Button);
    if Result then
    begin
      RDat := CheckCommand(InputcmName, InputcmVal);
      Result := not (RDat = hccmd_error);
      //Result := not (RDat in [hccmd_error_no_show, hccmd_error]);
      if not Result then
        EditError(eme_cmdconst);
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

procedure TWSButtonEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_Button;
  Data^.ViewCntl := Self.DataCntl^.Button;
  DataCntl^.Button.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;

  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

{ TWSInputLineEditor }

constructor TWSInputLineEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSInputLineEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  S : shortString;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdILine);
  InputName.Options := InputName.Options or ofFramed;

  R.Assign(20, Y, 40, Y+1);
  P := TInputLine.Init(R, SizeOf(TTitleStr)-1);
  Insert(P);
  InputText := PInputLine(P);
  InputText.ChangeDataInput(DataCntl^.InputLine.GetDataInput);
  R.Assign(3, Y-1, 25, Y);
  P := TWSLabelEditor.Init(R, '~N~ame & Initial Text:', [InputName,InputText]);
  Insert(P);
  InputText.Options := InputText.Options or ofFramed;

  Y := 5;
  R.Assign(14, Y, 19, Y+1);
  InputMaxLen := TInputLine.Init(R, 3);
  Insert(InputMaxLen);
  DRIVERS.ValToshort(S, DataCntl^.InputLine.MaxLen);
  InputMaxLen.ChangeDataInput(S);
  InputMaxLen.Validator := TRangeValidator.Init(1, 255);

  R.Assign(2, Y, 13, Y+1);
  P := TWSLabelEditor.Init(R, '~M~ax Length', [InputMaxLen]);
  Insert(P);
  InputMaxLen.Options := InputMaxLen.Options or ofFramed;
  P.Options := P.Options or ofFramed;

  R.Assign(20, Y+1, 30, Y+3);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y+1, 40, Y+3);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  Y := 7;
  R.Assign(2, Y, 19, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  InputName.Select;
end;

destructor TWSInputLineEditor.Done;
begin
  inherited Done;
end;

function TWSInputLineEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSInputLineEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSInputLineEditor.SetData(var Rec);
var
  Data  : TWSInputLineEdDat absolute Rec;
  S1    : shortString;
begin
  InputName.ChangeDataInput(Data.IdILine);
  InputText.ChangeDataInput(Data.InputLine.GetDataInput);

  DRIVERS.ValToshort(S1, Data.InputLine.MaxLen);
  InputMaxLen.ChangeDataInput(S1);
  InputName.Select;
end;

procedure TWSInputLineEditor.GetData(var Rec);
var
  Data  : TWSInputLineEdDat absolute Rec;
  S     : shortString;
begin
  Data.IdILine := InputName.GetDataInput;
  DRIVERS.shortToVal(InputMaxLen.GetDataInput, Data.InputLine.MaxLen);

  S := InputText.GetDataInput;
  Data.InputLine.ChangeDataInput(S);
end;

function TWSInputLineEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The inputline identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'In an input line, the length must be between 1 and 255.';
var
  Msg      : shortString;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.InputLine);
    if Result then
    begin
      Result := PRangeValidator(InputMaxLen.Validator).IsValid(InputMaxLen.GetDataInput);
      if not Result then
        Msg := CMsg2;
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ private }
procedure TWSInputLineEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_InputLine;
  Data^.ViewCntl := Self.DataCntl^.InputLine;
  DataCntl^.InputLine.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;


{ TWSCntlLabelEditor }
constructor TWSCntlLabelEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                    ADataCntl : PWSLabelEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  S : shortString;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.Idlabel);
  InputName.Options := InputName.Options or ofFramed;

  DataCntl^.LabelCntl.GetText(S);
  R.Assign(20, Y, 40, Y+1);
  P := TInputLine.Init(R, SizeOf(TTitleStr)-1);
  Insert(P);
  InputText := PInputLine(P);
  InputText.ChangeDataInput(S);
  R.Assign(3, Y-1, 24, Y);
  P := TWSLabelEditor.Init(R, '~N~ame & Label Text:', [InputName,InputText]);
  Insert(P);
  InputText.Options := InputText.Options or ofFramed;

  Y := 6;
  R.Assign(2, Y, 19, Y+1);
  IdLinkTxt := TColoredText.Init(R, #3'None', $4F); //$4F); //$0A);
  Insert(IdLinkTxt);
  IdLinkTxt.Options := IdLinkTxt.Options or ofFramed;

  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~L~ink:', IdLinkTxt);
  Insert(P);

  Y := 8;
  R.Assign(19, Y, 20, Y+5);         //12
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(2, Y, 19, Y+5);
  LinkView := TWSLinksList.Init(R, 1, nil, VS);
  LinkView.SetList(nil);
  Insert(LinkView);
  LinkView.Options := LinkView.Options or ofFramed;

  Y := 11;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  Y := 7;
  R.Assign(20, Y-1, 40, Y+1);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  InputName.Select;
  LinkList := nil;
end;

destructor TWSCntlLabelEditor.Done;
begin
  if LinkList <> nil then
    LinkList.Done;
  inherited Done;
end;

function TWSCntlLabelEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlLabelEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmListItemSelected:
        begin
          SelectLink;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSCntlLabelEditor.SetData(var Rec);
var
  Data  : TWSLabelEdDat absolute Rec;
  S1    : shortString;
  P     : PWSCntlsToLink;
  Indx  : Integer;
begin
  Data.LabelCntl.GetText(S1);
  InputName.ChangeDataInput(Data.Idlabel);
  InputText.ChangeDataInput(S1);

  LinkList := message(Data.LabelCntl.Owner, evBroadCast, cmCntlsToLink, Data.LabelCntl);
  LinkView.SetList(LinkList);


  if Data.LinkId = '' then
  begin
    IdLinkTxt.SetText(#3'None');
    LinkView.FocusItem(0);
  end
  else begin
    Indx := IndexOfLink(Data.LinkId, P);
    IdLinkTxt.SetText(Data.LinkId);
    LinkView.FocusItem(Indx);
  end;
  InputName.Select;
end;

procedure TWSCntlLabelEditor.GetData(var Rec);
var
  Data  : TWSLabelEdDat absolute Rec;
  S1    : shortString;
  P     : PWSCntlsToLink;
begin
  Data.Idlabel := InputName.GetDataInput;
  Data.LabelCntl.SetText(InputText.GetDataInput);
  Self.IdLinkTxt.GetText(S1);
  S1 := shortReplaceChar(S1, #3, #0);
  if strUpper(S1) = 'NONE' then
  begin
    Data.LinkId := '';
    Data.LabelCntl.Link := nil;
    Data.LinkType := chd_reserved;
  end
  else begin
    Data.LinkId := S1;
    IndexOfLink(Data.LinkId, P);
    Data.LabelCntl.Link := P.Cntl;
    Data.LinkType := P.CntlType;
  end;
end;

function TWSCntlLabelEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The label identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'The label text at design time cannot be null.';
var
  Msg      : shortString;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.LabelCntl);
    if Result then
    begin
      Result := Length(Self.InputText.GetDataInput) > 0;
      if Result then
      begin

      end
      else
        Msg := CMsg2;
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;
{ private }

procedure TWSCntlLabelEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_Label;
  Data^.ViewCntl := DataCntl^.LabelCntl;
  DataCntl^.LabelCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TWSCntlLabelEditor.SelectLink;
var
  P2 : PWSCntlsToLink;
begin
  P2 := Self.LinkList.At(LinkView.Focused);
  IdLinkTxt.SetText(#3+P2.Id);
end;

function TWSCntlLabelEditor.IndexOfLink(Id : TIdControl; var P : PWSCntlsToLink) : Integer;
var
  I : Integer;
  S1, S2 : shortString;
  P2 : PWSCntlsToLink;
begin
  S1 := strUpper(Id);
  Result := 0;
  P := LinkList.At(Result);
  for I:=1 to LinkList.Count-1 do
  begin
    P2 := LinkList.At(I);
    S2 := strUpper(P2.Id);
    if S1 = S2 then
    begin
      Result := I;
      P := P2;
      Break;
    end;
  end;
end;

{ TWSCntlStTxtEditor }
constructor TWSCntlStTxtEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                 ADataCntl : PWSStaticTxtEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  S : shortString;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdStatic);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  DataCntl^.StTxtCntl.GetText(S);
  ConvertStaticTextToMemoDat(S, DataCntl^.MemoData);
  Y := 6;
  R.Assign(40,Y,41,Y+5);
  VS := TScrollBar.Init(R);
  Insert(VS);
  R.Assign(2, Y, 40, Y+5);
  P := TWSFormMemo.Init(R, VS, nil, nil, 255);
  Insert(P);
  InputText := PWSFormMemo(P);
  InputText.SetData(DataCntl^.MemoData);
  InputText.Options := InputText.Options or ofFramed;
  R.Assign(3, Y-1, 17, Y);
  P := TLabel.Init(R, 'Static ~T~ext:', InputName);
  Insert(P);

  Y := 12;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  Y := 3;
  R.Assign(20, Y-1, 40, Y+1);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  InputName.Select;
end;

destructor TWSCntlStTxtEditor.Done;
begin
  inherited Done;
end;

function TWSCntlStTxtEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlStTxtEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
    end;
  end
end;

procedure TWSCntlStTxtEditor.SetData(var Rec);
var
  Data  : TWSStaticTxtEdDat absolute Rec;
  S     : shortString;
begin
  InputName.ChangeDataInput(Data.IdStatic);
  Data.StTxtCntl.GetText(S);
  ConvertStaticTextToMemoDat(S, Data.MemoData);
  InputText.SetData(Data.MemoData);
end;

procedure TWSCntlStTxtEditor.GetData(var Rec);
var
  Data  : TWSStaticTxtEdDat absolute Rec;
  S     : shortString;
begin
  Data.IdStatic := InputName.GetDataInput;
  InputText.GetData(Data.MemoData);
  ConvertMemoDatToStaticText(Data.MemoData, S);
  Data.StTxtCntl.SetText(S);
end;

function TWSCntlStTxtEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The statictext identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'A static text control at design time cannot be null '+
                        'or consist solely of whitespace. It must contain ' +
                        'visible letters and/or numbers, with a minimum of 3 ' +
                        'characters.';
var
  Msg      : shortString;
  MemoData : TMemoData;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.StTxtCntl);
    if Result then
    begin
      setLength(MemoData.Buffer, 256);
      FillChar(MemoData.Buffer[0], 256, 0);
      InputText.GetData(MemoData);
      Result := CheckMemoDataNotBlank(MemoData);
      if not Result then
        Msg := CMsg2;
      setLength(MemoData.Buffer, 0);
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ private }

procedure TWSCntlStTxtEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_StaticText;
  Data^.ViewCntl := DataCntl^.StTxtCntl;
  DataCntl^.StTxtCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;


{ TWSCntlColorTxtEditor }
constructor TWSCntlColorTxtEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                       ADataCntl : PWSColorTxtEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  S : shortString;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdColor);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  DataCntl^.ColorTxtCntl.GetText(S);
  ConvertStaticTextToMemoDat(S, DataCntl^.MemoData);
  Y := 6;
  R.Assign(40,Y,41,Y+5);
  VS := TScrollBar.Init(R);
  Insert(VS);
  R.Assign(2, Y, 40, Y+5);
  P := TWSFormMemo.Init(R, VS, nil, nil, 255);
  Insert(P);
  InputText := PWSFormMemo(P);
  InputText.SetData(DataCntl^.MemoData);
  InputText.Options := InputText.Options or ofFramed;
  R.Assign(3, Y-1, 18, Y);
  P := TLabel.Init(R, 'Colored ~T~ext:', InputName);
  Insert(P);

  Y := 3;
  R.Assign(20, Y-1, 40, Y+1);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 19;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  Y := 13;
  R.Assign(2, Y, 14, Y+4);
  ForegrSel := TColorSelector.Init(R, csForeground);
  Insert(ForegrSel);
  R.Assign(3, Y-1, 13, Y);
  P := TLabel.Init(R, '~F~oregrnd', ForegrSel);
  Insert(P);

  R.Assign(28, Y, 40, Y+4);
  BackgrSel := TColorSelector.Init(R, csBackground);
  Insert(BackgrSel);
  R.Assign(29, Y-1, 39, Y);
  P := TLabel.Init(R, '~B~ackgrnd', BackgrSel);
  Insert(P);

  R.Assign(15, Y, 27, Y+4);
  ColorDisplay := TColorDisplay.Init(R, NewStr(ADataCntl^.IdColor + ' '));
  Insert(ColorDisplay);
  ColorDisplay.Options := ColorDisplay.Options or ofFramed;
{
    : TColorDisplay;
}
end;

destructor TWSCntlColorTxtEditor.Done;
begin
  inherited Done;
end;

function TWSCntlColorTxtEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlColorTxtEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmColorForegroundChanged, cmColorBackgroundChanged:
        begin
          Attrib := getTextAttribute(TCRTCOLOR(ForegrSel.Color),
                                     TCRTCOLOR(BackgrSel.Color));
          ColorDisplay.Color^ := Attrib;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSCntlColorTxtEditor.SetData(var Rec);
var
  Data  : TWSColorTxtEdDat absolute Rec;
  S     : shortString;
begin
  InputName.ChangeDataInput(Data.IdColor);
  Data.ColorTxtCntl.GetText(S);
  ConvertStaticTextToMemoDat(S, Data.MemoData);
  InputText.SetData(Data.MemoData);
  Attrib := DataCntl^.Color;
  ColorDisplay.SetColor(Attrib);
  //Data.ColorTxtCntl.Attr := DataCntl^.Color;
end;

procedure TWSCntlColorTxtEditor.GetData(var Rec);
var
  Data  : TWSColorTxtEdDat absolute Rec;
  S     : shortString;
begin
  Data.IdColor := InputName.GetDataInput;
  InputText.GetData(Data.MemoData);
  ConvertMemoDatToStaticText(Data.MemoData, S);
  Data.ColorTxtCntl.SetText(S);
  Data.Color := ColorDisplay.Color^;
  Data.ColorTxtCntl.Attr := Data.Color;
end;

function TWSCntlColorTxtEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The coloredtext identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'A colored text control at design time cannot be null '+
                        'or consist solely of whitespace. It must contain ' +
                        'visible letters and/or numbers, with a minimum of 3 ' +
                        'characters.';
  CMsg3 : shortString = 'At design time, the background color and the text ' +
                        'color cannot be the same.';
var
  Msg      : shortString;
  MemoData : TMemoData;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.ColorTxtCntl);
    if Result then
    begin
      setLength(MemoData.Buffer, 256);
      FillChar(MemoData.Buffer[0], 256, 0);
      InputText.GetData(MemoData);
      Result := CheckMemoDataNotBlank(MemoData);
      if not Result then
        Msg := CMsg2
      else begin
        Result := ForegrSel.Color <> BackgrSel.Color;
        if not Result then
          Msg := CMsg3;
      end;
      setLength(MemoData.Buffer, 0);
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ private }

procedure TWSCntlColorTxtEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_ColoredText;
  Data^.ViewCntl := DataCntl^.ColorTxtCntl;
  DataCntl^.ColorTxtCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;


{ TWSCntlParamTextEditor }
constructor TWSCntlParamTextEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                        ADataCntl : PWSParamTxtEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdParamTxt);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  //DataCntl^.ParamTxtCntl.GetText(S);
  //ConvertStaticTextToMemoDat(S, DataCntl^.MemoData);
  Y := 6;
  R.Assign(50, Y, 51, Y+5);
  VS := TScrollBar.Init(R);
  Insert(VS);
  R.Assign(2, Y, 50, Y+5);
  P := TWSFormMemo.Init(R, VS, nil, nil, 255);
  Insert(P);
  InputText := PWSFormMemo(P);
  InputText.SetData(DataCntl^.MemoData);
  InputText.Options := InputText.Options or ofFramed;
  R.Assign(3, Y-1, 26, Y);
  P := TLabel.Init(R, '~T~ext with parameters:', InputName);
  Insert(P);

  Y:=13;
  R.Assign(2, Y, 19, Y+4);
  ParamType:= TWSFormRadioButton.Init(R, NewSItem('AnsiChar',
                                         NewSItem('PString',
                                         NewSItem('Decimal',
                                         NewSItem('Hexadecimal', nil)))));
  Insert(ParamType);
  ParamType.Options := ParamType.Options or ofFramed;
  R.Assign(3, Y-1, 16, Y);
  P := TLabel.Init(R, 'Para~m~ Type:', ParamType);
  Insert(P);


  R.Assign(50, Y, 51, Y+4);
  VS := TScrollBar.Init(R);
  Insert(VS);
  R.Assign(20, Y, 50, Y+4);
  ParamsView := TWSParamsList.Init(R, 1, nil, VS);
  ParamsView.Options := ParamsView.Options or ofFramed;
  Insert(ParamsView);
  R.Assign(22, Y-1, 35, Y);
  P := TLabel.Init(R, 'Param ~L~ist:', InputName);
  Insert(P);

  Y := 19;
  R.Assign(2, Y, 19, Y+1);
  ParamName := TInputLine.Init(R, 30);
  Insert(ParamName);
  ParamName.Options := ParamName.Options or ofFramed;
  R.Assign(3, Y-1, 16, Y);
  P := TLabel.Init(R, 'Pa~r~am Name:', ParamType);
  Insert(P);
  F := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9']);
  ParamName.Validator := F;

  Y := 21;
  R.Assign(2, Y, 19, Y+1);
  ParamVal := TInputLine.Init(R, 255);
  Insert(ParamVal);
  ParamVal.Options := ParamVal.Options or ofFramed;
  R.Assign(3, Y-1, 16, Y);
  P := TLabel.Init(R, '~T~est Value:', ParamVal);
  Insert(P);
  F := TFilterValidator.Init(['0'..'9']);
  ParamVal.Validator := F;

  Y := 19;
  R.Assign(20, Y-1, 30, Y+1);
  P := TButton.Init(R, '~A~dd', cmAddParam, bfNormal);
  Insert(P);

  R.Assign(30, Y-1, 40, Y+1);
  P := TButton.Init(R, '~E~dit', cmEditParam, bfNormal);
  Insert(P);

  R.Assign(40, Y-1, 50, Y+1);
  P := TButton.Init(R, '~D~elete', cmDelParam, bfNormal);
  Insert(P);

  Y := 3;
  R.Assign(20, Y-1, 50, Y+1);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 21;
  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(40, Y, 50, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  LocParamList := TCollection.Init(5, 1);
  ParamsView.SetList(LocParamList);
  ParamTypeChanged(wsdt_ansichar);
  PEdit := nil;
end;

destructor TWSCntlParamTextEditor.Done;
begin
  LocParamList.Done;
  inherited Done;
end;

function TWSCntlParamTextEditor.Valid(Command: Word): Boolean;
var
  AType : TWSParamType;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmCancel then
  begin
    if PEDit <> nil then
    begin
      Result := False;
      AType := PEDit.DataType;
      PEDit := nil;
      ParamTypeChanged(AType);
    end;
  end;

  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlParamTextEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
      cmAddParam:
        begin
          AddParam;
          ClearEvent(Event);
        end;
      cmDelParam:
        begin
          DeleteParam;
          ClearEvent(Event);
        end;
      cmEditParam:
        begin
          CanEdit;
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmPressRadioBut:
        begin
          if Event.InfoPtr = SElf.ParamType then
            ParamTypeChanged(TWSParamType(ParamType.Value));
          ClearEvent(Event);
        end;
      cmListItemSelected:
        begin
          CanEdit;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSCntlParamTextEditor.SetData(var Rec);
var
  Data  : TWSParamTxtEdDat absolute Rec;
  I     : Integer;
  P1, P2: PWSDataParams;
begin
  InputName.ChangeDataInput(Data.IdParamTxt);
  //Data.ParamTxtCntl.GetText(S);
  //ConvertStaticTextToMemoDat(S, Data.MemoData);
  InputText.SetData(Data.MemoData);
  ParamCount := Data.ParamCount;

  for I:=0 to Data.ListParams.Count-1 do
  begin
    P1 := Data.ListParams.At(I);
    P2 := TWSDataParams.Init(P1);
    LocParamList.Insert(P2);
  end;
  if LocParamList.Count > 0 then
  begin
    ParamsView.SetRange(LocParamList.Count);
    ParamsView.FocusItem(LocParamList.Count-1);
  end;
end;

procedure TWSCntlParamTextEditor.GetData(var Rec);
var
  Data  : TWSParamTxtEdDat absolute Rec;
  S     : shortString;
  I     : Integer;
  P1, P2: PWSDataParams;
begin
  Data.IdParamTxt := InputName.GetDataInput;
  InputText.GetData(Data.MemoData);
  ConvertMemoDatToStaticText(Data.MemoData, S);
  Data.ParamTxtCntl.SetText(S);
  Data.ParamTxtCntl.ParamCount := Self.ParamCount;
  Data.ParamCount := Self.ParamCount;

  Data.ListParams.FreeAll;
  for I:=0 to LocParamList.Count-1 do
  begin
    P1 := LocParamList.At(I);
    P2 := TWSDataParams.Init(P1);
    Data.ListParams.Insert(P2);
  end;
end;

function TWSCntlParamTextEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The paramtext identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'A param text control at design time cannot be null '+
                        'or consist solely of whitespace. It must contain ' +
                        'visible letters and/or numbers, with a minimum of 3 ' +
                        'characters.';
var
  Msg      : shortString;
  MemoData : TMemoData;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.ParamTxtCntl);
    if Result then
    begin
      setLength(MemoData.Buffer, 256);
      FillChar(MemoData.Buffer[0], 256, 0);
      InputText.GetData(MemoData);
      Result := CheckMemoDataNotBlank(MemoData);
      if not Result then
        Msg := CMsg2
      else begin

      end;
      setLength(MemoData.Buffer, 0);
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ private }
procedure TWSCntlParamTextEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_ParamText;
  Data^.ViewCntl := DataCntl^.ParamTxtCntl;
  DataCntl^.ParamTxtCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TWSCntlParamTextEditor.ParamTypeChanged(AType : TWSParamType);
begin
  if PEDit = nil then
  begin
    ParamName.ChangeDataInput('');
    ParamVal.ChangeDataInput('');
  end;
  if ParamVal.Validator <> nil then
    ParamVal.Validator.Done;
  case AType of
    wsdt_ansichar:
      begin
        ParamVal.MaxLen := 4;  //Is Valid #xyz or ansichar
        ParamVal.Validator := TFilterValidator.Init([#1..#255]);
      end;
    wsdt_pstring:
      begin
        ParamVal.MaxLen := 255;
        ParamVal.Validator := TFilterValidator.Init([#32..#127]);
      end;
    wsdt_dec:
      begin
        ParamVal.MaxLen := Round(SizeOf(NativeInt)*2.5);
        ParamVal.Validator := TFilterValidator.Init(['0'..'9']);
      end;
    wsdt_hex:
      begin
        ParamVal.MaxLen := 17;
        ParamVal.Validator := TFilterValidator.Init(['$','0'..'9','A'..'F', 'a'..'f']);
        if PEDit = nil then
          ParamVal.ChangeDataInput('$');
      end;
  end;
  if PEDit = nil then
    ParamName.Select;
end;

procedure TWSCntlParamTextEditor.AddParam;
const
  CMsg1 : shortString = 'The parameter identifier name must be unique and non-null.';
  CMsg2 : shortString = 'Parameter value has not been entered.';
  CMsg3 : shortString = 'The test value for the parameter is incorrect for '+
                        'the selected type.';
var
  Msg   : shortString;
  S1, S2: shortString;
  Res   : Boolean;
  P     : PWSDataParams;
  AName : shortString;
  AValue: shortString;
  AType : TWSParamType;
  Indx  : Integer;
begin
  Msg := '';
  Res := Length(ParamName.GetDataInput) > 0;
  if Res then
  begin
    Res := CheckIdParam(ParamName.GetDataInput, Self.LocParamList);
    if (not Res) and (PEDit <> nil) then
    begin
      S1 := DRIVERS.strUpper(ParamName.GetDataInput);
      S2 := DRIVERS.strUpper(PEDit.ParamName);
      Res := S1 = S2;
    end;
    if Res then
    begin
      Res := Length(ParamVal.GetDataInput) > 0;
      if Res then
      begin
        AName := ParamName.GetDataInput;
        AValue:= ParamVal.GetDataInput;
        AType := TWSParamType(ParamType.Value);
        Res := CkeckAndCreateParamItem(AValue, AName, AType, P);
        if Res then
        begin
          if PEdit <> nil then
          begin
            Indx := LocParamList.IndexOf(PEdit);
            LocParamList.AtFree(Indx);
            LocParamList.AtInsert(Indx, P);
            ParamsView.FocusItem(Indx);
            PEDit := nil;
          end
          else begin
            LocParamList.Insert(P);
            ParamsView.SetRange(LocParamList.Count);
            ParamsView.FocusItem(LocParamList.Count-1);
          end;
          ParamTypeChanged(AType);
        end
        else begin
          Msg := CMsg3;
        end;
      end
      else
        Msg := CMsg2;
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

procedure TWSCntlParamTextEditor.CanEdit;
var
  S : shortString;
begin
  if PEdit = nil then
  begin
    if LocParamList.Count > 0 then
    begin
      PEdit := LocParamList.At(ParamsView.Focused);
      ParamTypeChanged(PEdit.DataType);
      ParamType.Value := Integer(PEdit.DataType);
      ParamName.ChangeDataInput(PEDit.ParamName);
      case PEdit.DataType of
        wsdt_ansichar:
          begin
            ParamVal.ChangeDataInput(PEDit.DataChar);
          end;
        wsdt_pstring:
          begin
            ParamVal.ChangeDataInput(PEDit.DataPString^);
          end;
        wsdt_dec:
          begin
            DRIVERS.ValToshort(S, PEDit.DataDec);
            ParamVal.ChangeDataInput(S);
          end;
        wsdt_hex:
          begin
            S := ClearHexdecimal(objects.QH(Int64(PEdit.DataDec)));
            ParamVal.ChangeDataInput('$'+S);
          end;
      end;
    end;
  end;
end;

procedure TWSCntlParamTextEditor.DeleteParam;
const
  CMsg1 : shortString = 'Parameter cannot be deleted while being edited.';
  CMsg2 : shortString = 'Are you sure you want to delete the parameter "%s"?';
var
  Msg : shortString;
  P   : PWSDataParams;
  L   : NativeInt;
  Indx: Integer;
begin
  Msg := '';
  if PEdit = nil then
  begin
    if LocParamList.Count > 0 then
    begin
      if ParamsView.Focused > -1 then
      begin
        Indx := ParamsView.Focused;
        P := LocParamList.At(Indx);
        L := NativeInt(@P.ParamName);
        if MsgBox.MessageBox(CMsg2, @L, mfConfirmation + mfYesButton +
                             mfNoButton) = cmYes then
        begin
          LocParamList.AtFree(Indx);
          ParamsView.SetRange(LocParamList.Count);
          if Indx > LocParamList.Count-1 then
            Indx := LocParamList.Count - 1;
          if (Indx >= 0) and (Indx <= LocParamList.Count - 1) then
            ParamsView.FocusItem(Indx);
        end;
      end;
    end;
  end
  else
    Msg := CMsg1;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ TWSCntlHistoryEditor }
//TWSCntlLabelEditor
constructor TWSCntlHistoryEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                      ADataCntl : PWSHistoryEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  VS: PScrollBar;
  S : shortString;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdHistory);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  DRIVERS.ValToshort(S, DataCntl^.HistoryCntl.HistoryId);
  R.Assign(20, Y, 40, Y+1);
  P := TInputLine.Init(R, 5);
  Insert(P);
  InputText := PInputLine(P);
  InputText.ChangeDataInput(S);
  InputText.Validator := Validate.TRangeValidator.Init(1, 65535);

  R.Assign(23, Y-1, 36, Y);
  P := TLabel.Init(R, '~H~istory Id:', InputText);
  Insert(P);
  InputText.Options := InputText.Options or ofFramed;

  Y := 5;
  R.Assign(1, Y, 19, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);

  Y := 5;
  R.Assign(20, Y, 40, Y+1);
  CheckRec := TCheckBoxes.Init(R, NewSItem('Record ~H~istory', nil));
  Insert(CheckRec);
  CheckRec.Options := CheckRec.Options or ofFramed;

  Y := 8;
  R.Assign(2, Y, 19, Y+1);
  IdLinkTxt := TColoredText.Init(R, #3'None', $4F); //$4F); //$0A);
  Insert(IdLinkTxt);
  IdLinkTxt.Options := IdLinkTxt.Options or ofFramed;

  R.Assign(3, Y-1, 16, Y);
  P := TLabel.Init(R, 'Input ~L~ink:', IdLinkTxt);
  Insert(P);

  Y := 10;
  R.Assign(19, Y, 20, Y+5);         //12
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(2, Y, 19, Y+8);
  LinkView := TWSLinksList.Init(R, 1, nil, VS);
  LinkView.SetList(nil);
  Insert(LinkView);
  LinkView.Options := LinkView.Options or ofFramed;

  Y := 8;
  R.Assign(40, Y, 41, Y+5);         //12
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(20, Y, 40, Y+5);
  HistView := TWSHistList.Init(R, 1, nil, VS);
  HistView.SetList(nil);
  Insert(HistView);
  HistView.Options := HistView.Options or ofFramed;
  R.Assign(23, Y-1, 38, Y);
  P := TLabel.Init(R, 'His~t~ory List:', HistView);
  Insert(P);


  Y := 10;
  R.Assign(20, Y+5, 40, Y+6);
  InputHist := TInputLine.Init(R, 255);
  Insert(InputHist);
  InputHist.ChangeDataInput('');

  R.Assign(21, Y+4, 38, Y+5);
  P := TLabel.Init(R, 'Histor~y~ String:', InputHist);
  Insert(P);
  InputHist.Options := InputHist.Options or ofFramed;

///////////  HistView   : PWSHistList;
  Y := 17;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~A~dd', cmAddHist, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, '~E~dit', cmEditHist, bfNormal);
  Insert(P);

  R.Assign(25, Y+2, 35, Y+4);
  P := TButton.Init(R, '~D~elete', cmDelHist, bfNormal);
  Insert(P);


  Y := 19;
  R.Assign(1, Y, 9, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(9, Y, 19, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  //P.Options := P.Options or ofFramed;

  InputName.Select;
  LinkList := nil;
  ListHist := TCollection.Init(10, 1);
  LastId := 0;
  PEdit := nil;
end;

destructor TWSCntlHistoryEditor.Done;
begin
  if LinkList <> nil then
    LinkList.Done;
  if ListHist <> nil then
    ListHist.Done;
  inherited Done;
end;

function TWSCntlHistoryEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmCancel then
  begin
    if PEDit <> nil then
    begin
      Result := False;
      PEDit := nil;
      InputHist.ChangeDataInput('');
    end;
  end;

  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlHistoryEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
      cmAddHist:
        begin
          AddHist;
          ClearEvent(Event);
        end;
      cmEditHist:
        begin
          EditHist;
          ClearEvent(Event);
        end;
      cmDelHist:
        begin
          DeleteHist;
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmListItemSelected:
        begin
          SelectLink;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSCntlHistoryEditor.SetData(var Rec);
var
  Data  : TWSHistoryEdDat absolute Rec;
  P     : PWSCntlsToLink;
  Indx  : Integer;
  S     : shortString;
  Count : Word;
  I     : Word;
  PL    : PStringLine;
begin
  InputName.ChangeDataInput(Data.IdHistory);
  DRIVERS.ValToshort(S, Data.HistoryCntl.HistoryId);
  Self.InputText.ChangeDataInput(S);
  LastId := Data.HistoryCntl.HistoryId;

  LinkList := message(Data.HistoryCntl.Owner, evBroadCast, cmCntlsToLink, Data.HistoryCntl);
  LinkView.SetList(LinkList);

  if Data.LinkInputId = '' then
  begin
    IdLinkTxt.SetText(#3'None');
    LinkView.FocusItem(0);
  end
  else begin
    Indx := IndexOfLink(Data.LinkInputId, P);
    IdLinkTxt.SetText(Data.LinkInputId);
    LinkView.FocusItem(Indx);
  end;

  HistView.SetList(ListHist);

  Count := Histlist.HistoryCount(Data.HistoryCntl.HistoryId);
  if Count > 0 then
  begin
    for I:=0 to Count-1 do
    begin
      S := HISTLIST.HistoryStr(Data.HistoryCntl.HistoryId, I);
      if S <> '' then
      begin
        PL := TStringLine.Init(S);
        ListHist.Insert(PL);
      end;
    end;
  end;
  if ListHist.Count > 0 then
  begin
    HistView.SetRange(ListHist.Count-1);
    HistView.FocusItem(ListHist.Count-1);
  end;

  InputName.Select;

  Self.CheckRec.Value := Integer(Data.HistoryCntl.AddRecToHistory);
end;

procedure TWSCntlHistoryEditor.GetData(var Rec);
var
  Data  : TWSHistoryEdDat absolute Rec;
  S1    : shortString;
  P     : PWSCntlsToLink;
  S     : shortString;
  PL    : PStringLine;
  I     : Integer;
begin
  Data.IdHistory := InputName.GetDataInput;
  Self.IdLinkTxt.GetText(S1);
  S1 := shortReplaceChar(S1, #3, #0);
  if strUpper(S1) = 'NONE' then
  begin
    Data.LinkInputId := '';
    Data.HistoryCntl.Link := nil;
    Data.HistoryCntl.HistoryId := 0;
    Data.LinkType := chd_reserved;
  end
  else begin
    S := InputText.GetDataInput;
    DRIVERS.shortToVal(S, Data.HistoryCntl.HistoryId);
    Data.LinkInputId := S1;
    IndexOfLink(Data.LinkInputId, P);
    Data.HistoryCntl.Link := PInputLIne(P.Cntl);
    Data.LinkType := P.CntlType;
  end;
  HISTLIST.ClearHistory(Self.LastId);
  for I:=0 to ListHist.Count-1 do
  begin
    PL := ListHist.At(I);
    HISTLIST.HistoryAdd(Data.HistoryCntl.HistoryId, PL.Line);
  end;
  Data.HistoryCntl.AddRecToHistory := Self.CheckRec.Value > 0;
end;

function TWSCntlHistoryEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The history identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'The control history identifier is invalid.';
var
  Msg : shortString;
  S   : shortString;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.HistoryCntl);
    if Result then
    begin
      IdLinkTxt.GetText(S);
      S := DRIVERS.strUpper(shortReplaceChar(S, #3, #0));
      if S <> 'NONE' then
      begin
        S := InputText.GetDataInput;
        Result := PRangeValidator(InputText.Validator).IsValid(S);
        if not Result then
          Msg := CMsg2;
      end;
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{ private }

procedure TWSCntlHistoryEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_History;
  Data^.ViewCntl := DataCntl^.HistoryCntl;
  DataCntl^.HistoryCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TWSCntlHistoryEditor.SelectLink;
var
  P2 : PWSCntlsToLink;
begin
  P2 := Self.LinkList.At(LinkView.Focused);
  IdLinkTxt.SetText(#3+P2.Id);
end;

function TWSCntlHistoryEditor.IndexOfLink(Id : TIdControl; var P : PWSCntlsToLink) : Integer;
var
  I : Integer;
  S1, S2 : shortString;
  P2 : PWSCntlsToLink;
begin
  S1 := strUpper(Id);
  Result := 0;
  P := LinkList.At(Result);
  for I:=1 to LinkList.Count-1 do
  begin
    P2 := LinkList.At(I);
    S2 := strUpper(P2.Id);
    if S1 = S2 then
    begin
      Result := I;
      P := P2;
      Break;
    end;
  end;
end;

procedure TWSCntlHistoryEditor.AddHist;
const
  CMsg1 : shortString = 'The history text cannot be null or blank.';
var
  Msg : shortString;
  S   : shortString;
  P   : PStringLine;
begin
  Msg := '';
  S := InputHist.GetDataInput;
  if S <> '' then
  begin
    if DRIVERS.IsBlank(S) then
    begin
      Msg := CMsg1;
      InputHist.ChangeDataInput('');
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton)
  else begin
    if PEDit <> nil then
    begin
      PEdit.Line := S;
      PEdit := nil;
    end
    else begin
      P := TStringLine.Init(S);
      Self.ListHist.Insert(P);
      HistView.SetRange(ListHist.Count);
      HistView.FocusItem(ListHist.Count-1);
    end;
    InputHist.ChangeDataInput('');
  end;
end;

procedure TWSCntlHistoryEditor.EditHist;
var
  Indx: Integer;
  P   : PStringLine;
begin
  if PEdit <> nil then Exit;

  if ListHist.Count > 0 then
  begin
    if HistView.Focused > -1 then
    begin
      Indx := HistView.Focused;
      P := ListHist.At(Indx);
      PEdit := P;
      InputHist.ChangeDataInput(PEdit.Line);
      InputHist.Select;
      HistView.SetRange(ListHist.Count);
    end;
  end;
end;

procedure TWSCntlHistoryEditor.DeleteHist;
const
  CMsg1 : shortString = 'The history cannot be deleted while it is being edited.';
  CMsg2 : shortString = 'Are you sure you want to delete the history?';
var
  Msg : shortString;
  Indx: Integer;
begin
  Msg := '';
  if PEdit = nil then
  begin
    if ListHist.Count > 0 then
    begin
      if HistView.Focused > -1 then
      begin
        Indx := HistView.Focused;
        if MsgBox.MessageBox(CMsg2, nil, mfConfirmation + mfYesButton +
                             mfNoButton) = cmYes then
        begin
          ListHist.AtFree(Indx);
          HistView.SetRange(ListHist.Count);
          if Indx > ListHist.Count-1 then
            Indx := ListHist.Count - 1;
          if (Indx >= 0) and (Indx <= ListHist.Count - 1) then
            HistView.FocusItem(Indx);
        end;
      end;
    end;
  end
  else
    Msg := CMsg1;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{ TWSCntlBarGaugeEditor }
    //DataCntl    : PWSHistoryEdDat;
    //InputName   : PInputLine;
    //InputMax    : PInputLine;
    //InputCurrent: PInputLine;
    //CheckShow   : PCheckBoxes;
constructor TWSCntlBarGaugeEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                       ADataCntl : PWSBarGaugeEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  S : shortString;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  InputName := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(InputName);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdBGauge);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  R.Assign(20, Y, 40, Y+2);
  CheckShow := TCheckBoxes.Init(R, NewSItem('Show Percent',
                                   NewSItem('Slide Bar',nil)));
  Insert(CheckShow);
  R.Assign(21, Y-1, 31, Y);
  P := TLabel.Init(R, '~D~isplay:', CheckShow);
  Insert(P);
  CheckShow.Options := CheckShow.Options or ofFramed;

  Y := 6;
  R.Assign(2, Y, 19, Y+1);
  InputMax := TInputLine.Init(R, 10);
  Insert(InputMax);
  F := TFilterValidator.Init(['-', '0'..'9']);
  InputMax.Validator := F;
  DRIVERS.ValToshort(S, DataCntl^.BGaugeCntl.MaxValue);
  InputMax.ChangeDataInput(S);
  InputMax.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 15, Y);
  P := TLabel.Init(R, '~M~ax Value:', InputMax);
  Insert(P);

  Y := 9;
  R.Assign(2, Y, 19, Y+1);
  InputCurrent := TInputLine.Init(R, 10);
  Insert(InputCurrent);
  F := TFilterValidator.Init(['-', '0'..'9']);
  InputCurrent.Validator := F;
  DRIVERS.ValToshort(S, DataCntl^.BGaugeCntl.CurValue);
  InputCurrent.ChangeDataInput(S);
  InputCurrent.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 17, Y);
  P := TLabel.Init(R, '~C~urrent Val:', InputCurrent);
  Insert(P);

  Y := 6; //9;
  R.Assign(20, Y, 40, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 9;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
end;


destructor TWSCntlBarGaugeEditor.Done;
begin
  inherited Done;
end;

function TWSCntlBarGaugeEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlBarGaugeEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSCntlBarGaugeEditor.SetData(var Rec);
var
  Data : TWSBarGaugeEdDat absolute Rec;
  S    : shortString;
begin
  InputName.ChangeDataInput(Data.IdBGauge);

  if Data.BGaugeCntl.ShowPercent then
    CheckShow.Press(0);
  if Data.BGaugeCntl.CanSlide then
    CheckShow.Press(1);

  DRIVERS.ValToshort(S, DataCntl^.BGaugeCntl.MaxValue);
  InputMax.ChangeDataInput(S);

  DRIVERS.ValToshort(S, DataCntl^.BGaugeCntl.CurValue);
  InputCurrent.ChangeDataInput(S);
  InputName.Select;
  LastSizeY := Data.BGaugeCntl.Size.Y;
  LastShow  := Data.BGaugeCntl.ShowPercent;
end;

procedure TWSCntlBarGaugeEditor.GetData(var Rec);
var
  Data  : TWSBarGaugeEdDat absolute Rec;
begin
  Data.IdBGauge := InputName.GetDataInput;
  Data.BGaugeCntl.ShowPercent := CheckShow.Mark(0);
  Data.BGaugeCntl.CanSlide := CheckShow.Mark(1);

  if Data.BGaugeCntl.ShowPercent then
  begin
    if LastSizeY < 2 then
      Inc(Data.BGaugeCntl.Size.Y)
    else if Data.BGaugeCntl.ShowPercent <> SElf.LastShow then
    begin
      Inc(LastSizeY);
      Data.BGaugeCntl.Size.Y := LastSizeY;
    end;
  end
  else begin
    if LastSizeY > 1 then
      Dec(Data.BGaugeCntl.Size.Y);
  end;

  DRIVERS.shortToVal(InputMax.GetDataInput, Data.BGaugeCntl.MaxValue);
  DRIVERS.shortToVal(InputCurrent.GetDataInput, Data.BGaugeCntl.CurValue);
end;

function TWSCntlBarGaugeEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The bargauge identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'The current value cannot be greater than the maximum value.';
  CMsg3 : shortString = 'The maximum value cannot be null or zero.';
  CMsg4 : shortString = 'The current value cannot be null.';
  CMsg5 : shortString = 'Invalid maximum value.';
  CMsg6 : shortString = 'Invalid current value.';
var
  Msg  : shortString;
  vMax : int64;
  vCur : int64;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.BGaugeCntl);
    if Result then
    begin
      Result := Length(InputMax.GetDataInput) > 0;
      if Result then
      begin
        Result := Length(InputCurrent.GetDataInput) > 0;
        if Result then
        begin
          Result := DRIVERS.shortToVal(InputMax.GetDataInput, vMax);
          if Result then
          begin
            Result := DRIVERS.shortToVal(InputCurrent.GetDataInput, vCur);
            if Result then
            begin
              Result := vCur <= VMax;
              if not Result then
                Msg := CMsg2;
            end
            else
              Msg := CMsg6;
          end
          else
            Msg := CMsg5;
        end
        else
          Msg := CMsg4;
      end
      else
        Msg := CMsg3;
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{private }

procedure TWSCntlBarGaugeEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_BarGauge;
  Data^.ViewCntl := DataCntl^.BGaugeCntl;
  DataCntl^.BGaugeCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

{ TWSCntlRadioButtonsEditor }
constructor TWSCntlRadioButtonsEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                           ADataCntl : PWSRadioBttEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  InputName := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(InputName);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdRadioButt);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  R.Assign(20, Y, 40, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 6;
  R.Assign(2, Y, 19, Y+1);
  InputText := TInputLine.Init(R, (SizeOf(TWSFormName)-1)*3);
  Insert(InputText);
  InputText.ChangeDataInput('');
  InputText.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 14, Y);
  P := TLabel.Init(R, 'Ne~w~ Item:', InputText);
  Insert(P);

  Y := 6;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~I~nsert', cmInsertItem, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, '~E~dit', cmEditItem, bfNormal);
  Insert(P);

  Y := 8;
  R.Assign(25, Y, 35, Y+2);
  P := TButton.Init(R, '~D~elete', cmDeleteItem, bfNormal);
  Insert(P);


  Y := 9;
  R.Assign(19, Y, 20, Y+5);         //12
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(2, Y, 19, Y+5);
  ItemView := TWSClustersList.Init(R, 1, nil, VS);
  ItemView.SetList(nil);
  Insert(ItemView);
  ItemView.Options := ItemView.Options or ofFramed;
  R.Assign(3, Y-1, 16, Y);
  P := TLabel.Init(R, '~R~adio List:', ItemView);
  Insert(P);

  Y := 12;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
  PEdit := nil;
  ClusterList := TStringCollection.Init(5, 1);
end;

destructor TWSCntlRadioButtonsEditor.Done;
begin
  ClusterList.Done;
  inherited Done;
end;

function TWSCntlRadioButtonsEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmCancel then
  begin
    if PEDit <> nil then
    begin
      Result := False;
      PEDit := nil;
      InputText.ChangeDataInput('');
    end;
  end;

  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlRadioButtonsEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
      cmInsertItem:
        begin
          InsertItem;
          ClearEvent(Event);
        end;
      cmEditItem:
        begin
          EditItem;
          ClearEvent(Event);
        end;
      cmDeleteItem:
        begin
          DeleteItem;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSCntlRadioButtonsEditor.SetData(var Rec);
var
  Data : TWSRadioBttEdDat absolute Rec;
  I    : Integer;
  P    : PString;
begin
  InputName.ChangeDataInput(Data.IdRadioButt);

  for I:=0 to Data.RadioButtCntl.Strings.Count-1 do
  begin
    P := objects.NewStr(Data.RadioButtCntl.Strings.At(I));
    ClusterList.Insert(P);
  end;

  ItemView.SetList(ClusterList);
  ItemView.SetRange(ClusterList.Count);
  //ItemView.FocusItem(Data.RadioButtCntl.Value);
  ItemView.FocusItem(Data.RadioButtCntl.Sel);
end;

procedure TWSCntlRadioButtonsEditor.GetData(var Rec);
var
  Data : TWSRadioBttEdDat absolute Rec;
  I    : Integer;
  P    : PString;
begin
  Data.IdRadioButt := InputName.GetDataInput;
  Data.RadioButtCntl.Strings.FreeAll;
  for I:=0 to ClusterList.Count-1 do
  begin
    P := objects.NewStr(ClusterList.At(I));
    Data.RadioButtCntl.Strings.Insert(P);
  end;
  Data.RadioButtCntl.Press(ItemView.Focused);
  Data.RadioButtCntl.Sel := ItemView.Focused;
end;

function TWSCntlRadioButtonsEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The radiobuttons identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'Turbo Vision supports a maximum of 32 clusters of the '+
                        'TRadioButtons class.';
var
  Msg      : shortString;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.RadioButtCntl);
    if Result then
    begin
      Result := Self.ClusterList.Count < 32;
      if not Result then
        Msg := CMsg2;
    end
    else
      Msg := CMsg1;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ private }
procedure TWSCntlRadioButtonsEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_RadioButtons;
  Data^.ViewCntl := DataCntl^.RadioButtCntl;
  DataCntl^.RadioButtCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TWSCntlRadioButtonsEditor.InsertItem;
const
  CMsg1 : shortString = 'The cluster item cannot be null or blank.';
var
  Msg : shortString;
  S   : shortString;
  P   : PString;
  Indx: Integer;
begin
  Msg := '';
  S := InputText.GetDataInput;
  if S <> '' then
  begin
    if DRIVERS.IsBlank(S) then
    begin
      Msg := CMsg1;
      InputText.ChangeDataInput('');
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton)
  else begin
    if PEDit <> nil then
    begin
      Indx := ClusterList.IndexOf(PEdit);
      P := objects.NewStr(S);
      ClusterList.AtFree(Indx);
      ClusterList.AtInsert(Indx, P);
      PEdit := nil;
      ItemView.FocusItem(Indx);
    end
    else begin
      Indx := Self.ItemView.Focused;
      P := objects.NewStr(S);
      ClusterList.AtInsert(Indx+1, P);
      ItemView.SetRange(ClusterList.Count);
      ItemView.FocusItem(Indx+1);
    end;
    InputText.ChangeDataInput('');
    InputText.Select;
  end;
end;

procedure TWSCntlRadioButtonsEditor.EditItem;
var
  Indx: Integer;
  P   : PString;
begin
  if PEdit <> nil then Exit;

  if ClusterList.Count > 0 then
  begin
    if ItemView.Focused > -1 then
    begin
      Indx := ItemView.Focused;
      P := ClusterList.At(Indx);
      PEdit := P;

      InputText.ChangeDataInput(PEdit^);
      InputText.Select;
      ItemView.SetRange(ClusterList.Count);
    end;
  end;
end;

procedure TWSCntlRadioButtonsEditor.DeleteItem;
const
  CMsg1 : shortString = 'An item cannot be deleted while it is being edited.';
  CMsg2 : shortString = 'Are you sure you want to delete the item?';
  CMsg3 : shortString = 'The list of items cannot be left empty';
var
  Msg : shortString;
  Indx: Integer;
begin
  Msg := '';
  if PEdit = nil then
  begin
    if ClusterList.Count > 1 then
    begin
      if ItemView.Focused > -1 then
      begin
        Indx := ItemView.Focused;
        if MsgBox.MessageBox(CMsg2, nil, mfConfirmation + mfYesButton +
                             mfNoButton) = cmYes then
        begin
          ClusterList.AtFree(Indx);
          ItemView.SetRange(ClusterList.Count);
          if Indx > ClusterList.Count-1 then
            Indx := ClusterList.Count - 1;
          if (Indx >= 0) and (Indx <= ClusterList.Count - 1) then
            ItemView.FocusItem(Indx);

          InputText.ChangeDataInput('');
          InputText.Select;
        end;
      end;
    end
    else begin
      Msg := CMsg3;
    end;
  end
  else
    Msg := CMsg1;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{ TWSCntlCheckBoxEditor }
constructor TWSCntlCheckBoxEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                       ADataCntl : PWSChkBoxEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  InputName := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(InputName);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdChkBox);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  R.Assign(20, Y, 40, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 6;
  R.Assign(2, Y, 19, Y+1);
  InputText := TInputLine.Init(R, (SizeOf(TWSFormName)-1)*3);
  Insert(InputText);
  InputText.ChangeDataInput('');
  InputText.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 14, Y);
  P := TLabel.Init(R, 'Ne~w~ Item:', InputText);
  Insert(P);

  Y := 6;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~I~nsert', cmInsertItem, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, '~E~dit', cmEditItem, bfNormal);
  Insert(P);

  Y := 8;
  R.Assign(25, Y, 35, Y+2);
  P := TButton.Init(R, '~D~elete', cmDeleteItem, bfNormal);
  Insert(P);


  Y := 9;
  R.Assign(19, Y, 20, Y+5);         //12
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(2, Y, 19, Y+5);
  ItemView := TWSClustersList.Init(R, 1, nil, VS);
  ItemView.SetList(nil);
  Insert(ItemView);
  ItemView.Options := ItemView.Options or ofFramed;
  R.Assign(3, Y-1, 16, Y);
  P := TLabel.Init(R, 'C~h~eck List:', ItemView);
  Insert(P);

  Y := 12;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
  PEdit := nil;
  ClusterList := TStringCollection.Init(5, 1);
end;

destructor TWSCntlCheckBoxEditor.Done;
begin
  ClusterList.Done;
  inherited Done;
end;

function TWSCntlCheckBoxEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmCancel then
  begin
    if PEDit <> nil then
    begin
      Result := False;
      PEDit := nil;
      InputText.ChangeDataInput('');
    end;
  end;

  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlCheckBoxEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
      cmInsertItem:
        begin
          InsertItem;
          ClearEvent(Event);
        end;
      cmEditItem:
        begin
          EditItem;
          ClearEvent(Event);
        end;
      cmDeleteItem:
        begin
          DeleteItem;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSCntlCheckBoxEditor.SetData(var Rec);
var
  Data : TWSChkBoxEdDat absolute Rec;
  I    : Integer;
  P    : PString;
begin
  InputName.ChangeDataInput(Data.IdChkBox);

  for I:=0 to Data.ChkBoxCntl.Strings.Count-1 do
  begin
    P := objects.NewStr(Data.ChkBoxCntl.Strings.At(I));
    ClusterList.Insert(P);
  end;

  ItemView.SetList(ClusterList);
  ItemView.SetRange(ClusterList.Count);
  ItemView.FocusItem(Data.ChkBoxCntl.Sel);
end;

procedure TWSCntlCheckBoxEditor.GetData(var Rec);
var
  Data : TWSChkBoxEdDat absolute Rec;
  I    : Integer;
  P    : PString;
  D32  : TBits32;
  V    : DWORD;
begin
  Data.IdChkBox := InputName.GetDataInput;
  Data.ChkBoxCntl.Strings.FreeAll;
  for I:=0 to ClusterList.Count-1 do
  begin
    P := objects.NewStr(ClusterList.At(I));
    Data.ChkBoxCntl.Strings.Insert(P);
  end;
  Data.ChkBoxCntl.Sel := ItemView.Focused;

  V := DWORD(Data.ChkBoxCntl.Value);
  MakeDWord32Bits(V, @D32);
  for I:=0 to (SizeOf(Integer)*4)-1 do
  begin
    if I > ClusterList.Count-1 then
      D32[I] := 0;
  end;
  Make32BitsDWord(V, @D32);
  Data.ChkBoxCntl.Value := Integer(V);
end;

function TWSCntlCheckBoxEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The checkboxes identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'Turbo Vision supports a maximum of 32 clusters of the '+
                        'TCheckBoxes class.';

var
  Msg      : shortString;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.ChkBoxCntl);
    if Result then
    begin
      Result := ClusterList.Count < 32;
      if not Result then
        Msg := CMsg2;
    end
    else
      Msg := CMsg1;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{ private }
procedure TWSCntlCheckBoxEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_CheckBoxes;
  Data^.ViewCntl := DataCntl^.ChkBoxCntl;
  DataCntl^.ChkBoxCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TWSCntlCheckBoxEditor.InsertItem;
const
  CMsg1 : shortString = 'The cluster item cannot be null or blank.';
var
  Msg : shortString;
  S   : shortString;
  P   : PString;
  Indx: Integer;
begin
  Msg := '';
  S := InputText.GetDataInput;
  if S <> '' then
  begin
    if DRIVERS.IsBlank(S) then
    begin
      Msg := CMsg1;
      InputText.ChangeDataInput('');
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton)
  else begin
    if PEDit <> nil then
    begin
      Indx := ClusterList.IndexOf(PEdit);
      P := objects.NewStr(S);
      ClusterList.AtFree(Indx);
      ClusterList.AtInsert(Indx, P);
      PEdit := nil;
      ItemView.FocusItem(Indx);
    end
    else begin
      Indx := Self.ItemView.Focused;
      P := objects.NewStr(S);
      ClusterList.AtInsert(Indx+1, P);
      ItemView.SetRange(ClusterList.Count);
      ItemView.FocusItem(Indx+1);
    end;
    InputText.ChangeDataInput('');
    InputText.Select;
  end;
end;

procedure TWSCntlCheckBoxEditor.EditItem;
var
  Indx: Integer;
  P   : PString;
begin
  if PEdit <> nil then Exit;

  if ClusterList.Count > 0 then
  begin
    if ItemView.Focused > -1 then
    begin
      Indx := ItemView.Focused;
      P := ClusterList.At(Indx);
      PEdit := P;

      InputText.ChangeDataInput(PEdit^);
      InputText.Select;
      ItemView.SetRange(ClusterList.Count);
    end;
  end;
end;

procedure TWSCntlCheckBoxEditor.DeleteItem;
const
  CMsg1 : shortString = 'An item cannot be deleted while it is being edited.';
  CMsg2 : shortString = 'Are you sure you want to delete the item?';
  CMsg3 : shortString = 'The list of items cannot be left empty';
var
  Msg : shortString;
  Indx: Integer;
begin
  Msg := '';
  if PEdit = nil then
  begin
    if ClusterList.Count > 1 then
    begin
      if ItemView.Focused > -1 then
      begin
        Indx := ItemView.Focused;
        if MsgBox.MessageBox(CMsg2, nil, mfConfirmation + mfYesButton +
                             mfNoButton) = cmYes then
        begin
          ClusterList.AtFree(Indx);
          ItemView.SetRange(ClusterList.Count);
          if Indx > ClusterList.Count-1 then
            Indx := ClusterList.Count - 1;
          if (Indx >= 0) and (Indx <= ClusterList.Count - 1) then
            ItemView.FocusItem(Indx);

          InputText.ChangeDataInput('');
          InputText.Select;
        end;
      end;
    end
    else begin
      Msg := CMsg3;
    end;
  end
  else
    Msg := CMsg1;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{ TWSCntlMultiCheckEditor }

constructor TWSCntlMultiCheckEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                         ADataCntl : PWSMultiChkEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  InputName := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(InputName);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdMultiChk);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  R.Assign(20, Y, 40, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;


  Y := 6;
  R.Assign(2, Y, 19, Y+3);

  RadioFlags := TRadioButtons.Init(R, NewSItem('OneBit',
                                      NewSItem('TwoBits',
                                      NewSItem('FourBits',
                                      nil))));
  RadioFlags.Options := RadioFlags.Options or ofFramed;
  Insert(RadioFlags);
  R.Assign(3, Y-1, 11, Y);
  P := TLabel.Init(R, '~F~lags:', InputName);
  Insert(P);

  Y := 7;
  R.Assign(20, Y, 40, Y+1);
  InputGlyph := TInputLine.Init(R, 2);
  Insert(InputGlyph);
  F := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.', ' ']);
  InputGlyph.Validator := F;
  InputGlyph.ChangeDataInput(DataCntl^.MultiChkCntl.States^);
  InputGlyph.Options := InputGlyph.Options or ofFramed;
  R.Assign(21, Y-1, 35, Y);
  P := TLabel.Init(R, 'State Gl~y~ph:', InputGlyph);
  Insert(P);

  Y := 11;
  R.Assign(2, Y, 19, Y+1);
  InputText := TInputLine.Init(R, (SizeOf(TWSFormName)-1)*3);
  Insert(InputText);
  InputText.ChangeDataInput('');
  InputText.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 14, Y);
  P := TLabel.Init(R, 'Ne~w~ Item:', InputText);
  Insert(P);

  Y := 11;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~I~nsert', cmInsertItem, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, '~E~dit', cmEditItem, bfNormal);
  Insert(P);

  Y := 13;
  R.Assign(25, Y, 35, Y+2);
  P := TButton.Init(R, '~D~elete', cmDeleteItem, bfNormal);
  Insert(P);


  Y := 14;
  R.Assign(19, Y, 20, Y+5);         //12
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(2, Y, 19, Y+5);
  ItemView := TWSClustersList.Init(R, 1, nil, VS);
  ItemView.SetList(nil);
  Insert(ItemView);
  ItemView.Options := ItemView.Options or ofFramed;
  R.Assign(3, Y-1, 16, Y);
  P := TLabel.Init(R, 'C~h~eck List:', ItemView);
  Insert(P);

  Y := 17;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
  PEdit := nil;
  ClusterList := TStringCollection.Init(5, 1);
end;

destructor TWSCntlMultiCheckEditor.Done;
begin
  ClusterList.Done;
  inherited Done;
end;

function TWSCntlMultiCheckEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmCancel then
  begin
    if PEDit <> nil then
    begin
      Result := False;
      PEDit := nil;
      InputText.ChangeDataInput('');
    end;
  end;

  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlMultiCheckEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
      cmInsertItem:
        begin
          InsertItem;
          ClearEvent(Event);
        end;
      cmEditItem:
        begin
          EditItem;
          ClearEvent(Event);
        end;
      cmDeleteItem:
        begin
          DeleteItem;
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmClick:
        begin
          if Event.InfoPtr = Self.RadioFlags then
          begin
            ChangedFlags;
            ClearEvent(Event);
          end;
        end;
    end;
  end;
end;

procedure TWSCntlMultiCheckEditor.SetData(var Rec);
var
  Data : TWSMultiChkEdDat absolute Rec;
  I    : Integer;
  P    : PString;
  D32  : TBits32;
  V    : DWORD;
begin
  MaxItems := 32;
  InputName.ChangeDataInput(Data.IdMultiChk);

  for I:=0 to Data.MultiChkCntl.Strings.Count-1 do
  begin
    P := objects.NewStr(Data.MultiChkCntl.Strings.At(I));
    ClusterList.Insert(P);
  end;
  case Data.MultiChkCntl.Flags of
    cfOneBit:
      begin
        RadioFlags.Value := 0;
        RadioFlags.Sel := 0;
        InputGlyph.MaxLen := 2;
      end;
    cfTwoBits:
      begin
        RadioFlags.Value := 1;
        RadioFlags.Sel := 1;
        InputGlyph.MaxLen := 4;
        MaxItems := 16;
      end;
    cfFourBits:
      begin
        RadioFlags.Value := 2;
        RadioFlags.Sel := 2;
        InputGlyph.MaxLen := 16;
        MaxItems := 8;
      end;
  end;

  LastFlag := RadioFlags.Sel;
  InputGlyph.ChangeDataInput(Data.MultiChkCntl.States^);

  ItemView.SetList(ClusterList);
  ItemView.SetRange(ClusterList.Count);
  ItemView.FocusItem(0);
  InputName.Select;
  V := DWORD(Data.MultiChkCntl.Value);
  MakeDWord32Bits(V, @D32);

end;

procedure TWSCntlMultiCheckEditor.GetData(var Rec);
var
  Data : TWSMultiChkEdDat absolute Rec;
  I    : Integer;
  P    : PString;
  Len  : Byte;
  LFlag: Byte;
  B    : DWord;
  D32  : TBits32;
  DN   : TBits32;
  DByte: TBits32;
  V    : DWORD;
begin
  Data.IdMultiChk := InputName.GetDataInput;
  Data.MultiChkCntl.Strings.FreeAll;
  for I:=0 to ClusterList.Count-1 do
  begin
    P := objects.NewStr(ClusterList.At(I));
    Data.MultiChkCntl.Strings.Insert(P);
  end;

  LFlag := 1;
  case RadioFlags.Value of
    0: begin
         Data.MultiChkCntl.Flags := cfOneBit;
       end;
    1: begin
         Data.MultiChkCntl.Flags := cfTwoBits;
         LFlag := 2;
       end;
    2: begin
         Data.MultiChkCntl.Flags := cfFourBits;
         LFlag := 4;
       end;
  end;

  objects.DisposeStr(Data.MultiChkCntl.States);
  Data.MultiChkCntl.States := objects.NewStr(InputGlyph.GetDataInput);
  Len := Length(InputGlyph.GetDataInput);
  Data.MultiChkCntl.SelRange := Len;

  V := DWORD(Data.MultiChkCntl.Value);
  MakeDWord32Bits(V, @D32);
  FillChar(DN, SizeOf(TBits32), 0);
  if LFlag = 1 then
  begin
    Move(D32[0], DN[0], ClusterList.Count*SizeOf(DWord));
  end
  else begin
    I := 0;
    while I < 32 do
    begin
      FillChar(DByte, SizeOf(TBits32), 0);
      Move(D32[I], DByte[0], LFlag*SizeOf(DWord));
      Make32BitsDWord(B, @DByte);
      if TWord(TDWord(B).DWordLo).WordLo > Len then
      begin
        B := 0;
        TWord(TDWord(B).DWordLo).WordLo := Len-1;
      end;
      MakeDWord32Bits(B, @DByte);
      Move(DByte[0], DN[I], LFlag*SizeOf(DWord));
      Inc(I, LFlag);
    end;
  end;
  Make32BitsDWord(V, @DN);
  Data.MultiChkCntl.SetData(V);
end;

function TWSCntlMultiCheckEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The multichkbox identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'The state glyph cannot be null or completely blank.';
  CMsg3 : shortString = 'A state glyph cannot contain repeated glyphs (%c - Pos: %d)';
  CMsg4 : shortString = 'The length of the state glyph must match the selected ' +
                        'flag (Length=%d)';
  CMsg5 : shortString = 'The length of the glyph determines the number of states ' +
                        'an item can have, and this length must be at least 2 glyphs.';
var
  Msg   : shortString;
  S     : shortString;
  Prm   : Pointer;
  //L     : NativeInt;
  L1    : array[0..1] of NativeInt;
  CRep  : ansiChar;
  RepPos: Integer;

  function CheckForEepetitions(iPos : Integer; CheckC : ansiChar) : boolean;
  var
    I : Integer;
  begin
    Result := False;
    for I:=1 to Length(S) do
    begin
      if I <> iPos then
      begin
        Result := S[I] = CheckC;
        if Result then
        begin
          RepPos := I;
          Break;
        end;
      end;
    end;
  end;

  function CheckGlyph : Boolean;
  var
    I : Integer;
  begin
    Result := False;
    RepPos := 0;
    for I:=1 to Length(S) do
    begin
      Result := True;
      if CheckForEepetitions(I, S[I]) then
      begin
        Result := False;
        CRep := S[I];
        Break;
      end;
    end;
  end;

begin
  Msg    := '';
  Prm    := nil;
  CRep   := #0;
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.MultiChkCntl);
    if Result then
    begin
      S := InputGlyph.GetDataInput;
      Result := Length(S) > 0;
      if Result then
      begin
        Result := not DRIVERS.IsBlank(S);
        if Result then
        begin
          Result := Length(S) > 1; // InputGlyph.MaxLen = Length(S);
          if Result then
          begin
            Result := CheckGlyph;
            if not Result then
            begin
              L1[0] := NativeInt(Byte(CRep));
              L1[1] := NativeInt(RepPos);
              Prm := @L1;
              Msg := CMsg3;
            end;
          end
          else begin
            //L := NativeInt(InputGlyph.MaxLen);
            //Prm := @L;
            Msg := CMsg5;
          end;
        end
        else begin
          Msg := CMsg2;
          InputGlyph.ChangeDataInput('');
        end;
      end
      else
        Msg := CMsg2;
    end
    else
      Msg := CMsg1;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, Prm, mfError + MsgBox.mfOKButton);
end;


{ private }
procedure TWSCntlMultiCheckEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_MultiCheckBoxes;
  Data^.ViewCntl := DataCntl^.MultiChkCntl;
  DataCntl^.MultiChkCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TWSCntlMultiCheckEditor.InsertItem;
const
  CMsg1 : shortString = 'The cluster item cannot be null or blank.';
  CMsg2 : shortString = 'The current flag configuration does not allow for ' +
                        'any additional items. For the selected flag, a ' +
                        'maximum of %d items is permitted.';
var
  Msg : shortString;
  S   : shortString;
  P   : PString;
  Indx: Integer;
  L   : NativeInt;
  Prm : Pointer;
begin
  Msg := '';
  Prm := nil;
  S := InputText.GetDataInput;
  if S <> '' then
  begin
    if DRIVERS.IsBlank(S) then
    begin
      Msg := CMsg1;
      InputText.ChangeDataInput('');
    end
    else begin
      if (ClusterList.Count = MaxItems) and (PEdit = nil) then
      begin
        L := NativeInt(MaxItems);
        Prm := @L;
        Msg := CMsg2;
      end;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, Prm, mfError + MsgBox.mfOKButton)
  else begin
    if PEDit <> nil then
    begin
      Indx := ClusterList.IndexOf(PEdit);
      P := objects.NewStr(S);
      ClusterList.AtFree(Indx);
      ClusterList.AtInsert(Indx, P);
      PEdit := nil;
      ItemView.FocusItem(Indx);
    end
    else begin
      Indx := Self.ItemView.Focused;
      P := objects.NewStr(S);
      ClusterList.AtInsert(Indx+1, P);
      ItemView.SetRange(ClusterList.Count);
      ItemView.FocusItem(Indx+1);
    end;
    InputText.ChangeDataInput('');
    InputText.Select;
  end;
end;

procedure TWSCntlMultiCheckEditor.EditItem;
var
  Indx: Integer;
  P   : PString;
begin
  if PEdit <> nil then Exit;

  if ClusterList.Count > 0 then
  begin
    if ItemView.Focused > -1 then
    begin
      Indx := ItemView.Focused;
      P := ClusterList.At(Indx);
      PEdit := P;

      InputText.ChangeDataInput(PEdit^);
      InputText.Select;
      ItemView.SetRange(ClusterList.Count);
    end;
  end;
end;

procedure TWSCntlMultiCheckEditor.DeleteItem;
const
  CMsg1 : shortString = 'An item cannot be deleted while it is being edited.';
  CMsg2 : shortString = 'Are you sure you want to delete the item?';
  CMsg3 : shortString = 'The list of items cannot be left empty';
var
  Msg : shortString;
  Indx: Integer;
begin
  Msg := '';
  if PEdit = nil then
  begin
    if ClusterList.Count > 1 then
    begin
      if ItemView.Focused > -1 then
      begin
        Indx := ItemView.Focused;
        if MsgBox.MessageBox(CMsg2, nil, mfConfirmation + mfYesButton +
                             mfNoButton) = cmYes then
        begin
          ClusterList.AtFree(Indx);
          ItemView.SetRange(ClusterList.Count);
          if Indx > ClusterList.Count-1 then
            Indx := ClusterList.Count - 1;
          if (Indx >= 0) and (Indx <= ClusterList.Count - 1) then
            ItemView.FocusItem(Indx);

          InputText.ChangeDataInput('');
          InputText.Select;
        end;
      end;
    end
    else begin
      Msg := CMsg3;
    end;
  end
  else
    Msg := CMsg1;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

procedure TWSCntlMultiCheckEditor.ChangedFlags;
const
  CMsg1 : shortString = 'You wish to change the flag. If you change it, the '+
                        'status glyph will be updated to match the flag'+#39's ' +
                        'standard.';
  CMsg2 : shortString = 'Changing the flag affects the maximum number of items ' +
                        'in the checkbox. If you continue, %d items will be ' +
                        'lost. Press "Yes" to proceed with the change.';
var
  Res : Word;
  NewMaxItem : Integer;
  Delta : NativeInt;
begin
  if RadioFlags.Value <> LastFlag then
  begin
    Res := MessageBox(CMsg1, nil, mfConfirmation + mfYesButton + mfNoButton);
    if Res = cmYes then
    begin
      NewMaxItem := 32;
      case RadioFlags.Value of
        0: begin

           end;
        1: begin
             NewMaxItem := 16;
           end;
        2: begin
             NewMaxItem := 8;
           end;
      end;

      if ClusterList.Count > NewMaxItem then
      begin
        Delta := ClusterList.Count - NewMaxItem;
        Res := MessageBox(CMsg2, @Delta, mfConfirmation + mfYesButton + mfNoButton);
        if Res <> cmYes then
        begin
          RadioFlags.Press(LastFlag);
          RadioFlags.Sel := LastFlag;
          Exit;
        end;


        while Delta > 0 do
        begin
          if ClusterList.Count < 2 then
            Break
          else
            ClusterList.Free(ClusterList.At(ClusterList.Count-1));
          Dec(Delta);
        end;
        ItemView.FocusItem(ClusterList.Count-1);
        ItemView.SetRange(ClusterList.Count);
      end;

      LastFlag := RadioFlags.Value;
      case LastFlag of
        0: begin
             InputGlyph.MaxLen := 2;
             InputGlyph.ChangeDataInput(' X');
           end;
        1: begin
             InputGlyph.MaxLen := 4;
             InputGlyph.ChangeDataInput(' .o*');
           end;
        2: begin
             InputGlyph.MaxLen := 16;
             InputGlyph.ChangeDataInput('0123456789ABCDEF');
           end;
      end;
      MaxItems := InputGlyph.MaxLen;
      InputGlyph.Select;
    end
    else begin
      RadioFlags.Press(LastFlag);
      RadioFlags.Sel := LastFlag;
    end;
  end;
end;

{ TWSCntlMemoEditor }
constructor TWSCntlMemoEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                   ADataCntl : PWSMemoEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  //S : shortString;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdMemo);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  Y := 3;
  R.Assign(20, Y-1, 40, Y+1);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  //
  Y := 6;
  R.Assign(2, Y, 19, Y+2);
  ChkScrolls := TCheckBoxes.Init(R, NewSItem('Horizontal',
                                    NewSItem('Vertical',
                                    nil)));
  ChkScrolls.Options := ChkScrolls.Options or ofFramed;
  Insert(ChkScrolls);
  R.Assign(3, Y-1, 17, Y);
  P := TLabel.Init(R, 'Scroll ~B~ars:', ChkScrolls);
  Insert(P);

  DataCntl^.MemoCntl.GetData(DataCntl^.MemoData);

  y := 7;
  //InputLen
  R.Assign(31, Y, 40, Y+1);
  InputLen := TInputLine.Init(R, 10);
  Insert(InputLen);
  F := TFilterValidator.Init(['0'..'9']);
  InputLen.Validator := F;
  InputLen.ChangeDataInput(DataCntl^.IdMemo);
  InputLen.Options := InputName.Options or ofFramed;
  R.Assign(20, Y, 30, Y+1);
  P := TLabel.Init(R, '~M~emo Len:', InputLen);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 10;
  R.Assign(40,Y,41,Y+5);
  VS := TScrollBar.Init(R);
  Insert(VS);
  R.Assign(2, Y, 40, Y+5);
  InputText := TWSFormMemo.Init(R, VS, nil, nil, 255);
  Insert(InputText);
  InputText.SetData(DataCntl^.MemoData);
  InputText.Options := InputText.Options or ofFramed;

  R.Assign(3, Y-1, 17, Y);
  P := TLabel.Init(R, 'Memo ~E~ditor:', InputName);
  Insert(P);

  Y := 16;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
end;

destructor TWSCntlMemoEditor.Done;
begin
  inherited Done;
end;

function TWSCntlMemoEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlMemoEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
    end;
  end
end;

procedure TWSCntlMemoEditor.SetData(var Rec);
var
  Data : TWSMemoEdDat absolute Rec;
  S    : shortString;
begin
  InputName.ChangeDataInput(Data.IdMemo);
  DRIVERS.ValToshort(S, Data.MemoCntl.BufSize);
  if InputText.BufSize <> Data.MemoCntl.BufSize then
    InputText.SetBufSize(Data.MemoCntl.BufSize, False);

  Data.MemoCntl.GetData(Data.MemoData);
  InputText.SetData(Data.MemoData);
  ChkScrolls.Value := Data.SCrollBars;

  DRIVERS.ValToshort(S, Data.MemoCntl.BufSize);
  InputLen.ChangeDataInput(S);
end;

procedure TWSCntlMemoEditor.GetData(var Rec);
var
  Data : TWSMemoEdDat absolute Rec;
  S    : shortString;
  ASize: Integer;
begin
  Data.IdMemo := InputName.GetDataInput;
  InputText.GetData(Data.MemoData);
  S := InputLen.GetDataInput;
  DRIVERS.shortToVal(S, ASize);

  if Data.MemoData.Length > ASize then
    ASize := Data.MemoData.Length + 1;

  InputText.SetBufSize(ASize, False);
  Data.MemoCntl.SetBufSize(ASize, False);

  Data.MemoData.Length := ASize;
  InputText.GetData(Data.MemoData);
  Data.MemoCntl.SetData(Data.MemoData);

  Data.SCrollBars := ChkScrolls.Value;
end;

function TWSCntlMemoEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The memo identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'A memo control at design time cannot be null '+
                        'or consist solely of whitespace. It must contain ' +
                        'visible letters and/or numbers, with a minimum of 4 ' +
                        'characters.';
  CMsg3 : shortString = 'The length of the memo is incorrect; you must enter '+
                        'a value greater than or equal to 4.';
var
  Msg      : shortString;
  MemoData : TMemoData;
  Len      : int64;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.MemoCntl);
    if Result then
    begin
      MemoData.Length := InputText.BufSize;
      InputText.GetData(MemoData);
      Result := CheckMemoDataNotBlank(MemoData);
      if Result then
      begin
        Result := DRIVERS.shortToVal(InputLen.GetDataInput, Len);
        if Result then
        begin
          Result := Len >= 4;
          if not Result then
            Msg := CMsg3;
        end
        else
          Msg := CMsg3;
      end
      else
        Msg := CMsg2;

      setLength(MemoData.Buffer, 0);
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{ private }
procedure TWSCntlMemoEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_Memo;
  Data^.ViewCntl := DataCntl^.MemoCntl;
  DataCntl^.MemoCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;


{ TWSCntlListBoxEditor }
constructor TWSCntlListBoxEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSListBoxEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  InputName := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(InputName);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdListBox);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  R.Assign(20, Y, 40, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 6;
  R.Assign(2, Y, 19, Y+1);
  ChkScrolls := TCheckBoxes.Init(R, NewSItem('Vertical', nil));
  ChkScrolls.Options := ChkScrolls.Options or ofFramed;
  Insert(ChkScrolls);
  R.Assign(3, Y-1, 16, Y);
  P := TLabel.Init(R, 'Scroll ~B~ar:', ChkScrolls);
  Insert(P);

  R.Assign(31, Y, 40, Y+1);
  InputColumns := TInputLine.Init(R, 3);
  Insert(InputColumns);
  F := TFilterValidator.Init(['0'..'9']);
  InputColumns.Validator := F;
  InputColumns.Options := InputColumns.Options or ofFramed;
  R.Assign(20, Y, 30, Y+1);
  P := TLabel.Init(R, '~C~olumns:', InputColumns);
  Insert(P);
  P.Options := P.Options or ofFramed;


  Y := 9;
  R.Assign(2, Y, 19, Y+1);
  InputText := TInputLine.Init(R, (SizeOf(TWSFormName)-1)*3);
  Insert(InputText);
  InputText.ChangeDataInput('');
  InputText.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 14, Y);
  P := TLabel.Init(R, 'Ne~w~ Item:', InputText);
  Insert(P);

  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~I~nsert', cmInsertItem, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, '~E~dit', cmEditItem, bfNormal);
  Insert(P);

  Y := 11;
  R.Assign(25, Y, 35, Y+2);
  P := TButton.Init(R, '~D~elete', cmDeleteItem, bfNormal);
  Insert(P);


  Y := 12;
  R.Assign(19, Y, 20, Y+5);         //12
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(2, Y, 19, Y+6);
  ItemView := TWSListBoxList.Init(R, 1, nil, VS);
  ItemView.SetList(nil);
  Insert(ItemView);
  ItemView.Options := ItemView.Options or ofFramed;
  R.Assign(3, Y-1, 17, Y);
  P := TLabel.Init(R, 'S~t~ring List:', ItemView);
  Insert(P);

  Y := 16;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
  PEdit := nil;
  LBoxList := TStringCollection.Init(5, 1);
  LBoxList.Duplicates := True;
  LBoxList.Sorted := False;
end;

destructor TWSCntlListBoxEditor.Done;
begin
  LBoxList.Done;
  inherited Done;
end;

function TWSCntlListBoxEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmCancel then
  begin
    if PEDit <> nil then
    begin
      Result := False;
      PEDit := nil;
      InputText.ChangeDataInput('');
    end;
  end;

  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlListBoxEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
      cmInsertItem:
        begin
          InsertItem;
          ClearEvent(Event);
        end;
      cmEditItem:
        begin
          EditItem;
          ClearEvent(Event);
        end;
      cmDeleteItem:
        begin
          DeleteItem;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSCntlListBoxEditor.SetData(var Rec);
var
  Data : TWSListBoxEdDat absolute Rec;
  I    : Integer;
  P    : PString;
  S    : shortString;
begin
  InputName.ChangeDataInput(Data.IdListBox);

  for I:=0 to Data.LBoxCntl.List.Count-1 do
  begin
    P := objects.NewStr(Data.LBoxCntl.List.At(I));
    LBoxList.Insert(P);
  end;

  ItemView.SetList(LBoxList);
  ItemView.SetRange(LBoxList.Count);
  ItemView.FocusItem(0);

  DRIVERS.ValToshort(S, Data.LBoxCntl.NumCols);
  InputColumns.ChangeDataInput(S);
  ChkScrolls.Value := Data.SCrollBars;

  InputName.Select;
end;

procedure TWSCntlListBoxEditor.GetData(var Rec);
var
  Data : TWSListBoxEdDat absolute Rec;
  I    : Integer;
  P    : PString;
begin
  Data.IdListBox := InputName.GetDataInput;
  Data.LBoxCntl.List.FreeAll;
  PStringCollection(Data.LBoxCntl.List).Sorted := False;
  for I:=0 to LBoxList.Count-1 do
  begin
    P := objects.NewStr(LBoxList.At(I));
    Data.LBoxCntl.List.Insert(P);
  end;
  Data.LBoxCntl.SetRange(Data.LBoxCntl.List.Count);
  Data.LBoxCntl.FocusItem(0);


  Data.SCrollBars := ChkScrolls.Value;
  DRIVERS.shortToVal(InputColumns.GetDataInput, Data.LBoxCntl.NumCols);
end;

function TWSCntlListBoxEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The listbox identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'The number of columns must be greater than zero and, ' +
                        'at design time, less than ten.';
  CMsg3 : shortString = 'Invalid value or null entry for the '#34'columns'#34' field';

var
  Msg : shortString;
  Val : Integer;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.LBoxCntl);
    if Result then
    begin
      Result := DRIVERS.shortToVal(InputColumns.GetDataInput, Val);
      if Result then
      begin
        Result := (Val > 0) and (Val < 33);
        if not Result then
          Msg := CMsg2;
      end
      else
        Msg := CMsg3;
    end
    else
      Msg := CMsg1;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{ private }
procedure TWSCntlListBoxEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_ListBox;
  Data^.ViewCntl := DataCntl^.LBoxCntl;
  DataCntl^.LBoxCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TWSCntlListBoxEditor.InsertItem;
const
  CMsg1 : shortString = 'The string item cannot be null or blank.';
var
  Msg : shortString;
  S   : shortString;
  P   : PString;
  Indx: Integer;
begin
  Msg := '';
  S := InputText.GetDataInput;
  if S <> '' then
  begin
    if DRIVERS.IsBlank(S) then
    begin
      Msg := CMsg1;
      InputText.ChangeDataInput('');
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton)
  else begin
    if PEDit <> nil then
    begin
      Indx := LBoxList.IndexOf(PEdit);
      P := objects.NewStr(S);
      LBoxList.AtFree(Indx);
      LBoxList.AtInsert(Indx, P);
      PEdit := nil;
      ItemView.FocusItem(Indx);
    end
    else begin
      Indx := Self.ItemView.Focused;
      P := objects.NewStr(S);
      LBoxList.AtInsert(Indx+1, P);
      ItemView.SetRange(LBoxList.Count);
      ItemView.FocusItem(Indx+1);
    end;
    InputText.ChangeDataInput('');
    InputText.Select;
  end;
end;

procedure TWSCntlListBoxEditor.EditItem;
var
  Indx: Integer;
  P   : PString;
begin
  if PEdit <> nil then Exit;

  if LBoxList.Count > 0 then
  begin
    if ItemView.Focused > -1 then
    begin
      Indx := ItemView.Focused;
      P := LBoxList.At(Indx);
      PEdit := P;

      InputText.ChangeDataInput(PEdit^);
      InputText.Select;
      ItemView.SetRange(LBoxList.Count);
    end;
  end;
end;

procedure TWSCntlListBoxEditor.DeleteItem;
const
  CMsg1 : shortString = 'An item cannot be deleted while it is being edited.';
  CMsg2 : shortString = 'Are you sure you want to delete the item?';
  CMsg3 : shortString = 'The list of items cannot be left empty';
var
  Msg : shortString;
  Indx: Integer;
begin
  Msg := '';
  if PEdit = nil then
  begin
    if LBoxList.Count > 1 then
    begin
      if ItemView.Focused > -1 then
      begin
        Indx := ItemView.Focused;
        if MsgBox.MessageBox(CMsg2, nil, mfConfirmation + mfYesButton +
                             mfNoButton) = cmYes then
        begin
          LBoxList.AtFree(Indx);
          ItemView.SetRange(LBoxList.Count);
          if Indx > LBoxList.Count-1 then
            Indx := LBoxList.Count - 1;
          if (Indx >= 0) and (Indx <= LBoxList.Count - 1) then
            ItemView.FocusItem(Indx);

          InputText.ChangeDataInput('');
          InputText.Select;
        end;
      end;
    end
    else begin
      Msg := CMsg3;
    end;
  end
  else
    Msg := CMsg1;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ TWSCntlTerminalEditor }

constructor TWSCntlTerminalEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                                   ADataCntl : PWSTerminalEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  VS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdTerminal);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  Y := 3;
  R.Assign(20, Y-1, 40, Y+1);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  //
  Y := 6;
  R.Assign(2, Y, 19, Y+2);
  ChkScrolls := TCheckBoxes.Init(R, NewSItem('Horizontal',
                                    NewSItem('Vertical',
                                    nil)));
  ChkScrolls.Options := ChkScrolls.Options or ofFramed;
  Insert(ChkScrolls);
  R.Assign(3, Y-1, 17, Y);
  P := TLabel.Init(R, 'Scroll ~B~ars:', ChkScrolls);
  Insert(P);

  y := 7;
  //InputLen
  R.Assign(31, Y, 40, Y+1);
  InputLen := TInputLine.Init(R, 10);
  Insert(InputLen);
  F := TFilterValidator.Init(['0'..'9']);
  InputLen.Validator := F;
  InputLen.Options := InputName.Options or ofFramed;
  R.Assign(20, Y, 30, Y+1);
  P := TLabel.Init(R, '~B~uf Size:', InputLen);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 10;
  R.Assign(40,Y,41,Y+5);
  VS := TScrollBar.Init(R);
  Insert(VS);
  R.Assign(2, Y, 40, Y+5);
  InputText := TWSFormMemo.Init(R, VS, nil, nil, 255);
  Insert(InputText);
  InputText.Options := InputText.Options or ofFramed;

  R.Assign(3, Y-1, 19, Y);
  P := TLabel.Init(R, 'Terminal ~E~dit:', InputName);
  Insert(P);

  Y := 16;
  R.Assign(20, Y, 30, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(30, Y, 40, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
end;

destructor TWSCntlTerminalEditor.Done;
begin
  inherited Done;
end;

function TWSCntlTerminalEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlTerminalEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
    end;
  end
end;

procedure TWSCntlTerminalEditor.SetData(var Rec);
var
  Data : TWSTerminalEdDat absolute Rec;
  S    : shortString;
  Count: Integer;
  I    : Integer;
begin
  InputName.ChangeDataInput(Data.IdTerminal);

  DRIVERS.ValToshort(S, Data.Terminal.BufSize);
  Self.InputLen.ChangeDataInput(S);

  Count := Data.Terminal.CountLines;
  for I:=0 to Count-1 do
  begin
    S := Data.Terminal.ReadTerminalLine(I);
    if S <> '' then
    begin
      if S[Length(S)] = #10 then
        Dec(S[0]);
      S := S + #13#10;
      InputText.InsertText(@S[1], Length(S), False);  //memo text
    end;
  end;


  {Data.MemoData.Length := Data.Terminal.QueFront;
  setLength(Data.MemoData.Buffer, Data.MemoData.Length+1);
  FillChar(Data.MemoData.Buffer[0], Length(Data.MemoData.Buffer), 0);

  Move(Data.Terminal.Buffer^, Data.MemoData.Buffer[0], Data.MemoData.Length);

  InputText.SetData(Data.MemoData);}
  ChkScrolls.Value := Data.SCrollBars;
  InputName.Select;
end;

procedure TWSCntlTerminalEditor.GetData(var Rec);
var
  Data : TWSTerminalEdDat absolute Rec;
  ASize: Integer;
  I    : Integer;
begin
  Data.IdTerminal := InputName.GetDataInput;
  DRIVERS.shortToVal(InputLen.GetDataInput, ASize);

  if ASize <> Integer(Data.Terminal.BufSize) then
    Data.Terminal.ResizeBuffer(ASize);
  Data.Terminal.TerminalClear;

  InputText.GetData(Data.MemoData);
  if Data.MemoData.Length > ASize then
    Data.MemoData.Length := ASize;

  for I:=0 to Data.MemoData.Length-1 do
    Write(Data.DeviceTxt, Data.MemoData.Buffer[I]);

  Data.SCrollBars := ChkScrolls.Value;
end;

function TWSCntlTerminalEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The terminal identifier name must be ' +
                        'unique and must not be null.';
  CMsg2 : shortString = 'A terminal control at design time cannot be null '+
                        'or consist solely of whitespace. It must contain ' +
                        'visible letters and/or numbers, with a minimum of 4 ' +
                        'characters.';
  CMsg3 : shortString = 'The buffer size is incorrect; you must enter a value ' +
                        'greater than four bytes and less than or equal to 16 MB.';
var
  Msg      : shortString;
  MemoData : TMemoData;
  Size     : DWord;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.Terminal);
    if Result then
    begin
      MemoData.Length := InputText.BufSize;
      InputText.GetData(MemoData);
      Result := CheckMemoDataNotBlank(MemoData);
      if Result then
      begin
        Result := DRIVERS.shortToVal(InputLen.GetDataInput, Size);
        if Result then
        begin
          Result := (Size >= 4) and (Size <= 16*1024*1024);
          if not Result then
            Msg := CMsg3;
        end
        else
          Msg := CMsg3;
      end
      else
        Msg := CMsg2;

      setLength(MemoData.Buffer, 0);
    end
    else begin
      Msg := CMsg1;
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{ private }
procedure TWSCntlTerminalEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_Terminal;
  Data^.ViewCntl := DataCntl^.Terminal;
  DataCntl^.Terminal.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

{ TWSCntlOutLineEditor }
constructor TWSCntlOutLineEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSOutLineEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
  VS: PScrollBar;
  HS: PScrollBar;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  InputName := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(InputName);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdOutL);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  R.Assign(20, Y, 40, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;


  Y := 6;
  R.Assign(20, Y+15, 40, Y+16);
  HS := TScrollBar.Init(R);
  Insert(HS);

  R.Assign(40, Y, 41, Y+15);
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(20, Y, 40, Y+15);
  OLine := TWSOutLineMenu.Init(R, HS, VS, NewNode(ADataCntl.OutLCntl.Root^.Text^, nil, nil));
  OLine.Options := OLine.Options or ofFramed;
  Insert(OLine);



  Y := 6;
  R.Assign(2, Y, 19, Y+2);
  ChkScrolls := TCheckBoxes.Init(R, NewSItem('Horizontal',
                                    NewSItem('Vertical',
                                    nil)));
  ChkScrolls.Options := ChkScrolls.Options or ofFramed;
  Insert(ChkScrolls);
  R.Assign(3, Y-1, 17, Y);
  P := TLabel.Init(R, 'Scroll ~B~ars:', ChkScrolls);
  Insert(P);

  Y := 10;
  R.Assign(2, Y, 19, Y+1);
  InputText := TInputLine.Init(R, (SizeOf(TWSFormName)-1)*3);
  Insert(InputText);
  InputText.ChangeDataInput('');
  InputText.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 14, Y);
  P := TLabel.Init(R, 'Ne~w~ Node:', InputText);
  Insert(P);


  Y := 13;
  R.Assign(1, Y, 9, Y+2);
  P := TButton.Init(R, '~A~dd', cmAddItem, bfNormal);
  Insert(P);

  R.Assign(9, Y, 19, Y+2);
  P := TButton.Init(R, '~I~nsert', cmInsertItem, bfNormal);
  Insert(P);


  Y := 15;
  R.Assign(1, Y, 9, Y+2);
  P := TButton.Init(R, '~E~dit', cmEditItem, bfNormal);
  Insert(P);


  R.Assign(9, Y, 19, Y+2);
  P := TButton.Init(R, '~D~elete', cmDeleteItem, bfNormal);
  Insert(P);


  Y := 19;
  R.Assign(1, Y, 9, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(9, Y, 19, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
  PEdit := nil;
end;

destructor TWSCntlOutLineEditor.Done;
begin
  inherited Done;
end;

function TWSCntlOutLineEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmCancel then
  begin
    if PEDit <> nil then
    begin
      Result := False;
      PEDit := nil;
      InputText.ChangeDataInput('');
    end;
  end;

  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSCntlOutLineEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
      cmAddItem:
        begin
          AddNode;
          ClearEvent(Event);
        end;
      cmInsertItem:
        begin
          AddNode(False);
          ClearEvent(Event);
        end;
      cmEditItem:
        begin
          EditNode;
          ClearEvent(Event);
        end;
      cmDeleteItem:
        begin
          DeleteNode;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSCntlOutLineEditor.SetData(var Rec);
var
  Data : TWSOutLineEdDat absolute Rec;
  MemStrm : PEmsStream;
begin
  InputName.ChangeDataInput(Data.IdOutL);
  ChkScrolls.Value := Data.SCrollBars;
  if OLine.Root <> nil then
    OutLine.DisposeNode(OLine.Root);


  MemStrm := TEmsStream.Init(512, 65520);
  try
    StoreNode(PStream(MemStrm), Data.OutLCntl.Root);
    MemStrm.Seek(0);
    OLine.Root := LoadNode(PStream(MemStrm), nil);
  finally
    MemStrm.Done;
  end;
  OLine.Update;
  InputName.Select;
end;

procedure TWSCntlOutLineEditor.GetData(var Rec);
var
  Data : TWSOutLineEdDat absolute Rec;
  MemStrm : PEmsStream;
begin
  Data.IdOutL := InputName.GetDataInput;
  Data.SCrollBars := ChkScrolls.Value;

  if Data.OutLCntl.Root <> nil then
    OutLine.DisposeNode(Data.OutLCntl.Root);


  MemStrm := TEmsStream.Init(512, 65520);
  try
    StoreNode(PStream(MemStrm), Self.OLine.Root);
    MemStrm.Seek(0);
    Data.OutLCntl.Root := LoadNode(PStream(MemStrm), nil);
  finally
    MemStrm.Done;
  end;
end;

function TWSCntlOutLineEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The outline identifier name must be ' +
                        'unique and must not be null.';
var
  Msg : shortString;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.OutLCntl);
    if Result then
    begin

    end
    else
      Msg := CMsg1;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;


{ private }
procedure TWSCntlOutLineEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_Outline;
  Data^.ViewCntl := DataCntl^.OutLCntl;
  DataCntl^.OutLCntl.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TWSCntlOutLineEditor.AddNode(const JustAdd : Boolean = True);
const
  CMsg1 : shortString = 'At design time, the node text cannot be null or blank.';
var
  Msg     : shortString;
  S       : shortString;
  Node    : PNode;
  Prev    : PNode;
  NodeFoc : PNode;
  Child   : PNode;
  Count   : Integer;

  procedure doAddNode;
  begin
    NodeFoc := OLine.GetNode(OLine.Foc);
    Node    := NewNode(S, nil, nil, NodeFoc);  //aqui
    //Node^.Parent := NodeFoc;
    if NodeFoc^.ChildList = nil then
    begin
      NodeFoc^.ChildList := Node;
    end
    else begin
      Count := OLine.GetNumChildren(NodeFoc);
      Child := OLine.GetChild(NodeFoc, Count-1);
      if Child.Next = nil then
        Child.Next := Node;
    end;
  end;

  procedure doInsertNode;
  var
    Parent : PNode;
    I      : Integer;
  begin
    NodeFoc := OLine.GetNode(OLine.Foc);
    Parent := NodeFoc.Parent;
    if Parent = nil then
      doAddNode
    else begin
      Node  := NewNode(S, nil, nil, Parent);  //aqui
      //Node^.Parent := Parent;

      if NodeFoc.Next = nil then
        NodeFoc.Next := Node
      else begin
        Count := OLine.GetNumChildren(Parent);
        Prev  := nil;
        for I:=0 to Count-1 do
        begin
          Child := OLine.GetChild(Parent, I);
          if Child = NodeFoc then
          begin
            if Prev = nil then
            begin
              Node.Next := Child.Next;
              Child.Next := Node;
            end
            else begin
              Prev := NodeFoc.Next;
              NodeFoc.Next := Node;
              Node.Next := Prev;
            end;
            Break;
          end;
          Prev := Child;
        end;
      end;
    end;
  end;

begin
  Msg := '';
  S := InputText.GetDataInput;
  if S <> '' then
  begin
    if DRIVERS.IsBlank(S) then
    begin
      Msg := CMsg1;
      InputText.ChangeDataInput('');
    end;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton)
  else begin
    if PEDit <> nil then
    begin
      objects.DisposeStr(PEdit^.Text);
      PEdit^.Text := NewStr(S);
      PEdit := nil;
      OLine.Update;
    end
    else begin
      if JustAdd then
        doAddNode
      else
        doInsertNode;
      OLine.Update;
    end;
    InputText.ChangeDataInput('');
    InputText.Select;
  end;
end;


procedure TWSCntlOutLineEditor.EditNode;
begin
  if PEdit <> nil then Exit;
  PEdit := OLine.GetNode(OLine.Foc);
  InputText.ChangeDataInput(PEdit^.Text^);
  InputText.Select;
end;

procedure TWSCntlOutLineEditor.DeleteNode;
const
  CMsg1 : shortString = 'An node cannot be deleted while it is being edited.';
  CMsg2 : shortString = 'Are you sure you want to delete the node?';
  CMsg3 : shortString = 'The tree cannot be empty; the root must always exist ' +
                        'at design time.';
var
  Msg     : shortString;
  NodeDel : PNode;
  Parent  : PNode;
  Prev    : PNode;
  Child   : PNode;
  Count   : Integer;

  procedure doDelete;
  var
    I       : Integer;
  begin
    NodeDel := OLine.GetNode(OLine.Foc);
    if NodeDel = OLine.GetRoot then
    begin
      Parent  := NodeDel;
      NodeDel := NodeDel.ChildList;
      if NodeDel <> nil then
      begin
        NodeDel.ChildList := nil;
        if NodeDel <> nil then
          DisposeNode(NodeDel);
      end;
      Parent.ChildList := nil;
    end
    else begin
      if NodeDel.ChildList <> nil then
      begin
        DisposeNode(NodeDel.ChildList);
        NodeDel.ChildList := nil;
      end;
      Parent := NodeDel.Parent;
      if Parent.ChildList = NodeDel then
      begin
        Parent.ChildList := NodeDel.Next;
        NodeDel.Next := nil;
        DisposeNode(NodeDel);
      end
      else begin
        Count := OLine.GetNumChildren(Parent);
        for I:=0 to Count-1 do
        begin
          Child := OLine.GetChild(Parent, I);
          if Child = NodeDel then
          begin
            Prev.Next := NodeDel.Next;
            NodeDel.Next := nil;
            DisposeNode(NodeDel);
            Break;
          end;
          Prev := Child;
        end;
      end;
    end;
  end;

begin
  Msg := '';
  if PEdit = nil then
  begin
    if MessageBox(CMsg2, nil, mfConfirmation + mfYesButton + mfNoButton) <> cmYes then
    begin
       Exit;
    end;
    doDelete;
    OLine.Focused(0);
    OLine.Update;
  end
  else
    Msg := CMsg1;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ TWSColorSelEditor }
constructor TWSColorSelEditor.Init(var Bounds: TRect; ATitle: TTitleStr;
                     ADataCntl : PWSColorSelEdDat);
var
  Y : Integer;
  R : TRect;
  P : PView;
  F : PFilterValidator;
begin
  inherited Init(Bounds, ATitle);
  DataCntl := ADataCntl;

  Y := 3;
  R.Assign(2, Y, 19, Y+1);
  InputName := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(InputName);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(DataCntl^.IdColorSel);
  InputName.Options := InputName.Options or ofFramed;
  R.Assign(3, Y-1, 10, Y);
  P := TLabel.Init(R, '~N~ame:', InputName);
  Insert(P);

  R.Assign(20, Y, 39, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;

  Y := 6;
  R.Assign(2, Y, 19, Y+2);

  ColorSelType := TRadioButtons.Init(R, NewSItem('Background',
                                        NewSItem('Foreground',
                                        nil)));
  ColorSelType.Options := ColorSelType.Options or ofFramed;
  Insert(ColorSelType);
  R.Assign(3, Y-1, 17, Y);
  P := TLabel.Init(R, 'Select ~T~ype:', ColorSelType);
  Insert(P);

  R.Assign(24, Y, 36, Y+4);
  AColorSel := TColorSelector.Init(R, csForeground);
  Insert(AColorSel);
  R.Assign(26, Y-1, 34, Y);
  P := TLabel.Init(R, '~C~olor:', AColorSel);
  Insert(P);


  Y := 9;
  R.Assign(1, Y, 9, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(9, Y, 19, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
end;

destructor TWSColorSelEditor.Done;
begin
  inherited Done;
end;

function TWSColorSelEditor.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSColorSelEditor.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetUpView;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSColorSelEditor.SetData(var Rec);
var
  Data : TWSColorSelEdDat absolute Rec;
begin
  InputName.ChangeDataInput(Data.IdColorSel);
  AColorSel.Color := Data.ColorSel.Color;
  ColorSelType.Value := Byte(Data.ColorSel.SelType);
end;

procedure TWSColorSelEditor.GetData(var Rec);
var
  Data : TWSColorSelEdDat absolute Rec;
begin
  Data.IdColorSel       := InputName.GetDataInput;
  Data.ColorSel.Color   := Self.AColorSel.Color;
  Data.ColorSel.SelType := TColorSel(ColorSelType.Value);
end;

function TWSColorSelEditor.ValidData : Boolean;
const
  CMsg1 : shortString = 'The color selector identifier name must be ' +
                        'unique and must not be null.';
var
  Msg : shortString;
begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated(InputName.GetDataInput, DataCntl^.ColorSel);
    if Result then
    begin

    end
    else
      Msg := CMsg1;
  end
  else
    Msg := CMsg1;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

{ private }
procedure TWSColorSelEditor.SetUpView;
var
  Data : PCommonSetUp;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_ColorSelector;
  Data^.ViewCntl := DataCntl^.ColorSel;
  DataCntl^.ColorSel.Owner.GetBounds(Data^.ParentBounds);
  Data^.hcName := DataCntl^.hcName;
  Data^.IdView := InputName.GetDataInput;
  doSetUpView(Data);
  if PWSFormDesign(Data^.ViewCntl.Owner).Modif then
    DataCntl^.hcName := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;




end.
