unit WSControls;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Memory, Views, Menus, Dialogs, App,
     MsgBox, Validate, COLORTXT, Gauges, Editors, TextView, OutLine, ColorSel,
     WSGlobals, WSDefs, WSForms;

type
  TWSDataParams = class;
  TWSCntlsToLink = class;
  TWSFormChilds = class;
  TWSMover = class;
  TWSCntlMover = class;
  TWSCntlList = class;
  TWSLinksList = class;
  TWSParamsList = class;
  TWSHistList = class;
  TWSClustersList = class;
  TWSListBoxList = class;
  TWSDialogCntls = class;
  TWSButton = class;
  TWSInputLine = class;
  TWSLabel = class;
  TWSStaticTxt = class;
  TWSColoredTxt = class;
  TWSParamTxt = class;
  TWSHistory = class;
  TWSBarGauge = class;
  TWSRadioButtons = class;
  TWSCheckBoxes = class;
  TWSMultiCheck = class;
  TWSMemo = class;
  TWSListBox = class;
  TWSTerminal = class;
  TWSOutLine = class;
  TWSColorSel = class;

  PWSDataParams = TWSDataParams;
  PWSCntlsToLink = TWSCntlsToLink;
  PWSFormChilds = TWSFormChilds;
  PWSMover = TWSMover;
  PWSCntlMover = TWSCntlMover;
  PWSCntlList = TWSCntlList;
  PWSLinksList = TWSLinksList;
  PWSParamsList = TWSParamsList;
  PWSHistList = TWSHistList;
  PWSClustersList = TWSClustersList;
  PWSListBoxList = TWSListBoxList;
  PWSDialogCntls = TWSDialogCntls;

  PWSButton = TWSButton;
  PWSInputLine = TWSInputLine;
  PWSLabel = TWSLabel;
  PWSStaticTxt = TWSStaticTxt;
  PWSColoredTxt = TWSColoredTxt;
  PWSParamTxt = TWSParamTxt;
  PWSHistory = TWSHistory;
  PWSBarGauge = TWSBarGauge;
  PWSRadioButtons = TWSRadioButtons;
  PWSCheckBoxes = TWSCheckBoxes;
  PWSMultiCheck = TWSMultiCheck;
  PWSMemo = TWSMemo;
  PWSListBox = TWSListBox;
  PWSTerminal = TWSTerminal;
  PWSOutLine = TWSOutLine;
  PWSColorSel = TWSColorSel;

  TWSDataParams = class(TVObject)
    DataType    : TWSParamType;
    ParamName   : shortString;
    DataChar    : TStrAnsi;
    DataPString : PString;
    DataDec     : NativeInt;
    constructor Init(ADataType : TWSParamType; AName : shortString; AData : TStrAnsi); reintroduce; overload;
    constructor Init(ADataType : TWSParamType; AName : shortString; AData : shortString); reintroduce; overload;
    constructor Init(ADataType : TWSParamType; AName : shortString; AData : NativeInt); reintroduce; overload;
    constructor Init(P : PWSDataParams); reintroduce; overload;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure Store(var S : TStream); override;
  private
    procedure InitData;
  end;

  TWSCntlsToLink = class(TVObject)
    Id       : TIdControl;
    Cntl     : PView;
    CntlType : TChildsForm;
    constructor Init(AId : TIdControl; ACntl :PView; AType : TChildsForm); reintroduce;
  end;

  TWSFormChilds = class(TVObject)
    Pair : TPairCntlForm;
    constructor Init(APair : TPairCntlForm); reintroduce;
    destructor Done; override;
  end;

  TWSMover = class(TView)
    Items: PVObject;
    constructor Init(Where: TPoint; AItems: PVObject); reintroduce;
    procedure Draw; override;
  end;

  TWSCntlMover = class(TWSMover)
    procedure Draw; override;
    procedure RepaintShadow; override;
  end;

  TWSCntlList = class(TWSFormListView)
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure PickUpItem(Item: Integer; Where: TPoint); virtual;
    procedure WantDragDrop(var Event : TEvent; MousePos : TPoint); override;
  end;

  TWSLinksList = class(TWSFormListView)
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
  end;

  TWSParamsList = class(TWSFormListView)
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
  end;

  TWSHistList = class(TWSFormListView)
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
  end;

  TWSClustersList = class(TWSFormListView)
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
  end;

  TWSListBoxList = class(TWSFormListView)
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
  end;


  TWSDialogCntls = class(TDialog)
    LView      : PWSCntlList;
    ListCntls  : PCollection;
    IsOpen     : Boolean;
    constructor Init(ATitle : wsShort); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure HandleEvent(var Event : TEvent); override;
  end;

  TWSButton = class(TButton)
    DataButt : Pointer;
    Restored : Boolean;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr; ACommand: Word;
      AFlags: Word; AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropButtonEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSInputLine = class(TInputLine)
    DataIL   : Pointer;
    Restored : Boolean;
    constructor Init(var Bounds: TRect; AMaxLen: Integer;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropInputLineEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSLabel = class(Tlabel)
    DataLabel : Pointer;
    Restored  : Boolean;
    constructor Init(var Bounds: TRect; AText: shortString;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropLabelEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSStaticTxt = class(TStaticText)
    DataStaticTxt : Pointer;
    Restored      : Boolean;
    constructor Init(var Bounds: TRect; AText: shortString;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropStaticTextEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSColoredTxt = class(TColoredText)
    DataColorTxt : Pointer;
    Restored     : Boolean;
    constructor Init(var Bounds: TRect; AText: shortString; AColor : Byte;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetTheColor: Byte; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropColoredTextEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSParamTxt = class(TParamText)
    DataParamTxt   : Pointer;
    Restored       : Boolean;
    NativeParamList: TNativeArray;
    constructor Init(var Bounds: TRect; AText: shortString; AParamCount : Integer;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure SetData(var Rec); override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropParamTextEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  private
    procedure GetParamList;
  end;

  TWSHistory = class(THistory)
    DataHistory : Pointer;
    Restored    : Boolean;
    constructor Init(var Bounds: TRect; AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropHistoryEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSBarGauge = class(TProgressBar)
    DataBGauge  : Pointer;
    Restored    : Boolean;
    constructor Init(var Bounds: TRect; AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropBarGaugeEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSRadioButtons = class(TRadioButtons)
    DataRadioB  : Pointer;
    Restored    : Boolean;
    constructor Init(var Bounds: TRect;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropRadioButtonsEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSCheckBoxes = class(TCheckBoxes)
    DataChkBox  : Pointer;
    Restored    : Boolean;
    constructor Init(var Bounds: TRect;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropCheckBoxEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSMultiCheck = class(TMulticheckBoxes)
    DataMultiChk: Pointer;
    Restored    : Boolean;
    constructor Init(var Bounds: TRect;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropMultiCheckEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;

  TWSMemo = class(TMemo)
    DataMemo : Pointer;
    Restored : Boolean;
    constructor Init(var Bounds: TRect; AText: shortString;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropMemoEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  private
    procedure CheckScrollBar;
    procedure ShowHideScrollsBar(AShowing : Boolean);
    procedure RePosScrollsBar;
  end;

  TWSListBox = class(TListBox)
    DataLBox : Pointer;
    Restored : Boolean;
    constructor Init(var Bounds: TRect; AText: shortString;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropListBoxEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  private
    procedure CheckScrollBar;
    procedure ShowHideScrollsBar(AShowing : Boolean);
    procedure RePosScrollsBar;
  end;

  TWSTerminal = class(TTerminal)
    DataTrm    : Pointer;
    Restored   : Boolean;
    constructor Init(var Bounds: TRect; AText: shortString;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropTerminalEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  private
    procedure CheckScrollBar;
    procedure ShowHideScrollsBar(AShowing : Boolean);
    procedure RePosScrollsBar;
  end;

  TWSOutLine = class(TOutLine)
    DataTrm    : Pointer;
    Restored   : Boolean;
    constructor Init(var Bounds: TRect; AText: shortString;
                     AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropOutLineEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  private
    procedure CheckScrollBar;
    procedure ShowHideScrollsBar(AShowing : Boolean);
    procedure RePosScrollsBar;
  end;

  TWSColorSel = class(TColorSelector)
    DataColorSel : Pointer;
    Restored     : Boolean;
    constructor Init(var Bounds: TRect; AId : TIdControl; AIndx : Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function GetPalette : PPalette; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure Awaken; override;
    procedure CheckChgPos;
    procedure PropColorSelEditor;
    procedure OpenPopUp;
    procedure Store(var S : TStream); override;
    function GetHCControl : PPairKey;
    function ControlCompile : PCntlCompileData;
  end;


implementation

uses Histlist, WSMenus, WSCntlEditors;

const
  CHScr = 1;
  CVScr = 2;


var
  ListCntl : PCollection;
  ACntlMenu : PMenu;

procedure ChangeHeadMenu(IdCntl : TIdControl);
begin
  objects.DisposeStr(ACntlMenu^.Items^.Name);
  ACntlMenu^.Items^.Name := objects.NewStr(IdCntl, False)
end;

function OpenMenuPopUp(Id : TIdControl; Cntl : PView) : Word;
var
  MenuPopUp : PMenuPopup;
  R         : TRect;
  P1, P2    : TPoint;
begin
  Cntl.Owner.SetState(sfShadow, False);
  Cntl.Owner.Owner.SetState(sfShadow, False);
  ChangeHeadMenu(Id);
  ACntlMenu^.Default := ACntlMenu^.Items^.Next^.Next;

  P1.X := Cntl.Origin.X + 1;
  P1.Y := Cntl.Origin.Y + Cntl.Size.Y + 1;
  P2.X := P1.X + 20;
  P2.Y := P1.Y + 5;

  R.Assign(P1, P2);
  MenuPopUp := TMenuPopup.Init(R, ACntlMenu);
  TOpenPopUp := True;
  Result := Cntl.Owner.ExecView(MenuPopUp);
  TOpenPopUp := False;
  MenuPopUp.Done;
  Cntl.Owner.SetState(sfShadow, True);
  Cntl.Owner.Owner.SetState(sfShadow, True);
end;

function DeleteControl(CntlId : TIdControl; Cntl : PView) : Boolean;
const
  CMsg : shortString = 'Are you sure you want to delete control %s?';
var
  L : NativeInt;
begin
  L := NativeInt(@CntlId);
  Result := MsgBox.MessageBox(CMsg, @L,
                              mfConfirmation + mfYesButton + mfNoButton) = cmYes;
  if Result then
    postMessage(Cntl.Owner, evBroadCast, cmDelChild, Cntl);
end;

{ TWSDataParams }

constructor TWSDataParams.Init(ADataType : TWSParamType; AName : shortString;
                               AData : TStrAnsi);
begin
  inherited Init;
  InitData;
  DataType := ADataType;
  ParamName:= AName;
  DataChar := AData;
end;

constructor TWSDataParams.Init(ADataType : TWSParamType; AName : shortString;
                               AData : shortString);
begin
  inherited Init;
  InitData;
  DataType := ADataType;
  ParamName:= AName;
  if AData <> '' then
    DataPString := objects.NewStr(AData, False)
  else
    DataPString := objects.NewStr('NULL', False);
end;

constructor TWSDataParams.Init(ADataType : TWSParamType; AName : shortString;
                               AData : NativeInt);
begin
  inherited Init;
  InitData;
  DataType := ADataType;
  ParamName:= AName;
  DataDec  := AData;
end;

constructor TWSDataParams.Init(P : PWSDataParams);
begin
  inherited Init;
  InitData;
  DataType  := P.DataType;
  ParamName := P.ParamName;
  DataChar  := P.DataChar;
  DataDec   := P.DataDec;
  if P.DataPString <> nil then
    DataPString := objects.NewStr(P.DataPString^, False)
end;

constructor TWSDataParams.Load(var S : TStream);
type
  TVBits = (TV32, TV64);
var
  ATVBits : TVBits;
begin
  inherited Init;
  S.Read(DataType, SizeOf(Byte));
  ParamName := S.ReadShortString;
  case DataType of
    wsdt_ansichar:
      begin
        DataChar := S.ReadShortString;
        //S.Read(DataChar, SizeOf(ansiChar));
      end;
    wsdt_pstring:
      begin
        DataPString := S.ReadStr
      end;
    wsdt_dec, wsdt_hex:
      begin
        DataDec := 0;
        S.Read(ATVBits, SizeOf(Byte));
        case ATVBits of
          TV32:
            begin
              S.Read(DataDec, SizeOf(Integer));
            end;
          TV64:
            begin
              S.Read(DataDec, SizeOf(int64));
            end;
        end;
        //S.Read(DataDec, SizeOf(NativeInt));
      end;
  end;

end;

destructor TWSDataParams.Done;
begin
  objects.DisposeStr(DataPString);
  inherited Done;
end;

procedure TWSDataParams.Store(var S : TStream);
type
  TVBits = (TV32, TV64);
var
  ATVBits : TVBits;
begin
  {$IFDEF WIN64}
    ATVBits := TV64;
  {$ELSE}
    ATVBits := TV32;
  {$ENDIF}
  S.Write(DataType, SizeOf(Byte));
  S.WriteStr(ParamName);
  case DataType of
    wsdt_ansichar:
      begin
        S.WriteStr(DataChar);
        //S.Write(DataChar, SizeOf(ansiChar));
      end;
    wsdt_pstring:
      begin
        S.WriteStr(DataPString);
      end;
    wsdt_dec, wsdt_hex:
      begin
        S.Write(ATVBits, SizeOf(Byte));
        S.Write(DataDec, SizeOf(NativeInt));
      end;
  end;
end;

{private }
procedure TWSDataParams.InitData;
begin
  DataChar    := #0;
  DataPString := nil;
  DataDec     := 0;
end;



{ TWSCntlsToLink }
constructor TWSCntlsToLink.Init(AId : TIdControl; ACntl :PView; AType : TChildsForm);
begin
  inherited Init;
  Id   := AId;
  Cntl := ACntl;
  CntlType := AType;
end;


{ TWSFormChilds }
constructor TWSFormChilds.Init(APair : TPairCntlForm);
begin
  inherited Init;
  Pair := APair;
end;

destructor TWSFormChilds.Done;
begin
  inherited Done;
end;

{ TWSMover }

constructor TWSMover.Init(Where: TPoint; AItems: PVObject);
var
  R: TRect;
  YSize: Integer;
begin
  YSize := 1;
  if AItems is TCollection then
  begin
    YSize := PCollection(AItems).Count;
  end;
  if YSize > 3 then
    YSize := 3;
  R.Assign(Where.X, Where.Y, Where.X + 12, Where.Y + YSize);

  inherited Init(R);
  SetState(sfShadow, True);
  SetState(sfActive, True);
  Items := AItems;
end;

procedure TWSMover.Draw;
begin
  Abstract;
end;

{ TWSCntlMover }
procedure TWSCntlMover.Draw;
var
  B: TDrawBuffer;
  C: Word;
  F: PWSFormChilds;
begin
  F := PWSFormChilds(Self.Items);
  C := GetColor(1);
  MoveChar(B, #32, C, Size.X);
  MoveStr(B, F.Pair.KeyStr, C);
  WriteLine(0, 0, Size.X, 1, B);
end;

procedure TWSCntlMover.RepaintShadow;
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
  Message(Desktop, evBroadcast, vmShadowRepaint, nil);
end;

{ TWSCntlList }

function TWSCntlList.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  P : PWSFormChilds;
  L : Integer;
begin
  if (List <> nil) and (Item < List.Count) then
  begin
    P := List.At(Item);
    L := Length(P.Pair.KeyStr);
    if L > MaxLen then
      Result := Copy(P.Pair.KeyStr, 1, MaxLen)
    else
      Result := P.Pair.KeyStr;
  end
end;

procedure TWSCntlList.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
end;

procedure TWSCntlList.PickUpItem(Item: Integer; Where: TPoint);
var
  R       : TRect;
  Mover   : PWSMover;
  E       : TEvent;
  Min, Max: TPoint;
  F       : PWSFormChilds;
begin
  F := List.At(Item);
  Dec(Where.Y);
  Mover := TWSCntlMover.Init(Where, F);
  Inc(Where.Y);
  Desktop.Insert(Mover);
  Desktop.GetExtent(R);

  E.What := evMouseDown;
  E.Where := Where;
  Min := Mover.Size;
  Max := Min;
  Mover.DragView(E, dmDragMove, R, Min, Max);
  Message(Desktop, evBroadcast, cmCntlDropped, Mover);
  Mover.Done;
end;

procedure TWSCntlList.WantDragDrop(var Event : TEvent; MousePos : TPoint);
begin
  { possibly a drag/drop operation }
  if (MousePos.X > 0) and (MousePos.X <= 13) and (Event.Buttons = mbLeftButton) then
  begin
    PickUpItem(Focused, MousePos);
    ClearEvent(Event);
  end;
end;

{ TWSLinksList }
function TWSLinksList.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  P : PWSCntlsToLink;
  L : Integer;
begin
  if (List <> nil) and (Item < List.Count) then
  begin
    P := List.At(Item);
    L := Length(P.Id);
    if L > MaxLen then
      Result := Copy(P.Id, 1, MaxLen)
    else
      Result := P.Id;
  end
  else begin
    Result := '<No Link>'
  end;
end;

{ TWSParamsList }
function TWSParamsList.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  P : PWSDataParams;
  L : Integer;
  S : shortString;
begin
  if (List <> nil) and (Item < List.Count) and (Item >= 0) then
  begin
    P := List.At(Item);
    S := '';
    case P.DataType of
      wsdt_ansichar:
        begin
          S := P.ParamName + ' (%c):= ' + P.DataChar;
        end;
      wsdt_pstring:
        begin
          S := P.ParamName + ' (%s):= ' + P.DataPString^;
        end;
      wsdt_dec:
        begin
          DRIVERS.ValToshort(S, P.DataDec);
          S := P.ParamName + ' (%d):= ' + S;
        end;
      wsdt_hex:
        begin
          S := ClearHexdecimal(objects.QH(Int64(P.DataDec)));
          S := P.ParamName + ' (%x):= ' + S;
        end;
    end;
    L := Length(S);
    if L > MaxLen then
      Result := Copy(S, 1, MaxLen)
    else
      Result := S;
  end
  else begin
    Result := '<No Param>';
  end;
end;

{ TWSHistList }
function TWSHistList.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  P : PStringLine;
  L : Integer;
begin
  if (List <> nil) and (Item < List.Count) then
  begin
    P := List.At(Item);
    L := Length(P.Line);
    if L > MaxLen then
      Result := Copy(P.Line, 1, MaxLen)
    else
      Result := P.Line;
  end
  else begin
    Result := '<No Hist>'
  end;
end;

{ TWSClustersList }
function TWSClustersList.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  P : PString;
  L : Integer;
begin
  if (List <> nil) and (Item < List.Count) then
  begin
    P := List.At(Item);
    L := Length(P^);
    if L > MaxLen then
      Result := Copy(P^, 1, MaxLen)
    else
      Result := P^;
  end
  else begin
    Result := '<No Item>'
  end;
end;

{ TWSListBoxList }

function TWSListBoxList.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  P : PString;
  L : Integer;
begin
  if (List <> nil) and (Item < List.Count) then
  begin
    P := List.At(Item);
    L := Length(P^);
    if L > MaxLen then
      Result := Copy(P^, 1, MaxLen)
    else
      Result := P^;
  end
  else begin
    Result := '<No Item>'
  end;
end;


{ TWSDialogCntls. }
constructor TWSDialogCntls.Init(ATitle : wsShort);
var
  R    : TRect;
  VS   : PScrollBar;
  P    : PView;
begin
  //if Atitle = '' then
    //ATitle := 'TV Cntls';

  App.Desktop.GetExtent(R);
  R.Assign(R.B.X-19,1,R.B.X-2,15);
  inherited Init(R, '');   //ofCenterY
  Flags := Flags - wfClose;

  ListCntls := WSControls.ListCntl;

  R.Assign(1, 1, 16, 2);
  P := TColoredText.Init(R, #3'TVControls', $1E); //$4F); //$0A);
  Insert(P);
  P.Options := P.Options or ofFramed;


  R.Assign(16, 3, 17, 13);
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(1, 3, 16, 13);
  LView := TWSCntlList.Init(R, 1, nil, VS);
  Insert(LView);
  LView.SetList(ListCntls);
  LView.SetRange(ListCntls.Count);

  IsOpen := False;
end;

destructor TWSDialogCntls.Done;
begin
  inherited Done;
end;

function TWSDialogCntls.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmClose then
  begin
    Self.Hide;
    Result := False;
  end;
end;

procedure TWSDialogCntls.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  IsOpen := (State and sfVisible) <> 0;
end;

procedure TWSDialogCntls.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmCancel:
        begin
          Valid(cmClose);
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadCast then
  begin

  end;
end;

{ TWSButton }

constructor TWSButton.Init(var Bounds: TRect; ATitle: TTitleStr; ACommand: Word;
                           AFlags: Word; AId : TIdControl; AIndx : Integer);
begin
  inherited Init(Bounds, ATitle, ACommand, AFlags);
  Memory.NewBuffer(DataButt, SizeOf(TWSButtonEdDat));
  PWSButtonEdDat(DataButt)^.Indx     := AIndx;
  PWSButtonEdDat(DataButt)^.IdButton := AId;
  PWSButtonEdDat(DataButt)^.cmName   := 'cmValid';
  PWSButtonEdDat(DataButt)^.hcName   := 'hcNoContext';

  PWSButtonEdDat(DataButt)^.Button   := Self;
  Restored := False;
end;

constructor TWSButton.Load(var S: TStream);
begin
  inherited Load(S);
  Memory.NewBuffer(DataButt, SizeOf(TWSButtonEdDat));
  S.Read(PWSButtonEdDat(DataButt)^.Indx, SizeOf(Integer));
  PWSButtonEdDat(DataButt)^.IdButton := S.ReadShortString;
  PWSButtonEdDat(DataButt)^.cmName   := S.ReadShortString;
  PWSButtonEdDat(DataButt)^.hcName   := S.ReadShortString;
  PWSButtonEdDat(DataButt)^.Button   := Self;
  Restored := True;
end;

destructor TWSButton.Done;
begin
  if DataButt <> nil then
    Memory.DisposeBuffer(DataButt);
  inherited Done;
end;

function TWSButton.GetPalette : PPalette;
const
  //CButtonMove: shortString = #10#11#12#13#14#14#14#15;
  //CButtonMove: shortString = #1#2#3#4#5#6#7#8;
  //CButton: shortString = #10#11#12#13#14#14#14#15;
  CButtonMove: shortString = #5#6#7#8#9#10#11#12;
begin
  if (State and sfDragging) = 0 then
    Result := @CButton
  else
    Result := @CButtonMove;
end;

procedure TWSButton.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPoint;
begin
  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if Event.Buttons = mbLeftButton then
        PropButtonEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_Button, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSButtonEdDat(DataButt)^.IdButton;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_Button;
         end;
    end;
  end;
end;

procedure TWSButton.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSButton.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSButton.PropButtonEditor;
var
  D : PWSButtonEditor;
  R : TRect;
begin
  R.Assign(0, 0, 40, 17);
  D := TWSButtonEditor.Init(R, 'TV Button Prop. Editor', DataButt);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataButt) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSButton.OpenPopUp;
var
  Res  : Word;
begin
  Res := OpenMenuPopUp(PWSButtonEdDat(DataButt)^.IdButton, Self);
  case Res of
    cmPropChild:
      begin
        PropButtonEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(PWSButtonEdDat(DataButt)^.IdButton, Self);
      end;
  end;
end;

procedure TWSButton.Store(var S : TStream);
begin
  inherited Store(S);
  S.Write(PWSButtonEdDat(DataButt)^.Indx, SizeOf(Integer));
  S.WriteStr(PWSButtonEdDat(DataButt)^.IdButton);
  S.WriteStr(PWSButtonEdDat(DataButt)^.cmName);
  S.WriteStr(PWSButtonEdDat(DataButt)^.hcName);
end;

function TWSButton.GetHCControl : PPairKey;
var
  P : PWSButtonEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSButtonEdDat(DataButt);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSButton.ControlCompile : PCntlCompileData;
var
  PButt   : PWSButtonEdDat;
  R       : TRect;
  SFlags  : shortString;
  SRect   : shortString;
  ATitle  : shortString;
  SCreate : shortString;
  SDef    : ShortString;
  SInsert : ShortString;
  sShort  : ShortString;
  A       : TArray<shortString>;
  I       : Integer;
  FormName: TWSFormName;
  TVRName : FNameStr;

  procedure addButtonFlags(S1 : shortString);
  begin
    if SFlags <> '' then
      SFlags := SFlags + ' or ' + S1
    else
      SFlags := S1;
  end;

begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  PButt := PWSButtonEdDat(DataButt);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= PButt^.IdButton;
  Result^.CntlType := chd_Button;

  Result^.typeCast := PButt^.IdButton + ' := PButton(view);';

  Self.GetBounds(R);
  ATitle := Self.GetTitle; //Button title

  //Rectangle declaration
  SRect := '  ' + BuildStringRect(R);

  //button flags
  SFlags := '';
  if (Self.Flags and bfDefault) <> 0  then
    addButtonFlags('bfDefault');
  if (Self.Flags and bfLeftJust) <> 0  then
    addButtonFlags('bfLeftJust');
  if (Self.Flags and bfBroadcast) <> 0  then
    addButtonFlags('bfBroadcast');
  if (Self.Flags and bfGrabFocus) <> 0  then
    addButtonFlags('bfGrabFocus');

  if SFlags = '' then
    SFlags := 'bfNormal';

  SCreate := '  ' + PButt^.IdButton + ' := TButton.Init(R, ' + #39 + ATitle + #39 +', ';
  SCreate := SCreate + PButt^.cmName + ', ' + SFlags + ');';

  SDef := '  ' + PButt^.IdButton + '.AmDefault := ';
  if Self.AmDefault then
    SDef := SDef + 'True;'
  else
    SDef := SDef + 'False;';

  SInsert := '  Insert(' +PButt^.IdButton + ');';


  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));    //l1
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));  //l2

  A := BuildWinOptions(Self.Options, PButt^.IdButton);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, PButt^.IdButton);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, PButt^.IdButton);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  Result^.CntlCode.Insert(TStringLIne.Init(SDef));     //l3

  sShort := #39+FormName + '.' + PButt^.IdButton+#39;
  SCreate:= '// ' + PButt^.IdButton + ' := PButton(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + PButt^.IdButton + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  Result^.Instance := TButton.Init(R, ATitle, Self.Command, Self.Flags);
  PButton(Result^.Instance).Options := Self.Options;
  PButton(Result^.Instance).GrowMode:= Self.GrowMode;
  PButton(Result^.Instance).DragMode:= Self.DragMode;
  PButton(Result^.Instance).HelpCtx := Self.HelpCtx;
  PButton(Result^.Instance).AmDefault := Self.AmDefault;

  Result^.cmName  := PButt^.cmName;
  Result^.hcName  := PButt^.hcName;
  Result^.cmValue := Self.Command;
  Result^.hcValue := Self.HelpCtx;

  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmGrabDefault'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleaseDefault'));

  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.WngCMD     := '';
  Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.WSRecDat   := nil;
  Result^.RezOLNode  := nil;
end;


{ TWSInputLine }
constructor TWSInputLine.Init(var Bounds: TRect; AMaxLen: Integer;
                              AId : TIdControl; AIndx : Integer);
begin
  inherited Init(Bounds, AMaxLen);
  Memory.NewBuffer(DataIL, SizeOf(TWSInputLineEdDat));
  PWSInputLineEdDat(DataIL)^.Indx     := AIndx;
  PWSInputLineEdDat(DataIL)^.IdILine  := AId;
  PWSInputLineEdDat(DataIL)^.hcName   := 'hcNoContext';
  PWSInputLineEdDat(DataIL)^.InputLine:= Self;
  Restored := False;
end;

constructor TWSInputLine.Load(var S: TStream);
begin
  inherited Load(S);
  Memory.NewBuffer(DataIL, SizeOf(TWSInputLineEdDat));

  S.Read(PWSInputLineEdDat(DataIL)^.Indx, SizeOf(Integer));
  PWSInputLineEdDat(DataIL)^.IdILine := S.ReadShortString;
  PWSInputLineEdDat(DataIL)^.hcName  := S.ReadShortString;

  PWSInputLineEdDat(DataIL)^.InputLine:= Self;
  Restored := True;
end;

destructor TWSInputLine.Done;
begin
  if DataIL <> nil then
    Memory.DisposeBuffer(DataIL);
  inherited Done;
end;

function TWSInputLine.GetPalette : PPalette;
const
  //CInputLine: shortString = #19#19#20#21;
  CInputLineMove: shortString = #14#14#15#16;
begin
  if (State and sfDragging) = 0 then
    Result := @CInputLine
  else
    Result := @CInputLineMove;
end;

procedure TWSInputLine.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  if (State and sfSelected) <> 0 then
    SelectAll(False);

  if ((State and sfFocused) <> 0) or ((State and sfCursorVis) <> 0) then
  begin
    Enable := Enable and ((State and sfSelected) <> 0);
    if Enable then
      Enable := not Enable;
    Drivers.ShowHideCursor(Enable);
  end;
end;

procedure TWSInputLine.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPOint;
begin
  if (State and sfCursorVis) <> 0 then
    SetState(sfCursorVis, False);

  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if Event.Buttons = mbLeftButton then
        PropInputLineEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_InputLine, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSInputLineEdDat(DataIL)^.IdILine;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_InputLine;
         end;
    end;
  end;
end;

procedure TWSInputLine.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSInputLine.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSInputLine.PropInputLineEditor;
var
  D : PWSInputLineEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 11);
  D := TWSInputLineEditor.Init(R, 'TV InputLine Prop. Editor', DataIL);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataIL) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSInputLine.OpenPopUp;
var
  Res : Word;
begin
  Res := OpenMenuPopUp(PWSInputLineEdDat(DataIL)^.IdILine, Self);
  case Res of
    cmPropChild:
      begin
        PropInputLineEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(PWSInputLineEdDat(DataIL)^.IdILine, Self);
      end;
  end;
end;

procedure TWSInputLine.Store(var S : TStream);
begin
  inherited Store(S);
  S.Write(PWSInputLineEdDat(DataIL)^.Indx, SizeOf(Integer));
  S.WriteStr(PWSInputLineEdDat(DataIL)^.IdILine);
  S.WriteStr(PWSInputLineEdDat(DataIL)^.hcName);
end;

function TWSInputLine.GetHCControl : PPairKey;
var
  P : PWSInputLineEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSInputLineEdDat(DataIL);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSInputLine.ControlCompile : PCntlCompileData;
var
  PIline  : PWSInputLineEdDat;
  R       : TRect;
  SRect   : shortString;
  ATitle  : shortString;
  AMax    : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  SLine   : ShortString;
  A       : TArray<shortString>;
  sShort  : shortString;
  I, Len  : Integer;
  FormName: TWSFormName;
  TVRName : FNameStr;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  PIline := PWSInputLineEdDat(Self.DataIL);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= PIline^.IdILine;
  Result^.CntlType := chd_InputLine;
  Result^.typeCast := PIline^.IdILine + ' := PInputLine(view);';

  Self.GetBounds(R);
  ATitle := Self.GetDataInput; //Button title
  ValToshort(AMax, Self.MaxLen);

  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + PIline^.IdILine + ' := TInputLine.Init(R, ' + AMax + ');';
  SInsert := '  Insert(' + PIline^.IdILine + ');';


  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));    //l1
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));  //l2

  A := BuildWinOptions(Self.Options, PIline^.IdILine);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, PIline^.IdILine);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, PIline^.IdILine);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + PIline^.IdILine+#39;
  SCreate:= '// ' + PIline^.IdILine + ' := PInputLine(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + PIline^.IdILine + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4

  if ATitle <> '' then
  begin
    SLIne := '  ' + PIline^.IdILine + '.ChangeDataInput(';
    A := BuildStringLine(Length(SLIne), 80, ATitle, Len);
    SLIne := SLIne + A[0];
    if Len = 1 then
      SLIne := SLIne + ');';
    Result^.CntlCode.Insert(TStringLIne.Init(SLine));
    if Len > 1 then
    begin
      for I:=1 to Len-1 do
      begin
        if I = Len-1 then
          Result^.CntlCode.Insert(TStringLIne.Init('  ' + A[I]+');'))
        else
          Result^.CntlCode.Insert(TStringLIne.Init('  ' + A[I]));
      end;
    end;
  end;


  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  Result^.Instance := TInputLine.Init(R, Self.MaxLen);
  PInputLine(Result^.Instance).Options := Self.Options;
  PInputLine(Result^.Instance).GrowMode:= Self.GrowMode;
  PInputLine(Result^.Instance).DragMode:= Self.DragMode;
  PInputLine(Result^.Instance).HelpCtx := Self.HelpCtx;
  if ATitle <> '' then
    PInputLine(Result^.Instance).ChangeDataInput(ATitle);

  Result^.hcName := PIline^.hcName;
  Result^.hcValue:= Self.HelpCtx;
  Result^.RecCntl:= 'R' + PIline^.IdILine + ' : String[' + AMax + '];';
  Result^.RecVal := Self.GetDataInput;

  Result^.WSRecDat := TCollection.Init(1, 1);
  sShort := '  Data.' + 'R' + PIline^.IdILine + ' := ' +
            #39 + Result^.RecVal + #39 + ';';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));

  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReceivedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleasedFocus'));


  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.WngCMD     := '';
  Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.RezOLNode  := nil;
