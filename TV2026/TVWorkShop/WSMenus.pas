unit WSMenus;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses System.SysUtils, Objects, Drivers, Memory, Views, Menus, Dialogs, App,
  MsgBox, Validate, OUTLINE, WSGlobals, WSDefs;

type
  TCanCmd = (cc_nothing, cc_submenu, cc_line, cc_item, cc_Error);
  TEditMenuError = (eme_nothing, eme_menuId, eme_name, eme_hcconst,
    eme_cmdconst, eme_line, eme_StLineId, eme_poserrStLine, eme_cmdconststline);

  TRangeValidatorConstMenu = class;
  TKeyBox = class;
  TWSOutLineMenu = class;
  TWSDlgCreateMenu = class;
  TWSMenuItem = class;
  TWSKeyCode = class;

  PRangeValidatorConstMenu = TRangeValidatorConstMenu;
  PKeyBox = TKeyBox;
  PWSOutLineMenu = TWSOutLineMenu;
  PWSDlgCreateMenu = TWSDlgCreateMenu;
  PWSMenuItem = TWSMenuItem;
  PWSKeyCode = TWSKeyCode;

  TRangeValidatorConstMenu = class(TRangeValidator)
    VExcept: Longint;
    constructor Init(AMin, AMax, AExcept: Longint); reintroduce;
    constructor Load(var S: TStream); override;
    function IsValid(const S: shortstring): Boolean; override;
    procedure Store(var S: TStream); override;
  end;

  TKeyBox = class(TListBox)
    function GetText(Item: Integer; MaxLen: Integer): shortstring; override;
    procedure HandleEvent(var Event: TEvent); override;
  end;

  TWSOutLineMenu = class(TOutline)
    function GetPalette: PPalette; override;
    procedure Draw; override;
  end;

  TWSDlgCreateMenu = class(TDialog)
    MenuTree: PWSOutLineMenu;
    MenuId: PInputLine;
    NameMenu: PInputLine;
    NameHCConst: PInputLine;
    ValueHCConst: PInputLine;
    NameCmdConst: PInputLine;
    ValueCmdConst: PInputLine;
    KeyBox: PKeyBox;
    BAdd: PButton;
    BAddLine: PButton;
    BDelete: PButton;
    BEdit: PButton;

    RootMenu: PNode;
    ListKeyPair: PCollection;
    ListMenuItems: PCollection;
    EdMenuItem: PWSMenuItem;
    CanCmd: TCanCmd;
    EditMenuErr: TEditMenuError;
    Modified: Boolean;
    constructor Init(ATitle: wsShort); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function DataSize: DWord; override;
  private
    function CheckDataEnter(Command: Word): Boolean;
    function CheckCanEdit: Boolean;
    procedure AddMenu;
    procedure DeleteMenu;
    procedure SaveChanges;
    procedure PutDataToEdit;
    function CreateMenuItem(const hc, cmd: Word): TMenuItem;
    procedure ClearData;
  end;

  TWSMenuItem = class(TVObject)
    IsSubMenu: Boolean;
    IsLine: Boolean;
    Item: TMenuItem;
    Childs: PCollection;
    Next: TWSMenuItem;
    IndexKey: Integer;
    Node: PNode;
    Parent: PNode;
    CanCmd: TCanCmd;
    cmName: TcmName;
    hcName: ThcName;

    MenuItem: PMenuItem;
    Menu: PMenu;
    constructor Init(const AItem: TMenuItem; const AParent, ANode: PNode;
      const ACanCmd: TCanCmd; const AcmName, AhcName: shortstring);
      reintroduce; overload;
    constructor Init(const P: PWSMenuItem; const AParent: PNode;
      const AMenuTree: PWSOutLineMenu); reintroduce; overload;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Store(var S: TStream); override;
    function CreateMenuItem(const Prev: PMenuItem): PMenuItem;
    function CompileMenuItem(const Prev: PMenuItem;
                             AColl : PCollection;
                             var sLine: shortString): PMenuItem;
    procedure GetHC(var HC : TPairArray);
  end;

  TWSKeyCode = class(TVObject)
    PairKey: TPairKey;
    constructor Init(APairKey: TPairKey); reintroduce;
    destructor Done; override;
  end;

const
  IdMenuBar: shortstring = 'MenuBar';

procedure EditError(Ed: TEditMenuError);

implementation

uses WSStatusLine;

const
  // COutlineViewer  : shortString = #6#7#8#8;
  // 1  2 3  4  5  6  7  8  9
  CWSOutline: shortstring = #9#10#11#11;

procedure EditError(Ed: TEditMenuError);
var
  L: array [0 .. 3] of NativeInt;
  P: Pointer;
  Msg: shortstring;
begin
  P := nil;
  Msg := '';
  case Ed of
    eme_nothing:
      begin

      end;
    eme_menuId:
      begin
        Msg := 'To perform any action, the MenuBar identifier cannot be null.'
      end;
    eme_StLineId:
      begin
        Msg := 'To perform any action, the Status Line identifier cannot be null.';
      end;
    eme_name:
      begin
        Msg := 'Invalid or null identifier name.';
      end;
    eme_poserrStLine:
      begin
        Msg := 'To enter a status key, you must be positioned at or within a ' +
          'status definition.';
      end;
    eme_hcconst:
      begin
        Msg := 'Error in the help context constant. The name must ' +
          'begin with "hc" followed by a valid name. ' +
          'It is recommended to use values in the range %d – %d, or zero ' +
          'if it is "hcNoContext"';
        L[0] := NativeInt(hcOwner) + 1;
        L[1] := NativeInt(65535);
        P := @L;
      end;
    eme_cmdconst:
      begin
        Msg := 'Error in the command definition constant. ' +
          'The constant name must begin with "cm" followed by a valid name. ' +
          'It is recommended to use values in the range %d – %d, or zero ' +
          'if it is "cmValid"';
        L[0] := NativeInt(cmOwner) + 1;
        L[1] := NativeInt(65535);
        P := @L;
      end;
    eme_cmdconststline:
      begin
        Msg := 'A Status Key must contain a constant command that ' +
          'begins with "cm" followed by a valid name; its value must fall ' +
          'within the range of %d–%d. "cmValid" with a value of zero ' +
          'is not valid.';
        L[0] := NativeInt(cmOwner) + 1;
        L[1] := NativeInt(65535);
        P := @L;
      end;
    eme_line:
      begin
        Msg := 'Invalid position for inserting a separator line. ' +
          'Cannot be positioned on the "MenuBar" or any of its menus';
      end;
  end;
  if Msg <> '' then
    MsgBox.MessageBox(Msg, P, mfError + mfOKButton);
