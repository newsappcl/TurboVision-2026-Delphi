unit WSGlobals;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Memory, HISTLIST, Views, Menus, Dialogs, App, Validate,
     MsgBox, Editors, StdDlg, WSDefs, TVForm;

type
  wsShort = shortString;
  TIdMenuBar = String[16];
  TIdStLIne  = TIdMenuBar;
  TStringId  = TIdMenuBar;
  TIdControl = String[24];

  TDlgNewProj = class;
  TWSTVRStream = class;
  TCompileCMHCData = class;

  PDlgNewProj = TDlgNewProj;
  PWSTVRStream = TWSTVRStream;
  PCompileCMHCData = TCompileCMHCData;

  PWSProj = ^TWSProj;
  TWSProj = packed record
    WSPName    : String[32];  //Project Name
    WSPDesc    : TMemoData;   //memo con project description
    WSPDesktop : PTVForm;     //Deskopt Form(window view)
    LastcmConst: Word;        //Last cmd const
    LastHCConst: Word;        //Last HC const
    Changed    : Boolean;     //True si algoi ha cambiado
    IdMenuBar  : TIdMenuBar;  //Identificador del Desktopt MenuBar
    MenuList   : PCollection; //Collection con el menu bar en formato objeto
    MenuFoc    : Integer;     //el último foco antes de guardar el menu design

    IdStLine   : TIdStLine;   //Identificador del Desktopt Status Line
    StLIneList : PCollection; //Collection con el st Line en formato objeto
    StLineFoc  : Integer;     //el último foco antes de guardar el st line design

    GadGetHeap : Boolean;     //True incluye Heap Mem en Status Line
    GadGetClock: Boolean;     //True incluye Clock en Menu Bar

    IndexForms : Integer;     //Indice de los formularios en edición
    ListForms  : PCollection; //Lista con todos los formularios del proyecto -> TWSDialogsDat
    FormFoc    : Integer;
    LastRegType: DWord;       //==ObjType of TStreamRec ->Used in the project compilation
    Palette    : PString;     //paleta personalizada
    StrList    : PCollection; //String List Maker
    StrFoc     : Integer;
  end;

  PWSDataObj = ^TWSDataObj;
  TWSDataObj = packed record
    Data1 : Pointer;
    Data2 : Pointer;
    Tag   : Integer;
  end;

  TDlgNewProj = class(TDialog)
    InputProjName : PInputLine;
    MemoDesc      : PMemo;
    constructor Init(ATitle : wsShort); reintroduce;
    function Valid(Command: Word): Boolean; override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
  end;

  TWSTVRStream = class(TBufStream)
    procedure Error(Code, Info: Integer); override;
    destructor Done; override;
  end;

  TCompileCMHCData = class(TVObject)
    cmhcName  : TcmName;
    cmhcValue : Word;
    idControl : TIdControl;
    strWarning: String[80];
    cmhcFrom  : TConstcmhcFrom;
    cmOpenProc: shortString;
    DataForm  : PVObject;
    constructor Init(AcmhcName : TcmName; AcmhcValue: Word;
                     AidControl : TIdControl;
                     AcmhcFrom : TConstcmhcFrom); reintroduce; overload;
    constructor Init(P : PCompileCMHCData); reintroduce; overload;
    destructor Done; override;
  end;


function getCntlMsg(const idMsg : Word) : wsShort;
function OpenProj(var PathFileProj : FNameStr) : Boolean;
function SaveAsProj(var PathFileProj : FNameStr) : Boolean;
function SaveTVProject(const PathFileProj : FNameStr; const ChkExists : Boolean = False) : Boolean;
function LoadTVProject(const PathFileProj : FNameStr) : Boolean;

function CanClose(var PathFileProj : FNameStr; const IdMsg : Integer = 2) : Boolean;
function CanIContinue(var PathFileProj : FNameStr) : Boolean;
function CanCreateNew(var PathFileProj : FNameStr) : Boolean;

function IndexOfKeyPair(const KeyCode : Word) : Integer; overload;
function IndexOfKeyPair(const KeyStr : TStrKeys) : Integer; overload;

function IndexOfCmdPair(const KeyCode : Word) : Integer; overload;
function IndexOfCmdPair(const KeyStr : TStrKeys) : Integer; overload;

function IndexOfHCPair(const KeyCode : Word) : Integer; overload;
function IndexOfHCPair(const KeyStr : TStrKeys) : Integer; overload;

function IndexOfcmhcValue(ACode : Word; AColl : PCollection; var AConstFrom : TConstcmhcFrom) : Integer; overload;
function IndexOfcmhcValue(AKey : TStrKeys; AColl : PCollection; var AConstFrom : TConstcmhcFrom) : Integer; overload;


function GetKeyName(const KeyCode : Word) : shortString;

function ConvertReservedCmdtoKey(cmd : Word) : Word;

function BuildMenuBar : PMenu;
function BuildStringMenuBar(AColl : PCollection) : PMenu;
function BuildStatusLine : PStatusDef;
function BuildStringStatusLine(AColl : PCollection) : PStatusDef;
function BuildStringRect(const R : objects.TRect) : shortString;

function BuildWinOptions(AOpts : Word;
                         const AInstance : shortString = '') : TArray<shortString>;
function BuildWinFlags(AFlag : Byte) : shortString;
function BuildWinGrow(AGrow : Byte;
                      const AInstance : shortString = '') : shortString;
function BuildWinDrag(ADrag : Byte;
                      const AInstance : shortString = '') : shortString;

function BuildStringLine(Indent, MaxLineLen : Integer;
                         AText : shortString;
                         var LenArray : Integer;
                         const SameIndent : Boolean = False) : TArray<shortString>;
function BuildStringClusterNewSItem(sInit : shortString;
                                    strColl : PStringCollection) : TArray<shortString>;

function BuildCharFromTMemo(Indent: Integer; Data : TMemoData) : TArray<shortString>;
function BuildCharFromPAnsiChar(Indent: Integer; Data : PAnsiChar) : TArray<shortString>;

procedure GetHCFromMenuBar(var HC : TPairArray);



procedure FormShowHide(const Hide : Boolean = True);
function ModifiedWSForm : Boolean;
function IndexOfFormsList(const DlgName : shortString) : Integer;
function GetFormByName(const DlgName : shortString) : Pointer;
procedure ReloadFormsProject;
function GetFocusFormDesign : Pointer;
function GetCntlDim(Id : TChildsForm) : TDimCntls;
procedure GetDimMinMaxToGrow(Id : TChildsForm; View : PView; var Min, Max : TPoint);
procedure GetMinMaxToCntlMove(View : PView; var Min, Max : TPoint);
function GetLimitSize(R : TRect; PosPoint : TPoint; var Size : TPoint) : Boolean;
procedure PutShortStringToMemoData(var MemoData : TMemoData; S : shortString);
procedure ConvertMemoDatToStaticText(MemoData : TMemoData; var StText : shortString);
procedure ConvertStaticTextToMemoDat(StText : shortString; var MemoData : TMemoData);
function CheckMemoDataNotBlank(MemoData : TMemoData) : Boolean;