end;

{ TWSLabel }
constructor TWSLabel.Init(var Bounds: TRect; AText: shortString;
                          AId : TIdControl; AIndx : Integer);
begin
  inherited Init(Bounds, AText, nil);

  Memory.NewBuffer(DataLabel, SizeOf(TWSLabelEdDat));
  PWSLabelEdDat(DataLabel)^.Indx     := AIndx;
  PWSLabelEdDat(DataLabel)^.Idlabel  := AId;
  PWSLabelEdDat(DataLabel)^.LinkId   := '';
  PWSLabelEdDat(DataLabel)^.LinkType := chd_reserved;
  PWSLabelEdDat(DataLabel)^.hcName   := 'hcNoContext';
  PWSLabelEdDat(DataLabel)^.LabelCntl:= Self;
  Restored := False;
end;

constructor TWSLabel.Load(var S: TStream);
begin
  inherited Load(S);
  Memory.NewBuffer(DataLabel, SizeOf(TWSLabelEdDat));

  S.Read(PWSLabelEdDat(DataLabel)^.Indx, SizeOf(Integer));
  PWSLabelEdDat(DataLabel)^.Idlabel := S.ReadShortString;
  PWSLabelEdDat(DataLabel)^.LinkId  := S.ReadShortString;
  S.Read(PWSLabelEdDat(DataLabel)^.LinkType, SizeOf(Byte));
  PWSLabelEdDat(DataLabel)^.hcName  := S.ReadShortString;
  PWSLabelEdDat(DataLabel)^.LabelCntl:= Self;

  Restored := True;
end;

destructor TWSLabel.Done;
begin
  if DataLabel <> nil then
    Memory.DisposeBuffer(DataLabel);
  inherited Done;
end;

function TWSLabel.GetPalette : PPalette;
const
  CLabelMove: shortString = #14#14#15#16;
begin
  if ((State and sfDragging) = 0) then
  begin
    if Self.Link <> nil then
      Result := @CLabel
    else
      Result := @CHistoryViewer;
  end
  else
    Result := @CLabelMove;
end;

procedure TWSLabel.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPoint;
begin
  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if Event.Buttons = mbLeftButton then
        PropLabelEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_Label, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin
             if (Self.Link <> nil) and (Self.Link = Event.InfoPtr) then
             begin
               message(Self.Link, evBroadCast, cmGetCntrlName,
                       @PWSLabelEdDat(DataLabel)^.LinkId);
             end;
           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSLabelEdDat(DataLabel)^.LinkId;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_Label;
         end;
    end;
  end;
end;

procedure TWSLabel.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSLabel.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSLabel.PropLabelEditor;
var
  D : PWSCntlLabelEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 14);
  D := TWSCntlLabelEditor.Init(R, 'TV Label Prop. Editor', DataLabel);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataLabel) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSLabel.OpenPopUp;
var
  Res : Word;
begin
  Res := OpenMenuPopUp(PWSLabelEdDat(DataLabel)^.Idlabel, Self);
  case Res of
    cmPropChild:
      begin
        PropLabelEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(PWSLabelEdDat(DataLabel)^.Idlabel, Self);
      end;
  end;
end;

procedure TWSLabel.Store(var S : TStream);
begin
  inherited Store(S);

  S.Write(PWSLabelEdDat(DataLabel)^.Indx, SizeOf(Integer));
  S.WriteStr(PWSLabelEdDat(DataLabel)^.Idlabel);
  S.WriteStr(PWSLabelEdDat(DataLabel)^.LinkId);
  S.Write(PWSLabelEdDat(DataLabel)^.LinkType, SizeOf(Byte));
  S.WriteStr(PWSLabelEdDat(DataLabel)^.hcName);

  PWSLabelEdDat(DataLabel)^.LabelCntl:= Self;
end;

function TWSLabel.GetHCControl : PPairKey;
var
  P : PWSLabelEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSLabelEdDat(DataLabel);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSLabel.ControlCompile : PCntlCompileData;
var
  PDLable : PWSLabelEdDat;
  R       : TRect;
  SRect   : shortString;
  ATitle  : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  A       : TArray<shortString>;
  sShort  : shortString;
  I       : Integer;
  FormName: TWSFormName;
  TVRName : FNameStr;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  PDLable := PWSLabelEdDat(DataLabel);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= PDLable^.Idlabel;
  Result^.CntlType := chd_Label;
  Result^.typeCast := PDLable^.Idlabel + ' := PLabel(view);';

  Self.GetBounds(R);
  Self.GetText(ATitle);

  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + PDLable^.Idlabel + ' := TLabel.Init(R, ' + #39 + ATitle + #39 + ', nil);';
  SInsert := '  Insert(' + PDLable^.Idlabel + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));    //l1
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));  //l2

  A := BuildWinOptions(Self.Options, PDLable^.Idlabel);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, PDLable^.Idlabel);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, PDLable^.Idlabel);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + PDLable^.Idlabel+#39;
  SCreate:= '// ' + PDLable^.Idlabel + ' := PLabel(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + PDLable^.Idlabel + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  Result^.Instance := TLabel.Init(R, ATitle, nil);
  PLabel(Result^.Instance).Options := Self.Options;
  PLabel(Result^.Instance).GrowMode:= Self.GrowMode;
  PLabel(Result^.Instance).DragMode:= Self.DragMode;
  PLabel(Result^.Instance).HelpCtx := Self.HelpCtx;

  Result^.hcName := PDLable^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  Result^.IdLink   := PDLable^.LinkId;
  Result^.LinkType := PDLable^.LinkType;

  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.WngCMD     := '';
  Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.WSRecDat   := nil;
  Result^.ListEvBCast:= nil;
  Result^.RezOLNode  := nil;
end;

{ TWSStaticTxt }
constructor TWSStaticTxt.Init(var Bounds: TRect; AText: shortString;
                              AId : TIdControl; AIndx : Integer);
var
  P : PWSStaticTxtEdDat;
  L : Integer;
begin
  inherited Init(Bounds, AText);

  Memory.NewBuffer(DataStaticTxt, SizeOf(TWSStaticTxtEdDat));
  P := PWSStaticTxtEdDat(DataStaticTxt);
  L := Length(AId);

  P^.Indx            := AIndx;
  P^.IdStatic        := AId;
  P^.hcName          := 'hcNoContext';
  P^.MemoData.Length := L;
  setLength(P^.MemoData.Buffer, 256);
  FillChar(P^.MemoData.Buffer[0], 256, 0);
  Move(AId[1], P^.MemoData.Buffer[0], L);
  P^.StTxtCntl:= Self;
  Restored := False;
end;

constructor TWSStaticTxt.Load(var S: TStream);
var
  P : PWSStaticTxtEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataStaticTxt, SizeOf(TWSStaticTxtEdDat));
  P := PWSStaticTxtEdDat(DataStaticTxt);
  setLength(P^.MemoData.Buffer, 256);
  FillChar(P^.MemoData.Buffer[0], 256, 0);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdStatic := S.ReadShortString;
  P^.hcName   := S.ReadShortString;
  S.Read(P^.MemoData.Length, SizeOf(Integer));
  if P^.MemoData.Length > Length(P^.MemoData.Buffer) then
  begin
    setLength(P^.MemoData.Buffer, P^.MemoData.Length+1);
    FillChar(P^.MemoData.Buffer[0], P^.MemoData.Length+1, 0);
  end;

  S.Read(P^.MemoData.Buffer[0], P^.MemoData.Length+1);
  P^.StTxtCntl:= Self;
  Restored := True;
end;

destructor TWSStaticTxt.Done;
var
  P : PWSStaticTxtEdDat;
begin
  if DataStaticTxt <> nil then
  begin
    P := PWSStaticTxtEdDat(DataStaticTxt);
    setLength(P^.MemoData.Buffer, 0);
    Memory.DisposeBuffer(DataStaticTxt);
  end;
  inherited Done;
end;

function TWSStaticTxt.GetPalette : PPalette;
const
  //CStaticText: shortString = #6;
  CStaticTextMove: shortString = #12;
begin
  if ((State and sfDragging) = 0) then
    Result := @CStaticText
  else
    Result := @CStaticTextMove;
end;

procedure TWSStaticTxt.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPoint;
begin
  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if Event.Buttons = mbLeftButton then
        PropStaticTextEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_StaticText, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSStaticTxtEdDat(DataStaticTxt)^.IdStatic;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_StaticText;
         end;
    end;
  end;
end;

procedure TWSStaticTxt.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSStaticTxt.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSStaticTxt.PropStaticTextEditor;
var
  D : PWSCntlStTxtEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 15);
  D := TWSCntlStTxtEditor.Init(R, 'TV St.Text Prop. Editor', DataStaticTxt);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataStaticTxt) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSStaticTxt.OpenPopUp;
var
  Res : Word;
begin
  Res := OpenMenuPopUp(PWSStaticTxtEdDat(DataStaticTxt)^.IdStatic, Self);
  case Res of
    cmPropChild:
      begin
        PropStaticTextEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(PWSStaticTxtEdDat(DataStaticTxt)^.IdStatic, Self);
      end;
  end;
end;

procedure TWSStaticTxt.Store(var S : TStream);
var
  P : PWSStaticTxtEdDat;
