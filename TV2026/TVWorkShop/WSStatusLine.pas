unit WSStatusLine;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses System.SysUtils, Objects, Drivers, Memory, Views, Menus, Dialogs, App,
     MsgBox, Validate, OUTLINE, WSGlobals, WSDefs, WSMenus;

type
  TStLineType = (slt_def, sltKey);

  TWSDlgCreateStLine = class;
  TWSStLineItem = class;
  TWSDlgSelectMenu = class;
  TWSDlgAddGadGets = class;

  PWSDlgCreateStLine = TWSDlgCreateStLine;
  PWSStLineItem = TWSStLineItem;
  PWSDlgSelectMenu = TWSDlgSelectMenu;
  PWSDlgAddGadGets = TWSDlgAddGadGets;


  TWSDlgCreateStLine = class(TDialog)
    MenuTree     : PWSOutLineMenu;
    StLineId     : PInputLine;
    StDefId      : PInputLine;
    MinDef       : PInputLine;
    MaxDef       : PInputLine;
    StKeyId      : PInputLine;
    NameCmdConst : PInputLine;
    ValueCmdConst: PInputLine;


    KeyBox       : PKeyBox;
    BAdd         : PButton;
    BAddKey      : PButton;
    BSelMenu     : PButton;
    BDelete      : PButton;
    BEdit        : PButton;

    RootMenu     : PNode;
    ListKeyPair  : PCollection;
    ListStLine   : PCollection;
    EdStLineItem : PWSStLineItem;
    CanCmd       : TCanCmd;
    EditMenuErr  : TEditMenuError;
    Modified     : Boolean;
    constructor Init(ATitle : wsShort); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function DataSize: DWord; override;
  private
    procedure AddStLineDef;
    procedure SaveChangesStLineDef;
    function CheckDataEnterDef : Boolean;
    function CheckDataEnterKey : Boolean;
    function CheckCanEdit : Boolean;
    procedure SelStatusKeyFromMenu;

    procedure AddKeyDefFromMenu(const P1 : PWSMenuItem);
    procedure AddKeyDef;
    procedure doDelete;
    procedure SaveChangesKeyDef;
    procedure PutDataToEdit;
    procedure ClearData;
  end;

  TWSDlgSelectMenu = class(TDialog)
    MenuTree     : PWSOutLineMenu;
    RootMenu     : PNode;
    ListMenuItems: PCollection;
    constructor Init; reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
  private
    procedure InitStatusBar;
    procedure SelectItemMenu;
  end;

  TWSStLineItem = class(TVObject)
    StLineType : TStLineType;
    NameId     : String[30];
    cmName     : String[30];
    MinDef     : Word;
    MaxDef     : Word;
    cmValue    : Word;
    KeyCode    : Word;
    IndexKey   : Integer;
    ChildsKey  : PCollection;
    Node       : PNode;
    Parent     : PNode;
    constructor Init(AName, ACmdName: shortString;
                     AMin, AMax, AKeyCode, ACmdValue : Word;
                     AStLineType : TStLineType); reintroduce; overload;
    constructor Init(AP : PWSStLineItem; const AParent : PNode;
                     const AMenuTree : PWSOutLineMenu); reintroduce; overload;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure Store(var S : TStream); override;
    function CreateStatusDefItem(Prev : PStatusDef) : PStatusDef;
    function CompileStatusDef(const Prev : PStatusDef; AColl : PCollection;
                              var sLine : shortString) : PStatusDef;
  end;

  TWSDlgAddGadGets = class(TDialog)
    GadgetsInc : PCheckBoxes;
    constructor Init(ATitle : wsShort); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
  end;

implementation

uses TVForm, WSCntlEditors;

const
  IdStLine : shortString = 'StatusLine';


{ TWSDlgCreateStLine }


constructor TWSDlgCreateStLine.Init(ATitle : wsShort);
var
  R         : Trect;
  P         : PView;
  HS, VS    : PScrollBar;
  FilterVal : PFilterValidator;
  I, Y      : Integer;