function CheckHCNOCONTEXT(sName, sVal : ShortString) : Boolean;
function CheckCMVALID(sName, sVal : ShortString) : Boolean;

const
  SizeChilds : Integer = 0;
  TOpenPopUp : Boolean = False;
  CompileHistList : Boolean = False;

var
  ActualProj : PWSProj;
  DataObj    : PWSDataObj;
  ZOrder     : Integer;
  FlagZOrder : Boolean;

  WSRezFile  : PResourceFile;
  WSRezStream: PWSTVRStream;
  WSRezHistList: PHistoryResource = nil;
  PaletteTest : shortString = '';

implementation

uses System.SysUtils, WSMenus, WSStatusLine, WSForms;

type
  TConfigHeader = String[24];

const
  ConfigHeader    : TConfigHeader = 'RMGP TVWS Project File'#26;

function getCntlMsg(const idMsg : Word) : wsShort;
begin
  case idMsg of
    001: Result := 'Project name cannot be blank';
    002: Result := 'Before exiting, do you want to save the project changes?';
    003: Result := 'The current project has been modified; do you want to save the changes?';
    004: Result := 'Do you want to overwrite the file "%s" ?';
    005: Result := 'Do you want to save the changes made to the project?';
    else
      Result := 'No MSG';
  end;
end;

function OpenProj(var PathFileProj : FNameStr) : Boolean;
var
  D    : PDialog;
  sAux : FNameStr;
begin
  sAux := '*.TVP';
  D := TFileDialog.Init('*.TVP', 'Open a File',
    '~N~ame', fdOpenButton + fdHelpButton + fdNoLoadDir, 100);
  Result := Application.ExecuteDialog(D, @sAux) <> cmCancel;
  if Result then
    PathFileProj := sAux;
end;

function SaveAsProj(var PathFileProj : FNameStr) : Boolean;
var
  D: PDialog;
  Dir, FN, Ext : FNameStr;
begin
  if PathFileProj <> '' then
  begin
    FSplit(PathFileProj, Dir, FN, Ext);
    FN := FN + Ext;
  end
  else
    FN := 'NONAME';
  D := TFileDialog.Init('*.TVP', 'Save file as', FN,
                        fdOkButton + fdHelpButton + fdNoLoadDir, 101);

  Result := Application.ExecuteDialog(D, @PathFileProj) <> cmCancel;
end;

function SaveTVProject(const PathFileProj : FNameStr; const ChkExists : Boolean = False) : Boolean;
var
  Dir  : PathStr;
  N    : objects.longNameStr;
  E    : objects.longExtStr;
  Msg  : wsShort;
  L    : NativeInt;
  FN   : FNameStr;
  FNBkp: FNameStr;
  Dos  : PDosStream;
begin
  FSplit(PathFileProj, Dir, N, E);
  FN := N + E;
  FNBkp := N + '.bkp';
  if ChkExists then
  begin
    Result := FExist(PathFileProj);
    if Result then
    begin
      Msg := getCntlMsg(4);
      L   := NativeInt(@FN);
      Result := MessageBox(Msg, @L, mfConfirmation + mfYesButton + mfNoButton) = cmYes;
      if not Result then Exit;
    end;
  end;
  FN    := Dir + '\' + FN;
  FNBkp := Dir + '\' + FNBkp;
  if FExist(FN) then
  begin
    if FExist(FNBkp) then
      FDelete(FNBkp, False);
    FRename(FN, FNBkp);
  end;


  message(App.Application, evBroadCast, cmBeginSave, nil);
  App.Application.Redraw;

  Dos := TDosStream.Init(FN, stCreate);
  Dos.Write(ConfigHeader[0],  SizeOf(TConfigHeader));
  Dos.Write(ActualProj^.WSPName[0], Length(ActualProj^.WSPName) + 1);
  Dos.Write(ActualProj^.WSPDesc.Length, SizeOf(Integer));
  if ActualProj^.WSPDesc.Length > 0 then
    Dos.Write(ActualProj^.WSPDesc.Buffer[0], ActualProj^.WSPDesc.Length+1);

  Dos.Put(ActualProj^.WSPDesktop);

  Dos.Write(ActualProj^.LastcmConst, SizeOf(Word));
  Dos.Write(ActualProj^.LastHCConst, SizeOf(Word));

  Dos.Write(ActualProj^.Changed, SizeOf(Boolean));
  Dos.Write(ActualProj^.IdMenuBar, SizeOf(TIdMenuBar));
  Dos.Put(ActualProj^.MenuList);
  Dos.Write(ActualProj^.MenuFoc, SizeOf(Integer));

  Dos.Write(ActualProj^.IdStLine, SizeOf(TIdStLine));
  Dos.Put(ActualProj^.StLIneList);
  Dos.Write(ActualProj^.StLineFoc, SizeOf(Integer));

  Dos.Write(ActualProj^.GadGetHeap, SizeOf(Boolean));
  Dos.Write(ActualProj^.GadGetClock, SizeOf(Boolean));

  Dos.Write(ActualProj^.IndexForms, SizeOf(Integer));
  Dos.Put(ActualProj^.ListForms);
  Dos.Write(ActualProj^.FormFoc, SizeOf(Integer));

  Dos.WriteStr(ActualProj^.Palette);

  Dos.Put(ActualProj^.StrList);
  Dos.Write(ActualProj^.StrFoc, SizeOf(Integer));

  StoreHistory(PStream(Dos));

  PaletteTest := ActualProj^.Palette^;


  Result := Dos.Status = stOk;
  ActualProj^.Changed := not Result;

  Dos.Done;
  message(App.Application, evBroadCast, cmEndSave, nil);
end;

function LoadTVProject(const PathFileProj : FNameStr) : Boolean;
var
  Dos  : PDosStream;
