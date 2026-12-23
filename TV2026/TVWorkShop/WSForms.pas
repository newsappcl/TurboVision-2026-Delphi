unit WSForms;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses System.SysUtils, Objects, Drivers, Memory, Views, Menus, Dialogs, App,
     Editors, MsgBox, Validate, OUTLINE, WSGlobals, WSDefs;

type
  TWSFormName = String[24];

  TWSFormRadioButton = class;
  TWSFormMemo = class;
  TWSFormListView = class;
  TWSForms = class;
  TWSFormsDat = class;
  TWSFormCntlDat = class;
  TWSCreateForm = class;
  TWSFormDesign = class;

  PWSFormRadioButton = TWSFormRadioButton;
  PWSFormMemo = TWSFormMemo;
  PWSFormListView = TWSFormListView;
  PWSForms = TWSForms;
  PWSFormsDat = TWSFormsDat;
  PWSFormCntlDat = TWSFormCntlDat;
  PWSCreateForm = TWSCreateForm;
  PWSFormDesign = TWSFormDesign;

  TWSFormRadioButton = class(TRadioButtons)
    procedure Press(Item: Integer); override;
  end;

  TWSFormMemo = class(TMemo)
    function GetPalette: PPalette; override;
  end;

  TWSFormListView = class(TListViewer)
    List : PCollection;
    constructor Init(var Bounds: TRect; ANumCols: Word;
      AHScrollBar, AVScrollBar: PScrollBar); reintroduce;
    function GetPalette: PPalette; override;
    procedure SetList(AList : PCollection);
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
    procedure Draw; override;
  end;

  TWSForms = class(TDialog)
    LView        : PWSFormListView;
    ListFormItems: PCollection;
    Modified     : Boolean;
    constructor Init(ATitle : wsShort); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
  private
    procedure OpenForm(AForm : PWSFormsDat);
    procedure NewForm;
    procedure EditForm(AForm : PWSFormsDat);
    function DeleteForm(AForm : PWSFormsDat) : Boolean;
    procedure doChangeFormState(FormDsn : PWSFormDesign; State : Boolean);
  end;

  TWSFormsDat = class(TVObject)
    Name       : TWSFormName;
    cmName     : TcmName;      // Retain data
    hcName     : ThcName;      // Retain data
    cmValue    : Word;         // Retain data
    AuxForm    : PWindow;      // Auxiliary form for capturing common properties
    Form       : PWSFormDesign;
    Childs     : PCollection;
    IndxForm   : Integer;
    IsOpen     : Boolean;
    FormFrom   : Boolean;
    FormType   : TFormType;
    FObjType   : DWord;
    DataStruct : Boolean;      // For compilation purposes only
    constructor Init(AName : shortString;
                     AcmName : TcmName; AhcName : ThcName;
                     AcmValue: Word; AFormType: TFormType;
                     AWin : PWindow); reintroduce; overload;
    constructor Init(P : PWSFormsDat); reintroduce; overload;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure Store(var S : TStream); override;
    procedure CreateAndShowFormDesign;
    procedure ShowFormDesign;
    procedure addChild(AChild : PWSFormCntlDat);
    function deleteChild(Id : TIdControl; AType : TChildsForm) : Integer;
    function GetChild(Indx : Integer; AType : TChildsForm) : PWSFormCntlDat; overload;
    function GetChild(Id : TIdControl; AType : TChildsForm) : PWSFormCntlDat; overload;
  end;

  PCntlCompileData = ^TCntlCompileData;
  TCntlCompileData = packed record
    IdControl  : TIdControl;
    CntlType   : TChildsForm;
    CntlCode   : PCollection;
    Instance   : PView;
    VS         : PScrollBar;
    IdVS       : TIdControl;
    TypeCastVS : shortString;
    HS         : PScrollBar;
    IdHS       : TIdControl;
    TypeCastHS : shortString;
    Link       : PView;
    IdLink     : TIdControl;
    LinkType   : TChildsForm;
    cmName     : TcmName;
    hcName     : ThcName;
    cmValue    : Word;
    hcValue    : Word;
    RecCntl    : shortString;
    RecVal     : shortString;
    WngCMD     : shortString;
    addConst   : shortString;
    typeCast   : shortString;
    ClassDone  : shortString;
    PublicVar  : shortString;
    PublicDone : shortString;
    PublicLoad : shortString;
    LocalVar   : shortString;
    IdOLineNode: TIdControl;
    addCmd     : Boolean;
    RecordList : PCollection;
    WSParams   : PCollection;
    WSRecDat   : PCollection;
    ListEvBCast: PCollection;
    RezOLNode  : PVObject;
  end;

  TWSFormCntlDat = class(TVObject)
    Child     : PView;
    TypeChild : TPairCntlForm;
    IdCntl    : TIdControl;
    Indx      : Integer;
    constructor Init(AChild : PView; ATypeChild : TPairCntlForm;
                     AId : TIdControl; AIndx : Integer); reintroduce; overload;
    constructor Init(P : PWSFormCntlDat); reintroduce; overload;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure Store(var S : TStream); override;
    function ControlCompile : PCntlCompileData;
    function GetHCControl : PPairKey;
  end;

  TWSCreateForm = class(TDialog)
    InputName  : PInputLine;
    InputTitle : PInputLine;
    InputcmName: PInputLine;
    InputcmVal : PInputLine;

    FormType    : TRadioButtons;
    FormFlags   : TCheckBoxes;
    FormPalette : TRadioButtons;
    DataForm    : PWSFormsDat;
    ListForms   : PCollection;

    TempWin     : PWindow;
    hcNameAux   : ThcName;
    constructor Init(ATitle : wsShort; AIndxForm : Integer); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
  private
    IndexForm : Integer;
    ValOpts   : Integer;
    function ValidForm : Boolean;
    procedure CreateDataForm;
    procedure GetDataForm;
    procedure PutDataForm;
    procedure SetupView;
    procedure FormTypeChanged;
    procedure FormFlagsChanged;
  end;

  TWSFormDesign = class(TWindow)
    FormDat : PWSFormsDat;
    Modif   : Boolean;
    Focused : Boolean;
    Position: Integer;
    Indexes : TCommands;
    NRestore: Integer;
    Restored: Boolean;
    constructor Init(AFormDat : PWSFormsDat); reintroduce;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    function GetPalette: PPalette; override;
    procedure Draw; override;
    procedure RepaintShadow; override;
    procedure ChangeBounds(var Bounds: TRect); override;
    procedure Store(var S : TStream); override;
    procedure PutWinParams(AFormDat : PWSFormsDat);
    procedure DataChanges(AFormDat : PWSFormsDat);
    procedure CreateControl(Origin : TPoint; P : PVObject);
    procedure RestoreChild(ChildView : PView);
    procedure DeleteChild(ChildView : PView);
  private
    procedure RestoreButton(Button : PView);
    procedure RestoreInputLine(InputLine : PView);
    procedure RestoreLabel(ALabel : PView);
    procedure RestoreStaticText(AStText : PView);
    procedure RestoreColoredText(AColorText : PView);
    procedure RestoreParamText(AParamText : PView);
    procedure RestoreHistory(AHistory : PView);
    procedure RestoreBarGauge(ABarGauge : PView);
    procedure RestoreRadioButtons(ARadioB : PView);
    procedure RestoreCheckBoxes(AChkBox : PView);
    procedure RestoreMultiCheckBoxes(AMultiChk : PView);
    procedure RestoreMemos(AMemo : PView);
    procedure RestoreListBox(ALBox : PView);
    procedure RestoreTerminal(ATerminal : PView);
    procedure RestoreOutLine(AOutLine : PView);
    procedure RestoreColorSelector(AColorSel : PView);
    function ProcessLinks(Cntl : PView) : PCollection;
    function GetLinksToLabel(Cntl : PView) : PCollection;
    function GetLinksToHistory(Cntl : PView) : PCollection;
    procedure CheckLabelLinks;
    procedure CheckHistoryLinks;
  end;


function GetNativeUnitName(const CntlType : TChildsForm) : shortString;
function GetNativeControl(const CntlType : TChildsForm) : shortString;


implementation

uses WSMenus, WSControls, WSCntlEditors;

const
  CDlgView : shortString = #6#6#27#28#3;
  CDlgMemo: shortString = #1#10;
  //CPackListViewer: shortString = #26#26#27#28#29;

function GetNativeUnitName(const CntlType : TChildsForm) : shortString;
begin
  Result := 'Dialogs';
  case CntlType of
    chd_BarGauge:     Result := 'Gauges';
    chd_ColoredText:  Result := 'ColorTxt';
    chd_History:      Result := 'Views';
    chd_Memo:         Result := 'Editors';
    chd_Outline:      Result := 'OutLine';
    chd_Terminal:     Result := 'TextView';
    chd_reserved:     Result := '';
    chd_ColorSelector:Result := 'ColorSel';
  end;
end;

