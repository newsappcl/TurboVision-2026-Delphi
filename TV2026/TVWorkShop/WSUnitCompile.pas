unit WSUnitCompile;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Memory, Views, Menus, Dialogs, App, MsgBox,
     WSGlobals, WSDefs, TVForm, WSForms, WSControls;

type
  TWSUnitCompile = class;
  TWSListCompileControl = class;

  PWSUnitCompile = TWSUnitCompile;
  PWSListCompileControl = TWSListCompileControl;

  TWSListCompileControl = class(TCollection)
    procedure FreeItem(Item: Pointer); override;
  end;

  TWSUnitCompile = class(TVObject)
    DataForm   : PWSFormsDat;
    FName      : FNameStr;
    FormName   : TWSFormName;
    CodePas    : PCollection;  //uinit PAS code: PStringLine objects
    CodeConst  : PCollection;  //constructor code: PStringLine objects
    CodeDone   : PCollection;
    CntlCompile: PWSListCompileControl;
    FUnitName  : shortString;
    FUsesUnits : shortString;
    FFilePAS   : FNameStr;
    constructor Init(const ADataForm : PWSFormsDat;
                     const AName: FNameStr;
                     const AcmColl, AhcColl : PCollection;
                     ACRezFile : PResourceFile); reintroduce;
    destructor Done; override;
    function GetDataStruct : PCollection;
  private
    cmConst, hcConst : PCollection;
    CRezFile     : PResourceFile;
    HasFields    : Boolean;
    HasCmd       : Boolean;
    HasIdConst   : Boolean;
    HasEvBrdC    : Boolean;
    HasSBar      : Boolean;
    HasPublicVar : Boolean;
    HasPublicLoad: Boolean;
    HasPublicDone: Boolean;
    HasLocalVar  : Boolean;
    HasDelSizeLim: Boolean;
    CheckPalette : Boolean;
    function ProcessClassDone : PCollection;
    function ProcessUsesUnits : shortString;
    function ProcessTemplate : PCollection;
    procedure PutcmForm;
    procedure PuthcForm; overload;
    procedure PuthcForm(Cntl : PCntlCompileData); overload;
    procedure ProcessControlsHeader;
    procedure InsertConstructor;
    procedure InsertCommandConst;
    procedure InsertCommandEvent;
    function ConstructorCreate : PCollection;
    procedure InsertLoadConstructor;
    procedure ProcessRecordStruct;
    procedure DeleteRecordStruct;
    procedure EmbedFormInTVR;
    procedure InsertIdConst;
    procedure InsertEvBroadCastCMD;
    procedure InsertPublicScrollBar;
    procedure InsertPublicVar;
    procedure InsertPublicLoad;
    procedure InsertPublicDone;
    procedure InsertLocalVar;
    procedure DeleteSizeLimits;
    procedure InsertPublicDataRec;
    procedure InsertPalette;
  end;

implementation

uses System.SysUtils, WSCompiling;

{ TWSListCompileControl }
procedure TWSListCompileControl.FreeItem(Item: Pointer);
var
  P : PCntlCompileData;
begin
  if Item <> nil then
  begin
    P := PCntlCompileData(Item);
    if P^.CntlCode <> nil then
      P^.CntlCode.Done;
    if P^.Instance <> nil then
      P^.Instance.Done;
    if P^.VS <> nil then
      P^.VS.Done;
    if P^.HS <> nil then
      P^.HS.Done;
    if P^.Link <> nil then
      P^.Link.Done;
    if P^.RecordList <> nil then
      P^.RecordList.Done;
    if P^.WSParams <> nil then
      P^.WSParams.Done;
    if P^.WSRecDat <> nil then
      P^.WSRecDat.Done;
    if P^.ListEvBCast <> nil then
      P^.ListEvBCast.Done;
    if P^.RezOLNode <> nil then
      P^.RezOLNode.Done;

    Memory.DisposeBuffer(Item);
  end;
end;


{ TWSUnitCompile }
constructor TWSUnitCompile.Init(const ADataForm : PWSFormsDat;
                                const AName: FNameStr;
                                const AcmColl, AhcColl : PCollection;
                                ACRezFile : PResourceFile);
begin
  inherited Init;
  FName := AName;
  DataForm := ADataForm;
  FormName := DataForm.Name;
  FFilePAS := FName + '.' + FormName + '.pas';
  FUnitName:= FName + '.' + FormName + ' in ' + #39 + FFilePAS + #39;

  cmConst      := AcmColl;
  hcConst      := AhcColl;
  CRezFile     := ACRezFile;
  CntlCompile  := nil;
  HasFields    := False;
  HasCmd       := False;
  HasIdConst   := False;
  HasEvBrdC    := False;
  HasSBar      := False;
  HasPublicVar := False;
  HasPublicLoad:= False;
  HasPublicDone:= False;
  HasLocalVar  := False;
  HasDelSizeLim:= False;
  CheckPalette := False;

  CompilingForm.setForms(DataForm.Name);
  CompilingForm.setCurrProgressBar;
  CompilingForm.setProcess(FFilePAS);

  CodeDone    := ProcessClassDone;
  FUsesUnits  := ProcessUsesUnits;
  CodePas     := ProcessTemplate;
  PutcmForm;
  PuthcForm;
  ProcessControlsHeader;
  CodeConst := ConstructorCreate;
  InsertConstructor;
  InsertLoadConstructor;
  if HasFields then
  begin
    DataForm.DataStruct := True;
    ProcessRecordStruct;
  end
  else
    DeleteRecordStruct;

  if HasCmd then
  begin
    InsertCommandConst;
    InsertCommandEvent;
  end;
  EmbedFormInTVR;
  if HasIdConst then
  begin
    InsertIdConst;
  end;
  if HasEvBrdC then
  begin
    InsertEvBroadCastCMD;
  end;
  if HasSBar then
  begin
    InsertPublicScrollBar;
  end;
  if HasPublicVar then
  begin
    InsertPublicVar;
  end;
  if HasPublicLoad then
  begin
    InsertPublicLoad;
  end;
  if HasPublicDone then
  begin
    InsertPublicDone;
  end;
  if HasLocalVar then
  begin
    InsertLocalVar;
  end;
  if HasDelSizeLim then
  begin
    DeleteSizeLimits;
  end;
  if (DataForm.DataStruct) and (DataForm.FormType = ft_window) then
  begin
    InsertPublicDataRec;
  end;
  if CheckPalette then
  begin
    InsertPalette;
  end;