begin
  inherited Store(S);
  P := PWSStaticTxtEdDat(DataStaticTxt);

  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdStatic);
  S.WriteStr(P^.hcName);
  S.Write(P^.MemoData.Length, SizeOf(Integer));
  S.Write(P^.MemoData.Buffer[0], P^.MemoData.Length+1);
end;

function TWSStaticTxt.GetHCControl : PPairKey;
var
  P : PWSStaticTxtEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSStaticTxtEdDat(DataStaticTxt);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSStaticTxt.ControlCompile : PCntlCompileData;
var
  P       : PWSStaticTxtEdDat;
  R       : TRect;
  SRect   : shortString;
  AText   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  A       : TArray<shortString>;
  sShort  : shortString;
  I, Len  : Integer;
  FormName: TWSFormName;
  TVRName : FNameStr;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  P := PWSStaticTxtEdDat(DataStaticTxt);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdStatic;
  Result^.CntlType := chd_StaticText;
  Result^.typeCast := P^.IdStatic + ' := PStaticText(view);';

  Self.GetBounds(R);
  Self.GetText(AText);


  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdStatic + ' := TStaticText.Init(R, ';
  A := BuildStringLine(Length(SCReate), 80, AText, Len);
  SCreate := SCreate + A[0];
  if Len = 1 then
    SCreate := SCreate + ');';
  SInsert := '  Insert(' + P^.IdStatic + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));    //l1
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));  //l2

  if Len > 1 then
  begin
    for I:=1 to Len-1 do
    begin
      if I = Len-1 then
        Result^.CntlCode.Insert(TStringLIne.Init('  ' + A[I]+');'))
      else
        Result^.CntlCode.Insert(TStringLIne.Init('  ' + A[I]));
    end;
  end;
  setLength(A, 0);

  A := BuildWinOptions(Self.Options, P^.IdStatic);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, P^.IdStatic);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdStatic);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdStatic+#39;
  SCreate:= '// ' + P^.IdStatic + ' := PStaticText(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdStatic + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //Insert Control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  Result^.Instance :=  TStaticText.Init(R, AText);
  PStaticText(Result^.Instance).Options := Self.Options;
  PStaticText(Result^.Instance).GrowMode:= Self.GrowMode;
  PStaticText(Result^.Instance).DragMode:= Self.DragMode;
  PStaticText(Result^.Instance).HelpCtx := Self.HelpCtx;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;


  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.WSRecDat   := nil;
  Result^.ListEvBCast:= nil;
  Result^.RezOLNode  := nil;
end;

{ TWSColoredTxt }
constructor TWSColoredTxt.Init(var Bounds: TRect; AText: shortString; AColor : Byte;
                               AId : TIdControl; AIndx : Integer);
var
  P : PWSColorTxtEdDat;
  L : Integer;
begin
  inherited Init(Bounds, AText, AColor);

  Memory.NewBuffer(DataColorTxt, SizeOf(TWSColorTxtEdDat));
  P := PWSColorTxtEdDat(DataColorTxt);
  L := Length(AId);

  P^.Indx            := AIndx;
  P^.IdColor         := AId;
  P^.hcName          := 'hcNoContext';
  P^.MemoData.Length := L;
  setLength(P^.MemoData.Buffer, 256);
  FillChar(P^.MemoData.Buffer[0], 256, 0);
  Move(AId[1], P^.MemoData.Buffer[0], L);
  P^.Color       := AColor;
  P^.ColorTxtCntl:= Self;
  Restored       := False;
end;

constructor TWSColoredTxt.Load(var S: TStream);
var
  P : PWSColorTxtEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataColorTxt, SizeOf(TWSColorTxtEdDat));
  P := PWSColorTxtEdDat(DataColorTxt);
  setLength(P^.MemoData.Buffer, 256);
  FillChar(P^.MemoData.Buffer[0], 256, 0);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdColor := S.ReadShortString;
  P^.hcName  := S.ReadShortString;
  S.Read(P^.MemoData.Length, SizeOf(Integer));
  if P^.MemoData.Length > Length(P^.MemoData.Buffer) then
  begin
    setLength(P^.MemoData.Buffer, P^.MemoData.Length+1);
    FillChar(P^.MemoData.Buffer[0], P^.MemoData.Length+1, 0);
  end;

  S.Read(P^.MemoData.Buffer[0], P^.MemoData.Length+1);
  S.Read(P^.Color, SizeOf(Byte));
  P^.ColorTxtCntl := Self;
  Restored := True;
end;

destructor TWSColoredTxt.Done;
var
  P : PWSColorTxtEdDat;
begin
  if DataColorTxt <> nil then
  begin
    P := PWSColorTxtEdDat(DataColorTxt);
    setLength(P^.MemoData.Buffer, 0);
    Memory.DisposeBuffer(DataColorTxt);
  end;
  inherited Done;
end;

function TWSColoredTxt.GetTheColor: Byte;
begin
  if ((State and sfDragging) = 0) then
    Result := inherited GetTheColor
  else begin
    if Self.Attr <> $0A then
      Result := $0A
    else
      Result := $A0;
  end;
end;

procedure TWSColoredTxt.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPoint;
begin
  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if Event.Buttons = mbLeftButton then
        PropColoredTextEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_ColoredText, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSColorTxtEdDat(DataColorTxt)^.IdColor;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_ColoredText;
         end;
    end;
  end;
end;

procedure TWSColoredTxt.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSColoredTxt.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSColoredTxt.PropColoredTextEditor;
var
  D : PWSCntlColorTxtEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 22);
  D := TWSCntlColorTxtEditor.Init(R, 'TV ColorText Prop. Editor', DataColorTxt);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataColorTxt) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSColoredTxt.OpenPopUp;
var
  Res : Word;
  P   : PWSColorTxtEdDat;
begin
  P := PWSColorTxtEdDat(DataColorTxt);
  Res := OpenMenuPopUp(P^.IdColor, Self);
  case Res of
    cmPropChild:
      begin
        PropColoredTextEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(P^.IdColor, Self);
      end;
  end;
end;

procedure TWSColoredTxt.Store(var S : TStream);
var
  P : PWSColorTxtEdDat;
begin
  inherited Store(S);
  P := PWSColorTxtEdDat(DataColorTxt);

  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdColor);
  S.WriteStr(P^.hcName);
  S.Write(P^.MemoData.Length, SizeOf(Integer));
  S.Write(P^.MemoData.Buffer[0], P^.MemoData.Length+1);
  S.Write(P^.Color, SizeOf(Byte));
end;

function TWSColoredTxt.GetHCControl : PPairKey;
var
  P : PWSColorTxtEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSColorTxtEdDat(DataColorTxt);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSColoredTxt.ControlCompile : PCntlCompileData;
var
  P       : PWSColorTxtEdDat;
  R       : TRect;
  SRect   : shortString;
  AText   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  A       : TArray<shortString>;
  sShort  : shortString;
  I, Len  : Integer;
  FormName: TWSFormName;
  TVRName : FNameStr;
  sBH     : shortString;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  P := PWSColorTxtEdDat(DataColorTxt);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdColor;
  Result^.CntlType := chd_ColoredText;
  Result^.typeCast := P^.IdColor + ' := PColoredText(view);';

  Self.GetBounds(R);
  Self.GetText(AText);

  sBH := '$'+objects.BH(Self.Attr);

  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdColor + ' := TColoredText.Init(R, ';
  A := BuildStringLine(Length(SCReate), 80, AText, Len);
  SCreate := SCreate + A[0];
  if Len = 1 then
    SCreate := SCreate + ', ' + sBH + ');';
  SInsert := '  Insert(' + P^.IdColor + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));    //l1
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));  //l2

  if Len > 1 then
  begin
    for I:=1 to Len-1 do
    begin
      if I = Len-1 then
        Result^.CntlCode.Insert(TStringLIne.Init('  ' + A[I]+', ' + sBH + ');'))
      else
        Result^.CntlCode.Insert(TStringLIne.Init('  ' + A[I]));
    end;
  end;
  setLength(A, 0);

  A := BuildWinOptions(Self.Options, P^.IdColor);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, P^.IdColor);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdColor);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdColor+#39;
  SCreate:= '// ' + P^.IdColor + ' := PColoredText(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdColor + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //Insert Control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  Result^.Instance :=  TColoredText.Init(R, AText, Self.Attr);
  PColoredText(Result^.Instance).Options := Self.Options;
  PColoredText(Result^.Instance).GrowMode:= Self.GrowMode;
  PColoredText(Result^.Instance).DragMode:= Self.DragMode;
  PColoredText(Result^.Instance).HelpCtx := Self.HelpCtx;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.WSRecDat   := nil;
  Result^.ListEvBCast:= nil;
  Result^.RezOLNode  := nil;
end;

{ TWSParamTxt }
constructor TWSParamTxt.Init(var Bounds: TRect; AText: shortString; AParamCount : Integer;
                     AId : TIdControl; AIndx : Integer);
var
  P : PWSParamTxtEdDat;
  L : Integer;
begin
  inherited Init(Bounds, AText, AParamCount);

  Memory.NewBuffer(DataParamTxt, SizeOf(TWSParamTxtEdDat));
  P := PWSParamTxtEdDat(DataParamTxt);
  L := Length(AId);

  P^.Indx            := AIndx;
  P^.IdParamTxt      := AId;
  P^.hcName          := 'hcNoContext';
  P^.MemoData.Length := L;
  setLength(P^.MemoData.Buffer, 256);
  FillChar(P^.MemoData.Buffer[0], 256, 0);
  Move(AId[1], P^.MemoData.Buffer[0], L);

  P^.ParamCount  := AParamCount;
  P^.ListParams  := TCollection.Init(5, 1);
  P^.ParamTxtCntl:= Self;
  Restored       := False;
  //setLength(NativeParamList, 0);
  FillChar(NativeParamList, SizeOf(TNativeArray), 0);
end;

constructor TWSParamTxt.Load(var S: TStream);
var
  P : PWSParamTxtEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataParamTxt, SizeOf(TWSParamTxtEdDat));
  P := PWSParamTxtEdDat(DataParamTxt);
  setLength(P^.MemoData.Buffer, 256);
  FillChar(P^.MemoData.Buffer[0], 256, 0);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdParamTxt := S.ReadShortString;
  P^.hcName     := S.ReadShortString;
  S.Read(P^.MemoData.Length, SizeOf(Integer));
  if P^.MemoData.Length > Length(P^.MemoData.Buffer) then
  begin
    setLength(P^.MemoData.Buffer, P^.MemoData.Length+1);
    FillChar(P^.MemoData.Buffer[0], P^.MemoData.Length+1, 0);
  end;

  S.Read(P^.MemoData.Buffer[0], P^.MemoData.Length+1);
  S.Read(P^.ParamCount, SizeOf(Integer));
  P^.ListParams := PCollection(S.Get);
  P^.ParamTxtCntl := Self;
  Restored := True;
  //setLength(NativeParamList, 0);
  FillChar(NativeParamList, SizeOf(TNativeArray), 0);
  GetParamList;
  SetData(NativeParamList);
end;

destructor TWSParamTxt.Done;
var
  P : PWSParamTxtEdDat;
begin
  if DataParamTxt <> nil then
  begin
    P := PWSParamTxtEdDat(DataParamTxt);
    setLength(P^.MemoData.Buffer, 0);
    P^.ListParams.Done;
    Memory.DisposeBuffer(DataParamTxt);
  end;
  //setLength(NativeParamList, 0);
  inherited Done;
end;

function TWSParamTxt.GetPalette : PPalette;
const
  CParamTextMove: shortString = #12;
begin
  if ((State and sfDragging) = 0) then
    Result := @CStaticText
  else
    Result := @CParamTextMove;
end;

procedure TWSParamTxt.SetData(var Rec);
var
  Data  : TNativeArray absolute Rec;
  P : PWSParamTxtEdDat;
begin
  P := PWSParamTxtEdDat(DataParamTxt);
  PParamText(Self).ParamCount := P^.ListParams.Count;
  if P^.ParamCount <> P^.ListParams.Count then
    P^.ParamCount := P^.ListParams.Count;

  if PParamText(Self).ParamCount = 0 then
    Self.ParamList := nil
  else
    Self.ParamList := Pointer(@Data);
end;

procedure TWSParamTxt.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPoint;
begin
  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if Event.Buttons = mbLeftButton then
        PropParamTextEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_ParamText, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSParamTxtEdDat(DataParamTxt)^.IdParamTxt;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_ParamText;
         end;
    end;
  end;
end;

procedure TWSParamTxt.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSParamTxt.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSParamTxt.PropParamTextEditor;
var
  D : PWSCntlParamTextEditor;
  R : TRect;
begin
  R.Assign(0, 0, 52, 24);
  D := TWSCntlParamTextEditor.Init(R, 'TV ParamText Prop. Editor', DataParamTxt);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataParamTxt) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
    GetParamList;
    SetData(NativeParamList);
  end;
end;

procedure TWSParamTxt.OpenPopUp;
var
  Res : Word;
  P : PWSParamTxtEdDat;
begin
  P := PWSParamTxtEdDat(DataParamTxt);
  Res := OpenMenuPopUp(P^.IdParamTxt, Self);
  case Res of
    cmPropChild:
      begin
        PropParamTextEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(P^.IdParamTxt, Self);
      end;
  end;
end;

procedure TWSParamTxt.Store(var S : TStream);
var
  P : PWSParamTxtEdDat;
begin
  inherited Store(S);
  P := PWSParamTxtEdDat(DataParamTxt);

  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdParamTxt);
  S.WriteStr(P^.hcName);
  S.Write(P^.MemoData.Length, SizeOf(Integer));
  S.Write(P^.MemoData.Buffer[0], P^.MemoData.Length+1);
  S.Write(P^.ParamCount, SizeOf(Integer));
  S.Put(P^.ListParams);
end;

function TWSParamTxt.GetHCControl : PPairKey;
var
  P : PWSParamTxtEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSParamTxtEdDat(DataParamTxt);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSParamTxt.ControlCompile : PCntlCompileData;
var
  P       : PWSParamTxtEdDat;
  R       : TRect;
  SRect   : shortString;
  AText   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  A       : TArray<shortString>;
  sShort  : shortString;
  sShort1 : shortString;
  I, Len  : Integer;
  FormName: TWSFormName;
  TVRName : FNameStr;
  sCount  : shortString;
  WSParams: PWSDataParams;

  function ConvertAnsiCharParam : shortString;
  begin
    if Length(WSParams.DataChar) = 1 then
    begin
      Result := 'ansiChar(' + #39 + shortString(WSParams.DataChar[1]) + #39 + ');';
    end
    else begin
      Result := Copy(WSParams.DataChar, 2, Length(WSParams.DataChar)-1);
      Result := 'NativeInt(ansiChar(' + Result + '));';
    end;
  end;

  function ConvertPStringParam : shortString;
  begin
    Result := 'NativeInt(Objects.NewStr(' + #39 + WSParams.DataPString^ + #39 +'));';
  end;

  function ConvertNativeIntParam : shortString;
  begin
    if WSParams.DataType = wsdt_hex then
    begin
      Result := ClearHexdecimal(objects.QH(Int64(WSParams.DataDec)));
    end
    else begin
      DRIVERS.ValToshort(Result, WSParams.DataDec);
    end;
    Result := 'NativeInt(' + Result + ');';
  end;

begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  P := PWSParamTxtEdDat(DataParamTxt);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdParamTxt;
  Result^.CntlType := chd_ParamText;
  Result^.typeCast := P^.IdParamTxt + ' := PParamText(view);';

  Self.GetBounds(R);
  //Self.GetText(AText);
  AText := Self.GetUnformattedText;

  DRIVERS.ValToshort(sCount, Self.ParamCount);

  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdParamTxt + ' := TParamText.Init(R, ';
  A := BuildStringLine(Length(SCReate), 80, AText, Len);
  SCreate := SCreate + A[0];
  if Len = 1 then
    SCreate := SCreate + ', ' + sCount + ');';
  SInsert := '  Insert(' + P^.IdParamTxt + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));    //l1
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));  //l2

  if Len > 1 then
  begin
    for I:=1 to Len-1 do
    begin
      if I = Len-1 then
        Result^.CntlCode.Insert(TStringLIne.Init('  ' + A[I]+', ' + sCount + ');'))
      else
        Result^.CntlCode.Insert(TStringLIne.Init('  ' + A[I]));
    end;
  end;
  setLength(A, 0);

  A := BuildWinOptions(Self.Options, P^.IdParamTxt);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, P^.IdParamTxt);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdParamTxt);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdParamTxt+#39;
  SCreate:= '// ' + P^.IdParamTxt + ' := PParamText(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdParamTxt + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //Insert Control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  Result^.Instance :=  TParamText.Init(R, AText, Self.ParamCount);
  PParamText(Result^.Instance).Options := Self.Options;
  PParamText(Result^.Instance).GrowMode:= Self.GrowMode;
  PParamText(Result^.Instance).DragMode:= Self.DragMode;
  PParamText(Result^.Instance).HelpCtx := Self.HelpCtx;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.ListEvBCast:= nil;
  Result^.RezOLNode  := nil;

  if P^.ParamCount > 0 then
  begin
    Result^.RecCntl:= 'R' + P^.IdParamTxt + ' : TRec_' + P^.IdParamTxt + ';';

    Result^.RecordList := TCollection.Init(5, 2);
    Result^.WSParams   := TCollection.Init(5, 2);
    Result^.WSRecDat   := TCollection.Init(5, 2);

    sShort := '  PRec_' + P^.IdParamTxt + ' = ^TRec_' + P^.IdParamTxt + ';';
    Result^.RecordList.Insert(TStringLine.Init(sShort));
    sShort := '  TRec_' + P^.IdParamTxt + ' = packed record';
    Result^.RecordList.Insert(TStringLine.Init(sShort));

    for I:=0 to P^.ListParams.Count-1 do
    begin
      WSParams := P^.ListParams.At(I);
      sShort1:= '  Data.R' + P^.IdParamTxt + '.' + WSParams.ParamName + ' := ';
      case WSParams.DataType of
        wsdt_ansichar:
          begin
            sShort := '    ' + WSParams.ParamName + ' : NativeInt; ' +
                      '// ansichar parameter type';
            sShort1:= sShort1 + ConvertAnsiCharParam;
          end;
        wsdt_pstring:
          begin
            sShort := '    ' + WSParams.ParamName + ' : NativeInt; ' +
                      '// objects.PString parameter type';
            sShort1:= sShort1 + ConvertPStringParam;

          end;
        else begin
            sShort := '    ' + WSParams.ParamName + ' : NativeInt;';
            sShort1:= sShort1 + ConvertNativeIntParam;
        end;
      end;
      Result^.RecordList.Insert(TStringLine.Init(sShort));
      Result^.WSParams.Insert(TWSDataParams.Init(WSParams));
      Result^.WSRecDat.Insert(TStringLine.Init(sShort1));
    end;
    sShort := '  end;';
    Result^.RecordList.Insert(TStringLine.Init(sShort));
    //Result^.RecordList.Insert(TStringLine.Init(''));
  end;
end;

procedure TWSParamTxt.GetParamList;
var
  P   : PWSParamTxtEdDat;
  P2  : PWSDataParams;
  I   : Integer;
  S   : shortString;
  iVal: Integer;
  Res : Boolean;
  C   : ansiChar;
begin
  P := PWSParamTxtEdDat(DataParamTxt);
  //setLength(NativeParamList, P.ListParams.Count);
  FillChar(NativeParamList, SizeOf(TNativeArray), 0);
  for I:=0 to P.ListParams.Count-1 do
  begin
    P2 := P.ListParams.At(I);
    case P2.DataType of
      wsdt_ansichar:
        begin
          Res := Length(P2.DataChar) = 1;
          if not Res then
          begin
            S := Copy(P2.DataChar, 2, Length(P2.DataChar)-1);
            DRIVERS.shortToVal(S, iVal);
            C := ansichar(iVal);
          end
          else
            C := ansichar(P2.DataChar[1]);
          NativeParamList[I] := NativeInt(Byte(C));
        end;
      wsdt_pstring:
        begin
          NativeParamList[I] := NativeInt(P2.DataPString);
        end;
      wsdt_dec:
        begin
          NativeParamList[I] := NativeInt(P2.DataDec);
        end;
      wsdt_hex:
        begin
          NativeParamList[I] := NativeInt(P2.DataDec);
        end;
    end;
  end;
end;

{ TWSHistory }
constructor TWSHistory.Init(var Bounds: TRect; AId : TIdControl; AIndx : Integer);
var
  P : PWSHistoryEdDat;
begin
  inherited Init(Bounds, nil, 1024);

  Memory.NewBuffer(DataHistory, SizeOf(TWSHistoryEdDat));
  P := PWSHistoryEdDat(DataHistory);

  P^.Indx            := AIndx;
  P^.IdHistory       := AId;
  P^.hcName          := 'hcNoContext';
  P^.LinkInputId     := '';
  P^.LinkType        := chd_InputLine;
  P^.HistoryCntl     := Self;
  Restored           := False;
end;

constructor TWSHistory.Load(var S: TStream);
var
  P : PWSHistoryEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataHistory, SizeOf(TWSHistoryEdDat));
  P := PWSHistoryEdDat(DataHistory);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdHistory   := S.ReadShortString;
  P^.hcName      := S.ReadShortString;
  P^.LinkInputId := S.ReadShortString;
  S.Read(P^.LinkType, SizeOf(Byte));
  P^.HistoryCntl     := Self;
  Restored := True;