begin
  if Atitle = '' then
    ATitle := 'TV Status Line Design';
  R.Assign(0,0,60,26);
  inherited Init(R, Atitle);
  Options := Options or ofCentered;

  Y := 2;
  R.Assign(2, Y, 30, Y+1);
  P := TInputLine.Init(R, 16);
  Insert(P);
  FilterVal := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9']);
  StLineId := PInputLine(P);
  StLineId.Validator := FilterVal; // Lo acoplamos al InputLine
  R.Assign(3, Y-1, 24, Y);
  P := TLabel.Init(R, '~S~t. Line String Id:', StLineId);
  Insert(P);
  StLineId.Options := StLineId.Options or ofFramed;

  Y := 5;
  R.Assign(2, Y, 30, Y+1);
  P := TInputLine.Init(R, 30);
  Insert(P);
  FilterVal := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  StDefId := PInputLine(P);
  StDefId.Validator := FilterVal; // Lo acoplamos al InputLine

  R.Assign(3, Y-1, 18, Y);
  P := TLabel.Init(R, 'Status ~D~ef Id:', StDefId);
  Insert(P);
  StDefId.Options := StDefId.Options or ofFramed;

  Y := 7;
  R.Assign(2, Y, 10, Y+1);
  P := TInputLine.Init(R, 5);
  Insert(P);
  MinDef := PInputLine(P);
  FilterVal := TRangeValidator.Init(1, 65535);
  MinDef.Validator := FilterVal;
  MinDef.ChangeDataInput('0');
  R.Assign(2, Y-1, 11, Y);
  P := TLabel.Init(R, '~M~in Def:', MinDef);
  Insert(P);
  MinDef.Options := MinDef.Options or ofFramed;

  R.Assign(21, Y, 30, Y+1);
  P := TInputLine.Init(R, 5);
  Insert(P);
  MaxDef := PInputLine(P);
  FilterVal := TRangeValidator.Init(1, 65535);
  MaxDef.Validator := FilterVal;
  MaxDef.ChangeDataInput('65535');
  R.Assign(21, Y-1, 30, Y);
  P := TLabel.Init(R, 'Ma~x~ Def:', MaxDef);
  Insert(P);
  MaxDef.Options := MaxDef.Options or ofFramed;

  Y := 7;
  R.Assign(11, Y, 19, Y+2);
  BAdd := TButton.Init(R, '~A~dd', cmAddDefStLine, bfNormal);
  Insert(BAdd);


  // Status Key Input

  Y := 10;
  R.Assign(2, Y, 30, Y+1);
  P := TInputLine.Init(R, 30);
  Insert(P);
  FilterVal := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '~', ' ', '.']);
  StKeyId := PInputLine(P);
  StKeyId.Validator := FilterVal; // Lo acoplamos al InputLine

  R.Assign(3, Y-1, 21, Y);
  P := TLabel.Init(R, 'Status ~K~ey Name:', StKeyId);
  Insert(P);
  StKeyId.Options := StKeyId.Options or ofFramed;

  //  NameCmdConst : PInputLine;
  //  ValueCmdConst: PInputLine;

  Y := 12;
  R.Assign(2, Y, 22, Y+1);
  P := TInputLine.Init(R, 30);
  Insert(P);
  NameCmdConst := PInputLine(P);
  FilterVal := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  NameCmdConst.Validator := FilterVal;
  NameCmdConst.ChangeDataInput('cmValid');
  NameCmdConst.Options := NameCmdConst.Options or ofFramed;

  R.Assign(23, Y, 30, Y+1);
  P := TInputLine.Init(R, 5);
  Insert(P);
  ValueCmdConst := PInputLine(P);
  FilterVal := TRangeValidatorConstMenu.Init(1, 65535, 0);
  ValueCmdConst.Validator := FilterVal;
  ValueCmdConst.ChangeDataInput('0');
  R.Assign(3, Y-1, 30, Y);
  P := TLabel.Init(R, '~C~ommand Const Name & Val:', ValueCmdConst);
  Insert(P);
  ValueCmdConst.Options := ValueCmdConst.Options or ofFramed;


  ListKeyPair := TCollection.Init(10, 5);
  for I:=0 to CountPairKey-1 do
    ListKeyPair.Insert(TWSKeyCode.Init(CPairKey[I]));

  Y := 15;
  R.Assign(16, Y, 17, Y+6);
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(2, Y, 16, Y+6);
  KeyBox := TKeyBox.Init(R, 1, VS);
  Insert(KeyBox);
  KeyBox.NewList(ListKeyPair);
  KeyBox.SetRange(ListKeyPair.Count);

  R.Assign(3, Y-1, 13, Y);
  P := TLabel.Init(R, 'Cmd ~K~ey:', KeyBox);
  Insert(P);
  KeyBox.Options := KeyBox.Options or ofFramed;

  Y := 14;
  R.Assign(17, Y, 30, Y+2);
  BAddKey := TButton.Init(R, 'Add ~K~ey', cmAddKeyStLine, bfNormal);
  Insert(BAddKey);

  Y := Y + 2;
  R.Assign(17, Y, 30, Y+2);
  BSelMenu := TButton.Init(R, 'Sel ~M~enu', cmSelMenuStLine, bfNormal);
  Insert(BSelMenu);


  //BSelMenu

  /////////

  Y := Y+2;
  R.Assign(17, Y, 30, Y+2);
  BEdit := TButton.Init(R, '~E~dit', cmEditStLine, bfNormal);
  Insert(BEdit);

  Y := Y+2;
  R.Assign(17, Y, 30, Y+2);
  BDelete := TButton.Init(R, '~D~elete', cmDelStLine, bfNormal);
  Insert(BDelete);

  RootMenu := NewNode(IdStLine, nil, nil);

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


  R.Assign(4,23,14,25);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(16, 23, 26, 25);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  ListStLine     := TCollection.Init(5, 1);
  RootMenu^.Data := ListStLine;
  //EdMenuItem     := nil;
  CanCmd         := TCanCmd.cc_nothing;
  EditMenuErr    := TEditMenuError.eme_nothing;
  Modified       := False;
  EdStLineItem   := nil;
end;

destructor TWSDlgCreateStLine.Done;
begin
  KeyBox.NewList(nil);
  if ListStLine <> nil then
    ListStLine.Done;
  inherited Done;
end;

function TWSDlgCreateStLine.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmCancel then
  begin
    if EdStLineItem <> nil then
    begin
      Result := False;
      EdStLineItem := nil;
      ClearData;
    end;
  end;
end;