end;

{ TRangeValidatorConstMenu }
constructor TRangeValidatorConstMenu.Init(AMin, AMax, AExcept: Longint);
begin
  inherited Init(AMin, AMax);
  VExcept := AExcept;
end;

constructor TRangeValidatorConstMenu.Load(var S: TStream);
begin
  inherited Load(S);
  S.Read(VExcept, SizeOf(Longint));
end;

function TRangeValidatorConstMenu.IsValid(const S: shortstring): Boolean;
var
  Value: Longint;
  Code: Integer;
begin
  Result := inherited IsValid(S);
  if not Result then
  begin
    Val(String(S), Value, Code);
    { Cast temporal a string nativo para la rutina intrínseca Val }
    Result := (Code = 0) and (Value = VExcept);
  end;
end;

procedure TRangeValidatorConstMenu.Store(var S: TStream);
begin
  inherited Store(S);
  S.Write(VExcept, SizeOf(Longint));
end;

{ TKeyBox }

function TKeyBox.GetText(Item: Integer; MaxLen: Integer): shortstring;
var
  P: PWSKeyCode;
begin
  if Item < List.Count then
  begin
    P := PWSKeyCode(List.At(Item));
    Result := P.PairKey.KeyStr;
  end
  else
    Result := '';
end;

procedure TKeyBox.HandleEvent(var Event: TEvent);
var
  Indx: Integer;
  AEv: TEvent;
begin
  AEv := Event;
  inherited HandleEvent(Event);
  if (AEv.What = evKeyDown) and GetState(sfSelected) then
  begin
    if (AEv.KeyCode <> $3800) and (AEv.KeyCode <> $1D00) then
    begin
      Indx := IndexOfKeyPair(AEv.KeyCode);
      FocusItem(Indx);
    end;
  end;
end;

{ TWSOutLineMenu }

function TWSOutLineMenu.GetPalette: PPalette;
const
  P: Pointer = @CWSOutline;
begin
  Result := P;
end;

procedure TWSOutLineMenu.Draw;

  function getLocalColor(cLo, cHi: Byte): TWord;

  begin

    Result.WordLo := cLo;
    Result.WordHi := cHi;
  end;

var

  RDataTest: TDataFarDTL;
  C1, C2: Byte;
begin
  C1 := getTextAttribute(TCRTCOLOR.crtcl_Yellow, TCRTCOLOR.crtcl_LightGray);
  C2 := getTextAttribute(TCRTCOLOR.crtcl_Black, TCRTCOLOR.crtcl_LightGray);

  RDataTest.pSelf := Self;
  RDataTest.EndLine := Delta.Y + Size.Y;
  // RDataTest.NrmColor:= GetColor($0401);   //$0401  //2A-28hex

  RDataTest.FocColor := GetColor($0203); // $0202
  RDataTest.SelColor := GetColor($0303); // $0303
  RDataTest.I := Delta.Y - 1;

  RDataTest.NrmColor := Word(getLocalColor(C2, C1));

  { Ejecutamos el recorrido pasando la dirección de nuestra rutina adaptada }
  Iterate(@DrawTreeLoop, @RDataTest, True);

  { Limpieza visual de las líneas inferiores vacías en la consola }
  MoveChar(RDataTest.B, ' ', TWord(RDataTest.NrmColor).WordLo, Size.X);
  if (RDataTest.I + 1 - Delta.Y) < Size.Y then
  begin
    WriteLine(0, RDataTest.I + 1 - Delta.Y, Size.X,
      Size.Y - (RDataTest.I + 1 - Delta.Y), RDataTest.B);
  end;
end;

{ TWSDlgCreateMenu }

constructor TWSDlgCreateMenu.Init(ATitle: wsShort);
var
  R: Trect;
  P: PView;
  HS, VS: PScrollBar;
  FilterVal: PFilterValidator;
  I, Y: Integer;