end;

destructor TWSHistory.Done;
begin
  if DataHistory <> nil then
    Memory.DisposeBuffer(DataHistory);
  inherited Done;
end;

function TWSHistory.GetPalette : PPalette;
const
  CHistoryMove: shortString = #17#18;
  //CHistory: shortString = #22#23;
begin
  if ((State and sfDragging) = 0) then
    Result := @CHistory
  else
    Result := @CHistoryMove;
end;

procedure TWSHistory.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPoint;
begin
  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if (Event.Buttons = mbLeftButton) and (EVent.MouseKey = MW_NORMAL) then
        PropHistoryEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if EVent.MouseKey = MW_CONTROL then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_History, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin
             if (Self.Link <> nil) and (Self.Link = Event.InfoPtr) then
             begin
               message(Self.Link, evBroadCast, cmGetCntrlName,
                       @PWSHistoryEdDat(DataHistory)^.LinkInputId);
             end;
           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSHistoryEdDat(DataHistory)^.IdHistory;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_History;
         end;
    end;
  end;
end;

procedure TWSHistory.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSHistory.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSHistory.PropHistoryEditor;
var
  D : PWSCntlHistoryEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 22);
  D := TWSCntlHistoryEditor.Init(R, 'TV History Prop. Editor', DataHistory);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataHistory) = cmOk then
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
end;

procedure TWSHistory.OpenPopUp;
var
  Res : Word;
  P   : PWSHistoryEdDat;
begin
  P := PWSHistoryEdDat(DataHistory);
  Res := OpenMenuPopUp(P^.IdHistory, Self);
  case Res of
    cmPropChild:
      begin
        PropHistoryEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(P^.IdHistory, Self);
      end;
  end;
end;

procedure TWSHistory.Store(var S : TStream);
var
  P : PWSHistoryEdDat;
begin
  inherited Store(S);
  P := PWSHistoryEdDat(DataHistory);

  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdHistory);
  S.WriteStr(P^.hcName);
  S.WriteStr(P^.LinkInputId);
  S.Write(P^.LinkType, SizeOf(Byte));
  Restored := True;
end;

function TWSHistory.GetHCControl : PPairKey;
var
  P : PWSHistoryEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSHistoryEdDat(DataHistory);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSHistory.ControlCompile : PCntlCompileData;
var
  P       : PWSHistoryEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : shortString;
  S       : shortString;
  sId     : shortString;
  sRec    : shortString;
  FormName: TWSFormName;
  TVRName : FNameStr;
  I, Count: Integer;
  J, Len  : Integer;
  A       : TArray<shortString>;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  P := PWSHistoryEdDat(DataHistory);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdHistory;
  Result^.CntlType := chd_History;
  Result^.typeCast := P^.IdHistory + ' := PHistory(view);';

  Self.GetBounds(R);
  DRIVERS.ValToshort(sId, HistoryId);
  if Self.AddRecToHistory then
    sShort := 'True'
  else
    sShort := 'False';

  sRec := 'Rec' + P^.IdHistory;
  sShort := sRec + ' = ' + sShort + ';';


  Result^.addConst := '  Id' + P^.IdHistory + ' = ' + sId + ';';
  Result^.addConst := Result^.addConst + #13#10;
  Result^.addConst := Result^.addConst + '  ' + sShort;

  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdHistory + ' := THistory.Init(R, nil, ' +
                                                     'Id' + P^.IdHistory + ');';
  SInsert := '  Insert(' + P^.IdHistory + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));    //l1
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));  //l2

  A := BuildWinOptions(Self.Options, P^.IdHistory);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);

  sShort:= BuildWinGrow(Self.GrowMode, P^.IdHistory);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdHistory);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort := '  ' + P^.IdHistory + '.AddRecToHistory := ' + sRec + ';';
  Result^.CntlCode.Insert(TStringLine.Init(sShort));


  sShort := #39+FormName + '.' + P^.IdHistory+#39;
  SCreate:= '// ' + P^.IdHistory + ' := PHistory(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdHistory + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  Count := Histlist.HistoryCount(HistoryId);
  for I:=0 to Count-1 do
  begin
    S := HISTLIST.HistoryStr(HistoryId, I);
    sShort := '  ' + P^.IdHistory + '.RecordHistory(' ;
    A := BuildStringLine(Length(SCReate), 80, S, Len);
    sShort := sShort + A[0];
    if Len = 1 then
      sShort := sShort + ');';
    Result^.CntlCode.Insert(TStringLIne.Init(sShort));
    if Len > 1 then
    begin
      for J:=1 to Len-1 do
      begin
        sShort := '  ' + A[I];
        if J = Len-1 then
          sShort := sShort + ');';
        Result^.CntlCode.Insert(TStringLIne.Init());
      end;
    end;
  end;

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  Result^.Instance := THistory.Init(R, nil, Self.HistoryId);
  PHistory(Result^.Instance).Options := Self.Options;
  PHistory(Result^.Instance).GrowMode:= Self.GrowMode;
  PHistory(Result^.Instance).DragMode:= Self.DragMode;
  PHistory(Result^.Instance).HelpCtx := Self.HelpCtx;
  PHistory(Result^.Instance).AddRecToHistory := Self.AddRecToHistory;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  Result^.IdLink   := P^.LinkInputId;
  Result^.LinkType := P^.LinkType;

  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmRecordHistory'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmSelectedHistory'));
  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.WngCMD     := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.WSRecDat   := nil;
  Result^.RezOLNode  := nil;

  CompileHistList := True;
end;


{ TWSBarGauge }
constructor TWSBarGauge.Init(var Bounds: TRect; AId : TIdControl; AIndx : Integer);
var
  P : PWSBarGaugeEdDat;
begin
  inherited Init(Bounds, 100, True, False);

  Memory.NewBuffer(DataBGauge, SizeOf(TWSBarGaugeEdDat));
  P := PWSBarGaugeEdDat(DataBGauge);

  P^.Indx            := AIndx;
  P^.IdBGauge        := AId;
  P^.hcName          := 'hcNoContext';
  P^.BGaugeCntl      := Self;
  Restored           := False;

  SElf.AddProgress(25);
end;

constructor TWSBarGauge.Load(var S: TStream);
var
  P : PWSBarGaugeEdDat;
begin
  inherited Load(S);

  Memory.NewBuffer(DataBGauge, SizeOf(TWSBarGaugeEdDat));
  P := PWSBarGaugeEdDat(DataBGauge);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdBGauge   := S.ReadShortString;
  P^.hcName      := S.ReadShortString;
  P^.BGaugeCntl  := Self;
  Restored := True;
end;

destructor TWSBarGauge.Done;
begin
  if DataBGauge <> nil then
    Memory.DisposeBuffer(DataBGauge);
  inherited Done;
end;

function TWSBarGauge.GetPalette : PPalette;
const
  CBGaugeMove: shortString = #17#18#17;
begin
  if ((State and sfDragging) = 0) then
    Result := inherited GetPalette
  else
    Result := @CBGaugeMove;
end;

procedure TWSBarGauge.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPOint;
begin
  if (State and sfCursorVis) <> 0 then
    SetState(sfCursorVis, False);

  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if (Event.Buttons = mbLeftButton) and (EVent.MouseKey = MW_NORMAL) then
        PropBarGaugeEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if (EVent.MouseKey = MW_CONTROL) and (Self.CanSlide) then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_BarGauge, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSBarGaugeEdDat(DataBGauge)^.IdBGauge;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_BarGauge;
         end;
    end;
  end;
end;

procedure TWSBarGauge.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSBarGauge.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSBarGauge.PropBarGaugeEditor;
var
  D : PWSCntlBarGaugeEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 12);
  D := TWSCntlBarGaugeEditor.Init(R, 'TV BarGauge Prop. Editor', DataBGauge);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataBGauge) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSBarGauge.OpenPopUp;
var
  Res : Word;
  P   : PWSBarGaugeEdDat;
begin
  P := PWSBarGaugeEdDat(DataBGauge);
  Res := OpenMenuPopUp(P^.IdBGauge, Self);
  case Res of
    cmPropChild:
      begin
        PropBarGaugeEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(P^.IdBGauge, Self);
      end;
  end;
end;

procedure TWSBarGauge.Store(var S : TStream);
var
  P : PWSBarGaugeEdDat;
begin
  inherited Store(S);
  P := PWSBarGaugeEdDat(DataBGauge);
  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdBGauge);
  S.WriteStr(P^.hcName);
end;

function TWSBarGauge.GetHCControl : PPairKey;
var
  P : PWSBarGaugeEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSBarGaugeEdDat(DataBGauge);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSBarGauge.ControlCompile : PCntlCompileData;
var
  P       : PWSBarGaugeEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : shortString;
  sCurr   : shortString;
  sMaxVal : shortString;
  sPercent: shortString;
  sSlide  : shortString;
  sConst1 : shortString;
  sConst2 : shortString;
  sConst3 : shortString;
  FormName: TWSFormName;
  TVRName : FNameStr;
  A       : TArray<shortString>;
  I       : Integer;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  P := PWSBarGaugeEdDat(DataBGauge);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdBGauge;
  Result^.CntlType := chd_BarGauge;
  Result^.typeCast := P^.IdBGauge + ' := PProgressBar(view);';

  Self.GetBounds(R);
  DRIVERS.ValToshort(sMaxVal, Self.MaxValue);
  DRIVERS.ValToshort(sCurr, Self.CurValue);
  if ShowPercent then
    sPercent := 'True'
  else
    sPercent := 'False';

  if CanSlide then
    sSlide := 'True'
  else
    sSlide := 'False';

  sConst1 := P^.IdBGauge + 'MaxVal';
  sConst2 := P^.IdBGauge + 'ShowPerc';
  sConst3 := P^.IdBGauge + 'CanSlide';

  //TProgressBar.Init(R, sMaxVal, sPorcent, sSlide);

  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdBGauge + ' := TProgressBar.Init(R, ' + sConst1 + ', ' +
                                                    sConst2 + ', ' + sConst3 +');';
  SInsert := '  Insert(' + P^.IdBGauge + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));    //l1
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));  //l2

  A := BuildWinOptions(Self.Options, P^.IdBGauge);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);

  sShort:= BuildWinGrow(Self.GrowMode, P^.IdBGauge);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdBGauge);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdBGauge+#39;
  SCreate:= '// ' + P^.IdBGauge + ' := PProgressBar(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdBGauge + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  Result^.Instance :=  TProgressBar.Init(R, MaxValue, ShowPercent, CanSlide);
  PProgressBar(Result^.Instance).CurValue:= Self.CurValue;
  PProgressBar(Result^.Instance).Options := Self.Options;
  PProgressBar(Result^.Instance).GrowMode:= Self.GrowMode;
  PProgressBar(Result^.Instance).DragMode:= Self.DragMode;
  PProgressBar(Result^.Instance).HelpCtx := Self.HelpCtx;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;
  Result^.RecCntl:= 'R' + P^.IdBGauge + ' : Gauges.TRecGauge;';

  Result^.WSRecDat := TCollection.Init(1, 1);
  sShort := '  Data.' + 'R' + P^.IdBGauge + '.MaxVal := ' + sMaxVal +';';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));
  sShort := '  Data.' + 'R' + P^.IdBGauge + '.CurVal := ' + sCurr +';';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));

  sShort := '  ' + sConst1 + '   : int64   = ' + sMaxVal + ';' + #13#10;
  sShort := sShort + '  ' + sConst2 + ' : Boolean = ' + sPercent + ';' + #13#10;
  sShort := sShort + '  ' + sConst3 + ' : Boolean = ' + sSlide + ';' + #13#10;
  Result^.addConst   := sShort;

  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmGaugeChanged'));

  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  //Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.WngCMD     := '';
  //Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  //Result^.WSRecDat   := nil;
  Result^.RezOLNode  := nil;
end;

{ TWSRadioButtons }
constructor TWSRadioButtons.Init(var Bounds: TRect;
                                  AId : TIdControl; AIndx : Integer);
var
  P : PWSRadioBttEdDat;
begin
  inherited Init(Bounds, nil);
  Memory.NewBuffer(DataRadioB, SizeOf(TWSRadioBttEdDat));
  P := PWSRadioBttEdDat(DataRadioB);

  P^.Indx            := AIndx;
  P^.IdRadioButt     := AId;
  P^.hcName          := 'hcNoContext';
  P^.RadioButtCntl   := Self;

  //Strings.Insert(Strings. objects.NewStr(AId));
  Inc(Strings.Delta);
  Strings.SetLimit(5);
  Strings.Insert(objects.NewStr(AId));

  Restored := False;
end;

constructor TWSRadioButtons.Load(var S: TStream);
var
  P : PWSRadioBttEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataRadioB, SizeOf(TWSRadioBttEdDat));
  P := PWSRadioBttEdDat(DataRadioB);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdRadioButt   := S.ReadShortString;
  P^.hcName        := S.ReadShortString;
  P^.RadioButtCntl := Self;
  Restored         := True;
end;

destructor TWSRadioButtons.Done;
begin
  if DataRadioB <> nil then
    Memory.DisposeBuffer(DataRadioB);
  inherited Done;
end;

function TWSRadioButtons.GetPalette : PPalette; //CCluster: shortString = #16#17#18#18#31;
const
  CClusterMov: shortString = #11#12#13#13#26;
begin
  if ((State and sfDragging) = 0) then
  begin
    Result := inherited GetPalette;
  end
  else
    Result := @CClusterMov;
end;

procedure TWSRadioButtons.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPOint;
begin
  if (State and sfCursorVis) <> 0 then
    SetState(sfCursorVis, False);

  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if (Event.Buttons = mbLeftButton) and (EVent.MouseKey = MW_NORMAL) then
        PropRadioButtonsEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if (EVent.MouseKey = MW_CONTROL) then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_RadioButtons, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSRadioBttEdDat(DataRadioB)^.IdRadioButt;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_RadioButtons;
         end;
    end;
  end;
end;

procedure TWSRadioButtons.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSRadioButtons.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSRadioButtons.PropRadioButtonsEditor;
var
  D : PWSCntlRadioButtonsEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 15);
  D := TWSCntlRadioButtonsEditor.Init(R, 'TV RadioButton Prop. Editor', DataRadioB);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataRadioB) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSRadioButtons.OpenPopUp;
var
  Res : Word;
  P : PWSRadioBttEdDat;
begin
  P := PWSRadioBttEdDat(DataRadioB);
  Res := OpenMenuPopUp(P^.IdRadioButt, Self);
  case Res of
    cmPropChild:
      begin
        PropRadioButtonsEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(P^.IdRadioButt, Self);
      end;
  end;
end;

procedure TWSRadioButtons.Store(var S : TStream);
var
  P : PWSRadioBttEdDat;
begin
  inherited Store(S);
  P := PWSRadioBttEdDat(DataRadioB);
  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdRadioButt);
  S.WriteStr(P^.hcName);
end;

function TWSRadioButtons.GetHCControl : PPairKey;
var
  P : PWSRadioBttEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSRadioBttEdDat(DataRadioB);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSRadioButtons.ControlCompile : PCntlCompileData;
var
  P       : PWSRadioBttEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : shortString;
  sVal    : shortString;
  FormName: TWSFormName;
  TVRName : FNameStr;
  A       : TArray<shortString>;
  I       : Integer;
  AStrings: PSItem;
  ANext   : PSItem;
  PS      : PString;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  P := PWSRadioBttEdDat(DataRadioB);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdRadioButt;
  Result^.CntlType := chd_RadioButtons;
  Self.GetBounds(R);
  Result^.typeCast := P^.IdRadioButt + ' := PRadioButtons(view);';

  DRIVERS.ValToshort(sVal, Self.Value);

  SCreate := '  ' + P^.IdRadioButt + ' := TRadioButtons.Init(R, ';
  A := BuildStringClusterNewSItem(SCreate, Self.Strings);
  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SInsert := '  Insert(' + P^.IdRadioButt + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));
  //code init TRadioButtons
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);


  A := BuildWinOptions(Self.Options, P^.IdRadioButt);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);

  sShort:= BuildWinGrow(Self.GrowMode, P^.IdRadioButt);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdRadioButt);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdRadioButt+#39;
  SCreate:= '// ' + P^.IdRadioButt + ' := PRadioButtons(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdRadioButt + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  ANext := nil;
  AStrings := nil;
  for I:=Self.Strings.Count-1 downto 0 do
  begin
    PS := Self.Strings.At(I);
    AStrings := NewSItem(PS^, ANext);
    ANext := AStrings;
  end;

  Result^.Instance :=  TRadioButtons.Init(R, AStrings);
  PRadioButtons(Result^.Instance).Value   := Self.Value;
  PRadioButtons(Result^.Instance).Options := Self.Options;
  PRadioButtons(Result^.Instance).GrowMode:= Self.GrowMode;
  PRadioButtons(Result^.Instance).DragMode:= Self.DragMode;
  PRadioButtons(Result^.Instance).HelpCtx := Self.HelpCtx;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  Result^.RecCntl:= 'R' + P^.IdRadioButt + ' : Longint;';
  Result^.RecVal := sVal;
  Result^.WSRecDat := TCollection.Init(1, 1);
  sShort := '  Data.' + 'R' + P^.IdRadioButt + ' := ' + sVal +';';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));

  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReceivedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleasedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmClick'));

  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  //Result^.RecCntl    := '';
  //Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  //Result^.WSRecDat   := nil;
  Result^.RezOLNode  := nil;
end;

{ TWSCheckBoxes }
constructor TWSCheckBoxes.Init(var Bounds: TRect;
                               AId : TIdControl; AIndx : Integer);
var
 P : PWSChkBoxEdDat;
begin
  inherited Init(Bounds, nil);
  Memory.NewBuffer(DataChkBox, SizeOf(TWSChkBoxEdDat));
  P := PWSChkBoxEdDat(DataChkBox);

  P^.Indx       := AIndx;
  P^.IdChkBox   := AId;
  P^.hcName     := 'hcNoContext';
  P^.ChkBoxCntl := Self;

  Inc(Strings.Delta);
  Strings.SetLimit(5);
  Strings.Insert(objects.NewStr(AId));

  Restored := False;
end;

constructor TWSCheckBoxes.Load(var S: TStream);
var
  P : PWSChkBoxEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataChkBox, SizeOf(TWSChkBoxEdDat));
  P := PWSChkBoxEdDat(DataChkBox);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdChkBox   := S.ReadShortString;
  P^.hcName     := S.ReadShortString;
  P^.ChkBoxCntl := Self;
  Restored      := True;
end;

destructor TWSCheckBoxes.Done;
begin
  if DataChkBox <> nil then
    Memory.DisposeBuffer(DataChkBox);
  inherited Done;
end;

function TWSCheckBoxes.GetPalette : PPalette;
const
  CClusterMov: shortString = #11#12#13#13#26;
begin
  if ((State and sfDragging) = 0) then
  begin
    Result := inherited GetPalette;
  end
  else
    Result := @CClusterMov;
end;

procedure TWSCheckBoxes.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPOint;
begin
  if (State and sfCursorVis) <> 0 then
    SetState(sfCursorVis, False);

  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if (Event.Buttons = mbLeftButton) and (EVent.MouseKey = MW_NORMAL) then
        PropCheckBoxEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if (EVent.MouseKey = MW_CONTROL) then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_CheckBoxes, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSChkBoxEdDat(DataChkBox)^.IdChkBox;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_CheckBoxes;
         end;
    end;
  end;
end;

procedure TWSCheckBoxes.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSCheckBoxes.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSCheckBoxes.PropCheckBoxEditor;
var
  D : PWSCntlCheckBoxEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 15);
  D := TWSCntlCheckBoxEditor.Init(R, 'TV CheckBoxes Prop. Editor', DataChkBox);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataChkBox) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSCheckBoxes.OpenPopUp;
var
  Res : Word;
  P : PWSChkBoxEdDat;
begin
  P := PWSChkBoxEdDat(DataChkBox);
  Res := OpenMenuPopUp(P^.IdChkBox, Self);
  case Res of
    cmPropChild:
      begin
        PropCheckBoxEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(P^.IdChkBox, Self);
      end;
  end;
end;

procedure TWSCheckBoxes.Store(var S : TStream);
var
  P : PWSChkBoxEdDat;
begin
  inherited Store(S);
  P := PWSChkBoxEdDat(DataChkBox);
  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdChkBox);
  S.WriteStr(P^.hcName);
end;

function TWSCheckBoxes.GetHCControl : PPairKey;
var
  P : PWSChkBoxEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSChkBoxEdDat(DataChkBox);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSCheckBoxes.ControlCompile : PCntlCompileData;