begin
  Result := FExist(PathFileProj);
  if Result then
  begin
    Result := FSize(PathFileProj) > 0;
    if Result then
    begin
      Dos := TDosStream.Init(PathFileProj, stOpen);
      Dos.Read(ConfigHeader[0],  SizeOf(TConfigHeader));
      Dos.Read(ActualProj^.WSPName[0], SizeOf(ansiChar));
      Dos.Read(ActualProj^.WSPName[1], length(ActualProj^.WSPName));
      Dos.Read(ActualProj^.WSPDesc.Length, SizeOf(Integer));
      if ActualProj^.WSPDesc.Length > 0 then
      begin
        setLength(ActualProj^.WSPDesc.Buffer, ActualProj^.WSPDesc.Length + 1);
        Dos.Read(ActualProj^.WSPDesc.Buffer[0], ActualProj^.WSPDesc.Length+1);
      end;

      ActualProj^.WSPDesktop := TTVForm(Dos.Get);

      Dos.Read(ActualProj^.LastcmConst, SizeOf(Word));
      Dos.Read(ActualProj^.LastHCConst, SizeOf(Word));

      Dos.Read(ActualProj^.Changed, SizeOf(Boolean));
      Dos.Read(ActualProj^.IdMenuBar, SizeOf(TIdMenuBar));
      ActualProj^.MenuList := PCollection(Dos.Get);
      Dos.Read(ActualProj^.MenuFoc, SizeOf(Integer));

      Dos.Read(ActualProj^.IdStLine, SizeOf(TIdStLine));
      ActualProj^.StLIneList := PCollection(Dos.Get);
      Dos.Read(ActualProj^.StLineFoc, SizeOf(Integer));

      Dos.Read(ActualProj^.GadGetHeap, SizeOf(Boolean));
      Dos.Read(ActualProj^.GadGetClock, SizeOf(Boolean));

      Dos.Read(ActualProj^.IndexForms, SizeOf(Integer));
      ActualProj^.ListForms := PCollection(Dos.Get);
      Dos.Read(ActualProj^.FormFoc, SizeOf(Integer));

      ActualProj^.Palette := Dos.ReadStr(False);

      if PaletteTest <> ActualProj^.Palette^ then
        PaletteTest := ActualProj^.Palette^;

      ActualProj^.StrList := PCollection(Dos.Get);
      Dos.Read(ActualProj^.StrFoc, SizeOf(Integer));

      LoadHistory(PSTream(Dos));

      ActualProj^.Changed := False;

      Result := Dos.Status = stOk;
      Dos.Done;
    end;
  end;
end;

function ProcSaveProject(var PathFileProj : FNameStr) : Boolean;
begin
  if PathFileProj = '' then
  begin
    if SaveAsProj(PathFileProj) then
    begin
      Result := SaveTVProject(PathFileProj, True);
    end
    else begin
      Result := False;
    end;
  end
  else begin
    Result := SaveTVProject(PathFileProj);
  end;
end;

function CanClose(var PathFileProj : FNameStr; const IdMsg : Integer = 2) : Boolean;
var
  Msg : wsShort;
  Resp: Word;
begin
  Result := True; //defaul cmNo
  Msg := getCntlMsg(IdMsg);
  Resp:= MsgBox.MessageBox(Msg, nil, mfConfirmation + mfYesNoCancel);
  case Resp of
    cmYes:
      begin
        Result := ProcSaveProject(PathFileProj);
      end;
    cmCancel:
      begin
        Result := False;
      end;
  end;
end;

function CanIContinue(var PathFileProj : FNameStr) : Boolean;
begin
  Result := CanClose(PathFileProj, 5);
end;

function CanCreateNew(var PathFileProj : FNameStr) : Boolean;
var
  Msg : wsShort;
  Resp: Word;
begin
  Result := True; //defaul cmNo
  Msg := getCntlMsg(3);
  Resp:= MsgBox.MessageBox(Msg, nil, mfConfirmation + mfYesNoCancel);
  case Resp of
    cmYes:
      begin
        Result := ProcSaveProject(PathFileProj);
      end;
    cmCancel:
      begin
        Result := False;
      end;
  end;
end;

{ TDlgNewProj }

constructor TDlgNewProj.Init(ATitle : wsShort);
var
  R            : TRect;
  P            : PView;
  HS, VS       : TScrollBar;
  FilterVal    : PFilterValidator;
