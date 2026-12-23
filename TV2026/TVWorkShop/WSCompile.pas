unit WSCompile;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Memory, HistList, Views, Menus, Dialogs, App,
     MsgBox, Validate, COLORTXT, Gauges, Editors, TextView,
     WSGlobals, WSDefs, TVForm, WSForms, WSControls, WSMenus, WSStatusLine;

type
  TWSDlgCompile = class;

  PWSDlgCompile = TWSDlgCompile;

  TWSDlgCompile = class(TDialog)
    Terminal: PTerminal;
    AppForm : PTVForm;
    constructor Init(AFNProj : FNameStr; AAppForm : PTVForm); reintroduce;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    procedure HandleEvent(var Event : TEvent); override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    function Execute: Word; override;
    function ValidData : Boolean;
  private
    FNProj     : FNameStr;
    FName      : FNameStr;
    TVRPathFile: FNameStr;
    TVTXT      : FNameStr;
    FNGlbUnit  : FNameStr;
    PathProj   : PathStr;
    DataProj   : TWSProj;
    FT         : Text;
    TClassApp  : shortString;
    CRezFile   : PResourceFile;
    CRezStream : PWSTVRStream;
    cmConst    : PCollection;
    hcConst    : PCollection;
    MenuCode   : PCollection;
    StLineCode : PCollection;
    DPRCode    : PCollection;
    DPROJCode  : PCollection;
    GlbPasCode : PCollection;
    UnitsForm  : PCollection;
    HasCommand : Boolean;
    HasPalette : Boolean;
    MaxProgress: int64;
    Terminated : Boolean;
    IdPalette  : shortString;
    IdStrings  : shortString;
    procedure PrintCode(AColl : PCollection);
    procedure SaveLog;
    function CompileMenuCode : PCollection;
    function CompileStLineCode : PCollection;

    function ProcessDPRTemplate : PCollection;
    function ProcessDPRojTemplate : PCollection;
    function ProcessGlobalsTemplate : PCollection;
    function ProcessFormsUnits : PCollection;
    procedure AddUnitToDPR;
    procedure ReplaceMenuCode;
    procedure ReplaceStatusLineCode;
    procedure ReplaceGlobalPasCode;
    procedure SaveHistList;
    procedure SavePaletteToTVR;
    procedure SaveProjectFiles;
    procedure putcmCommandList(P : PVObject; AConstFrom : TConstcmhcFrom);
    procedure puthcContextList(P : PVObject; AConstFrom : TConstcmhcFrom);
    procedure ProcessesCodePrn;
    procedure InsertCommandEvent;
    procedure InsertPrivateMethod;
    procedure InsertPrivateExecMethod;
    procedure InsertHistListInDPR;
    procedure InsertCodePaletteToDPR;
    procedure SaveStringListMakerToTVR;
    procedure InsertCodeStrLisMakerToDPR;
    procedure DeleteCodeStrLisMaker;
    procedure InsertGadgets;
    function getMaxProgress : int64;
    procedure InitCompilation;
    procedure doCompiling;
    procedure DoneCompilation(ATerminated : Boolean);
    procedure doCompilingTerminate;
  end;


implementation

uses System.SysUtils, WSUnitCompile, WSCompiling, WSStringMaker;

{ TWDlgCompile }

const
  cmCompilingTerminate = 1098;
  cmDoCompiling = 1099;
  cmShowLog = 1100;
  cmTerminate = 1101;
  cmCompiling = 2999;

constructor TWSDlgCompile.Init(AFNProj : FNameStr; AAppForm : PTVForm);
var
  R : TRect;
  Dir, FN, Ext : shortString;
  P : PView;
  S : shortString;
  VS, HS : PScrollBar;
  F : TextFile;
  IcoPathName : FNameStr;
begin
  //SetAppMaxSpeed(True);
  R.Assign(0, 0, 80, 32);
  inherited Init(R, '');
  Options := Options or OfCentered;

  FNProj  := AFNProj;
  AppForm := AAppForm;

  FSplit(FNProj, Dir, FN, Ext);
  PathProj := Dir;
  FName    := FN;

  S := DRIVERS.TextEllipsis(PathProj, 60 , TTextEllipsis.TE_Path);

  Self.SetTitle('Compilation LOG ['+ FN + Ext+']');
  R.Assign(2, 2, 78, 3);
  P := TColoredText.Init(R, 'Path: ' + S, $0A);
  P.Options := P.Options or ofFramed;
  Insert(P);

  R.Assign(78, 4, 79, 27);
  VS := TScrollBar.Init(R);
  Insert(VS);

  //R.Assign(3, 27, 77, 28);
  //HS := TScrollBar.Init(R);
  //Insert(HS);

  HS := nil;

  R.Assign(2, 4, 78, 27);
  Terminal := TTerminal.Init(R, HS, VS, 0);
  Terminal.Options := Terminal.Options or ofFramed;
  Insert(Terminal);

  Terminal.FCircBuf.AutoInc := True;

  AssignDevice(FT, Terminal);
  Rewrite(FT);

  Writeln(FT, ' ***** Compiling Project [', FN, Ext, '] *****');
  Writeln(FT, '');

  R.Assign(68, 29, 78, 31);
  P := TButton.Init(R, '~E~xit', cmCancel, bfDefault);
  Insert(P);

  if Dir[Length(Dir)] <> '\' then
    Dir := Dir + '\';

  TVRPathFile := Dir + FN + '.TVR';
  TVRPathFile := DRIVERS.strUpper(TVRPathFile);
  IcoPathName := Dir + TVWSIcon;

  CRezStream := TWSTVRStream.Init(TVRPathFile, stCreate, 4096);
  CRezFile   := TResourceFile.Init(CRezStream);

  cmConst    := TCollection.Init(10, 5);
  hcConst    := TCollection.Init(10, 5);
  MenuCode   := nil;
  StLineCode := nil;
  DPRCode    := nil;
  DPROJCode  := nil;
  GlbPasCode := nil;
  UnitsForm  := nil;
  HasCommand := False;
  Terminated := False;

  IdPalette := FName + '.Color';
  IdStrings := FName + '.Strings';

  CompileHistList := False;

  TClassApp:= 'T' + FName;

  TVTXT := Dir + FN + '.log';
  FNGlbUnit := FName + '.Globals in ' + #39 + FName + '.Globals.pas' + #39;

  AssignFile(F, String(TVTXT));
  ReWrite(F);
  CloseFile(F);
  DRIVERS.SaveEmbeddedFileFromResource('DPR',   TVWSTemplateDPR);
  DRIVERS.SaveEmbeddedFileFromResource('DPROJ', TVWSTemplateDPROJ);
  DRIVERS.SaveEmbeddedFileFromResource('GLBS',  TVWSGlobals);
  DRIVERS.SaveEmbeddedFileFromResource('UNITS', TVWSOwnerPAS);
  DRIVERS.SaveEmbeddedFileFromResource('WSICO', IcoPathName); //TVWSIcon);
end;

destructor TWSDlgCompile.Done;
begin
  {$I-} CloseFile(FT); {$I+}
  if CRezFile <> nil then
    CRezFile.Done;
  if CRezStream <> nil then
    CRezStream.Done;
  if cmConst <> nil then
    cmConst.Done;
  if hcConst <> nil then
    hcConst.Done;
  if DPRCode <> nil then
    DPRCode.Done;
  if DPROJCode <> nil then
    DPROJCode.Done;
  if GlbPasCode <> nil then
    GlbPasCode.Done;
  if UnitsForm <> nil then
    UnitsForm.Done;
  if MenuCode <> nil then
    MenuCode.Done;
  if StLineCode <> nil then
    StLineCode.Done;
  inherited Done;
end;

function TWSDlgCompile.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
  if Command = cmOK then
    Result := ValidData;
end;