end;

destructor TWSUnitCompile.Done;
begin
  if CodePas <> nil then
    CodePas.Done;
  if CodeConst <> nil then
    CodeConst.Done;
  if CntlCompile <> nil then
    CntlCompile.Done;
  if CodeDone <> nil then
    CodeDone.Done;
  inherited Done;
end;

{ private }

function TWSUnitCompile.ProcessClassDone : PCollection;
begin
  Result := TCollection.Init(5, 2);
end;

function TWSUnitCompile.ProcessUsesUnits : shortString;
var
  I, J : Integer;
  P    : PWSFormCntlDat;
  sUnit: shortString;
  A    : TArray<shortString>;
  Len  : Integer;
  Chk  : Boolean;
begin
  Result := '';
  if DataForm.Childs = nil then Exit;
  if DataForm.Childs.Count = 0 then Exit;
  Len := 0;
  for I:=0 to DataForm.Childs.Count-1 do
  begin
    P := DataForm.Childs.At(I);
    sUnit := GetNativeUnitName(P.TypeChild.KeyCode);
    if (sUnit <> '') and (sUnit <> 'Dialogs') and (sUnit <> 'Views') then
    begin
      Chk := True;
      for J:=0 to Len-1 do
      begin
        if sUnit = A[J] then
        begin
          Chk := False;
          Break;
        end;
      end;

      if Chk then
      begin
        Inc(Len);
        setLength(A, Len);
        A[Len-1] := sUnit;
        if Result <> '' then
          Result := Result + ', ' + sUnit
        else
          Result := sUnit;
      end;
    end;
  end;
  if Result <> '' then
    Result := Result + ';';
end;

function TWSUnitCompile.ProcessTemplate : PCollection;
var
  F  : TextFile;
  S  : String;
  S1 : shortString;
  P  : PStringLine;
  Ix : Integer;
  sOwner : String;
  sReg : String;
  ImpFound : Boolean;
begin
  ImpFound := False;
  sOwner := String(DataForm.Name);
  sReg := DataForm.FObjType.ToString;
  Result := TCollection.Init(10, 5);
  AssignFile(F, TVWSOwnerPAS);
  Reset(F);
  while not eof(F) do
  begin
    Readln(F, S);
    Ix := S.IndexOf('TVTemplate');
    if Ix > -1 then
      S := S.Substring(0, Ix) + String(FName) + S.Substring(Ix+10);

    repeat
      Ix := S.IndexOf('Owner');
      if IX > -1 then
        S := S.Substring(0, Ix) + sOwner + S.Substring(Ix+5);
    until (Ix = -1);

    Ix := S.IndexOf('111111');
    if Ix > -1 then
      S := S.Substring(0, Ix) + sReg + S.Substring(Ix+6);

    Ix := S.IndexOf('{others}');
    if Ix > -1 then
      S := S.Substring(0, Ix) + String(FUsesUnits) + S.Substring(Ix+8);

    Ix := S.IndexOf('uses');
    if (Ix > -1) and (not impFound) then
    begin
      if FUsesUnits <> ''  then
        S[Length(S)] := ',';
    end;

    Ix := S.IndexOf('//RegisterType');
    if Ix > -1 then
      S := S.Replace('/', '');

    if DataForm.FormType = ft_window then
    begin
      Ix := S.IndexOf('TDialog');
      if Ix > -1 then
        S := S.Substring(0, Ix) + 'TWindow' + S.Substring(Ix+7);
    end;

    if not impFound then
    begin
      Ix := S.IndexOf('implementation');
      if Ix > -1 then
        impFound := True;
    end;

    S1 := shortString(S);
    P := TStringLIne.Init(S1);
    Result.Insert(P);
  end;
  CloseFile(F);
end;

procedure TWSUnitCompile.PutcmForm;
var
  P1: PCompileCMHCData;
  Idx1, Idx2 : Integer;
  Idx3, Idx4 : Integer;
  FoundFrom1 : TConstcmhcFrom;
  FoundFrom2 : TConstcmhcFrom;
begin
  if DataForm.cmValue = cmValid then Exit;
  Idx1 := IndexOfCmdPair(DataForm.cmValue);
  Idx2 := IndexOfCmdPair(DataForm.cmName);
  if (Idx1 > -1) or (Idx2 > -1) then
  begin
    if (Idx1 > -1) and (Idx2 > -1) then
    begin

    end
    else begin
      P1 := TCompileCMHCData.Init(DataForm.cmName, DataForm.cmValue,
                                  DataForm.Name, from_windlg);
      cmConst.Insert(P1);
      P1.DataForm := Self.DataForm;
      if Idx1 > -1 then
      begin
        P1.strWarning := '  // Duplicate standard command value';
      end
      else begin
        P1.strWarning := '  // Duplicate standard command name';
      end;
    end;
    Exit;
  end;
  Idx3 := IndexOfcmhcValue(DataForm.cmValue, cmConst, FoundFrom1);
  Idx4 := IndexOfcmhcValue(DataForm.cmName, cmConst, FoundFrom2);

  //check Duplicate command
  if (Idx3 > -1) or (Idx4 > -1) then
  begin
    if (Idx3 > -1) and (Idx4 > -1) then
    begin
      // Nothing
    end
    else begin
      P1 := TCompileCMHCData.Init(DataForm.cmName, DataForm.cmValue,
                                  DataForm.Name, from_windlg);
      cmConst.Insert(P1);
      P1.DataForm := Self.DataForm;
      if Idx3 > -1 then
      begin
        P1.strWarning := '  // Duplicate command value';
      end
      else begin
        P1.strWarning := '  // Duplicate command name';
      end;
    end;
  end
  else begin
    P1 := TCompileCMHCData.Init(DataForm.cmName, DataForm.cmValue,
                                DataForm.Name, from_windlg);
    cmConst.Insert(P1);
    P1.DataForm := Self.DataForm;
  end;
end;

procedure TWSUnitCompile.PuthcForm;
var
  P1: PCompileCMHCData;
  Idx1, Idx2 : Integer;
  Idx3, Idx4 : Integer;
  FoundFrom1 : TConstcmhcFrom;
  FoundFrom2 : TConstcmhcFrom;