function GetNativeControl(const CntlType : TChildsForm) : shortString;
begin
  Result := '';
  case CntlType of
    chd_BarGauge:        Result := 'PProgressBar';
    chd_Button:          Result := 'PButton';
    chd_CheckBoxes:      Result := 'PCheckBoxes';
    chd_ColoredText:     Result := 'PColoredText';
    chd_History:         Result := 'PHistory';
    chd_InputLine:       Result := 'PInputLine';
    chd_Label:           Result := 'PLabel';
    chd_ListBox:         Result := 'PListBox';
    chd_Memo:            Result := 'PMemo';
    chd_MultiCheckBoxes: Result := 'PMulticheckBoxes';
    chd_Outline:         Result := 'POutLine';
    chd_ParamText:       Result := 'PParamText';
    chd_RadioButtons:    Result := 'PRadioButtons';
    chd_StaticText:      Result := 'PStaticText';
    chd_Terminal:        Result := 'PTerminal';
    chd_reserved:        Result := '';
    chd_ColorSelector:   Result := 'PColorSelector';
  end;
end;

{ TWSFormRadioButton }
procedure TWSFormRadioButton.Press(Item: Integer);
begin
  inherited Press(Item);
  message(Self.Owner, evBroadCast, cmPressRadioBut, Self);
end;


{ TWSFormMemo }
function TWSFormMemo.GetPalette: PPalette;
const
  P : Pointer = @CDlgMemo;
begin
  Result := P;
end;

{ TWSFormListView }

constructor TWSFormListView.Init(var Bounds: TRect; ANumCols: Word;
      AHScrollBar, AVScrollBar: PScrollBar);
begin
  inherited Init(Bounds, 1, AHScrollBar, AVScrollBar);
  List := nil;
end;

function TWSFormListView.GetPalette: PPalette;
const
  P : Pointer = @CDlgView;
begin
  Result := P;
  //Result := inherited GetPalette;
end;

procedure TWSFormListView.SetList(AList : PCollection);
begin
  List := AList;
  if List <> nil then
    SetRange(List.Count);
end;

function TWSFormListView.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  L : Integer;
  P : PWSFormsDat;
begin
  //Result := '';
  if (List <> nil) and (Item < List.Count) then
  begin
    P := List.At(Item);
    L := Length(P.Name);
    if L > MaxLen then
      Result := Copy(P.Name, 1, MaxLen)
    else
      Result := P.Name;
  end
  else begin
    Result := '<No Dialog>';
    L := Length(Result);
    if L > MaxLen then
      Result := Copy(Result, 1, MaxLen)
  end;
end;

procedure TWSFormListView.Draw;
var
  B: TDrawBuffer;
  C: Word;
  CNull : shortString;
begin
  if (List <> nil) and (List.Count > 0) then
    inherited Draw
  else begin
    CNull := Self.GetText(0, Size.X);
    C := GetColor(1);
    MoveChar(B, ' ', C, Size.X);
    MoveStr(B, CNull, C);
    WriteLine(0, 0, Size.X, 1, B);
  end;
end;

{ TWSForms }
constructor TWSForms.Init(ATitle : wsShort);
var
  R         : TRect;
  VS        : PScrollBar;
  P         : PView;
begin
  if Atitle = '' then
    ATitle := 'TVForms Design';

  App.Desktop.GetExtent(R);
  R.Assign(R.B.X-32,0,R.B.X-2,15);
  inherited Init(R, Atitle);   //ofCenterY
  Options := Options or ofCenterY;


  R.Assign(15, 1, 16, 14);         //12
  VS := TScrollBar.Init(R);
  Insert(VS);

  //R.Assign(2, 11, 29, 12);
  //HS := TScrollBar.Init(R);
  //Insert(HS);

  R.Assign(1, 1, 15, 14);              //12
  LView := TWSFormListView.Init(R, 1, nil, VS);
  LView.Options := LView.Options or ofFramed;
  Insert(LView);

  R.Assign(17, 2, 28, 4);
  P := TButton.Init(R, '~O~pen', cmOpenForm, bfNormal);
  Insert(P);

  R.Assign(17, 4, 28, 6);
  P := TButton.Init(R, '~N~ew', cmNewForm, bfNormal);
  Insert(P);

  R.Assign(17, 6, 28, 8);
  P := TButton.Init(R, '~E~dit', cmEditForm, bfNormal);
  Insert(P);

  R.Assign(17, 8, 28, 10);
  P := TButton.Init(R, '~D~el', cmDelForm, bfNormal);
  Insert(P);

  R.Assign(17, 10, 28, 12);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(17, 12, 28, 14);
  P := TButton.Init(R, '~C~lose', cmCancel, bfNormal);
  Insert(P);


  if ActualProj^.ListForms = nil then
  begin
    ListFormItems := TCollection.Init(5, 1);
    ActualProj^.ListForms := ListFormItems;
  end
  else
    ListFormItems := ActualProj^.ListForms;

  LView.Select;
  Modified := False;
end;

destructor TWSForms.Done;
begin
  //if ListDlgItems <> nil then
    //ListDlgItems.Done;
  inherited Done;
end;

function TWSForms.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmClose then
  begin
    Self.Hide;
    Result := False;
  end;
end;

procedure TWSForms.HandleEvent(var Event : TEvent);
var
  D : PWSFormDesign;
begin
  if Event.What = evKeyDown then
  begin
    if Event.KeyCode = kbEsc then
      ClearEvent(Event);
  end;
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmOpenForm:
        begin
          if LView.Focused > -1 then
            OpenForm(ListFormItems.At(LView.Focused));
          ClearEvent(Event);
        end;
      cmNewForm:
        begin
          NewForm;
          ClearEvent(Event);
        end;
      cmEditForm:
        begin
          if LView.Focused > -1 then
            EditForm(ListFormItems.At(LView.Focused));
          ClearEvent(Event);
        end;
      cmDelForm:
        begin
          if LView.Focused > -1 then
            DeleteForm(ListFormItems.At(LView.Focused));
          ClearEvent(Event);
        end;
      cmCancel:
        begin
          Valid(cmClose);
          ClearEvent(Event);
        end;
      cmOK:
        begin
          ClearEvent(Event);
        end;
      cmClose:
        begin
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmListItemChange:
        begin
          ActualProj^.FormFoc := LView.Focused;
        end;
      cmFreeForm:
        begin
          D := PWSFormDesign(Event.InfoPtr);
          doChangeFormState(D, False);
        end;
      cmInsForm:
        begin
          D := PWSFormDesign(Event.InfoPtr);
          doChangeFormState(D, True);
        end;
    end;
  end;
end;

procedure TWSForms.SetData(var Rec);
var
  Data  : TWSProj absolute Rec;
begin
  ListFormItems := Data.ListForms;
  LView.SetList(ListFormItems);
  LView.SetRange(ListFormItems.Count);
  if Data.FormFoc > -1 then
    LView.FocusItem(Data.FormFoc);
end;

procedure TWSForms.GetData(var Rec);
var
  Data: TWSProj absolute Rec;
begin
  Data.ListForms := ListFormItems;
  Data.Changed  := True;
  Data.FormFoc   := LView.Focused;
end;

{ private }

procedure TWSForms.OpenForm(AForm : PWSFormsDat);
begin
  if AForm.Form = nil then
    AForm.CreateAndShowFormDesign
  else if not AForm.Form.FormDat.IsOpen then
    AForm.ShowFormDesign;
end;

procedure TWSForms.NewForm;
var
  D : PWSCreateForm;
begin
  D := TWSCreateForm.Init('', ActualProj^.IndexForms+1);

  DataObj^.Data1 := nil;
  DataObj^.Data2 := ListFormItems;
  if App.Application.ExecuteDialog(D, DataObj) = cmOK then
  begin
    ActualProj^.Changed := True;
    Inc(ActualProj^.IndexForms);
    if LView.List = nil then
      LView.SetList(ListFormItems);
    LView.SetRange(ListFormItems.Count);
    LView.FocusItem(ListFormItems.Count-1);
    Modified := True;
  end;
end;

procedure TWSForms.EditForm(AForm : PWSFormsDat);
var
  D : PWSCreateForm;
begin
  DataObj^.Data1 := AForm;
  DataObj^.Data2 := ListFormItems;
  D := TWSCreateForm.Init('', AForm.IndxForm);
  if App.Application.ExecuteDialog(D, DataObj) = cmOK then
  begin
    Modified := True;
    if AForm.Form <> nil then
      AForm.Form.DataChanges(AForm);
  end;
end;

function TWSForms.DeleteForm(AForm : PWSFormsDat) : Boolean;
var
  Msg : shortString;
  L   : NativeInt;
  Res : Word;
  Indx: Integer;
begin
  Msg := 'Do you want to permanently delete the dialogue identified as %s?';
  L := NativeInt(@AForm.Name);
  Res := MsgBox.MessageBox(Msg, @L, mfWarning + mfYesButton + mfNoButton);
  Result := Res = cmYes;
  if Result then
  begin
    if AForm.Form <> nil then
    begin
      if AForm.IsOpen then
      begin
        AForm.Form.Hide;
        message(App.Application, evBroadCast, cmFreeForm, AForm.Form);
      end;
      AForm.Form.Done;
      AForm.Form := nil;
    end;
    Indx := ListFormItems.IndexOf(AForm);
    ListFormItems.AtFree(Indx);
    if Indx > ListFormItems.Count-1 then
      Indx := ListFormItems.Count-1;

    LView.SetRange(ListFormItems.Count);
    LView.FocusItem(Indx);
    Modified := True;
  end;
end;

procedure TWSForms.doChangeFormState(FormDsn : PWSFormDesign; State : Boolean);
var
  I : Integer;
  P : PWSFormsDat;
begin
  I := IndexOfFormsList(FormDsn.FormDat.Name);
  if I > -1 then
  begin
    P := ListFormItems.At(I);
    if (P.IndxForm = FormDsn.FormDat.IndxForm) then
      P.IsOpen := State;
  end;
