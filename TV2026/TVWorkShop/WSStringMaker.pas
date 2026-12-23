unit WSStringMaker;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Memory, Views, App, Dialogs, MsgBox, WSDefs, WSGlobals;


type
  TWSDatStrMaker = class;
  TWSStringMakerBox = class;
  TWSStringMaker = class;

  PWSDatStrMaker = TWSDatStrMaker;
  PWSStringMakerBox = TWSStringMakerBox;
  PWSStringMaker = TWSStringMaker;

  TWSDatStrMaker = class(TVObject)
    StrKey   : TStringId;
    StrCode  : Word;
    MkStr    : String[254];
    IsHC     : Boolean;
    constructor Init(AStrKey : TStringId; AStrVal : Word;
                     AMkStr : shortString; AIsHC : Boolean); reintroduce; overload;
    constructor Init(P : PWSDatStrMaker); reintroduce; overload;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure Store(var S : TStream); override;
  end;

  TWSStringMakerBox = class(TListBox)
    function GetText(Item: Integer; MaxLen: Integer): shortString; override;
  end;

  PRec_ParamText1 = ^TRec_ParamText1;
  TRec_ParamText1 = packed record
    CountHCId : NativeInt;
  end;

  PRec_WSStringMaker = ^TRec_WSStringMaker;
  TRec_WSStringMaker = packed record
    RInputLine1 : String[16];
    RInputLine2 : String[5];
    RListBox1   : TListBoxRec;
    RInputLine3 : String[254];
    RParamText1 : TRec_ParamText1;
  end;

  TWSStringMaker = class(TDialog)
  public
    InputLine1: PInputLine;
    Label1: PLabel;
    InputLine2: PInputLine;
    Label2: PLabel;
    ListBox1: PWSStringMakerBox;
    ListBox1VS: PScrollBar;
    Label3: PLabel;
    InputLine3: PInputLine;
    Button1: PButton;
    Button2: PButton;
    Button3: PButton;
    Button4: PButton;
    Button5: PButton;
    Label4: PLabel;
    History1: PHistory;
    ParamText1: PParamText;
    HC : TPairArray;
    PEdit : PWSDatStrMaker;
    RecStrMaker : TRec_WSStringMaker;
    constructor Init; reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    function GetPalette: PPalette; override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure GetHC;
    procedure SelectFromHCHist;
    procedure AddString;
    procedure EditString;
    procedure DeleteString;
    procedure ClearInput;
    procedure SortList;
  end;

implementation

uses HistList, Validate, WSForms;

const
{ Constant identifiers and initializers }
  ListBox1NumCols : Integer = 1;
  IdHistory1 = 25;
  RecHistory1 = False;

{ Command Constants }
  cmAddString = 1000;
  cmEditStr = 1001;
  cmDelStr = 1002;

{ TWSDatStrMaker }
constructor TWSDatStrMaker.Init(AStrKey : TStringId; AStrVal : Word;
                                AMkStr : shortString; AIsHC : Boolean);
begin
  inherited Init;
  StrKey := AStrKey;
  StrCode:= AStrVal;
  MkStr  := AMkStr;
  IsHC   := AIsHC;
end;

constructor TWSDatStrMaker.Init(P : PWSDatStrMaker);
begin
  inherited Init;
  StrKey := P.StrKey;
  StrCode:= P.StrCode;
  MkStr  := P.MkStr;
  IsHC   := P.IsHC;
end;

constructor TWSDatStrMaker.Load(var S : TStream);
begin
  inherited Init;
  StrKey := S.ReadShortString;
  S.Read(StrCode, SizeOf(Word));
  MkStr    := S.ReadShortString;
  S.Read(IsHC, SizeOf(Boolean));
end;

destructor TWSDatStrMaker.Done;
begin
  inherited Done;
end;

procedure TWSDatStrMaker.Store(var S : TStream);
begin
  S.WriteStr(StrKey);
  S.Write(StrCode, SizeOf(Word));
  S.WriteStr(MkStr);
  S.Write(IsHC, SizeOf(Boolean));
