{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit Assoc;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects;

type
  TAssociation = class;

  PAssociation = TAssociation;

  TAssociation = class(TVObject)
    Ext: longExtStr;
    Cmd: PString;
    Prompt: Boolean;
    constructor Init(AExt: longExtStr; const ACmd: shortString; APrompt: Boolean); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Store(var S: TStream); override;
  end;

procedure InitAssociations;
procedure DoneAssociations;

procedure Associate(DefExt: longExtStr);
function GetAssociatedCommand(Ext: longExtStr): PAssociation;
function GetAssociatedPathFile(pathFile: PathStr): PAssociation;
function GetAssociatedPathFileCMD(PathFileName: PathStr): PAssociation;
procedure WriteAssociationList(var S: TStream);
procedure ReadAssociationList(var S: TStream);

procedure RegisterAssociations;

implementation

uses Drivers, Memory, Views, Dialogs, App, MsgBox, Validate, EQU, Globals, Tools;

const
  cmAddAssoc   = 100;
  cmEditAssoc  = cmAddAssoc + 1;
  cmDelAssoc   = cmEditAssoc + 1;
  cmAutoAssoc  = cmDelAssoc + 1;

type
  TAssociateList = class;
  TAssocBox = class;
  TAssocDialog = class;
  TExtValidator = class;
  TNonBlankValidator = class;

  PAssociateList = TAssociateList;
  PAssocBox = TAssocBox;
  PAssocDialog = TAssocDialog;
  PExtValidator = TExtValidator;
  PNonBlankValidator = TNonBlankValidator;

  { transfer record for a list box }
  PListBoxRec = ^TListBoxRec;
  TListBoxRec = packed record
    List     : PCollection;
    Selection: DWord;
  end;

  PAssocRec = ^TAssocRec;
  TAssocRec = packed record
    Extension: longExtStr;
    Command  : shortString;
    Prompt   : DWord;
  end;

  PAutoAssocRec = ^TAutoAssocRec;
  TAutoAssocRec = packed record
    Ext, Cmd : PString;
    Count    : NativeInt;
    Duplicate: NativeInt;
    LB       : TListBoxRec;
    D        : PDialog;
    ListBox  : PCollection;
  end;


  TAssociateList = class(TCollection)
    procedure FillCloneList(P: PCollection);
    procedure UseCloneList(P: PCollection);
  end;


  TAssocBox = class(TListBox)
    function GetText(Item: Integer; MaxLen: Integer): shortString; override;
  end;


  TAssocDialog = class(TDialog)
    DefExt: longExtStr;
    ListBox: PAssocBox;
    constructor Init(ADefExt: longExtStr);
    procedure HandleEvent(var Event: TEvent); override;
  end;

  TExtValidator = class(TValidator)
    function IsValid(const S: shortString): Boolean; override;
    procedure Error; override;
  end;


  TNonBlankValidator = class(TPXPictureValidator)
    procedure Error; override;
  end;

const
  RAssociation : TStreamRec = (
    ObjType : 1001;
    VmtLink : 0; //Ofs(TypeOf(TAssociation)^);
    Load    : @TAssociation.Load;
    Store   : @TAssociation.Store;
    Next    : nil
  );
  RAssociateList : TStreamRec = (
    ObjType : 1002;
    VmtLink : 0; //Ofs(TypeOf(TAssociateList)^);
    Load    : @TAssociateList.Load;
    Store   : @TAssociateList.Store;
    Next    : nil
  );

var
  AssociateList: PAssociateList;

{ TAssociateList }
  procedure doAddCloneItem(Item: PAssociation; DataTest: Pointer);
  var
    P : PCollection;
  begin
    P := PCollection(DataTest^);
    P.Insert(TAssociation.Init(Item.Ext, Item.Cmd^, Item.Prompt));
  end;

  procedure doUseCloneItem(Item: PAssociation; DataTest: Pointer);
  var
    P : PCollection;
  begin
    P := PCollection(DataTest^);
    P.Insert(TAssociation.Init(Item.Ext, Item.Cmd^, Item.Prompt));
  end;

  function doMatchExtension(P: PAssociation; DataTest : Pointer): Boolean;
  var
    Ext: longExtStr;
    sExt : longExtStr;
  begin
    Ext:= longExtStr(DataTest^);
    Ext := DRIVERS.strUpper(Ext);
    sExt:= DRIVERS.strUpper(P.Ext);
    Result := (sExt = Ext) or ((P.Ext = '.') and (Ext = ''));
  end;

  function doMatchCMD(P: PAssociation; DataTest : Pointer): Boolean;
  var
    FCMD : FNameStr;
  begin
    FCMD := FNameStr(DataTest^);
    Result := DRIVERS.iScan(P.Cmd^, Length(P.Cmd^) + 1, FCMD) > 0;
  end;



procedure TAssociateList.FillCloneList(P: PCollection);
begin
  ForEach(@doAddCloneItem, @P);
end;

procedure TAssociateList.UseCloneList(P: PCollection);
begin
  FreeAll;
  P.ForEach(@doUseCloneItem, @Self);
end;


{ TAssociation }
constructor TAssociation.Init(AExt: longExtStr; const ACmd: shortString;
  APrompt: Boolean);
begin
  inherited Init;
  Ext    := AExt;
  Cmd    := NewStr(ACmd);
  Prompt := APrompt;
end;

constructor TAssociation.Load(var S: TStream);
var
  L : Byte;
begin
  inherited Init;
  if not isWin16 then
    S.Read(Ext, SizeOf(longExtStr))
  else begin
    S.Read(L, SizeOf(Byte));
    S.Read(Ext[1], L);
    if L > SizeOf(ExtStr)-1 then
    begin
      L := SizeOf(ExtStr)-1;
      Ext[0] := ansichar(L);
    end;
  end;

  Cmd := S.ReadStr;
  S.Read(Prompt, SizeOf(Boolean));
end;

destructor TAssociation.Done;
begin
  DisposeStr(Cmd);
  inherited Done;
end;

procedure TAssociation.Store(var S: TStream);
var
  L : Byte;
begin
  if not isWin16 then
    S.Write(Ext, SizeOf(longExtStr))
  else begin
    L := Length(Ext);
    if L > SizeOf(ExtStr)-1 then
    begin
      L := SizeOf(ExtStr)-1;
      S.Write(L, SizeOf(Byte));
      S.Write(Ext[1], L);
    end
    else
      S.Write(Ext, SizeOf(ExtStr));
  end;
  S.WriteStr(Cmd);
  S.Write(Prompt, SizeOf(Prompt));
end;

{ TAssocBox }
function TAssocBox.GetText(Item: Integer; MaxLen: Integer): shortString;
var
  T: PAssociation;
  Params: array[0..1] of NativeInt;
  S: shortString;
begin
  T := List.At(Item);
  Params[0] := NativeInt(@T.Ext);
  Params[1] := NativeInt(T.Cmd);
  FormatStr(S, '%-13s %s', Params);
  if Length(S) > MaxLen then
  begin
    S[0] := ansiChar(MaxLen);
    { Fill the last three characters with an ellipses }
    FillChar(S[MaxLen - 4], 3, '.');
  end;
  Result := S;
end;

function CreateEditDialog: PDialog;
var
  R: TRect;
  D: PDialog;
  P: PView;
begin
  R.Assign(0,0,60,9);
  D := TDialog.Init(R, 'Edit Association');
  with D do
  begin
    Options := Options or ofCentered;
    R.Assign(17,2,58,3);
    P := TInputLine.Init(R, SizeOf(longExtStr) - 1);
    Insert(P);
    PInputLine(P).SetValidator(TExtValidator.Init);
    P.Options := P.Options or ofValidate;

    R.Assign(2,2,17,3);
    Insert(TLabel.Init(R, '~E~xtension', P));

    R.Assign(17,3,58,4);
    P := TInputLine.Init(R, SizeOf(shortString) - 1);
    PInputLine(P).SetValidator(TNonBlankValidator.Init('@*[@]',False));
    P.Options := P.Options or ofValidate;
    Insert(P);

    R.Assign(2,3,17,4);
    Insert(TLabel.Init(R, 'Co~m~mmand', P));

    R.Assign(17,4,58,5);
    Insert(TCheckBoxes.Init(R, NewSItem('~P~rompt for parameters', nil)));

    R.Assign(2,6,12,8);
    Insert(TButton.Init(R, '~O~K', cmOK, bfDefault));
    R.Move(12,0);
    Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));

    SelectNext(False);
  end;
  Result := D;