end;

{ TWSFormsDat }

constructor TWSFormsDat.Init(AName : shortString;
                             AcmName : TcmName; AhcName : ThcName;
                             AcmValue: Word; AFormType: TFormType;
                             AWin : PWindow);
var
  R : TRect;
begin
  inherited Init;
  Name    := AName;
  cmName  := AcmName;
  hcName  := AhcName;

  cmValue := AcmValue;
  Childs  := TCollection.Init(5, 1);
  IndxForm:= -1;
  IsOpen  := False;
  FormFrom:= False;
  Form    := nil;
  FObjType:= RNullRegister;
  DataStruct := False;

  AWin.GetBounds(R);
  AuxForm := TWindow.Init(R, AWin.GetTitle(SizeOf(TTitleStr)-1), wnNoNumber);
  FormType:= AFormType;

  AuxForm.Flags    := AWin.Flags;
  AuxForm.Palette  := AWin.Palette;
  AuxForm.GrowMode := AWin.GrowMode;
  AuxForm.DragMode := AWin.DragMode;
  AuxForm.HelpCtx  := AWin.HelpCtx;
  AuxForm.Options  := AWin.Options;
  AuxForm.ZoomRect.Assign(AWin.ZoomRect.A, AWin.ZoomRect.B);
end;

constructor TWSFormsDat.Init(P : PWSFormsDat);
var
  I      : Integer;
  P1, P2 : PWSFormCntlDat;
begin
  inherited Init;
  if P = nil then Exit;
  Name    := P.Name;
  cmName  := P.cmName;
  hcName  := P.hcName;
  cmValue := P.cmValue;
  FormType:= P.FormType;
  FObjType:= RNullRegister;

  DataStruct := False;

  Form    := nil;
  AuxForm := nil;
  Childs  := TCollection.Init(5, 1);
  for I:=0 to P.Childs.Count-1 do
  begin
    P1 := P.Childs.At(I);
    P2 := TWSFormCntlDat.Init(P1);
    Childs.Insert(P2);
  end;
  IndxForm:= P.IndxForm;
  IsOpen  := P.IsOpen;
  FormFrom:= P.FormFrom;
end;

constructor TWSFormsDat.Load(var S : TStream);
begin
  inherited Init;
  S.Read(FormFrom, SizeOf(Boolean));
  Name  := S.ReadShortString;
  cmName := S.ReadShortString;
  S.Read(cmValue, SizeOf(Word));
  hcName := S.ReadShortString;

  S.Read(IndxForm, SizeOf(Integer));
  Childs := PCollection(S.Get);
  S.Read(IsOpen, SizeOf(Boolean));

  if not FormFrom then
  begin
    Form := PWSFormDesign(PDialog(S.Get));
    AuxForm := PWindow(PDialog(S.Get));
  end
  else begin
    Form := nil;
    AuxForm := nil;
  end;
  S.Read(FormType, SizeOf(Byte));
  DataStruct := False;
  FObjType:= RNullRegister;
end;

destructor TWSFormsDat.Done;
begin
  if Childs <> nil then
  begin
    Childs.Done;
    Childs := nil;
  end;
  if (Form <> nil) and (not FormFrom) then
  begin
    if (Form.FormDat.IsOpen) and (Form.Owner <> nil) then
      Message(App.Application, evBroadCast, cmFreeForm, Form);
    Form.FormDat.IsOpen := False;
    Form.Done;
    if AuxForm <> nil then
      AuxForm.Done;
  end;
  inherited Done;
end;

procedure TWSFormsDat.Store(var S : TStream);
begin
  S.Write(FormFrom, SizeOf(Boolean));
  S.WriteStr(Name);
  S.WriteStr(cmName);
  S.Write(cmValue, SizeOf(Word));
  S.WriteStr(hcName);
  S.Write(IndxForm, SizeOf(Integer));
  S.Put(Childs);
  S.Write(IsOpen, SizeOf(Boolean));
  if not FormFrom then
  begin
    S.Put(Form);
    S.Put(AuxForm);
  end;
  S.Write(FormType, SizeOf(Byte));
end;

procedure TWSFormsDat.CreateAndShowFormDesign;
begin
  IsOpen := True;
  Form := TWSFormDesign.Init(Self);
  message(App.Application, evBroadCast, cmInsForm, Form);
end;

procedure TWSFormsDat.ShowFormDesign;
begin
  if not Form.FormDat.IsOpen then
    message(App.Application, evBroadCast, cmInsForm, Form);
end;

procedure TWSFormsDat.addChild(AChild : PWSFormCntlDat);
var
  P : PWSFormCntlDat;
begin
  if AChild = nil then Exit;
  P := TWSFormCntlDat.Init(AChild);
  Childs.Insert(P);
end;

function TWSFormsDat.deleteChild(Id : TIdControl; AType : TChildsForm) : Integer;
var
  P : PWSFormCntlDat;
begin
  Result := -1;
  P := GetChild(Id, AType);
  if P <> nil then
  begin
    Result := Self.Childs.IndexOf(P);
    if Result > -1 then
    begin
      Childs.AtFree(Result);
      Childs.Pack;
    end;
  end;
end;

function TWSFormsDat.GetChild(Indx : Integer; AType : TChildsForm) : PWSFormCntlDat;
var
  I : Integer;
  P : PWSFormCntlDat;
begin
  Result := nil;
  for I:=0 to Childs.Count-1 do
  begin
    P := Childs.At(I);
    if (P.Indx = Indx) and (P.TypeChild.KeyCode = AType) then
    begin
      Result := P;
      Break;
    end;
  end;
end;

function TWSFormsDat.GetChild(Id : TIdControl; AType : TChildsForm) : PWSFormCntlDat;
var
  S1, S2 : TIdControl;
  I      : Integer;
  P      : PWSFormCntlDat;
begin
  Result := nil;
  S1 := strUpper(ID);
  for I:=0 to Childs.Count-1 do
  begin
    P := Childs.At(I);
    S2 := strUpper(P.IdCntl);
    if (S1 = S2) and (P.TypeChild.KeyCode = AType) then
    begin
      Result := P;
      Break;
    end;
  end;
end;


{ TWSFormCntlDat }

constructor TWSFormCntlDat.Init(AChild : PView; ATypeChild : TPairCntlForm;
                     AId : TIdControl; AIndx : Integer);
begin
  inherited Init;
  Child     := AChild;
  TypeChild := ATypeChild;
  IdCntl    := AId;
  Indx      := AIndx;
end;

constructor TWSFormCntlDat.Init(P : PWSFormCntlDat);
begin
  inherited Init;
  Child     := P.Child;
  TypeChild := P.TypeChild;
  IdCntl    := P.IdCntl;
  Indx      := P.Indx;
end;

constructor TWSFormCntlDat.Load(var S : TStream);
begin
  inherited Init;
  //Child := PView(S.Get);
  Child := nil;
  TypeChild.KeyStr := S.ReadShortString;
  S.Read(TypeChild.KeyCode, SizeOf(Byte));
  IdCntl := S.ReadShortString;
  S.Read(Indx, SizeOf(Integer));
end;

destructor TWSFormCntlDat.Done;
begin
  inherited Done;
end;

procedure TWSFormCntlDat.Store(var S : TStream);
begin
  //S.Put(Child);
  S.WriteStr(TypeChild.KeyStr);
  S.Write(TypeChild.KeyCode, SizeOf(Byte));
  S.WriteStr(IdCntl);
  S.Write(Indx, SizeOf(Integer));
end;

function TWSFormCntlDat.ControlCompile : PCntlCompileData;
begin
  Result := nil;
  if Child = nil then Exit;
  case TypeChild.KeyCode of
    chd_BarGauge:         Result := PWSBarGauge(Child).ControlCompile;
    chd_Button:           Result := PWSButton(Child).ControlCompile;
    chd_CheckBoxes:       Result := PWSCheckBoxes(Child).ControlCompile;
    chd_ColoredText:      Result := PWSColoredTxt(Child).ControlCompile;
    chd_History:          Result := PWSHistory(Child).ControlCompile;
    chd_InputLine:        Result := PWSInputLine(Child).ControlCompile;
    chd_Label:            Result := PWSLabel(Child).ControlCompile;
    chd_ListBox:          Result := PWSListBox(Child).ControlCompile;
    chd_Memo:             Result := PWSMemo(Child).ControlCompile;
    chd_MultiCheckBoxes:  Result := PWSMultiCheck(Child).ControlCompile;
    chd_Outline:          Result := PWSOutLine(Child).ControlCompile;
    chd_ParamText:        Result := PWSParamTxt(Child).ControlCompile;
    chd_RadioButtons:     Result := PWSRadioButtons(Child).ControlCompile;
    chd_StaticText:       Result := PWSStaticTxt(Child).ControlCompile;
    chd_Terminal:         Result := PWSTerminal(Child).ControlCompile;
    chd_reserved:         Result := nil;
    chd_ColorSelector:    Result := PWSColorSel(Child).ControlCompile;
  end;
end;