begin
  if DataForm.AuxForm.HelpCtx = hcNoContext then Exit;
  Idx1 := IndexOfHCPair(DataForm.AuxForm.HelpCtx);
  Idx2 := IndexOfHCPair(DataForm.hcName);

  if (Idx1 > -1) or (Idx2 > -1) then
  begin
    if (Idx1 > -1) and (Idx2 > -1) then
    begin
      // Nothing
    end
    else begin
      P1 := TCompileCMHCData.Init(DataForm.hcName, DataForm.AuxForm.HelpCtx,
                                  DataForm.Name, from_windlg);
      hcConst.Insert(P1);
      if Idx1 > -1 then
      begin
        P1.strWarning := '  // Duplicate standard context help value';
      end
      else begin
        P1.strWarning := '  // Duplicate standard context help name';
      end;
    end;
    Exit;
  end;
  Idx3 := IndexOfcmhcValue(DataForm.AuxForm.HelpCtx, hcConst, FoundFrom1);
  Idx4 := IndexOfcmhcValue(DataForm.hcName, hcConst, FoundFrom2);

  //check Duplicate Help Context
  if (Idx3 > -1) or (Idx4 > -1) then
  begin
    if (Idx3 > -1) and (Idx4 > -1) then
    begin
      // Nothing
    end
    else begin
      P1 := TCompileCMHCData.Init(DataForm.hcName, DataForm.AuxForm.HelpCtx,
                                  DataForm.Name, from_windlg);
      hcConst.Insert(P1);
      if Idx3 > -1 then
      begin
        P1.strWarning := '  // Duplicate context help value';
      end
      else begin
        P1.strWarning := '  // Duplicate context help name';
      end;
      P1.strWarning := P1.strWarning + ' (from Dlg/Win)';
    end;
  end
  else begin
    P1 := TCompileCMHCData.Init(DataForm.hcName, DataForm.AuxForm.HelpCtx,
                                DataForm.Name, from_windlg);
    hcConst.Insert(P1);
  end;
end;

procedure TWSUnitCompile.PuthcForm(Cntl : PCntlCompileData);
var
  P1: PCompileCMHCData;
  Idx1, Idx2 : Integer;
  Idx3, Idx4 : Integer;
  FoundFrom1 : TConstcmhcFrom;
  FoundFrom2 : TConstcmhcFrom;
begin
  if Cntl^.hcValue = hcNoContext then Exit;
  Idx1 := IndexOfHCPair(Cntl^.hcValue);
  Idx2 := IndexOfHCPair(Cntl^.hcName);

  if (Idx1 > -1) or (Idx2 > -1) then
  begin
    if (Idx1 > -1) and (Idx2 > -1) then
    begin
      // Nothing
    end
    else begin
      P1 := TCompileCMHCData.Init(Cntl^.hcName, Cntl^.hcValue,
                                  Cntl^.IdControl, from_cntl);
      hcConst.Insert(P1);
      if Idx1 > -1 then
      begin
        P1.strWarning := '  // Duplicate standard context help value';
      end
      else begin
        P1.strWarning := '  // Duplicate standard context help name';
      end;
    end;
    Exit;
  end;
  Idx3 := IndexOfcmhcValue(Cntl^.hcValue, hcConst, FoundFrom1);
  Idx4 := IndexOfcmhcValue(Cntl^.hcName, hcConst, FoundFrom2);

  //check Duplicate Help Context
  if (Idx3 > -1) or (Idx4 > -1) then
  begin
    if (Idx3 > -1) and (Idx4 > -1) then
    begin
      // Nothing
    end
    else begin
      P1 := TCompileCMHCData.Init(Cntl^.hcName, Cntl^.hcValue,
                                  Cntl^.IdControl, from_cntl);
      hcConst.Insert(P1);
      if Idx3 > -1 then
      begin
        P1.strWarning := '  // Duplicate context help value';
      end
      else begin
        P1.strWarning := '  // Duplicate context help name';
      end;
      P1.strWarning := P1.strWarning + ' (from Cntl/Form: '+ DataForm.Name +')';
    end;
  end
  else begin
    P1 := TCompileCMHCData.Init(Cntl^.hcName, Cntl^.hcValue,
                                Cntl^.IdControl, from_cntl);
    hcConst.Insert(P1);
  end;
end;


procedure TWSUnitCompile.ProcessControlsHeader;
var
  PLine  : PStringLine;
  I, J, K: Integer;
  Ix     : Integer;
  S      : String;
  S1     : shortString;
  P      : PWSFormCntlDat;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);
    Ix := S.IndexOf(' components}');
    if Ix > -1 then
    begin
      J := I;
      CodePas.AtFree(J);
      if DataForm.Childs = nil then Exit;
      if DataForm.Childs.Count = 0 then Exit;

      for K:=0 to DataForm.Childs.Count-1 do
      begin
        P  := DataForm.Childs.At(K);
        S1 := GetNativeControl(P.TypeChild.KeyCode);
        if S1 <> '' then
        begin
          S1 := '    ' + P.IdCntl + ': ' + S1 + ';';
          PLine := TStringLine.Init(S1);
          CodePas.AtInsert(J, PLine);
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertConstructor;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('R.Assign(0, 0, 0, 0);');
    if Ix > -1 then
    begin
      CodePas.AtFree(I);
      CodePas.AtFree(I);
      J := I;
      for K:=0 to CodeConst.Count-1 do
      begin
        PLine := CodeConst.At(K);
        PLine := TStringLIne.Init(PLine.Line);
        CodePas.AtInsert(J, PLine);
        Inc(J);
      end;
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertCommandConst;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  S1, S2  : shortString;
  Cntl    : PCntlCompileData;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('Next: nil);');
    if Ix > -1 then
    begin
      J := I + 1;
      CodePas.AtInsert(J, TStringLIne.Init(''));
      Inc(J);
      CodePas.AtInsert(J, TStringLIne.Init('{ Command Constants }'));
      Inc(J);


      for K:=0 to CntlCompile.Count-1 do
      begin
        Cntl := CntlCompile.At(K);
        if Cntl^.addCmd then
        begin
          DRIVERS.ValToshort(S2, Cntl^.cmValue);
          S1 := '  ' + Cntl^.cmName + ' = ' + S2 + ';';
          if Cntl^.WngCMD <> '' then
            S1 := S1 + Cntl^.WngCMD;
          PLine := TStringLIne.Init(S1);
          CodePas.AtInsert(J, PLine);
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertCommandEvent;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  S1      : shortString;
  Cntl    : PCntlCompileData;
  LCmdDef : PCollection;
  Addcmd  : Boolean;

  procedure AddCommandDef;
  var
    I : Integer;
    sCmd : String;
  begin
    S := String(CDefCommand[0]);
    sCmd := String(Cntl^.cmName);
    S := S.Replace('cmValid', sCmd);
    S1 := shortString(S);
    LCmdDef.Insert(TStringLine.Init(S1));
    for I:=1 to 4 do
      LCmdDef.Insert(TStringLine.Init(CDefCommand[I]));
  end;