begin
  if ATitle = '' then
    ATitle := 'TV Menu Design';
  R.Assign(0, 0, 60, 26);
  inherited Init(R, ATitle);
  Options := Options or ofCentered;

  Y := 2;
  R.Assign(2, Y, 30, Y + 1);
  P := TInputLine.Init(R, 16);
  Insert(P);
  FilterVal := TFilterValidator.Init(['-', '_', 'A' .. 'Z', 'a' .. 'z',
    '0' .. '9']);
  MenuId := PInputLine(P);
  MenuId.Validator := FilterVal; // Lo acoplamos al InputLine
  R.Assign(3, Y - 1, 24, Y);
  P := TLabel.Init(R, '~M~enu Bar String Id:', MenuId);
  Insert(P);

  MenuId.Options := MenuId.Options or ofFramed;

  Y := 5;
  R.Assign(2, Y, 30, Y + 1);
  P := TInputLine.Init(R, 30);
  Insert(P);
  FilterVal := TFilterValidator.Init(['-', '_', 'A' .. 'Z', 'a' .. 'z',
    '0' .. '9', '~', ' ', '.']);
  NameMenu := PInputLine(P);
  NameMenu.Validator := FilterVal; // Lo acoplamos al InputLine
  R.Assign(3, Y - 1, 15, Y);
  P := TLabel.Init(R, 'Me~n~u Name:', NameMenu);
  Insert(P);
  NameMenu.Options := NameMenu.Options or ofFramed;

  Y := 8;
  R.Assign(2, Y, 22, Y + 1);
  P := TInputLine.Init(R, 30);
  Insert(P);
  NameHCConst := PInputLine(P);
  FilterVal := TFilterValidator.Init(['-', '_', 'A' .. 'Z', 'a' .. 'z',
    '0' .. '9', '.']);
  NameHCConst.Validator := FilterVal;
  NameHCConst.ChangeDataInput('hcNoContext');
  NameHCConst.Options := NameHCConst.Options or ofFramed;
  R.Assign(23, Y, 30, Y + 1);
  P := TInputLine.Init(R, 5);
  Insert(P);
  ValueHCConst := PInputLine(P);
  FilterVal := TRangeValidatorConstMenu.Init(1, 65535, 0);
  ValueHCConst.Validator := FilterVal;
  ValueHCConst.ChangeDataInput('0');
  R.Assign(3, Y - 1, 29, Y);
  P := TLabel.Init(R, '~H~elpCtx Const Name & Val:', ValueHCConst);
  Insert(P);
  ValueHCConst.Options := ValueHCConst.Options or ofFramed;

  Y := 11;
  R.Assign(2, Y, 22, Y + 1);
  P := TInputLine.Init(R, 30);
  Insert(P);
  NameCmdConst := PInputLine(P);
  FilterVal := TFilterValidator.Init(['-', '_', 'A' .. 'Z', 'a' .. 'z',
    '0' .. '9', '.']);
  NameCmdConst.Validator := FilterVal;
  NameCmdConst.ChangeDataInput('cmValid');
  NameCmdConst.Options := NameCmdConst.Options or ofFramed;

  R.Assign(23, Y, 30, Y + 1);
  P := TInputLine.Init(R, 5);
  Insert(P);
  ValueCmdConst := PInputLine(P);
  FilterVal := TRangeValidatorConstMenu.Init(1, 65535, 0);
  ValueCmdConst.Validator := FilterVal;
  ValueCmdConst.ChangeDataInput('0');
  R.Assign(3, Y - 1, 29, Y);
  P := TLabel.Init(R, '~C~ommand Const Name & Val:', ValueCmdConst);
  Insert(P);
  ValueCmdConst.Options := ValueCmdConst.Options or ofFramed;

  ListKeyPair := TCollection.Init(10, 5);
  for I := 0 to CountPairKey - 1 do
    ListKeyPair.Insert(TWSKeyCode.Init(CPairKey[I]));

  Y := 14;
  R.Assign(16, Y, 17, Y + 7);
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(2, Y, 16, Y + 7);
  KeyBox := TKeyBox.Init(R, 1, VS);
  Insert(KeyBox);
  KeyBox.NewList(ListKeyPair);
  KeyBox.SetRange(ListKeyPair.Count);

  R.Assign(3, Y - 1, 13, Y);
  P := TLabel.Init(R, 'Cmd ~K~ey:', KeyBox);
  Insert(P);
  KeyBox.Options := KeyBox.Options or ofFramed;

  Y := 14;
  R.Assign(17, Y, 30, Y + 2);
  BAdd := TButton.Init(R, '~A~dd Menu', cmAddMenu, bfNormal);
  Insert(BAdd);

  Y := Y + 2;
  R.Assign(17, Y, 30, Y + 2);
  BAddLine := TButton.Init(R, 'Add ~L~ine', cmAddLineMenu, bfNormal);
  Insert(BAddLine);

  Y := Y + 2;
  R.Assign(17, Y, 30, Y + 2);
  BEdit := TButton.Init(R, '~E~dit Menu', cmEditMenu, bfNormal);
  Insert(BEdit);

  Y := Y + 2;
  R.Assign(17, Y, 30, Y + 2);
  BDelete := TButton.Init(R, '~D~el Menu', cmDeleteMenu, bfNormal);
  Insert(BDelete);

  RootMenu := NewNode(IdMenuBar, nil, nil);

  R.Assign(59, 1, 60, 25);
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(32, 25, 59, 26);
  HS := TScrollBar.Init(R);
  Insert(HS);

  R.Assign(32, 1, 59, 25);
  MenuTree := TWSOutLineMenu.Init(R, HS, VS, RootMenu);
  MenuTree.Options := MenuTree.Options or ofFramed;
  Insert(MenuTree);

  R.Assign(4, 23, 14, 25);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(16, 23, 26, 25);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  ListMenuItems := TCollection.Init(5, 1);
  RootMenu^.Data := ListMenuItems;
  EdMenuItem := nil;
  CanCmd := TCanCmd.cc_nothing;
  EditMenuErr := TEditMenuError.eme_nothing;
  Modified := False;
end;

destructor TWSDlgCreateMenu.Done;
begin
  KeyBox.NewList(nil);
  if ListMenuItems <> nil then
    ListMenuItems.Done;
  inherited Done;
end;

function TWSDlgCreateMenu.Valid(Command: Word): Boolean;
var
  Msg: shortstring;
  Res: Word;
begin
  Result := True;
  if (Command = cmValid) then
    Exit;

  if Command = cmCancel then
  begin
    if EdMenuItem <> nil then
    begin
      Result := False;
      EdMenuItem := nil;
      ClearData;
    end
    else if Modified then
    begin
      Msg := 'There are changes to the menu bar. Do you want to save them?';
      Res := MessageBox(Msg, nil, mfConfirmation + mfYesNoCancel);
      case Res of
        cmCancel:
          begin
            Result := False;
          end;
        cmNo:
          begin

          end;
        cmYes:
          begin

          end;
      end;
    end;
  end;
end;

procedure TWSDlgCreateMenu.HandleEvent(var Event: TEvent);
var
  sId: shortstring;
  KCode: Word;
  Indx: Integer;