function TWSFormCntlDat.GetHCControl : PPairKey;
begin
  Result := nil;
  if Child = nil then Exit;
  case TypeChild.KeyCode of
    chd_BarGauge:         Result := PWSBarGauge(Child).GetHCControl;
    chd_Button:           Result := PWSButton(Child).GetHCControl;
    chd_CheckBoxes:       Result := PWSCheckBoxes(Child).GetHCControl;
    chd_ColoredText:      Result := PWSColoredTxt(Child).GetHCControl;
    chd_History:          Result := PWSHistory(Child).GetHCControl;
    chd_InputLine:        Result := PWSInputLine(Child).GetHCControl;
    chd_Label:            Result := PWSLabel(Child).GetHCControl;
    chd_ListBox:          Result := PWSListBox(Child).GetHCControl;
    chd_Memo:             Result := PWSMemo(Child).GetHCControl;
    chd_MultiCheckBoxes:  Result := PWSMultiCheck(Child).GetHCControl;
    chd_Outline:          Result := PWSOutLine(Child).GetHCControl;
    chd_ParamText:        Result := PWSParamTxt(Child).GetHCControl;
    chd_RadioButtons:     Result := PWSRadioButtons(Child).GetHCControl;
    chd_StaticText:       Result := PWSStaticTxt(Child).GetHCControl;
    chd_Terminal:         Result := PWSTerminal(Child).GetHCControl;
    chd_reserved:         Result := nil;
    chd_ColorSelector:    Result := PWSColorSel(Child).GetHCControl;
  end;
end;

{ TWSCreateForm }
constructor TWSCreateForm.Init(ATitle : wsShort; AIndxForm : Integer);
var
  R : TRect;
  P : PView;
  Y : Integer;
  F : PFilterValidator;
  N : TWSFormName;
