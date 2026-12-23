{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit Tools;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Drivers, Objects, Views, Dialogs, Memory, App, MsgBox,
  Globals, FileCopy, Gauges;

type
  TStatusBox = class;
  TWaitBox = class;
  TCopier = class;
  TOkListBox = class;

  PStatusBox = TStatusBox;
  PWaitBox = TWaitBox;
  PCopier = TCopier;
  POkListBox = TOkListBox;

  String2 = String[2];
  String4 = String[4];
  TConfigHeader = String[24];

  TStatusRec = packed record
    Count : NativeInt;
    Msg   : PString;
  end;


  { Used to display status messages }

  TStatusBox = class(TDialog)
    procedure HandleEvent(var Event: TEvent); override;
  end;

  { Used to denote a mandatory wait }
  TWaitBox = class(TStatusBox)
    procedure HandleEvent(var Event: TEvent); override;
  end;

  { buffered file copy object }

  TCopier = class(TFileCopy)
    procedure ReadMsg(const FName: FNameStr; Progress: int64); override;
    procedure WriteMsg(const FName: FNameStr; Progress: int64); override;
    function IOError(const FName: FNameStr; ECode:Integer) : erAction; override;
  end;

  { generate a cmOK if double clicked }

  TOkListBox = class(TListBox)
    procedure SelectItem(Item: Integer); override;
  end;

{ ShowStatusBox displays a status dialog, using StatusMsg as the shortString }
{ to display. The status box responds to the cmStatusUpdate command by  }
{ redrawing the text.                                                   }
procedure ShowStatusBox;

{ KillStatusBox removes the status box from the screen }
procedure KillStatusBox;

{ ShowWaitBox displays a dialog box to wait while a potentially lengthy }
{ process is being executed }
procedure ShowWaitBox;

{ KillWaitBox removes the wait box from the screen }
procedure KillWaitBox;

{ Return True if the passed list contains any tagged files }
function HasTaggedFiles(P: PFileList) : Boolean;

{ Return the path and filename (no extension) of the exe }
function GetExeBaseName: shortString;

{ Convert strings to upper and lower case }
procedure UpperCase(var s: shortString);
procedure LowerCase(var s: shortString);

{ Return a right justified number (in an 8 character field) }
function RJustNum(L: NativeInt): shortString;

{ Pad right end of shortString to Len bytes }
function Pad(s: shortString; Len: Byte): shortString;

{ Return a fully trimmed copy of Original }
function FullTrim(const Original: shortString): shortString;

{ Return shortString value of W, optionally with leading zero if Pad=True }
function TwoDigit(W: DWord; Pad: Boolean): String2;

{ Return 4 digit shortString representation of W }
function FourDigit(W: DWord): String4;

{ Return a shortString version of the Date/Time longint. Opts=$01 adds the }
{ date portion. Opts=$02 adds time, Opts=$03 adds both                }
function FormatDateTime(DT: Longint; Opts: Word): shortString;

{ Return the 4 character shortString representation of the attribute word }
function FormatAttr(Attr: Integer): String4;

{ Return True if file is a .BAT, .COM, or .EXE }
function IsExecutable(const FileName: FNameStr): Boolean;

{ Execute the passed file, asks for parameters }
procedure ExecuteFile(FileName: FNameStr);

{ View passed file as Hex, Text, or with Custom Viewer }
procedure ViewAsHex(const FileName: FNameStr);
procedure ViewAsText(const FileName: FNameStr);
procedure ViewCustom(const FileName: FNameStr);

{ Return a selected drive letter from listbox of valid drives }
function SelectDrive: ansiChar;

{ Invalidate the passed directory by issuing a cmInvalidDir broadcast }
procedure InvalidateDir(Path: FNameStr);

{ Copy either tagged or current file to a destination path }
procedure HandleFileCopyToPaste(const Path: FNameStr; P: PFileList; Current: Integer);
procedure HandleFileCopyWinClpb;
procedure HandleFilePaste(const DestPath: FNameStr);
function CanPasteFile(const DestPath : PathStr) : Boolean;



{ Delete file if user confirms the deletion, return error code }
function SafeDelete(FileName: FNameStr): Integer;

{ Handle deleting one or multiple files from a file list }
procedure HandleFileDelete(const Path: FNameStr; List: PFileList;
                           Current: Integer); overload;
procedure HandleFileDelete(const ViewCaller : PView; List: PFileList); overload;

{ Present the Rename file dialog }
procedure RenameFile(const Path: FNameStr; F: PFileRec);

{ Present the Change Attribute dialog }
procedure ChangeAttr(const Path: FNameStr; F:PFileRec);

{ Allow user to specify what viewer program to use }
procedure InstallViewer;

{ Allow user to specify the display options }
procedure SetDisplayPrefs;

{ Save and load the configuration file }
procedure SaveConfig;
procedure ReadConfig;

{ Execute the passed shortString literally }
procedure RunDosCommand(Command: shortString);

{ Return a TFileNameRec built from the passed filespec. This structure }
{ allows for easier comparisons by other procedures                    }
function NewFileNameRec(const Path: FNameStr): PFileNameRec;

{ Perform a drag & drop copy }
procedure DragDropCopy(Mover: PFileMover; Dest: PathStr);

{ return true if this name matches the wildcard }
function WildCardMatch(const Name, Card: FNameStr): Boolean;

{ return String from resource string list }
function GetRezString(const Key : Word) : shortString;


const
  StatusBox     : PStatusBox = nil;
  StatusWait    : PWaitBox = nil;
  OverWriteFiles: Boolean = False;
  StatusMsg     : shortString = '';
  CStatusRec    : TStatusRec =(Count:0; Msg:@StatusMsg);


implementation

uses System.SysUtils, System.AnsiStrings, OSshell, winclpb,
     ViewHex, ViewText, Equ, Assoc, FileFind;

type
  PCopyTagged = ^TCopyTagged;
  TCopyTagged = record
    C : PCopier;
    Path, Dest : FNameStr;
  end;

  PDragDropCopy = ^TDragDropCopy;
  TDragDropCopy = record
    C : PCopier;
    Mover: PFileMover;
    Dest : FNameStr;
  end;

  PDeleteTag = ^TDeleteTag;
  TDeleteTag = record
    Path : PString;
    View : PView;
  end;


const
  ConfigHeader    : TConfigHeader = 'TVFM Configuration File'#26;
  DoNotAskAgain   : Boolean = False;

var
  LastDOSCMD : shortString;


{ General utility procedures }

procedure ShowStatusBox;
var
  R: TRect;
  P: PView;
begin
  if StatusBox <> nil then exit;
  R.Assign(0,0,40,5);
  StatusBox := TStatusBox.Init(R, 'Status');
  with StatusBox do
  begin
    Options := Options or ofCentered;
    Options := Options and (not ofBuffered);
    Flags := Flags and (not wfClose) and (not wfMove);
    R.Assign(2,2,38,3);
    P := TParamText.Init(R, #3'%d - %s', 2); //^C == #3 center text
    Insert(P);
  end;
  StatusBox.SetData(CStatusRec);
  Desktop.Insert(StatusBox);
end;

procedure ShowCopyStatusBox(MaxSize: int64);
var
  R: TRect;
  P: PView;
begin
  if StatusBox <> nil then exit;
  R.Assign(0,0,40,7);
  StatusBox := TStatusBox.Init(R, 'Status');
  with StatusBox do
  begin
    Options := Options or ofCentered;
    Options := Options and (not ofBuffered);
    Flags := Flags and (not wfClose) and (not wfMove);
    R.Assign(2,2,38,3);
    P := TParamText.Init(R, #3'%d - %s', 2);  //^C == #3 center text
    Insert(P);
    R.Assign(5,4,34,5);
    Insert(TBarGauge.Init(R, MaxSize));
    R.Assign(2,4,4,5);
    Insert(TStaticText.Init(R, '0%'));
    R.Assign(35,4,39,5);
    Insert(TStaticText.Init(R, '100%'));
  end;
  //L[0] := NativeInt(CStatusRec.Count);
  //L[1] := NativeInt(CStatusRec.Msg);
  //StatusBox.SetData(L);

  StatusBox.SetData(CStatusRec);

  Desktop.Insert(StatusBox);
end;

procedure KillStatusBox;
begin
  if StatusBox <> nil then
  begin
    StatusBox.Done;
    StatusBox := nil;
  end;
end;

procedure ShowWaitBox;
var
  R : TRect;
  P : PStaticText;
begin
  if StatusWait <> nil then exit;
  R.Assign(0,0,40,6);
  StatusWait := TWaitBox.Init(R, 'Wait');
  with StatusWait do
  begin
    Options := Options or ofCentered;
    Options := Options and (not ofBuffered);
    Flags := Flags and (not wfClose) and (not wfMove);
    R.Assign(2,2,38,4);
    P := TStaticText.Init(R, RezStrings.Get(sStatusWait));
    Insert(P);
  end;
  Desktop.Insert(StatusWait);
  Message(StatusWait, evBroadcast, cmStatusUpdate, nil);
end;

procedure KillWaitBox;
begin
  if StatusWait <> nil then
  begin
    StatusWait.Done;
    StatusWait := nil;
  end;
end;

{ Return TRUE if the passed list has tagged files in it }
function HasTaggedFiles(P: Globals.PFileList) : Boolean;
var
  I  : Integer;
begin
  CStatusRec.Count := 0;
  for I:=0 to P.Count-1 do
  begin
    if Globals.PFileRec(P.At(i)).Tagged then
      Inc(CStatusRec.Count);
  end;
  Result := CStatusRec.Count > 0;
end;

function GetExeBaseName : shortString;
var
  ExeFileName: FNameStr;
  D          : DirStr;
  N          : longNameStr;
  E          : ExtStr;
begin
  ExeFileName := GetAppFileName;
  ExeFileName := FExpand(ExeFileName);
  FSplit(ExeFileName, D, N, E);
  Result := D + '\' + N;
end;

procedure UpperCase(var s : shortstring);
var
  i : Integer;
begin
  for i := 1 to Length(s) do
    s[i] := Upcase(ansichar(s[i]));
end;

procedure LowerCase(var s : shortstring);
var
  i : Integer;
begin
  for i := 1 to Length(s) do
    if s[i] in ['A'..'Z'] then
      Inc(s[i], 32);
end;

function RJustNum(L: NativeInt): shortString;
var
  s: shortString;
begin
  FormatStr(s, '%8d', L);
  Result := s;
end;

function Pad(s: shortString; Len: Byte): shortString;
begin
  if Length(s) < Len then
    FillChar(s[Succ(Length(s))], Len-Length(s), ' ');
  s[0] := ansiChar(Len);
  Result := s;
end;

function FullTrim(const Original: shortString): shortString;
var
  S: shortString;
begin
  S := Original;
  while (S[0] > #0) and (S[Length(S)] = #32) do
    Dec(S[0]);  { trim left }
  while (S[0] > #0) and (S[1] = #32) do
  begin
    Move(S[2], S[1], Pred(Length(S)));
    Dec(S[0]);
  end;
  Result := S;
end;

function TwoDigit(W: DWord; Pad: Boolean) : String2;
var
  s: String2;
begin
  Str(W:2, s);
  if Pad and (s[1] = ' ') then
    s[1] := '0';
  Result := s;
end;

function FourDigit(W: DWord) : String4;
var
  s: String4;
begin
  Str(W:4, s);
  Result := s;
end;

function FormatDateTime(DT: Longint; Opts: Word): shortString;
var
  s1, S2: shortString;
  t: TDateTime;
  H, M, Sec, S1000 : Word;
  D, MM, Y : Word;
  L : array[0..2] of NativeInt;
begin
  if DT < 0 then
    DT := 0;
  try
    t := System.SysUtils.FileDateToDateTime(DT);
    System.SysUtils.DecodeTime(t, H, M, Sec, S1000);
    System.SysUtils.DecodeDate(t, Y, MM, D);
  except
    on E:Exception do
    begin
      D := 1; MM := 1; Y := 1980;
      H := 0; M := 0; Sec := 59;
    end;
  end;

  s1 := '';
  s2 := '';
  if (Opts and 1) <> 0 then  { add the date }
  begin
    L[0] := MM; L[1] := D; L[2] := Y;
    FormatStr(s1, '%02d-%02d-%04d', L);
  end;
  if (Opts and 2) <> 0 then  { add the time }
  begin
    L[0] := H; L[1] := M; L[2] := Sec;
    FormatStr(s2, '%02d:%02d:%02d', L);
    if s1 <> '' then
      s2 := ' ' + s2
  end;
  Result := s1 + s2;
end;


function FormatAttr(Attr: Integer): String4;
var
  s: String4;
begin
  s := 'úúúú';
  if Attr and tvfaArchive = tvfaArchive then
    s[1] := 'A';
  if Attr and tvfaReadOnly = tvfaReadOnly then
    s[2] := 'R';
  if Attr and tvfaSysFile = tvfaSysFile then
    s[3] := 'S';
  if Attr and tvfaHidden = tvfaHidden then
    s[4] := 'H';
  Result := s;
end;

function IsExecutable(const FileName: FNameStr): Boolean;
var
  D: DirStr;
  N: longNameStr;
  E: ExtStr;
begin
  FSplit(FExpand(FileName), D, N, E);
  E := DRIVERS.strUpper(E);
  Result := (E = '.EXE') or (E = '.COM') or (E = '.BAT');
end;

procedure ExecuteFile(FileName: FNameStr);
var
  D           : PDialog;
  R           : TRect;
  P           : PView;
  Dir         : DirStr;
  Name        : FNameStr;
  E           : longExtStr;
  Params      : FParams;
  Command     : FNameStr;
  L           : array[0..2] of NativeInt;
  ParamPos    : Integer;
  Assoc       : PAssociation;
  AMsg        : shortString;
  ChkDlgAssoc : Boolean;
  DirCmd      : PathStr;
  NameCmd     : FNameStr;
  ExtCmd      : longExtStr;
  ExePos      : Integer;
begin
  FSplit(FExpand(FileName), Dir, Name, E);
  Name  := Name + E;

  Assoc  := nil;
  Command := '';
  Params  := '';
  { Does an association exist for this file? }
  if not IsExecutable(FileName) then
  begin
    Assoc := GetAssociatedCommand(E);
    if Assoc <> nil then
      Command := Assoc.Cmd^;

    if Command = '' then
    begin
      L[0] := NativeInt(@FileName);
      MessageBox(RezStrings.Get(sNoAssociation), @L, mfError + mfOKButton);
      Exit;
    end
    else begin
      DRIVERS.FSplit(Command, DirCmd, NameCmd, ExtCmd);
      NameCmd := NameCmd + ExtCmd;
      ExePos := Pos(NameCmd, Command);
      ParamPos := Pos(shortSpace, Command);
      if (ParamPos > 0) and (ExePos < ParamPos) then
      begin
        Params := Copy(Command, ParamPos + 1, $FF);
        Delete(Command, ParamPos, $FF);

        //Si la ruta o nombre del archivo tiene espacios en blando
        //el parámetro de be envolverse en comillas para que sea reconocido
        //como una sola unidad
        if Pos(shortSpace, FileName) > 0 then
          FileName := #34 + FileName + #34;

        Params := Params + ' ' + FileName;
      end
      else begin
        if Pos(shortSpace, FileName) > 0 then
          FileName := #34 + FileName + #34;
        Params := FileName;
      end;
    end;
  end
  else begin
    Command := FileName;
    Params := '';
  end;

  ChkDlgAssoc := (Assoc <> nil) and (not Assoc.Prompt);

  if not ChkDlgAssoc then
  begin
    R.Assign(0,0,50,8);
    D:= TDialog.Init(R, 'Execute Program');
    with D do
    begin
      Options := Options or ofCentered;
      R.Assign(2,2,15,3);
      Insert(TStaticText.Init(R, ' Executing:'));

      R.Assign(15,2,48,3);
      Insert(TStaticText.Init(R, Command));

      R.Assign(15,3,48,4);
      P := TInputLine.Init(R, 127);
      Insert(P);
      R.Assign(2,3,15,4);
      Insert(TLabel.Init(R, '~P~arameters', P));

      R.Assign(12,5,24,7);
      Insert(TButton.Init(R, '~O~K', cmOK, bfDefault));
      R.Move(14,0);
      Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));
      SelectNext(False);
    end;
    ChkDlgAssoc := Application.ExecuteDialog(D, @Params) = cmOK;
  end;


  if (ChkDlgAssoc) then
  begin
    if E = '.BAT' then
    begin
      Command := GetEnv('COMSPEC');
      Params := '/c ' + FileName + Params;
    end;

    if not Exec(Command, Params, AMsg) then
    begin
      L[0] := NativeInt(DosError);
      L[1] := NativeInt(@AMsg);
      L[2] := NativeInt(@Command);
      MessageBox(RezStrings.Get(sExecErr), @L, mfError + mfOKButton);
    end
    else begin
      //L[0] := DosError;
      //if L[0] <> 0 then
        //MessageBox(RezStrings.Get(sExecRetCode), @L,
          //mfInformation + mfOKButton);
    end;
    DosError := 0;
  end;
end;

{ view file procedures }
procedure ViewAsHex(const FileName: FNameStr);
var
  H: PHexWindow;
  R: TRect;
begin
  //R.Assign(0,0,72,15);
  R.Assign(0,0,78,15);
  H := THexWindow.Init(R, FileName);
  H.Options := H.Options or ofCentered;
  Desktop.Insert(H);
  if not H.IsValidFile then
    H.Done;
end;

procedure ViewAsText(const FileName: FNameStr);
var
  T: PTextWindow;
  R: TRect;
begin
  R.Assign(0,0,72,15);
  T := TTextWindow.Init(R, FileName);
  T.Options := T.Options or ofCentered;
  Desktop.Insert(T);
  if not T.IsValidFile then
    T.Done;
end;

procedure ViewCustom(const FileName: FNameStr);
var
  Params  : FNameStr;
  Command : FNameStr;
  ViewFile: FNameStr;
  D: DirStr;
  N: longNameStr;
  E: longExtStr;
  L : array[0..1] of NativeInt;
  AMsg: shortString;
begin
  { create the program name }

  if FullTrim(Viewer) = '' then
  begin
    MessageBox(RezStrings.Get(sNoViewerErr), nil, mfError + mfOKButton);
    Exit;
  end;

  FSplit(Viewer, D, N, E);
  ViewFile := FileName;
  if E = '.BAT' then
  begin
    Command := GetEnv('COMSPEC');
    Params := '/c ' + Viewer + ' ' + ViewFile;
  end
  else
  begin
    Command := Viewer;
    //si hay espacios en la ruta del archivo envolver en comillas
    if Pos(shortSpace, ViewFile) > 0 then
      ViewFile := #34 + ViewFile + #34;
    Params := ViewFile;
  end;

  if not Exec(Command, Params, AMsg) then
  begin
    L[0] := DosError;
    L[1] := NativeInt(@Viewer);
    MessageBox(RezStrings.Get(sInvokeErr), @L, mfError + mfOKButton);
  end;
  DosError := 0;
end;

{ Return a redirected device entry into the specified buffers }
function GetRedirEntry(Entry: Word; Local, Net: Pointer): Boolean;
begin
  Result := DRIVERS.GetRedirEntry(Entry, Local, Net);
end;

{ return a list of redirected devices (drives only) }
function RedirDeviceList: PDeviceCollection;
var
  List: PDeviceCollection;
  Device: PDeviceRec;
  I: Word;
  LocalName: shortString;
  NetworkName: shortString;
begin
  List := TDeviceCollection.Init(10,10);
  for I := 0 to 99 do
  begin
    if GetRedirEntry(I, @LocalName, @NetworkName) then
    begin
      if (LocalName[1] in ['D'..'Z']) and (LocalName[2] = ':') then
      begin
        Memory.NewBuffer(Pointer(Device), SizeOf(PDeviceRec));
        Device^.LocalName := objects.NewStr(LocalName);

        Device^.NetworkName := objects.NewStr(Copy(NetWorkName, 3, Length(NetWorkName)-2));
        List.Insert(Device);
      end;
    end
    else Break;
  end;

  if List.Count = 0 then
  begin
    List.Done;
    List := nil;
  end;
  Result := List;
end;

  function doDriveMatch(P: PDeviceRec; DataTest: Pointer): Boolean;
  var
    Drive : PAnsiChar;
  begin
    Drive := PAnsiChar(DataTest);
    Result := Drive^ = P^.LocalName^[1];
  end;


function ValidDriveList: PStringCollection;
var
  DriveList: PStringCollection;
  DeviceList: PDeviceCollection;
  Drive: ansiChar;
  Device: PDeviceRec;
  S: shortString;
begin
  DriveList := TStringCollection.Init(26,0);
  DeviceList := RedirDeviceList;
  for Drive := 'A' to 'Z' do
  begin
    if DRIVERS.DriveValid(Drive) then
    begin
      S := Drive + shortString(':');
      if DeviceList <> nil then
      begin
        Device := DeviceList.FirstThat(@doDriveMatch, @Drive);
        if Device <> nil then
          S := S + '  ' + Device^.NetworkName^;
      end;
      DriveList.Insert(objects.NewStr(S));
    end;
  end;
  if DriveList.Count = 0 then
  begin
    DriveList.Done;
    DriveList := nil;
  end;
  Result := DriveList;
  if DeviceList <> nil then
    DeviceList.Done;
end;

  function doIsCurrentDirectory(Dir: PString; DataTest: Pointer): Boolean;
  var
    CurDir : PString;
  begin
    CurDir := PString(DataTest);
    Result := Dir^[1] = CurDir^[1];
  end;


function SelectDrive : ansiChar;
var
  R: TRect;
  D: PDialog;
  LB: PListBox;
  SB: PScrollBar;
  P: PString;
  DriveList: PStringCollection;
  CurDir: shortString;
begin
  GetDir(0, CurDir);  { save this value }
  SelectDrive := ' ';
  DriveList := ValidDriveList;

  if DriveList = nil then
  begin
    MessageBox(RezStrings.Get(sNoDrivesErr), nil, mfError + mfOKButton);
    Exit;
  end;

  R.Assign(0, 0, 53, 13);
  D := TDialog.Init(R, 'Select Drive');
  with D do
  begin
    Options := Options or ofCentered;
    R.Assign(50, 3, 51, 9);
    SB := TScrollBar.Init(R);
    Insert(SB);

    R.Assign(2, 3, 50, 9);
    LB := TOkListBox.Init(R, 1, SB);
    Insert(LB);
    LB.NewList(DriveList);

    R.Assign(2, 2, 19, 3);
    Insert(TLabel.Init(R, '~D~rives', LB));

    R.Assign(12, 10, 24, 12);
    Insert(TButton.Init(R, '~O~K', cmOK, bfDefault));

    R.Move(16, 0);
    Insert(TButton.Init(R, '~C~ancel', cmCancel, bfNormal));
    SelectNext(False);
  end;

  P := DriveList.FirstThat(@doIsCurrentDirectory, @CurDir);
  if P <> nil then
    LB.FocusItem(DriveList.IndexOf(P));

  if Desktop.ExecView(D) = cmOK then
  begin
    P := DriveList.At(LB.Focused);
    if P <> nil then
      SelectDrive := P^[1];
  end;
  DriveList.Done;
  D.Done;
end;

procedure InvalidateDir(Path: FNameStr);
begin
  Message(Desktop, evBroadcast, cmInvalidDir, @Path);
end;

procedure putFileCopyToPaste(const P : Globals.PFileRec);
begin
  GlbClipCopy.addFileToList(P.LoadName, P.Size);   //OEM 437 CODE PAGE
end;

  procedure doPutTaggedFile(F: Globals.PFileRec; DataTest: Pointer);
  begin
    if F.Tagged then
      putFileCopyToPaste(F);
  end;

procedure HandleFileCopyToPaste(const Path: FNameStr; P: PFileList; Current: Integer);
var
  BufWinClpbrd : PAnsiChar;
  BufSize      : Integer;
begin
  if GlbClipCopy = nil then
    GlbClipCopy := TClipCopy.Init('');

  GlbClipCopy.SetupPath(Path);
  CStatusRec.Count := 0;
  if HasTaggedFiles(P) then
  begin
    P.ForEach(@doPutTaggedFile, nil);
  end
  else
    putFileCopyToPaste(P.At(Current));

  if GlbClipCopy.CounFile > 0 then
  begin
    if GetClipWin <> nil then
    begin
      BufWinClpbrd := GlbClipCopy.CreateBuffWinClpBrd(BufSize);
      if BufWinClpbrd <> nil then
      begin
        GetClipWin.SetAsListFile(BufWinClpbrd, BufSize);
        Memory.DisposeBuffer(Pointer(BufWinClpbrd));
      end;
    end;
  end;
end;

 procedure doGetClpBrdFile(P : PVObject; DataTest : Pointer);
 var
   FN  : PString;
   Size: int64;
 begin
   FN := PString(DataTest);
   if IsENabledConvertANSIFileNameToOEMPage then
     FN^ := ConvertAnsiToOEMPAGE(FN^);
   if DRIVERS.isFValid(FN^) then
   begin
     Size := DRIVERS.FSize(FN^);
     GlbClipCopy.addFileToList(FN^, Size);
     Inc(CStatusRec.Count);
   end;
 end;

procedure HandleFileCopyWinClpb;
var
  PathFile : PathStr;
begin
  FillChar(PathFile[0], SizeOf(PathStr), 0);
  if GlbClipCopy = nil then
    GlbClipCopy := TClipCopy.Init('');
  GlbClipCopy.SetupPath('');
  CStatusRec.Count := 0;
  WinClipboard.ForEachGetAsFile(@doGetClpBrdFile, @PathFile);
end;

  procedure doPasteFile(F : PVObject; DataTest : Pointer);
  var
    FName    : FNameStr;
    Dir      : PathStr;
    FSize    : int64;
    pTag     : PCopyTagged;
    S, D     : shortString;
    Params   : NativeInt;
    Msg      : shortString;
    Dup      : Boolean;
    CanPaste : Boolean;
    sH1, sH2 : FNameStr;
  begin
    pTag  := PCopyTagged(DataTest);
    if GlbClipCopy.getPathFileNameAndSize(F, Dir, FName, FSize, Dup) then
    begin
      CanPaste := (not Dup) or (OverWriteFiles);
      if not CanPaste then Exit;

      S := DRIVERS.strUpper(Dir);
      D := DRIVERS.strUpper(pTag^.Dest);
      if S = D then
      begin
        Params := NativeInt(@FName);
        FormatStr(Msg, RezStrings.Get(sCopyPasteFault), Params);

        if not DoNotAskAgain then
        begin
          DoNotAskAgain := MessageBox(Msg, nil,
                                      mfConfirmation +
                                      mfYesButton + mfNoButton) = cmYes;
        end;
      end
      else begin
        sH1 := Dir;
        sH2 := pTag^.Dest;
        if IsENabledConvertANSIFileNameToOEMPage then
        begin
          ConvertOEMPAGEToAnsi(@sH1[1], Length(sH1));              //convert to ansi
          ConvertOEMPAGEToAnsi(@sH2[1], Length(sH2));              //convert to ansi
          ConvertOEMPAGEToAnsi(@FName[1], Length(FName));              //convert to ansi
        end;

        S := sH1 + '\' + FName;
        D := sH2 + '\' + FName;
        pTag^.C.CopyFile(S, D, Dup, coNormal);
      end;
    end;
  end;

procedure HandleFilePaste(const DestPath: FNameStr);
var
  pCopyTag : PCopyTagged;
  pList    : PCollection;
  //Dlg      : PDialog;
  Dest     : FNameStr;
  SMsg     : shortString;
  L        : array[0..1] of NativeInt;
  CountDup : Integer;
begin
  DoNotAskAgain  := False;
  OverWriteFiles := True;
  if GlbClipCopy = nil then Exit;
  if GlbClipCopy.CounFile = 0 then Exit;
  Dest := DRIVERS.TextEllipsis(DestPath, 80, TE_Path);

  if IsENabledConvertANSIFileNameToOEMPage then
    ConvertOEMPAGEToAnsi(@Dest[1], Length(Dest));              //convert to ansi

  SMsg := #34 + Dest + #34;
  L[0] := NativeInt(GlbClipCopy.CounFile);
  L[1] := NativeInt(@SMsg);
  if MessageBox(RezStrings.Get(sWarnPaste), @L,
                mfWarning + mfOKButton + mfCancelButton) = cmCancel then Exit;
  if Dest = '' then Exit;

  CountDup := GlbClipCopy.CountDuplicated;
  if CountDup > 0 then
  begin
    L[0] := NativeInt(CountDup);
    if MessageBox(RezStrings.Get(sDupliFiles), @L,
                  mfConfirmation + mfYesButton + mfNoButton) <> cmYes then
    begin
      OverWriteFiles := False;
    end;
  end;

  Memory.NewBuffer(Pointer(pCopyTag), SizeOf(TCopyTagged));

  pCopyTag^.C := TCopier.Init(20);
  pCopyTag^.Path := GlbClipCopy.GetOriginPath;
  pCopyTag^.Dest := DestPath;

  CStatusRec.Count := GlbClipCopy.CounFile;
  pCopyTag^.C.SetCountFiles(CStatusRec.Count);
  ShowCopyStatusBox(GlbClipCopy.GetTotalSizeFiles);
  try
    pList := GlbClipCopy.getCollFile;
    pList.ForEach(@doPasteFile, pCopyTag);
  except
    on E:Exception do
    begin

    end;
  end;
  pCopyTag^.C.Done;
  Memory.DisposeBuffer(Pointer(pCopyTag));
  KillStatusBox;
  InvalidateDir(DestPath);
end;

function CanPasteFile(const DestPath : PathStr) : Boolean;
begin
  Result := (GlbClipCopy <> nil) and (GlbClipCopy.CounFile > 0) and
            (DestPath <> '') and (DestPath <> GlbClipCopy.GetOriginPath);
end;

function SafeDelete(FileName: FNameStr): Integer;
var
  C     : Word;
  L     : Longint;
  D     : PDialog;
  Params: array[0..1] of NativeInt;
  Msg   : shortString;
  Attr  : Integer;
  FName : shortString;
  Dir   : DirStr;
  FN    : longNameStr;
  FExt  : longExtStr;
begin
  DRIVERS.FSplit(FileName, Dir, FN, FExt);
  FName := FN + FExt;
  if IsENabledConvertANSIFileNameToOEMPage then
    ConvertOEMPAGEToAnsi(@FName[1], Length(FName));              //convert to ansi
  Result := -1;
  C := cmYes; { default value }
  Attr := GetFAttr(FileName);
  if Attr = tvfaInvalid then
  begin
    L := Attr;
    Params[0] := NativeInt(Pointer(L));
    Params[1] := NativeInt(@FName);
    MessageBox(RezStrings.Get(sAccessErr), @Params, mfError + mfOKButton);
    Result := L;
    Exit;
  end;

  if (Attr and tvfaReadOnly) <> 0 then
    Msg := RezStrings.Get(sFileIsReadOnly)
  else
    Msg := '';

  if IsENabledConvertANSIFileNameToOEMPage then
    FName := ConvertAnsiToOEMPAGE(FName);

  Params[0] := NativeInt(@FName);
  Params[1] := NativeInt(@Msg);

  if ConfirmDelete then
  begin
    D := PDialog(RezFile.Get('ConfirmDelete'));
    C := Application.ExecuteDialog(D, @Params);
  end;

  if C = cmYes then
  begin
    { if file was read-only, clear that attribute }
    if (Attr and tvfaReadOnly) <> 0 then
    begin
      L := SetFAttr(FileName, Attr and (not tvfaReadOnly));
      if L <> 0 then
      begin
        Params[0] := NativeInt(@Msg);
        Params[1] := L;
        MessageBox(RezStrings.Get(sSetAttrErr), @Params, mfError+mfOKButton);
        Result := L;
        Exit;
      end;
    end;

    if not FDelete(FileName) then
    begin
      L := 5;
      Params[0] := NativeInt(@Msg);
      Params[1] := L;
      MessageBox(RezStrings.Get(sDeleteErr), @Params, mfError+mfOKButton);
      Result := L;
      Exit;
    end
    else
      Result := 0;
  end;
end;

function RemoveDeadFiles(P: PFileList): Integer;
var
  F : Globals.PFileRec;
  i : Integer;
  Count: Integer;
begin
  Count := 0;
  i := 0;
  while i < P.Count do
  begin
    F := P.At(i);
    if F.longName[1] = #0 then
    begin
      if F.Tagged then
      begin
        F.Toggle;
        Message(Desktop, evBroadcast, cmTagChanged, F);
      end;
      Inc(Count);
      P.AtFree(i);
    end
    else
      inc(i);
  end;
  Result := Count;
end;

  procedure doDeleteIfTagged(F: Globals.PFileRec; DataTest: Pointer);
  var
    N    : FNameStr;
    Path : PString;
    Dir  : PathStr;
    FN   : longNameStr;
    FE   : longExtStr;
    pData: PDeleteTag;
  begin
    pData:= PDeleteTag(DataTest);
    Path := pData^.Path;
    if F.Tagged then
    begin
      if (path <> nil) and (Path^ <> '') then
        N := Path^ + '\' + F.LoadName  //F.longName + F.Ext
      else
        N := F.LoadName; //F.Dir + '\' + F.longName + F.Ext;   //usar loadname

      DRIVERS.FSplit(N, Dir, FN, FE);

      CStatusRec.Msg^ := RezStrings.Get(sDeleting) + FN + FE;

      StatusBox.SetData(CStatusRec);

      Message(StatusBox, evBroadcast, cmStatusUpdate, nil);
      if SafeDelete(N) = 0 then
      begin
        F.longName[1] := #0;  { mark as deleted }
        DEC(CStatusRec.Count);
        if pData^.View <> nil then
        begin
          F.Tagged := False;
          Message(pData^.View, evBroadcast, cmDeleteFoundFile, Pointer(F.Index));
        end;
      end;
    end;
  end;


function DeleteMultFiles(DataToDel : TDeleteTag; List: PFileList): Boolean;
var
  I : Integer;
  F : Globals.PFileRec;
begin
  ConfirmDelete := False;

  CStatusRec.Count := 0;
  CStatusRec.Msg^  := '';
  for I:=0 to List.Count-1 do
  begin
    F := List.At(I);
    if F.Tagged then
      Inc(CStatusRec.Count);
  end;

  ShowStatusBox;
  List.ForEach(@doDeleteIfTagged, @DataToDel);
  KillStatusBox;

  Result := RemoveDeadFiles(List) > 0;

  ConfirmDelete := True;
end;

procedure HandleFileDelete(const Path: FNameStr; List: PFileList; Current: Integer);
var
  D      : PDialog;
  Command: Word;
  F      : Globals.PFileRec;
  Param  : TDeleteTag;
begin
  Param.Path := @Path;
  Param.View := nil;

  Command := cmNo;  { default to only deleting current file }

  if HasTaggedFiles(List) then
  begin
    D := PDialog(RezFile.Get('DeleteWhich'));
    Command := Application.ExecuteDialog(D, nil);
  end;

  if Command = cmNo then  { only delete the current file }
  begin
    F := List.At(Current);
    if SafeDelete(Path + '\' + F.LoadName) = 0 then // F.longName + F.Ext) = 0 then   //rev   loadname
    begin
      InvalidateDir(Path);
    end;
  end
  else if Command = cmYes then   { delete all marked files }
  begin
    if DeleteMultFiles(Param, List) then
      InvalidateDir(Path);
  end;
end;

procedure HandleFileDelete(const ViewCaller : PView; List: PFileList);
var
  Param  : TDeleteTag;
begin
  Param.Path := nil;
  Param.View := ViewCaller;
  if HasTaggedFiles(List) then
    DeleteMultFiles(Param, List);
end;

procedure RenameFile(const Path: FNameStr; F: Globals.PFileRec);
var
  D: PRenameDialog;
  Dir: DirStr;
  N: shortString;
  E: longExtStr;
begin
  D := TRenameDialog.Init(Path, F);
  if D <> nil then
  begin
    if Application.ExecuteDialog(D, nil) = cmOK then
    begin
      FSplit(Globals.GlbPathFileName, Dir, N, E);
      F.longName := N + E;
      F.Ext := E;
      F.ReSearchFile(Path);
      InvalidateDir(Path);
    end;
  end;
end;

procedure ChangeAttr(const Path: FNameStr; F: Globals.PFileRec);
var
  D: PAttrDialog;
begin
  D := TAttrDialog.Init(Path, F);
  if not D.IsOK then
  begin
    MessageBox(RezStrings.Get(sReadAttrErr), nil, mfError + mfOKButton);
    D.Done;
  end
  else begin
    if Application.ExecuteDialog(D, nil) = cmOK then
    begin
      F.Attr := Globals.GlbNewAttr;
      InvalidateDir(Path);
    end;
  end;
end;

procedure InstallViewer;
var
  VPath      : FNameStr;
  TempVPath  : FNameStr;
  Valid, Done: Boolean;
  L          : NativeInt;
  Assoc      : PAssociation;
begin
  VPath := Viewer;
  Valid := False;
  Done := False;
  while (not Valid) and (not Done) do
  begin
    if InputBox(RezStrings.Get(sCustomViewer), RezStrings.Get(sPathAndName),
      VPath, SizeOf(FNameStr) - 1) = cmOK then
    begin
      UpperCase(VPath);
      TempVPath := VPath;
      VPath := FSearch(VPath, GetEnv('PATH'));
      if VPath = '' then
      begin
        Assoc := GetAssociatedPathFileCMD(TempVPath);
        if Assoc <> nil then
          VPath := Assoc.Cmd^;
      end;
      if VPath = '' then
      begin
        MessageBox(RezStrings.Get(sCantLocateOnPath), nil,
          mfError + mfOKButton);
      end
      else if not IsExecutable(VPath) then
      begin
        L := NativeInt(@VPath);
        MessageBox(RezStrings.Get(sFileNotAnExe), @L, mfError+mfOKButton);
      end
      else
        Valid := True;
    end
    else
      Done := True;
  end;
  if Valid then
    Viewer := VPath;
end;

procedure SetDisplayPrefs;
var
  D         : PDialog;
  SaveMask  : shortString;
  P1        : PConfigRec;
  HasRescan : Boolean;

  function ShowSysHideChanged : boolean;
  var
    B1, B2 : Boolean;
  begin
    B1 := (P1^.OEMShowHidden and fpShowSysHide) <> 0;
    B2 := (ConfigRec.OEMShowHidden and fpShowSysHide) <> 0;
    Result := B1 <> B2;
  end;

  function ConvertAnsiFileNameToOEMChanged : Boolean;
  var
    B1, B2 : Boolean;
  begin
    B1 := (P1^.OEMShowHidden and fpConvertAnsiOEM) <> 0;
    B2 := (ConfigRec.OEMShowHidden and fpConvertAnsiOEM) <> 0;
    Result := B1 <> B2;
    ConvertFileNameAnsiToOEM := B1;
    EnableConvertANSIFileNameToOEMPage(ConvertFileNameAnsiToOEM);
  end;

begin
  D := PDialog(RezFile.Get('DisplayPref'));

  Memory.NewBuffer(Pointer(P1), SizeOf(TConfigRec));

  Move(ConfigRec, P1^, SizeOf(TConfigRec));
  SaveMask := P1^.FileMask;
  if Application.ExecuteDialog(D, Pointer(P1)) = cmOK then
  begin
    P1^.FileMask := ClearNullansiChar(P1^.FileMask, True);
    if (P1^.OEMShowHidden and fpShowSysHide) <> 0 then
      UnwantedFiles := tvfaVolumeID or tvfaDirectory
    else
      UnwantedFiles := tvfaVolumeID or tvfaDirectory or tvfaSysFile or tvfaHidden;


    HasRescan := (P1^.FileMask <> SaveMask) or
                 (ShowSysHideChanged) or
                 (ConvertAnsiFileNameToOEMChanged);

    Move(P1^, ConfigRec, SizeOf(TConfigRec));
    if HasRescan then
    begin
      Message(Desktop, evBroadcast, cmRescan, nil)
    end
    else
      Message(Desktop, evBroadcast, cmRefreshDisplay, nil);

  end;
  Memory.DisposeBuffer(Pointer(P1));
end;

procedure SaveConfig;
var
  Result: NativeInt;
  F: PDosStream;
  Pal: PString;

  procedure WriteConfigRec;
  begin
    F.Write(ConfigRec.DisplayFields, SizeOf(Integer));
    F.Write(ConfigRec.DisplayCase, SizeOf(Integer));
    F.Write(ConfigRec.SortDir, SizeOf(Integer));
    F.Write(ConfigRec.SortField, SizeOf(Integer));
    F.Write(ConfigRec.OEMShowHidden, SizeOf(Integer));
    F.Write(ConfigRec.FileMask[0], SizeOf(longNameStr));
    F.Write(ConfigRec.Video , SizeOf(Integer));
  end;

begin
  F := TDosStream.Init(GetExeBaseName + CFGExt, stCreate);
  Result := F.Status;
  if Result <> stOK then
  begin
    MessageBox(RezStrings.Get(sWriteCfgErr), @Result, mfError+mfOKButton);
  end
  else begin
    F.Write(ConfigHeader[1], SizeOf(TConfigHeader) - 1);
    WriteConfigRec;

    F.Write(Viewer, SizeOf(FNameStr));
    Pal := PString(Application.GetPalette);
    F.WriteStr(Pal);
    WriteAssociationList(PStream(F));
    F.WriteStr(@LastDOSCMD);
    F.WriteStr(@XFer.Mask);
    F.Write(UnwantedFiles, SizeOf(Integer));
  end;
  F.Done;
end;

procedure ReadConfig;
var
  Result   : Longint;
  F        : PDosStream;
  Header   : TConfigHeader;
  Pal      : PString;
  ActualPal: PString;
  PAux     : PString;
  S        : shortString;

  procedure ReadConfigRec;
  begin
    F.Read(ConfigRec.DisplayFields, SizeOf(Integer));
    F.Read(ConfigRec.DisplayCase, SizeOf(Integer));
    F.Read(ConfigRec.SortDir, SizeOf(Integer));
    F.Read(ConfigRec.SortField, SizeOf(Integer));
    F.Read(ConfigRec.OEMShowHidden, SizeOf(Integer));
    F.Read(ConfigRec.FileMask[0], SizeOf(longNameStr));
    F.Read(ConfigRec.Video , SizeOf(Integer));
  end;

begin
  F := TDosStream.Init(GetExeBaseName + CFGExt, stOpenRead);
  Result := F.Status;
  if Result = stOK then
  begin
    F.Read(Header[1], SizeOf(TConfigHeader) - 1);
    Header[0] := ansiChar(SizeOf(TConfigHeader) -1);
    if Header <> ConfigHeader then
    begin
      MessageBox(RezStrings.Get(sInvalidCfgErr), nil, mfError + mfOKButton);
    end
    else begin
      ReadConfigRec;
      F.Read(Viewer, SizeOf(FNameStr));
      Pal := F.ReadStr;
      if Pal <> nil then
      begin
        ActualPal := PString(Application.GetPalette);
        S := ActualPal^;
        if Length(S) > Length(Pal^) then
          Move(Pal^[1], ActualPal^[1], Length(Pal^))
        else
          Move(Pal^, ActualPal^, Length(Pal^) + 1);
        Application.ReDraw;
        objects.DisposeStr(Pal);
      end;
      ReadAssociationList(PStream(F));
      LastDOSCMD := '';
      if F.Status = stOK then
      begin
        PAux := F.ReadStr;
        if PAux <> nil then
        begin
          LastDOSCMD := PAux^;
          objects.DisposeStr(PAux);
        end;
        PAux := F.ReadStr;
        if PAux <> nil then
        begin
          XFer.Mask := PAux^;
          objects.DisposeStr(PAux);
        end;
        F.Read(UnwantedFiles, SizeOf(Integer));
      end;
    end;
    ConvertFileNameAnsiToOEM := (ConfigRec.OEMShowHidden and fpConvertAnsiOEM) <> 0;
    EnableConvertANSIFileNameToOEMPage(ConvertFileNameAnsiToOEM);
  end;
  F.Done;
end;

procedure RunDosCommand(Command: shortString);
var
  D: PDialog;
  P: PAssociation;
  Scmd : shortString;
begin
  if (Command = '') and (LastDOSCMD <> '') then
    Command := LastDOSCMD;
  D := PDialog(RezFile.Get('RunDialog'));
  if (Application.ExecuteDialog(D, @Command) = cmOK) and
     (FullTrim(Command) <> '') then
  begin
    LastDOSCMD := Command;
    if GenericOSShell = nil then
      message(Application, evCommand, cmDosShell, nil);

    if GenericOSShell = nil then
      MessageBox(RezStrings.Get(sFailOSCmd), nil, mfError + mfOKButton)
    else begin
      P := GetAssociatedPathFileCMD(Command);
      if P = nil then
        GenericOSShell.ExecuteOSCMD(Command)
      else begin
        Scmd := P.Cmd^;
        if Pos(shortSpace, Scmd) > 0 then
          Scmd := #34 + Scmd + #34;
        GenericOSShell.ExecuteOSCMD(Scmd);
      end;
    end;
  end;
end;

function NewFileNameRec(const Path: FNameStr): PFileNameRec;
var
  D: DirStr;
  N: longNameStr;
  E: longExtStr;
  P: PFileNameRec;
begin
  FSplit(Path, D, N, E);
  Memory.NewBuffer(Pointer(P), SizeOf(TFileNameRec));
  P^.Dir := D;
  P^.Name := N;
  P^.Ext := E;
  Result := P;
end;

  procedure doAddSizes(F: Globals.PFileRec; DataTest: Pointer);
  var
    P : Pint64;
  begin
    P := Pint64(DataTest);
    if F.Tagged then
      Inc(P^, F.Size);
  end;

  procedure doDragDropCopyFiles(F: Globals.PFileRec; DataTest: Pointer);
  var
    P   : PDragDropCopy;
    Scr : PathStr;
    Tar : PathStr;
    FN  : FNameStr;
  begin
    P := PDragDropCopy(DataTest);
    Scr := P^.Mover.Dir;
    Tar := P^.Dest;
    FN  := F.LoadName;
    if IsENabledConvertANSIFileNameToOEMPage then
    begin
      ConvertOEMPAGEToAnsi(@Scr[1], Length(Scr));              //convert to ansi
      ConvertOEMPAGEToAnsi(@Tar[1], Length(Tar));              //convert to ansi
      ConvertOEMPAGEToAnsi(@FN[1], Length(FN));              //convert to ansi
    end;

    Scr := Scr + '\' + FN;
    Tar := Tar + '\' + FN;

    P^.C.CopyFile(Scr, Tar, False, coNormal);
  end;

procedure DragDropCopy(Mover: PFileMover; Dest: PathStr);
var
  P        : PDragDropCopy;
  TotalSize: int64;
  L        : NativeInt;
  DestAux  : DirStr;
begin
  if Mover.Dir = Dest then
  begin
    MessageBox(RezStrings.Get(sDragFault), nil, mfError + mfOKButton);
    Exit;
  end;

  DestAux := Dest;

  if IsENabledConvertANSIFileNameToOEMPage then
    ConvertOEMPAGEToAnsi(@DestAux[1], Length(DestAux));              //convert to ansi

  L := NativeInt(@DestAux);
  if MessageBox(RezStrings.Get(sDragConfirm), @L,
                mfConfirmation + mfOKCancel)  <> cmOK then
  begin
    Exit;
  end;

  Memory.NewBuffer(Pointer(P), SizeOf(TDragDropCopy));

  P^.C := TCopier.Init(20);
  P^.Mover := Mover;
  P^.Dest  := Dest;

  P^.C.SetCountFiles(Mover.Items.Count);

  TotalSize := 0;
  Mover.Items.ForEach(@doAddSizes, @TotalSize);

  ShowCopyStatusBox(TotalSize);
  Mover.Items.ForEach(@doDragDropCopyFiles, P);

  P^.C.Done;
  KillStatusBox;

  InvalidateDir(Dest);

  Memory.DisposeBuffer(Pointer(P));
end;

function WildCardMatch(const Name, Card: FNameStr): Boolean;
var
  I, J: Integer;
begin
  Result := False;
  J := 1;
  I := 1;
  while J <= Length(Card) do
  begin
    case Card[J] of
      '*':
        begin
          while (J <= Length(Card)) and (Card[J] <> '.') do Inc(J);
          while (I <= Length(Name)) and (Name[I] <> '.') do Inc(I);
        end;
      '?':
        begin
          Inc(J);
          Inc(I);
        end;
      '.':
        begin
          if I <= Length(Name) then
            if Name[I] <> '.' then
              Exit
            else
              Inc(I);
          Inc(J);
        end;
    else
      if (I > Length(Name)) or (Card[J] <> Name[I]) then Exit;
      Inc(I);
      Inc(J);
    end;
  end;
  Result := (I > Length(Name)) and (J > Length(Card));
end;

function GetRezString(const Key : Word) : shortString;
begin
  Result := '';
  if RezStrings <> nil then
    Result := RezStrings.Get(Key)
end;

{ TStatusBox }
procedure TStatusBox.HandleEvent(var Event:TEvent);
begin
  inherited HandleEvent(Event);
  if (Event.What=evBroadcast) and (Event.Command = cmStatusUpdate) then
    App.Application.Redraw;
end;



procedure TWaitBox.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
end;


{ TCopier }
procedure TCopier.ReadMsg(const FName: FNameStr; Progress: int64);
var
  Dir : PathStr;
  FN  : longNameStr;
  FE  : longExtStr;
begin
  DRIVERS.FSplit(FName, Dir, FN, FE);
  DataStatus^.StatusMsg := RezStrings.Get(sReading) + FN + FE; //FName;

  CStatusRec.Count := DataStatus^.CountFRead;
  CStatusRec.Msg^  := DataStatus^.StatusMsg;
  StatusBox.SetData(CStatusRec);

  Message(StatusBox, evBroadcast, cmAddGauge, Pointer(Progress div 2));
  Message(StatusBox, evBroadcast, cmStatusUpdate, nil);
end;

procedure TCopier.WriteMsg(const FName: FNameStr; Progress: int64);
var
  Dir : PathStr;
  FN  : longNameStr;
  FE  : longExtStr;
begin
  DRIVERS.FSplit(FName, Dir, FN, FE);
  DataStatus^.StatusMsg := RezStrings.Get(sWriting) + FN + FE; //FName;

  CStatusRec.Count := DataStatus^.CountFWrite;
  CStatusRec.Msg^  := DataStatus^.StatusMsg;
  StatusBox.SetData(CStatusRec);

  Message(StatusBox, evBroadcast, cmAddGauge, Pointer(Progress div 2));
  Message(StatusBox, evBroadcast, cmStatusUpdate, nil);
end;

function TCopier.IOError(const FName: FNameStr; ECode: Integer) : erAction;
var
  Msg: shortString;
  D: PDialog;
  R: TRect;
begin
  Msg := ErrorMsg(ECode);

  R.Assign(0,0,55,7);
  D := TDialog.Init(R, FName);
  with D do
  begin
    Options := Options or ofCentered;
    R.Assign(2,2,52,3);
    Insert(TStaticText.Init(R, Msg));

    R.Assign(20,4,32,6);
    Insert(TButton.Init(R, '~R~etry', cmOK, bfDefault));

    R.Move(14,0);
    Insert(TButton.Init(R, '~A~bort', cmCancel, bfNormal));
    SelectNext(False);
  end;
  if Application.ExecuteDialog(D, nil) = cmOK then
    IOError := erRetry
  else
    IOError := erAbort;
end;

{ TOkListBox }

procedure TOkListBox.SelectItem(Item: Integer);
var
  E: TEvent;
begin
  inherited SelectItem(Item);
  with E do
  begin
    What := evCommand;
    Command := cmOk;
    InfoPtr := nil;
  end;
  PutEvent(E);
end;

initialization
  LastDOSCMD := '';

end.