var
  P       : PWSChkBoxEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : shortString;
  sVal    : shortString;
  FormName: TWSFormName;
  TVRName : FNameStr;
  A       : TArray<shortString>;
  I       : Integer;
  AStrings: PSItem;
  ANext   : PSItem;
  PS      : PString;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  P := PWSChkBoxEdDat(DataChkBox);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdChkBox;
  Result^.CntlType := chd_CheckBoxes;
  Result^.typeCast := P^.IdChkBox + ' := PCheckBoxes(view);';

  Self.GetBounds(R);

  DRIVERS.ValToshort(sVal, Self.Value);


  SCreate := '  ' + P^.IdChkBox + ' := TCheckBoxes.Init(R, ';
  A := BuildStringClusterNewSItem(SCreate, Self.Strings);
  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SInsert := '  Insert(' + P^.IdChkBox + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));
  //code init TCheckBoxes
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);

  A := BuildWinOptions(Self.Options, P^.IdChkBox);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);

  sShort:= BuildWinGrow(Self.GrowMode, P^.IdChkBox);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdChkBox);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdChkBox+#39;
  SCreate:= '// ' + P^.IdChkBox + ' := PCheckBoxes(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdChkBox + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  ANext := nil;
  AStrings := nil;
  for I:=Self.Strings.Count-1 downto 0 do
  begin
    PS := Self.Strings.At(I);
    AStrings := NewSItem(PS^, ANext);
    ANext := AStrings;
  end;

  Result^.Instance :=  TCheckBoxes.Init(R, AStrings);
  PCheckBoxes(Result^.Instance).Value   := Self.Value;
  PCheckBoxes(Result^.Instance).Options := Self.Options;
  PCheckBoxes(Result^.Instance).GrowMode:= Self.GrowMode;
  PCheckBoxes(Result^.Instance).DragMode:= Self.DragMode;
  PCheckBoxes(Result^.Instance).HelpCtx := Self.HelpCtx;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  Result^.RecCntl:= 'R' + P^.IdChkBox + ' : Longint;';
  Result^.RecVal := sVal;
  Result^.WSRecDat := TCollection.Init(1, 1);
  sShort := '  Data.' + 'R' + P^.IdChkBox + ' := ' + sVal +';';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));

  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReceivedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleasedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmClick'));

  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  //Result^.RecCntl    := '';
  //Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  //Result^.WSRecDat   := nil;
  Result^.RezOLNode  := nil;
end;

{ TWSMultiCheck }
constructor TWSMultiCheck.Init(var Bounds: TRect;
                     AId : TIdControl; AIndx : Integer);
var
 P : PWSMultiChkEdDat;
begin
  inherited Init(Bounds, nil, 2, cfOneBit, ' X');
  Memory.NewBuffer(DataMultiChk, SizeOf(TWSMultiChkEdDat));
  P := PWSMultiChkEdDat(DataMultiChk);

  P^.Indx        := AIndx;
  P^.IdMultiChk  := AId;
  P^.hcName      := 'hcNoContext';
  P^.MultiChkCntl:= Self;

  Inc(Strings.Delta);
  Strings.SetLimit(5);
  Strings.Insert(objects.NewStr(AId));

  Restored := False;
end;

constructor TWSMultiCheck.Load(var S: TStream);
var
  P : PWSMultiChkEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataMultiChk, SizeOf(TWSMultiChkEdDat));
  P := PWSMultiChkEdDat(DataMultiChk);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdMultiChk  := S.ReadShortString;
  P^.hcName      := S.ReadShortString;
  P^.MultiChkCntl:= Self;
  Restored       := True;
end;

destructor TWSMultiCheck.Done;
begin
  if DataMultiChk <> nil then
    Memory.DisposeBuffer(DataMultiChk);
  inherited Done;
end;

function TWSMultiCheck.GetPalette : PPalette;
const
  CClusterMov: shortString = #11#12#13#13#26;
begin
  if ((State and sfDragging) = 0) then
  begin
    Result := inherited GetPalette;
  end
  else
    Result := @CClusterMov;
end;

procedure TWSMultiCheck.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPOint;
begin
  if (State and sfCursorVis) <> 0 then
    SetState(sfCursorVis, False);

  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if (Event.Buttons = mbLeftButton) and (EVent.MouseKey = MW_NORMAL) then
        PropMultiCheckEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if (EVent.MouseKey = MW_CONTROL) then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_MultiCheckBoxes, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSMultiChkEdDat(DataMultiChk)^.IdMultiChk;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_MultiCheckBoxes;
         end;
    end;
  end;
end;

procedure TWSMultiCheck.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSMultiCheck.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSMultiCheck.PropMultiCheckEditor;
var
  D : PWSCntlMultiCheckEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 20);
  D := TWSCntlMultiCheckEditor.Init(R, 'TV MultiChkBox Prop. Editor', DataMultiChk);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataMultiChk) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSMultiCheck.OpenPopUp;
var
  Res : Word;
  P : PWSMultiChkEdDat;
begin
  P := PWSMultiChkEdDat(DataMultiChk);
  Res := OpenMenuPopUp(P^.IdMultiChk, Self);
  case Res of
    cmPropChild:
      begin
        PropMultiCheckEditor;
      end;
    cmDelChild:
      begin
        DeleteControl(P^.IdMultiChk, Self);
      end;
  end;
end;

procedure TWSMultiCheck.Store(var S : TStream);
var
  P : PWSMultiChkEdDat;
begin
  inherited Store(S);
  P := PWSMultiChkEdDat(DataMultiChk);
  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdMultiChk);
  S.WriteStr(P^.hcName);
end;

function TWSMultiCheck.GetHCControl : PPairKey;
var
  P : PWSMultiChkEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSMultiChkEdDat(DataMultiChk);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSMultiCheck.ControlCompile : PCntlCompileData;
var
  P       : PWSMultiChkEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : shortString;
  sVal    : shortString;
  sConst1 : shortString;
  sConst2 : shortString;
  sConst3 : shortString;
  sBlank  : shortString;
  sRange  : shortString;
  sFlags  : shortString;
  sGlyph  : shortString;
  sTypeGly: shortString;
  FormName: TWSFormName;
  TVRName : FNameStr;
  A       : TArray<shortString>;
  I       : Integer;
  AStrings: PSItem;
  ANext   : PSItem;
  PS      : PString;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  P := PWSMultiChkEdDat(DataMultiChk);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdMultiChk;
  Result^.CntlType := chd_MultiCheckBoxes;
  Result^.typeCast := P^.IdMultiChk + ' := PMultiCheckBoxes(view);';

  Self.GetBounds(R);

  DRIVERS.ValToshort(sVal, Self.Value);

  sConst1 := P^.IdMultiChk + 'Range';
  sConst2 := P^.IdMultiChk + 'Flags';
  sConst3 := P^.IdMultiChk + 'StateGlyphs';

  DRIVERS.ValToshort(sRange, Self.SelRange);
  sFlags   := 'cfOneBit';
  sTypeGly := '2';
  sGlyph   := Self.States^;
  if Self.SelRange = 4 then
  begin
    sFlags := 'cfTwoBits';
    sTypeGly := '4';
  end
  else if Self.SelRange = 8  then
  begin
    sFlags := 'cfFourBits';
    sTypeGly := '16';
  end;

  sTypeGly := 'String[' + sTypeGly + '] = ' + #39 + sGlyph + #39 + ';';

  SCreate := '  ' + P^.IdMultiChk + ' := TMultiCheckBoxes.Init(R, ';
  A := BuildStringClusterNewSItem(SCreate, Self.Strings);
  //Rectangle declaration
  SRect   := '  ' + BuildStringRect(R);
  SInsert := '  Insert(' + P^.IdMultiChk + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));
  //code init TCheckBoxes
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    if I = Length(A)-1 then
    begin
      sShort := Copy(sShort, 1, Length(sShort)-2);
      sShort := sShort + ', ';
    end;
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  sBlank := '';
  for I:=1 to Length(SCreate) do
    sBlank := sBlank + ' ';
  sShort := sBlank + sConst1 + ', ';
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort := sBlank + sConst2 + ', ';
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort := sBlank + sConst3 + ');';
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  setLength(A, 0);


  A := BuildWinOptions(Self.Options, P^.IdMultiChk);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);

  sShort:= BuildWinGrow(Self.GrowMode, P^.IdMultiChk);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdMultiChk);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdMultiChk+#39;
  SCreate:= '// ' + P^.IdMultiChk + ' := PMultiCheckBoxes(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdMultiChk + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  ANext := nil;
  AStrings := nil;
  for I:=Self.Strings.Count-1 downto 0 do
  begin
    PS := Self.Strings.At(I);
    AStrings := NewSItem(PS^, ANext);
    ANext := AStrings;
  end;

  Result^.Instance :=  TMultiCheckBoxes.Init(R, AStrings,
                                             SelRange, Flags, States^);
  PMultiCheckBoxes(Result^.Instance).Value   := Self.Value;
  PMultiCheckBoxes(Result^.Instance).Options := Self.Options;
  PMultiCheckBoxes(Result^.Instance).GrowMode:= Self.GrowMode;
  PMultiCheckBoxes(Result^.Instance).DragMode:= Self.DragMode;
  PMultiCheckBoxes(Result^.Instance).HelpCtx := Self.HelpCtx;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  Result^.RecCntl:= 'R' + P^.IdMultiChk + ' : Longint;';
  Result^.RecVal := sVal;
  Result^.WSRecDat := TCollection.Init(1, 1);
  sShort := '  Data.' + 'R' + P^.IdMultiChk + ' := ' + sVal +';';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));

  sShort := '  ' + sConst1 + ' : Byte   = ' + sRange + ';' + #13#10;
  sShort := sShort + '  ' + sConst2 + ' : Word = ' + sFlags + ';' + #13#10;
  sShort := sShort + '  ' + sConst3 + ' : ' + sTypeGly + #13#10;
  Result^.addConst   := sShort;

  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReceivedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleasedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmClick'));

  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  //Result^.RecCntl    := '';
  //Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  //Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  //Result^.WSRecDat   := nil;
  Result^.RezOLNode  := nil;
end;

{ TWSMemo }

constructor TWSMemo.Init(var Bounds: TRect; AText: shortString;
                         AId : TIdControl; AIndx : Integer);
var
  P : PWSMemoEdDat;
  L : Integer;
begin
  inherited Init(Bounds, nil, nil, nil, 256);

  Memory.NewBuffer(DataMemo, SizeOf(TWSMemoEdDat));
  P := PWSMemoEdDat(DataMemo);

  L := Length(AId);
  P^.MemoData.Length := L;
  setLength(P^.MemoData.Buffer, L+1);
  FillChar(P^.MemoData.Buffer[0], L+1, 0);
  Move(AId[1], P^.MemoData.Buffer[0], L);

  Self.SetData(P^.MemoData);

  P^.Indx          := AIndx;
  P^.IdMemo        := AId;
  P^.hcName        := 'hcNoContext';
  P^.SCrollBars    := 0;

  P^.MemoCntl := Self;
  Restored    := False;
end;


constructor TWSMemo.Load(var S: TStream);
var
  P : PWSMemoEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataMemo, SizeOf(TWSMemoEdDat));

  P := PWSMemoEdDat(DataMemo);
  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdMemo := S.ReadShortString;
  P^.hcName := S.ReadShortString;
  S.Read(P^.SCrollBars, SizeOf(Integer));
  S.Read(P^.MemoData.Length, SizeOf(Integer));
  setLength(P^.MemoData.Buffer, P^.MemoData.Length+1);
  S.Read(P^.MemoData.Buffer[0], P^.MemoData.Length+1);

  P^.MemoCntl := Self;
  Restored    := True;
end;

destructor TWSMemo.Done;
begin
  if DataMemo <> nil then
  begin
    setLength(PWSMemoEdDat(DataMemo).MemoData.Buffer, 0);
    Memory.DisposeBuffer(DataMemo);
  end;
  inherited Done;
end;

function TWSMemo.GetPalette : PPalette;
const
  //CMemo      : shortString = #26#27;
  CMemoMov: shortString = #21#22;
begin
  if ((State and sfDragging) = 0) then
  begin
    Result := inherited GetPalette;
  end
  else
    Result := @CMemoMov;
end;

procedure TWSMemo.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPOint;
begin
  if (State and sfCursorVis) <> 0 then
    SetState(sfCursorVis, False);


  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if (Event.Buttons = mbLeftButton) and (EVent.MouseKey = MW_NORMAL) then
        PropMemoEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      //if HScrollBar <> nil then
        //Dec(R.B.Y);
      //if VScrollBar <> nil then
        //Dec(R.B.X);


      case Event.Buttons of
        mbLeftButton:
          begin
            if (EVent.MouseKey = MW_CONTROL) then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              ShowHideScrollsBar(False);
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
              RePosScrollsBar;
              ShowHideScrollsBar(True);
            end
            else begin
              ShowHideScrollsBar(False);
              GetDimMinMaxToGrow(chd_Memo, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
              RePosScrollsBar;
              ShowHideScrollsBar(True);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSMemoEdDat(DataMemo)^.IdMemo;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_Memo;
         end;
       cmCommonChg:
         begin
           RePosScrollsBar;
           ClearEvent(Event);
         end;
    end;
  end;
end;

procedure TWSMemo.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSMemo.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSMemo.PropMemoEditor;
var
  D : PWSCntlMemoEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 19);
  D := TWSCntlMemoEditor.Init(R, 'TV Memo Prop. Editor', DataMemo);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataMemo) = cmOk then
  begin
    CheckScrollBar;
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSMemo.OpenPopUp;
var
  Res : Word;
  P : PWSMemoEdDat;
begin
  P := PWSMemoEdDat(DataMemo);
  Res := OpenMenuPopUp(P^.IdMemo, Self);
  case Res of
    cmPropChild:
      begin
        PropMemoEditor;
      end;
    cmDelChild:
      begin
        if DeleteControl(P^.IdMemo, Self) then
        begin
          P^.SCrollBars := 0;
          CheckScrollBar;
        end;
      end;
  end;
end;

procedure TWSMemo.Store(var S : TStream);
var
  P : PWSMemoEdDat;
begin
  inherited Store(S);
  P := PWSMemoEdDat(DataMemo);
  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdMemo);
  S.WriteStr(P^.hcName);
  S.Write(P^.SCrollBars, SizeOf(Integer));
  S.Write(P^.MemoData.Length, SizeOf(Integer));
  S.Write(P^.MemoData.Buffer[0], P^.MemoData.Length+1);
end;

function TWSMemo.GetHCControl : PPairKey;
var
  P : PWSMemoEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSMemoEdDat(DataMemo);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSMemo.ControlCompile : PCntlCompileData;
var
  P       : PWSMemoEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : shortString;
  sVal    : shortString;
  sVS     : shortString;
  sHS     : shortString;
  sConst  : shortString;
  FormName: TWSFormName;
  TVRName : FNameStr;
  A       : TArray<shortString>;
  I       : Integer;
  FormType: TFormType;
  VSGrow  : Byte;
  HSGrow  : Byte;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  FormType := TFormType(message(Self.Owner.Owner, evBroadCast, cmGetFormType, nil));
  TVRName[Length(TVRName)] := 'R';

  P := PWSMemoEdDat(DataMemo);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdMemo;
  Result^.CntlType := chd_Memo;
  Result^.typeCast := P^.IdMemo + ' := PMemo(view);';

  VSGrow  := gfNull;
  HSGrow  := gfNull;
  if ((P^.SCrollBars and CVScr) <> 0) then   //vertical scrollbar
  begin
    Result^.IdVS       := P^.IdMemo + 'VS';
    Result^.TypeCastVS := Result^.IdVS + ' := PScrollBar(view);';
    Self.VScrollBar.GetBounds(R);
    SRect   := '  ' + BuildStringRect(R);
    sCreate := '  ' + Result^.IdVS + ' := ' + 'TScrollBar.Init(R);';
    SInsert := '  Insert(' + Result^.IdVS + ');';
    Result^.CntlCode.Insert(TStringLIne.Init(''));
    Result^.CntlCode.Insert(TStringLIne.Init(SRect));
    Result^.CntlCode.Insert(TStringLIne.Init(sCreate));

    sShort := #39+FormName + '.' + Result^.IdVS+#39;
    SCreate:= '// ' + Result^.IdVS + ' := PScrollBar(RezFile.Get(' + sShort + '));';
    sShort := '// *** ' + Result^.IdVS + ' from resource file "' + TVRName +'" ***';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sCreate));

    sVS := Result^.IdVS;
    if FormType = ft_window then
    begin
      setLength(A, 4);
      for I:=0 to Length(A)-1 do
        A[I] := '';

      if (Self.GrowMode and gfGrowHiX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        A[2] := 'gfGrowHiX';
        VSGrow := gfGrowLoX or gfGrowHiX;
      end
      else if (Self.GrowMode and gfGrowLoX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        VSGrow := gfGrowLoX;
      end;

      if (Self.GrowMode and gfGrowLoY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        if VSGrow <> gfNull then
          VSGrow := VSGrow or gfGrowLoY
        else
          VSGrow := gfGrowLoY;
      end;
      if (Self.GrowMode and gfGrowHiY) <> 0 then        //,
      begin
        A[3] := 'gfGrowHiY';
        if VSGrow <> gfNull then
          VSGrow := VSGrow or gfGrowHiY
        else
          VSGrow := gfGrowHiY;
      end;
      sShort := '';
      for I:=0 to Length(A)-1 do
      begin
        if A[I] <> '' then
        begin
          if sShort <> '' then
            sShort := sShort + ' or ';
          sShort := sShort + A[I];
        end;
      end;
      if sShort = '' then
        sShort := 'gfNull';
      if sShort <> '' then
      begin
        sShort := '  ' + sVS + '.GrowMode := ' + sShort + ';';
        Result^.CntlCode.Insert(TStringLIne.Init(sShort));
      end;
      setLength(A, 0);
    end;
    Result^.CntlCode.Insert(TStringLIne.Init(SInsert));
  end
  else begin
    sVS := 'nil';
    Result^.VS         := nil;
    Result^.IdVS       := '';
    Result^.TypeCastVS := '';
  end;

  if ((P^.SCrollBars and CHScr) <> 0) then    //horizontal scrollbar
  begin
    Result^.IdHS       := P^.IdMemo + 'HS';
    Result^.TypeCastHS := Result^.IdHS + ' := PScrollBar(view);';
    Self.HScrollBar.GetBounds(R);
    SRect   := '  ' + BuildStringRect(R);
    sCreate := '  ' + Result^.IdHS + ' := ' + 'TScrollBar.Init(R);';
    SInsert := '  Insert(' + Result^.IdHS + ');';
    Result^.CntlCode.Insert(TStringLIne.Init(''));
    Result^.CntlCode.Insert(TStringLIne.Init(SRect));
    Result^.CntlCode.Insert(TStringLIne.Init(sCreate));

    sShort := #39+FormName + '.' + Result^.IdHS+#39;
    SCreate:= '// ' + Result^.IdHS + ' := PScrollBar(RezFile.Get(' + sShort + '));';
    sShort := '// *** ' + Result^.IdHS + ' from resource file "' + TVRName +'" ***';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

    sHS := Result^.IdHS;
    if FormType = ft_window then
    begin
      setLength(A, 4);
      for I:=0 to Length(A)-1 do
        A[I] := '';

      if (Self.GrowMode and gfGrowHiY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        A[3] := 'gfGrowHiY';
        HSGrow := gfGrowLoY or gfGrowHiY;
      end
      else if (Self.GrowMode and gfGrowLoY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        HSGrow := gfGrowLoY;
      end;

      if (Self.GrowMode and gfGrowLoX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        if HSGrow <> gfNull then
          HSGrow := HSGrow or gfGrowLoX
        else
          HSGrow := gfGrowLoX;
      end;
      if (Self.GrowMode and gfGrowHiX) <> 0 then        //,
      begin
        A[2] := 'gfGrowHiX';
        if HSGrow <> gfNull then
          HSGrow := HSGrow or gfGrowHiX
        else
          HSGrow := gfGrowHiX;
      end;
      sShort := '';
      for I:=0 to Length(A)-1 do
      begin
        if A[I] <> '' then
        begin
          if sShort <> '' then
            sShort := sShort + ' or ';
          sShort := sShort + A[I];
        end;
      end;
      if sShort = '' then
        sShort := 'gfNull';
      if sShort <> '' then
      begin
        sShort := '  ' + sHS + '.GrowMode := ' + sShort + ';';
        Result^.CntlCode.Insert(TStringLIne.Init(sShort));
      end;
      setLength(A, 0);
    end;
    Result^.CntlCode.Insert(TStringLIne.Init(SInsert));
  end
  else begin
    sHS := 'nil';
    Result^.HS         := nil;
    Result^.IdHS       := '';
    Result^.TypeCastHS := '';
  end;

  sConst := P^.IdMemo + 'BufSize';
  Self.GetBounds(R);
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdMemo + ' := TMemo.Init(R, ' +
                                                sHS +', ' + sVS + ', ' +
                                                'nil, ' + sConst + ');';
  SInsert := '  Insert(' + P^.IdMemo + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));
  A := BuildWinOptions(Self.Options, P^.IdMemo);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, P^.IdMemo);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdMemo);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdMemo+#39;
  SCreate:= '// ' + P^.IdMemo + ' := PMemo(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdMemo + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  if Result^.IdVS <> '' then
  begin
    SCreate:= '// ' + P^.IdMemo + '.VScrollBar := ' + Result^.IdVS + ';';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  end;
  if Result^.IdHS <> '' then
  begin
    SCreate:= '// ' + P^.IdMemo + '.HScrollBar := ' + Result^.IdHS + ';';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  end;

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  //vscrollbar & hscollbar instance
  if ((P^.SCrollBars and CVScr) <> 0) then
  begin
    Self.VScrollBar.GetBounds(R);
    Result^.VS := TScrollBar.Init(R);
    Result^.VS.GrowMode := VSGrow;
  end;
  if ((P^.SCrollBars and CHScr) <> 0) then
  begin
    Self.HScrollBar.GetBounds(R);
    Result^.HS := TScrollBar.Init(R);
    Result^.HS.GrowMode := HSGrow;
  end;


  Self.GetBounds(R);
  Result^.Instance :=  TMemo.Init(R, Result^.HS, Result^.VS, nil, Self.BufSize);
  PMemo(Result^.Instance).Options := Self.Options;
  PMemo(Result^.Instance).GrowMode:= Self.GrowMode;
  PMemo(Result^.Instance).DragMode:= Self.DragMode;
  PMemo(Result^.Instance).HelpCtx := Self.HelpCtx;
  PMemo(Result^.Instance).CanUndo := Self.CanUndo;


  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  DRIVERS.ValToshort(sVal, Self.BufSize);
  Result^.addConst := '  ' + sConst + ' : Integer = ' + sVal + ';';


  Drivers.ValToshort(sVal, P^.MemoData.Length);
  Result^.RecCntl:= 'R' + P^.IdMemo + ' : TMemoData;';
  Result^.WSRecDat := TCollection.Init(1, 1);
  sShort := '  Data.' + 'R' + P^.IdMemo + '.Length := ' + sVal +';';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));

  sConst := 'Data.' + 'R' + P^.IdMemo + '.Length + 1';

  sShort := '  setLength(Data.R'+P^.IdMemo + '.Buffer, ' + sConst + ');';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));

  sShort := '  Data.' + 'R' + P^.IdMemo + '.Buffer := [';

  A := BuildCharFromTMemo(Length(sShort), P^.MemoData);
  sShort := sShort + A[0];
  if Length(A) = 1 then
    sShort := sShort + '];';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));
  for I:=1 to Length(A)-1 do
  begin
    sShort := A[I];
    if I = Length(A)-1 then
      sShort := sShort + '];';
    Result^.WSRecDat.Insert(TStringLine.Init(sShort));
  end;
  Result^.ClassDone := '  setLength(Data.R'+P^.IdMemo + '.Buffer, 0);';

  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReceivedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleasedFocus'));

  //**** Data that do not apply to this control ****
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  //Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  //Result^.addConst   := '';
  //Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  //Result^.WSRecDat   := nil;
  Result^.RezOLNode  := nil;