end;

function AddAssociation(var ListBoxRec: TListBoxRec; DefExt: longExtStr): Word;
var
  D: PDialog;
  XFer: TAssocRec;
begin
  XFer.Extension := DefExt;
  XFer.Command := '';
  D := CreateEditDialog;
  Result := Application.ExecuteDialog(D, @XFer);
  if Result = cmOK then
  begin
    with XFer do
    begin
      UpperCase(Extension);
      ListBoxRec.List.Insert(TAssociation.Init(Extension, Command, Prompt > 0));
    end;
  end;
end;

function EditAssociation(var ListBoxRec: TListBoxRec): Word;
var
  D: PDialog;
  XFer: TAssocRec;
  Assoc: PAssociation;
begin
  Result := cmCancel;
  if ListBoxRec.List.Count = 0 then
    Exit;

  Assoc := ListBoxRec.List.At(ListBoxRec.Selection);
  XFer.Extension := Assoc.Ext;
  XFer.Command := Assoc.Cmd^;
  if Assoc.Prompt then
    XFer.Prompt := 1
  else
    XFer.Prompt := 0;

  D := CreateEditDialog;
  Result := Application.ExecuteDialog(D, @XFer);
  if Result = cmOK then
  begin
    UpperCase(XFer.Extension);
    Assoc.Ext := XFer.Extension;
    DisposeStr(Assoc.Cmd);
    Assoc.Cmd := NewStr(XFer.Command);
    Assoc.Prompt := XFer.Prompt > 0;
  end;
