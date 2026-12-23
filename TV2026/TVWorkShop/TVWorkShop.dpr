program TVWorkShop;

{$APPTYPE CONSOLE}

{$R 'TVWorkShop.res' 'resources\TVWorkShop.rc'}

uses
  System.SysUtils,
  Objects,
  Drivers,
  Memory,
  Views,
  Menus,
  Dialogs,
  App,
  StdDlg,
  MsgBox,
  Editors,
  TVForm in 'TVForm.pas',
  WSDefs in 'WSDefs.pas',
  WSGlobals in 'WSGlobals.pas',
  WSMenus in 'WSMenus.pas',
  WSStatusLine in 'WSStatusLine.pas',
  WSForms in 'WSForms.pas',
  WSControls in 'WSControls.pas',
  WSCntlEditors in 'WSCntlEditors.pas',
  WSStrmRegs in 'WSStrmRegs.pas',
  WSCompile in 'WSCompile.pas',
  TVTemplate.Globals in 'resources\TVTemplate.Globals.pas',
  TVTemplate.Owner in 'resources\TVTemplate.Owner.pas',
  WSUnitCompile in 'WSUnitCompile.pas',
  WSCompiling in 'WSCompiling.pas',
  WSPaletteDsgn in 'WSPaletteDsgn.pas',
  WSStringMaker in 'WSStringMaker.pas';

type
  TVWSApp = class(TApplication)
  public
    ClipWindow: PEditWindow;
    Form      : PTVForm;
    Inicio    : Boolean;
    Modif     : Boolean;
    FNProj    : FNameStr;

    WSForms   : PWSForms;
    WSCntls   : PWSDialogCntls;
    constructor Init; reintroduce;
    destructor Done; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Idle; override;
    procedure InitMenuBar; override;
    procedure InitStatusLine; override;
    function Valid(Command: Word): Boolean; override;
    procedure InitWindowsClipBoard; override;
  private
    procedure ShowAboutDialog;
    procedure CompileProj;
    procedure ChangeDir;
    procedure CreateForm(const isNew : Boolean = True);
    procedure EditProj;
    procedure OpenForm;
    procedure ClearData;
    procedure CloseAndCreateForm(const isNew : Boolean = True);
    function ChkDialogsModif : Boolean;
    procedure PutFileNameForm;
    procedure EditMenuDesign;
    procedure EditStLineDesign;
    procedure AddGadGets;
    procedure OpenWSForms;
    procedure OpenColorPalette;
    procedure OpenStringMaker;
    procedure OpenWSControls;
    function OpenClipboardText(Visible: Boolean): PEditWindow;
  end;

constructor TVWSApp.Init;
begin
  {$I-} System.ChDir(TVWSProjFolder); {$I+}
  if IOResult <> 0 then
    {$I-} System.MkDir(TVWSProjFolder); {$I+}
  inherited Init;
  MaximizeScreen;
  Form         := nil;
  Inicio       := True;
  Modif        := False;
  FNProj       := '';
  WSForms       := nil;
  WSCntls      := nil;
  IsDesignTime := True;
  ClipWindow := OpenClipboardText(False);
  if ClipWindow <> nil then
  begin
    Editors.SetClipboardEditor(ClipWindow.Editor);
    ClipWindow.Editor.CanUndo := False;
  end;
  {$IFDEF DEBUG}
    SaveFileStreamRec('StreamRec.log');
  {$ENDIF}
end;

destructor TVWSApp.Done;
begin
  if Form <> nil then
    message(Form, evBroadCast, cmClosing, nil);
  RestoreDirectory;
  ClearData;
  inherited Done;
end;

function TVWSApp.GetPalette: PPalette;
begin
  Result := inherited GetPalette;
  {if WSPalletDesign = nil then
    Result := inherited GetPalette
  else
    Result := @AppPal;}
end;