end;

procedure TWSMemo.CheckScrollBar;
var
  P : PWSMemoEdDat;
  R : TRect;
  R1: TRect;
begin
  P := PWSMemoEdDat(DataMemo);
  if ((P^.SCrollBars and CHScr) <> 0) and (HScrollBar = nil) then
  begin
    Self.GetBounds(R);
    R1.Assign(R.A.X, R.B.Y, R.B.X, R.B.Y+1);
    HScrollBar := TScrollBar.Init(R1);
    Owner.Insert(HScrollBar);
    HScrollBar.Show;
  end
  else if ((P^.SCrollBars and CHScr) = 0) and (HScrollBar <> nil) then
  begin
    Owner.Delete(HScrollBar);
    HScrollBar.Done;
    HScrollBar := nil;
  end;
  if ((P^.SCrollBars and CVScr) <> 0) and (VScrollBar = nil) then
  begin
    Self.GetBounds(R);
    R1.Assign(R.B.X, R.A.Y, R.B.X+1, R.B.Y);
    VScrollBar := TScrollBar.Init(R1);
    Owner.Insert(VScrollBar);
    VScrollBar.Show;
  end
  else if ((P^.SCrollBars and CVScr) = 0) and  (VScrollBar <> nil) then
  begin
    Owner.Delete(VScrollBar);
    VScrollBar.Done;
    VScrollBar := nil;
  end;
end;

procedure TWSMemo.ShowHideScrollsBar(AShowing : Boolean);
begin
  case AShowing of
    True:
      begin
        if HScrollBar <> nil then
          HScrollBar.Show;
        if VScrollBar <> nil then
          VScrollBar.Show;
      end;
    False:
      begin
        if HScrollBar <> nil then
          HScrollBar.Hide;
        if VScrollBar <> nil then
          VScrollBar.Hide;
      end;
  end;
end;

procedure TWSMemo.RePosScrollsBar;
var
  R : TRect;
  R1: TRect;
begin
  Self.GetBounds(R);
  if HScrollBar <> nil then
  begin
    R1.Assign(R.A.X, R.B.Y, R.B.X, R.B.Y+1);
    HScrollBar.SetBounds(R1);
  end;
  if VScrollBar <> nil then
  begin
    R1.Assign(R.B.X, R.A.Y, R.B.X+1, R.B.Y);
    VScrollBar.SetBounds(R1);
  end;
end;

{ TWSListBox }

constructor TWSListBox.Init(var Bounds: TRect; AText: shortString;
                         AId : TIdControl; AIndx : Integer);
var
  P : PWSListBoxEdDat;
  L : PStringCollection;
begin
  inherited Init(Bounds, 1, nil); //Vertical scroll bar only

  Memory.NewBuffer(DataLBox, SizeOf(TWSListBoxEdDat));
  P := PWSListBoxEdDat(DataLBox);

  P^.Indx          := AIndx;
  P^.IdListBox     := AId;
  P^.hcName        := 'hcNoContext';
  P^.SCrollBars    := 0;

  P^.LBoxCntl := Self;
  Restored    := False;
  L := TStringCollection.Init(5, 1);
  L.Duplicates := True;
  L.Sorted := False;
  L.Insert(objects.NewStr(AText));
  NewList(L);
end;

constructor TWSListBox.Load(var S: TStream);
var
  P : PWSListBoxEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataLBox, SizeOf(TWSListBoxEdDat));
  P := PWSListBoxEdDat(DataLBox);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdListBox := S.ReadShortString;
  P^.hcName    := S.ReadShortString;
  S.Read(P^.SCrollBars, SizeOf(Integer));

  P^.LBoxCntl := Self;
  if Self.List <> nil then
    PStringCollection(Self.List).Sorted := False;
  Restored    := True;
end;

destructor TWSListBox.Done;
begin
  if List <> nil then
  begin
    List.Done;
    List := nil;
  end;
  if DataLBox <> nil then
    Memory.DisposeBuffer(DataLBox);
  inherited Done;
end;

function TWSListBox.GetPalette : PPalette;
const
  CListMov: shortString = #21#21#22#23#24;
begin
  if ((State and sfDragging) = 0) then
  begin
    Result := inherited GetPalette;
  end
  else
    Result := @CListMov;
end;

procedure TWSListBox.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPOint;
begin
  if (State and sfCursorVis) <> 0 then
    SetState(sfCursorVis, False);


  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if (Event.Buttons = mbLeftButton) and (EVent.MouseKey = MW_NORMAL) then
        PropListBoxEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      //if HScrollBar <> nil then
        //Dec(R.B.Y);
      //if VScrollBar <> nil then
        //Dec(R.B.X);


      case Event.Buttons of
        mbLeftButton:
          begin
            if (EVent.MouseKey = MW_CONTROL) then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              ShowHideScrollsBar(False);
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
              RePosScrollsBar;
              ShowHideScrollsBar(True);
            end
            else begin
              ShowHideScrollsBar(False);
              GetDimMinMaxToGrow(chd_ListBox, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
              RePosScrollsBar;
              ShowHideScrollsBar(True);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSListBoxEdDat(DataLBox)^.IdListBox;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_ListBox;
         end;
       cmCommonChg:
         begin
           RePosScrollsBar;
           ClearEvent(Event);
         end;
    end;
  end;
end;

procedure TWSListBox.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSListBox.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSListBox.PropListBoxEditor;
var
  D : PWSCntlListBoxEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 19);
  D := TWSCntlListBoxEditor.Init(R, 'TV ListBox Prop. Editor', DataLBox);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataLBox) = cmOk then
  begin
    CheckScrollBar;
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSListBox.OpenPopUp;
var
  Res : Word;
  P : PWSListBoxEdDat;
begin
  P := PWSListBoxEdDat(DataLBox);
  Res := OpenMenuPopUp(P^.IdListBox, Self);
  case Res of
    cmPropChild:
      begin
        PropListBoxEditor;
      end;
    cmDelChild:
      begin
        if DeleteControl(P^.IdListBox, Self) then
        begin
          P^.SCrollBars := 0;
          CheckScrollBar;
        end;
      end;
  end;
end;

procedure TWSListBox.Store(var S : TStream);
var
  P : PWSListBoxEdDat;
begin
  inherited Store(S);
  P := PWSListBoxEdDat(DataLBox);
  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdListBox);
  S.WriteStr(P^.hcName);
  S.Write(P^.SCrollBars, SizeOf(Integer));
end;

function TWSListBox.GetHCControl : PPairKey;
var
  P : PWSListBoxEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSListBoxEdDat(DataLBox);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSListBox.ControlCompile : PCntlCompileData;
var
  P       : PWSListBoxEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : shortString;
  sVal    : shortString;
  sVS     : shortString;
  S, SColl: shortString;

  //sHS     : shortString;
  sConst  : shortString;
  FormName: TWSFormName;
  TVRName : FNameStr;
  A       : TArray<shortString>;
  I       : Integer;
  FormType: TFormType;
  VSGrow  : Byte;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  FormType := TFormType(message(Self.Owner.Owner, evBroadCast, cmGetFormType, nil));
  TVRName[Length(TVRName)] := 'R';

  P := PWSListBoxEdDat(DataLBox);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdListBox;
  Result^.CntlType := chd_ListBox;
  Result^.typeCast := P^.IdListBox + ' := PListBox(view);';

  VSGrow  := gfNull;
  if (P^.SCrollBars > 0) then   //vertical scrollbar only
  begin
    Result^.IdVS       := P^.IdListBox + 'VS';
    Result^.TypeCastVS := Result^.IdVS + ' := PScrollBar(view);';
    Self.VScrollBar.GetBounds(R);
    SRect   := '  ' + BuildStringRect(R);
    sCreate := '  ' + Result^.IdVS + ' := ' + 'TScrollBar.Init(R);';
    SInsert := '  Insert(' + Result^.IdVS + ');';
    Result^.CntlCode.Insert(TStringLIne.Init(''));
    Result^.CntlCode.Insert(TStringLIne.Init(SRect));
    Result^.CntlCode.Insert(TStringLIne.Init(sCreate));

    sShort := #39+FormName + '.' + Result^.IdVS+#39;
    SCreate:= '// ' + Result^.IdVS + ' := PScrollBar(RezFile.Get(' + sShort + '));';
    sShort := '// *** ' + Result^.IdVS + ' from resource file "' + TVRName +'" ***';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sCreate));

    sVS := Result^.IdVS;
    if FormType = ft_window then
    begin
      setLength(A, 4);
      for I:=0 to Length(A)-1 do
        A[I] := '';

      if (Self.GrowMode and gfGrowHiX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        A[2] := 'gfGrowHiX';
        VSGrow := gfGrowLoX or gfGrowHiX;
      end
      else if (Self.GrowMode and gfGrowLoX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        VSGrow := gfGrowLoX;
      end;

      if (Self.GrowMode and gfGrowLoY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        if VSGrow <> gfNull then
          VSGrow := VSGrow or gfGrowLoY
        else
          VSGrow := gfGrowLoY;
      end;
      if (Self.GrowMode and gfGrowHiY) <> 0 then        //,
      begin
        A[3] := 'gfGrowHiY';
        if VSGrow <> gfNull then
          VSGrow := VSGrow or gfGrowHiY
        else
          VSGrow := gfGrowHiY;
      end;
      sShort := '';
      for I:=0 to Length(A)-1 do
      begin
        if A[I] <> '' then
        begin
          if sShort <> '' then
            sShort := sShort + ' or ';
          sShort := sShort + A[I];
        end;
      end;
      if sShort = '' then
        sShort := 'gfNull';
      if sShort <> '' then
      begin
        sShort := '  ' + sVS + '.GrowMode := ' + sShort + ';';
        Result^.CntlCode.Insert(TStringLIne.Init(sShort));
      end;
      setLength(A, 0);
    end;
    Result^.CntlCode.Insert(TStringLIne.Init(SInsert));
  end
  else begin
    sVS := 'nil';
    Result^.VS         := nil;
    Result^.IdVS       := '';
    Result^.TypeCastVS := '';
  end;
  //sHS := 'nil';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';

  //TListBox.Init(R,numcol,vscroll);


  sConst := P^.IdListBox + 'NumCols';
  Self.GetBounds(R);
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdListBox + ' := TListBox.Init(R, ' +
                                                      sConst + ', ' +
                                                      sVS + ');';
  SInsert := '  Insert(' + P^.IdListBox + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));
  A := BuildWinOptions(Self.Options, P^.IdListBox);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, P^.IdListBox);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdListBox);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdListBox+#39;
  SCreate:= '// ' + P^.IdListBox + ' := PListBox(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdListBox + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  if Result^.IdVS <> '' then
  begin
    SCreate:= '// ' + P^.IdListBox + '.VScrollBar := ' + Result^.IdVS + ';';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  end;


  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5

  //vscrollbar & hscollbar instance
  if (P^.SCrollBars > 0) then
  begin
    Self.VScrollBar.GetBounds(R);
    Result^.VS := TScrollBar.Init(R);
    Result^.VS.GrowMode := VSGrow;
  end;

  Self.GetBounds(R);
  Result^.Instance :=  TListBox.Init(R, Self.NumCols, Result^.VS);
  PListBox(Result^.Instance).Options := Self.Options;
  PListBox(Result^.Instance).GrowMode:= Self.GrowMode;
  PListBox(Result^.Instance).DragMode:= Self.DragMode;
  PListBox(Result^.Instance).HelpCtx := Self.HelpCtx;
  PListBox(Result^.Instance).Focused := SElf.Focused;
  PListBox(Result^.Instance).TopItem := SElf.TopItem;
  PListBox(Result^.Instance).Range   := SElf.Range;
  PListBox(Result^.Instance).MultiSelect := SElf.MultiSelect;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  DRIVERS.ValToshort(sVal, Self.NumCols);
  Result^.addConst := '  ' + sConst + ' : Integer = ' + sVal + ';';

  Result^.RecCntl:= 'R' + P^.IdListBox + ' : TListBoxRec;';
  Result^.WSRecDat := TCollection.Init(1, 1);

  if Self.List = nil then
  begin
    sShort := '  Data.' + 'R' + P^.IdListBox + '.List := nil;';
    Result^.WSRecDat.Insert(TStringLine.Init(sShort));
  end
  else begin
    DRIVERS.ValToshort(sVal, Self.List.Count);
    sVal := sVal + ', 0';
    SColl := 'Data.' + 'R' + P^.IdListBox + '.List';
    sShort := '  ' + SColl + ' := TStringCollection.Init(' + sVal + ');';
    Result^.WSRecDat.Insert(TStringLine.Init(sShort));
    sShort := '  PStringCollection(' + SColl + ').Sorted := False;';
    Result^.WSRecDat.Insert(TStringLine.Init(sShort));
    for I:=0 to Self.List.Count-1 do
    begin
      S := PString(Self.List.At(I))^;
      sShort := '  ' + SColl + '.Insert(objects.NewStr(' + #39 + S + #39 + '));';
      Result^.WSRecDat.Insert(TStringLine.Init(sShort));
    end;
  end;
  Drivers.ValToshort(sVal, Self.Focused);
  sShort := '  Data.' + 'R' + P^.IdListBox + '.Selection := ' + sVal +';';
  Result^.WSRecDat.Insert(TStringLine.Init(sShort));

  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReceivedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleasedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmListItemSelected'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmListItemChange'));

  if Self.List <> nil then
    Result^.ClassDone := '  Data.' + 'R' + P^.IdListBox + '.List.Done;'
  else
    Result^.ClassDone := '';

  //**** Data that do not apply to this control ****
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  //Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  //Result^.addConst  := '';
  //Result^.ClassDone := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  //Result^.WSRecDat   := nil;
  Result^.RezOLNode  := nil;
end;

procedure TWSListBox.CheckScrollBar;
var
  P : PWSListBoxEdDat;
  R : TRect;
  R1: TRect;
begin
  P := PWSListBoxEdDat(DataLBox);
  if (P^.SCrollBars > 0) and (VScrollBar = nil) then
  begin
    Self.GetBounds(R);
    R1.Assign(R.B.X, R.A.Y, R.B.X+1, R.B.Y);
    VScrollBar := TScrollBar.Init(R1);
    Owner.Insert(VScrollBar);
    VScrollBar.Show;
  end
  else if (P^.SCrollBars = 0) and (VScrollBar <> nil) then
  begin
    Owner.Delete(VScrollBar);
    VScrollBar.Done;
    VScrollBar := nil;
  end;
end;

procedure TWSListBox.ShowHideScrollsBar(AShowing : Boolean);
begin
  case AShowing of
    True:
      begin
        if VScrollBar <> nil then
          VScrollBar.Show;
      end;
    False:
      begin
        if VScrollBar <> nil then
          VScrollBar.Hide;
      end;
  end;
end;

procedure TWSListBox.RePosScrollsBar;
var
  R : TRect;
  R1: TRect;
begin
  Self.GetBounds(R);
  if VScrollBar <> nil then
  begin
    R1.Assign(R.B.X, R.A.Y, R.B.X+1, R.B.Y);
    VScrollBar.SetBounds(R1);
  end;
end;


{ TWSTerminal }

constructor TWSTerminal.Init(var Bounds: TRect; AText: shortString;
                         AId : TIdControl; AIndx : Integer);
var
  P : PWSTerminalEdDat;
  L : Integer;
begin
  inherited Init(Bounds, nil, nil, 4096);

  Memory.NewBuffer(DataTrm, SizeOf(TWSTerminalEdDat));
  P := PWSTerminalEdDat(DataTrm);

  L := Length(AId);
  P^.MemoData.Length := L;
  setLength(P^.MemoData.Buffer, L+1);
  FillChar(P^.MemoData.Buffer[0], L+1, 0);
  Move(AId[1], P^.MemoData.Buffer[0], L);

  //Self.SetData(P^.MemoData);

  P^.Indx          := AIndx;
  P^.IdTerminal    := AId;
  P^.hcName        := 'hcNoContext';
  P^.SCrollBars    := 0;

  AssignDevice(P^.DeviceTxt, Self);
  Rewrite(P^.DeviceTxt);

  P^.Terminal := Self;
  Restored    := False;
  Writeln(P^.DeviceTxt, AId + ' [BufSize: 4096 bytes]');
  Writeln(P^.DeviceTxt, 'Output device ready...');
end;


constructor TWSTerminal.Load(var S: TStream);
var
  P : PWSTerminalEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataTrm, SizeOf(TWSTerminalEdDat));
  P := PWSTerminalEdDat(DataTrm);

  S.Read(P^.Indx, SizeOf(Integer));

  P^.IdTerminal := S.ReadShortString;
  P^.hcName := S.ReadShortString;
  S.Read(P^.SCrollBars, SizeOf(Integer));
  S.Read(P^.MemoData.Length, SizeOf(Integer));
  setLength(P^.MemoData.Buffer, P^.MemoData.Length+1);
  S.Read(P^.MemoData.Buffer[0], P^.MemoData.Length+1);

  P^.Terminal := Self;
  AssignDevice(P^.DeviceTxt, Self);
  Rewrite(P^.DeviceTxt);
  Restored    := True;
end;

destructor TWSTerminal.Done;
var
  P : PWSTerminalEdDat;
begin
  if DataTrm <> nil then
  begin
    P := PWSTerminalEdDat(DataTrm);
    setLength(P^.MemoData.Buffer, 0);
    {$I-} CloseFile(P^.DeviceTxt); {$I+}

    Memory.DisposeBuffer(DataTrm);
  end;
  inherited Done;
end;

function TWSTerminal.GetPalette : PPalette;
const
  //CPackScroller  : shortString = #6#7;
  CTerminalMov: shortString = #11#12;
begin
  if ((State and sfDragging) = 0) then
  begin
    Result := inherited GetPalette;
  end
  else
    Result := @CTerminalMov;
end;

procedure TWSTerminal.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPOint;
begin
  if (State and sfCursorVis) <> 0 then
    SetState(sfCursorVis, False);

  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if (Event.Buttons = mbLeftButton) and (EVent.MouseKey = MW_NORMAL) then
        PropTerminalEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      //if HScrollBar <> nil then
        //Dec(R.B.Y);
      //if VScrollBar <> nil then
        //Dec(R.B.X);

      case Event.Buttons of
        mbLeftButton:
          begin
            if (EVent.MouseKey = MW_CONTROL) then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              ShowHideScrollsBar(False);
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
              RePosScrollsBar;
              ShowHideScrollsBar(True);
            end
            else begin
              ShowHideScrollsBar(False);
              GetDimMinMaxToGrow(chd_Terminal, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
              RePosScrollsBar;
              ShowHideScrollsBar(True);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSTerminalEdDat(DataTrm)^.IdTerminal;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_Terminal;
         end;
       cmCommonChg:
         begin
           RePosScrollsBar;
           ClearEvent(Event);
         end;
    end;
  end;
end;

procedure TWSTerminal.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSTerminal.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSTerminal.PropTerminalEditor;
var
  D : PWSCntlTerminalEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 19);
  D := TWSCntlTerminalEditor.Init(R, 'TV Terminal Prop. Editor', DataTrm);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataTrm) = cmOk then
  begin
    CheckScrollBar;
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSTerminal.OpenPopUp;
var
  Res : Word;
  P : PWSTerminalEdDat;