end;

function DeleteAssociation(var ListBoxRec: TListBoxRec): Word;
var
  Assoc: PAssociation;
  P: PString;
begin
  Result := cmCancel;
  if ListBoxRec.List.Count = 0 then
    Exit;
  Assoc := ListBoxRec.List.At(ListBoxRec.Selection);
  P := @Assoc.Ext;

  Result := MessageBox(RezStrings.Get(sAssocDelAssoc), @P,
                       mfConfirmation + mfOKButton + mfCancelButton);
  if Result = cmOK then
    ListBoxRec.List.AtFree(ListBoxRec.Selection);
end;

  function showDlgAutoAddAssoc(const DataParam : Pointer) : PDialog;
  var
    R            : TRect;
    ControlParam : PParamText;
  begin
    R.Assign(0,0,40,7);
    Result := TDialog.Init(R, 'Searching for Assoc.');
    Result.Options := Result.Options or ofCentered;

    R.Assign(2, 2, 38, 5);
    ControlParam := TParamText.Init(R, 'Extension: %s'#13+
                                       'Command  : %s'#13+
                                       #5'Count: %d / Dup.: %d', 4);
    Result.Insert(ControlParam);

    Result.SetData(DataParam^);

    App.Desktop.Insert(Result);
    App.Application.Redraw;
  end;

  procedure doAddAutAssoc(Ext, CmdLine : String; DataTest : Pointer);
  var
    AAR     : PAutoAssocRec;
    Item    : PAssociation;
    Dir, FN : FNameStr;
    sExt    : longExtStr;

    function AssocIsNew : Boolean;
    var
      I : Integer;
      P : PAssociation;
      s1Up, s2Up : longExtStr;
    begin
      Result := False;
      for I:=0 to AAR^.ListBox.Count-1 do
      begin
        P := AAR^.ListBox.At(I);
        s1Up := DRIVERS.strUpper(P.Ext);
        s2UP := DRIVERS.strUpper(sExt);
        Result := s1UP = s2UP;
        if Result then
          Break;
      end;
    end;

    function ChkDuplicated : Boolean;
    var
      I : Integer;
      P : PAssociation;
      s1Up, s2Up : longExtStr;
    begin
      Result := False;
      for I:=0 to AAR^.LB.List.Count-1 do
      begin
        P := AAR^.LB.List.At(I);
        s1Up := DRIVERS.strUpper(P.Ext);
        s2UP := DRIVERS.strUpper(sExt);
        Result := s1UP = s2UP;
        if Result then
          Break;
      end;
    end;

  begin
    AAR := PAutoAssocRec(DataTest);
    sExt:= shortString(Ext);
    if Length(sExt) < 1 then Exit;
    if sExt[1] <> '.' then Exit;

    if not AssocIsNew then
    begin
      if not ChkDuplicated then
      begin
        AAR^.Ext^ := sExt;

        DRIVERS.FSplit(shortString(CmdLine), Dir, FN, sExt);
        AAR^.Cmd^ := FN + sExt;
        Item:= TAssociation.Init(shortString(Ext), shortString(CmdLine), False);
        AAR^.LB.List.Insert(Item);

        Inc(AAR^.Count);
      end
      else
        Inc(AAR^.Duplicate);
    end
    else
      Inc(AAR^.Duplicate);
    if AAR^.D <> nil then
      App.Application.Redraw;
  end;


function AddAutoAssociation(var ListBoxRec: TListBoxRec): Word;
var
  AAR : PAutoAssocRec;
  P   : PAssociation;
begin
  Result := MessageBox(RezStrings.Get(sAssocAutoAdd), nil,
                       mfConfirmation + mfOKButton + mfCancelButton);
  if Result = cmOK then
  begin
    App.Application.Redraw;

    Memory.NewBuffer(Pointer(AAR), SizeOf(TAutoAssocRec));
    AAR^.LB.List      := TCollection.Init(10, 5);
    AAR^.LB.Selection := 0;
    AAR^.ListBox      := ListBoxRec.List;

    AAR^.Ext := objects.NewStr(SizeOf(objects.longExtStr)-1);
    AAR^.Cmd := objects.NewStr(SizeOf(objects.longNameStr)-1);


    AAR^.D := showDlgAutoAddAssoc(AAR);
    DRIVERS.GetWindowsAssocc(@doAddAutAssoc, AAR);

    while AAR^.LB.List.Count > 0 do
    begin
      P := AAR^.LB.List.At(0);
      AAR^.ListBox.Insert(P);
      AAR^.LB.List.AtDelete(0);
    end;

    objects.DisposeStr(AAR^.Ext);
    objects.DisposeStr(AAR^.Cmd);

    AAR^.LB.List.Done;
    AAR^.D.Done;
    Memory.DisposeBuffer(Pointer(AAR));
  end;
end;

{ TAssocDialog }
constructor TAssocDialog.Init(ADefExt: longExtStr);
var
  R: TRect;
  SB: PScrollBar;
begin
  R.Assign(0,0,65,15);
  inherited Init(R, 'File Associations');
  DefExt := ADefExt;
  Options := Options or ofCentered;

  R.Assign(62,3,63,11);
  SB := TScrollBar.Init(R);
  Insert(SB);

  R.Assign(2,3,62,11);
  ListBox := TAssocBox.Init(R, 1, SB);
  Insert(ListBox);

  R.Assign(2,2,32,3);
  Insert(TStaticText.Init(R, 'Extension      Command line'));

  //R.Assign(2,12,12,14);
  R.Assign(1,12,11,14);
  Insert(TButton.Init(R, '~A~dd', cmAddAssoc, bfNormal));

  //R.Move(11, 0);
  R.Move(10, 0);
  Insert(TButton.Init(R, '~E~dit', cmEditAssoc, bfNormal));

  //R.Move(11, 0);
  R.Move(10, 0);
  Insert(TButton.Init(R, '~D~elete', cmDelAssoc, bfNormal));

  R.Move(10, 0);
  Insert(TButton.Init(R, 'A~u~to', cmAutoAssoc, bfNormal));

  //R.Move(16, 0);
  R.Move(12, 0);
  Insert(TButton.Init(R, '~O~K', cmOK, bfDefault));

  //R.Move(11, 0);
  R.Move(10, 0);
  Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));
  SelectNext(False);