end;

{ TWSStringMakerBox }
function TWSStringMakerBox.GetText(Item: Integer; MaxLen: Integer): shortString;
var
  P : PWSDatStrMaker;
begin
  Result := '';
  if (Self.List <> nil) and (Self.List.Count > 0) then
  begin
    P := Self.List.At(Item);
    Result := P.StrKey + '[$' + WH(P.StrCode) + ']= ' + #39 + P.MkStr + #39;
    if Length(Result) > MaxLen then
      Result := Copy(Result, 1, MaxLen-4) + '...'+#39;
  end
  else begin
    Result := 'Empty String Maker'
  end;
end;



{ TWSStringMaker }
constructor TWSStringMaker.Init;
var
  R : objects.TRect;
  F : PFilterValidator;
begin
  R.Assign(20, 7, 97, 31);
  inherited Init(R, 'TV String Maker');
  Options := ofSelectable or ofTopSelect or ofBuffered or ofCenterX or
             ofCenterY or ofCentered or ofVersion20;
  Flags := wfMove or wfClose;
  GrowMode := gfNull;
  DragMode := dmLimitLoY;
  Palette := dpGrayDialog;

{ **** Instantiating components **** }
  R.Assign(2, 3, 32, 4);
  InputLine1 := TInputLine.Init(R, 16);
  InputLine1.Options := ofSelectable or ofFirstClick or ofFramed or ofVersion20;
  InputLine1.GrowMode := gfNull;
  InputLine1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(InputLine1);
  F := TFilterValidator.Init(['-', '_', 'A'..'Z', 'a'..'z', '0'..'9', '.']);
  InputLine1.Validator := F;

  R.Assign(3, 2, 16, 3);
  Label1 := TLabel.Init(R, 'Key ~N~ame', nil);
  Label1.Options := ofPreProcess or ofPostProcess;
  Label1.GrowMode := gfNull;
  Label1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label1);

  R.Assign(37, 3, 51, 4);
  InputLine2 := TInputLine.Init(R, 5);
  InputLine2.Options := ofSelectable or ofFirstClick or ofFramed or ofVersion20;
  InputLine2.GrowMode := gfNull;
  InputLine2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(InputLine2);
  InputLine2.ChangeDataInput('0');
  F := TFilterValidator.Init(['0'..'9']);
  InputLine2.Validator := F;

  R.Assign(38, 2, 49, 3);
  Label2 := TLabel.Init(R, 'Key ~V~alue', nil);
  Label2.Options := ofPreProcess or ofPostProcess;
  Label2.GrowMode := gfNull;
  Label2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label2);

  R.Assign(12, 7, 74, 8);
  InputLine3 := TInputLine.Init(R, 254);
  InputLine3.Options := ofSelectable or ofFirstClick or ofFramed or ofVersion20;
  InputLine3.GrowMode := gfNull;
  InputLine3.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(InputLine3);

  R.Assign(52, 2, 63, 4);
  Button1 := TButton.Init(R, '~A~dd', cmAddString, bfDefault);
  Button1.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button1.GrowMode := gfNull;
  Button1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button1.AmDefault := True;
  Insert(Button1);

  R.Assign(64, 2, 76, 4);
  Button2 := TButton.Init(R, '~E~dit', cmEditStr, bfNormal);
  Button2.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button2.GrowMode := gfNull;
  Button2.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button2.AmDefault := False;
  Insert(Button2);

  R.Assign(57, 4, 69, 6);
  Button3 := TButton.Init(R, '~D~elete', cmDelStr, bfNormal);
  Button3.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button3.GrowMode := gfNull;
  Button3.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button3.AmDefault := False;
  Insert(Button3);


  R.Assign(74, 10, 75, 20);
  ListBox1VS := TScrollBar.Init(R);
  Insert(ListBox1VS);

  R.Assign(2, 10, 74, 20);
  ListBox1 := TWSStringMakerBox.Init(R, ListBox1NumCols, ListBox1VS);
  ListBox1.Options := ofSelectable or ofFirstClick or ofFramed;
  ListBox1.GrowMode := gfNull;
  ListBox1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(ListBox1);

  R.Assign(3, 9, 16, 10);
  Label3 := TLabel.Init(R, 'String ~L~ist', nil);
  Label3.Options := ofPreProcess or ofPostProcess;
  Label3.GrowMode := gfNull;
  Label3.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label3);

  R.Assign(44, 21, 55, 23);
  Button4 := TButton.Init(R, '~S~ave', cmOK, bfNormal);
  Button4.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button4.GrowMode := gfNull;
  Button4.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button4.AmDefault := False;
  Insert(Button4);

  R.Assign(58, 21, 69, 23);
  Button5 := TButton.Init(R, '~C~ancel', cmCancel, bfNormal);
  Button5.Options := ofSelectable or ofFirstClick or ofPreProcess or
             ofPostProcess;
  Button5.GrowMode := gfNull;
  Button5.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Button5.AmDefault := False;
  Insert(Button5);

  R.Assign(2, 7, 11, 8);
  Label4 := TLabel.Init(R, 'S~t~ring:', nil);
  Label4.Options := ofFramed or ofPreProcess or ofPostProcess;
  Label4.GrowMode := gfNull;
  Label4.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(Label4);

  R.Assign(33, 3, 36, 4);
  History1 := THistory.Init(R, nil, IdHistory1);
  History1.Options := ofFramed or ofPostProcess;
  History1.GrowMode := gfNull;
  History1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(History1);
  HistList.ClearHistory(IdHistory1);
  History1.AddRecToHistory := RecHistory1;

  R.Assign(33, 5, 51, 6);
  ParamText1 := TParamText.Init(R, #03'HC Ids.: (%d)'#13, 1);
  ParamText1.Options := ofFramed;
  ParamText1.GrowMode := gfNull;
  ParamText1.DragMode := dmLimitLoX or dmLimitLoY or dmLimitHiX or dmLimitHiY;
  Insert(ParamText1);


  Label1.link := InputLine1;
  Label2.link := InputLine2;
  Label3.link := ListBox1;
  Label4.link := InputLine3;
  History1.link := InputLine1;
  SelectNext(False);
  setLength(HC, 0);
  PEdit := nil;
  FillChar(RecStrMaker, SizeOf(TRec_WSStringMaker), 0);
end;

destructor TWSStringMaker.Done;
begin
  setLength(HC, 0);
  if RecStrMaker.RListBox1.List <> nil then
    RecStrMaker.RListBox1.List.Done;
  RecStrMaker.RListBox1.List := nil;
  Self.ListBox1.List := nil;
  inherited Done;
end;

function TWSStringMaker.Valid(Command: Word): Boolean;
const
  CMsg : shortString = 'There is entered data that has not been saved. ' +
                       'Do you wish to exit without saving?';
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmCancel then
  begin
    if PEDit <> nil then
    begin
      Result := False;
      PEDit := nil;
      Self.ClearInput;
    end;
  end
  else if Command = cmOk then
  begin
    if (InputLine1.GetDataInput <> '') or (InputLine2.GetDataInput <> '0') or
       (InputLine3.GetDataInput <> '') then
    begin
      if msgbox.MessageBox(CMsg, nil, mfConfirmation + mfYesButton + mfNoButton) = cmNo then
        Result := False;
    end;
  end;
end;

function TWSStringMaker.GetPalette: PPalette;
begin
  Result := inherited GetPalette;
end;

procedure TWSStringMaker.SetData(var Rec);
var
  Data  : TRec_WSStringMaker absolute Rec;
  I, Len: Integer;
  P, P1 : PWSDatStrMaker;
begin
  GetHC;
  Len := Length(Self.HC);
  for I:=0 to Len-1 do
    History1.RecordHistory(HC[I].KeyStr);
  Data.RParamText1.CountHCId := HistList.HistoryCount(History1.HistoryId);
  ParamText1.SetData(Data.RParamText1);

  RecStrMaker.RListBox1.List := TCollection.Init(10, 5);
  RecStrMaker.RListBox1.Selection := Data.RListBox1.Selection;
  if RecStrMaker.RListBox1.Selection = -1 then
    RecStrMaker.RListBox1.Selection := 0;
  if Data.RListBox1.List <> nil then
  begin
    for I:=0 to Data.RListBox1.List.Count-1 do
    begin
      P := Data.RListBox1.List.At(I);
      P1 := TWSDatStrMaker.Init(P);
      RecStrMaker.RListBox1.List.Insert(P1);
    end;
  end;
  SElf.ListBox1.SetData(RecStrMaker.RListBox1);
end;

procedure TWSStringMaker.GetData(var Rec);
var
  Data  : TRec_WSStringMaker absolute Rec;
  P, P1 : PWSDatStrMaker;
  I     : Integer;
begin
  if Data.RListBox1.List = nil then
    Data.RListBox1.List := TCollection.Init(10, 5)
  else
    Data.RListBox1.List.FreeAll;

  for I:=0 to RecStrMaker.RListBox1.List.Count-1 do
  begin
    P := RecStrMaker.RListBox1.List.At(I);
    P1 := TWSDatStrMaker.Init(P);
    Data.RListBox1.List.Insert(P1);
  end;
  Data.RListBox1.Selection := Self.ListBox1.Focused;
end;

procedure TWSStringMaker.HandleEvent(var Event: TEvent);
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
          cmAddString:
            begin
              AddString;
              ClearEvent(Event);
            end;
          cmEditStr:
            begin
              EditString;
              ClearEvent(Event);
            end;
          cmDelStr:
            begin
              DeleteString;
              ClearEvent(Event);
            end;
        end;
      end;
    evBroadCast:
      begin
        case Event.Command of
          cmReceivedFocus:
            begin
              if Event.InfoPtr = InputLine1 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = InputLine2 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = ListBox1 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = InputLine3 then
              begin
                { If required, enter the code }
              end;
            end;
          cmReleasedFocus:
            begin
              if Event.InfoPtr = InputLine1 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = InputLine2 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = ListBox1 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = InputLine3 then
              begin
                { If required, enter the code }
              end;
            end;
          cmSelectedHistory:
            begin
              if Event.InfoPtr = History1 then
              begin
                SelectFromHCHist;
              end;
              ClearEvent(Event);
            end;
          cmListItemSelected:
            begin
              if Event.InfoPtr = ListBox1 then
              begin
                EditString;
              end;
              ClearEvent(Event);
            end;
          cmListItemChange:
            begin
              if Event.InfoPtr = ListBox1 then
              begin
                { If required, enter the code }
              end;
              ClearEvent(Event);
            end;
          cmRecordHistory:
            begin
              if Event.InfoPtr = History1 then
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
              end
              else if Event.InfoPtr = Button4 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = Button5 then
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
              end
              else if Event.InfoPtr = Button4 then
              begin
                { If required, enter the code }
              end
              else if Event.InfoPtr = Button5 then
              begin
                { If required, enter the code }
              end;
            end;
        end;
      end;
  end;
end;

procedure TWSStringMaker.GetHC;
var
  I, J, Len: Integer;
  DataForm : PWSFormsDat;
  P        : PWSFormCntlDat;
  FormIsRun: Boolean;
  PP       : PPairKey;


  procedure addHC(AKeyStr : TStrKeys; AKeyCode : Word);
  begin
    Inc(Len);
    setLength(HC, Len);
    HC[Len-1].KeyStr  := AKeyStr;
    HC[Len-1].KeyCode := AKeyCode;
  end;

begin
  GetHCFromMenuBar(HC);
  if ActualProj^.ListForms = nil then Exit;
  Len := Length(HC);

  for I:=0 to ActualProj^.ListForms.Count-1 do
  begin
    DataForm := ActualProj^.ListForms.At(I);
    if DataForm.AuxForm.HelpCtx <> 0 then
      addHC(DataForm.hcName, DataForm.AuxForm.HelpCtx);

    FormIsRun := False;
    if DataForm.Form = nil then
      DataForm.CreateAndShowFormDesign
    else if not DataForm.Form.FormDat.IsOpen then
      DataForm.ShowFormDesign
    else
      FormIsRun := True;

    if DataForm.Form <> nil then
    begin
      message(DataForm.Form, evBroadcast, cmReceivedFocus, DataForm.Form);
      if (DataForm.Childs <> nil) and (DataForm.Childs.Count > 0) then
      begin
        for J:=0 to DataForm.Childs.Count-1 do
        begin
          P := DataForm.Childs.At(J);
          PP:= P.GetHCControl;
          if PP <> nil then
          begin
            addHC(PP^.KeyStr, PP^.KeyCode);
            Memory.DisposeBuffer(Pointer(PP));
          end;
        end;
      end;
    end;

    if not FormIsRun then
    begin
      Message(DataForm.Form, evCommand, cmClose, nil);
    end;
  end;
end;

procedure TWSStringMaker.SelectFromHCHist;
var
  S : shortString;
  I : Integer;
begin
  S := InputLine1.GetDataInput;
  for I:=0 to Length(HC)-1 do
  begin
    if HC[I].KeyStr = S then
    begin
      DRIVERS.ValToshort(S, HC[I].KeyCode);
      InputLine2.ChangeDataInput(S);
      Break;
    end;
  end;
end;

procedure TWSStringMaker.AddString;
const
  CMsg1 : shortString = 'The key name cannot be null ';
  CMsg2 : shortString = 'The key value cannot be zero';
  CMsg3 : shortString = 'Invalid key value';
  CMsg4 : shortString = 'The character string cannot be empty';
  CMsg5 : shortString = 'The key value cannot be duplicated';
var
  Msg   : shortString;
  Value : Word;
  AList : PCollection;
  P     : PWSDatStrMaker;
  Indx  : Integer;

  function IsDuplicated : Boolean;
  var
    I : Integer;
  begin
    Result := False;
    for I:=0 to AList.Count-1 do
    begin
      P := AList.At(I);
      Result := (P.StrCode = Value) and (P <> PEdit);
      if Result then
        Break;
    end;
  end;

  function IsHC : Boolean;
  var
    I : Integer;
    S : shortString;
  begin
    Result := False;
    S := strUpper(Self.InputLine1.GetDataInput);
    for I:=0 to Length(Self.HC)-1 do
    begin
      Result := (S = strUpper(HC[I].KeyStr)) and (Value = HC[I].KeyCode);
      if Result then
        Break;
    end;
  end;

begin
  Msg := '';
  AList := Self.RecStrMaker.RListBox1.List;
  if SElf.InputLine1.GetDataInput = '' then
    Msg := CMsg1
  else begin
    if DRIVERS.shortToVal(InputLine2.GetDataInput, Value) then
    begin
      if Value = 0 then
        Msg := CMsg2
      else begin
        if InputLine3.GetDataInput = '' then
          Msg := CMsg4
        else if IsDuplicated then
          Msg := CMsg5;
      end;
    end
    else begin
      Msg := CMsg3;
    end;
  end;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton)
  else begin
    if PEDit <> nil then
    begin
      PEdit.StrKey := InputLine1.GetDataInput;
      PEdit.StrCode:= Value;
      PEdit.MkStr  := InputLine3.GetDataInput;
      PEDit.IsHC   := IsHC;
      if AList.Count > 1 then
      begin
        SortList;
        Indx := AList.IndexOf(PEdit);
        ListBox1.FocusItem(Indx);
      end;
      PEdit := nil;
    end
    else begin
      P := TWSDatStrMaker.Init(InputLine1.GetDataInput, Value,
                               InputLine3.GetDataInput, IsHC);
      ALIst.Insert(P);
      ListBox1.SetRange(AList.Count);
      if AList.Count > 1 then
      begin
        SortList;
        Indx := AList.IndexOf(P);
        ListBox1.FocusItem(Indx);
      end
      else begin
        ListBox1.FocusItem(AList.Count-1);
      end;
    end;
    ClearInput;
  end;