begin
  if Atitle = '' then
    ATitle := 'TV New/Edit Form';

  App.Desktop.GetExtent(R);
  R.Assign(0, 0, 40, 18);
  inherited Init(R, Atitle);   //ofCenterY
  Options  := Options or ofCentered;
  IndexForm := AIndxForm;

  DRIVERS.ValToshort(N, IndexForm);
  N := 'Form' + N;

  ValOpts := 1;
  DataForm := nil;
  ListForms:= nil;

  Y := 2;
  R.Assign(2, Y, 19, Y+1);
  P := TInputLine.Init(R, SizeOf(TWSFormName)-1);
  Insert(P);
  InputName := PInputLine(P);
  F         := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputName.Validator := F;
  InputName.ChangeDataInput(N);
  InputName.Options := InputName.Options or ofFramed;

  R.Assign(20, Y, 38, Y+1);
  P := TInputLine.Init(R, SizeOf(TTitleStr)-1);
  Insert(P);
  InputTitle := PInputLine(P);
  InputTitle.ChangeDataInput('Title of ' + N);
  R.Assign(3, Y-1, 18, Y);
  P := TLabel.Init(R, '~N~ame & Title:', InputName);
  Insert(P);
  InputTitle.Options := InputTitle.Options or ofFramed;

  Y := 5;
  R.Assign(2, Y, 19, Y+2);
  FormType := TRadioButtons.Init(R, NewSItem('TV Dialog',
                                    NewSItem('TV Window',
                                    nil)));
  Insert(FormType);

  R.Assign(3, Y-1, 15, Y);
  Insert(TLabel.Init(R, '~F~orm Type:', FormType));
  FormType.Options := FormType.Options or ofFramed;
  FormType.Press(0);

  //SetupView

  R.Assign(20, Y, 38, Y+2);
  P := TButton.Init(R, 'Set~u~p View', cmSetupView, bfNormal);
  Insert(P);
  P.Options := P.Options or ofFramed;



  Y := 9;
  R.Assign(2, Y, 30, Y+1);
  InputcmName := TInputLine.Init(R, 30);
  Insert(InputcmName);
  F := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputcmName.Validator := F;
  InputcmName.ChangeDataInput('cmValid');
  InputcmName.Options := InputcmName.Options or ofFramed;

  R.Assign(31, Y, 38, Y+1);
  InputcmVal := TInputLine.Init(R, 5);
  Insert(InputcmVal);
  F := TRangeValidatorConstMenu.Init(1, 65535, 0);
  InputcmVal.Validator := F;
  InputcmVal.ChangeDataInput('0');
  R.Assign(3, Y-1, 26, Y);
  P := TLabel.Init(R, 'Co~m~mand Name & Value:', InputcmName);
  Insert(P);
  InputcmVal.Options := InputcmVal.Options or ofFramed;


  Y := 12;
  R.Assign(2, Y, 14, Y+4);
  FormFlags := TCheckBoxes.Init(R, NewSItem('Mo~v~e',
                                   NewSItem('G~r~ow',
                                   NewSItem('~C~lose',
                                   NewSItem('~Z~oom',
                                  nil)))));
  Insert(FormFlags);
  R.Assign(3, Y-1, 11, Y);
  Insert(TLabel.Init(R, 'F~l~ags:', FormFlags));
  FormFlags.Options := FormFlags.Options or ofFramed;

  R.Assign(15, Y, 26, Y+3);
  FormPalette := TRadioButtons.Init(R, NewSItem('~B~lue',
                                       NewSItem('~C~yan',
                                       NewSItem('G~r~ay',
                                       nil))));
  Insert(FormPalette);

  R.Assign(15, Y-1, 24, Y);
  Insert(TLabel.Init(R, '~P~alette:', FormPalette));
  FormPalette.Options := FormPalette.Options or ofFramed;
  FormPalette.Press(2);

  R.Assign(28, Y, 38, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(28, Y+3, 38, Y+5);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  InputName.Select;
  R.Assign(2, 2, MinWinSize.X+2, MinWinSize.y+2);
  TempWin := TWindow.Init(R, '', wnNoNumber);
  hcNameAux := 'hcNoContext';
  FormFlags.Value := wfMove or wfClose;  //Dialog default
end;

destructor TWSCreateForm.Done;
begin
  if TempWin <> nil then
    TempWin.Done;
  inherited Done;
end;

function TWSCreateForm.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidForm;
end;

procedure TWSCreateForm.HandleEvent(var Event : TEvent);
begin
  if Event.What = evKeyDown then
  begin
    if Event.KeyCode = kbEsc then
      ClearEvent(Event);
  end;
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSetupView:
        begin
          SetupView;
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmClick:
        begin
          if FormType = EVent.InfoPtr then
          begin
            FormTypeChanged;
            ClearEvent(Event);
          end
          else if Self.FormFlags = Event.InfoPtr then
          begin
            FormFlagsChanged;
            ClearEvent(Event);
          end
          else if Self.FormPalette = Event.InfoPtr then
          begin
            ClearEvent(Event);
          end;
        end;
    end;
  end;
end;

procedure TWSCreateForm.SetData(var Rec);
var
  Data: TWSDataObj absolute Rec;
begin
  DataForm := PWSFormsDat(Data.Data1);
  ListForms:= PCollection(Data.Data2);
  if DataForm <> nil then
    GetDataForm
  else
    Self.FormTypeChanged;
end;

procedure TWSCreateForm.GetData(var Rec);
var
  Data: TWSDataObj absolute Rec;
begin
  DataForm := PWSFormsDat(Data.Data1);
  ListForms:= PCollection(Data.Data2);
  if DataForm = nil then
    CreateDataForm
  else
    PutDataForm;
  Data.Data1 := DataForm;
end;

{ private }

function TWSCreateForm.ValidForm : Boolean;
const
  CMsg1 : shortString = 'The form identifier name must be ' +
                        'unique and must not be null.';
var
  Msg      : shortString;
  L        : array[0..1] of NativeInt;
  Istrkey  : Integer;
  IValKey  : Integer;
  Res      : Boolean;
  S1, S2   : shortString;
  Value    : Word;


  function CheckDuplcated : Boolean;
  var
    N : shortString;
    I : Integer;
    P : PWSFormsDat;
  begin
    Result := False;
    if (ListForms = nil) then Exit;
    if (ListForms.Count = 0) then Exit;

    N := strUpper(InputName.GetDataInput);
    for I:=0 to ListForms.Count-1 do
    begin
      P := ListForms.At(I);
      if P <> DataForm then
      begin
        Result := strUpper(P.Name) = N;
        if Result then
          Break;
      end;
    end;
  end;


  function CheckCommand : THCCMD;
  begin
    Result := hccmd_null;
    S1 := InputcmName.GetDataInput;
    S2 := InputcmVal.GetDataInput;
    Res := CheckCMVALID(S1, S2);
    if not Res then
    begin
      Result := hccmd_error;
      Res := shortToVal(S2, Value);
      Res := InputcmVal.Validator.IsValid(S2) and Res;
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
                   'Press "Yes" to use it, or "No" to change it.';

            if IstrKey > -1 then
              IValKey := IstrKey;

            L[0] := NativeInt(@CPairCMDCode[IValKey].KeyStr);
            L[1] := NativeInt(CPairCMDCode[IValKey].KeyCode);
            Value := MsgBox.MessageBox(Msg, @L, mfInformation + mfYesButton + mfNoButton);
            if Value = cmYes then
            begin
              S1 := CPairCMDCode[IValKey].KeyStr;
              ValToshort(S2, CPairCMDCode[IValKey].KeyCode);
              InputcmName.ChangeDataInput(S1);
              InputcmVal.ChangeDataInput(S2);
              Result := hccmd_ok;
            end
            else
              Result := hccmd_error_no_show;
          end;
        end;
      end;
    end;
    Msg := '';
  end;

begin
  Msg    := '';
  Result := Length(InputName.GetDataInput) > 0;
  if Result then
  begin
    Result := not CheckDuplcated;
    if Result then
    begin
      Result := not (CheckCommand in [hccmd_error_no_show, hccmd_error]);
      if not Result then
        EditError(eme_cmdconst);
    end
    else
      Msg := CMsg1;
  end
  else
    Msg := CMsg1;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
end;

procedure TWSCreateForm.CreateDataForm;
var
  AcmVal : Word;
  AFType: TFormType;
begin
  DRIVERS.shortToVal(InputcmVal.GetDataInput, AcmVal);
  AFType := TFormType(FormType.Value);

  TempWin.SetTitle(InputTitle.GetDataInput);
  TempWin.Flags    := TWord(TLong(FormFlags.Value).LongLo).WordLo;
  TempWin.Palette  := FormPalette.Value;
  TempWin.Options  := TempWin.Options or ofVersion20;

  DataForm := TWSFormsDat.Init(InputName.GetDataInput,
                               InputcmName.GetDataInput,
                               hcNameAux,
                               AcmVal,
                               AFType, TempWin);
  DataForm.IndxForm := IndexForm;
  ListForms.Insert(DataForm);
end;

procedure TWSCreateForm.GetDataForm; //from Self.DataForm
var
  Scm : shortString;
begin
  hcNameAux := DataForm.hcName;

  InputName.ChangeDataInput(DataForm.Name);
  InputTitle.ChangeDataInput(DataForm.AuxForm.GetTitle(SizeOf(TTitleStr)-1));
  InputcmName.ChangeDataInput(DataForm.cmName);

  DRIVERS.ValToshort(Scm, DataForm.cmValue);
  InputcmVal.ChangeDataInput(Scm);

  FormType.Value := Integer(DataForm.FormType);

  TempWin.SetTitle(InputTitle.GetDataInput);
  TempWin.Flags    := TWord(TLong(FormFlags.Value).LongLo).WordLo;
  TempWin.Palette  := FormPalette.Value;

  TempWin.Flags    := DataForm.AuxForm.Flags;
  TempWin.Palette  := DataForm.AuxForm.Palette;
  TempWin.GrowMode := DataForm.AuxForm.GrowMode;
  TempWin.DragMode := DataForm.AuxForm.DragMode;
  TempWin.HelpCtx  := DataForm.AuxForm.HelpCtx;
  TempWin.Options  := DataForm.AuxForm.Options;


  TempWin.Origin.Assign(DataForm.AuxForm.Origin.X, DataForm.AuxForm.Origin.Y);
  TempWin.Size.Assign(DataForm.AuxForm.Size.X, DataForm.AuxForm.Size.Y);
  TempWin.ZoomRect.Assign(DataForm.AuxForm.ZoomRect.A, DataForm.AuxForm.ZoomRect.B);

  FormFlags.Value   := TempWin.Flags;
  FormPalette.Value := TempWin.Palette;

  IndexForm := DataForm.IndxForm;
end;

procedure TWSCreateForm.PutDataForm; //To DataForm
var
  AcmVal : Word;
  AFType: TFormType;
begin
  DRIVERS.shortToVal(InputcmVal.GetDataInput, AcmVal);
  AFType := TFormType(FormType.Value);

  TempWin.SetTitle(InputTitle.GetDataInput);
  TempWin.Flags    := TWord(TLong(FormFlags.Value).LongLo).WordLo;
  TempWin.Palette  := FormPalette.Value;

  DataForm.Name    := InputName.GetDataInput;
  DataForm.cmName  := InputcmName.GetDataInput;
  DataForm.hcName  := hcNameAux;
  DataForm.cmValue := AcmVal;
  DataForm.FormType:= AFType;

  TempWin.SetTitle(InputTitle.GetDataInput);
  TempWin.Flags    := TWord(TLong(FormFlags.Value).LongLo).WordLo;
  TempWin.Palette  := FormPalette.Value;

  DataForm.AuxForm.SetTitle(InputTitle.GetDataInput);

  DataForm.AuxForm.Flags    := TempWin.Flags;
  DataForm.AuxForm.Palette  := TempWin.Palette;
  DataForm.AuxForm.GrowMode := TempWin.GrowMode;
  DataForm.AuxForm.DragMode := TempWin.DragMode;
  DataForm.AuxForm.HelpCtx  := TempWin.HelpCtx;
  DataForm.AuxForm.Options  := TempWin.Options;

  DataForm.AuxForm.Origin.Assign(TempWin.Origin.X, TempWin.Origin.Y);
  DataForm.AuxForm.Size.Assign(TempWin.Size.X, TempWin.Size.Y);

  DataForm.IndxForm := IndexForm;
end;

procedure TWSCreateForm.SetupView;
var
  Data   : PCommonSetUp;
  Parent : PView;
begin
  Memory.NewBuffer(Pointer(Data), SizeOf(TCommonSetUp));
  Data^.CbtlType := chd_reserved;

  Parent := message(Application, evBroadCast, cmBoundsTVForm, nil);
  if Parent <> nil then
    Parent.GetExtent(Data^.ParentBounds);

  Data^.ViewCntl := TempWin;
  //Data^.ViewCntl.GetBounds(Data^.ParentBounds);
  Data^.hcName := hcNameAux;
  Data^.IdView := InputName.GetDataInput;

  doSetUpView(Data);
  if Data^.Modified then
    hcNameAux := Data^.hcName;
  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TWSCreateForm.FormTypeChanged;
var
  AFType: TFormType;
begin
  AFType := TFormType(Self.FormType.Value);
  case AFType of
    ft_dialog:
      begin
        FormFlags.Value := wfMove or wfClose;
        TempWin.GrowMode := 0;
      end;
    ft_window:
      begin
        TempWin.GrowMode := gfGrowAll or gfGrowRel;
        FormFlags.Value := wfMove or wfGrow or wfClose or wfZoom;
      end;
  end;
end;

procedure TWSCreateForm.FormFlagsChanged;
var
  AFType: TFormType;
begin
  AFType := TFormType(Self.FormType.Value);
  case AFType of
    ft_dialog:
      begin
        if (FormFlags.Value and wfGrow) <> 0 then
        begin
          FormFlags.Value := FormFlags.Value - wfGrow;
        end;
        if (FormFlags.Value and wfZoom) <> 0 then
        begin
          FormFlags.Value := FormFlags.Value - wfZoom;
        end;
      end;
    ft_window:
      begin
        //FormFlags.Value := wfMove or wfClose;
      end;
  end;
end;

{ TWSFormDesign }
constructor TWSFormDesign.Init(AFormDat : PWSFormsDat);
var
  R      : TRect;
  //L      : Integer;
  ATitle : TTitleStr;
begin
  ATitle := AFormDat.AuxForm.GetTitle(SizeOf(TTitleStr)-1);
  AFormDat.AuxForm.GetBounds(R);

  inherited Init(R, ATitle, wnNoNumber);
  FormDat := TWSFormsDat.Init(AFormDat);
  FormDat.FormFrom:= True;
  FormDat.Form    := Self;

  GrowMode:= 0; //gfGrowAll;// + gfGrowRel;

  PutWinParams(AFormDat);
  Modif := True;
  Focused := False;
  Position := -1;
  setLength(Indexes, SizeChilds);
  FillChar(Indexes[0], SizeChilds*SizeOf(Word), 0);
  NRestore := 0;
  Restored := False;
end;

constructor TWSFormDesign.Load(var S : TStream);
var
  ASizeChildTypes : Integer;
begin
  inherited Load(S);
  Restored := True;
  S.Read(ASizeChildTypes, SizeOf(Integer));

  if SizeChilds > ASizeChildTypes  then
  begin
    setLength(Indexes, SizeChilds);
    FillChar(Indexes[0], SizeChilds*SizeOf(Word), 0);
  end
  else begin
    setLength(Indexes, ASizeChildTypes);
    FillChar(Indexes[0], ASizeChildTypes*SizeOf(Word), 0);
  end;

  FormDat  := PWSFormsDat(S.Get);
  S.Read(Focused, SizeOf(Boolean));
  S.Read(Position, SizeOf(Integer));
  S.Read(Indexes[0], ASizeChildTypes*SizeOf(Word));
  NRestore := FormDat.Childs.Count;
end;

destructor TWSFormDesign.Done;
begin
  FormDat.Done;
  inherited Done;
end;

function TWSFormDesign.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmClose then
  begin
    Self.Hide;
    Message(App.Application, evBroadCast, cmFreeForm, Self);
    FormDat.IsOpen := False;
    Focused := False;
    Result := False;
  end;
end;

procedure Aproc(P : PView; DataTest : Pointer);
var
  P1       : PWSFormDesign;
  P2       : PWSFormDesign;
begin
  P1 := PWSFormDesign(DataTest);
  if P is TWSFormDesign then
  begin
    P2 := PWSFormDesign(P);
    if (P2 <> P1) and ((P2.State and sfActive) <> 0) then
      P2.SetState(sfActive, False);
    Inc(ZOrder);
    P2.Position := ZOrder;
    P2.Focused  := P2.Position = 0;
  end;
end;

procedure ControlCanged(P : PView; DataTest : Pointer);
var
  Cntl : PView;
begin
  Cntl := PView(DataTest);
  if Cntl <> P then
    message(P, evBroadcast, cmCntlChanged, Cntl);
end;

procedure TWSFormDesign.HandleEvent(var Event : TEvent);
var
  Mover : PWSCntlMover;
  Where : TPoint;
  R     : TRect;
  AList : PCollection;
  Cntl  : PView;
begin
  inherited HandleEvent(Event);
  if Event.What = evBroadcast then
  begin
    case Event.Command of
      cmReceivedFocus:
        begin
          Focused := True;
          if Event.InfoPtr = Self then
          begin
            ZOrder := -1;
            Owner.ForEach(@AProc, Self);
            if Restored then
              Self.Awaken;
          end;
        end;
      cmReleasedFocus:
        begin
          Focused := False;
        end;
      cmCntlDropped:
        begin
          Mover := Event.InfoPtr;
          Desktop.MakeGlobal(Mover.Origin, Where);
          if (Self.MouseInView(Where)) and (Self.Focused) then
          begin
            SElf.MakeLocal(Where, Where);
            Self.GetExtent(R);
            R.Assign(R.A.X+1, R.A.Y+1, R.B.X-1, R.B.Y-2);
            //R.Grow(-1, -3);
            if R.ContainsInclusive(Where) then
            begin
              CreateControl(Where, Mover.Items);
              ClearEvent(Event);
            end;
          end;
        end;
      cmRestoreChild:
        begin
          if (Self.FormDat <> nil) and (Restored) then
          begin
            RestoreChild(Event.InfoPtr);
            ClearEvent(Event);
            Dec(NRestore);
            Restored := not (NRestore = 0);
            if not Restored then
            begin
              CheckLabelLinks;
              CheckHistoryLinks;
            end;
          end;
        end;
      cmCntlsToLink:
        begin
          AList := ProcessLinks(Event.InfoPtr);
          ClearEvent(Event);
          Event.InfoPtr := ALIst;
        end;
      cmCntlChanged:
        begin
          Cntl := Event.InfoPtr;
          ClearEvent(Event);
          Self.ForEach(@ControlCanged, Cntl);
          RestoreChild(Cntl);
        end;
      cmDelChild:
        begin
          DeleteChild(Event.InfoPtr);
          ClearEvent(Event);
        end;
      cmGetFormName:
        begin
          ClearEvent(Event);
          Event.InfoPtr := @Self.FormDat.Name;
        end;
      cmGetFormType:
        begin
          ClearEvent(Event);
          Event.InfoByte := Byte(FormDat.FormType);
        end;
    end;
  end;
end;

procedure TWSFormDesign.Awaken;
begin
  inherited AWaken;
end;

function TWSFormDesign.GetPalette: PPalette;
const
  P: array [dpBlueDialog .. dpGrayDialog] of Pointer = (@CBlueDialog,
    @CCyanDialog, @CGrayDialog);
begin
  if not TOpenPopUp then
    Result := P[Palette]
  else
    Result := nil;
end;

procedure TWSFormDesign.Draw;
var
  Color : Word;
  B     : TDrawBuffer;
  L     : array[0..1] of NativeInt;
  S     : shortString;
  Len   : Integer;
begin
  if ActualProj^.WSPDesktop <> nil then
  begin
    ActualProj^.WSPDesktop.LockPalette;
    inherited Draw;
    Color := $0004;
    if (State and sfDragging) <> 0 then
      Color := $0005
    else if (State and sfActive) = 0 then
      Color := $0002;

    Color := GetColor(Color);

    L[0] := NativeInt(Size.X);
    L[1] := NativeInt(Size.Y);
    FormatStr(S, ' %d:%d ', L);
    Len := Length(S);
    MoveChar(B, ' ', TWord(Color).WordLo, Len);
    MoveStr(B, S, TWord(Color).WordLo);
    WriteLine(Size.X-(Len+3), Size.Y, Len, 1, B);
    ActualProj^.WSPDesktop.UnLockPalette;
  end;
end;

procedure TWSFormDesign.RepaintShadow;
begin
  if Self.Owner.State and sfShadow = 0 then Exit;
  if Self.Owner.State and sfActive = 0 then Exit;
  inherited RepaintShadow;
end;

procedure TWSFormDesign.ChangeBounds(var Bounds: TRect);
var
  R        : TRect;
  D        : Integer;
  AFormDat : PWSFormsDat;
begin
  if Owner = nil then Exit;

  Self.Owner.GetExtent(R);
  if Bounds.A.X < 1 then
  begin
    Bounds.A.X := 1;
    Bounds.B.X := Self.Size.X + 1;
  end;
  if Bounds.A.Y < 2 then
  begin
    Bounds.A.Y := 2;
    Bounds.B.Y := Self.Size.Y + 2;
  end;
  if Bounds.B.X >= R.B.X then
  begin
    Dec(Bounds.A.X);
    Dec(Bounds.B.X);
  end;
  if Bounds.B.Y >= R.B.Y-1 then
  begin
    D := 2 - (R.B.Y - Bounds.B.Y);
    Dec(Bounds.A.Y, D);
    Dec(Bounds.B.Y, D);
  end;
  inherited ChangeBounds(Bounds);
  Modif := True;

  AFormDat := GetFormByName(Self.FormDat.Name);
  AFormDat.AuxForm.Origin.Assign(Self.Origin.X, Self.Origin.Y);
  AFormDat.AuxForm.Size.Assign(Self.Size.X, Self.Size.Y);
end;

procedure TWSFormDesign.Store(var S : TStream);
var
  ASizeChildTypes : Integer;
begin
  inherited Store(S);
  ASizeChildTypes := SizeChilds;
  S.Write(ASizeChildTypes, SizeOf(Integer));
  S.Put(FormDat);
  S.Write(Focused, SizeOf(Boolean));
  S.Write(Position, SizeOf(Integer));
  S.Write(Indexes[0], ASizeChildTypes*SizeOf(Word));
end;

//Flags = x3 x2 x1 x0  //x0=wfMove // x1=wfGrow // x2=wfClose // x3=wfZoom

procedure TWSFormDesign.PutWinParams(AFormDat : PWSFormsDat);
var
  ATitle : TTitleStr;
  R : TRect;
begin
  Palette  := AFormDat.AuxForm.Palette;
  DragMode := AFormDat.AuxForm.DragMode;
  Flags    := wfGrow;
  if (AFormDat.AuxForm.Flags and wfMove) <> 0 then
    Flags    := Flags + wfMove;
  if (AFormDat.AuxForm.Flags and wfClose) <> 0 then
    Flags    := Flags + wfClose;
  if (FormDat.FormType = ft_window) and ((AFormDat.AuxForm.Flags and 8) <> 0) then
    Flags    := Flags + wfZoom;

  Options := AFormDat.AuxForm.Options;
  GrowMode:= gfGrowAll;

  ATitle := AFormDat.AuxForm.GetTitle(SizeOf(TTitleStr)-1);

  SetTitle(ATitle);
  HelpCtx := AFormDat.AuxForm.HelpCtx;

  R.Assign(AFormDat.AuxForm.Origin.X,
           AFormDat.AuxForm.Origin.Y,
           AFormDat.AuxForm.Origin.X + AFormDat.AuxForm.Size.X,
           AFormDat.AuxForm.Origin.Y + AFormDat.AuxForm.Size.Y);

  Self.ChangeBounds(R);
end;

procedure TWSFormDesign.DataChanges(AFormDat : PWSFormsDat);
begin
  if AFormDat = nil then Exit;
  FormDat.Name    := AFormDat.Name;
  FormDat.cmName  := AFormDat.cmName;
  FormDat.hcName  := AFormDat.hcName;
  FormDat.cmValue := AFormDat.cmValue;
  FormDat.FormType:= AFormDat.FormType;
  PutWinParams(AFormDat);
end;

procedure TWSFormDesign.CreateControl(Origin : TPoint; P : PVObject);
var
  P1   : PWSFormChilds;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
  View : PView;
  Indx : Word;
  N    : shortString;
  L    : Integer;
  R    : TRect;
begin
  P1   := PWSFormChilds(P);
  View := nil;
  Indx := Indexes[Integer(P1.Pair.KeyCode)];
  N    := '';
  case P1.Pair.KeyCode of
    chd_BarGauge:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'BarGauge' + N;
        L := Length(N) + 4;
        R.Assign(Origin.X, Origin.Y, Origin.X+L, Origin.Y+2);
        View := TWSBarGauge.Init(R, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_Button:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'Button' + N;
        L := Length(N) + 4;
        R.Assign(Origin.X, Origin.Y, Origin.X+L, Origin.Y+2);
        View := TWSButton.Init(R, N, cmValid, bfNormal, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_CheckBoxes:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'CheckBoxes' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+6, Origin.Y+1);
        View := TWSCheckBoxes.Init(R, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_ColoredText:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'ColoredText' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+2, Origin.Y+1);
        View := TWSColoredTxt.Init(R, N, $0A, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_History:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'History' + N;
        L := 3;
        R.Assign(Origin.X, Origin.Y, Origin.X+L, Origin.Y+1);
        View := TWSHistory.Init(R, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_InputLine:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'InputLine' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+2, Origin.Y+1);
        View := TWSInputLine.Init(R, Length(N), N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        PWSInputLine(View).ChangeDataInput(N);
        Insert(View);
        Modif := True;
      end;
    chd_Label:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'Label' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+2, Origin.Y+1);
        View := TWSLabel.Init(R, N, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        //View.Options := View.Options or ofFramed;
        Insert(View);
        Modif := True;
      end;
    chd_ListBox:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'ListBox' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+6, Origin.Y+3);
        View := TWSListBox.Init(R, N, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_Memo:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'Memo' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+6, Origin.Y+3);
        View := TWSMemo.Init(R, N, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_MultiCheckBoxes:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'MultiCheckBox' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+6, Origin.Y+1);
        View := TWSMultiCheck.Init(R, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_Outline:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'OutLine' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+2, Origin.Y+3);
        View := TWSOutLine.Init(R, N, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_ParamText:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'ParamText' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+2, Origin.Y+1);
        View := TWSParamTxt.Init(R, N, 0, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_RadioButtons:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'RadioButton' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+6, Origin.Y+1);
        View := TWSRadioButtons.Init(R, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_StaticText:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'StaticText' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+2, Origin.Y+1);
        View := TWSStaticTxt.Init(R, N, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_Terminal:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'Terminal' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+4, Origin.Y+4);
        View := TWSTerminal.Init(R, N, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
    chd_ColorSelector:
      begin
        Inc(Indx);
        DRIVERS.ValToshort(N, Indx);
        N := 'ColorSel' + N;
        L := Length(N);
        R.Assign(Origin.X, Origin.Y, Origin.X+L+3, Origin.Y+4);
        View := TWSColorSel.Init(R, N, Indx);
        View.DragMode := dmLimitLoX + dmLimitLoY + dmLimitHiX + dmLimitHiY;
        Insert(View);
        Modif := True;
      end;
  end;
  Indexes[Integer(P1.Pair.KeyCode)] := Indx;

  if View <> nil then
  begin
    Cntl := TWSFormCntlDat.Init(View, P1.Pair, N, Indx);
    FormDat.Childs.Insert(Cntl);
    P2 := GetFormByName(Self.FormDat.Name);
    P2.addChild(Cntl);
  end;
end;

procedure TWSFormDesign.RestoreChild(ChildView : PView);
var
  AType  : TChildsForm;
begin
  AType := TChildsForm(message(ChildView, evBroadCast, cmGetCntlType, nil));
  case AType of
    chd_BarGauge:
      begin
        RestoreBarGauge(ChildView);
      end;
    chd_Button:
      begin
        RestoreButton(ChildView);
      end;
    chd_CheckBoxes:
      begin
        RestoreCheckBoxes(ChildView);
      end;
    chd_ColoredText:
      begin
        RestoreColoredText(ChildView);
      end;
    chd_History:
      begin
        RestoreHistory(ChildView);
      end;
    chd_InputLine:
      begin
        RestoreInputLine(ChildView);
      end;
    chd_Label:
      begin
        RestoreLabel(ChildView);
      end;
    chd_ListBox:
      begin
        RestoreListBox(ChildView);
      end;
    chd_Memo:
      begin
        RestoreMemos(ChildView);
      end;
    chd_MultiCheckBoxes:
      begin
        RestoreMultiCheckBoxes(ChildView);
      end;
    chd_Outline:
      begin
        RestoreOutLine(ChildView);
      end;
    chd_ParamText:
      begin
        RestoreParamText(ChildView);
      end;
    chd_RadioButtons:
      begin
        RestoreRadioButtons(ChildView);
      end;
    chd_StaticText:
      begin
        RestoreStaticText(ChildView);
      end;
    chd_Terminal:
      begin
        RestoreTerminal(ChildView);
      end;
    chd_reserved:
      begin

      end;
    chd_ColorSelector:
      begin
        RestoreColorSelector(ChildView);
      end;
  end;
end;

procedure TWSFormDesign.DeleteChild(ChildView : PView);
var
  AType  : TChildsForm;
  ANameId: TIdControl;
  P2     : PWSFormsDat;
begin
  AType := TChildsForm(message(ChildView, evBroadCast, cmGetCntlType, nil));
  message(ChildView, evBroadCast, cmGetCntrlName, @ANameId);
  if AType <> chd_reserved then
  begin
    FormDat.deleteChild(ANameId, AType);
    P2 := GetFormByName(Self.FormDat.Name);
    P2.deleteChild(ANameId, AType);
    Delete(ChildView);
    ChildView.Done;
    Self.Modif := True;
  end;
end;

{ private }

procedure TWSFormDesign.RestoreButton(Button : PView);
var
  View : PWSButton;
  Data : PWSButtonEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSButton(Button);
  Data := PWSButtonEdDat(View.DataButt);
  Cntl := FormDat.GetChild(Data^.Indx, chd_Button);
  Cntl.Child := Button;
  if Cntl.IdCntl <> Data^.IdButton then
    Cntl.IdCntl := Data^.IdButton;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_Button);
  Cntl.Child := Button;
  if Cntl.IdCntl <> Data^.IdButton then
    Cntl.IdCntl := Data^.IdButton;
end;

procedure TWSFormDesign.RestoreInputLine(InputLine : PView);
var
  View : PWSInputLine;
  Data : PWSInputLineEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSInputLine(InputLine);
  Data := PWSInputLineEdDat(View.DataIL);
  Cntl := FormDat.GetChild(Data^.Indx, chd_InputLine);
  Cntl.Child := InputLine;
  if Cntl.IdCntl <> Data^.IdILine then
    Cntl.IdCntl := Data^.IdILine;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_InputLine);
  Cntl.Child := InputLine;
  if Cntl.IdCntl <> Data^.IdILine then
    Cntl.IdCntl := Data^.IdILine;
end;

procedure TWSFormDesign.RestoreLabel(ALabel : PView);
var
  View : PWSLabel;
  Data : PWSLabelEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSLabel(ALabel);
  Data := PWSLabelEdDat(View.DataLabel);
  Cntl := FormDat.GetChild(Data^.Indx, chd_Label);
  Cntl.Child := ALabel;
  if Cntl.IdCntl <> Data^.Idlabel then
    Cntl.IdCntl := Data^.Idlabel;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_Label);
  Cntl.Child := ALabel;
  if Cntl.IdCntl <> Data^.Idlabel then
    Cntl.IdCntl := Data^.Idlabel;
end;

procedure TWSFormDesign.RestoreStaticText(AStText : PView);
var
  View : PWSStaticTxt;
  Data : PWSStaticTxtEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSStaticTxt(AStText);
  Data := PWSStaticTxtEdDat(View.DataStaticTxt);
  Cntl := FormDat.GetChild(Data^.Indx, chd_StaticText);
  Cntl.Child := AStText;
  if Cntl.IdCntl <> Data^.IdStatic then
    Cntl.IdCntl := Data^.IdStatic;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_StaticText);
  Cntl.Child := AStText;
  if Cntl.IdCntl <> Data^.IdStatic then
    Cntl.IdCntl := Data^.IdStatic;