end;

procedure TAssocDialog.HandleEvent(var Event: TEvent);
var
  ListBoxRec: TListBoxRec;
begin
  if ListBox.List.Count = 0 then
    DisableCommands([cmEditAssoc,cmDelAssoc])
  else
    EnableCommands([cmEditAssoc,cmDelAssoc]);

  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    FillChar(ListBoxRec, SizeOf(TListBoxRec), 0);
    ListBoxRec.List := ListBox.List;
    ListBoxRec.Selection := ListBox.Focused;
    case Event.Command of
      cmAddAssoc:
        if AddAssociation(ListBoxRec, DefExt) <> cmOK then Exit;
      cmEditAssoc:
        if EditAssociation(ListBoxRec) <> cmOK then Exit;
      cmDelAssoc:
        if DeleteAssociation(ListBoxRec) <> cmOK then Exit;
      cmAutoAssoc:
        if AddAutoAssociation(ListBoxRec) <> cmOK then Exit;
    end;
    ListBox.SetRange(ListBox.List.Count);
    ListBox.DrawView;
    ClearEvent(Event);
  end;
end;

{ TExtValidator }
function TExtValidator.IsValid(const S: shortString): Boolean;
begin
  Result := (Length(S) > 0) and (S[1] = '.');
end;

procedure TExtValidator.Error;
begin
  MessageBox(RezStrings.Get(sAssocValid), nil, mfInformation + mfOKButton);