procedure TVWSApp.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmNew:
        begin
          if Form = nil then
            CreateForm(True)
          else begin
            ChkDialogsModif;
            if WSForms <> nil then
            begin
              if (not Modif) and (WSForms.Modified) then
                Modif := True;
            end;
            if (not Modif) and (Form.Modif) then
              Modif := True;

            if ((Modif) and (CanCreateNew(FNProj))) or (not Modif) then
              Self.CloseAndCreateForm(True);
          end;
          ClearEvent(Event);
        end;
      cmOpen:
        begin
          if Form = nil then
          begin
            OpenForm;
          end
          else begin
            ChkDialogsModif;
            if WSForms <> nil then
            begin
              if (not Modif) and (WSForms.Modified) then
                Modif := True;
            end;
            if (not Modif) and (Form.Modif) then
              Modif := True;
            if ((Modif) and (CanCreateNew(FNProj))) or (not Modif) then
            begin
              OpenForm;
            end;
          end;
        end;
      cmSave:
        begin
          ChkDialogsModif;
          if FNProj = '' then
          begin
            if SaveAsProj(FNProj) then
            begin
              Modif := not SaveTVProject(FNProj, True);
            end;
          end
          else begin
            Modif := not SaveTVProject(FNProj);
          end;
          if WSForms <> nil then
            WSForms.Modified := Modif;
          PutFileNameForm;
          ClearEvent(Event);
        end;
      cmSaveAs:
        begin
          ChkDialogsModif;
          if SaveAsProj(FNProj) then
          begin
            Modif := not SaveTVProject(FNProj, True);
          end;
          if WSForms <> nil then
            WSForms.Modified := Modif;
          PutFileNameForm;
          ClearEvent(Event);
        end;
      cmCompileProj:
        begin
          CompileProj;
          ClearEvent(Event);
        end;
      cmChangeDir:
        begin
          ChangeDir;
          ClearEvent(Event);
        end;
      cmDosShell:
        begin

        end;
      cmAbout:
        begin
          ShowAboutDialog;
          ClearEvent(Event);
        end;
      cmEditProj:
        begin
          EditProj;
          ClearEvent(Event);
        end;
      cmAddMenuBar:
        begin
          EditMenuDesign;
          ClearEvent(Event);
        end;
      cmAddStLine:
        begin
          EditStLineDesign;
          ClearEvent(Event);
        end;
      cmAddGadGets:
        begin
          AddGadGets;
          ClearEvent(Event);
        end;
      cmWSForms:
        begin
          OpenWSForms;
          ClearEvent(Event);
        end;
      cmWSPalette:
        begin
          OpenColorPalette;
          ClearEvent(Event);
        end;
      cmWSStrMaker:
        begin
          OpenStringMaker;
          ClearEvent(Event);
        end;
      cmWSControls:
        begin
          OpenWSControls;
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TVWSApp.Idle;
const
  FileListCmds : TCommands = [cmSave, cmSaveAs, cmEditProj, cmCompileProj];
  EditListCmds : TCommands = [cmUndo, cmRedo, cmCopy, cmCut, cmPaste, cmClear];
  CompListDesk : TCommands = [cmAddMenuBar, cmAddStLine, cmAddGadGets];
  CompListDlgs : TCommands = [cmWSForms, cmWSPalette, cmWSControls, cmWSStrMaker];
  CompEnableds : TCommands = [cmWSControls];
  CompileDisabl: TCommands = [cmCompileProj];
var
  bTemp : Boolean;
begin
  inherited Idle; // Always call the parent.
  if Inicio then
  begin
    Inicio := False;
    PostMessage(Self, evCommand, cmAbout, nil);
  end;
  if Form = nil then
  begin
    DisableCommands(FileListCmds);
    DisableCommands(CompListDesk);
    DisableCommands(CompListDlgs);
  end
  else begin
    EnableCommands(FileListCmds);
    EnableCommands(CompListDesk);
    EnableCommands(CompListDlgs);

    if Form.FileName = '' then
      DisableCommands(CompileDisabl);

    //if message(Self, evBroadCast, cmFormFocused, nil) = nil then
    bTemp := False;
    message(Form, evCommand, cmFormFocused, @bTemp);
    if not bTemp then
    begin
      DisableCommands(CompEnableds);
      if WSCntls <> nil then
      begin
        if WSCntls.IsOpen then
          message(WSCntls, evCommand, cmCancel, nil);
      end;
    end
    else begin
      if WSCntls = nil then
      begin
        OpenWSControls;
      end
      else if not WSCntls.IsOpen then
        OpenWSControls;
    end;
  end;

  DisableCommands(EditListCmds);
end;

procedure TVWSApp.InitMenuBar;
var
  pTVWSFileMenu      : PMenu;
  pTVWSEditMenu      : PMenu;
  pTVWSComponentMenu : PMenu;
  pTVWSBarMenu       : PMenuItem;
  R                  : objects.TRect;