procedure TWSDlgCreateStLine.HandleEvent(var Event : TEvent);
var
  sId  : shortString;
  KCode: Word;
  Indx   : Integer;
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
  StLineId.GetData(sId);
  if RootMenu^.Text^ <> sId then
  begin
    if Length(RootMenu^.Text^) >= Length(sId) then
      RootMenu^.Text^ := sId
    else begin
      objects.DisposeStr(RootMenu^.Text);
      RootMenu^.Text := objects.NewStr(sId);
    end;
  end;

  if Event.What = evCommand then
  begin
    case Event.Command of
      cmAddDefStLine:
        begin
          if CheckDataEnterDef then
          begin
            if EdStLineItem = nil then
              AddStLineDef
            else
              SaveChangesStLineDef;
          end
          else begin
            if EdStLineItem <> nil then
            begin
              EdStLineItem := nil;
              ClearData;
            end;
          end;
          ClearEvent(Event);
        end;
      cmAddKeyStLine:
        begin
          if CheckDataEnterKey then
          begin
            if EdStLineItem = nil then
              AddKeyDef
            else
              Self.SaveChangesKeyDef;
          end
          else begin
            if EdStLineItem <> nil then
            begin
              EdStLineItem := nil;
              ClearData;
            end;
          end;
          ClearEvent(Event);
        end;
      cmSelMenuStLine:
        begin
          SelStatusKeyFromMenu;
          ClearEvent(Event);
        end;
      cmEditStLine:
        begin
          if CheckCanEdit then
            PutDataToEdit;
          ClearEvent(Event);
        end;
      cmDelStLine:
        begin
          doDelete;
          ClearEvent(Event);
        end;
    end;
  end
  else if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmDataTransf:
        begin
          AddKeyDefFromMenu(Event.InfoPtr);
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSDlgCreateStLine.SetData(var Rec);
var
  Data: TWSProj absolute Rec;
  I       : Integer;
  P, P1   : PWSStLineItem;
  Root    : PNode;
begin
  if Data.IdStLine = '' then
    StLineId.ChangeDataInput(IdStLine)
  else
    StLineId.ChangeDataInput(Data.IdStLine);

  if Data.StLIneList <> nil then
  begin
    Root := MenuTree.GetRoot;
    objects.DisposeStr(Root^.Text);
    Root^.Text := objects.NewStr(Data.IdStLine, False);

    for I:=0 to Data.StLIneList.Count-1 do
    begin
      P := Data.StLIneList.At(I);
      P1 := TWSStLineItem.Init(P, Root, MenuTree);
      ListStLine.Insert(P1);
    end;
    if Data.StLineFoc > -1 then
      MenuTree.Focused(Data.StLineFoc);
     MenuTree.Update;
  end;
end;

procedure TWSDlgCreateStLine.GetData(var Rec);
var
  Data    : TWSProj absolute Rec;
begin
  Data.IdStLine := StLineId.GetDataInput;
  if Data.StLIneList <> nil then
    Data.StLIneList.Done;
  Data.StLIneList := ListStLine;
  ListStLine := nil;
  Data.Changed  := True;
  Data.StLineFoc:= MenuTree.Foc;
end;

function TWSDlgCreateStLine.DataSize: DWord;
begin
  Result := SizeOf(TCollection) + 17; //SizeOf(String[16]);
end;

{ private }

procedure TWSDlgCreateStLine.AddStLineDef;
var
  Vmin : Word;
  Vmax : Word;
  S    : shortString;
  P    : PWSStLineItem;
  Root : PNode;
  Node : PNode;
  Prev : PNode;
  Count: Integer;
begin
  S := StDefId.GetDataInput;
  shortToVal(MinDef.GetDataInput, VMin);
  shortToVal(MaxDef.GetDataInput, VMax);
  P := TWSStLineItem.Init(S, '', VMin, VMax, 0, 0, slt_def);

  ListStLine.Insert(P);

  S := S + '(' + MinDef.GetDataInput + ' ; ' + MaxDef.GetDataInput + ')';

  Root    := MenuTree.GetRoot;
  Node     := NewNode(S, nil, nil);
  P.Node   := Node;
  P.Parent := Root;
  Node^.Data := P;
  if Root.ChildList = nil then
    Root.ChildList := Node
  else begin
    Count := MenuTree.GetNumChildren(Root);
    Prev  := MenuTree.GetChild(Root, Count-1);
    Prev.Next := Node;
  end;
  MenuTree.Update;
  ClearData;
  Modified := True;
end;

procedure TWSDlgCreateStLine.SaveChangesStLineDef;
var
  Vmin : Word;
  Vmax : Word;
  S    : shortString;
  Node : PNode;
begin
  S := StDefId.GetDataInput;
  shortToVal(MinDef.GetDataInput, VMin);
  shortToVal(MaxDef.GetDataInput, VMax);

  EdStLineItem.NameId := S;
  EdStLineItem.MinDef := VMin;
  EdStLineItem.MaxDef := VMax;

  Node := EdStLineItem.Node;

  S := S + '(' + MinDef.GetDataInput + ' ; ' + MaxDef.GetDataInput +')';

  objects.DisposeStr(Node^.Text);
  Node^.Text:= objects.NewStr(S, False);
  EdStLineItem := nil;
  MenuTree.Update;
  ClearData;
  Modified := True;
end;

function TWSDlgCreateStLine.CheckDataEnterDef : Boolean;
var
  Msg : shortString;
  P   : Pointer;
  Vmin: Word;
  Vmax: Word;
begin
  Msg    := '';
  P      := nil;

  Result := (EdStLineItem = nil) or ((EdStLineItem <> nil) and
                                     (EdStLineItem.StLineType = slt_def));
  if Result then
  begin
    Result := (MenuTree.Foc = 0) or (EdStLineItem <> nil);
    if not Result then
    begin
      Msg := 'To add a status definition identifier, you must position '+
      'yourself at the root of the tree.';
    end
    else begin
      Result := Length(StDefId.GetDataInput) > 0;
      if not Result then
      begin
        Msg := 'The status definition identifier cannot be null.'
      end
      else begin
        Result := shortToVal(MinDef.GetDataInput, VMin) and
                  shortToVal(MaxDef.GetDataInput, VMax);
        if not Result then
        begin
          Msg := 'Minimum or maximum value entered incorrectly.'
        end
        else begin
          Result := (VMin < VMax);
          if not Result then
            Msg := 'The minimum value must be less than the maximum value.';
        end;
      end;
    end;
  end
  else begin
    Msg := 'You cannot save edits to status definitions while editing status keys.';
  end;
  if Msg <> '' then
    MsgBox.MessageBox(Msg, P, mfWarning + mfOKButton);