begin
  P := PWSTerminalEdDat(DataTrm);
  Res := OpenMenuPopUp(P^.IdTerminal, Self);
  case Res of
    cmPropChild:
      begin
        PropTerminalEditor;
      end;
    cmDelChild:
      begin
        if DeleteControl(P^.IdTerminal, Self) then
        begin
          P^.SCrollBars := 0;
          CheckScrollBar;
        end;
      end;
  end;
end;

procedure TWSTerminal.Store(var S : TStream);
var
  P : PWSTerminalEdDat;
begin
  inherited Store(S);
  P := PWSTerminalEdDat(DataTrm);
  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdTerminal);
  S.WriteStr(P^.hcName);
  S.Write(P^.SCrollBars, SizeOf(Integer));
  S.Write(P^.MemoData.Length, SizeOf(Integer));
  S.Write(P^.MemoData.Buffer[0], P^.MemoData.Length+1);
end;

function TWSTerminal.GetHCControl : PPairKey;
var
  P : PWSTerminalEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSTerminalEdDat(DataTrm);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSTerminal.ControlCompile : PCntlCompileData;
var
  P       : PWSTerminalEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : shortString;
  sVal    : shortString;
  sVS     : shortString;
  sHS     : shortString;
  sConst  : shortString;
  sQFront : shortString;
  sQBack  : shortString;
  FormName: TWSFormName;
  TVRName : FNameStr;
  A       : TArray<shortString>;
  I       : Integer;
  FormType: TFormType;
  VSGrow  : Byte;
  HSGrow  : Byte;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  FormType := TFormType(message(Self.Owner.Owner, evBroadCast, cmGetFormType, nil));
  TVRName[Length(TVRName)] := 'R';

  P := PWSTerminalEdDat(DataTrm);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdTerminal;
  Result^.CntlType := chd_Terminal;
  Result^.typeCast := P^.IdTerminal + ' := PTerminal(view);';

  Result^.PublicVar  := '    F' + P^.IdTerminal + ': Text;';
  Result^.PublicDone := '  {$I-} CloseFile(F' + P^.IdTerminal + '); {$I+}';
  Result^.PublicLoad := '  AssignDevice(F' + P^.IdTerminal + ', ' + P^.IdTerminal + ');';
  Result^.PublicLoad := Result^.PublicLoad + #13#10;
  Result^.PublicLoad := Result^.PublicLoad + '  Rewrite(F' + P^.IdTerminal + ');';

  VSGrow  := gfNull;
  HSGrow  := gfNull;
  if ((P^.SCrollBars and CVScr) <> 0) then   //vertical scrollbar
  begin
    Result^.IdVS       := P^.IdTerminal + 'VS';
    Result^.TypeCastVS := Result^.IdVS + ' := PScrollBar(view);';
    Self.VScrollBar.GetBounds(R);
    SRect   := '  ' + BuildStringRect(R);
    sCreate := '  ' + Result^.IdVS + ' := ' + 'TScrollBar.Init(R);';
    SInsert := '  Insert(' + Result^.IdVS + ');';
    Result^.CntlCode.Insert(TStringLIne.Init(''));
    Result^.CntlCode.Insert(TStringLIne.Init(SRect));
    Result^.CntlCode.Insert(TStringLIne.Init(sCreate));

    sShort := #39+FormName + '.' + Result^.IdVS+#39;
    SCreate:= '// ' + Result^.IdVS + ' := PScrollBar(RezFile.Get(' + sShort + '));';
    sShort := '// *** ' + Result^.IdVS + ' from resource file "' + TVRName +'" ***';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sCreate));

    sVS := Result^.IdVS;
    if FormType = ft_window then
    begin
      setLength(A, 4);
      for I:=0 to Length(A)-1 do
        A[I] := '';

      if (Self.GrowMode and gfGrowHiX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        A[2] := 'gfGrowHiX';
        VSGrow := gfGrowLoX or gfGrowHiX;
      end
      else if (Self.GrowMode and gfGrowLoX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        VSGrow := gfGrowLoX;
      end;

      if (Self.GrowMode and gfGrowLoY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        if VSGrow <> gfNull then
          VSGrow := VSGrow or gfGrowLoY
        else
          VSGrow := gfGrowLoY;
      end;
      if (Self.GrowMode and gfGrowHiY) <> 0 then        //,
      begin
        A[3] := 'gfGrowHiY';
        if VSGrow <> gfNull then
          VSGrow := VSGrow or gfGrowHiY
        else
          VSGrow := gfGrowHiY;
      end;
      sShort := '';
      for I:=0 to Length(A)-1 do
      begin
        if A[I] <> '' then
        begin
          if sShort <> '' then
            sShort := sShort + ' or ';
          sShort := sShort + A[I];
        end;
      end;
      if sShort = '' then
        sShort := 'gfNull';
      if sShort <> '' then
      begin
        sShort := '  ' + sVS + '.GrowMode := ' + sShort + ';';
        Result^.CntlCode.Insert(TStringLIne.Init(sShort));
      end;
      setLength(A, 0);
    end;
    Result^.CntlCode.Insert(TStringLIne.Init(SInsert));
  end
  else begin
    sVS := 'nil';
    Result^.VS         := nil;
    Result^.IdVS       := '';
    Result^.TypeCastVS := '';
  end;

  if ((P^.SCrollBars and CHScr) <> 0) then    //horizontal scrollbar
  begin
    Result^.IdHS       := P^.IdTerminal + 'HS';
    Result^.TypeCastHS := Result^.IdHS + ' := PScrollBar(view);';
    Self.HScrollBar.GetBounds(R);
    SRect   := '  ' + BuildStringRect(R);
    sCreate := '  ' + Result^.IdHS + ' := ' + 'TScrollBar.Init(R);';
    SInsert := '  Insert(' + Result^.IdHS + ');';
    Result^.CntlCode.Insert(TStringLIne.Init(''));
    Result^.CntlCode.Insert(TStringLIne.Init(SRect));
    Result^.CntlCode.Insert(TStringLIne.Init(sCreate));

    sShort := #39+FormName + '.' + Result^.IdHS+#39;
    SCreate:= '// ' + Result^.IdHS + ' := PScrollBar(RezFile.Get(' + sShort + '));';
    sShort := '// *** ' + Result^.IdHS + ' from resource file "' + TVRName +'" ***';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

    sHS := Result^.IdHS;
    if FormType = ft_window then
    begin
      setLength(A, 4);
      for I:=0 to Length(A)-1 do
        A[I] := '';

      if (Self.GrowMode and gfGrowHiY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        A[3] := 'gfGrowHiY';
        HSGrow := gfGrowLoY or gfGrowHiY;
      end
      else if (Self.GrowMode and gfGrowLoY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        HSGrow := gfGrowLoY;
      end;
      if (Self.GrowMode and gfGrowLoX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        if HSGrow <> gfNull then
          HSGrow := HSGrow or gfGrowLoX
        else
          HSGrow := gfGrowLoX;
      end;
      if (Self.GrowMode and gfGrowHiX) <> 0 then        //,
      begin
        A[2] := 'gfGrowHiX';
        if HSGrow <> gfNull then
          HSGrow := HSGrow or gfGrowHiX
        else
          HSGrow := gfGrowHiX;
      end;
      sShort := '';
      for I:=0 to Length(A)-1 do
      begin
        if A[I] <> '' then
        begin
          if sShort <> '' then
            sShort := sShort + ' or ';
          sShort := sShort + A[I];
        end;
      end;
      if sShort = '' then
        sShort := 'gfNull';
      if sShort <> '' then
      begin
        sShort := '  ' + sHS + '.GrowMode := ' + sShort + ';';
        Result^.CntlCode.Insert(TStringLIne.Init(sShort));
      end;
      setLength(A, 0);
    end;
    Result^.CntlCode.Insert(TStringLIne.Init(SInsert));
  end
  else begin
    sHS := 'nil';
    Result^.HS         := nil;
    Result^.IdHS       := '';
    Result^.TypeCastHS := '';
  end;

  sConst := P^.IdTerminal + 'BufSize';
  Self.GetBounds(R);
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdTerminal + ' := TTerminal.Init(R, ' +
                                                        sHS +', ' + sVS + ', ' +
                                                        sConst + ');';
  SInsert := '  Insert(' + P^.IdTerminal + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));
  A := BuildWinOptions(Self.Options, P^.IdTerminal);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, P^.IdTerminal);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdTerminal);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdTerminal+#39;
  SCreate:= '// ' + P^.IdTerminal + ' := PTerminal(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdTerminal + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  if Result^.IdVS <> '' then
  begin
    SCreate:= '// ' + P^.IdTerminal + '.VScrollBar := ' + Result^.IdVS + ';';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  end;
  if Result^.IdHS <> '' then
  begin
    SCreate:= '// ' + P^.IdTerminal + '.HScrollBar := ' + Result^.IdHS + ';';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  end;

  if Self.QueFront > 0 then
  begin
    Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5
    Result^.CntlCode.Insert(TStringLIne.Init('{ Terminal buffer initialization }'));
    Result^.CntlCode.Insert(TStringLIne.Init(''));
    SCreate := '  ' + P^.IdTerminal + '.InitBuffer(';
    A := BuildCharFromPAnsiChar(Length(SCreate), Self.Buffer);
    SCreate := SCreate + A[0];
    if Length(A) = 1 then
      SCreate := SCreate + ');';

    Result^.CntlCode.Insert(TStringLIne.Init(SCreate));
    for I:=1 to Length(A)-1 do
    begin
      sShort := A[I];
      if I = Length(A)-1 then
        sShort := sShort + ');';
      Result^.CntlCode.Insert(TStringLIne.Init(sShort));
    end;
  end;

  { Terminal device initialization and terminal insertion }
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init(Result^.PublicLoad));
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));       //l5
  Result^.CntlCode.Insert(TStringLIne.Init(''));

  //vscrollbar & hscollbar instance
  if ((P^.SCrollBars and CVScr) <> 0) then
  begin
    Self.VScrollBar.GetBounds(R);
    Result^.VS := TScrollBar.Init(R);
    Result^.VS.GrowMode := VSGrow;
  end;
  if ((P^.SCrollBars and CHScr) <> 0) then
  begin
    Self.HScrollBar.GetBounds(R);
    Result^.HS := TScrollBar.Init(R);
    Result^.HS.GrowMode := HSGrow;
  end;

  Self.GetBounds(R);
  Result^.Instance :=  TTerminal.Init(R, Result^.HS, Result^.VS, Self.BufSize);
  PTerminal(Result^.Instance).Options := Self.Options;
  PTerminal(Result^.Instance).GrowMode:= Self.GrowMode;
  PTerminal(Result^.Instance).DragMode:= Self.DragMode;
  PTerminal(Result^.Instance).HelpCtx := Self.HelpCtx;
  PTerminal(Result^.Instance).InitBuffer(Self.Buffer);

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  DRIVERS.ValToshort(sVal, Self.BufSize);
  DRIVERS.ValToshort(sQFront, SElf.QueFront);
  DRIVERS.ValToshort(sQBack, SElf.QueBack);
  sShort := '  ' + sConst + ' : DWord   = ' + sVal + ';';
  Result^.addConst := sShort;

  { record data }
  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReceivedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleasedFocus'));

  //**** Data that do not apply to this control ****
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  //Result^.addConst   := '';
  Result^.ClassDone  := '';
  //Result^.PublicVar  := '';
  //Result^.PublicDone := '';
  //Result^.PublicLoad := '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.WSRecDat   := nil;

  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.RezOLNode  := nil;
end;

procedure TWSTerminal.CheckScrollBar;
var
  P : PWSTerminalEdDat;
  R : TRect;
  R1: TRect;
begin
  P := PWSTerminalEdDat(DataTrm);
  if ((P^.SCrollBars and CHScr) <> 0) and (HScrollBar = nil) then
  begin
    Self.GetBounds(R);
    R1.Assign(R.A.X, R.B.Y, R.B.X, R.B.Y+1);
    HScrollBar := TScrollBar.Init(R1);
    Owner.Insert(HScrollBar);
    HScrollBar.Show;
  end
  else if ((P^.SCrollBars and CHScr) = 0) and (HScrollBar <> nil) then
  begin
    Owner.Delete(HScrollBar);
    HScrollBar.Done;
    HScrollBar := nil;
  end;
  if ((P^.SCrollBars and CVScr) <> 0) and (VScrollBar = nil) then
  begin
    Self.GetBounds(R);
    R1.Assign(R.B.X, R.A.Y, R.B.X+1, R.B.Y);
    VScrollBar := TScrollBar.Init(R1);
    Owner.Insert(VScrollBar);
    VScrollBar.Show;
  end
  else if ((P^.SCrollBars and CVScr) = 0) and  (VScrollBar <> nil) then
  begin
    Owner.Delete(VScrollBar);
    VScrollBar.Done;
    VScrollBar := nil;
  end;
end;

procedure TWSTerminal.ShowHideScrollsBar(AShowing : Boolean);
begin
  case AShowing of
    True:
      begin
        if HScrollBar <> nil then
          HScrollBar.Show;
        if VScrollBar <> nil then
          VScrollBar.Show;
      end;
    False:
      begin
        if HScrollBar <> nil then
          HScrollBar.Hide;
        if VScrollBar <> nil then
          VScrollBar.Hide;
      end;
  end;
end;

procedure TWSTerminal.RePosScrollsBar;
var
  R : TRect;
  R1: TRect;
begin
  Self.GetBounds(R);
  if HScrollBar <> nil then
  begin
    R1.Assign(R.A.X, R.B.Y, R.B.X, R.B.Y+1);
    HScrollBar.SetBounds(R1);
  end;
  if VScrollBar <> nil then
  begin
    R1.Assign(R.B.X, R.A.Y, R.B.X+1, R.B.Y);
    VScrollBar.SetBounds(R1);
  end;
end;

{ TWSOutLine }

constructor TWSOutLine.Init(var Bounds: TRect; AText: shortString;
                         AId : TIdControl; AIndx : Integer);
var
  P : PWSOutLineEdDat;
begin
  inherited Init(Bounds, nil, nil, nil);

  Memory.NewBuffer(DataTrm, SizeOf(TWSOutLineEdDat));
  P := PWSOutLineEdDat(DataTrm);

  P^.Root := NewNode(AText, nil, nil);
  Self.Root := P^.Root;
  Self.Update;

  P^.Indx      := AIndx;
  P^.IdOutL    := AId;
  P^.hcName    := 'hcNoContext';
  P^.SCrollBars:= 0;

  P^.OutLCntl := Self;
  Restored    := False;
end;

constructor TWSOutLine.Load(var S: TStream);
var
  P : PWSOutLineEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataTrm, SizeOf(TWSOutLineEdDat));
  P := PWSOutLineEdDat(DataTrm);

  S.Read(P^.Indx, SizeOf(Integer));

  P^.IdOutL := S.ReadShortString;
  P^.hcName := S.ReadShortString;
  S.Read(P^.SCrollBars, SizeOf(Integer));

  P^.OutLCntl := Self;
  P^.Root     := Self.Root;
  Self.Focused(0);
  Self.Update;
  Restored    := True;
end;

destructor TWSOutLine.Done;
begin
  if DataTrm <> nil then
    Memory.DisposeBuffer(DataTrm);
  inherited Done;
end;

function TWSOutLine.GetPalette : PPalette;
const
  //CPackScroller  : shortString = #6#7;
  CTerminalMov: shortString = #11#12;
begin
  if ((State and sfDragging) = 0) then
  begin
    Result := inherited GetPalette;
  end
  else
    Result := @CTerminalMov;
end;

procedure TWSOutLine.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPOint;
begin
  if (State and sfCursorVis) <> 0 then
    SetState(sfCursorVis, False);

  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if (Event.Buttons = mbLeftButton) and (EVent.MouseKey = MW_NORMAL) then
        PropOutLineEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      //if HScrollBar <> nil then
        //Dec(R.B.Y);
      //if VScrollBar <> nil then
        //Dec(R.B.X);

      case Event.Buttons of
        mbLeftButton:
          begin
            if (EVent.MouseKey = MW_CONTROL) then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              ShowHideScrollsBar(False);
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
              RePosScrollsBar;
              ShowHideScrollsBar(True);
            end
            else begin
              ShowHideScrollsBar(False);
              GetDimMinMaxToGrow(chd_Outline, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
              RePosScrollsBar;
              ShowHideScrollsBar(True);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSOutLineEdDat(DataTrm)^.IdOutL;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_Outline;
         end;
       cmCommonChg:
         begin
           RePosScrollsBar;
           ClearEvent(Event);
         end;
    end;
  end;
end;

procedure TWSOutLine.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSOutLine.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSOutLine.PropOutLineEditor;
var
  D : PWSCntlOutLineEditor;
  R : TRect;
begin
  R.Assign(0, 0, 42, 22);
  D := TWSCntlOutLineEditor.Init(R, 'TV OutLine Prop. Editor', DataTrm);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataTrm) = cmOk then
  begin
    Self.Focused(0);
    Self.Update;
    CheckScrollBar;
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSOutLine.OpenPopUp;
var
  Res : Word;
  P : PWSOutLineEdDat;
begin
  P := PWSOutLineEdDat(DataTrm);
  Res := OpenMenuPopUp(P^.IdOutL, Self);
  case Res of
    cmPropChild:
      begin
        PropOutLineEditor;
      end;
    cmDelChild:
      begin
        if DeleteControl(P^.IdOutL, Self) then
        begin
          P^.SCrollBars := 0;
          CheckScrollBar;
        end;
      end;
  end;
end;

procedure TWSOutLine.Store(var S : TStream);
var
  P : PWSOutLineEdDat;
begin
  inherited Store(S);
  P := PWSOutLineEdDat(DataTrm);
  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdOutL);
  S.WriteStr(P^.hcName);
  S.Write(P^.SCrollBars, SizeOf(Integer));
end;

function TWSOutLine.GetHCControl : PPairKey;
var
  P : PWSOutLineEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSOutLineEdDat(DataTrm);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSOutLine.ControlCompile : PCntlCompileData;
var
  P       : PWSOutLineEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : shortString;
  sVal    : shortString;
  sVS     : shortString;
  sHS     : shortString;
  sLocal  : shortString;
  sConst  : shortString;
  FormName: TWSFormName;
  TVRName : FNameStr;
  A       : TArray<shortString>;
  I       : Integer;
  MemStrm : PEMSStream;
  PRezNode: PNodeResource;
  FormType: TFormType;
  VSGrow  : Byte;
  HSGrow  : Byte;
begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  FormType := TFormType(message(Self.Owner.Owner, evBroadCast, cmGetFormType, nil));
  TVRName[Length(TVRName)] := 'R';

  P := PWSOutLineEdDat(DataTrm);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdOutL;
  Result^.CntlType := chd_Outline;
  Result^.typeCast := P^.IdOutL + ' := POutLine(view);';

  sLocal := 'PRoot' + P^.IdOutL;
  Result^.LocalVar   := '  ' + sLocal + ': PNodeResource;';
  Result^.LocalVar   := Result^.LocalVar + #13#10;
  Result^.LocalVar   := Result^.LocalVar + '  ARoot : PNode;';
  Result^.RezOLNode  := TNodeResource.Init(Self.Root);
  Result^.IdOLineNode:= FormName + '.' + P^.IdOutL + '.Nodes';

  DRIVERS.ValToshort(sVal, Self.Foc);
  sConst := P^.IdOutL + 'Foc';
  Result^.addConst := '  ' + sConst + ' : Integer = ' + sVal + ';';

  VSGrow  := gfNull;
  HSGrow  := gfNull;
  if ((P^.SCrollBars and CVScr) <> 0) then   //vertical scrollbar
  begin
    Result^.IdVS       := P^.IdOutL + 'VS';
    Result^.TypeCastVS := Result^.IdVS + ' := PScrollBar(view);';
    Self.VScrollBar.GetBounds(R);
    SRect   := '  ' + BuildStringRect(R);
    sCreate := '  ' + Result^.IdVS + ' := ' + 'TScrollBar.Init(R);';
    SInsert := '  Insert(' + Result^.IdVS + ');';
    Result^.CntlCode.Insert(TStringLIne.Init(''));
    Result^.CntlCode.Insert(TStringLIne.Init(SRect));
    Result^.CntlCode.Insert(TStringLIne.Init(sCreate));

    sShort := #39+FormName + '.' + Result^.IdVS+#39;
    SCreate:= '// ' + Result^.IdVS + ' := PScrollBar(RezFile.Get(' + sShort + '));';
    sShort := '// *** ' + Result^.IdVS + ' from resource file "' + TVRName +'" ***';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sCreate));

    sVS := Result^.IdVS;
    if FormType = ft_window then
    begin
      setLength(A, 4);
      for I:=0 to Length(A)-1 do
        A[I] := '';

      if (Self.GrowMode and gfGrowHiX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        A[2] := 'gfGrowHiX';
        VSGrow := gfGrowLoX or gfGrowHiX;
      end
      else if (Self.GrowMode and gfGrowLoX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        VSGrow := gfGrowLoX;
      end;
      if (Self.GrowMode and gfGrowLoY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        if VSGrow <> gfNull then
          VSGrow := VSGrow or gfGrowLoY
        else
          VSGrow := gfGrowLoY;
      end;
      if (Self.GrowMode and gfGrowHiY) <> 0 then        //,
      begin
        A[3] := 'gfGrowHiY';
        if VSGrow <> gfNull then
          VSGrow := VSGrow or gfGrowHiY
        else
          VSGrow := gfGrowHiY;
      end;
      sShort := '';
      for I:=0 to Length(A)-1 do
      begin
        if A[I] <> '' then
        begin
          if sShort <> '' then
            sShort := sShort + ' or ';
          sShort := sShort + A[I];
        end;
      end;
      if sShort = '' then
        sShort := 'gfNull';
      if sShort <> '' then
      begin
        sShort := '  ' + sVS + '.GrowMode := ' + sShort + ';';
        Result^.CntlCode.Insert(TStringLIne.Init(sShort));
      end;
      setLength(A, 0);
    end;
    Result^.CntlCode.Insert(TStringLIne.Init(SInsert));
  end
  else begin
    sVS := 'nil';
    Result^.VS         := nil;
    Result^.IdVS       := '';
    Result^.TypeCastVS := '';
  end;

  if ((P^.SCrollBars and CHScr) <> 0) then    //horizontal scrollbar
  begin
    Result^.IdHS       := P^.IdOutL + 'HS';
    Result^.TypeCastHS := Result^.IdHS + ' := PScrollBar(view);';
    Self.HScrollBar.GetBounds(R);
    SRect   := '  ' + BuildStringRect(R);
    sCreate := '  ' + Result^.IdHS + ' := ' + 'TScrollBar.Init(R);';
    SInsert := '  Insert(' + Result^.IdHS + ');';
    Result^.CntlCode.Insert(TStringLIne.Init(''));
    Result^.CntlCode.Insert(TStringLIne.Init(SRect));
    Result^.CntlCode.Insert(TStringLIne.Init(sCreate));

    sShort := #39+FormName + '.' + Result^.IdHS+#39;
    SCreate:= '// ' + Result^.IdHS + ' := PScrollBar(RezFile.Get(' + sShort + '));';
    sShort := '// *** ' + Result^.IdHS + ' from resource file "' + TVRName +'" ***';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

    sHS := Result^.IdHS;
    if FormType = ft_window then
    begin
      setLength(A, 4);
      for I:=0 to Length(A)-1 do
        A[I] := '';

      if (Self.GrowMode and gfGrowHiY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        A[3] := 'gfGrowHiY';
        HSGrow := gfGrowLoY or gfGrowHiY;
      end
      else if (Self.GrowMode and gfGrowLoY) <> 0 then
      begin
        A[1] := 'gfGrowLoY';
        HSGrow := gfGrowLoY;
      end;

      if (Self.GrowMode and gfGrowLoX) <> 0 then
      begin
        A[0] := 'gfGrowLoX';
        if HSGrow <> gfNull then
          HSGrow := HSGrow or gfGrowLoX
        else
          HSGrow := gfGrowLoX;
      end;
      if (Self.GrowMode and gfGrowHiX) <> 0 then        //,
      begin
        A[2] := 'gfGrowHiX';
        if HSGrow <> gfNull then
          HSGrow := HSGrow or gfGrowHiX
        else
          HSGrow := gfGrowHiX;
      end;
      sShort := '';
      for I:=0 to Length(A)-1 do
      begin
        if A[I] <> '' then
        begin
          if sShort <> '' then
            sShort := sShort + ' or ';
          sShort := sShort + A[I];
        end;
      end;
      if sShort = '' then
        sShort := 'gfNull';
      if sShort <> '' then
      begin
        sShort := '  ' + sHS + '.GrowMode := ' + sShort + ';';
        Result^.CntlCode.Insert(TStringLIne.Init(sShort));
      end;
      setLength(A, 0);
    end;
    Result^.CntlCode.Insert(TStringLIne.Init(SInsert));
  end
  else begin
    sHS := 'nil';
    Result^.HS         := nil;
    Result^.IdHS       := '';
    Result^.TypeCastHS := '';
  end;

  SCreate:= '  ' + sLocal + ' := PNodeResource(RezFile.Get(' +
                                 #39 + Result^.IdOLineNode + #39 + '));';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));

  sShort := '  if ' + sLocal + ' <> nil then';
  Result^.CntlCode.Insert(TStringLIne.Init(sShort));
  sShort := '  begin';
  Result^.CntlCode.Insert(TStringLIne.Init(sShort));
  sShort := '    ARoot := ' + sLocal + '.Root;';
  Result^.CntlCode.Insert(TStringLIne.Init(sShort));
  sShort := '    ' + sLocal + '.Done;';
  Result^.CntlCode.Insert(TStringLIne.Init(sShort));
  sShort := '  end';
  Result^.CntlCode.Insert(TStringLIne.Init(sShort));
  sShort := '  else';
  Result^.CntlCode.Insert(TStringLIne.Init(sShort));
  sShort := '    ARoot := nil;';
  Result^.CntlCode.Insert(TStringLIne.Init(sShort));

  Self.GetBounds(R);
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdOutL + ' := TOutLine.Init(R, ' +
                                                   sHS +', ' + sVS + ', ' +
                                                  'ARoot);';
  SInsert := '  Insert(' + P^.IdOutL + ');';

  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));
  A := BuildWinOptions(Self.Options, P^.IdOutL);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, P^.IdOutL);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdOutL);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdOutL+#39;
  SCreate:= '// ' + P^.IdOutL + ' := POutLine(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdOutL + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  if Result^.IdVS <> '' then
  begin
    SCreate:= '// ' + P^.IdOutL + '.VScrollBar := ' + Result^.IdVS + ';';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  end;
  if Result^.IdHS <> '' then
  begin
    SCreate:= '// ' + P^.IdOutL + '.HScrollBar := ' + Result^.IdHS + ';';
    Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));
  end;

  { OutLine initialization }
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  sShort := '  ' + P^.IdOutL + '.Foc := ' + sConst + ';';
  Result^.CntlCode.Insert(TStringLIne.Init(sShort));
  sShort := '  ' + P^.IdOutL + '.Update;';
  Result^.CntlCode.Insert(TStringLIne.Init(sShort));
  Result^.CntlCode.Insert(TStringLIne.Init(''));

  //vscrollbar & hscollbar instance
  if ((P^.SCrollBars and CVScr) <> 0) then
  begin
    Self.VScrollBar.GetBounds(R);
    Result^.VS := TScrollBar.Init(R);
    Result^.VS.GrowMode := VSGrow;
  end;
  if ((P^.SCrollBars and CHScr) <> 0) then
  begin
    Self.HScrollBar.GetBounds(R);
    Result^.HS := TScrollBar.Init(R);
    Result^.HS.GrowMode := HSGrow;
  end;

//TOutLine.Init(R, HS, VS, ARoot);

  PRezNode:= TNodeResource.Init(Self.Root);
  MemStrm := TEMSStream.Init(1, 65520);
  MemStrm.Seek(0);
  MemStrm.Put(PRezNode);
  PRezNode.Done;

  MemStrm.Seek(0);
  PRezNode := PNodeResource(MemStrm.Get);

  Self.GetBounds(R);
  Result^.Instance :=  TOutLine.Init(R, Result^.HS, Result^.VS, PRezNode.Root);
  POutLine(Result^.Instance).Options := Self.Options;
  POutLine(Result^.Instance).GrowMode:= Self.GrowMode;
  POutLine(Result^.Instance).DragMode:= Self.DragMode;
  POutLine(Result^.Instance).HelpCtx := Self.HelpCtx;
  POutLine(Result^.Instance).Foc     := Self.Foc;

  PRezNode.Done;
  MemStrm.Done;

  Result^.hcName := P^.hcName;
  Result^.hcValue:= Self.HelpCtx;

  { record data }
  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReceivedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleasedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmOutLineNodeChange'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmOutLineNodeSelected'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmOutLineNodeExpanded'));


  //**** Data that do not apply to this control ****
  Result^.Link       := nil;
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.IdLink     := '';
  Result^.LinkType   := chd_reserved;
  Result^.WngCMD     := '';
  //Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.WSRecDat   := nil;
  //Result^.LocalVar   := '';
  //Result^.IdOLineNode:= '';
  //Result^.RezOLNode  := nil;
end;

procedure TWSOutLine.CheckScrollBar;
var
  P : PWSOutLineEdDat;
  R : TRect;
  R1: TRect;
begin
  P := PWSOutLineEdDat(DataTrm);
  if ((P^.SCrollBars and CHScr) <> 0) and (HScrollBar = nil) then
  begin
    Self.GetBounds(R);
    R1.Assign(R.A.X, R.B.Y, R.B.X, R.B.Y+1);
    HScrollBar := TScrollBar.Init(R1);
    Owner.Insert(HScrollBar);
    HScrollBar.Show;
  end
  else if ((P^.SCrollBars and CHScr) = 0) and (HScrollBar <> nil) then
  begin
    Owner.Delete(HScrollBar);
    HScrollBar.Done;
    HScrollBar := nil;
  end;
  if ((P^.SCrollBars and CVScr) <> 0) and (VScrollBar = nil) then
  begin
    Self.GetBounds(R);
    R1.Assign(R.B.X, R.A.Y, R.B.X+1, R.B.Y);
    VScrollBar := TScrollBar.Init(R1);
    Owner.Insert(VScrollBar);
    VScrollBar.Show;
  end
  else if ((P^.SCrollBars and CVScr) = 0) and  (VScrollBar <> nil) then
  begin
    Owner.Delete(VScrollBar);
    VScrollBar.Done;
    VScrollBar := nil;
  end;
end;

procedure TWSOutLine.ShowHideScrollsBar(AShowing : Boolean);
begin
  case AShowing of
    True:
      begin
        if HScrollBar <> nil then
          HScrollBar.Show;
        if VScrollBar <> nil then
          VScrollBar.Show;
      end;
    False:
      begin
        if HScrollBar <> nil then
          HScrollBar.Hide;
        if VScrollBar <> nil then
          VScrollBar.Hide;
      end;
  end;
end;

procedure TWSOutLine.RePosScrollsBar;
var
  R : TRect;
  R1: TRect;
begin
  Self.GetBounds(R);
  if HScrollBar <> nil then
  begin
    R1.Assign(R.A.X, R.B.Y, R.B.X, R.B.Y+1);
    HScrollBar.SetBounds(R1);
  end;
  if VScrollBar <> nil then
  begin
    R1.Assign(R.B.X, R.A.Y, R.B.X+1, R.B.Y);
    VScrollBar.SetBounds(R1);
  end;
end;

{ TWSColorSel }

constructor TWSColorSel.Init(var Bounds: TRect; AId : TIdControl; AIndx : Integer);
var
  P : PWSColorSelEdDat;
begin
  inherited Init(Bounds, TColorSel.csBackground);
  Memory.NewBuffer(DataColorSel, SizeOf(TWSColorSelEdDat));
  P := PWSColorSelEdDat(DataColorSel);
  P^.Indx := AIndx;
  P^.IdColorSel := AId;
  P^.hcName     := 'hcNoContext';
  P^.ColorSel := Self;
  Restored := False;
end;

constructor TWSColorSel.Load(var S: TStream);
var
  P : PWSColorSelEdDat;
begin
  inherited Load(S);
  Memory.NewBuffer(DataColorSel, SizeOf(TWSColorSelEdDat));
  P := PWSColorSelEdDat(DataColorSel);

  S.Read(P^.Indx, SizeOf(Integer));
  P^.IdColorSel := S.ReadShortString;
  P^.hcName     := S.ReadShortString;
  P^.ColorSel   := Self;
  Restored := True;
end;

destructor TWSColorSel.Done;
begin
  if DataColorSel <> nil then
    Memory.DisposeBuffer(DataColorSel);
  inherited Done;
end;

function TWSColorSel.GetPalette : PPalette;
const
  CColorSelMove: shortString = #5#6#7#8#9#10#11#12;
begin
  if (State and sfDragging) = 0 then
    Result := inherited getPalette
  else
    Result := @CColorSelMove;
end;

procedure TWSColorSel.HandleEvent(var Event : TEvent);
var
  R       : TRect;
  Min, Max: TPoint;
  P       : TPoint;
begin
  if Event.What = evMouseDown then
  begin
    Self.Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if Event.Double then
    begin
      if Event.Buttons = mbLeftButton then
        PropColorSelEditor;
      ClearEvent(Event);
    end
    else begin
      Owner.GetExtent(R);
      R.Grow(-1, -1);
      case Event.Buttons of
        mbLeftButton:
          begin
            if (EVent.MouseKey = MW_CONTROL) then
            begin
              inherited HandleEvent(Event);
            end
            else if EVent.MouseKey <> MW_SHIFT then
            begin
              GetMinMaxToCntlMove(Self, Min, Max);
              DragView(Event, dmDragMove or DragMode, R, Min, Max);
            end
            else begin
              GetDimMinMaxToGrow(chd_ColorSelector, Self, Min, Max);
              DragView(Event, dmDragGrow or DragMode, R, Min, Max);
            end;
            ClearEvent(Event);
          end;
        mbRightButton:
          begin
            OpenPopUp;
            ClearEvent(Event);
          end;
      end;
      CheckChgPos;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
       cmCntlChanged:
         begin
           if Event.InfoPtr <> Self then
           begin

           end;
         end;
       cmGetCntrlName:
         begin
           PString(Event.InfoPtr)^ := PWSColorSelEdDat(DataColorSel)^.IdColorSel;
         end;
       cmGetCntlType:
         begin
           ClearEvent(Event);
           TChildsForm(Event.InfoByte) := chd_ColorSelector;
         end;
    end;
  end;
end;

procedure TWSColorSel.Awaken;
var
  Parent : PView;
begin
  if (Restored) and (Self.Owner <> nil) then
  begin
    Parent := message(Self.Owner, evBroadCast, cmRestoreChild, Self);
    Restored := not (Parent <> nil);
  end;
end;

procedure TWSColorSel.CheckChgPos;
var
  R1, R2 : TRect;
begin
  Self.GetOldBounds(R1);
  Self.GetBounds(R2);
  if not R1.Equals(R2) then
    PWSFormDesign(Owner).Modif := True;
end;

procedure TWSColorSel.PropColorSelEditor;
var
  D : PWSColorSelEditor;
  R : TRect;
begin
  R.Assign(0, 0, 40, 12);
  D := TWSColorSelEditor.Init(R, 'TV ColorSel Prop. Editor', DataColorSel);
  D.Options := D.Options or ofCentered;
  if Application.ExecuteDialog(D, DataColorSel) = cmOk then
  begin
    message(Self.Owner, evBroadCast, cmCntlChanged, Self);
  end;
end;

procedure TWSColorSel.OpenPopUp;
var
  Res : Word;
  P : PWSColorSelEdDat;
begin
  P := PWSColorSelEdDat(DataColorSel);
  Res := OpenMenuPopUp(P^.IdColorSel, Self);
  case Res of
    cmPropChild:
      begin
        PropColorSelEditor;
      end;
    cmDelChild:
      begin
        if DeleteControl(P^.IdColorSel, Self) then
        begin

        end;
      end;
  end;
end;

procedure TWSColorSel.Store(var S : TStream);
var
  P : PWSColorSelEdDat;
begin
  inherited Store(S);
  P := PWSColorSelEdDat(DataColorSel);

  S.Write(P^.Indx, SizeOf(Integer));
  S.WriteStr(P^.IdColorSel);
  S.WriteStr(P^.hcName);
end;

function TWSColorSel.GetHCControl : PPairKey;
var
  P : PWSColorSelEdDat;
begin
  Result := nil;
  if Self.HelpCtx = hcNoContext then Exit;

  Memory.NewBuffer(Pointer(Result), SizeOf(TPairKey));
  P := PWSColorSelEdDat(DataColorSel);
  Result^.KeyStr := P.hcName;
  Result^.KeyCode:= Self.HelpCtx;
end;

function TWSColorSel.ControlCompile : PCntlCompileData;
var
  P       : PWSColorSelEdDat;
  R       : TRect;
  SRect   : shortString;
  SCreate : shortString;
  SInsert : ShortString;
  sShort  : ShortString;
  sConst  : ShortString;
  sVal    : shortString;
  A       : TArray<shortString>;
  I       : Integer;
  FormName: TWSFormName;
  TVRName : FNameStr;

begin
  FormName := PString(message(Self.Owner, evBroadCast, cmGetFormName, nil))^;
  TVRName  := PString(message(Self.Owner.Owner, evBroadCast, cmGetTVRName, nil))^;
  TVRName[Length(TVRName)] := 'R';

  P := PWSColorSelEdDat(DataColorSel);
  Memory.NewBuffer(Pointer(Result), SizeOf(TCntlCompileData));

  Result^.CntlCode := TCollection.Init(5, 2);
  Result^.IdControl:= P^.IdColorSel;
  Result^.CntlType := chd_ColorSelector;

  Result^.typeCast := P^.IdColorSel + ' := PColorSelector(view);';

  sConst := P^.IdColorSel + 'SelType';


  //Rectangle declaration
  Self.GetBounds(R);
  SRect   := '  ' + BuildStringRect(R);
  SCreate := '  ' + P^.IdColorSel + ' := TColorSelector.Init(R, ' + sConst + ');';
  SInsert := '  Insert(' +P^.IdColorSel + ');';


  //Code Insertion
  Result^.CntlCode.Insert(TStringLIne.Init(SRect));    //l1
  Result^.CntlCode.Insert(TStringLIne.Init(SCreate));  //l2

  A := BuildWinOptions(Self.Options, P^.IdColorSel);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    Result^.CntlCode.Insert(TStringLine.Init(sShort));
  end;
  setLength(A, 0);
  sShort:= BuildWinGrow(Self.GrowMode, P^.IdColorSel);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));
  sShort:= BuildWinDrag(Self.DragMode, P^.IdColorSel);
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  DRIVERS.ValToshort(sVal, Self.Color);
  sShort := '  ' + P^.IdColorSel + '.Color := ' + sVal + ';';
  Result^.CntlCode.Insert(TStringLine.Init(sShort));

  sShort := #39+FormName + '.' + P^.IdColorSel+#39;
  SCreate:= '// ' + P^.IdColorSel + ' := PColorSelector(RezFile.Get(' + sShort + '));';
  sShort := '// *** ' + P^.IdColorSel + ' from resource file "' + TVRName +'" ***';
  Result^.CntlCode.Insert(TStringLIne.Init(''));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + sShort));
  Result^.CntlCode.Insert(TStringLIne.Init('  ' + SCreate));

  //insert control
  Result^.CntlCode.Insert(TStringLIne.Init(SInsert));  //l4
  Result^.CntlCode.Insert(TStringLIne.Init(''));       //l5


  Result^.Instance := TColorSelector.Init(R, Self.SelType);
  PColorSelector(Result^.Instance).Options := Self.Options;
  PColorSelector(Result^.Instance).GrowMode:= Self.GrowMode;
  PColorSelector(Result^.Instance).DragMode:= Self.DragMode;
  PColorSelector(Result^.Instance).HelpCtx := Self.HelpCtx;
  PColorSelector(Result^.Instance).Color   := Self.Color;


  Result^.hcName  := P^.hcName;
  Result^.hcValue := Self.HelpCtx;

  sShort := '';
  case Self.SelType of
    csBackground: sShort := 'csBackground';
    csForeground: sShort := 'csForeground';
  end;

  if sShort <> '' then
  begin
    sShort := '  ' + sConst + ' : TColorSel = ' + sShort + ';';
    Result^.addConst := sShort;
  end
  else
    Result^.addConst := '';


  Result^.ListEvBCast := TCollection.Init(3, 1);
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReceivedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmReleasedFocus'));
  Result^.ListEvBCast.Insert(TStringLine.Init('cmColorChanged'));

  //**** Data that do not apply to this control ****
  Result^.VS         := nil;
  Result^.IdVS       := '';
  Result^.TypeCastVS := '';
  Result^.HS         := nil;
  Result^.IdHS       := '';
  Result^.TypeCastHS := '';
  Result^.Link       := nil;
  Result^.IdLink     := '';
  Result^.cmName     := 'cmValid';
  Result^.cmValue    := cmValid;
  Result^.LinkType   := chd_reserved;
  Result^.RecCntl    := '';
  Result^.RecVal     := '';
  Result^.WngCMD     := '';
  //Result^.addConst   := '';
  Result^.ClassDone  := '';
  Result^.PublicVar  := '';
  Result^.PublicDone := '';
  Result^.PublicLoad := '';
  Result^.LocalVar   := '';
  Result^.IdOLineNode:= '';
  Result^.addCmd     := Result^.cmValue <> cmValid;
  Result^.RecordList := nil;
  Result^.WSParams   := nil;
  Result^.WSRecDat   := nil;
  Result^.RezOLNode  := nil;
end;


//****************

procedure InitListControls;
var
  I : Integer;
  P : PWSFormChilds;
begin
  ListCntl := TCollection.Init(20, 5);
  for I:=0 to CountCntlForm-1 do
  begin
    P := TWSFormChilds.Init(CPairCntlsForm[I]);
    ListCntl.Insert(P);
  end;
end;

procedure CreatemenuPopUp;
begin
  ACntlMenu := NewMenu(NewItem('Control ', '', kbNoKey, cmControlCmd, hcNoContext,
                       NewLine(
                       NewItem('~P~roperties ', '', kbNoKey, cmPropChild, hcPropChild,
                       NewItem('~D~elete ', '', kbNoKey, cmDelChild, hcDelChild,
                       nil)))));

  ACntlMenu^.Items^.Disabled := True;
  ACntlMenu^.Default := ACntlMenu^.Items^.Next^.Next;
end;


initialization
  InitListControls;
  CreatemenuPopUp;

finalization
  ListCntl.Done;
  DisposeMenu(ACntlMenu);


end.