begin
  GetExtent(R);
  R.B.Y := R.A.Y + 1; // Barra superior de 1 línea de alto

  //PMenu
  pTVWSFileMenu := NewMenu(NewItem('~N~ew', '', kbNoKey, cmNew, hcNew,
                           NewItem('~O~pen...', 'F3', kbF3, cmOpen, hcOpen,
                           NewItem('~S~ave', 'F2', kbF2, cmSave, hcSave,
                           NewItem('S~a~ve as...', '', kbNoKey, cmSaveAs, hcSaveAs,
                           NewLine(
                           NewItem('Co~m~pile', '', kbNoKey, cmCompileProj, hcCompileProj,
                           NewLine(
                           NewItem('~C~hange dir...', '', kbNoKey, cmChangeDir, hcChangeDir,
                           NewItem('~D~OS shell', '', kbNoKey, cmDosShell, hcDosShell,
                           NewItem('E~x~it', 'Alt+X', kbAltX, cmQuit, hcExit,
                           nil)))))))))));

  pTVWSEditMenu := NewMenu(NewItem('~U~ndo', 'ALT+Back', kbAltBack, cmUndo, hcUndo,
                           NewItem('~R~edo', 'Shift+Back', kbShiftBack, cmRedo, hcredo,
                           NewLine(
                           NewItem('Cu~t~', 'Shift+Del', kbShiftDel, cmCut, hcCut,
                           NewItem('~C~opy', 'Ctrl+Ins', kbCtrlIns, cmCopy, hcCopy,
                           NewItem('~P~aste', 'Shift+Ins', kbShiftIns, cmPaste, hcPaste,
                           NewItem('C~l~ear', 'Ctrl+Del', kbCtrlDel, cmClear, hcClear,
                           nil))))))));

  pTVWSComponentMenu := NewMenu(
                          NewItem('Edit ~P~roject', 'Cntl+P', kbCtrlP, cmEditProj, hcEditProj,
                          NewLine(
                          NewItem('~M~enu Bar', 'Cntl+M', kbCtrlM, cmAddMenuBar, hcAddMenuBar,
                          NewItem('~S~tatus Line', 'Cntl+S', kbCtrlS, cmAddStLine, hcAddStLine,
                          NewLine(
                          NewItem('~A~dd Gadgets', '', kbNoKey, cmAddGadGets, hcAddGadGets,
                          NewLine(
                          NewItem('T~V~ Forms', 'Cntl+V', kbCtrlV, cmWSForms, hcWSForms,
                          NewLine(
                          NewItem('C~o~lor Palette', 'Cntl+O', kbCtrlO, cmWSPalette, hcWSPalette,
                          NewLine(
                          NewItem('String Ma~k~er', 'Cntl+K', kbCtrlK, cmWSStrMaker, hcWSStrMaker,
                          nil)))))))))))));

  pTVWSBarMenu := NewSubMenu('~P~roject', hcNoContext, pTVWSFileMenu,
                  NewSubMenu('~E~dit', hcNoContext, pTVWSEditMenu,
                  NewSubMenu('~C~omponents', hcNoContext, pTVWSComponentMenu,
                  nil)));

  MenuBar := TMenuBar.Init(R, NewMenu(pTVWSBarMenu));
end;

procedure TVWSApp.InitStatusLine;
begin
  inherited InitStatusLine;
end;

function TVWSApp.Valid(Command: Word): Boolean;
begin
  Result := True;
  if Command = cmQuit then
  begin
    ChkDialogsModif;
    if WSForms <> nil then
    begin
      if not Modif then
        Modif := WSForms.Modified;
    end;
    if not Modif then
      Modif := ModifiedWSForm;
    if (not Modif) and (Form <> nil) and (Form.Modif) then
      Modif := True;

    if (Modif) or (ActualProj^.Changed) then
    begin
      Result := CanClose(FNProj);
    end;
  end;
end;

procedure TVWSApp.InitWindowsClipBoard;
begin
  EnableWindowsClipboard;
end;

{ private }

procedure TVWSApp.ShowAboutDialog;
var
  Dialog: PDialog;
  R: objects.TRect;
  Control: TView;
  sTitle: shortString;