procedure TWSDlgCompile.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evBroadCast then
  begin
    case Event.Command of
      cmCompilingTerminate:
        begin
          ClearEvent(Event);
          doCompilingTerminate;
        end;
      cmDoCompiling:
        begin
          ClearEvent(Event);
          doCompiling;
        end;
      cmShowLog:
        begin
          DoneCompilation(False);
          ClearEvent(Event);
        end;
      cmTerminate:
        begin
          DoneCompilation(True);
          ClearEvent(Event);
        end;
      cmCompiling:
        begin
          InitCompilation;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TWSDlgCompile.SetData(var Rec);
var
  Data  : TWSProj absolute Rec;
begin
  DataProj := Data;
  MaxProgress := getMaxProgress;
  HasPalette := Data.Palette^ <> APP.CAppColor;
end;

procedure TWSDlgCompile.GetData(var Rec);
var
  Data  : TWSProj absolute Rec;
begin

end;

function TWSDlgCompile.Execute: Word;
begin
  postMessage(Self, evBroadCast, cmCompiling, nil);
  Result := inherited EXecute;
end;

function TWSDlgCompile.ValidData : Boolean;
begin
  Result := True;
end;

{ private }

procedure TWSDlgCompile.PrintCode(AColl : PCollection);
var
  I : Integer;
  P : PStringLine;
begin
  for I:=0 to AColl.Count-1 do
  begin
    P := AColl.At(I);
    Writeln(FT, P.Line);
  end;
end;

procedure TWSDlgCompile.SaveLog;
var
  Lst   : TextFile;
  Pans  : PAnsiChar;
  I     : Integer;
begin
  AssignFile(Lst, String(TVTXT));
  ReWrite(Lst);
  Pans := PAnsiChar(Terminal.FCircBuf.Buffer);
  for I:=0 to Terminal.FCircBuf.PosBufferIn - 1 do
  begin
    if Pans^ = #10 then
      Writeln(Lst, '')
    else if Pans^ <> #13 then
      Write(Lst, Pans^);
    Inc(Pans);
  end;
  CloseFile(Lst);
end;

function TWSDlgCompile.CompileMenuCode : PCollection;
var
  WSMenu : PMenu;
  AColl  : PCollection;
  S      : shortString;
  I      : Integer;
  P      : PStringLine;
  R      : TRect;
  MBar   : PMenuBar;