begin
  Addcmd := False;
  LCmdDef := TCollection.Init(10, 5);
  for K:=0 to CntlCompile.Count-1 do
  begin
    Cntl := CntlCompile.At(K);
    if (Cntl^.addCmd) then
    begin
      S := String(Cntl^.cmName);
      Ix := S.IndexOf('//*/');
      if Ix = -1 then
      begin
        AddCommandDef;
        Addcmd := True;
      end;
    end;
  end;
  if not Addcmd then
  begin
    LCmdDef.Done;
    Exit;
  end;


  LCmdDef.Insert(TStringLine.Init(CDefCommandEvent[2]));
  LCmdDef.AtInsert(0, TStringLine.Init(CDefCommandEvent[0]));

  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('evCommand:');
    if Ix > -1 then
    begin
      J := I + 2;
      CodePas.AtFree(J);
      for K:=0 to LCmdDef.Count-1 do
      begin
        PLine := LCmdDef.At(K);
        CodePas.AtInsert(J, TStringLine.Init(PLine.Line));
        Inc(J);
      end;
      Break;
    end;
  end;
  LCmdDef.Done;
end;

function TWSUnitCompile.ConstructorCreate : PCollection;
var
  S     : String;
  sShort: shortString;
  R     : objects.TRect;
  PLine : PStringLine;
  A     : TArray<shortString>;
  I, J  : Integer;
  P     : PWSFormCntlDat;
  Cntl  : PCntlCompileData;
  Idx1  : Integer;
  Idx2  : Integer;
  Acmd  : array of TPairKey;
  Lencmd: Integer;

  procedure addToArraycmd;
  begin
    Inc(Lencmd);
    setLength(Acmd, Lencmd);
    Acmd[Lencmd-1].KeyStr := DRIVERS.strUpper(Cntl^.cmName);
    Acmd[Lencmd-1].KeyCode:= Cntl^.cmValue;
  end;
  function IndexOfcmdName : Integer;
  var
    I : Integer;
  begin
    Result := -1;
    for I:=0 to Lencmd-1 do
    begin
      if Acmd[I].KeyStr = DRIVERS.strUpper(Cntl^.cmName) then
      begin
        Result := I;
        Break;
      end;
    end;
  end;
  function IndexOfcmdValue : Integer;
  var
    I : Integer;
  begin
    Result := -1;
    for I:=0 to Lencmd-1 do
    begin
      if Acmd[I].KeyCode = Cntl^.cmValue then
      begin
        Result := I;
        Break;
      end;
    end;
  end;


begin
  Lencmd := 0;
  Result := TCollection.Init(10, 5);
  S := 'R.Assign(X1, Y1, X2, Y2);';
  DataForm.AuxForm.GetBounds(R);
  S := S.Replace('X1', R.A.X.ToString);
  S := S.Replace('Y1', R.A.Y.ToString);
  S := S.Replace('X2', R.B.X.ToString);
  S := S.Replace('Y2', R.B.Y.ToString);

  sShort := '  ' + shortString(S);
  PLine := TStringLine.Init(sShort);
  Result.Insert(PLine);

  sShort:= #39+DataForm.AuxForm.GetTitle(SizeOf(TTitleStr)-1)+#39;

  sShort:= '  inherited Init(R, ' + sShort;
  if DataForm.FormType = ft_dialog then
    sShort := sShort + ');'
  else
    sShort := sShort + ', wnNoNumber);';
  PLine := TStringLine.Init(sShort);
  Result.Insert(PLine);

  A := BuildWinOptions(DataForm.AuxForm.Options);
  for I:=0 to Length(A)-1 do
  begin
    sShort:= A[I];
    PLine := TStringLine.Init(sShort);
    Result.Insert(PLine);
  end;
  setLength(A, 0);

  sShort:= BuildWinFlags(DataForm.AuxForm.Flags);
  PLine := TStringLine.Init(sShort);
  Result.Insert(PLine);

  sShort:= BuildWinGrow(DataForm.AuxForm.GrowMode);
  PLine := TStringLine.Init(sShort);
  Result.Insert(PLine);

  sShort:= BuildWinDrag(DataForm.AuxForm.DragMode);
  PLine := TStringLine.Init(sShort);
  Result.Insert(PLine);


  sShort:= '  Palette := ';
  case DataForm.FormType of
    ft_dialog:
      begin
        case DataForm.AuxForm.Palette of
          dpBlueDialog: sShort := sShort + 'dpBlueDialog;';
          dpCyanDialog: sShort := sShort + 'dpCyanDialog;';
          dpGrayDialog: sShort := sShort + 'dpGrayDialog;';
        end;
      end;
    ft_window:
      begin
        case DataForm.AuxForm.Palette of
          wpBlueWindow: sShort := sShort + 'wpBlueWindow;';
          wpCyanWindow: sShort := sShort + 'wpCyanWindow;';
          wpGrayWindow: sShort := sShort + 'wpGrayWindow;';
        end;
      end;
  end;
  PLine := TStringLine.Init(sShort);
  Result.Insert(PLine);


  Result.Insert(TStringLine.Init(''));

  if DataForm.Childs.Count > 0 then
  begin
    PLine := TStringLine.Init('{ **** Instantiating components **** }');
    Result.Insert(PLine);
    PLine := TStringLine.Init('');
    Result.Insert(PLine);

    CntlCompile := TWSListCompileControl.Init(5, 2);

    for I:=0 to DataForm.Childs.Count-1 do
    begin
      P := DataForm.Childs.At(I);
      CompilingForm.setControls(DataForm.Name +'.'+ P.IdCntl);
      CompilingForm.setCurrProgressBar;
      Cntl := P.ControlCompile;

      if Cntl <> nil then
      begin
        PuthcForm(Cntl);
        if Cntl^.RecCntl <> '' then
          HasFields := True;
        if Cntl^.addConst <> '' then
          HasIdConst := True;
        if Cntl^.ListEvBCast <> nil then
          HasEvBrdC := True;
        if Cntl^.ClassDone <> '' then
          CodeDone.Insert(TStringLine.Init(Cntl^.ClassDone));
        if Cntl^.PublicVar <> '' then
          HasPublicVar := True;
        if Cntl^.PublicDone <> '' then
          HasPublicDone := True;
        if Cntl^.PublicLoad <> '' then
          HasPublicLoad := True;
        if Cntl^.LocalVar <> '' then
          HasLocalVar := True;
        if (not CheckPalette) and (DataForm.FormType = ft_window) then
        begin
          CheckPalette := Cntl^.CntlType in [chd_BarGauge, chd_Button, chd_Label];
        end;
        if Cntl^.addCmd then
        begin
          Idx1 := IndexOfCmdPair(Cntl^.cmValue);
          Idx2 := IndexOfCmdPair(Cntl^.cmName);
          if (Idx1 > -1) or (Idx2 > -1) then
          begin
            if (Idx1 > -1) and (Idx2 > -1) then
            begin
              Cntl^.addCmd := False;
            end
            else begin
              if Idx1 > -1 then
                Cntl^.WngCMD := '  //WNG:Duplicate std command value'
              else if Idx2 > -1 then
                Cntl^.WngCMD := '  //WNG:Duplicate std command name';
              HasCmd := True;

              Idx1 := IndexOfcmdName;
              Idx2 := IndexOfcmdValue;
              if (Idx1 <> -1) or (Idx2 <> -1) then
              begin
                Cntl^.WngCMD := Cntl^.WngCMD + ' and on the same unit - ' +
                                Cntl^.IdControl;
                Cntl^.cmName := '//*/ '  + Cntl^.cmName;
              end
              else
                addToArraycmd;
            end
          end
          else begin
            Idx1 := IndexOfcmdName;
            Idx2 := IndexOfcmdValue;
            if (Idx1 <> -1) or (Idx2 <> -1) then
            begin
              Cntl^.WngCMD := '  //WNG:Duplicated on the same unit - ' + Cntl^.IdControl;
              Cntl^.cmName := '//*/ '  + Cntl^.cmName;
            end
            else
              addToArraycmd;
            HasCmd := True;
          end;
        end;
        CntlCompile.Insert(Cntl);
        if Cntl^.CntlCode <> nil then
        begin
          for J:=0 to Cntl^.CntlCode.Count-1 do
          begin
            PLine := Cntl^.CntlCode.At(J);
            PLine := TStringLine.Init(PLine.Line);
            Result.Insert(PLine);
          end;
        end;
      end;
    end;
  end;

  if CntlCompile <> nil then
  begin
    for J:=0 to CntlCompile.Count-1 do
    begin
      Cntl := CntlCompile.At(J);
      if Cntl^.LinkType <> chd_reserved  then
      begin
        sShort := '  ' + Cntl^.IdControl + '.link := ' + Cntl^.IdLink +';';
        Result.Insert(TStringLine.Init(sShort));
      end;
    end;
  end;
  Result.Insert(TStringLine.Init('  SelectNext(False);'));