end;

{ TNonBlankValidator }
procedure TNonBlankValidator.Error;
begin
  MessageBox(RezStrings.Get(sAssocValid), nil, mfInformation + mfOKButton);
end;


procedure InitAssociations;
begin
  AssociateList := TAssociateList.Init(10, 5);
end;

procedure DoneAssociations;
begin
  if AssociateList <> nil then
    AssociateList.Done;
end;

procedure Associate(DefExt: longExtStr);
var
  D: PDialog;
  XFer: TListBoxRec;
begin
  if AssociateList = nil then Exit;

  XFer.List := TAssociateList.Init(20,5);
  AssociateList.FillCloneList(XFer.List);
  XFer.Selection := 0;

  D := TAssocDialog.Init(DefExt);
  if Application.ExecuteDialog(D, @XFer) = cmOK then
    AssociateList.UseCloneList(XFer.List);
  XFer.List.Done;
end;

function GetAssociatedCommand(Ext: longExtStr): PAssociation;
var
  Association: PAssociation;
begin
  Result := nil;
  if AssociateList = nil then Exit;
  Association := AssociateList.FirstThat(@doMatchExtension, @Ext);
  Result := Association;
end;

function GetAssociatedPathFile(pathFile: PathStr): PAssociation;
var
  Dir: PathStr;
  FN : FNameStr;
  Ext: longExtStr;
begin
  Result := nil;
  DRIVERS.FSplit(pathFile, Dir, FN, Ext);
  if Ext <> '' then
    Result := GetAssociatedCommand(Ext);
end;

function GetAssociatedPathFileCMD(PathFileName: PathStr): PAssociation;
var
  Association: PAssociation;
begin
  Result := nil;
  if AssociateList = nil then Exit;
  Association := AssociateList.FirstThat(@doMatchCMD, @PathFileName);
  Result := Association;
end;

procedure WriteAssociationList(var S: TStream);
begin
  if AssociateList = nil then Exit;
  S.Put(AssociateList);
end;

procedure ReadAssociationList(var S: TStream);
begin
  if AssociateList <> nil then
    AssociateList.Done;
  AssociateList := PAssociateList(S.Get);
  if AssociateList = nil then
    InitAssociations;
end;

procedure RegisterAssociations;
begin
  RAssociation.VmtLink := NativeInt(TAssociation);
  RAssociateList.VmtLink := NativeInt(TAssociateList);

  RegisterType(RAssociation);
  RegisterType(RAssociateList);
end;

initialization
  AssociateList := nil;


end.