end;

function TWSDlgCreateStLine.CheckDataEnterKey : Boolean;
var
  Node : PNode;
  Msg  : shortString;
  AMin : Word;
  AMax : Word;
  RDat : THCCMD;

  function CheckLimitsSTDef(cmValue : Word) : Boolean;
  var
    P : PWSStLineItem;
  begin
    Node := MenuTree.GetNode(MenuTree.Foc);
    P := Node^.Data;
    if P.StLineType = sltKey then
    begin
      Node := P.Parent;
      P    := Node^.Data;
    end;
    AMin := P.MinDef;
    AMax := P.MaxDef;
    Result := (cmValue >= AMin) and (cmValue <= AMax);
  end;

  function CheckCommand : Boolean;
  var
    S1, S2 : shortString;
    Value  : Word;
    L      : array[0..2] of NativeInt;
    Istrkey: Integer;
    IValKey: Integer;
    Res    : Word;
  begin
    Msg := '';
    S1 := NameCmdConst.GetDataInput;
    S2 := ValueCmdConst.GetDataInput;
    Result := not CheckCMVALID(S1, S2);
    if Result then
    begin
      RDat := WSCntlEditors.CheckCommand(NameCmdConst, ValueCmdConst);
      Result := not (RDat in [hccmd_error_no_show, hccmd_error]);
      if not Result then
        EditError(eme_cmdconststline)
      else begin
        S1 := NameCmdConst.GetDataInput;
        S2 := ValueCmdConst.GetDataInput;
        Result := shortToVal(S2, Value);
        Result := ValueCmdConst.Validator.IsValid(S2) and Result;
        if Result then
        begin
          Result := CheckLimitsSTDef(Value);
          if not Result then
          begin
            if Value = 0 then
            begin
              IstrKey := IndexOfCMDPair(S1);
              IValKey := IndexOfCMDPair(Value);

              Result := not ((IstrKey = -1) and (IValKey = -1));
              if Result then
              begin
                if IstrKey > -1 then
                  IValKey := IstrKey;

                S1 := CPairCMDCode[IValKey].KeyStr;
                Value := CPairCMDCode[IValKey].KeyCode;

                Result := (Value >= AMin) and (Value <= AMax);
                if Result then
                begin
                  Msg := 'The command constant "%s" is already registered ' +
                         'with a value of %d. Do you wish to use this entry?';
                  L[0] := nativeInt(@S1);
                  L[1] := nativeInt(Value);
                  Res := MessageBox(Msg, @L, mfConfirmation + mfYesButton + mfNoButton);
                  Result := Res = cmYes;
                  if Result then
                  begin
                    NameCmdConst.ChangeDataInput(S1);
                    DRIVERS.ValToshort(S1, Value);
                    ValueCmdConst.ChangeDataInput(S1);
                  end;
                end;
              end;
            end;

            if not Result then
            begin
              L[0] := NativeInt(@S1);
              L[1] := NativeInt(AMin);
              L[2] := NativeInt(AMax);
              Msg := '"%s" must have a value within the limits of the status ' +
                     'definition (%d – %d)';
              MessageBox(Msg, @L, mfWarning + mfOKButton);
            end;
          end;

        end
        else begin
          EditError(eme_cmdconststline);
        end;
      end;
    end
    else begin
      EditError(eme_cmdconststline);
    end;
  end;

begin
  Result := (EdStLineItem = nil) or ((EdStLineItem <> nil) and
                                     (EdStLineItem.StLineType = sltKey));
  if Result then
  begin
    Result := Length(StLineId.GetDataInput) > 0;
    if not Result then
      EditError(eme_StLineId)
    else begin
      Node := MenuTree.GetNode(MenuTree.Foc);
      Result := Node <> MenuTree.GetRoot;
      if not Result then
        EditError(eme_poserrStLine)
      else begin
        Result := CheckCommand;
      end;
    end;
  end
  else begin
    Msg := 'You cannot save edits to status keys while editing status definitions.';
    MsgBox.MessageBox(Msg, nil, mfInformation + mfOKButton)
  end;
end;

function TWSDlgCreateStLine.CheckCanEdit : Boolean;
var
  Root    : PNode;
  NodeFoc : PNode;
  P1      : PWSStLineItem;
  Msg     : shortString;
begin
  Msg     := '';
  Result := EdStLineItem = nil;
  if not Result then
    Msg := 'It is already being edited.'
  else begin
    Root    := MenuTree.GetRoot;
    NodeFoc := MenuTree.GetNode(MenuTree.Foc);
    Result  := Root <> NodeFoc;
    if Result then
    begin
      P1 := PWSStLineItem(NodeFoc^.Data);
      Result := P1.StLineType in [slt_def, sltKey];
      if not Result then
      begin
        Msg := 'For now, the Status Key cannot be edited.';  //provisorio
      end;
    end
    else begin
      Msg := 'The MenuBar identifier cannot be edited from here.';
    end;
  end;
  if Msg <> '' then
    MessageBox(Msg, nil, mfInformation + mfOkButton);
end;

procedure TWSDlgCreateStLine.SelStatusKeyFromMenu;
var
  Msg : shortString;
  Res : Boolean;
  D   : PWSDlgSelectMenu;
  Node: PNode;
  P1  : PWSStLineItem;