end;

procedure TWSUnitCompile.InsertLoadConstructor;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  Cntl    : PCntlCompileData;
  LastPut : Boolean;
begin
  if CntlCompile = nil then Exit;
  if CntlCompile.Count = 0 then Exit;

  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('inherited Load(S);');
    if Ix > -1 then
    begin
      J := I - 1;
      CodePas.AtInsert(J, TStringLIne.Init('var'));
      Inc(J);
      CodePas.AtInsert(J, TStringLIne.Init('  view : PView;'));

      J := I + 3;
      CodePas.AtInsert(J, TStringLIne.Init(''));
      Inc(J);
      CodePas.AtInsert(J, TStringLIne.Init('  if Last <> nil then'));
      Inc(J);
      CodePas.AtInsert(J, TStringLIne.Init('  begin'));
      Inc(J);
      CodePas.AtInsert(J, TStringLIne.Init('  end;'));

      LastPut := False;
      for K:=CntlCompile.Count-1 downto 0 do  //Z-ORDER
      begin
        Cntl := CntlCompile.At(K);
        if Cntl^.typeCast <> '' then
        begin
          if (K = CntlCompile.Count-1) and (not LastPut) then
          begin
            CodePas.AtInsert(J, TStringLIne.Init('    View := Last.Next;'));
            LastPut := True;
          end
          else begin
            CodePas.AtInsert(J, TStringLIne.Init('    View := View.Next;'));
          end;
          Inc(J);
          CodePas.AtInsert(J, TStringLIne.Init('    ' + Cntl^.typeCast));
          Inc(J);

          if Cntl^.TypeCastVS <> '' then
          begin
            if (K = CntlCompile.Count-1) and (not LastPut) then
            begin
              CodePas.AtInsert(J, TStringLIne.Init('    View := Last.Next;'));
              LastPut := True;
            end
            else begin
              CodePas.AtInsert(J, TStringLIne.Init('    View := View.Next;'));
            end;
            Inc(J);
            CodePas.AtInsert(J, TStringLIne.Init('    ' + Cntl^.TypeCastVS));
            Inc(J);
            if not HasSBar then
              HasSBar := True;
          end;
          if Cntl^.TypeCastHS <> '' then
          begin
            if (K = CntlCompile.Count-1) and (not LastPut) then
            begin
              CodePas.AtInsert(J, TStringLIne.Init('    View := Last.Next;'));
              LastPut := True;
            end
            else begin
              CodePas.AtInsert(J, TStringLIne.Init('    View := View.Next;'));
            end;
            Inc(J);
            CodePas.AtInsert(J, TStringLIne.Init('    ' + Cntl^.TypeCastHS));
            Inc(J);
            if not HasSBar then
              HasSBar := True;
          end;
       end
        else Break;
      end;
      Inc(J);
      CodePas.AtInsert(J, TStringLIne.Init(''));
      Break;
    end;
  end;
end;


procedure TWSUnitCompile.ProcessRecordStruct;
var
  Cntl     : PCntlCompileData;
  I, J, K  : Integer;
  iAux, N  : Integer;
  PLine    : PStringLine;
  Ix       : Integer;
  S        : String;
  CountRec : Integer;