begin
  if Event.What = evKeyDown then
  begin
    if KeyBox.GetState(sfSelected) then
    begin
      Indx := IndexOfKeyPair(Event.KeyCode);
      if Indx > 0 then
      begin
        KeyBox.HandleEvent(Event);
        ClearEvent(Event);
      end;
    end;

    if Event.KeyCode = kbEsc then
      ClearEvent(Event);
  end
  else if Event.What = evCommand then
  begin
    if KeyBox.GetState(sfSelected) then
    begin
      KCode := ConvertReservedCmdtoKey(Event.Command);
      if KCode <> kbNoKey then
      begin
        Event.What := evKeyDown;
        Event.KeyCode := KCode;
        KeyBox.HandleEvent(Event);
        ClearEvent(Event);
      end;
    end;
  end;

  inherited HandleEvent(Event);
  MenuId.GetData(sId);
  if RootMenu^.Text^ <> sId then
  begin
    if Length(RootMenu^.Text^) >= Length(sId) then
      RootMenu^.Text^ := sId
    else
    begin
      Objects.DisposeStr(RootMenu^.Text);
      RootMenu^.Text := Objects.NewStr(sId);
    end;
  end;
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmAddMenu:
        begin
          if CheckDataEnter(cmAddMenu) then
          begin
            if EdMenuItem = nil then
              AddMenu
            else
              SaveChanges;
          end
          else
          begin
            if EdMenuItem <> nil then
            begin
              EdMenuItem := nil;
              ClearData;
            end;
          end;
          ClearEvent(Event);
        end;
      cmAddLineMenu:
        begin
          if EdMenuItem = nil then
          begin
            if CheckDataEnter(cmAddLineMenu) then
            begin
              AddMenu;
            end;
          end
          else
          begin
            sId := 'A separator cannot be added while editing a menu item.';
            MessageBox(sId, nil, mfInformation + mfOKButton);
          end;
          ClearEvent(Event);
        end;
      cmDeleteMenu:
        begin
          DeleteMenu;
          ClearEvent(Event);
        end;
      cmEditMenu:
        begin
          if CheckCanEdit then
          begin
            PutDataToEdit;
          end;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSDlgCreateMenu.GetData(var Rec);
var
  Data: TWSProj absolute Rec;
begin
  Data.IdMenuBar := MenuId.GetDataInput;
  if Data.MenuList <> nil then
    Data.MenuList.Done;
  Data.MenuList := ListMenuItems;
  ListMenuItems := nil;
  Data.Changed := True;
  Data.MenuFoc := MenuTree.Foc;
end;

procedure TWSDlgCreateMenu.SetData(var Rec);
var
  Data: TWSProj absolute Rec;
  I: Integer;
  P, P1: PWSMenuItem;
  Root: PNode;
begin
  if Data.IdMenuBar = '' then
    MenuId.ChangeDataInput(IdMenuBar)
  else
    MenuId.ChangeDataInput(Data.IdMenuBar);

  if Data.MenuList <> nil then
  begin
    Root := MenuTree.GetRoot;
    Objects.DisposeStr(Root^.Text);
    Root^.Text := Objects.NewStr(Data.IdMenuBar, False);

    Root := MenuTree.GetRoot;
    for I := 0 to Data.MenuList.Count - 1 do
    begin
      P := Data.MenuList.At(I);
      P1 := TWSMenuItem.Init(P, Root, MenuTree);
      ListMenuItems.Insert(P1);
    end;
    if Data.MenuFoc > -1 then
      MenuTree.Focused(Data.MenuFoc);
    MenuTree.Update;
  end;
end;

function TWSDlgCreateMenu.DataSize: DWord;
begin
  Result := SizeOf(TCollection) + 17; // SizeOf(String[16]);
end;
{ private }

function TWSDlgCreateMenu.CheckDataEnter(Command: Word): Boolean;
type
  THCCMD = (hccmd_null, hccmd_ok, hccmd_error, hccmd_error_no_show);

var
  RHC, RCM: THCCMD;
  Msg: shortstring;
  L: array [0 .. 1] of NativeInt;
  Istrkey: Integer;
  IValKey: Integer;
  Res: Boolean;
  S1, S2: shortstring;
  Value: Word;

  function CheckHelpCtx: THCCMD;
  begin
    Result := hccmd_null;
    S1 := NameHCConst.GetDataInput;
    S2 := ValueHCConst.GetDataInput;
    Res := CheckHCNOCONTEXT(S1, S2);
    if not Res then
    begin
      Result := hccmd_error;
      Res := shortToVal(S2, Value);
      Res := ValueHCConst.Validator.IsValid(S2) and Res;
      if Res then
      begin
        S2 := strUpper(Copy(S1, 1, 2));
        Res := (S2 = 'HC') and (strUpper(S1) <> 'HCNOCONTEXT') and
          (Length(S1) > 2);
        if Res then
        begin
          Istrkey := IndexOfHCPair(S1);
          IValKey := IndexOfHCPair(Value);
          Res := (Istrkey = -1) and (IValKey = -1);
          if Res then
            Result := hccmd_ok
          else
          begin
            Msg := 'The value and/or name of the help context constant is already '
              + 'reserved with the following parameters: "%s = %d". ' +
              'Press "Yes" to use it, or "No" to change it.';

            if Istrkey > -1 then
              IValKey := Istrkey;

            L[0] := NativeInt(@CPairHCCode[IValKey].KeyStr);
            L[1] := NativeInt(CPairHCCode[IValKey].KeyCode);
            Value := MsgBox.MessageBox(Msg, @L, mfInformation + mfYesButton +
              mfNoButton);
            if Value = cmYes then
            begin
              S1 := CPairHCCode[IValKey].KeyStr;
              ValToshort(S2, CPairHCCode[IValKey].KeyCode);
              Self.NameHCConst.ChangeDataInput(S1);
              Self.ValueHCConst.ChangeDataInput(S2);
              Result := hccmd_ok;
            end
            else
              Result := hccmd_error_no_show;
          end;
        end;
      end;
    end;
  end;

  function CheckCommand: THCCMD;
  begin
    Result := hccmd_null;
    S1 := NameCmdConst.GetDataInput;
    S2 := ValueCmdConst.GetDataInput;
    Res := CheckCMVALID(S1, S2);
    if not Res then
    begin
      Result := hccmd_error;
      Res := shortToVal(S2, Value);
      Res := ValueCmdConst.Validator.IsValid(S2) and Res;
      if Res then
      begin
        S2 := strUpper(Copy(S1, 1, 2));
        Res := (S2 = 'CM') and (strUpper(S1) <> 'CMVALID') and (Length(S1) > 2);
        if Res then
        begin
          Istrkey := IndexOfCMDPair(S1);
          IValKey := IndexOfCMDPair(Value);
          Res := (Istrkey = -1) and (IValKey = -1);
          if Res then
            Result := hccmd_ok
          else
          begin
            Msg := 'The value and/or name of the command constant is already reserved '
              + 'with the following parameters: "%s = %d". ' +
              'Press "Yes" to use it, or "No" to change it.';

            if Istrkey > -1 then
              IValKey := Istrkey;

            L[0] := NativeInt(@CPairCMDCode[IValKey].KeyStr);
            L[1] := NativeInt(CPairCMDCode[IValKey].KeyCode);
            Value := MsgBox.MessageBox(Msg, @L, mfInformation + mfYesButton +
              mfNoButton);
            if Value = cmYes then
            begin
              S1 := CPairCMDCode[IValKey].KeyStr;
              ValToshort(S2, CPairCMDCode[IValKey].KeyCode);
              NameCmdConst.ChangeDataInput(S1);
              ValueCmdConst.ChangeDataInput(S2);
              Result := hccmd_ok;
            end
            else
              Result := hccmd_error_no_show;
          end;
        end;
      end;
    end;
  end;