begin
  Msg := '';
  if EdStLineItem = nil then
  begin
    Res := (ActualProj^.MenuList <> nil) and (ActualProj^.MenuList.Count > 0);
    if not Res then
    begin
      Msg := 'No menu bar has been registered in the project.';
    end
    else begin
      Res := MenuTree.Foc > 0;
      if not Res then
      begin
        Msg := 'To select a menu, you must be positioned on a status definition node.';
      end
      else begin
        Node := MenuTree.GetNode(MenuTree.Foc);
        P1 := Node^.Data;
        Res := P1.StLineType in [slt_def, sltKey];
        if not Res then
        begin
          Msg := 'To select a menu, you must be positioned on a status definition node.';
        end
        else begin
          D := TWSDlgSelectMenu.Init;
          Application.ExecuteDialog(D, ActualProj);
        end;
      end;
    end;
  end
  else begin
    Msg := 'A Status Key cannot be selected from the menu while it is being edited.';
  end;
  if Msg <> '' then
    MessageBox(Msg, nil, mfInformation + mfOkButton);
end;

procedure TWSDlgCreateStLine.doDelete;
var
  NodeFoc : PNode;
  NodePrev: PNode;
  Parent  : PNode;
  Root    : PNode;
  Child   : PNode;
  Count   : Integer;
  I       : Integer;
  Msg     : shortString;
  P1      : PWSStLineItem;
  iDel    : Integer;
  iDelete : Integer;
  ParentL : PCollection;
  L       : NativeInt;

  function MenuDelIsMenuBar : Integer;
  var
    J : Integer;
  begin
    Result := -1;
    for J:=0 to ListStLine.Count-1 do
    begin
      if ListStLine.At(J) = P1 then
      begin
        Result := J;
        Break;
      end;
    end;
  end;

begin
  Msg     := '';
  Root    := MenuTree.GetRoot;
  NodeFoc := MenuTree.GetNode(MenuTree.Foc);
  if Root <> NodeFoc then
  begin
    P1     := PWSStLineItem(NodeFoc^.Data);
    if P1.StLineType = slt_def then
      Msg := 'Are you sure you want to delete the definitions status "%s"?'
    else
      Msg := 'Are you sure you want to delete the key status "%s"?';

    L      := NativeInt(@P1.NameId);
    iDel   := MessageBox(Msg, @L, mfConfirmation + mfYesButton + mfNoButton);
    if iDel = cmNo then Exit;

    Msg    := '';
    iDel   := MenuDelIsMenuBar;
    Parent := P1.Parent;

    Count    := MenuTree.GetNumChildren(Parent);
    NodePrev := nil;
    iDelete  := -1;
    for I:=0 to Count-1 do
    begin
      Child := MenuTree.GetChild(Parent, I);
      if NodeFoc = Child then
      begin
        if NodePrev = nil then
        begin
          iDelete := 0;
        end
        else begin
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
      P1 := Parent^.Data;            //PWSMenuItem Data
      P1.ChildsKey.AtFree(iDelete);
    end
    else begin
      ParentL := Parent^.Data;        //PCollection Data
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
  else begin
    Msg := 'The status line identifier cannot be deleted.';
  end;
  if Msg <> '' then
    MessageBox(Msg, nil, mfInformation + mfOkButton);
end;

procedure TWSDlgCreateStLine.PutDataToEdit;
var
  NodeFoc    : PNode;
  sMin, sMax : String[5];
  sCMDVal    : String[5];
begin
  SElf.ClearData;
  NodeFoc := MenuTree.GetNode(MenuTree.Foc);
  EdStLineItem := NodeFoc.Data;
  ClearData;
  DRIVERS.ValToshort(sMin, EdStLineItem.MinDef);
  DRIVERS.ValToshort(sMax, EdStLineItem.MaxDef);
  DRIVERS.ValToshort(sCMDVal, EdStLineItem.cmValue);

  case EdStLineItem.StLineType of
    slt_def:
      begin
        StDefId.ChangeDataInput(EdStLineItem.NameId);
        MinDef.ChangeDataInput(sMin);
        MaxDef.ChangeDataInput(sMax);
        StDefId.Select
      end;
    sltKey:
      begin
        StKeyId.ChangeDataInput(EdStLineItem.NameId);
        NameCmdConst.ChangeDataInput(EdStLineItem.cmName);
        ValueCmdConst.ChangeDataInput(sCMDVal);
        KeyBox.FocusItem(EdStLineItem.IndexKey);
        StKeyId.Select;
      end;
  end;
end;

procedure TWSDlgCreateStLine.AddKeyDefFromMenu(const P1  : PWSMenuItem);
var
  sCmd : shortString;
  sName: shortString;