begin
  if CntlCompile = nil then Exit;
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('Rec1 : Boolean;');
    if Ix > -1 then
    begin
      J := I;
      iAux := J - 3;
      CodePas.AtFree(J);
      CountRec := 0;
      for K:=0 to CntlCompile.Count-1 do
      begin
        Cntl := CntlCompile.At(K);
        if Cntl^.RecCntl <> '' then
        begin
          PLine := TStringLIne.Init('    ' + Cntl^.RecCntl);
          CodePas.AtInsert(J, PLine);
          Inc(J);
          if (Cntl^.RecordList <> nil) then
          begin
            Inc(CountRec);
          end;
        end;
      end;

      if CountRec > 0 then
      begin
        J := iAux;
        CodePas.AtInsert(J, TStringLine.Init(''));
        Inc(J);
        for K:=0 to CntlCompile.Count-1 do
        begin
          Cntl := CntlCompile.At(K);
          if Cntl^.RecordList <> nil then
          begin
            for N:=0 to Cntl^.RecordList.Count-1 do
            begin
              PLine := Cntl^.RecordList.At(N);
              CodePas.AtInsert(J, TStringLine.Init(PLine.Line));
              Inc(J);
            end;
            Dec(CountRec);
            if CountRec > 0 then
            begin
              CodePas.AtInsert(J, TStringLine.Init(''));
              Inc(J);
            end;
          end;
        end;
      end;

      Break;
    end;
  end;
end;

procedure TWSUnitCompile.DeleteRecordStruct;
var
  I, J  : Integer;
  PLine : PStringLine;
  Ix    : Integer;
  S     : String;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('Rec1 : Boolean;');
    if Ix > -1 then
    begin
      J := I - 2;
      CodePas.AtFree(J);
      CodePas.AtFree(J);
      CodePas.AtFree(J);
      CodePas.AtFree(J);
      Break;
    end;
  end;

  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('  inherited SetData(Data);');
    if Ix > -1 then
    begin
      PLine.Line := '  inherited SetData(Rec);';
      J := I - 3;
      CodePas.AtFree(J);
      CodePas.AtFree(J);
      Break;
    end;
  end;

  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('  inherited GetData(Data);');
    if Ix > -1 then
    begin
      PLine.Line := '  inherited GetData(Rec);';
      J := I - 3;
      CodePas.AtFree(J);
      CodePas.AtFree(J);
      Break;
    end;
  end;

end;

procedure TWSUnitCompile.EmbedFormInTVR;
var
  D      : PDialog;
  W      : PWindow;
  R      : TRect;
  C      : PCntlCompileData;
  ATitle : TTitleStr;
  wNum   : Integer;
  IdRez  : shortString;
  strmRec: PStreamRec;

  procedure EmbedDialog;
  begin
    D := TDialog.Init(R, ATitle);
    D.Flags := DataForm.AuxForm.Flags;
    D.ZoomRect.Assign(DataForm.AuxForm.ZoomRect.A, DataForm.AuxForm.ZoomRect.B);
    D.Palette  := DataForm.AuxForm.Palette;
    D.Options  := DataForm.AuxForm.Options;
    D.DragMode := DataForm.AuxForm.DragMode;
    D.GrowMode := DataForm.AuxForm.GrowMode;
    D.EventMask:= DataForm.AuxForm.EventMask;
    D.HelpCtx  := DataForm.AuxForm.HelpCtx;
  end;

  procedure EmbedWindow;
  begin
    W := TWindow.Init(R, ATitle, wNum);
    W.Flags := DataForm.AuxForm.Flags;
    W.ZoomRect.Assign(DataForm.AuxForm.ZoomRect.A, DataForm.AuxForm.ZoomRect.B);
    W.Palette  := DataForm.AuxForm.Palette;
    W.Options  := DataForm.AuxForm.Options;
    W.DragMode := DataForm.AuxForm.DragMode;
    W.GrowMode := DataForm.AuxForm.GrowMode;
    W.EventMask:= DataForm.AuxForm.EventMask;
    W.HelpCtx  := DataForm.AuxForm.HelpCtx;
  end;

  function FindControlLink(const Id : TIdControl) : PView;
  var
    C1 : PCntlCompileData;
    I  : Integer;
  begin
    Result := nil;
    for I:=CntlCompile.Count-1 downto 0 do  //Z-ORDER
    begin
      C1 := CntlCompile.At(I);
      if C1.IdControl = Id then
      begin
        Result := C1.Instance;
        Break;
      end;
    end;
  end;

  procedure EmbedControls;
  var
    I     : Integer;
    PLink : PView;
  begin
    if CntlCompile <> nil then
    begin
      for I:=CntlCompile.Count-1 DownTo 0 do
      begin
        C := CntlCompile.At(I);
        case DataForm.FormType of
          ft_dialog:
            begin
              D.Insert(C^.Instance);
              if C^.VS <> nil then
                D.Insert(C^.VS);
              if C^.HS <> nil then
                D.Insert(C^.HS);
            end;
          ft_window:
            begin
              W.Insert(C^.Instance);
              if C^.VS <> nil then
                W.Insert(C^.VS);
              if C^.HS <> nil then
                W.Insert(C^.HS);
            end;
        end;
        if C^.LinkType <> chd_reserved then
        begin
          PLink := FindControlLink(C^.IdLink);
          if PLink <> nil then
          begin
            if C^.CntlType = chd_Label then
              PLabel(C^.Instance).Link := PLink
            else if C^.CntlType = chd_History then
              PHistory(C^.Instance).Link := PInputLine(PLink);
          end;
        end;
        IdRez := DataForm.Name + '.' + C^.IdControl;
        CRezFile.Put(C^.Instance, IdRez);
        if C^.VS <> nil then
        begin
          IdRez := DataForm.Name + '.' + C^.IdVS;
          CRezFile.Put(C^.VS, IdRez);
        end;
        if C^.HS <> nil then
        begin
          IdRez := DataForm.Name + '.' + C^.IdHS;
          CRezFile.Put(C^.HS, IdRez);
        end;
        if C^.RezOLNode <> nil then
        begin
          IdRez := C^.IdOLineNode;
          CRezFile.Put(C^.RezOLNode, IdRez);
        end;
      end;
    end;
  end;

  procedure FreeInstance;
  var
    I : Integer;
  begin
    if CntlCompile <> nil then
    begin
      for I:=0 to CntlCompile.Count-1 do
      begin
        C := CntlCompile.At(I);
        C^.Instance := nil;
        C^.VS := nil;
        C^.HS := nil;
      end;
    end;
  end;