begin
  CanCmd := cc_nothing;
  EditMenuErr := eme_nothing;
  RHC := hccmd_null;
  RCM := hccmd_null;

  Result := Length(MenuId.GetDataInput) > 0;
  if not Result then
    EditMenuErr := eme_menuId
  else
  begin
    Result := Length(NameMenu.GetDataInput) > 0;
    if not Result then
      EditMenuErr := eme_name
      // sólo puede insertar línea si está localizada dentro de un submenu
    else
    begin
      RHC := CheckHelpCtx;
      if RHC = hccmd_error then
        EditMenuErr := eme_hcconst
      else
      begin
        RCM := CheckCommand;
        if RCM = hccmd_error then
          EditMenuErr := eme_cmdconst;
      end;
    end;
  end;

  CanCmd := cc_nothing;
  case Command of
    cmAddMenu:
      begin
        Result := EditMenuErr = eme_nothing;
        if Result then
        begin
          if (RHC in [hccmd_null, hccmd_ok]) and (RCM = hccmd_null) then
            CanCmd := cc_submenu
          else if (RHC in [hccmd_null, hccmd_ok]) and (RCM = hccmd_ok) then
            CanCmd := cc_item
        end
        else
        begin
          CanCmd := cc_Error;
        end;
      end;
    cmAddLineMenu:
      begin
        Result := EditMenuErr = eme_name;
        if Result then
          CanCmd := cc_line
        else
          CanCmd := cc_Error;
      end;
  end;
  if (CanCmd = cc_Error) then
    EditError(EditMenuErr)
  else if EdMenuItem <> nil then
  begin
    Msg := '';
    if (EdMenuItem.CanCmd = cc_submenu) and (CanCmd = cc_item) then
    begin
      Msg := 'A SubMenu cannot be converted into a Menu Item';
    end
    else if (EdMenuItem.CanCmd = cc_item) and (CanCmd = cc_submenu) then
    begin
      Msg := 'A Menu Item cannot be converted into a SubMenu';
    end;
    Result := Msg = '';
    if not Result then
    begin
      MsgBox.MessageBox(Msg, nil, mfError + MsgBox.mfOKButton);
    end;
  end;

end;

function TWSDlgCreateMenu.CheckCanEdit: Boolean;
var
  Root: PNode;
  NodeFoc: PNode;
  P1: PWSMenuItem;
  Msg: shortstring;
begin
  Msg := '';
  Root := MenuTree.GetRoot;
  NodeFoc := MenuTree.GetNode(MenuTree.Foc);
  Result := Root <> NodeFoc;
  if Result then
  begin
    P1 := PWSMenuItem(NodeFoc^.Data);
    Result := P1.CanCmd <> cc_line;
    if not Result then
    begin
      Msg := 'Separator lines cannot be edited.';
    end;
  end
  else
  begin
    Msg := 'The MenuBar identifier cannot be edited from here.';
  end;
  if Msg <> '' then
    MessageBox(Msg, nil, mfInformation + mfOKButton);
end;

procedure TWSDlgCreateMenu.AddMenu;
var
  cmd, hc: Word;

  procedure AddItem;
  var
    RItem: TMenuItem;
    P, P1: PWSMenuItem;
    Node: PNode;
    NodeFoc: PNode;
    NodePrev: PNode;
    Root: PNode;
    Child: PNode;
    Count: Integer;
    I: Integer;
    iPos: Integer;
    iInsert: Integer;
    sKey: shortstring;
  begin
    RItem := CreateMenuItem(hc, cmd);

    Root := MenuTree.GetRoot;
    Node := MenuTree.GetNode(MenuTree.Foc);
    NodeFoc := Node;

    P := TWSMenuItem.Init(RItem, nil, nil, CanCmd, NameCmdConst.GetDataInput,
      NameHCConst.GetDataInput);

    if Root = Node then
    begin
      ListMenuItems.Insert(P);
      P1 := nil;
    end
    else
    begin
      Root := Node;
      P1 := Root^.Data;
      if P1.Childs = nil then
        Root := P1.Parent;
    end;

    sKey := '';
    if P.IndexKey > 0 then
      sKey := '  ' + CPairKey[P.IndexKey].KeyStr;

    iInsert := -1;
    Node := NewNode(RItem.Name^ + sKey, nil, nil); // aqui
    P.Node := Node;
    P.Parent := Root;
    Node^.Data := P;
    if Root.ChildList = nil then
      Root.ChildList := Node
    else
    begin
      Count := MenuTree.GetNumChildren(Root);
      Child := nil;
      NodePrev := nil;
      for I := 0 to Count - 1 do
      begin
        Child := MenuTree.GetChild(Root, I);
        if NodeFoc = Child then
        begin
          NodeFoc := Child;
          if NodePrev = nil then
          begin
            iInsert := 0;
            Root.ChildList := Node;
            Node.Next := NodeFoc;
          end
          else
          begin
            NodePrev.Next := Node;
            Node.Next := NodeFoc;
            iInsert := I;
          end;
          Child := nil;
          Break;
        end
        else
          NodePrev := Child;
      end;
      if P1 <> nil then
        P1 := Root^.Data;
      if Child <> nil then
        Child.Next := Node;
    end;
    if (P1 <> nil) and (P1.Childs <> nil) then
    begin
      if iInsert = -1 then
        P1.Childs.Insert(P)
      else
        P1.Childs.AtInsert(iInsert, P);
    end;

    if P.CanCmd = cc_submenu then
    begin
      iPos := MenuTree.GetNode(Node);
      if iPos > -1 then
        MenuTree.Focused(iPos);
    end;
    MenuTree.Update;
    ClearData;
    Modified := True;
  end;

  function CanInsertSeparator: Boolean;
  var
    Root, NodeFoc: PNode;
    P1: PWSMenuItem;
  begin
    Root := MenuTree.GetRoot;
    NodeFoc := MenuTree.GetNode(MenuTree.Foc);
    Result := Root <> NodeFoc;
    if Result then
    begin
      P1 := PWSMenuItem(NodeFoc^.Data);
      Result := P1.Parent <> Root;
    end;
  end;