begin
  if Atitle = '' then
    ATitle := 'New Project Def';
  R.Assign(0,0,46,19);
  inherited Init(R, Atitle);
  Options := Options or ofCentered;

  R.Assign(2,3,44,4);
  P := TInputLine.Init(R, 32);
  Insert(P);
  InputProjName := PInputLine(P);

  FilterVal := TFilterValidator.Init([#32, '-', '_', '+', '/', '*', 'A'..'Z', 'a'..'z', '0'..'9', #160..#167]);
  InputProjName.Validator := FilterVal; // Lo acoplamos al InputLine

  R.Assign(2,2,44,3);
  P := TLabel.Init(R, 'Project ~N~ame:', P);
  Insert(P);

  R.Assign(43,6,44,13);
  VS := TScrollBar.Init(R);
  Insert(VS);

  R.Assign(2,13,43,14);
  HS := TScrollBar.Init(R);
  Insert(HS);

  R.Assign(2,6,43,13);
  P := Editors.TMemo.Init(R, VS, HS, nil, {IndicatorComp,} 8192);
  Insert(P);
  MemoDesc := PMemo(P);

  R.Assign(2,5,44,6);
  P := TLabel.Init(R, 'Project ~D~escription:', P);
  Insert(P);

  R.Assign(10,16,20,18);
  P := TButton.Init(R, '~O~k', cmOk, bfNormal);
  Insert(P);

  R.Assign(24,16,36,18);
  P := TButton.Init(R, '~C~ancel', cmCancel, bfDefault);
  Insert(P);
end;

function TDlgNewProj.Valid(Command: Word): Boolean;
var
  Data : PWSProj;
begin
  Result := True;
  if (Command = cmCancel) or (Command = cmValid) then Exit;
  Memory.NewBuffer(Pointer(Data), SizeOf(TWSProj));

  Data^.WSPName := InputProjName.GetDataInput;
  Result := Length(Data^.WSPName) > 0;
  if Result then
    Result := not IsBlank(Data^.WSPName);
  if not Result then
  begin
    MessageBox(getCntlMsg(1), nil, mfWarning + mfOKButton);
    Data^.WSPName := '';
    InputProjName.ChangeDataInput(Data^.WSPName);
  end;

  Memory.DisposeBuffer(Pointer(Data));
end;

procedure TDlgNewProj.SetData(var Rec);
var
  Data    : TWSProj absolute Rec;
begin
  InputProjName.SetData(Data.WSPName);
  MemoDesc.SetData(Data.WSPDesc);
end;

procedure TDlgNewProj.GetData(var Rec);
var
  Data    : TWSProj absolute Rec;
  S       : shortString;
  MD      : TMemoData;
  I       : Integer;
begin
  S := InputProjName.GetDataInput;
  if S <> Data.WSPName then
  begin
    Data.WSPName := S;
    Data.Changed := True;
  end;
  if not Data.Changed then
  begin
    MemoDesc.GetData(MD);
    if MD.Length <> Data.WSPDesc.Length then
      Data.Changed := True
    else begin
      for I:=0 to MD.Length-1 do
      begin
        if MD.Buffer[I] <> Data.WSPDesc.Buffer[I] then
        begin
          Data.Changed := True;
          Break;
        end;
      end;
    end;
    if Data.Changed then
      MemoDesc.GetData(Data.WSPDesc);
    setLength(MD.Buffer, 0);
  end
  else
    MemoDesc.GetData(Data.WSPDesc);
end;

{ TWSTVRStream. }
procedure TWSTVRStream.Error(Code, Info: Integer);
var
  Msg : shortString;
  L   : array[0..1] of NativeInt;
begin
  L[0] := NativeInt(Code);
  L[1] := NativeInt(Info);
  Msg := 'Stream error while generating TVR resource file. ' +
         'Error code: %d / Info: %d';
  MessageBox(Msg, @L, mfError + mfOKButton);
end;

destructor TWSTVRStream.Done;
begin
  inherited Done;
end;

{ TCompileCMHCData. }

constructor TCompileCMHCData.Init(AcmhcName : TcmName; AcmhcValue: Word;
                     AidControl : TIdControl;
                     AcmhcFrom : TConstcmhcFrom);

begin
  inherited Init;
  cmhcName  := AcmhcName;
  cmhcValue := AcmhcValue;
  idControl := AidControl;
  strWarning:= '';
  cmhcFrom  := AcmhcFrom;
  cmOpenProc:= '';
  DataForm  := nil;            //object class WSForms.TWSFormsDat
end;

constructor TCompileCMHCData.Init(P : PCompileCMHCData);
begin
  inherited Done;
  cmhcName  := P.cmhcName;
  cmhcValue := P.cmhcValue;
  idControl := P.idControl;
  cmhcFrom  := P.cmhcFrom;
  cmOpenProc:= P.cmOpenProc;
  DataForm  := P.DataForm;     //object class WSForms.TWSFormsDat
  strWarning:= '';
end;

destructor TCompileCMHCData.Done;
begin
  cmhcName  := '';
  cmhcValue := 0;
  idControl := '';
  inherited Done;
end;

{ ******** GLOBAL & LOCAL FUN. / PROC. ******** }

function IndexOfKeyPair(const KeyCode : Word) : Integer;
var
  I : Integer;
begin
  Result := 0;
  for I:=0 to CountPairKey-1 do
  begin
    if KeyCode = CPairKey[I].KeyCode then
    begin
      Result := I;
      Break;
    end;
  end;
end;

function IndexOfKeyPair(const KeyStr : TStrKeys) : Integer;
var
  I  : Integer;
  S1 : shortString;
  S2 : shortString;
begin
  Result := 0;
  S1 := DRIVERS.strUpper(KeyStr);
  for I:=0 to CountPairKey-1 do
  begin
    S2 := DRIVERS.strUpper(CPairKey[I].KeyStr);
    if S1 = S2 then
    begin
      Result := I;
      Break;
    end;
  end;
end;

function IndexOfCmdPair(const KeyCode : Word) : Integer;
var
  I  : Integer;
begin
  Result := -1;
  for I:=0 to CountPairReservedCmd-1 do
  begin
    if KeyCode = CPairCmdCode[I].KeyCode then
    begin
      Result := I;
      Break;
    end;
  end;
end;

function IndexOfCmdPair(const KeyStr : TStrKeys) : Integer;
var
  I  : Integer;
  S1 : shortString;
  S2 : shortString;
begin
  Result := -1;
  S1 := DRIVERS.strUpper(KeyStr);
  for I:=0 to CountPairReservedCmd-1 do
  begin
    S2 := DRIVERS.strUpper(CPairCmdCode[I].KeyStr);
    if S1 = S2 then
    begin
      Result := I;
      Break;
    end;
  end;
end;

function IndexOfHCPair(const KeyCode : Word) : Integer; overload;
var
  I  : Integer;
begin
  Result := -1;
  for I:=0 to CountPairReservedHC-1 do
  begin
    if KeyCode = CPairHCCode[I].KeyCode then
    begin
      Result := I;
      Break;
    end;
  end;
end;

function IndexOfcmhcValue(ACode : Word; AColl : PCollection;
                          var AConstFrom : TConstcmhcFrom) : Integer;
var
  P : PCompileCMHCData;
  I : Integer;
begin
  Result := -1;
  AConstFrom := from_nothing;
  for I:=0 to AColl.Count-1 do
  begin
    P := AColl.At(I);
    if P.cmhcValue = ACode then
    begin
      Result := I;
      AConstFrom := P.cmhcFrom;
      Break;
    end;
  end;
end;

function IndexOfcmhcValue(AKey : TStrKeys; AColl : PCollection;
                          var AConstFrom : TConstcmhcFrom) : Integer;
var
  P : PCompileCMHCData;
  I : Integer;
  S1: shortString;
  S2: shortString;
begin
  Result := -1;
  AConstFrom := from_nothing;
  S1 := DRIVERS.strUpper(AKey);
  for I:=0 to AColl.Count-1 do
  begin
    P := AColl.At(I);
    S2 := DRIVERS.strUpper(P.cmhcName);
    if S1 = S2 then
    begin
      Result := I;
      AConstFrom := P.cmhcFrom;
      Break;
    end;
  end;
end;

function IndexOfHCPair(const KeyStr : TStrKeys) : Integer; overload;
var
  I  : Integer;
  S1 : shortString;
  S2 : shortString;
begin
  Result := -1;
  S1 := DRIVERS.strUpper(KeyStr);
  for I:=0 to CountPairReservedHC-1 do
  begin
    S2 := DRIVERS.strUpper(CPairHCCode[I].KeyStr);
    if S1 = S2 then
    begin
      Result := I;
      Break;
    end;
  end;
end;

function GetKeyName(const KeyCode : Word) : shortString;
var
  I  : Integer;
begin
  Result := CPairKeyCompile[0].KeyStr;
  for I:=1 to CountPairKey-1 do
  begin
    if CPairKeyCompile[I].KeyCode = KeyCode then
    begin
      Result := CPairKeyCompile[I].KeyStr;
      Break;
    end;
  end;
end;


function ConvertReservedCmdtoKey(cmd : Word) : Word;
begin
  Result := kbNoKey;
  case cmd of
    cmQuit:
      begin
        Result := kbAltX;
      end;
    cmMenu:
      begin
        Result := kbF10;
      end;
    cmClose:
      begin
        Result := kbAltF3;
      end;
    cmZoom:
      begin
        Result := kbF5;
      end;
    cmResize:
      begin
        Result := kbCtrlF5;
      end;
    cmNext:
      begin
        Result := kbF6;
      end;
    cmPrev:
      begin
        Result := kbShiftF6;
      end;
  end;
end;

function BuildMenuBar : PMenu;
var
  I      : Integer;
  P      : PWSMenuItem;
  APrev  : PMenuItem;
  ANext  : PMenuItem;
begin
  Result := nil;
  if (ActualProj^.MenuList <> nil) and (ActualProj^.MenuList.Count > 0) then
  begin
    APrev:= nil;
    for I:=0 to ActualProj^.MenuList.Count-1 do
    begin
      P := ActualProj^.MenuList.At(I);
      ANext := P.CreateMenuItem(Aprev);
      if APrev <> nil then
        APrev.Next := ANext;
      APrev := ANext;
      if Result = nil then
        Result := NewMenu(ANext);
    end;
  end;
end;

function BuildStringMenuBar(AColl : PCollection) : PMenu;
var
  I      : Integer;
  P      : PWSMenuItem;
  APrev  : PMenuItem;
  ANext  : PMenuItem;
  sLine  : shortString;
  PLine  : PStringLine;
begin
  Result := nil;
  if (ActualProj^.MenuList <> nil) and (ActualProj^.MenuList.Count > 0) then
  begin
    APrev:= nil;
    for I:=0 to ActualProj^.MenuList.Count-1 do
    begin
      P := ActualProj^.MenuList.At(I);
      ANext := P.CompileMenuItem(APrev, AColl, sLine);
      if APrev <> nil then
        APrev.Next := ANext;
      APrev := ANext;
      if Result = nil then
        Result := NewMenu(ANext);
    end;
    PLine := AColl.At(0);
    PLine.Line := 'NewMenu('+PLine.Line;

    PLine := AColl.At(AColl.Count-1);
    SLine := PLine.Line;

    SLIne := SLIne + ' nil';
    for I:=0 to ActualProj^.MenuList.Count do
      SLIne := SLIne + ')';
    SLIne := SLIne + ';';

    PLine.Line := SLine;
  end;
end;

function BuildStatusLine : PStatusDef;
var
  I      : Integer;
  P      : PWSStLineItem;
  APrev  : PStatusDef;
  ANext  : PStatusDef;
begin
  Result := nil;
  if (ActualProj^.StLIneList <> nil) and (ActualProj^.StLIneList.Count > 0) then
  begin
    APrev:= nil;
    for I:=0 to ActualProj^.StLIneList.Count-1 do
    begin
      P := ActualProj^.StLIneList.At(I);
      ANext := P.CreateStatusDefItem(Aprev);
      if APrev <> nil then
        APrev.Next := ANext;

      APrev := ANext;
      if Result = nil then
        Result := ANext;
    end;
  end;
end;

function BuildStringStatusLine(AColl : PCollection) : PStatusDef;
var
  I      : Integer;
  P      : PWSStLineItem;
  APrev  : PStatusDef;
  ANext  : PStatusDef;
  sLine  : shortString;
  PLine  : PStringLine;
begin
  Result := nil;
  sLine  := '';
  if (ActualProj^.StLIneList <> nil) and (ActualProj^.StLIneList.Count > 0) then
  begin
    APrev:= nil;
    for I:=0 to ActualProj^.StLIneList.Count-1 do
    begin
      P := ActualProj^.StLIneList.At(I);
      ANext := P.CompileStatusDef(Aprev, AColl, sLine);
      if APrev <> nil then
        APrev.Next := ANext;

      APrev := ANext;
      if Result = nil then
        Result := ANext;
    end;
    PLine := AColl.At(AColl.Count-1);
    PLine.Line := PLine.Line + 'nil';
    for I:=0 to ActualProj^.StLIneList.Count-1 do
      PLine.Line := PLine.Line + ')';
    PLine.Line := PLine.Line + ';';
  end;
end;

function BuildStringRect(const R : objects.TRect) : shortString;
var
  S : String;
begin
  S := 'R.Assign(X1, Y1, X2, Y2);';
  S := S.Replace('X1', R.A.X.ToString);
  S := S.Replace('Y1', R.A.Y.ToString);
  S := S.Replace('X2', R.B.X.ToString);
  S := S.Replace('Y2', R.B.Y.ToString);
  Result := shortString(S);
end;

function BuildWinOptions(AOpts : Word;
                         const AInstance : shortString = '') : TArray<shortString>;
var
  S, SL : String;
  L, Ix : Integer;

  procedure addOption(S1 : String);
  begin
    if S <> '' then
      S := S + ' or ' + S1
    else
      S := S1;
  end;

begin
  S := '';
  if (AOpts and ofSelectable) <> 0  then
    addOption('ofSelectable');
  if (AOpts and ofTopSelect) <> 0  then
    addOption('ofTopSelect');
  if (AOpts and ofFirstClick) <> 0  then
    addOption('ofFirstClick');
  if (AOpts and ofFramed) <> 0  then
    addOption('ofFramed');
  if (AOpts and ofPreProcess) <> 0  then
    addOption('ofPreProcess');
  if (AOpts and ofPostProcess) <> 0  then
    addOption('ofPostProcess');
  if (AOpts and ofBuffered) <> 0  then
    addOption('ofBuffered');
  if (AOpts and ofTileable) <> 0  then
    addOption('ofTileable');

  if (AOpts and ofCentered) <> 0  then
  begin
    if ((AOpts and ofCenterX) <> 0) and ((AOpts and ofCenterY) <> 0)  then
      addOption('ofCentered')
    else if ((AOpts and ofCenterX) <> 0) then
      addOption('ofCenterX')
    else if ((AOpts and ofCenterY) <> 0) then
      addOption('ofCenterY');
  end;

  if (AOpts and ofValidate) <> 0  then
    addOption('ofValidate');
  if (AOpts and ofVersion20) <> 0  then
    addOption('ofVersion20');
  if (AOpts and ofReserved) <> 0  then
    addOption('ofReserved');

  if S = '' then
    S := 'ofNull';

  if AInstance = '' then
    S := '  Options := ' + S + ';'
  else
    S := '  ' + String(AInstance) + '.Options := ' + S + ';';

  if S.Length > 80 then
  begin
    SL := '';
    L := 0;
    repeat
      Ix := S.IndexOf('or');
      if Ix > -1 then
      begin
        if SL.Length + Ix > 80 then
        begin
          Inc(L);
          setLength(Result, L);
          Result[L-1] := shortString(SL);
          SL := '             ';
        end;
        SL := SL + S.Substring(0, Ix + 3);
        S := S.Substring(Ix+3);
      end;
    until (Ix = -1);
    if SL.Length > 0 then
    begin
      if SL.Length + S.Length > 80 then
      begin
        Inc(L);
        setLength(Result, L);
        Result[L-1] := shortString(SL);
        SL := S;
        if SL.Length > 0 then
        begin
          SL := '             ' + SL;
          Inc(L);
          setLength(Result, L);
          Result[L-1] := shortString(SL);
        end;
      end
      else begin
        SL := SL + S;
        Inc(L);
        setLength(Result, L);
        Result[L-1] := shortString(SL);
      end;
    end;
  end
  else begin
    setLength(Result, 1);
    Result[0] := shortString(S);
  end;
end;

function BuildWinFlags(AFlag : Byte) : shortString;

  procedure addFlags(S1 : shortString);
  begin
    if Result <> '' then
      Result := Result + ' or ' + S1
    else
      Result := S1;
  end;

begin
  Result := '';
  if (AFlag and wfMove) <> 0  then
    addFlags('wfMove');
  if (AFlag and wfGrow) <> 0  then
    addFlags('wfGrow');
  if (AFlag and wfClose) <> 0  then
    addFlags('wfClose');
  if (AFlag and wfZoom) <> 0  then
    addFlags('wfZoom');

  if Result = '' then
    Result := 'wfNull';

  Result := '  Flags := ' + Result + ';';
end;

function BuildWinGrow(AGrow : Byte;
                      const AInstance : shortString = '') : shortString;

  procedure addGrow(S1 : shortString);
  begin
    if Result <> '' then
      Result := Result + ' or ' + S1
    else
      Result := S1;
  end;

begin
  Result := '';
  if (AGrow and gfGrowLoX) <> 0  then
    addGrow('gfGrowLoX');
  if (AGrow and gfGrowLoY) <> 0  then
    addGrow('gfGrowLoY');
  if (AGrow and gfGrowHiX) <> 0  then
    addGrow('gfGrowHiX');
  if (AGrow and gfGrowHiY) <> 0  then
    addGrow('gfGrowHiY');
  if (AGrow and gfGrowRel) <> 0  then
    addGrow('gfGrowRel');

  if Result = '' then
    Result := 'gfNull';

  if AInstance = '' then
    Result := '  GrowMode := ' + Result + ';'
  else
    Result := '  ' + AInstance + '.GrowMode := ' + Result + ';';
end;

function BuildWinDrag(ADrag : Byte;
                      const AInstance : shortString = '') : shortString;

  procedure addDrag(S1 : shortString);
  begin
    if Result <> '' then
      Result := Result + ' or ' + S1
    else
      Result := S1;
  end;

begin
  Result := '';
  if (ADrag and dmDragMove) <> 0  then
    addDrag('dmDragMove');
  if (ADrag and dmDragGrow) <> 0  then
    addDrag('dmDragGrow');
  if (ADrag and dmLimitLoX) <> 0  then
    addDrag('dmLimitLoX');
  if (ADrag and dmLimitLoY) <> 0  then
    addDrag('dmLimitLoY');
  if (ADrag and dmLimitHiX) <> 0  then
    addDrag('dmLimitHiX');
  if (ADrag and dmLimitHiY) <> 0  then
    addDrag('dmLimitHiY');

  if Result = '' then
    Result := 'dmNull';

  if AInstance = '' then
    Result := '  DragMode := ' + Result + ';'
  else
    Result := '  ' + AInstance + '.DragMode := ' + Result + ';';
end;

function BuildStringLine(Indent, MaxLineLen : Integer;
                         AText : shortString;
                         var LenArray : Integer;
                         const SameIndent : Boolean = False) : TArray<shortString>;
var
  S1, S2    : shortString;
  I, L, iLen: Integer;
  J         : Integer;
  isEnter   : Boolean;
  LAux      : Integer;
begin
  LenArray := 0;
  if MaxLineLen = 0 then
    MaxLineLen := 80;
  L := Length(AText);
  if L = 0 then
  begin
    Inc(LenArray);
    setLength(Result, LenArray);
    Result[LenArray-1] := #39#39;
    Exit;
  end;
  isEnter := False;

  iLen := Indent;
  S1 := #39;
  for I:=1 to L do
  begin
    IsEnter := False;
    if AText[I] = #13 then
    begin
      S1 := S1 + #39 + '#13';
      LAux := Length(S1) + iLen;
      if (I < L-1) and (Laux < MaxLineLen-1) then
        S1 := S1 + #39;
      IsEnter := True;
    end
    else if AText[I] = #10 then
    begin
      IsEnter := (I = L);
    end
    else if AText[I] = #3 then
    begin
      S1 := S1 + #39 + '#03';
      LAux := Length(S1) + iLen;
      if (I < L-1) and (Laux < MaxLineLen-1) then
        S1 := S1 + #39;
      IsEnter := Laux >= MaxLineLen-1;
    end
    else if AText[I] = #5 then
    begin
      S1 := S1 + #39 + '#05';
      LAux := Length(S1) + iLen;
      if (I < L-1) and (Laux < MaxLineLen-1) then
        S1 := S1 + #39;
      IsEnter := Laux >= MaxLineLen-1;
    end
    else if AText[I] = #39 then
    begin
      S1 := S1 + #39 + '#39';
      LAux := Length(S1) + iLen;
      if (I < L-1) and (Laux < MaxLineLen-1) then
        S1 := S1 + #39;
      IsEnter := Laux >= MaxLineLen-1;
    end
    else
      S1 := S1 + AText[I];

    if Length(S1) >= 2 then
    begin
      S2 := '';
      for J:=1 to Length(S1) do
      begin
        if (S1[J] = #39) then
        begin
          if Length(S2) > 0 then
          begin
            if S2[Length(S2)] = #39 then
            begin
              Dec(S2[0]);
            end
            else
              S2 := S2 + S1[J];
          end
          else
            S2 := S2 + S1[J];
        end
        else
        S2 := S2 + S1[J];
      end;
      S1 := S2;
    end;

    if (iLen + Length(S1)) >= MaxLineLen  then
    begin
      if not IsEnter then
        S1 := S1 + #39;

      if I < L then
      begin
        S1 := S1 + '+';
      end;

      Inc(LenArray);
      setLength(Result, LenArray);
      Result[LenArray-1] := S1;
      S1 := #39;
      if not SameIndent then
        iLen := 2
      else
        iLen := Indent;
    end;
  end;

  if Length(S1) > 1 then
  begin
    if not IsEnter then
      S1 := S1 + #39;

    Inc(LenArray);
    setLength(Result, LenArray);
    Result[LenArray-1] := S1;
  end
  else begin
    if LenArray > 0 then
    begin
      S1 := Result[LenArray-1];
      if S1[Length(S1)] <> #39 then
        S1 := S1 + #39;
      Result[LenArray-1] := S1;
    end;
  end;
end;

function BuildStringClusterNewSItem(sInit : shortString;
                                    strColl : PStringCollection) : TArray<shortString>;
var
  I, J  : Integer;
  P     : PString;
  sLine : shortString;
  sBlank: shortString;
  Len   : Integer;
  Count : Integer;
  A     : TArray<shortString>;
  Coma  : Integer;
begin
  Len := 0;
  setLength(Result, Len);
  sBlank:= '';
  for I:=1 to Length(sInit) do
    sBlank := sBlank + ' ';

  sLine := sInit;
  Coma := 0;
  for I:=0 to strColl.Count-1 do
  begin
    P := strColl.At(I);
    sLine := sLine + 'NewSItem(';
    A := BuildStringLine(Length(sLine), 80, P^, Count, True);
    for J:=0 to Count-1 do
    begin
      sLine := sLine + A[J];
      Inc(Len);
      setLength(Result, Len);
      Result[Len-1] := sLine;
      sLIne := sBlank;
    end;
    Result[Len-1] := Result[Len-1] + ',';
    Inc(Coma);
  end;
  Inc(Len);
  setLength(Result, Len);
  sLine := sBlank + 'nil)';
  Result[Len-1] := sLine;

  for I:=1 to Coma do
    Result[Len-1] := Result[Len-1] + ')';
  Result[Len-1] := Result[Len-1] + ';';
end;

function BuildCharFromTMemo(Indent: Integer;
                            Data : TMemoData) : TArray<shortString>;
var
  I     : Integer;
  sLine : shortString;
  sBlank: shortString;
  sChar : shortString;
  Len   : Integer;
  B     : Byte;
begin
  Len := 1;
  setLength(Result, Len);
  sBlank:= '';
  for I:=1 to Indent do
    sBlank := sBlank + ' ';

  sLine := '';
  for I:=0 to Data.Length-1 do
  begin
    B := Byte(Data.Buffer[I]);
    if (B < 32) or (B = 39)  then
      sChar := '#$'+BH(B)
    else
      sChar := ansichar(#39) + Data.Buffer[I] + ansichar(#39);
    if I < Data.Length-1 then
      sChar := sChar + ',';
    sLine := sLine + sChar;
    if (Indent + Length(sLine)) > 80 then
    begin
      Result[Len-1] := sLine;
      if I < Data.Length-1 then
      begin
        Inc(Len);
        setLength(Result, Len);
        sLIne := sBlank;
      end
      else begin
        Result[Len-1] := Result[Len-1] + ',#0';
      end;
      Indent := 0;
    end
    else if I = Data.Length-1 then
    begin
      Result[Len-1] := sLine + ',#0';
    end;
  end;
  if Data.Length = 0 then
  begin
    Result[Len-1] := '#0';
  end;
end;

function BuildCharFromPAnsiChar(Indent: Integer;
                                Data : PAnsiChar) : TArray<shortString>;
var
  I      : Integer;
  sLine  : shortString;
  sBlank : shortString;
  sChar  : shortString;
  Len    : Integer;
  B      : Byte;
  P      : PByte;
  LenAnsi: Integer;
begin
  LenAnsi := Length(Data);
  Len := 1;
  setLength(Result, Len);
  sBlank:= '';
  for I:=1 to Indent do
    sBlank := sBlank + ' ';

  sLine := '';
  P := PByte(Data);
  for I:=0 to LenAnsi-1 do
  begin
    B := Byte(P^);
    sChar := '#$'+BH(B);
    sLine := sLine + sChar;
    if (Indent + Length(sLine)) > 80 then
    begin
      Result[Len-1] := sLine;
      if I < LenAnsi-1 then
      begin
        Result[Len-1] := Result[Len-1] + ' +';
        Inc(Len);
        setLength(Result, Len);
        Result[Len-1] := '';
        sLIne := sBlank;
      end
      else begin
        Result[Len-1] := Result[Len-1] + '#$00';
      end;
      Indent := 0;
    end
    else if I = LenAnsi-1 then
    begin
      Result[Len-1] := sLine + '#$00';
    end;
    Inc(P);
  end;
  if LenAnsi = 0 then
  begin
    Result[Len-1] := '#$00';
  end;
end;

procedure GetHCFromMenuBar(var HC : TPairArray);
var
  I : Integer;
  P : PWSMenuItem;
begin
  if (ActualProj^.MenuList <> nil) and (ActualProj^.MenuList.Count > 0) then
  begin
    for I:=0 to ActualProj^.MenuList.Count-1 do
    begin
      P := ActualProj^.MenuList.At(I);
      P.GetHC(HC);
    end;
  end;
end;

procedure FormShowHide(const Hide : Boolean = True);
var
  I : Integer;
  D : PWSFormsDat;
begin
  if ActualProj = nil then Exit;
  if ActualProj^.ListForms = nil then Exit;
  if ActualProj^.ListForms.Count = 0 then Exit;

  for I:=0 to ActualProj^.ListForms.Count-1 do
  begin
    D := ActualProj^.ListForms.At(I);
    if D.Form <> nil then
    begin
      if D.Form.FormDat.IsOpen = True then
      begin
        if Hide then
        begin
          D.Form.Hide;
          message(App.Application, evBroadCast, cmFreeForm, D.Form);
        end
        else begin
          message(App.Application, evBroadCast, cmInsForm, D.Form);
          D.Form.Show;
          D.IsOpen := True;
        end;
        if Hide then
          D.Form.Modif := False;
      end;
    end;
  end;
end;

function ModifiedWSForm : Boolean;
var
  I : Integer;
  D : PWSFormsDat;
begin
  Result := False;
  if ActualProj = nil then Exit;
  if ActualProj^.ListForms = nil then Exit;
  if ActualProj^.ListForms.Count = 0 then Exit;

  for I:=0 to ActualProj^.ListForms.Count-1 do
  begin
    D := ActualProj^.ListForms.At(I);
    if D.Form <> nil then
    begin
      Result := D.Form.Modif;
      if Result then
        Break;
    end;
  end;
end;

function IndexOfFormsList(const DlgName : shortString) : Integer;
var
  I : Integer;
  P : PWSFormsDat;
  S1, S2 : shortString;
begin
  Result := -1;
  if ActualProj^.ListForms = nil then Exit;
  S1 := DRIVERS.strUpper(DlgName);

  for I:=0 to ActualProj^.ListForms.Count-1 do
  begin
    P := ActualProj^.ListForms.At(I);
    S2 := DRIVERS.strUpper(P.Name);
    if (S1 = S2) then
    begin
      Result := I;
      Break;
    end;
  end;
end;

function GetFormByName(const DlgName : shortString) : Pointer;
var
  Indx : Integer;
begin
  Result := nil;
  Indx := IndexOfFormsList(DlgName);
  if Indx > -1 then
    Result := ActualProj^.ListForms.At(Indx);
end;

procedure ReloadFormsProject;
var
  I : Integer;
  P : PWSFormsDat;
  FocusD : PWSFormDesign;
begin
  if ActualProj^.ListForms = nil then Exit;
  FocusD := nil;
  for I:=0 to ActualProj^.ListForms.Count-1 do
  begin
    P := ActualProj^.ListForms.At(I);
    if (P.Form <> nil) and (P.Form.FormDat.IsOpen) then
    begin
      if P.Form.Position = 0 then
        FocusD := P.Form;
      message(App.Application, evBroadCast, cmInsForm, P.Form);
    end;
  end;
  if FocusD <> nil then
    FocusD.Select;
end;

function GetFocusFormDesign : Pointer;
var
  I : Integer;
  P : PWSFormsDat;
begin
  Result := nil;
  if ActualProj^.ListForms = nil then Exit;
  for I:=0 to ActualProj^.ListForms.Count-1 do
  begin
    P := ActualProj^.ListForms.At(I);
    if (P.Form <> nil) and (P.Form.FormDat.IsOpen) then
    begin
      P.Form.Focused := (P.Form.State and sfSelected) <> 0;
      if P.Form.Focused then
        Result := P.Form;
    end;
  end;
end;

function GetCntlDim(Id : TChildsForm) : TDimCntls;
var
  I : Integer;
begin
  Result := CADimCntls[0];
  for I:=0 to CountCntlForm do //-1 do
  begin
    if CADimCntls[I].Id = Id then
    begin
      Result := CADimCntls[I];
      Break;
    end;
  end;
end;

procedure GetDimMinMaxToGrow(Id : TChildsForm; View : PView; var Min, Max : TPoint);
var
  DimCntl : TDimCntls;
begin
  DimCntl := GetCntlDim(Id);
  Min := DimCntl.Min;
  if DimCntl.Max.X = -1 then
  begin
    Max.X := View.Owner.Size.X - View.Origin.X - 1;
  end
  else
    Max.X := DimCntl.Max.X;

  if DimCntl.Max.Y = -1 then
  begin
    Max.Y := View.Owner.Size.Y - View.Origin.Y - 1;
  end
  else
    Max.Y := DimCntl.Max.Y;
end;

procedure GetMinMaxToCntlMove(View : PView; var Min, Max : TPoint);
var
  R : TRect;
begin
  View.Owner.GetExtent(R);
  R.Grow(-1, -1);
  Min.Assign(1, 1);
  Max.Assign(View.Owner.Size.X-1, View.Owner.Size.Y-1);
end;

function GetLimitSize(R : TRect; PosPoint : TPoint; var Size : TPoint) : Boolean;
begin
  Size.Assign(0, 0);
  Result := R.Contains(PosPoint);
  if Result then
  begin
    Size.X := R.B.X - PosPoint.X;
    Size.Y := R.B.Y - PosPoint.Y;
  end;
end;

procedure PutShortStringToMemoData(var MemoData : TMemoData; S : shortString);
var
  L : Integer;
begin
  L := Length(S);
  if Length(MemoData.Buffer) < L + 1  then
    setLength(MemoData.Buffer, L + 1);
  FillChar(MemoData.Buffer[0], L + 1, 0);
  if L > 0 then
    Move(S[1], MemoData.Buffer[0], L);
end;

procedure ConvertMemoDatToStaticText(MemoData : TMemoData; var StText : shortString);
var
  S : String;
  I : Integer;
  L : Integer;
begin
  S := '';
  L := Length(MemoData.Buffer);
  I := 0;
  while I < L do
  begin
    if MemoData.Buffer[I] <> #0 then
    begin
      if MemoData.Buffer[I] = ansichar('#') then
      begin
        if I+1 < L then
        begin
          if MemoData.Buffer[I+1] = ansichar('3') then
          begin
            S := S + #3;
            Inc(I);
          end
          else if MemoData.Buffer[I+1] = ansichar('5') then
          begin
            S := S + #5;
            Inc(I);
          end
          else
            S := S + Chr(Ord(MemoData.Buffer[I]));
        end;
      end
      else
        S := S + Chr(Ord(MemoData.Buffer[I]));
    end
    else
      Break;
    Inc(I);
  end;
  StText := shortString(S);
end;

procedure ConvertStaticTextToMemoDat(StText : shortString; var MemoData : TMemoData);
var
  I      : Integer;
  L1, L2 : Integer;
  SAux   : shortString;
begin
  sAux := '';
  L1 := Length(StText);
  for I:=1 to L1 do
  begin
    if StText[I] = ansichar(#3) then
    begin
      L2 := Length(sAux);
      if L2+2 <= 255 then
        sAux := sAux + '#3';
    end
    else if StText[I] = ansichar(#5) then
    begin
      L2 := Length(sAux);
      if L2+2 <= 255 then
        sAux := sAux + '#5';
    end
    else begin
      L2 := Length(sAux);
      if L2+1 <= 255 then
        sAux := sAux + StText[I];
    end;
    if Length(sAux) = 255 then
      Break;
  end;

  L1 := Length(sAux);
  L2 := Length(MemoData.Buffer);
  if L2 < L1 + 1 then
  begin
    L2 := L1 + 1;
    setLength(MemoData.Buffer, L2);
  end;
  FillChar(MemoData.Buffer[0], L1+1, 0);
  move(sAux[1], MemoData.Buffer[0], L1);
  MemoData.Length := L1;
end;

function CheckMemoDataNotBlank(MemoData : TMemoData) : Boolean;
var
  S : shortString;
  I : Integer;
  N : Integer;
begin
  Result := MemoData.Length > 0;
  if Result then
  begin
    ConvertMemoDatToStaticText(MemoData, S);
    S := DRIVERS.strUpper(S);
    N := 0;
    for I:=1 to Length(S) do
    begin
      Result := S[I] in [#33..#126];
      if Result then
        Inc(N);
    end;
    Result := N > 3;
  end;
end;


function CheckHCNOCONTEXT(sName, sVal : ShortString) : Boolean;
begin
  sName := DRIVERS.strUpper(sName);
  Result := (sName = 'HCNOCONTEXT') and (sVal = '0');
end;

function CheckCMVALID(sName, sVal : ShortString) : Boolean;
begin
  sName := DRIVERS.strUpper(sName);
  Result := (sName = 'CMVALID') and (sVal = '0');
end;

procedure InitDataWSProj;
var
  I : TChildsForm;
begin
  Memory.NewBuffer(Pointer(ActualProj), SizeOf(TWSProj));
  ActualProj^.WSPDesktop := nil;
  ActualProj^.LastcmConst:= cmOwner + 1;
  ActualProj^.LastHCConst:= hcOwner + 1;
  //data new
  ActualProj^.Changed    := False;
  ActualProj^.IdMenuBar  := '';
  ActualProj^.MenuList   := nil;
  ActualProj^.MenuFoc    := -1;

  ActualProj^.IdStLine   := '';
  ActualProj^.StLIneList := nil;
  ActualProj^.StLineFoc  := -1;

  ActualProj^.GadGetHeap := False;
  ActualProj^.GadGetClock:= False;

  ActualProj^.IndexForms := 0;
  ActualProj^.ListForms  := nil;
  ActualProj^.FormFoc    := -1;

  ActualProj^.Palette    := nil;
  ActualProj^.StrList    := nil;
  ActualProj^.StrFoc     := -1;

  Memory.NewBuffer(Pointer(DataObj), SizeOf(TWSDataObj));
  DataObj^.Data1 := nil;
  DataObj^.Data2 := nil;
  DataObj^.Tag   := -1;

  for I := Low(TChildsForm) to High(TChildsForm) do
    Inc(SizeChilds);
end;

procedure DoneDataWSProj;
begin
  if ActualProj <> nil then
  begin
    setLength(ActualProj^.WSPDesc.Buffer, 0);
  end;
  Memory.DisposeBuffer(Pointer(ActualProj));
  Memory.DisposeBuffer(Pointer(DataObj));
end;

initialization
  InitDataWSProj;

finalization
  DoneDataWSProj;


end.