begin
  Result := TCollection.Init(5, 5);
  AColl  := TCollection.Init(5, 5);
  WSMenu := BuildStringMenuBar(AColl);


  Result.Insert(TStringLine.Init(''));
  Result.Insert(TStringLine.Init('procedure ' + TClassApp + '.InitMenuBar;'));
  if AColl.Count > 0 then
  begin
    Result.Insert(TStringLine.Init('var'));
    Result.Insert(TStringLine.Init('  wsMenu : PMenu;'));
    Result.Insert(TStringLine.Init('  R : objects.TRect;'));
    Result.Insert(TStringLine.Init('begin'));
    Result.Insert(TStringLine.Init('  wsMenu := '));
    for I:=0 to AColl.Count-1 do
    begin
      CompilingForm.setMenu(DataProj.IdMenuBar);
      CompilingForm.setCurrProgressBar;
      P := AColl.At(I);

      if P.OwnerData <> nil then
      begin
        putcmCommandList(P.OwnerData, from_menu);
        puthcContextList(P.OwnerData, from_menu);
        P.OwnerData := nil;
      end;

      S := P.Line;
      if (I > 0) then
      begin
        S := '  ' + S;
        Result.Insert(TStringLine.Init(S));
      end
      else begin
        P := Result.At(Result.Count-1);
        P.Line := P.Line + S
      end;
    end;

    Result.Insert(TStringLine.Init(''));
    Result.Insert(TStringLine.Init('  GetExtent(R);'));
    Result.Insert(TStringLine.Init('  R.B.Y := R.A.Y + 1;'));
    Result.Insert(TStringLine.Init('  MenuBar := TMenuBar.Init(R, wsMenu);'));

    Result.Insert(TStringLine.Init(''));
    Result.Insert(TStringLine.Init('  // *** MenuBar from resource file "' +
                                      FName + '.TVR" ***'));
    Result.Insert(TStringLine.Init('  //GetExtent(R);'));
    Result.Insert(TStringLine.Init('  //R.B.Y := R.A.Y + 1;'));
    Result.Insert(TStringLine.Init('  //MenuBar := PMenuBar(RezFile.Get(' + #39 +
                                        DataProj.IdMenuBar + #39 + '));'));
    Result.Insert(TStringLine.Init('  //MenuBar.ChangeBounds(R);'));

    Result.Insert(TStringLine.Init('end;'));
  end
  else begin
    Result.Insert(TStringLine.Init('begin'));
    Result.Insert(TStringLine.Init('  inherited InitMenuBar;'));
    Result.Insert(TStringLine.Init('end;'));
  end;
  Result.Insert(TStringLine.Init(''));

  if DataProj.IdMenuBar <> '' then
  begin
    DataProj.WSPDesktop.GetExtent(R);
    R.B.Y := R.A.Y + 1;
    MBar:= TMenuBar.Init(R, WSMenu);
    CRezFile.Put(MBar, DataProj.IdMenuBar);
    MBar.Done;
  end
  else if WSMenu <> nil then
    Menus.DisposeMenu(WSMenu);

  AColl.Done;
end;

function TWSDlgCompile.CompileStLineCode : PCollection;
var
  WSstDef : PStatusDef;
  AColl   : PCollection;
  S       : shortString;
  I       : Integer;
  P       : PStringLine;
  R       : TRect;
  stLine  : PStatusLine;
begin
  Result  := TCollection.Init(5, 5);
  AColl   := TCollection.Init(5, 5);
  WSstDef := BuildStringStatusLine(AColl);

  Result.Insert(TStringLine.Init(''));
  Result.Insert(TStringLine.Init('procedure ' + TClassApp + '.InitStatusLine;'));
  if AColl.Count > 0 then
  begin
    Result.Insert(TStringLine.Init('var'));
    Result.Insert(TStringLine.Init('  wsStLine : PStatusDef;'));
    Result.Insert(TStringLine.Init('  R : objects.TRect;'));
    Result.Insert(TStringLine.Init('begin'));
    Result.Insert(TStringLine.Init('  wsStLine := '));
    for I:=0 to AColl.Count-1 do
    begin
      CompilingForm.setStatusLine(DataProj.IdStLine);
      CompilingForm.setCurrProgressBar;
      P := AColl.At(I);
      if P.OwnerData <> nil then
      begin
        putcmCommandList(P.OwnerData, from_stline);
        P.OwnerData := nil;
      end;

      S := P.Line;
      if (I > 0) then
      begin
        S := '  ' + S;
        Result.Insert(TStringLine.Init(S));
      end
      else begin
        P := Result.At(Result.Count-1);
        P.Line := P.Line + S
      end;
    end;

    Result.Insert(TStringLine.Init(''));
    Result.Insert(TStringLine.Init('  GetExtent(R);'));
    Result.Insert(TStringLine.Init('  R.A.Y := R.B.Y - 1;'));
    Result.Insert(TStringLine.Init('  StatusLine := ' +
                                      'TStatusLine.Init(R, wsStLine);'));

    Result.Insert(TStringLine.Init(''));
    Result.Insert(TStringLine.Init('  // *** StatusLine from resource file "' +
                                      FName + '.TVR" ***'));
    Result.Insert(TStringLine.Init('  //GetExtent(R);'));
    Result.Insert(TStringLine.Init('  //R.A.Y := R.B.Y - 1;'));

    S := 'StatusLine := PStatusLine(RezFile.Get(' +
         #39 + DataProj.IdStLine + #39 + '));';

    Result.Insert(TStringLine.Init('  //' + S));
    Result.Insert(TStringLine.Init('  //StatusLine.ChangeBounds(R);'));

    Result.Insert(TStringLine.Init('end;'));
  end
  else begin
    Result.Insert(TStringLine.Init('begin'));
    Result.Insert(TStringLine.Init('  inherited InitStatusLine;'));
    Result.Insert(TStringLine.Init('end;'));
  end;
  Result.Insert(TStringLine.Init(''));


  if DataProj.IdStLine <> '' then
  begin
    DataProj.WSPDesktop.GetExtent(R);
    R.A.Y := R.B.Y - 1;
    stLine:= TStatusLine.Init(R, WSstDef);
    CRezFile.Put(stLine, DataProj.IdStLine);
    stLine.Done;
  end
  else if WSstDef <> nil then
    Menus.DisposeStatusDef(WSstDef);
  AColl.Done;
end;

function TWSDlgCompile.ProcessDPRTemplate : PCollection;
var
  F  : TextFile;
  S  : String;
  S1 : shortString;
  P  : PStringLine;
  Ix : Integer;
begin
  Result := TCollection.Init(5, 5);
  AssignFile(F, TVWSTemplateDPR);
  Reset(F);
  while not eof(F) do
  begin
    Readln(F, S);
    Ix := S.IndexOf('TVTemplate');
    if Ix > -1 then
    begin
      S := S.Substring(0, Ix) + String(FName) + S.Substring(Ix+10);
    end
    else begin
      Ix := S.IndexOf('TTVApplication');
      if Ix > -1 then
        S := S.Substring(0, Ix) + String(TClassApp) + S.Substring(Ix+14);
    end;
    S1 := shortString(S);
    P := TStringLIne.Init(S1);
    Result.Insert(P);
  end;
  CloseFile(F);
end;

function TWSDlgCompile.ProcessDPRojTemplate : PCollection;
var
  F     : TextFile;
  S     : String;
  S1    : shortString;
  P     : PStringLine;
  Ix    : Integer;
  sGuid : String;
begin
  sGuid := TGuid.NewGuid.ToString;
  Result := TCollection.Init(5, 5);
  AssignFile(F, TVWSTemplateDPROJ);
  Reset(F);
  //        <ProjectGuid>{E04B6BC4-7608-4C1E-884F-21F910250C75}</ProjectGuid>
  while not eof(F) do
  begin
    Readln(F, S);
    Ix := S.IndexOf('TVTemplate');
    if Ix > -1 then
    begin
      S := S.Substring(0, Ix) + String(FName) + S.Substring(Ix+10);
    end
    else begin
      Ix := S.IndexOf('TTVApplication');
      if Ix > -1 then
        S := S.Substring(0, Ix) + String(TClassApp) + S.Substring(Ix+14);
    end;
    if Ix = -1 then
    begin
      Ix := S.IndexOf('<ProjectGuid>');
      if Ix > -1 then
        S := '        <ProjectGuid>'+sGuid+'</ProjectGuid>';
    end;
    S1 := shortString(S);
    P := TStringLIne.Init(S1);
    Result.Insert(P);
  end;
  CloseFile(F);
end;

function TWSDlgCompile.ProcessGlobalsTemplate : PCollection;
var
  F  : TextFile;
  S  : String;
  S1 : shortString;
  P  : PStringLine;
  Ix : Integer;
begin
  Result := TCollection.Init(5, 5);
  AssignFile(F, TVWSGlobals);
  Reset(F);
  while not eof(F) do
  begin
    Readln(F, S);
    Ix := S.IndexOf('TVTemplate');
    if Ix > -1 then
      S := S.Substring(0, Ix) + String(FName) + S.Substring(Ix+10);
    S1 := shortString(S);
    P := TStringLIne.Init(S1);
    Result.Insert(P);
  end;
  CloseFile(F);
end;

function TWSDlgCompile.ProcessFormsUnits : PCollection;
var
  I        : Integer;
  DataForm : PWSFormsDat;
  P        : PWSUnitCompile;
  FormIsRun: Boolean;
begin
  Result := TCollection.Init(10, 5);
  if DataProj.ListForms = nil then Exit;

  DataProj.LastRegType := objects.GetLastObjTypeRegister;

  for I:=0 to DataProj.ListForms.Count-1 do
  begin
    Inc(DataProj.LastRegType);
    DataForm := DataProj.ListForms.At(I);
    DataForm.DataStruct := False;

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
      DataForm.FObjType := DataProj.LastRegType;
      P := TWSUnitCompile.Init(DataForm, FName, cmConst, hcConst, CRezFile);
      Result.Insert(P);
    end;

    if not FormIsRun then
    begin
      Message(DataForm.Form, evCommand, cmClose, nil);
    end;
  end;
end;

procedure TWSDlgCompile.AddUnitToDPR;
var
  PLine    : PStringLine;
  P        : PWSUnitCompile;
  I, J, K  : Integer;
  Ix       : Integer;
  S        : String;
begin
  for I:=0 to DPRCode.Count-1 do
  begin
    PLine := DPRCode.At(I);
    S := String(PLine.Line);
    Ix := S.IndexOf('  App;');
    if Ix > -1 then
    begin
      PLine.Line[Length(PLine.Line)] := ',';
      J := I + 1;
      if (DataProj.GadGetHeap) or (DataProj.GadGetClock) then
      begin
        DPRCode.AtInsert(J, TStringLine.Init('  GadGets,'));
        Inc(J);
      end;

      PLine := TStringLine.Init('  ' + FNGlbUnit);
      DPRCode.AtInsert(J, PLine);
      if UnitsForm.Count > 0 then
        PLine.Line := PLine.Line + ','
      else
        PLine.Line := PLine.Line + ';';
      Inc(J);

      for K:=0 to UnitsForm.Count-1 do
      begin
        P := UnitsForm.At(K);
        PLine := TStringLine.Init('  ' + P.FUnitName);
        DPRCode.AtInsert(J, PLine);
        if K < UnitsForm.Count-1 then
          PLine.Line := PLine.Line + ','
        else
          PLine.Line := PLine.Line + ';';
        Inc(J);
      end;
      Break;
    end;
  end;
end;

procedure TWSDlgCompile.ReplaceMenuCode;
var
  I, J, K : Integer;
  P1, P2  : PStringLine;
  S       : String;
  Ix      : Integer;
begin
  for I:=0 to DPRCode.Count-1 do
  begin
    P1 := DPRCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('.InitMenuBar;');
    if Ix > -1 then
    begin
      J := I;
      for K:=1 to 5 do
        DPRCode.AtFree(J);

      for K:=1 to MenuCode.Count-1 do
      begin
        P2 := MenuCode.At(K);
        P1 := TStringLine.Init(P2.Line);
        DPRCode.AtInsert(J, P1);
        Inc(J);
      end;
      Break;
    end;
  end;
end;

procedure TWSDlgCompile.ReplaceStatusLineCode;
var
  I, J, K : Integer;
  P1, P2  : PStringLine;
  S       : String;
  Ix      : Integer;
begin
  for I:=0 to DPRCode.Count-1 do
  begin
    P1 := DPRCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('.InitStatusLine;');
    if Ix > -1 then
    begin
      J := I;
      for K:=1 to 5 do
        DPRCode.AtFree(J);

      for K:=1 to StLineCode.Count-1 do
      begin
        P2 :=  StLineCode.At(K);
        P1 := TStringLine.Init(P2.Line);
        DPRCode.AtInsert(J, P1);
        Inc(J);
      end;
      Break;
    end;
  end;
end;

procedure TWSDlgCompile.ReplaceGlobalPasCode;
var
  I, J, K : Integer;
  P1      : PStringLine;
  P3      : PCompileCMHCData;
  S       : String;
  S1, S2  : shortString;
  Ix      : Integer;
begin
  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('{ Global Command Constant');
    if Ix > -1 then
    begin
      J := I+1;

      if (cmConst.Count > 0) or (hcConst.Count > 0) then
      begin
        for K:=1 to 2 do
          GlbPasCode.AtFree(J);

        P1 := TStringLine.Init('const');
        GlbPasCode.AtInsert(J, P1);
        Inc(J);
        for K:=0 to cmConst.Count-1 do
        begin
          S1 := '  ';
          P3 := cmConst.At(K);
          if P3.strWarning <> '' then
            S1 := S1 + '// ';

          DRIVERS.ValToshort(S2, P3.cmhcValue);
          S1 := S1 + P3.cmhcName + ' = ' + S2 + '; //From: ' + P3.idControl;
          if P3.strWarning <> '' then
            S1 := S1 + ' //WNG: ' + P3.strWarning;


          P1 := TStringLine.Init(S1);
          GlbPasCode.AtInsert(J, P1);
          Inc(J);
        end;
        if cmConst.Count > 0 then
        begin
          P1 := TStringLine.Init('');
          GlbPasCode.AtInsert(J, P1);
          Inc(J);
        end;

        for K:=0 to hcConst.Count-1 do
        begin
          S1 := '  ';
          P3 := hcConst.At(K);
          if P3.strWarning <> '' then
            S1 := S1 + '// ';

          DRIVERS.ValToshort(S2, P3.cmhcValue);
          S1 := S1 + P3.cmhcName + ' = ' + S2 + '; //From: ' + P3.idControl;
          if P3.strWarning <> '' then
            S1 := S1 + ' //WNG: ' + P3.strWarning;

          P1 := TStringLine.Init(S1);
          GlbPasCode.AtInsert(J, P1);
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSDlgCompile.SaveHistList;
begin
  WSRezHistList:= THistoryResource.Init;
  CRezFile.Put(WSRezHistList, HISTLIST.IdHistListResource);
  WSRezHistList.Done;
end;

procedure TWSDlgCompile.SavePaletteToTVR;
var
  PL : PStringLine;
begin
  PL := TStringLine.Init(DataProj.Palette^);
  CRezFile.Put(PL, IdPalette);
  PL.Done;
end;


procedure TWSDlgCompile.SaveProjectFiles;
var
  F    : TextFile;
  FF   : File;
  I    : Integer;
  J    : Integer;
  P    : PStringLine;
  P1   : PWSUnitCompile;
  SN   : String;
  sPath: String;
begin
  sPath := String(PathProj) + '\';
  SN := sPath + String(FName);
  AssignFile(F, SN + '.dpr');
  ReWrite(F);
  Writeln(F, '');
  Writeln(F, '{ Code generated by Turbo Vision WorkShop - 2026 }');
  Writeln(F, '');
  for I:=0 to DPRCode.Count-1 do
  begin
    P := DPRCode.At(I);
    Writeln(F, P.Line);
  end;
  CloseFile(F);

  AssignFile(F, SN + '.dproj');
  ReWrite(F);
  for I:=0 to DPROJCode.Count-1 do
  begin
    P := DPROJCode.At(I);
    Writeln(F, P.Line);
  end;
  CloseFile(F);

  AssignFile(F, SN + '.Globals.pas');
  ReWrite(F);
  Writeln(F, '');
  Writeln(F, '{ Code generated by Turbo Vision WorkShop - 2026 }');
  Writeln(F, '');
  for I:=0 to GlbPasCode.Count-1 do
  begin
    P := GlbPasCode.At(I);
    Writeln(F, P.Line);
  end;
  CloseFile(F);

  AssignFile(F, SN + '.rc');
  ReWrite(F);
  Writeln(F, FName,' RCDATA ',FName + '.TVR');
  Writeln(F, FName,'_ICO ICON Turbo.Ico');
  Writeln(F, '');
  CloseFile(F);

  if UnitsForm.Count > 0 then
  begin
    for J:=0 to UnitsForm.Count-1 do
    begin
      P1 := UnitsForm.At(J);
      SN := sPath + String(P1.FFilePAS);
      AssignFile(F, SN);
      ReWrite(F);
      Writeln(F, '');
      Writeln(F, '{ Code generated by Turbo Vision WorkShop - 2026 }');
      Writeln(F, '');
      for I:=0 to P1.CodePas.Count-1 do
      begin
        P := P1.CodePas.At(I);
        Writeln(F, P.Line);
      end;
      CloseFile(F);
    end;
  end;

  AssignFile(FF, TVWSTemplateDPROJ);
  {$I-} Erase(FF); {$I+}
  AssignFile(FF, TVWSTemplateDPR);
  {$I-} Erase(FF); {$I+}
  AssignFile(FF, TVWSGlobals);
  {$I-} Erase(FF); {$I+}
  AssignFile(FF, TVWSOwnerPAS);
  {$I-} Erase(FF); {$I+}
end;

procedure TWSDlgCompile.putcmCommandList(P : PVObject; AConstFrom : TConstcmhcFrom);
var
  P1: PCompileCMHCData;

  pwsMenu    : PWSMenuItem;
  Pstline    : PWSStLineItem;
  Idx1, Idx2 : Integer;
  Idx3, Idx4 : Integer;
  FoundFrom1 : TConstcmhcFrom;
  FoundFrom2 : TConstcmhcFrom;
  stdFrom    : TConstcmhcFrom;
begin
  case AConstFrom of
    from_menu:
      begin
        pwsMenu := PWSMenuItem(P);
        if pwsMenu.Item.Command = cmValid then Exit;
        Idx1 := IndexOfCmdPair(pwsMenu.Item.Command);
        Idx2 := IndexOfCmdPair(pwsMenu.cmName);

        //std commnad
        if (Idx1 > -1) or (Idx2 > -1) then
        begin
          if (Idx1 > -1) and (Idx2 > -1) then
          begin
            // Nothing
          end
          else begin
            P1 := TCompileCMHCData.Init(pwsMenu.cmName, pwsMenu.Item.Command,
                                        DataProj.IdMenuBar, from_menu);
            cmConst.Insert(P1);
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
        Idx3 := IndexOfcmhcValue(pwsMenu.Item.Command, cmConst, FoundFrom1);
        Idx4 := IndexOfcmhcValue(pwsMenu.cmName, cmConst, FoundFrom2);

        //check Duplicate command
        if (Idx3 > -1) or (Idx4 > -1) then
        begin
          if (Idx3 > -1) and (Idx4 > -1) then
          begin
            if (FoundFrom1 = FoundFrom2) and (FoundFrom1 = from_windlg) then
            begin
              P1 := cmConst.At(Idx3);
              if P1.cmOpenProc = '' then
              begin
                P1.cmOpenProc := 'Exec' + P1.idControl;
                HasCommand := True;
              end;
            end;
          end
          else begin
            P1 := TCompileCMHCData.Init(pwsMenu.cmName, pwsMenu.Item.Command,
                                        DataProj.IdMenuBar, from_menu);
            cmConst.Insert(P1);
            if Idx3 > -1 then
            begin
              P1.strWarning := '  // Duplicate command value';
              stdFrom := FoundFrom1;
            end
            else begin
              stdFrom := FoundFrom2;
              P1.strWarning := '  // Duplicate command name';
            end;
            case stdFrom of
              from_menu:   P1.strWarning := P1.strWarning + ' (from MenuBar)';
              from_stline: P1.strWarning := P1.strWarning + ' (from Status Line)';
              from_windlg: P1.strWarning := P1.strWarning + ' (from Dlg/Win)';
              from_cntl:   P1.strWarning := P1.strWarning + ' (from Control)';
            end;
          end;
        end
        else begin
          P1 := TCompileCMHCData.Init(pwsMenu.cmName, pwsMenu.Item.Command,
                                      DataProj.IdMenuBar, from_menu);
          cmConst.Insert(P1);
        end;
      end;
    from_stline:
      begin
        Pstline:= PWSStLineItem(P);
        if Pstline.cmValue = cmValid then Exit;

        Idx1 := IndexOfCmdPair(Pstline.cmValue);
        Idx2 := IndexOfCmdPair(Pstline.cmName);
        //std commnad
        if (Idx1 > -1) or (Idx2 > -1) then Exit;
        begin
          if (Idx1 > -1) and (Idx2 > -1) then
          begin
            // Nothing
          end
          else begin
            P1 := TCompileCMHCData.Init(Pstline.cmName, Pstline.cmValue,
                                        DataProj.IdStLine, from_stline);
            cmConst.Insert(P1);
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
        Idx3 := IndexOfcmhcValue(Pstline.cmValue, cmConst, FoundFrom1);
        Idx4 := IndexOfcmhcValue(Pstline.cmName, cmConst, FoundFrom2);

        //check Duplicate command
        if (Idx3 > -1) or (Idx4 > -1) then
        begin
          if (Idx3 > -1) and (Idx4 > -1) then
          begin
            if (FoundFrom1 = FoundFrom2) and (FoundFrom1 = from_windlg) then
            begin
              P1 := cmConst.At(Idx3);
              if P1.cmOpenProc = '' then
              begin
                P1.cmOpenProc := 'Exec' + P1.idControl;
                HasCommand := True;
              end;
            end;
          end
          else begin
            P1 := TCompileCMHCData.Init(Pstline.cmName, Pstline.cmValue,
                                        DataProj.IdStLine, from_stline);
            cmConst.Insert(P1);
            if Idx3 > -1 then
            begin
              P1.strWarning := '  // Duplicate command value';
              stdFrom := FoundFrom1;
            end
            else begin
              stdFrom := FoundFrom2;
              P1.strWarning := '  // Duplicate command name';
            end;
            case stdFrom of
              from_menu:   P1.strWarning := P1.strWarning + ' (from MenuBar)';
              from_stline: P1.strWarning := P1.strWarning + ' (from Status Line)';
              from_windlg: P1.strWarning := P1.strWarning + ' (from Dlg/Win)';
              from_cntl:   P1.strWarning := P1.strWarning + ' (from Control)';
            end;
          end;
        end
        else begin
          P1 := TCompileCMHCData.Init(Pstline.cmName, Pstline.cmValue,
                                      DataProj.IdStLine, from_stline);
          cmConst.Insert(P1);
        end;
      end;
    from_windlg:
      begin

      end;
    from_cntl:
      begin

      end;
  end;
end;

procedure TWSDlgCompile.puthcContextList(P : PVObject; AConstFrom : TConstcmhcFrom);
var
  P1: PCompileCMHCData;

  pwsMenu    : PWSMenuItem;
  Idx1, Idx2 : Integer;
  Idx3, Idx4 : Integer;
  FoundFrom1 : TConstcmhcFrom;
  FoundFrom2 : TConstcmhcFrom;
  stdFrom    : TConstcmhcFrom;
begin
  case AConstFrom of
    from_menu:
      begin
        pwsMenu := PWSMenuItem(P);
        if pwsMenu.Item.HelpCtx = hcNoContext then Exit;
        Idx1 := IndexOfHCPair(pwsMenu.Item.HelpCtx);
        Idx2 := IndexOfHCPair(pwsMenu.hcName);

        //std Help Context
        if (Idx1 > -1) or (Idx2 > -1) then
        begin
          if (Idx1 > -1) and (Idx2 > -1) then
          begin
            // Nothing
          end
          else begin
            P1 := TCompileCMHCData.Init(pwsMenu.hcName, pwsMenu.Item.HelpCtx,
                                        DataProj.IdMenuBar, from_menu);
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
        Idx3 := IndexOfcmhcValue(pwsMenu.Item.HelpCtx, hcConst, FoundFrom1);
        Idx4 := IndexOfcmhcValue(pwsMenu.hcName, hcConst, FoundFrom2);

        //check Duplicate Help Context
        if (Idx3 > -1) or (Idx4 > -1) then
        begin
          if (Idx3 > -1) and (Idx4 > -1) then
          begin
            // Nothing
          end
          else begin
            P1 := TCompileCMHCData.Init(pwsMenu.hcName, pwsMenu.Item.HelpCtx,
                                        DataProj.IdMenuBar, from_menu);
            hcConst.Insert(P1);
            if Idx3 > -1 then
            begin
              P1.strWarning := '  // Duplicate context help value';
              stdFrom := FoundFrom1;
            end
            else begin
              stdFrom := FoundFrom2;
              P1.strWarning := '  // Duplicate context help name';
            end;
            case stdFrom of
              from_menu:   P1.strWarning := P1.strWarning + ' (from MenuBar)';
              from_stline: P1.strWarning := P1.strWarning + ' (from Status Line)';
              from_windlg: P1.strWarning := P1.strWarning + ' (from Dlg/Win)';
              from_cntl:   P1.strWarning := P1.strWarning + ' (from Control)';
            end;
          end;
        end
        else begin
          P1 := TCompileCMHCData.Init(pwsMenu.hcName, pwsMenu.Item.HelpCtx,
                                      DataProj.IdMenuBar, from_menu);
          hcConst.Insert(P1);
        end;
      end;
    from_stline:
      begin
        //Pstline:= PWSStLineItem(P);
        //Status line does not contain context help because it uses the
        //context help indexed to a menu bar item command.
      end;
    from_windlg:
      begin

      end;
    from_cntl:
      begin

      end;
  end;
end;

procedure TWSDlgCompile.ProcessesCodePrn;
var
  I : Integer;
  P : PWSUnitCompile;
  P1: PCompileCMHCData;
  CW: Integer;
begin
  Writeln(FT, '');
  Writeln(FT, ' ---> Pascal code for the DPR project: ');
  Writeln(FT, ' --> Begin Code: ');
  Writeln(FT, '');
  PrintCode(DPRCode);
  Writeln(FT, ' --> End Code: ');
  Writeln(FT, '');

  Writeln(FT, ' ---> XML code for the DPROJ project: ');
  Writeln(FT, ' --> Begin Code: ');
  Writeln(FT, '');
  PrintCode(DPROJCode);
  Writeln(FT, ' --> End Code: ');
  Writeln(FT, '');

  Writeln(FT, ' ---> Pascal code for global declarations: ');
  Writeln(FT, ' --> Begin Code: ');
  Writeln(FT, '');
  PrintCode(GlbPasCode); //Por ahora
  Writeln(FT, ' --> End Code: ');
  Writeln(FT, '');

  if UnitsForm.Count > 0 then
  begin
    for I:=0 to UnitsForm.Count-1 do
    begin
      P := UnitsForm.At(I);
      Writeln(FT, ' ---> Pascal code for "' + P.FFilePAS + '":');
      Writeln(FT, ' --> Begin Code: ');
      Writeln(FT, '');
      PrintCode(P.CodePas); //Por ahora
      Writeln(FT, ' --> End Code: ');
      Writeln(FT, '');
    end;
  end;
  //PrintCode(GlbPasCode); //Por ahora

  CW := 0;
  for I:=0 to cmConst.Count-1 do
  begin
    P1 := cmConst.At(I);
    if P1.cmOpenProc = '' then
      Inc(CW);
  end;
  if CW = 0 then Exit;

  Writeln(FT, '');
  Writeln(FT, ' ---> Warnings regarding undefined commands in the menu bar: ');
  Writeln(FT, ' --> Begin Warnings: ');
  for I:=0 to cmConst.Count-1 do
  begin
    P1 := cmConst.At(I);
    if P1.cmOpenProc = '' then
    begin
      CompilingForm.setWarning;
      if P1.DataForm <> nil then
      begin
        Write(FT, '   --> WNG Form "', PWSFormsDat(P1.DataForm).Name, '" ');
        Write(FT, 'cm Command: ', PWSFormsDat(P1.DataForm).cmName, ' = ');
        Writeln(FT, PWSFormsDat(P1.DataForm).cmValue, ';');
      end
      else begin
        Write(FT, '   --> WNG Control Id "', P1.idControl, '" ');
        Write(FT, 'cm Command: ', P1.cmhcName, ' = ');
        Writeln(FT, P1.cmhcValue, ' NO associated with any form;');
      end;
    end;
  end;
  Writeln(FT, ' --> End Warnings: ');
  Writeln(FT, '');
end;

procedure TWSDlgCompile.InsertCommandEvent;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  S1      : shortString;
  Cntl    : PCompileCMHCData;
  LCmdDef : PCollection;

  procedure AddCommandDef;
  var
    I, Ix : Integer;
    sCmd : String;
  begin
    S := String(CDefCommand[0]);
    sCmd := String(PWSFormsDat(Cntl.DataForm).cmName);
    S := S.Replace('cmValid', sCmd);
    S1 := shortString(S);
    LCmdDef.Insert(TStringLine.Init(S1));
    for I:=1 to 4 do
    begin
      S1 := CDefCommand[I];
      if I = 2 then
      begin
        sCmd := String(S1);
        Ix := sCmd.IndexOf('{');
        sCmd := sCmd.Substring(0, Ix);
        S1 := shortString(sCmd) + Cntl.cmOpenProc +';';
      end;
      LCmdDef.Insert(TStringLine.Init(S1));
    end;
  end;

begin
  LCmdDef := TCollection.Init(10, 5);
  for K:=0 to cmConst.Count-1 do
  begin
    Cntl := cmConst.At(K);
    if Cntl.cmOpenProc <> '' then
      AddCommandDef;
  end;
  LCmdDef.Insert(TStringLine.Init(CDefCommandEvent[2]));
  LCmdDef.AtInsert(0, TStringLine.Init(CDefCommandEvent[0]));

  for I:=0 to DPRCode.Count-1 do
  begin
    PLine := DPRCode.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('evCommand:');
    if Ix > -1 then
    begin
      J := I + 2;
      DPRCode.AtFree(J);
      for K:=0 to LCmdDef.Count-1 do
      begin
        PLine := LCmdDef.At(K);
        DPRCode.AtInsert(J, TStringLine.Init(PLine.Line));
        Inc(J);
      end;
      Break;
    end;
  end;
  LCmdDef.Done;
end;

procedure TWSDlgCompile.InsertPrivateMethod;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S       : String;
  S1      : shortString;
  Cntl    : PCompileCMHCData;
begin
  for I:=0 to DPRCode.Count-1 do
  begin
    PLine := DPRCode.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('InitStatusLine; override;');
    if Ix > -1 then
    begin
      J := I + 1;
      DPRCode.AtInsert(J, TStringLine.Init('  private'));
      Inc(J);
      for K:=0 to cmConst.Count-1 do
      begin
        Cntl := cmConst.At(K);
        if Cntl.cmOpenProc <> '' then
        begin
          S1 := '    procedure ' + Cntl.cmOpenProc + ';';
          DPRCode.AtInsert(J, TStringLine.Init(S1));
          Inc(J);
        end;
      end;
      Break;
    end;
  end;
end;

procedure TWSDlgCompile.InsertPrivateExecMethod;
var
  I, J, K : Integer;
  PLine   : PStringLine;
  Ix      : Integer;
  S1      : shortString;
  S       : String;
  Cntl    : PCompileCMHCData;
  LMethod : PCollection;
  RezId   : shortString;
  RezGet  : shortString;
  sShort  : shortString;
  TVRName : FNameStr;
  ProcUnit: PWSUnitCompile;

  function FindUnit : PWSUnitCompile;
  var
    I : Integer;
    P : PWSUnitCompile;
  begin
    Result := nil;
    if UnitsForm <> nil then
    begin
      for I:=0 to UnitsForm.Count-1 do
      begin
        P := UnitsForm.At(I);
        if P.DataForm.Name = PWSFormsDat(Cntl.DataForm).Name  then
        begin
          Result := P;
          Break;
        end;
      end;
    end;
  end;


  procedure AddExecDialog;
  var
    AListAux : PCollection;
    I        : Integer;
    PL       : PStringLine;
  begin
    LMethod.Insert(TStringLine.Init(''));
    S1 := 'procedure ' + TClassApp + '.' + Cntl.cmOpenProc + ';';
    LMethod.Insert(TStringLine.Init(S1));
    LMethod.Insert(TStringLine.Init('var'));
    if PWSFormsDat(Cntl.DataForm).DataStruct then
    begin
      S1 := '  Data : TRec_' + PWSFormsDat(Cntl.DataForm).Name+';';
      LMethod.Insert(TStringLine.Init(S1));
    end;
    S1 := '  AForm : P' + PWSFormsDat(Cntl.DataForm).Name+';';
    LMethod.Insert(TStringLine.Init(S1));
    LMethod.Insert(TStringLine.Init('begin'));

    ProcUnit := FindUnit;
    if PWSFormsDat(Cntl.DataForm).DataStruct then
    begin
      S1 := '  FillChar(Data, SizeOf(TRec_' + PWSFormsDat(Cntl.DataForm).Name + '), 0);';
      LMethod.Insert(TStringLine.Init(S1));
      if ProcUnit <> nil then
      begin
        AListAux := ProcUnit.GetDataStruct;
        if AListAux <> nil then
        begin
          LMethod.Insert(TStringLine.Init(''));
          for I:=0 to ALIstAux.Count-1 do
          begin
            PL := ALIstAux.At(I);
            LMethod.Insert(TStringLine.Init(PL.Line));
          end;
          LMethod.Insert(TStringLine.Init(''));
          AListAux.Done;
        end;
      end;
    end;

    S1 := '  AForm := T' + PWSFormsDat(Cntl.DataForm).Name+'.Init;';
    LMethod.Insert(TStringLine.Init(S1));

    sShort := '  // *** ' + PWSFormsDat(Cntl.DataForm).Name +
              ' from resource file "' + TVRName +'" ***';
    RezId  := #39 + PWSFormsDat(Cntl.DataForm).Name + #39;
    RezGet := '  // AForm := P' + PWSFormsDat(Cntl.DataForm).Name +
              '(RezFile.Get(' + RezId + '));';
    LMethod.Insert(TStringLine.Init(sShort));
    LMethod.Insert(TStringLine.Init(RezGet));

    if PWSFormsDat(Cntl.DataForm).DataStruct then
      S1 := '  if Application.ExecuteDialog(AForm, @Data) <> cmCancel then'
    else
      S1 := '  if Application.ExecuteDialog(AForm, nil) <> cmCancel then';
    LMethod.Insert(TStringLine.Init(S1));
    LMethod.Insert(TStringLine.Init('  begin'));  //process the result of the dialogue here
    LMethod.Insert(TStringLine.Init('    { process the result of the dialogue here }'));
    LMethod.Insert(TStringLine.Init('    { Do not forget to free memory used by pointers. }'));
    LMethod.Insert(TStringLine.Init('    { Depending on the type of pointer, }'));
    LMethod.Insert(TStringLine.Init('    { it is recommended to use: }'));
    LMethod.Insert(TStringLine.Init('    { objects.DisposeStr(PString); }'));
    LMethod.Insert(TStringLine.Init('    {               OR             }'));
    LMethod.Insert(TStringLine.Init('    { memory.DisposeBuffer(Pointer); }'));
    LMethod.Insert(TStringLine.Init('  end;'));
    if ProcUnit <> nil then
    begin
      for I:=0 to ProcUnit.CodeDone.Count-1 do
      begin
        S1 := PStringlIne(ProcUnit.CodeDone.At(I)).Line;
        LMethod.Insert(TStringLine.Init(S1));
      end;
    end;

    LMethod.Insert(TStringLine.Init('end;'));
  end;

  procedure AddExecWindow;
  var
    AListAux : PCollection;
    I        : Integer;
    PL       : PStringLine;
  begin
    LMethod.Insert(TStringLine.Init(''));
    S1 := 'procedure ' + TClassApp + '.' + Cntl.cmOpenProc + ';';
    LMethod.Insert(TStringLine.Init(S1));
    LMethod.Insert(TStringLine.Init('var'));
    if PWSFormsDat(Cntl.DataForm).DataStruct then
    begin
      S1 := '  Data : TRec_' + PWSFormsDat(Cntl.DataForm).Name+';';
      LMethod.Insert(TStringLine.Init(S1));
    end;
    S1 := '  AForm : P' + PWSFormsDat(Cntl.DataForm).Name+';';
    LMethod.Insert(TStringLine.Init(S1));
    S1 := '  P : PView;';
    LMethod.Insert(TStringLine.Init(S1));

    LMethod.Insert(TStringLine.Init('begin'));

    ProcUnit := FindUnit;
    if PWSFormsDat(Cntl.DataForm).DataStruct then
    begin
      S1 := '  FillChar(Data, SizeOf(TRec_' + PWSFormsDat(Cntl.DataForm).Name + '), 0);';
      LMethod.Insert(TStringLine.Init(S1));
      if ProcUnit <> nil then
      begin
        AListAux := ProcUnit.GetDataStruct;
        if AListAux <> nil then
        begin
          LMethod.Insert(TStringLine.Init(''));
          for I:=0 to ALIstAux.Count-1 do
          begin
            PL := ALIstAux.At(I);
            LMethod.Insert(TStringLine.Init(PL.Line));
          end;
          LMethod.Insert(TStringLine.Init(''));
          AListAux.Done;
        end;
      end;
    end;

    S1 := '  AForm := T' + PWSFormsDat(Cntl.DataForm).Name+'.Init;';
    LMethod.Insert(TStringLine.Init(S1));

    sShort := '  // *** ' + PWSFormsDat(Cntl.DataForm).Name +
              ' from resource file "' + TVRName +'" ***';
    RezId  := #39 + PWSFormsDat(Cntl.DataForm).Name + #39;
    RezGet := '  // AForm := P' + PWSFormsDat(Cntl.DataForm).Name +
              '(RezFile.Get(' + RezId + '));';
    LMethod.Insert(TStringLine.Init(sShort));
    LMethod.Insert(TStringLine.Init(RezGet));

    S1 := '  P := Application.ValidView(AForm);';
    LMethod.Insert(TStringLine.Init(S1));
    S1 := '  DeskTop.Insert(P);';
    LMethod.Insert(TStringLine.Init(S1));
    if PWSFormsDat(Cntl.DataForm).DataStruct then
    begin
      LMethod.Insert(TStringLine.Init('  AForm.SetData(Data);'));
    end;

    LMethod.Insert(TStringLine.Init('end;'));
  end;

begin
  TVRName := FName + '.TVR';
  LMethod := TCollection.Init(10, 5);
  for K:=0 to cmConst.Count-1 do
  begin
    Cntl := cmConst.At(K);
    if Cntl.cmOpenProc <> '' then
    begin
      if PWSFormsDat(Cntl.DataForm).FormType = ft_dialog then
        AddExecDialog
      else
        AddExecWindow;
    end;
  end;

  for I:=0 to DPRCode.Count-1 do
  begin
    PLine := DPRCode.At(I);
    S := String(PLine.Line);

    Ix := S.IndexOf('{ Private methods }');
    if Ix > -1 then
    begin
      J := I + 1;
      for K:=0 to LMethod.Count-1 do
      begin
        PLine := LMethod.At(K);
        DPRCode.AtInsert(J, TStringLine.Init(PLine.Line));
        Inc(J);
      end;
      Break;
    end;
  end;
  LMethod.Done;
end;

procedure TWSDlgCompile.InsertHistListInDPR;
var
  I, J    : Integer;
  P1      : PStringLine;
  S       : String;
  S1      : shortString;
  Ix      : Integer;
begin
  for I:=0 to DPRCode.Count-1 do
  begin
    P1 := DPRCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('  inherited Init;');
    if Ix > -1 then
    begin
      J := I + 1;
      S1 := '  LoadHistListResource;';
      DPRCode.AtInsert(J, TStringLine.Init(S1));
      Break;
    end;
  end;

  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('implementation');
    if Ix > -1 then
    begin
      J := I - 1;
      GlbPasCode.AtInsert(J, TStringLine.Init(''));
      Inc(J);
      S1 := '{ global procedure for loading resources from the history list }';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'procedure LoadHistListResource;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Break;
    end;
  end;
  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('{ TProtectedStream }');
    if Ix > -1 then
    begin
      J := I - 1;
      GlbPasCode.AtInsert(J, TStringLine.Init(''));
      Inc(J);
      S1 := 'procedure LoadHistListResource;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'var';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  HistoryRez : PHistoryResource;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'begin';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  HistoryRez := PHistoryResource(RezFile.Get(IdHistListResource));';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  HistoryRez.Done;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'end;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      //Inc(J);
      //GlbPasCode.AtInsert(J, TStringLine.Init(''));
      Break;
    end;
  end;
end;

procedure TWSDlgCompile.InsertCodePaletteToDPR;
var
  I, J    : Integer;
  P1      : PStringLine;
  S       : String;
  S1      : shortString;
  Ix      : Integer;
begin
  for I:=0 to DPRCode.Count-1 do
  begin
    P1 := DPRCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('  inherited Init;');
    if Ix > -1 then
    begin
      J := I + 1;
      S1 := '  LoadProjectPalette;';
      DPRCode.AtInsert(J, TStringLine.Init(S1));
      Break;
    end;
  end;

  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('implementation');
    if Ix > -1 then
    begin
      J := I - 1;
      GlbPasCode.AtInsert(J, TStringLine.Init(''));
      Inc(J);
      S1 := '{ global procedure for loading the project color palette into the application }';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'procedure LoadProjectPalette;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Break;
    end;
  end;
  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('uses Memory,');
    if Ix > -1 then
    begin
      S1 := P1.Line;
      Dec(S1[0]);
      S1 := S1 + ', App;';
      P1.Line := S1;
      Break;
    end;
  end;
  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('{ TProtectedStream }');
    if Ix > -1 then
    begin
      J := I - 1;
      GlbPasCode.AtInsert(J, TStringLine.Init(''));
      Inc(J);
      S1 := 'procedure LoadProjectPalette;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'var';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  PL : PStringLine;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  PS : PString;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'begin';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  PL := PStringLine(RezFile.Get(' +#39 + Self.IdPalette + #39 + '));';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  PS := @CAppColor;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  Move(PL.Line[0], PS^[0], Length(PL.Line)+1);';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  PL.Done;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'end;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      //Inc(J);
      //GlbPasCode.AtInsert(J, TStringLine.Init(''));
      Break;
    end;
  end;
end;

procedure TWSDlgCompile.SaveStringListMakerToTVR;
var
  P : PWSDatStrMaker;
  I : Integer;
  strListmaker : PStrListMaker;
begin
  strListmaker := TStrListMaker.Init(1024*1024, 65520);
  for I:=0 to DataProj.StrList.Count-1 do
  begin
    P := DataProj.StrList.At(I);
    strListmaker.Put(P.StrCode, P.MkStr);
  end;
  CRezFile.Put(strListmaker, Self.IdStrings);
  strListmaker.Done;
end;

procedure TWSDlgCompile.InsertCodeStrLisMakerToDPR;
var
  I, J, K : Integer;
  P1      : PStringLine;
  S       : String;
  S1      : shortString;
  Ix      : Integer;
  P2      : PWSDatStrMaker;
begin
  for I:=0 to DPRCode.Count-1 do
  begin
    P1 := DPRCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('  inherited Init;');
    if Ix > -1 then
    begin
      J := I + 1;
      S1 := '  LoadStringListResource;';
      DPRCode.AtInsert(J, TStringLine.Init(S1));
      Break;
    end;
  end;
  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('implementation');
    if Ix > -1 then
    begin
      J := I - 1;
      GlbPasCode.AtInsert(J, TStringLine.Init(''));
      Inc(J);
      S1 := '{ global project procedure for loading a string list resource }';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'procedure LoadStringListResource;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Break;
    end;
  end;
  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('{ TProtectedStream }');
    if Ix > -1 then
    begin
      J := I - 1;
      GlbPasCode.AtInsert(J, TStringLine.Init(''));
      Inc(J);
      S1 := 'procedure LoadStringListResource;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'begin';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  RegisterType(RStringList);';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  RezStrings := PStringList(RezFile.Get(' +#39 + Self.IdStrings + #39 + '));';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := 'end;';
      GlbPasCode.AtInsert(J, TStringLine.Init(S1));
      Break;
    end;
  end;
  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('{ Global variables for extracting');
    if Ix > -1 then
    begin
      J := I;
      Ix := 0;
      for K:=0 to DataProj.StrList.Count-1 do
      begin
        P2 := DataProj.StrList.At(K);
        if not P2.IsHC then
        begin
          Inc(Ix);
          S1 := '  ' + P2.StrKey + ' = $' + WH(P2.StrCode) + '; //From: ' + Self.IdStrings;
          GlbPasCode.AtInsert(J, TStringLine.Init(S1));
          Inc(J);
        end;
      end;
      if Ix > 0 then
        GlbPasCode.AtInsert(J, TStringLine.Init(''));
      Break;
    end;
  end;
end;

procedure TWSDlgCompile.DeleteCodeStrLisMaker;
var
  I, J    : Integer;
  P1      : PStringLine;
  S       : String;
  Ix      : Integer;
begin
  for I:=0 to DPRCode.Count-1 do
  begin
    P1 := DPRCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('if RezStrings <> nil then');
    if Ix > -1 then
    begin
      J := I;
      DPRCode.AtFree(J);
      DPRCode.AtFree(J);
      Break;
    end;
  end;
  for I:=0 to GlbPasCode.Count-1 do
  begin
    P1 := GlbPasCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('RezStrings : PStringList = nil;');
    if Ix > -1 then
    begin
      J := I;
      GlbPasCode.AtFree(J);
      Break;
    end;
  end;
end;

procedure TWSDlgCompile.InsertGadgets;
var
  I, J    : Integer;
  P1      : PStringLine;
  S       : String;
  S1      : shortString;
  Ix      : Integer;
begin
  for I:=0 to DPRCode.Count-1 do
  begin
    P1 := DPRCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('constructor Init; reintroduce;');
    if Ix > -1 then
    begin
      J := I;
      if Self.DataProj.GadGetClock then
      begin
        S1 := '    Clock: PClockView;';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
      end;
      if Self.DataProj.GadGetHeap then
      begin
        S1 := '    Heap: PHeapView;';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
      end;
      Break;
    end;
  end;                   //  MaximizeScreen;
  for I:=0 to DPRCode.Count-1 do
  begin
    P1 := DPRCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('RezStream := TProtectedStream.Init');
    if Ix > -1 then
    begin
      J := I-1;
      S1 := 'var';
      DPRCode.AtInsert(J, TStringLine.Init(S1));
      Inc(J);
      S1 := '  R : objects.TRect;';
      DPRCode.AtInsert(J, TStringLine.Init(S1));
      Break;
    end;
  end;

  for I:=0 to DPRCode.Count-1 do
  begin
    P1 := DPRCode.At(I);
    S  := String(P1.Line);
    Ix := S.IndexOf('MaximizeScreen;');
    if Ix > -1 then
    begin
      J := I+1;
      if Self.DataProj.GadGetClock then
      begin
        DPRCode.AtInsert(J, TStringLine.Init(''));
        Inc(J);
        S1 := '  GetExtent(R);';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
        S1 := '  R.A.X := R.B.X - 9;';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
        S1 := '  R.B.Y := R.A.Y + 1;';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
        S1 := '  Clock := TClockView.Init(R);';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
        S1 := '  Insert(Clock);';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
      end;
      if Self.DataProj.GadGetHeap then
      begin
        DPRCode.AtInsert(J, TStringLine.Init(''));
        Inc(J);
        S1 := '  GetExtent(R);';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
        S1 := '  Dec(R.B.X);';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
        S1 := '  R.A.X := R.B.X - 9;';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
        S1 := '  R.A.Y := R.B.Y - 1;';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
        S1 := '  Heap := THeapView.Init(R);';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
        Inc(J);
        S1 := '  Insert(Heap);';
        DPRCode.AtInsert(J, TStringLine.Init(S1));
      end;
      Break;
    end;
  end;
end;


function TWSDlgCompile.getMaxProgress : int64;
var
  WSMenu  : PMenu;
  WSstDef : PStatusDef;
  AColl   : TCollection;
  I       : Integer;
  DataForm: PWSFormsDat;
begin
  AColl  := TCollection.Init(5, 5);
  WSMenu := BuildStringMenuBar(AColl);
  Result := AColl.Count;

  if WSMenu <> nil then
    Menus.DisposeMenu(WSMenu);
  AColl.Done;

  AColl   := TCollection.Init(5, 5);
  WSstDef := BuildStringStatusLine(AColl);
  Result  := Result + AColl.Count;

  if WSstDef <> nil then
    Menus.DisposeStatusDef(WSstDef);
  AColl.Done;

  Result  := Result + DataProj.ListForms.Count;

  for I:=0 to DataProj.ListForms.Count-1 do
  begin
    DataForm := DataProj.ListForms.At(I);
    if DataForm.Childs <> nil then
      Result  := Result + DataForm.Childs.Count;
  end;
end;

procedure TWSDlgCompile.InitCompilation;
var
  P : PView;
begin
  Self.Hide;
  CompilingForm := TWSCompiling.Init;
  CompilingForm.setParentView(Self);
  CompilingForm.setProject(FName);
  CompilingForm.setMaxProgressBar(SElf.MaxProgress);

  CompilingForm.setProcess('Starting...');

  P := Application.ValidView(CompilingForm);
  App.DeskTop.ExecView(P);
end;

procedure TWSDlgCompile.doCompiling;
begin
  CompilingForm.setProcess('DPR File...');
  DPRCode   := ProcessDPRTemplate;

  CompilingForm.setProcess('DPROJ File...');
  DPROJCode := ProcessDPRojTemplate;

  CompilingForm.setProcess('Globals Unit...');
  GlbPasCode:= ProcessGlobalsTemplate;

  CompilingForm.setProcess('Forms Unit...');
  UnitsForm := ProcessFormsUnits;

  CompilingForm.setProcess('Add units to the project...');
  AddUnitToDPR;

  CompilingForm.setProcess('MenuBar...');
  MenuCode := CompileMenuCode;
  CompilingForm.setProcess('Menu code...');
  ReplaceMenuCode;

  CompilingForm.setProcess('StatusLine...');
  StLineCode := CompileStLineCode;
  CompilingForm.setProcess('StatusLine code...');
  ReplaceStatusLineCode;

  CompilingForm.setProcess('GlobalPas code...');
  ReplaceGlobalPasCode;

  if Self.HasCommand then
  begin
    CompilingForm.setProcess('Inserting command events...');
    InsertCommandEvent;
    CompilingForm.setProcess('Inserting private methods...');
    InsertPrivateMethod;
    CompilingForm.setProcess('Private method code...');
    InsertPrivateExecMethod;
  end;

  if (DataProj.GadGetHeap) or (DataProj.GadGetClock) then
  begin
    CompilingForm.setProcess('inserting gadgets...');
    InsertGadgets;
  end;


  if CompileHistList then
  begin
    CompilingForm.setProcess('History list to TVR...');
    SaveHistList;
    CompilingForm.setProcess('History list to DPR...');
    InsertHistListInDPR;
  end;
  if HasPalette then
  begin
    CompilingForm.setProcess('Project Palette to TVR...');
    SavePaletteToTVR;
    CompilingForm.setProcess('Project Palette to DPR...');
    InsertCodePaletteToDPR;
  end;
  if (DataProj.StrList <> nil) and (DataProj.StrList.Count > 0) then
  begin
    CompilingForm.setProcess('String List Maker...');
    SaveStringListMakerToTVR;
    CompilingForm.setProcess('Str. List Maker to DPR...');
    InsertCodeStrLisMakerToDPR;
  end
  else begin
    DeleteCodeStrLisMaker;
  end;

  CompilingForm.setProcess('Generating log file...');
  ProcessesCodePrn;

  CompilingForm.setProcess('Saving project files...');
  SaveProjectFiles;

  CompilingForm.setProcess('Saving LOG file...');
  SaveLog;

  CompilingForm.setProcess('Saving TVR file...');
  CRezFile.Done;
  CRezStream.Done;
  CRezFile := nil;
  CRezStream := nil;
  CompilingForm.setProcess('Compilation finished...');

  CompilingForm.DoneCompiling;
  //SetAppMaxSpeed(False);
end;

procedure TWSDlgCompile.DoneCompilation(ATerminated : Boolean);
begin
  if CompilingForm <> nil then
    CompilingForm.EndState := cmCancel;
  Terminated := ATerminated;
end;

procedure TWSDlgCompile.doCompilingTerminate;
begin
  CompilingForm.Done;
  CompilingForm := nil;
  if Terminated then
    postmessage(Self, evCommand, cmCancel, nil)
  else begin
    Self.Show;
    Terminal.VScrollBar.SetValue(0);
  end;
end;


end.
