{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit Globals;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, System.SysUtils, Drivers, App, Views, Menus, Dialogs, EQU, DragDrop;

type
  TTextCollection = class;
  TProtectedStream = class;
  TReadTVRStream = class;
  THCStatusLine = class;
  TFileRec = class;
  TFileMover = class;
  TFileList = class;
  TRenameDialog = class;
  TAttrDialog = class;
  TDeviceCollection = class;
  TFileFind = class;
  TCollectionFileFound = class;


  PTextCollection = TTextCollection;
  PProtectedStream = TProtectedStream;
  PReadTVRStream = TReadTVRStream;
  PHCStatusLine = THCStatusLine;
  PFileRec = TFileRec;
  PFileMover = TFileMover;
  PFileList = TFileList;
  PRenameDialog = TRenameDialog;
  PAttrDialog = TAttrDialog;
  PDeviceCollection = TDeviceCollection;
  PFileFind = TFileFind;
  PCollectionFileFound = TCollectionFileFound;


  PConfigRec = ^TConfigRec;      // Z-order
  TConfigRec = packed record
    DisplayFields: Longint;    //TCluster
    DisplayCase  : Longint;    //TRadioButton
    SortDir      : Longint;    //TRadioButton
    SortField    : Longint;    //TRadioButton
    OEMShowHidden: Longint;    //TCluster
    FileMask     : longNameStr; //TInputLine
    Video        : Longint;
  end;

{ Event.InfoPtr points to a TScanInfo record if the when cmScanComplete
  is broadcast }

  PScanInfo = ^TScanInfo;
  TScanInfo = record
    ScanCount: int64;
    ScanBytes: int64;
  end;

  TTextCollection = class(TCollection)
    procedure FreeItem(Item: pointer); override;
  end;

  TProtectedStream = class(TBufStream)
    procedure Error(Code, Info: Integer); override;
  end;

  //stream lectura resource inyectado en EXE FILE
  TReadTVRStream = class(TWinResourceStream)
    procedure Error(Code, Info: Integer); override;
  end;

  { THCStatusLine is a help context sensitive status line }

  THCStatusLine = class(TStatusLine)
    function Hint(AHelpCtx: Word): shortString; override;
  end;

  { record used to identify a file by name only }
  PFileNameRec = ^TFileNameRec;
  TFileNameRec = record
    Dir: DirStr;
    Name: longNameStr;
    Ext: longExtStr;
  end;

  { represents a single file in a file list }
  TFileRec = class(TVObject)
    Tagged   : Boolean;
    LongName : longNameStr;
    ShortName: shortNameStr;
    Ext      : longExtStr;
    Attr     : Integer;
    Size     : int64;
    Time     : Longint;
    LoadName : FNameStr;
    Dir      : PathStr;
    Duplicate: Boolean;
    Index    : Integer;
    constructor Init(const S: System.SysUtils.TSearchRec);  reintroduce; overload;
    constructor Init(const PathFile : FNameStr;
                     const S: System.SysUtils.TSearchRec);  reintroduce; overload;
    destructor Done; override;
    procedure Toggle;
    procedure ReSearchFile(APath : shortString);
  private
    procedure putDataFile(const PathFile : FNameStr;
                          const SSearch: System.SysUtils.TSearchRec);
  end;

  { moving view while files are being dragged }

  TFileMover = class(TMover)
    procedure Draw; override;
    procedure RepaintShadow; override;
  end;

  { sorted collection that sorts according to the ConfigRec settings. }

  TFileList = class(TSortedCollection)
    function Compare(Key1, Key2: Pointer): Integer; override;
    procedure ReOrder;
  end;

  TSortFunc = function(P1, P2: PFileRec): Integer;

  { dialog to handle file renaming }

  TRenameDialog = class(TDialog)
    TheName: PathStr;
    NewName: PathStr;
    constructor Init(const Path: FNameStr; F: PFileRec); reintroduce;
    function Valid(Command: Word): Boolean; override;
  end;

  { dialog to handle changing file attributes }

  TAttrDialog = class(TDialog)
    TheName: PathStr;
    NewAttr: Integer;
    IsOK   : Boolean;
    FFile  : PFileRec;
    constructor Init(const Path: FNameStr; F: PFileRec); reintroduce;
    function Valid(Command: Word): Boolean; override;
  end;

  { TDeviceRec holds a single redirected device (net drives) }
  PDeviceRec = ^TDeviceRec;
  TDeviceRec = record
    LocalName: PString;
    NetworkName: PString;
  end;

  { TDeviceCollection is a collection of TDeviceRecs }

  TDeviceCollection = class(TCollection)
    procedure FreeItem(Item: Pointer); override;
  end;

  { TFileFind is an object that stores the path of a found file }

  TFileFind = class(TVObject)
    PathFile  : FNameStr;
    EllipsisFN: FNameStr;
    Search    : TSearchRec;
    FollowPath: TArray<FNameStr>;
    Tagged    : Boolean;
    constructor Init(APathFileName, AEllipsisFN : FNameStr; ASearch : TSearchRec); reintroduce;
    destructor Done; override;
    procedure OpenPath;
  end;

  { TCollectionFileFound is a collection of TFileFind }

  TCollectionFileFound = class(TCollection)
    destructor Done; override;
    procedure FreeItem(Item: pointer); override;
  end;


function WaitDialog(const Msg: shortString) : PDialog;

var
  RezFile: TResourceFile;
  RezStream:  PStream;
  RezStrings: PStringList;
  FileCopyList : PFileList = nil;
  GlbPathFileName : FNameStr = '';
  GlbNewAttr : Integer = 0;

const
  ConfigRec: TConfigRec = (DisplayFields:$FF; DisplayCase:$00;  SortDir:$00;
                           SortField:$00; OEMShowHidden:$00; FileMask:'*.*';
                           Video:0);

  fpConvertAnsiOEM = 1;
  fpShowSysHide    = 2;

  //ConfigRec: TConfigRec =
  //  (FileMask:'*.*'; ShowHidden:$00; SortField:$00; SortDir:$00;
  //   DisplayCase:$00; DisplayFields:$FF; Video:0);

  ConfirmDelete: Boolean = True;
  Viewer: PathStr = '';

  EXEName = 'TVFM.EXE';
  CFGExt  = '.CFG';
  TagChar = #251;

  UnwantedFiles: Integer = tvfaVolumeID or tvfaDirectory or tvfaSysFile or tvfaHidden;

  //The ConvertFileNameAnsiToOEM flag is used in SearchFFirst and SearchFNext
  //to convert ANSI characters to OEM Code Page 437 characters.
  ConvertFileNameAnsiToOEM : Boolean = False;

procedure RegisterGlobals;


implementation

uses Memory, HistList, MsgBox, FileCopy;

const
  RHCStatusLine : TStreamRec = (
    ObjType : 100;
    VmtLink : 0; //Ofs(TypeOf(THCStatusLine)^);
    Load    : @THCStatusLine.Load;
    Store   : @THCStatusLine.Store;
    Next    : nil
  );

function WaitDialog(const Msg: shortString) : PDialog;
var
  R: TRect;
  D: PDialog;
  Width: Integer;
  XPos: Integer;
begin
  if Length(Msg) > 40 then Width := Length(Msg) + 4
  else Width := 40;
  XPos := (Width div 2) - (Length(Msg) div 2) - 1;

  R.Assign(0, 0, Width, 7);
  D := TDialog.Init(R, RezStrings.Get(sPleaseWait));
  D.Options := D.Options or ofCentered;
  D.Flags := D.Flags and (not wfClose) and (not wfMove);
  R.Assign(XPos, 3, XPos+Length(Msg)+1, 4);
  D.Insert(TStaticText.Init(R, Msg));
  Result := D;
end;

{ TTextCollection }
procedure TTextCollection.FreeItem(Item: pointer);
begin
  objects.DisposeStr(PString(Item));
end;

{ TProtectedStream }

procedure TProtectedStream.Error(Code, Info: Integer);
begin
  Writeln('Error in stream: Code = ', Code, ' Info = ', Info);
  System.Write('Press ENTER TO FINISH...');
  Readln;
  Halt(1);
end;

procedure TReadTVRStream.Error(Code, Info: Integer);
begin
  DoneHistory;
  DoneSysError;
  DoneEvents;
  DoneVideo;
  DoneMemory;

  Writeln('Error in stream: Code = ', Code, ' Info = ', Info);
  System.Write('Press ENTER TO FINISH...');
  Readln;
  Halt(1);
end;


{ THCStatusLine }

function THCStatusLine.Hint(AHelpCtx: Word) : shortString;
begin
  Hint := RezStrings.Get(AHelpCtx);
end;

{ TFileRec }

constructor TFileRec.Init(const S: TSearchRec);
begin
  inherited Init;
  Tagged   := False;
  Duplicate:= False;
  Index    := -1;
  putDataFile('', S);
end;

constructor TFileRec.Init(const PathFile : FNameStr;
                          const S: System.SysUtils.TSearchRec);
begin
  inherited Init;
  Tagged   := False;
  Duplicate:= False;
  Index    := -1;
  putDataFile(PathFile, S);
end;


destructor TFileRec.Done;
begin
  inherited Done;
end;

procedure TFileRec.Toggle;
begin
  Tagged := not Tagged;
end;

procedure TFileRec.ReSearchFile(APath : shortString);
var
  SSearch : TSearchRec;
  sPath : shortString;
begin
  sPath := APath + '\' + longName;
  DosError := SearchFFirst(String(sPath), tvfaAnyFile, SSearch);
  if DosError = 0 then
  begin
    putDataFile('', SSearch);
    SearchFClose(SSearch);
  end;
end;

procedure TFileRec.putDataFile(const PathFile : FNameStr;
                               const SSearch: System.SysUtils.TSearchRec);
var
  T : PathStr;
  sS: shortString;
begin
  Dir := '';
  if PathFile <> '' then
  begin
    FSplit(PathFile, T, longName, Ext);
    Dir := T;
  end
  else
    FSplit(shortString(SSearch.Name), T, longName, Ext);
  { fix up directory names without extensions }
  if (SSearch.Attr and tvfaDirectory <> 0) and (longName = '') then
  begin
    longName := Ext;
    shortName:= Ext;
    Ext := '';
  end;
  Attr := SSearch.Attr;
  Size := SSearch.Size;
  Time := System.SysUtils.DateTimeToFileDate(SSearch.TimeStamp);

  shortName := longName;
  if Length(longName) > 8 then
  begin
    sS := DRIVERS.getFShort(SSearch);
    if sS <> '' then
      shortName := shortString(sS);
  end;
  LoadName := getFWinName(SSearch);
end;


{ Sort functions for TFileList }

function SortByName(P1, P2: PFileRec): Integer;
var
  S1, S2 : longNameStr;
begin
  S1 := strUpper(P1.longName);
  S2 := strUpper(P2.longName);
  if S1 < S2 then
    SortByName := -1
  else if S1 > S2 then
    SortByName := 1
  else
    SortByName := 0;
end;

function SortByExt(P1, P2: PFileRec): Integer;
var
  S1, S2 : longExtStr;
begin
  S1 := strUpper(P1.Ext);
  S2 := strUpper(P2.Ext);
  if S1 < S2 then
    SortByExt := -1
  else if S1 > S2 then
    SortByExt := 1
  else
    SortByExt := 0;
end;

function SortBySize(P1, P2: PFileRec): Integer;
begin
  if P1.Size < P2.Size then
    SortBySize := -1
  else if P1.Size > P2.Size then
    SortBySize := 1
  else
    SortBySize := 0;
end;

function SortByTime(P1, P2: PFileRec): Integer;
begin
  if P1.Time < P2.Time then
    SortByTime := -1
  else if P1.Time > P2.Time then
    SortByTime := 1
  else
    SortByTime := 0;
end;

{ TFileMover }
procedure TFileMover.Draw;
var
  B: TDrawBuffer;
  C: Word;
  F: PFileRec;
begin
  C := GetColor(1);
  { always draw at least the first entry in the collection }
  F := Items.At(0);
  MoveChar(B, #32, C, Size.X);
  MoveStr(B, F.shortName + F.Ext, C);
  WriteLine(0,0,Size.X,1,B);

  if Items.Count > 1 then
  begin
    F := Items.At(Items.Count - 1);          { last item in list }
    MoveChar(B, #32, C, Size.X);
    MoveStr(B, F.shortName + F.Ext, C);
    if Items.Count > 2 then
    begin
      WriteLine(0,2,Size.X,1,B);
      if Items.Count = 3 then
      begin
        F := Items.At(1);
        MoveChar(B, #32, C, Size.X);
        MoveStr(B, F.shortName + F.Ext, C);
      end
      else
      begin
        MoveChar(B, #32, C, Size.X);
        MoveChar(B[4], #250, C, 4);
      end;
      WriteLine(0,1,Size.X,1,B);
    end
    else
      WriteLine(0,1,Size.X,1,B);
  end;
end;

procedure TFileMover.RepaintShadow;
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

{ TFileList }

function TFileList.Compare(Key1, Key2: Pointer): Integer;
const
  Sorts : array[0..3] of TSortFunc =
   (SortByTime, SortByExt, SortByName, SortBySize);
   //(SortByName, SortByExt, SortBySize, SortByTime);
var
  RResult: Integer;
  I: Integer;
begin

  if Key2 = nil then
  begin
    Result := 0;
    Exit;
  end;

  RResult := Sorts[ConfigRec.SortField](Key1, Key2);
  I := 0;
  while (RResult = 0) and (I <= 3) do
  begin
    RResult := Sorts[I](Key1, Key2);
    Inc(I);
  end;

  { if the sort is descending, then reverse the Result variable }
  if (ConfigRec.SortDir <> 0) and (RResult <> 0) then
    RResult := RResult * -1;

  Result := RResult;
end;

procedure TFileList.ReOrder;

  procedure Sort(l, r: Integer);
  var
    i, j: Integer;
    x, p: Pointer;
  begin
    repeat
      i := l; j := r;
      x := KeyOf(FItems[(l + r) div 2]);
      repeat
        while Compare(KeyOf(FItems[i]), x) = -1 do
          Inc(i);

        while Compare(x, KeyOf(FItems[j])) = -1 do
          Dec(j);

        if i <= j then
        begin
  	      if i < j then
	        begin
	          p := FItems[i];
  	        FItems[i] := FItems[j];
	          FItems[j] := p;
  	      end;
	        Inc(i);
          Dec(j);
        end;
      until i > j;
      if l < j then
        Sort(l, j);
      l := i;
    until l >= r;
  end;

begin
  if Count > 1 then
    Sort(0, Count - 1);
end;


{ TRenameDialog }
constructor TRenameDialog.Init(const Path: FNameStr; F: PFileRec);
var
  R: TRect;
  N: FNameStr;
  MaxLen : Integer;
  IL : PInputLine;
begin
  R.Assign(0,0,53,9);
  inherited Init(R, 'Rename File');
  Options := Options or ofCentered;

  MaxLen := SizeOf(longNameStr) + SizeOf(longExtStr) - 2;


  N := F.LoadName;             //original OEM
  TheName := Path + '\' + N;   //original OEM
  if IsENabledConvertANSIFileNameToOEMPage then
  begin
    ConvertOEMPAGEToAnsi(@N[1], Length(N));              //convert to ansi
    ConvertOEMPAGEToAnsi(@TheName[1], Length(TheName));  //convert to ansi
  end;

  R.Assign(2,2,45,3);
  Insert(TLabel.Init(R, '~' + N + '~', nil));

  R.Assign(2,4,7,5);
  Insert(TLabel.Init(R, 'To: ', nil));
  R.Assign(8,4,50,5);
  IL := TInputLine.Init(R, MaxLen);
  Insert(IL);


  R.Assign(13,6,25,8);
  Insert(TButton.Init(R, '~O~K', cmOK, bfNormal));
  R.Move(16,0);
  Insert(TButton.Init(R, '~C~ancel', cmCancel, bfDefault));
  SelectNext(False);
  SetData(F.LoadName);
end;

function TRenameDialog.Valid(Command: Word): Boolean;
var
  L           : Longint;
  TheFile     : File;
  D, D1       : DirStr;
  N, N1       : longNameStr;
  E, E1       : longExtStr;
  PathNewName : FNameStr;
  S1, S2      : FNameStr;
begin
  Valid := True;
  if (Command = cmCancel) or (Command = cmValid) then Exit;
  GetData(NewName);

  //Native ANSI
  FSplit(TheName, D, N, E);
  if D[Length(D)] <> '\' then
    D := D + '\';

  if IsENabledConvertANSIFileNameToOEMPage then
    D := ConvertAnsiToOEMPAGE(D);

  //TV OEM ASCII 437 CODE
  PathNewName := D + NewName;
  FSplit(PathNewName, D1, N1, E1);

  if (E1 = '') and (E <> '') then
  begin
    if IsENabledConvertANSIFileNameToOEMPage then
      E := ConvertAnsiToOEMPAGE(E);
    NewName := NewName + E;
  end;
  PathNewName := D + NewName;

  if IsENabledConvertANSIFileNameToOEMPage then
    ConvertOEMPAGEToAnsi(@PathNewName[1], Length(PathNewName));  //convert to ansi

  S1 := strUpper(TheName);
  S2 := strUpper(PathNewName);
  { check for duplicate name }
  if S1 = S2 then
  begin
    MessageBox(RezStrings.Get(sSameNameErr), nil, mfError+mfOKButton);
    Valid := False;
    Exit;
  end;

  AssignFile(TheFile, String(TheName));
  {$I-}
    Rename(TheFile, String(PathNewName));
  {$I+}
  L := IOResult;
  if L <> 0 then
  begin
    MessageBox(RezStrings.Get(sRenameErr), @L, mfError+mfOKButton);
    Valid := False;
  end;
  GlbPathFileName := NewName;
end;

{ TAttrDialog }
constructor TAttrDialog.Init(const Path: FNameStr; F: PFileRec);
var
  R: TRect;
  P: PView;
  Attr: Integer;
  XFer: Integer;
  sName : shortString;
begin
  R.Assign(0,0,44,12);
  inherited Init(R, 'Change Attributes');
  Options := Options or ofCentered;
  FFile  := F;
  sName  := FFile.LoadName;

  TheName := Path + '\' + sName;
  Attr := GetFAttr(TheName);
  DosError := 0;
  if Attr = tvfaInvalid then
    DosError := 5;

  IsOK := DosError = 0;
  if not IsOK then
  begin
    //Fail;   // Obsolete Fail
    Exit;    //Call the destructor upon returning to the caller
  end;

  if IsENabledConvertANSIFileNameToOEMPage then
    ConvertOEMPAGEToAnsi(@sName[1], Length(sName));              //convert to ansi

  R.Assign(0, 2, Length(sName) , 3);
  P := TStaticText.Init(R, sName);
  P.Options := P.Options or ofCenterX;
  Insert(P);

  R.Assign(0,4,15,8);
  P := TCheckBoxes.Init(R, NewSItem('~A~rchive',
                           NewSItem('~R~ead-Only',
                           NewSItem('~S~ystem',
                           NewSItem('~H~idden',
                           nil)))));
  P.Options := P.Options or ofCenterX;
  Insert(P);

  R.Assign(8,9,20,11);
  Insert(TButton.Init(R, '~O~K', cmOK, bfDefault));
  R.Move(16,0);

  Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));
  SelectNext(False);
  XFer := 0;
  if Attr and tvfaArchive <> 0 then
    XFer := $01;
  if Attr and tvfaReadOnly <> 0 then
    XFer := XFer or $02;
  if Attr and tvfaSysFile <> 0 then
    XFer := XFer or $04;
  if Attr and tvfaHidden <> 0 then
    XFer := XFer or $08;
  SetData(XFer);
end;

function TAttrDialog.Valid(Command: Word): Boolean;
var
  XFer : Integer;
  L: array[0..1] of NativeInt;
begin
  Valid := True;
  if (Command = cmCancel) or (Command = cmValid) then Exit;
  GetData(XFer);
  NewAttr := 0;
  if XFer and $01 <> 0 then
    NewAttr := tvfaArchive;
  if XFer and $02 <> 0 then
    NewAttr := NewAttr or tvfaReadOnly;
  if XFer and $04 <> 0 then
    NewAttr := NewAttr or tvfaSysFile;
  if XFer and $08 <> 0 then
    NewAttr := NewAttr or tvfaHidden;

  DosError := SetFAttr(TheName, NewAttr);
  if DosError <> 0 then
  begin
    L[0] := DosError;
    L[1] := Longint(@TheName);
    MessageBox(RezStrings.Get(sSetAttrErr), @L, mfError+mfOKButton);
    Valid := False;
  end;
  GlbNewAttr := NewAttr;
end;

{ TDeviceCollection }
procedure TDeviceCollection.FreeItem(Item: Pointer);
var
  DeviceRec : PDeviceRec absolute Item;
begin
  objects.DisposeStr(DeviceRec^.NetworkName);
  objects.DisposeStr(DeviceRec^.LocalName);
  Memory.DisposeBuffer(Pointer(DeviceRec));
end;

{ TFileFind }

constructor TFileFind.Init(APathFileName, AEllipsisFN : FNameStr; ASearch : TSearchRec);
begin
  inherited Init;
  PathFile   := APathFileName;
  Search     := ASearch;
  EllipsisFN := AEllipsisFN;
  Tagged     := False;
end;

destructor TFileFind.Done;
begin
  EllipsisFN := '';
  PathFile   := '';
  DRIVERS.ClearSearchRec(Search);
  setLength(FollowPath, 0);
  inherited Done;
end;

procedure TFileFind.OpenPath;
begin
  FollowPath := DRIVERS.getOpenPath(PathFile);
end;

{ TCollectionFileFound }

destructor TCollectionFileFound.Done;
begin
  inherited Done;
end;

procedure TCollectionFileFound.FreeItem(Item: pointer);
var
  P : PFileFind;
begin
  P := PFileFind(Item);
  P.Done;
end;



procedure RegisterGlobals;
begin
  RHCStatusLine.VmtLink := NativeInt(THCStatusLine);
  RegisterType(RHCStatusLine);
end;

end.