begin
  shortToVal(ValueHCConst.GetDataInput, hc);
  shortToVal(ValueCmdConst.GetDataInput, cmd);

  case Self.CanCmd of
    cc_submenu:
      begin
        AddItem;
      end;
    cc_line:
      begin
        if CanInsertSeparator then
          AddItem
        else
          EditError(eme_line);
      end;
    cc_item:
      begin
        AddItem;
      end;
  end;
end;

procedure TWSDlgCreateMenu.DeleteMenu;
var
  NodeFoc: PNode;
  NodePrev: PNode;
  Parent: PNode;
  Root: PNode;
  Child: PNode;
  Count: Integer;
  I: Integer;
  Msg: shortstring;
  P1: PWSMenuItem;
  iDel: Integer;
  iDelete: Integer;
  ParentL: PCollection;
  L: NativeInt;

  function MenuDelIsMenuBar: Integer;
  var
    J: Integer;
  begin
    Result := -1;
    for J := 0 to ListMenuItems.Count - 1 do
    begin
      if ListMenuItems.At(J) = P1 then
      begin
        Result := J;
        Break;
      end;
    end;
  end;

begin
  Msg := '';
  Root := MenuTree.GetRoot;
  NodeFoc := MenuTree.GetNode(MenuTree.Foc);
  if Root <> NodeFoc then
  begin
    P1 := PWSMenuItem(NodeFoc^.Data);
    Msg := 'Are you sure you want to delete the menu item "%s"?';
    L := NativeInt(NodeFoc^.Text);
    iDel := MessageBox(Msg, @L, mfConfirmation + mfYesButton + mfNoButton);
    if iDel = cmNo then
      Exit;

    Msg := '';
    iDel := MenuDelIsMenuBar;
    Parent := P1.Parent;

    Count := MenuTree.GetNumChildren(Parent);
    // Child    := nil;
    NodePrev := nil;
    iDelete := -1;
    for I := 0 to Count - 1 do
    begin
      Child := MenuTree.GetChild(Parent, I);
      if NodeFoc = Child then
      begin
        if NodePrev = nil then
        begin
          iDelete := 0;
        end
        else
        begin
          iDelete := I;
        end;
        Break;
      end
      else
        NodePrev := Child;
    end;
    if iDelete = 0 then
    begin
      Parent^.ChildList := NodeFoc^.Next;
    end
    else if iDelete > 0 then
    begin
      NodePrev^.Next := NodeFoc^.Next;
    end;
    if iDel = -1 then
    begin
      P1 := Parent^.Data; // PWSMenuItem Data
      P1.Childs.AtFree(iDelete);
    end
    else
    begin
      ParentL := Parent^.Data; // PCollection Data
      ParentL.AtFree(iDelete);
    end;
    NodeFoc^.Next := nil;
    DisposeNode(NodeFoc);
    iDel := MenuTree.Foc;
    Dec(iDel);
    if iDel = -1 then
      iDel := 0;
    MenuTree.Focused(iDel);
    MenuTree.Update;
    Modified := True;
  end
  else
  begin
    Msg := 'The menu bar identifier cannot be deleted.';
  end;
  if Msg <> '' then
    MessageBox(Msg, nil, mfInformation + mfNoButton);
end;

procedure TWSDlgCreateMenu.SaveChanges;
var
  cmd, hc: Word;
  RItem: TMenuItem;
  sKey: shortstring;
begin
  shortToVal(ValueHCConst.GetDataInput, hc);
  shortToVal(ValueCmdConst.GetDataInput, cmd);

  RItem := CreateMenuItem(hc, cmd);

  DisposeStr(EdMenuItem.Item.Name);
  DisposeStr(EdMenuItem.Item.Param);

  EdMenuItem.Item.Name := RItem.Name;
  EdMenuItem.Item.Command := RItem.Command;
  EdMenuItem.Item.Disabled := RItem.Disabled;
  EdMenuItem.Item.KeyCode := RItem.KeyCode;
  EdMenuItem.Item.HelpCtx := RItem.HelpCtx;
  EdMenuItem.Item.Param := RItem.Param;

  EdMenuItem.IndexKey := 0;
  if (not EdMenuItem.IsSubMenu) and (not EdMenuItem.IsLine) then
    EdMenuItem.IndexKey := IndexOfKeyPair(EdMenuItem.Item.KeyCode);

  sKey := '';
  if EdMenuItem.IndexKey > 0 then
    sKey := '  ' + CPairKey[EdMenuItem.IndexKey].KeyStr;

  EdMenuItem.cmName := NameCmdConst.GetDataInput;
  EdMenuItem.hcName := NameHCConst.GetDataInput;
  Objects.DisposeStr(EdMenuItem.Node^.Text);
  EdMenuItem.Node^.Text := Objects.NewStr(NameMenu.GetDataInput + sKey);

  EdMenuItem := nil;
  ClearData;
  Modified := True;