end;

procedure TWSFormDesign.RestoreColoredText(AColorText : PView);
var
  View : PWSColoredTxt;
  Data : PWSColorTxtEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSColoredTxt(AColorText);
  Data := PWSColorTxtEdDat(View.DataColorTxt);
  Cntl := FormDat.GetChild(Data^.Indx, chd_ColoredText);
  Cntl.Child := AColorText;
  if Cntl.IdCntl <> Data^.IdColor then
    Cntl.IdCntl := Data^.IdColor;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_ColoredText);
  Cntl.Child := AColorText;
  if Cntl.IdCntl <> Data^.IdColor then
    Cntl.IdCntl := Data^.IdColor;
end;

procedure TWSFormDesign.RestoreParamText(AParamText : PView);
var
  View : PWSParamTxt;
  Data : PWSParamTxtEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSParamTxt(AParamText);
  Data := PWSParamTxtEdDat(View.DataParamTxt);
  Cntl := FormDat.GetChild(Data^.Indx, chd_ParamText);
  Cntl.Child := AParamText;
  if Cntl.IdCntl <> Data^.IdParamTxt then
    Cntl.IdCntl := Data^.IdParamTxt;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_ParamText);
  Cntl.Child := AParamText;
  if Cntl.IdCntl <> Data^.IdParamTxt then
    Cntl.IdCntl := Data^.IdParamTxt;