begin
  R.Assign(0, 0, 56, 12);
  Dialog := TDialog.Init(R, 'Turbo Vision Workshop');
  Dialog.Options := Dialog.Options or ofCentered;

  sTitle := #3'Designer for applications developed in Turbo Vision';
  R.Assign(2, 2, Dialog.Size.X - 2, 3);
  Dialog.Insert(TStaticText.Init(R, sTitle));

  R.Assign(2, 4, Dialog.Size.X - 2, 7);
  Dialog.Insert(TStaticText.Init(R, #3'Copyright (c) 2026 - Delphi World'#13+
  #3' '#13+
  #3'Distributed under the MIT License'));

  R.Assign((Dialog.Size.X div 2) - 5, 9, (Dialog.Size.X div 2) + 5, 11);
  Control := TButton.Init(R, 'O~K~', cmOk, bfDefault);
  Dialog.Insert(Control);

  Dialog.SelectNext(False);

  ExecuteDialog(Dialog, nil);
end;

procedure TVWSApp.CompileProj;
var
  D : PWSDlgCompile;
begin
  OpenWSForms;
  Self.Idle;
  D := TWSDlgCompile.Init(FNProj, Self.Form);
  Application.ExecuteDialog(D, ActualProj);
end;

procedure TVWSApp.OpenColorPalette;
begin
  WSPalletDesign := TWSPaletteDsgn.Init;
  if Application.ExecuteDialog(WSPalletDesign, ActualProj) <> cmCancel then
  begin
    Self.Modif := True;
  end;
  WSPalletDesign := nil;
end;

procedure TVWSApp.OpenStringMaker;
var
  Data : TRec_WSStringMaker;
  AForm : PWSStringMaker;
begin
  FillChar(Data, SizeOf(TRec_WSStringMaker), 0);

  Data.RInputLine1 := '';
  Data.RInputLine2 := '0';
  Data.RListBox1.List := ActualProj^.StrList;
  Data.RListBox1.Selection := ActualProj^.StrFoc;
  Data.RInputLine3 := '';
  Data.RParamText1.CountHCId := NativeInt(0);

  AForm := TWSStringMaker.Init;
  if Application.ExecuteDialog(AForm, @Data) <> cmCancel then
  begin
    ActualProj^.StrList := Data.RListBox1.List;
    ActualProj^.StrFoc :=  Data.RListBox1.Selection;
    Self.Modif := True;
  end;
end;

procedure TVWSApp.ChangeDir;
var
  D: PDialog;
begin
  D := TChDirDialog.Init(cdNormal, 101);
  if ExecuteDialog(D, nil) = cmOk then
  begin
  end;
end;

procedure TVWSApp.EditProj;
var
  D : TDlgNewProj;
begin
  D := TDlgNewProj.Init('Edit TV Project');
  if ExecuteDialog(D, ActualProj) = cmCancel then Exit;
  Self.Modif := True;
end;


procedure TVWSApp.CreateForm(const isNew : Boolean = True);
var
  R : TRect;
  D : TDlgNewProj;
begin
  if isNew then
  begin
    D := TDlgNewProj.Init('New TV Project');
    if ExecuteDialog(D, ActualProj) = cmCancel then Exit;
  end;

  R.Assign(0, 0, 72, 20);
  Form := TTVForm.Init(R, 'TV App Form');

  Form.Palette := 2;
  Form.Options := Form.Options or ofCentered;
  InsertWindow(Form);
  Modif := isNew;
  PutFileNameForm;
  ActualProj^.WSPDesktop := Form;
  ActualProj^.LastcmConst:= cmOwner + 1;
  ActualProj^.LastHCConst:= hcOwner + 1;
  ActualProj^.Palette := objects.NewStr(App.CAppColor, False);
end;

procedure TVWSApp.OpenForm;
var
  AuxFNProj : FNameStr;
begin
  if OpenProj(FNProj) then
  begin
    if Form <> nil then
    begin
      AuxFNProj := FNProj;
      ClearData;
      FNProj := AuxFNProj;
    end;
    if LoadTVProject(Self.FNProj) then
    begin
      if ActualProj^.WSPDesktop = nil then
      begin
        if Form = nil then
          CreateForm(False)
        else
          CloseAndCreateForm(False);
      end
      else begin
        {if Form <> nil then
        begin
          Form.Close;
          Form := nil;
        end;}
        Form := ActualProj^.WSPDesktop;
        InsertWindow(Form);
        Self.Modif := False;
      end;

      if Form <> nil then
      begin
        message(Form, evCommand, cmReloadForms, nil);
      end;

    end;
    PutFileNameForm;
  end;
end;

procedure TVWSApp.ClearData;
begin
  ActualProj^.WSPName := '';
  ActualProj^.WSPDesc.Length := 0;
  ActualProj^.WSPDesktop := nil;
  ActualProj^.LastcmConst:= cmOwner + 1;
  ActualProj^.LastHCConst:= hcOwner + 1;

  ActualProj^.Changed := False;
  if ActualProj^.MenuList <> nil then
    ActualProj^.MenuList.Done;

  ActualProj^.MenuList := nil;
  ActualProj^.IdMenuBar := '';
  ActualProj^.MenuFoc := -1;

  ActualProj^.IdStLine := '';
  if ActualProj^.StLIneList <> nil then
    ActualProj^.StLIneList.Done;
  ActualProj^.StLIneList := nil;
  ActualProj^.StLineFoc := -1;

  ActualProj^.GadGetHeap := False;
  ActualProj^.GadGetClock:= False;

  if ActualProj^.ListForms <> nil then
    ActualProj^.ListForms.Done;

  if ActualProj^.StrList <> nil then
    ActualProj^.StrList.Done;

  ActualProj^.ListForms  := nil;
  ActualProj^.IndexForms := 0;
  ActualProj^.FormFoc    := -1;

  ActualProj^.StrList    := nil;
  ActualProj^.StrFoc     := -1;

  if ActualProj^.Palette <> nil then
    objects.DisposeStr(ActualProj^.Palette);
  ActualProj^.Palette := nil;

  if WSForms <> nil then
  begin
    App.Desktop.Delete(WSForms);
    WSForms.Done;
    WSForms := nil;
  end;

  if WSCntls <> nil then
  begin
    App.Desktop.Delete(WSCntls);
    WSCntls.Done;
    WSCntls := nil;
  end;

  Modif  := False;
  FNProj := '';
  if Form <> nil then
    Form.Close;
  Form := nil;
end;

procedure TVWSApp.CloseAndCreateForm(const isNew : Boolean = True);
begin
  ClearData;
  CreateForm(isNew);
end;

function TVWSApp.ChkDialogsModif : Boolean;
begin
  Result := (WSForms <> nil) and (WSForms.Modified);
  if Result then
  begin
    WSForms.GetData(ActualProj^);  //Load the collection of dialogs
    WSForms.SetData(ActualProj^);  //ReStore the collection of dialogs
  end;
end;

procedure TVWSApp.PutFileNameForm;
var
  Dir : PathStr;
  FN  : objects.longNameStr;
  E   : objects.longExtStr;
begin
  if (FNProj <> '') and (Form <> nil) then
  begin
    FSplit(FNProj, Dir, FN, E);
    Form.FileName := FN + E;
  end;
end;

procedure TVWSApp.EditMenuDesign;
var
  D  : PWSDlgCreateMenu;
  PM : PMenu;
begin
  D := TWSDlgCreateMenu.Init('');
  Application.ExecuteDialog(D, ActualProj);

  if ActualProj^.Changed then
  begin
    Modif := True;
    PM    := BuildMenuBar;
    Form.NewMenuBar(PM);
    //ActualProj.MenuBar := PM;
  end;
end;

procedure TVWSApp.EditStLineDesign;
var
  D     : PWSDlgCreateStLine;
  stDef : PStatusDef;
begin
  D := TWSDlgCreateStLine.Init('');
  Application.ExecuteDialog(D, ActualProj);
  if ActualProj^.Changed then
  begin
    Modif := True;
    stDef := BuildStatusLine;
    Form.NewStatusLine(stDef);
  end;
end;

procedure TVWSApp.AddGadGets;
var
  D     : PWSDlgAddGadGets;
begin
  D := TWSDlgAddGadGets.Init('');
  Application.ExecuteDialog(D, ActualProj);
  if ActualProj^.Changed then
  begin
    Modif := True;
    Form.ChangeGadGets(ActualProj^.GadGetHeap, ActualProj^.GadGetClock);
  end;
end;

procedure TVWSApp.OpenWSForms;
begin
  if WSForms = nil then
  begin
    WSForms := TWSForms.Init('');
    App.Desktop.Insert(WSForms);
    WSForms.SetData(ActualProj^);
  end
  else begin
    WSForms.Show;
    WSForms.Select;
  end;
end;

procedure TVWSApp.OpenWSControls;
begin
  if WSCntls = nil then
  begin
    WSCntls := TWSDialogCntls.Init('');
    App.Desktop.Insert(WSCntls);
  end
  else begin
    if not WSCntls.IsOpen then
      WSCntls.Show;
    WSCntls.Select;
  end;
end;

function TVWSApp.OpenClipboardText(Visible: Boolean): PEditWindow;
var
  P: PView;
  R: TRect;
begin
  DeskTop.GetExtent(R);
  P := Application.ValidView(TEditWindow.Init(R, '', wnNoNumber));
  if not Visible then
    P.Hide;
  DeskTop.Insert(P);
  Result := PEditWindow(P);
end;


var
  App: TVWSApp;


begin
  try
    App := TVWSApp.Init;
    try
      App.Run;
    finally
      App.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