begin
  DataForm.AuxForm.GetBounds(R);
  ATitle := DataForm.AuxForm.GetTitle(SizeOf(TTitleStr)-1);
  wNum   := DataForm.AuxForm.Number;
  case DataForm.FormType of
    ft_dialog:
      begin
        EmbedDialog;
        HasDelSizeLim := True;
      end;
    ft_window:
      begin
        EmbedWindow;
      end;
  end;
  EmbedControls;
  IdRez := DataForm.Name;
  case DataForm.FormType of
    ft_dialog:
      begin
        strmRec := GetStreamRecPtr(RDialogObjType); //RDialog
        if strmRec <> nil then
          strmRec^.ObjType := Self.DataForm.FObjType;
        CRezFile.Put(D, IdRez);
        D.Done;
        if strmRec <> nil then
          strmRec^.ObjType := RDialogObjType;
      end;
    ft_window:
      begin
        strmRec := GetStreamRecPtr(RWindowObjType); //RWindow
        if strmRec <> nil then
          strmRec^.ObjType := Self.DataForm.FObjType;
        CRezFile.Put(W, IdRez);
        W.Done;
        if strmRec <> nil then
          strmRec^.ObjType := RWindowObjType;
      end;
  end;
  FreeInstance;
end;

function TWSUnitCompile.GetDataStruct : PCollection;
var
  Cntl  : PCntlCompileData;
  I, J  : Integer;
  PL    : PStringLine;
begin
  Result := nil;
  if CntlCompile <> nil then
  begin
    Result := TCollection.Init(5, 2);
    for I:=0 to CntlCompile.Count-1 do
    begin
      Cntl := CntlCompile.At(I);
      if Cntl.WSRecDat <> nil then
      begin
        for J:=0 to Cntl.WSRecDat.Count-1 do
        begin
          PL := Cntl.WSRecDat.At(J);
          Result.Insert(TStringLIne.Init(PL.Line));
        end;
      end;
    end;
  end;
end;

procedure TWSUnitCompile.InsertIdConst;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  Cntl    : PCntlCompileData;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('Next: nil);');
    if Ix > -1 then
    begin
      J := I + 1;
      CodePas.AtInsert(J, TStringLIne.Init(''));
      Inc(J);
      CodePas.AtInsert(J, TStringLIne.Init('{ Constant identifiers and initializers }'));
      Inc(J);

      for K:=0 to CntlCompile.Count-1 do
      begin
        Cntl := CntlCompile.At(K);
        if Cntl^.addConst <> '' then
        begin
          PLine := TStringLIne.Init(Cntl^.addConst);
          CodePas.AtInsert(J, PLine);
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertEvBroadCastCMD;
type
  TCmdCount = record
    CMD   : shortString;
    Count : Integer;
    IdCntl: array of TIdControl;
    AColl : PCollection;
  end;
var
  ListCmds : array of TCmdCount;
  I, J, K  : Integer;
  N        : Integer;
  Ix       : Integer;
  Cntl     : PCntlCompileData;
  PLine    : PStringLine;
  SL       : String;

  procedure InitList;
  var
    I : Integer;
  begin
    setLength(ListCmds, CountCmdBroadCast);
    for I:=0 to CountCmdBroadCast-1 do
    begin
      ListCmds[I].CMD   := CDefCmdBroadcast[I];
      ListCmds[I].Count := 0;
      setLength(ListCmds[I].IdCntl, 0);
      ListCmds[I].AColl := nil;
    end;
  end;

  procedure FreeList;
  var
    I : Integer;
  begin
    for I:=0 to CountCmdBroadCast-1 do
    begin
      ListCmds[I].CMD   := '';
      ListCmds[I].Count := 0;
      setLength(ListCmds[I].IdCntl, 0);
      if ListCmds[I].AColl <> nil then
        ListCmds[I].AColl.Done;
    end;
    setLength(ListCmds, 0);
  end;

  procedure AddEvBroadCastCmd(ACMD, IdCntl : shortString);
  var
    I : Integer;
  begin
    for I:=0 to CountCmdBroadCast-1 do
    begin
      if ListCmds[I].CMD = ACMD then
      begin
        Inc(ListCmds[I].Count);
        setLength(ListCmds[I].IdCntl, ListCmds[I].Count);
        ListCmds[I].IdCntl[ListCmds[I].Count-1] := IdCntl;
        Break;
      end;
    end;
  end;

  procedure CreateCode;
  var
    I, J : Integer;
    S    : shortString;
  begin
    for I:=0 to CountCmdBroadCast-1 do
    begin
      if ListCmds[I].Count > 0 then
      begin
        ListCmds[I].AColl := TCollection.Init(10, 5);

        S := '          ' + ListCmds[I].CMD + ':';
        ListCmds[I].AColl.Insert(TStringLine.Init(S));
        S := '            begin';
        ListCmds[I].AColl.Insert(TStringLine.Init(S));

        for J:=0 to ListCmds[I].Count-1 do
        begin
          if J = 0 then
          begin
            S := '              if Event.InfoPtr = ' + ListCmds[I].IdCntl[J] + ' then';
          end
          else begin
            S := '              else if Event.InfoPtr = ' + ListCmds[I].IdCntl[J] + ' then';
          end;
          ListCmds[I].AColl.Insert(TStringLine.Init(S));
          S := '              begin';
          ListCmds[I].AColl.Insert(TStringLine.Init(S));
          S := '                { If required, enter the code }';
          ListCmds[I].AColl.Insert(TStringLine.Init(S));
          if J = ListCmds[I].Count-1 then
          begin
            S := '              end;';
          end
          else begin
            S := '              end';
          end;
          ListCmds[I].AColl.Insert(TStringLine.Init(S));
        end;
        S := ListCmds[I].CMD;
        if (S <> 'cmRecordHistory') and (S <> 'cmGrabDefault') and
           (S <> 'cmReleaseDefault') and (S <> 'cmReceivedFocus') and
           (S <> 'cmReleasedFocus') then
        begin
          S := '              ClearEvent(Event);';
          ListCmds[I].AColl.Insert(TStringLine.Init(S));
        end;
        S := '            end;';
        ListCmds[I].AColl.Insert(TStringLine.Init(S));
      end;
    end;
  end;