end;

procedure TWSFormDesign.RestoreHistory(AHistory : PView);
var
  View : PWSHistory;
  Data : PWSHistoryEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSHistory(AHistory);
  Data := PWSHistoryEdDat(View.DataHistory);
  Cntl := FormDat.GetChild(Data^.Indx, chd_History);
  Cntl.Child := AHistory;
  if Cntl.IdCntl <> Data^.IdHistory then
    Cntl.IdCntl := Data^.IdHistory;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_History);
  Cntl.Child := AHistory;
  if Cntl.IdCntl <> Data^.IdHistory then
    Cntl.IdCntl := Data^.IdHistory;
end;

procedure TWSFormDesign.RestoreBarGauge(ABarGauge : PView);
var
  View : PWSBarGauge;
  Data : PWSBarGaugeEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSBarGauge(ABarGauge);
  Data := PWSBarGaugeEdDat(View.DataBGauge);
  Cntl := FormDat.GetChild(Data^.Indx, chd_BarGauge);
  Cntl.Child := ABarGauge;
  if Cntl.IdCntl <> Data^.IdBGauge then
    Cntl.IdCntl := Data^.IdBGauge;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_BarGauge);
  Cntl.Child := ABarGauge;
  if Cntl.IdCntl <> Data^.IdBGauge then
    Cntl.IdCntl := Data^.IdBGauge;
end;