end;

procedure TWSDlgCreateMenu.PutDataToEdit;
var
  NodeFoc: PNode;
  S: shortstring;
begin
  NodeFoc := MenuTree.GetNode(MenuTree.Foc);
  EdMenuItem := NodeFoc.Data;
  NameMenu.ChangeDataInput(EdMenuItem.Item.Name^);

  NameHCConst.ChangeDataInput(EdMenuItem.hcName);
  ValToshort(S, EdMenuItem.Item.HelpCtx);
  ValueHCConst.ChangeDataInput(S);

  NameCmdConst.ChangeDataInput(EdMenuItem.cmName);
  ValToshort(S, EdMenuItem.Item.Command);
  Self.ValueCmdConst.ChangeDataInput(S);

  KeyBox.FocusItem(EdMenuItem.IndexKey);

  NameMenu.Select;
end;

function TWSDlgCreateMenu.CreateMenuItem(const hc, cmd: Word): TMenuItem;
var
  pKey: PWSKeyCode;
begin
  FillChar(Result, SizeOf(TMenuItem), 0);
  pKey := KeyBox.List.At(KeyBox.Focused);

  if CanCmd <> cc_line then
    Result.Name := Objects.NewStr(NameMenu.GetDataInput, False)
  else
    Result.Name := Objects.NewStr(' -- LINE -- ', False);
  Result.Command := cmd;
  Result.HelpCtx := hc;
  Result.KeyCode := pKey.PairKey.KeyCode;

  if Result.KeyCode = kbNoKey then
    Result.Param := nil
  else
    Result.Param := Objects.NewStr(pKey.PairKey.KeyStr, False);
end;

procedure TWSDlgCreateMenu.ClearData;
begin
  NameMenu.ChangeDataInput('');
  NameHCConst.ChangeDataInput('hcNoContext');
  ValueHCConst.ChangeDataInput('0');
  NameCmdConst.ChangeDataInput('cmValid');
  ValueCmdConst.ChangeDataInput('0');
  KeyBox.FocusItem(0);
  NameMenu.Select;
end;

{ TWSMenuItem }

constructor TWSMenuItem.Init(const AItem: TMenuItem;
  const AParent, ANode: PNode; const ACanCmd: TCanCmd;
  const AcmName, AhcName: shortstring);
begin
  inherited Init;
  Childs := nil;
  IsSubMenu := False;
  IsLine := False;
  CanCmd := ACanCmd;
  Node := ANode;
  Parent := AParent;
  Item := AItem;
  cmName := AcmName;
  hcName := AhcName;
  case CanCmd of
    cc_submenu:
      IsSubMenu := True;
    cc_line:
      IsLine := True;
  end;

  if IsSubMenu then
    Childs := TCollection.Init(5, 1);
  Next := nil;
  IndexKey := 0;
  if (not IsSubMenu) and (not IsLine) then
    IndexKey := IndexOfKeyPair(Item.KeyCode);

  MenuItem := nil;
  Menu := nil;
end;

constructor TWSMenuItem.Init(const P: PWSMenuItem; const AParent: PNode;
  const AMenuTree: PWSOutLineMenu);
var
  Pa, Pb: PWSMenuItem;
  I, Count: Integer;
  AChild: PNode;
  sKey: shortstring;
begin
  inherited Init;
  Next := nil;
  Childs := nil;
  CanCmd := P.CanCmd;;
  IsSubMenu := P.IsSubMenu;
  IsLine := P.IsLine;
  cmName := P.cmName;
  hcName := P.hcName;
  IndexKey := P.IndexKey;

  Item.Name := NewStr(P.Item.Name^, False);

  if P.Item.Param <> nil then
    Item.Param := NewStr(P.Item.Param^, False)
  else
    Item.Param := nil;

  Item.Command := P.Item.Command;
  Item.Disabled := P.Item.Disabled;
  Item.KeyCode := P.Item.KeyCode;
  Item.HelpCtx := P.Item.HelpCtx;

  sKey := '';
  if IndexKey > 0 then
    sKey := '  ' + CPairKey[IndexKey].KeyStr;

  Node := NewNode(Item.Name^ + sKey, nil, nil); // aqui
  Parent := AParent;
  Node^.Data := Self;

  if (Parent.ChildList = nil) and (IsSubMenu) then
    Parent.ChildList := Node
  else
  begin
    Count := AMenuTree.GetNumChildren(Parent);
    AChild := nil;
    for I := 0 to Count - 1 do
      AChild := AMenuTree.GetChild(Parent, I);

    if AChild <> nil then
      AChild.Next := Node
    else
      Parent.ChildList := Node;
  end;

  if P.Childs <> nil then
  begin
    Childs := TCollection.Init(5, 1);
    for I := 0 to P.Childs.Count - 1 do
    begin
      Pa := P.Childs.At(I);
      Pb := TWSMenuItem.Init(Pa, Node, AMenuTree);
      Childs.Insert(Pb);
    end;
  end;

  MenuItem := nil;
  Menu := nil;
end;

constructor TWSMenuItem.Load(var S: TStream);
begin
  // inherited Load(S);  //si llamas desde una clase TVObject salta abstract exception
  inherited Init;
  Childs := nil;
  FillChar(Item, SizeOf(TMenuItem), 0);

  S.Read(CanCmd, SizeOf(Byte));
  S.Read(IsSubMenu, SizeOf(Boolean));
  S.Read(IsLine, SizeOf(Boolean));
  S.Read(IndexKey, SizeOf(Integer));

  Item.Name := S.ReadStr;
  Item.Param := S.ReadStr;
  S.Read(Item.Disabled, SizeOf(Boolean));
  S.Read(Item.Command, SizeOf(Word));
  S.Read(Item.KeyCode, SizeOf(Word));
  S.Read(Item.HelpCtx, SizeOf(Word));

  cmName := S.ReadShortString;
  hcName := S.ReadShortString;

  if IsSubMenu then
    Childs := PCollection(S.Get);
end;