end;

procedure TWSStringMaker.EditString;
const
  CMsg1 : shortString = 'Cannot initiate editing of a string key if another key ' +
                        'is already being edited';
  CMsg2 : shortString = 'No string keys available to edit';
  CMsg3 : shortString = 'Invalid key value';
var
  Msg : shortString;
  AList : PCollection;
  S : shortString;
begin
  Msg := '';
  AList := Self.RecStrMaker.RListBox1.List;
  if PEDit <> nil  then
    Msg := CMsg1
  else if AList.Count = 0 then
    Msg := CMsg2
  else begin
    PEdit := AList.At(ListBox1.Focused);
  end;
  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton)
  else begin
    DRIVERS.ValToshort(S, PEdit.StrCode);
    InputLine1.ChangeDataInput(PEdit.StrKey);
    InputLine2.ChangeDataInput(S);
    InputLine3.ChangeDataInput(PEdit.MkStr);
    InputLine1.Select;
  end;
end;

procedure TWSStringMaker.DeleteString;
const
  CMsg1 : shortString = 'A string key cannot be deleted while it is being edited';
  CMsg2 : shortString = 'Are you sure you want to delete the string key selected ' +
                        'in the list?';
  CMsg3 : shortString = 'There are no string keys to delete';
var
  Msg : shortString;
  AList : PCollection;
  Foc : Integer;