procedure TWSFormDesign.RestoreRadioButtons(ARadioB : PView);
var
  View : PWSRadioButtons;
  Data : PWSRadioBttEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSRadioButtons(ARadioB);
  Data := PWSRadioBttEdDat(View.DataRadioB);
  Cntl := FormDat.GetChild(Data^.Indx, chd_RadioButtons);
  Cntl.Child := ARadioB;
  if Cntl.IdCntl <> Data^.IdRadioButt then
    Cntl.IdCntl := Data^.IdRadioButt;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_RadioButtons);
  Cntl.Child := ARadioB;
  if Cntl.IdCntl <> Data^.IdRadioButt then
    Cntl.IdCntl := Data^.IdRadioButt;
end;

procedure TWSFormDesign.RestoreCheckBoxes(AChkBox : PView);
var
  View : PWSCheckBoxes;
  Data : PWSChkBoxEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSCheckBoxes(AChkBox);
  Data := PWSChkBoxEdDat(View.DataChkBox);
  Cntl := FormDat.GetChild(Data^.Indx, chd_CheckBoxes);
  Cntl.Child := AChkBox;
  if Cntl.IdCntl <> Data^.IdChkBox then
    Cntl.IdCntl := Data^.IdChkBox;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_CheckBoxes);
  Cntl.Child := AChkBox;
  if Cntl.IdCntl <> Data^.IdChkBox then
    Cntl.IdCntl := Data^.IdChkBox;
end;

procedure TWSFormDesign.RestoreMultiCheckBoxes(AMultiChk : PView);
var
  View : PWSMultiCheck;
  Data : PWSMultiChkEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSMultiCheck(AMultiChk);
  Data := PWSMultiChkEdDat(View.DataMultiChk);
  Cntl := FormDat.GetChild(Data^.Indx, chd_MultiCheckBoxes);
  Cntl.Child := AMultiChk;
  if Cntl.IdCntl <> Data^.IdMultiChk then
    Cntl.IdCntl := Data^.IdMultiChk;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_MultiCheckBoxes);
  Cntl.Child := AMultiChk;
  if Cntl.IdCntl <> Data^.IdMultiChk then
    Cntl.IdCntl := Data^.IdMultiChk;
end;

procedure TWSFormDesign.RestoreMemos(AMemo : PView);
var
  View : PWSMemo;
  Data : PWSMemoEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSMemo(AMemo);
  Data := PWSMemoEdDat(View.DataMemo);
  Cntl := FormDat.GetChild(Data^.Indx, chd_Memo);
  Cntl.Child := AMemo;
  if Cntl.IdCntl <> Data^.IdMemo then
    Cntl.IdCntl := Data^.IdMemo;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_Memo);
  Cntl.Child := AMemo;
  if Cntl.IdCntl <> Data^.IdMemo then
    Cntl.IdCntl := Data^.IdMemo;
end;

procedure TWSFormDesign.RestoreListBox(ALBox : PView);
var
  View : PWSListBox;
  Data : PWSListBoxEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSListBox(ALBox);
  Data := PWSListBoxEdDat(View.DataLBox);
  Cntl := FormDat.GetChild(Data^.Indx, chd_ListBox);
  Cntl.Child := ALBox;
  if Cntl.IdCntl <> Data^.IdListBox then
    Cntl.IdCntl := Data^.IdListBox;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_ListBox);
  Cntl.Child := ALBox;
  if Cntl.IdCntl <> Data^.IdListBox then
    Cntl.IdCntl := Data^.IdListBox;
end;

procedure TWSFormDesign.RestoreTerminal(ATerminal : PView);
var
  View : PWSTerminal;
  Data : PWSTerminalEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSTerminal(ATerminal);
  Data := PWSTerminalEdDat(View.DataTrm);
  Cntl := FormDat.GetChild(Data^.Indx, chd_Terminal);
  Cntl.Child := ATerminal;
  if Cntl.IdCntl <> Data^.IdTerminal then
    Cntl.IdCntl := Data^.IdTerminal;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_Terminal);
  Cntl.Child := ATerminal;
  if Cntl.IdCntl <> Data^.IdTerminal then
    Cntl.IdCntl := Data^.IdTerminal;
end;

procedure TWSFormDesign.RestoreOutLine(AOutLine : PView);
var
  View : PWSOutLine;
  Data : PWSOutLineEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSOutLine(AOutLine);
  Data := PWSOutLineEdDat(View.DataTrm);
  Cntl := FormDat.GetChild(Data^.Indx, chd_Outline);
  Cntl.Child := AOutLine;
  if Cntl.IdCntl <> Data^.IdOutL then
    Cntl.IdCntl := Data^.IdOutL;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_Outline);
  Cntl.Child := AOutLine;
  if Cntl.IdCntl <> Data^.IdOutL then
    Cntl.IdCntl := Data^.IdOutL;
end;

procedure TWSFormDesign.RestoreColorSelector(AColorSel : PView);
var
  View : PWSColorSel;
  Data : PWSColorSelEdDat;
  Cntl : PWSFormCntlDat;
  P2   : PWSFormsDat;
begin
  View := PWSColorSel(AColorSel);
  Data := PWSColorSelEdDat(View.DataColorSel);
  Cntl := FormDat.GetChild(Data^.Indx, chd_ColorSelector);
  Cntl.Child := AColorSel;
  if Cntl.IdCntl <> Data^.IdColorSel then
    Cntl.IdCntl := Data^.IdColorSel;

  P2 := GetFormByName(Self.FormDat.Name);
  Cntl := P2.GetChild(Data^.Indx, chd_ColorSelector);
  Cntl.Child := AColorSel;
  if Cntl.IdCntl <> Data^.IdColorSel then
    Cntl.IdCntl := Data^.IdColorSel;
end;


function TWSFormDesign.ProcessLinks(Cntl : PView) : PCollection;
var
  AType  : TChildsForm;
begin
  Result := nil;
  AType := TChildsForm(message(Cntl, evBroadCast, cmGetCntlType, nil));
  if AType = chd_Label then
    Result := GetLinksToLabel(Cntl)
  else if AType = chd_History then
    Result := GetLinksToHistory(Cntl)
end;

function TWSFormDesign.GetLinksToLabel(Cntl : PView) : PCollection;
var
  P1 : PWSCntlsToLink;
  I  : Integer;
  P2 : PWSFormCntlDat;
begin
  Result := TCollection.Init(5, 1);
  P1 := TWSCntlsToLink.Init('None', nil, chd_reserved);
  Result.Insert(P1);
  for I:=0 to FormDat.Childs.Count-1 do
  begin
    P2 := FormDat.Childs.At(I);
    if (P2.Child <> Cntl) then
    begin
      P1 := TWSCntlsToLink.Init(P2.IdCntl, P2.Child, P2.TypeChild.KeyCode);
      Result.Insert(P1);
    end;
  end;
end;

function TWSFormDesign.GetLinksToHistory(Cntl : PView) : PCollection;
var
  P1 : PWSCntlsToLink;
  I  : Integer;
  P2 : PWSFormCntlDat;
begin
  Result := TCollection.Init(5, 1);
  P1 := TWSCntlsToLink.Init('None', nil, chd_reserved);
  Result.Insert(P1);
  for I:=0 to FormDat.Childs.Count-1 do
  begin
    P2 := FormDat.Childs.At(I);
    if (P2.Child <> Cntl) then
    begin
      if P2.TypeChild.KeyCode = chd_InputLine then
      begin
        P1 := TWSCntlsToLink.Init(P2.IdCntl, P2.Child, P2.TypeChild.KeyCode);
        Result.Insert(P1);
      end;
    end;
  end;
end;

procedure TWSFormDesign.CheckLabelLinks;
var
  P         : PWSFormCntlDat;
  PFind     : PWSFormCntlDat;
  I         : Integer;
  ALabel    : PWSLabel;
  DataLabel : PWSLabelEdDat;
  AType     : TChildsForm;
begin
  for I:=0 to FormDat.Childs.Count-1 do
  begin
    P := FormDat.Childs.At(I);
    AType := TChildsForm(message(P.Child, evBroadCast, cmGetCntlType, nil));
    //if P.Child is TWSLabel then
    if AType = chd_Label then
    begin
      ALabel := PWSLabel(P.Child);
      DataLabel := PWSLabelEdDat(ALabel.DataLabel);
      if (DataLabel^.LinkId <> '') and (DataLabel^.LinkType <> chd_reserved) then
      begin
        PFind := FormDat.GetChild(DataLabel^.LinkId, DataLabel^.LinkType);
        if PFind <> nil then
          ALabel.Link := PFind.Child;
      end;
    end;
  end;
end;

procedure TWSFormDesign.CheckHistoryLinks;
var
  P         : PWSFormCntlDat;
  PFind     : PWSFormCntlDat;
  I         : Integer;
  AHistory  : PWSHistory;
  DataHist  : PWSHistoryEdDat;
  AType     : TChildsForm;
begin
  for I:=0 to FormDat.Childs.Count-1 do
  begin
    P := FormDat.Childs.At(I);
    AType := TChildsForm(message(P.Child, evBroadCast, cmGetCntlType, nil));
    if AType = chd_History then
    begin
      AHistory := PWSHistory(P.Child);
      DataHist := PWSHistoryEdDat(AHistory.DataHistory);
      if (DataHist^.LinkInputId <> '') and (DataHist^.LinkType = chd_InputLine) then
      begin
        PFind := FormDat.GetChild(DataHist^.LinkInputId, DataHist^.LinkType);
        if PFind <> nil then
          AHistory.Link := PInputLine(PFind.Child);
      end;
    end;
  end;
end;

end.