destructor TWSMenuItem.Done;
begin
  if Childs <> nil then
    Childs.Done;

  Objects.DisposeStr(Item.Name);
  Objects.DisposeStr(Item.Param);
  inherited Done;
end;

procedure TWSMenuItem.Store(var S: TStream);
begin
  // inherited Store(S);
  S.Write(CanCmd, SizeOf(Byte));
  S.Write(IsSubMenu, SizeOf(Boolean));
  S.Write(IsLine, SizeOf(Boolean));
  S.Write(IndexKey, SizeOf(Integer));

  S.WriteStr(Item.Name);
  S.WriteStr(Item.Param);
  S.Write(Item.Disabled, SizeOf(Boolean));
  S.Write(Item.Command, SizeOf(Word));
  S.Write(Item.KeyCode, SizeOf(Word));
  S.Write(Item.HelpCtx, SizeOf(Word));

  S.WriteStr(cmName);
  S.WriteStr(hcName);
  if IsSubMenu then
    S.Put(Childs);
end;

function TWSMenuItem.CreateMenuItem(const Prev: PMenuItem): PMenuItem;
var
  AParam: TMenuStr;
  I: Integer;
  P: PWSMenuItem;
  APrev: PMenuItem;
  ANext: PMenuItem;
begin
  if IsSubMenu then
  begin
    Menu := nil;
    APrev := nil;
    for I := 0 to Childs.Count - 1 do
    begin
      P := Childs.At(I);
      ANext := P.CreateMenuItem(APrev);
      APrev := ANext;
      if Menu = nil then
        Menu := newMenu(ANext);
    end;
    Result := NewSubMenu(Item.Name^, Item.HelpCtx, Menu, nil);
    MenuItem := Result;
    if Prev <> nil then
      Prev.Next := MenuItem;
  end
  else
  begin
    if IsLine then
    begin
      Result := NewLine(nil);
    end
    else
    begin
      if Item.Param = nil then
        AParam := ''
      else
        AParam := Item.Param^;
      Result := NewItem(Item.Name^, AParam, Item.KeyCode, Item.Command,
        Item.HelpCtx, nil);
    end;
    if Prev <> nil then
      Prev.Next := Result;
    MenuItem := Result;
  end;
end;

function TWSMenuItem.CompileMenuItem(const Prev: PMenuItem;
                                     AColl : PCollection;
                                     var sLine: shortString): PMenuItem;
var
  AParam: TMenuStr;
  I: Integer;
  P: PWSMenuItem;
  APrev: PMenuItem;
  ANext: PMenuItem;

  sMenu : shortString;

  PLine : PStringLine;
  Pcmhc : PVObject;
  iPos  : Integer;
  Count : Integer;
begin
  Count := 0;
  if IsSubMenu then
  begin
    Menu := nil;
    APrev := nil;
    iPos  := AColl.Count;
    for I := 0 to Childs.Count - 1 do
    begin
      P := Childs.At(I);
      ANext := P.CompileMenuItem(APrev, AColl, sLIne);
      APrev := ANext;
      if Menu = nil then
      begin
        Menu := newMenu(ANext);
        sMenu := 'NewMenu(';
        Inc(Count);
      end;
    end;
    Pline := TStringLine.Init('nil');
    AColl.Insert(PLine);

    Result := NewSubMenu(Item.Name^, Item.HelpCtx, Menu, nil);
    MenuItem := Result;
    if Prev <> nil then
      Prev.Next := MenuItem;

    Inc(Count, Childs.Count);
    sLine := 'NewSubMenu(' + #39 + Item.Name^ + #39 + ', ' + Self.hcName + ', ' + sMenu;

    PLine := TStringLine.Init(sLine);
    AColl.AtInsert(iPos, PLine);

    PLine := AColl.At(AColl.Count-1);
    for I:=0 to Count-1 do
      PLine.Line := PLine.Line + ')';

    PLine.Line := PLine.Line + ',';
  end
  else
  begin
    if IsLine then
    begin
      Result := NewLine(nil);
      sLine := 'NewLine(';
      PLine := TStringLine.Init(sLine);
      AColl.Insert(PLine);
    end
    else begin
      if Item.Param = nil then
        AParam := ''
      else
        AParam := Item.Param^;
      Result := NewItem(Item.Name^, AParam, Item.KeyCode, Item.Command,
        Item.HelpCtx, nil);

      sLine := 'NewItem(' + #39 + Item.Name^ + #39 + ', ' + #39 + AParam + #39 + ', ';
      sLine := sLine + GetKeyName(Item.KeyCode) + ', ';
      sLine := sLine + Self.cmName + ', ' + Self.hcName +', ';

      Pcmhc := nil;
      if (Item.Command <> cmValid) or (Item.HelpCtx <> hcNoContext) then
        Pcmhc := Self;

      PLine := TStringLine.Init(sLine, Pcmhc);
      AColl.Insert(PLine);
    end;
    if Prev <> nil then
      Prev.Next := Result;
    MenuItem := Result;
  end;
end;

procedure TWSMenuItem.GetHC(var HC : TPairArray);
var
  Len  : Integer;
  I    : Integer;
  P    : PWSMenuItem;

  procedure addHC(AKeyStr : TStrKeys; AKeyCode : Word);
  begin
    Inc(Len);
    setLength(HC, Len);
    HC[Len-1].KeyStr  := AKeyStr;
    HC[Len-1].KeyCode := AKeyCode;
  end;

begin
  Len := Length(HC);
  if IsSubMenu then
  begin
    if (Item.HelpCtx <> hcNoContext) then
    begin
      addHC(Self.hcName, Item.HelpCtx);
    end;

    for I := 0 to Childs.Count - 1 do
    begin
      P := Childs.At(I);
      P.GetHC(HC);
    end;
  end
  else if IsLine then
  begin

  end
  else if Item.HelpCtx <> hcNoContext then
  begin
    addHC(Self.hcName, Item.HelpCtx);
  end;
end;



{ TWSKeyCode }
constructor TWSKeyCode.Init(APairKey: TPairKey);
begin
  inherited Init;
  PairKey := APairKey;
end;

destructor TWSKeyCode.Done;
begin
  inherited Done;
end;

end.