begin
  Msg := '';
  AList := Self.RecStrMaker.RListBox1.List;
  if PEdit = nil then
  begin
    if AList.Count = 0 then
      Msg := CMsg3
    else begin
      if MsgBox.MessageBox(CMsg2, nil, mfConfirmation + mfYesButton +
                           mfNoButton) = cmYes then
      begin
        Foc := ListBox1.Focused;
        AList.AtFree(Foc);
        if Foc > AList.Count-1 then
          Foc := AList.Count-1;
        ListBox1.SetRange(AList.Count);
        if Foc = -1 then
          Foc := 0;
        ListBox1.FocusItem(Foc);
      end;
    end;
  end
  else
    Msg := CMsg1;

  if Msg <> '' then
    MessageBox(Msg, nil, mfError + MsgBox.mfOKButton)
end;

procedure TWSStringMaker.ClearInput;
begin
  InputLine1.ChangeDataInput('');
  InputLine2.ChangeDataInput('0');
  InputLine3.ChangeDataInput('');
  InputLine1.Select;
end;

procedure TWSStringMaker.SortList;
var
  AList : PCollection;

  function Comparer(P1, P2 : PWSDatStrMaker) : Integer;
  begin
    Result := P1.StrCode - P2.StrCode;
  end;

  procedure QuickSortList(Ilo, iHi : Integer);
  var
    iPiv: PWSDatStrMaker;
    nLo, nHi, Piv: Integer;
  begin
    nLo := iLo;
    nHi := iHi;
    Piv := (nLo + nHi) div 2;
    iPiv := AList.At(Piv);
    repeat
      while Comparer(AList.At(nLo), iPiv) < 0 do
        Inc(nLo);
      while Comparer(iPiv, AList.At(nHi)) < 0 do
        Dec(nHi);

      if (nLo <= nHi) then
      begin
        ALIst.Exchange(nLo, nHi);
        Inc(nLo);
        Dec(nHi);
      end;
    until (nLo > nHi);
    if nHi > iLo then
      QuickSortList(iLo, nHi);
    if nLo < iHi then
      QuickSortList(nLo, iHi);
  end;


begin
  AList := Self.RecStrMaker.RListBox1.List;
  QuickSortList(0, ALIst.Count-1);
end;



end.