begin
  sName := DRIVERS.shortReplaceChar(P1.Item.Name^, #126, #0);
  DRIVERS.ValToshort(sCmd, P1.Item.Command);
  NameCmdConst.ChangeDataInput(P1.cmName);
  ValueCmdConst.ChangeDataInput(sCmd);
  StKeyId.ChangeDataInput(sName);
  KeyBox.FocusItem(P1.IndexKey);
  StKeyId.Select;
end;

procedure TWSDlgCreateStLine.AddKeyDef;
var
  S      : shortString;
  sName  : shortString;
  scm    : shortString;
  wcmd   : Word;
  pKey   : PWSKeyCode;
  Indx   : Integer;
  P      : PWSStLineItem;
  P1     : PWSStLineItem;
  Root   : PNode;
  Node   : PNode;
  Prev   : PNode;
  Child  : PNode;
  NodeFoc: PNode;
  Count  : Integer;
  I      : Integer;
  iIns   : Integer;
begin
  sName:= StKeyId.GetDataInput;
  scm  := NameCmdConst.GetDataInput;
  shortToVal(Self.ValueCmdConst.GetDataInput, wcmd);
  Indx := Self.KeyBox.Focused;
  pKey := KeyBox.List.At(Indx);

  P    := TWSStLineItem.Init(sName, scm, Word(-1), Word(-1),
                             pKey.PairKey.KeyCode, wcmd, sltKey);
  Root := MenuTree.GetNode(MenuTree.Foc);
  NodeFoc:= nil;
  if PWSStLineItem(Root^.Data).StLineType = sltKey then
  begin
    NodeFoc:= Root;
    Root := PWSStLineItem(Root^.Data).Parent;
  end;
  P1 := Root.Data;

  S := 'stKey(';
  if Indx > 0 then
  begin
    S := S + #126 + pKey.PairKey.KeyStr + #126 + ' ';
  end;
  S := S + sName + ')';

  Node      := NewNode(S, nil, nil);
  P.Node    := Node;
  P.Parent  := Root;
  Node.Data := P;

  iIns := -1;

  if Root.ChildList = nil then
    Root.ChildList := Node
  else begin
    Count := MenuTree.GetNumChildren(Root);
    if NodeFoc = nil then
    begin
      Prev  := MenuTree.GetChild(Root, Count-1);
      Prev.Next := Node;
    end
    else begin
      Prev  := nil;
      for I:=0 to Count-1 do
      begin
        Child  := MenuTree.GetChild(Root, I);
        if NodeFoc = Child then
        begin
          if Prev = nil then
          begin
            iIns := 0;
            Child.Next := Node;
          end
          else begin
            Prev.Next := Node;
            Node.Next := NodeFoc;
            iIns      := I;
          end;
          Break;
        end
        else
          Prev := Child;
      end;
    end;
  end;
  if iIns = -1 then
    P1.ChildsKey.Insert(P)
  else
    P1.ChildsKey.AtInsert(iIns, P);

  MenuTree.Update;
  ClearData;
  Modified := True;
end;


procedure TWSDlgCreateStLine.SaveChangesKeyDef;
var
  wVal : Word;
  Indx : Integer;
  pKey : PWSKeyCode;
  Node : PNode;
  S    : shortString;
begin
  DRIVERS.shortToVal(SElf.ValueCmdConst.GetDataInput, wVal);
  Indx := KeyBox.Focused;
  pKey := KeyBox.List.At(Indx);
  Node := EdStLineItem.Node;

  EdStLineItem.NameId   := StKeyId.GetDataInput;
  EdStLineItem.cmName   := NameCmdConst.GetDataInput;
  EdStLineItem.cmValue  := wVal;
  EdStLineItem.IndexKey := Indx;
  EdStLineItem.KeyCode  := pKey.PairKey.KeyCode;

  S := 'stKey(';
  if Indx > 0 then
  begin
    S := S + #126 + pKey.PairKey.KeyStr + #126 + ' ';
  end;
  S := S + EdStLineItem.NameId + ')';

  objects.DisposeStr(Node^.Text);
  Node^.Text := objects.NewStr(S, False);
  EdStLineItem := nil;
  MenuTree.Update;
  ClearData;
  Modified := True;
end;

procedure TWSDlgCreateStLine.ClearData;
var
  Node : PNode;
  P1   : PWSStLineItem;
begin
  StDefId.ChangeDataInput('');
  MinDef.ChangeDataInput('0');
  MaxDef.ChangeDataInput('65535');

  StKeyId.ChangeDataInput('');
  NameCmdConst.ChangeDataInput('cmValid');
  ValueCmdConst.ChangeDataInput('0');
  KeyBox.FocusItem(0);

  if Self.EdStLineItem = nil then
  begin
    if MenuTree.Foc = 0 then
      StDefId.Select
    else begin
      Node := Menutree.GetNode(MenuTree.Foc);
      P1 := Node^.Data;
      if P1.StLineType = slt_def then
        StDefId.Select
      else
        StKeyId.Select;
    end;
  end;
end;


{ TWSStLineItem }
constructor TWSStLineItem.Init(AName, ACmdName: shortString;
                               AMin, AMax, AKeyCode, ACmdValue : Word;
                               AStLineType : TStLineType);
begin
  inherited Init;

  StLineType := AStLineType;
  NameId     := AName;
  cmName     := ACmdName;
  MinDef     := AMin;
  MaxDef     := AMax;
  cmValue    := ACmdValue;
  KeyCode    := AKeyCode;
  ChildsKey  := nil;

  IndexKey  := 0;
  if StLineType = sltKey then
    IndexKey  := IndexOfKeyPair(KeyCode)
  else begin
    ChildsKey := TCollection.Init(5, 1);
  end;

  Node  := nil;
  Parent:= nil;
end;

constructor TWSStLineItem.Init(AP : PWSStLineItem; const AParent : PNode;
                               const AMenuTree : PWSOutLineMenu);
var
  S, sMin, sMax : shortString;
  Count, I : Integer;
  AChild : PNode;
  Pa, Pb : PWSStLineItem;
begin
  inherited Init;
  StLineType := AP.StLineType;
  NameId     := AP.NameId;
  cmName     := AP.cmName;
  MinDef     := AP.MinDef;
  MaxDef     := AP.MaxDef;
  cmValue    := AP.cmValue;
  KeyCode    := AP.KeyCode;
  IndexKey   := AP.IndexKey;
  ChildsKey  := nil;

  if StLineType= slt_def then
  begin
    DRIVERS.ValToshort(sMin, MinDef);
    DRIVERS.ValToshort(sMax, MaxDef);
    S := NameId + '(' + sMin + ' ; ' + sMax + ')';
    ChildsKey := TCollection.Init(5, 1);
  end
  else begin
    S := 'stKey(';
    if IndexKey > 0 then
      S := S + #126 + WSDefs.CPairKey[IndexKey].KeyStr + #126 + ' ';
    S := S + NameId + ')';
  end;

  Node       := NewNode(S, nil, nil);
  Parent     := AParent;
  Node^.Data := Self;

  if (Parent.ChildList = nil) and (StLineType = slt_def) then
    Parent.ChildList := Node
  else begin
    Count  := AMenuTree.GetNumChildren(Parent);
    AChild := nil;
    for I:=0 to Count-1 do
      AChild := AMenuTree.GetChild(Parent, I);

    if AChild <> nil then
      AChild.Next := Node
    else
      Parent.ChildList := Node;
  end;

  if AP.ChildsKey <> nil then
  begin
    for I:=0 to AP.ChildsKey.Count-1 do
    begin
      Pa := AP.ChildsKey.At(I);
      Pb := TWSStLineItem.Init(Pa, Node, AMenuTree);
      ChildsKey.Insert(Pb);
    end;
  end;
end;

constructor TWSStLineItem.Load(var S : TStream);
begin
  inherited Init;
  S.Read(StLineType, SizeOf(Byte));
  NameId := S.ReadShortString;
  cmName := S.ReadShortString;

  S.Read(MinDef, SizeOf(Word));
  S.Read(MaxDef, SizeOf(Word));
  S.Read(cmValue, SizeOf(Word));
  S.Read(KeyCode, SizeOf(Word));

  S.Read(IndexKey, SizeOf(Integer));

  if StLineType = slt_def then
    ChildsKey := PCollection(S.Get)
  else
    ChildsKey := nil;
end;

destructor TWSStLineItem.Done;
begin
  if ChildsKey <> nil then
    ChildsKey.Done;
  inherited Done;
end;

procedure TWSStLineItem.Store(var S : TStream);
begin
  //inherited Store(S);
  S.Write(StLineType, SizeOf(Byte));
  S.WriteStr(NameId);
  S.WriteStr(cmName);

  S.Write(MinDef, SizeOf(Word));
  S.Write(MaxDef, SizeOf(Word));
  S.Write(cmValue, SizeOf(Word));
  S.Write(KeyCode, SizeOf(Word));

  S.Write(IndexKey, SizeOf(Integer));

  if StLineType = slt_def then
    S.Put(ChildsKey);
end;

function TWSStLineItem.CreateStatusDefItem(Prev : PStatusDef) : PStatusDef;
var
  sK, sKPrev : PStatusItem;
  sKFirst    : PStatusItem;
  I          : Integer;
  P          : PWSStLineItem;
  S          : shortString;
begin
  Result := nil;
  if StLineType <> slt_def then Exit;
  sKPrev := nil;
  sKFirst:= nil;

  for I:=0 to ChildsKey.Count-1 do
  begin
    P := ChildsKey.At(I);
    S := P.NameId;
    if P.IndexKey > 0 then
      S := #126 + WSDefs.CPairKey[P.IndexKey].KeyStr + #126 + ' ' + S;

    sk := NewStatusKey(S, P.KeyCode, P.cmValue, nil);
    if skPrev <> nil then
      skPrev.Next := sK
    else
      sKFirst := sK;
    skPrev := sK;
  end;
  Result := NewStatusDef(Self.MinDef, SElf.MaxDef, sKFirst, nil);
  if Prev <> nil then
    Prev.Next := Result;
end;

function TWSStLineItem.CompileStatusDef(const Prev : PStatusDef; AColl : PCollection;
                                        var sLine : shortString) : PStatusDef;
var
  sK, sKPrev : PStatusItem;
  sKFirst    : PStatusItem;
  I          : Integer;
  P          : PWSStLineItem;
  S, S1      : shortString;
  iPos       : Integer;
  Pcmhc      : PVObject;
  PLine      : PStringLine;
begin
  Result := nil;
  if StLineType <> slt_def then Exit;
  sKPrev := nil;
  sKFirst:= nil;
  iPos   := AColl.Count;

  for I:=0 to ChildsKey.Count-1 do
  begin
    P := ChildsKey.At(I);
    S := P.NameId;
    if P.IndexKey > 0 then
      S := #126 + WSDefs.CPairKey[P.IndexKey].KeyStr + #126 + ' ' + S;

    sk := NewStatusKey(S, P.KeyCode, P.cmValue, nil);
    if skPrev <> nil then
      skPrev.Next := sK
    else
      sKFirst := sK;
    skPrev := sK;

    sLine := 'NewStatusKey(' + #39 + S + #39 + ', ';
    sLine := sLine + GetKeyName(P.KeyCode) + ', ';
    sLine := sLine + P.cmName + ', ';

    Pcmhc := nil;
    if (P.cmValue <> cmValid) then
      Pcmhc := P;


    PLine := TStringLine.Init(sLine, Pcmhc);
    AColl.Insert(PLine);
  end;
  if ChildsKey.Count > 0 then
  begin
    PLine := AColl.At(AColl.Count-1);
    PLine.Line := PLine.Line + 'nil';
    for I:=0 to ChildsKey.Count-1 do
      PLine.Line := PLine.Line + ')';
    PLine.Line := PLine.Line + ',';
  end
  else begin
    PLine := TStringLine.Init('nil, ');
    AColl.Insert(PLine);
  end;

  S  := '$'+WH(Self.MinDef);
  S1 := '$'+WH(SElf.MaxDef);
  SLIne := 'NewStatusDef(' + S + ', ' + S1 + ', ';
  PLine := TStringLine.Init(SLIne);
  AColl.AtInsert(iPos, PLine);

  Result := NewStatusDef(Self.MinDef, SElf.MaxDef, sKFirst, nil);
  if Prev <> nil then
    Prev.Next := Result;
end;


{ TWSDlgSelectMenu }

constructor TWSDlgSelectMenu.Init;
var
  R      : TRect;
  HS, VS : PScrollBar;
begin
  R.Assign(0, 0, 30, 16);
  inherited Init(R, 'TV Select Menu');
  Options := Options or ofCentered;
  Flags := Flags - wfClose;

  Self.InitStatusBar;

  ListMenuItems := TCollection.Init(5, 1);

  RootMenu := NewNode(IdMenuBar, nil, nil);

  R.Assign(29, 3, 30, 15);
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(1, 15, 29, 16);
  HS := TScrollBar.Init(R);
  Insert(HS);

  R.Assign(1, 3, 29, 15);
  MenuTree := TWSOutLineMenu.Init(R, HS, VS, RootMenu);
  MenuTree.Options := MenuTree.Options or ofFramed;
  Insert(MenuTree);
  MenuTree.Options := MenuTree.Options or ofFramed;
end;

destructor TWSDlgSelectMenu.Done;
begin
  ListMenuItems.Done;
  inherited Done;
end;

function TWSDlgSelectMenu.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
end;

procedure TWSDlgSelectMenu.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmWSQuit:
        begin
          Views.PostMessage(Self, evCommand, cmCancel, nil);
          ClearEvent(Event);
        end;
      cmSelectedMenu:
        begin
          SelectItemMenu;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSDlgSelectMenu.SetData(var Rec);
var
  Data    : TWSProj absolute Rec;
  I       : Integer;
  P, P1   : PWSMenuItem;
  Root    : PNode;
begin
  if Data.MenuList <> nil then
  begin
    Root := MenuTree.GetRoot;
    objects.DisposeStr(Root^.Text);
    Root^.Text := objects.NewStr(Data.IdMenuBar, False);

    for I:=0 to Data.MenuList.Count-1 do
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

procedure TWSDlgSelectMenu.GetData(var Rec);
begin

end;

{ private }

procedure TWSDlgSelectMenu.InitStatusBar;
var
  R: TRect;
  STLine : PWSStatusLine;
begin
  GetExtent(R);
  R.Grow(-1, -1);
  R.B.Y := R.A.Y + 1;
  STLine := TWSStatusLine.Init(R,
                               NewStatusDef(0, $FFFF,
                                 NewStatusKey('Exit', kbNoKey, cmWSQuit,
                                 NewStatusKey('Select', kbNoKey, cmSelectedMenu,
                                 StdStatusKeys(nil))), nil));
  Insert(STLine);
  STLine.Options := STLine.Options or ofFramed;
end;

procedure TWSDlgSelectMenu.SelectItemMenu;
var
  Node : PNode;
  P1   : PWSMenuItem;
  Res  : Boolean;
  Msg  : shortString;
begin
  Msg := '';
  Res := MenuTree.Foc <> 0;
  if not Res then
  begin
    Msg := 'To select a menu, you must position the cursor over one of its items.';
  end
  else begin
    Node := MenuTree.GetNode(MenuTree.Foc);
    P1   := PWSMenuItem(Node^.Data);
    Res  := P1.IsSubMenu or P1.IsLine;
    if Res then
    begin
      Msg := 'You cannot select a submenu or a separator line; it must be a menu item.'
    end
    else begin
      Message(Application, evBroadCast, cmDataTransf, P1);
      Views.PostMessage(Self, evCommand, cmCancel, nil);
    end;
  end;

  if Msg <> '' then
    MessageBox(Msg, nil, mfInformation + mfOkButton);
end;


{ TWSDlgAddGadGets }

constructor TWSDlgAddGadGets.Init(ATitle : wsShort);
var
  R : TRect;
  Y : Integer;
  P : PView;
begin
  if Atitle = '' then
    ATitle := 'TV GadGets';
  R.Assign(0,0,30,10);
  inherited Init(R, Atitle);
  Options := Options or ofCentered;

  Y := 3;

  R.Assign(2, Y, 28, Y+2);
  GadgetsInc := TCheckBoxes.Init(R, NewSItem('StLine ~H~eap',
                                    NewSItem('MenuBar ~C~lock', nil)));
  Insert(GadgetsInc);

  R.Assign(3, Y-1, 22, Y);
  Insert(TLabel.Init(R, '~G~adgets Included:', GadgetsInc));

  GadgetsInc.Options := GadgetsInc.Options or ofFramed;

  Y := 7;
  R.Assign(4, Y, 14, Y+2);
  P := TButton.Init(R, '~S~ave', cmOk, bfNormal);
  Insert(P);

  R.Assign(16, Y, 26, Y+2);
  P := TButton.Init(R, 'Cancel', cmCancel, bfNormal);
  Insert(P);

  GadgetsInc.Select;
end;

destructor TWSDlgAddGadGets.Done;
begin
  inherited Done;
end;

function TWSDlgAddGadGets.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
end;

procedure TWSDlgAddGadGets.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
end;

procedure TWSDlgAddGadGets.SetData(var Rec);
var
  Data: TWSProj absolute Rec;
begin
  if Data.GadGetHeap then
    GadgetsInc.Press(0);
  if Data.GadGetClock then
    GadgetsInc.Press(1);
end;

procedure TWSDlgAddGadGets.GetData(var Rec);
var
  Data: TWSProj absolute Rec;
begin
  Data.GadGetHeap  := GadgetsInc.Mark(0);
  Data.GadGetClock := GadgetsInc.Mark(1);
  Data.Changed     := True;
end;


end.