begin
  InitList;
  for K:=0 to CntlCompile.Count-1 do
  begin
    Cntl := CntlCompile.At(K);
    if Cntl^.ListEvBCast <> nil then
    begin
      for J:=0 to Cntl^.ListEvBCast.Count-1 do
      begin
        PLine := Cntl^.ListEvBCast.At(J);
        AddEvBroadCastCmd(PLine.Line, Cntl.IdControl);
      end;
    end;
  end;
  CreateCode;

  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    SL := String(PLine.Line);

    Ix := SL.IndexOf('evBroadCast:');
    if Ix > -1 then
    begin
      J := I + 2;
      PLine := CodePas.At(J);
      PLine.Line := '        case Event.Command of';
      Inc(J);
      for K:=0 to CountCmdBroadCast-1 do
      begin
        if ListCmds[K].Count > 0 then
        begin
          for N:=0 to ListCmds[K].AColl.Count-1 do
          begin
            PLine := ListCmds[K].AColl.At(N);
            PLine := TStringLine.Init(PLine.Line);
            CodePas.AtInsert(J, PLine);
            Inc(J);
          end;
        end
      end;
      PLine := TStringLIne.Init('        end;');
      CodePas.AtInsert(J, PLine);
      Break;
    end;
  end;
  FreeList;
end;

procedure TWSUnitCompile.InsertPublicScrollBar;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  sShort  : shortString;
  Cntl    : PCntlCompileData;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('constructor Init; reintroduce;');
    if Ix > -1 then
    begin
      J := I;
      for K:=0 to CntlCompile.Count-1 do
      begin
        Cntl := CntlCompile.At(K);
        if Cntl^.IdVS <> '' then
        begin
          sShort := '    ' + Cntl^.IdVS + ': PScrollBar;';
          PLine := TStringLIne.Init(sShort);
          CodePas.AtInsert(J, PLine);
          Inc(J);
        end;
        if Cntl^.IdHS <> '' then
        begin
          sShort := '    ' + Cntl^.IdHS + ': PScrollBar;';
          PLine := TStringLIne.Init(sShort);
          CodePas.AtInsert(J, PLine);
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertPublicVar;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  sShort  : shortString;
  Cntl    : PCntlCompileData;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('constructor Init; reintroduce;');
    if Ix > -1 then
    begin
      J := I;
      for K:=0 to CntlCompile.Count-1 do
      begin
        Cntl := CntlCompile.At(K);
        if Cntl^.PublicVar <> '' then
        begin
          sShort := Cntl^.PublicVar;
          PLine := TStringLIne.Init(sShort);
          CodePas.AtInsert(J, PLine);
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertPublicLoad;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  sShort  : shortString;
  Cntl    : PCntlCompileData;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('{ Code to read the stream }');
    if Ix > -1 then
    begin
      J := I-1;
      for K:=0 to CntlCompile.Count-1 do
      begin
        Cntl := CntlCompile.At(K);
        if Cntl^.PublicLoad <> '' then
        begin
          sShort := Cntl^.PublicLoad;
          PLine := TStringLIne.Init(sShort);
          CodePas.AtInsert(J, PLine);
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertPublicDone;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  sShort  : shortString;
  Cntl    : PCntlCompileData;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('  inherited Done;');
    if Ix > -1 then
    begin
      J := I;
      for K:=0 to CntlCompile.Count-1 do
      begin
        Cntl := CntlCompile.At(K);
        if Cntl^.PublicDone <> '' then
        begin
          sShort := Cntl^.PublicDone;
          PLine := TStringLIne.Init(sShort);
          CodePas.AtInsert(J, PLine);
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertLocalVar;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  sShort  : shortString;
  Cntl    : PCntlCompileData;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('R : objects.TRect;');
    if Ix > -1 then
    begin
      J := I+1;
      for K:=0 to CntlCompile.Count-1 do
      begin
        Cntl := CntlCompile.At(K);
        if Cntl^.LocalVar <> '' then
        begin
          sShort := Cntl^.LocalVar;
          PLine := TStringLIne.Init(sShort);
          CodePas.AtInsert(J, PLine);
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.DeleteSizeLimits;
var
  I, J    : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
begin
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('procedure SizeLimits(');
    if Ix > -1 then
    begin
      J := I;
      CodePas.AtFree(J);
      Break;
    end;
  end;

  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('SizeLimits(var Min, Max: TPoint);');
    if Ix > -1 then
    begin
      J := I;
      CodePas.AtFree(J);
      CodePas.AtFree(J);
      CodePas.AtFree(J);
      CodePas.AtFree(J);
      CodePas.AtFree(J);
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertPublicDataRec;
var
  I, J    : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  S1      : shortString;
begin
  S1 := '    Data' + DataForm.Name + ': TRec_' + DataForm.Name + ';';
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('constructor Init; reintroduce;');
    if Ix > -1 then
    begin
      J := I;
      CodePas.AtInsert(J, TStringLIne.Init(S1));
      Break;
    end;
  end;

  S1 := '  Data' + DataForm.Name + ' := Data;';
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);
    Ix := S.IndexOf('inherited SetData(Data);');
    if Ix > -1 then
    begin
      PLine.Line := '  inherited SetData(Data' + DataForm.Name + ');';
      J := I;
      CodePas.AtInsert(J, TStringLIne.Init(S1));
      Break;
    end;
  end;

  S1 := '  Data := Data' + DataForm.Name + ';';
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);
    Ix := S.IndexOf('inherited GetData(Data);');
    if Ix > -1 then
    begin
      PLine.Line := '  inherited GetData(Data' + DataForm.Name + ');';
      J := I+1;
      CodePas.AtInsert(J, TStringLIne.Init(S1));
      Break;
    end;
  end;
end;

procedure TWSUnitCompile.InsertPalette;
var
  I, J    : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  S1      : shortString;
begin
  S1 := '    Data' + DataForm.Name + ': TRec_' + DataForm.Name + ';';
  for I:=0 to CodePas.Count-1 do
  begin
    PLine := CodePas.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('inherited GetPalette;');
    if Ix > -1 then
    begin
      J := I-1;
      CodePas.AtInsert(J, TStringLIne.Init('const'));
      Inc(J);
      S1 := '  P: array [dpBlueDialog .. dpGrayDialog] of Pointer = (@CBlueDialog,';
      CodePas.AtInsert(J, TStringLIne.Init(S1));
      Inc(J);
      S1 := '                                          @CCyanDialog, @CGrayDialog);';
      CodePas.AtInsert(J, TStringLIne.Init(S1));

      PLine.Line := '  Result := P[Palette];';
      Break;
    end;
  end;
end;

end.
