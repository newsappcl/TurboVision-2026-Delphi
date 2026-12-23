{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit FileCopy;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects;

const

  { I/O error constants }
  erWriteOpen  =  -1;  { error opening for Write }
  erReadOpen   =  -2;  { error opening for read  }
  erDiskFull   =  -3;  { error writing to file   }
  erLostFile   =  -4;  { file never finished }
  erNoFile     =  -5;  { file not found }
  erRename     =  -6;  { Unable to rename }
  erResetAFlag =  -7;  { Unable to reset archive flag on original file }

  { Internal error constants }
  erOutOfMemory = -99;  { could not allocate more memory }

  { copy options }
  coNormal     = $0000;   { normal copy }
  coCopyAOnly  = $0001;   { copy file only if Archive bit is set }
  coResetAFlag = $0002;   { reset Archive bit after succesful copy }

type
  POverWriteProtection = ^TOverWriteProtection;
  TOverWriteProtection = (owp_none, owp_skip, owp_skipall, owp_overwrite,
                          owp_overwriteall);

  PDataCopyStatus = ^TDataCopyStatus;
  TDataCopyStatus = packed record
    CountFRead : Integer;
    CountFWrite: Integer;
    CountFiles : Integer;
    StatusMsg  : shortString;
  end;

  TFileCopy = class;
  TClipCopy = class;


  PFileCopy = TFileCopy;
  PClipCopy = TClipCopy;


  erAction = (erAbort, erRetry);

  TFileCopy = class(TVObject)
    Incomplete : Boolean;
    IsNewFile  : Boolean;
    Offset     : int64;
    Base       : int64;
    FileList   : PCollection;
    FResult    : Integer;
    Action     : erAction;
    OWP        : TOverWriteProtection;
    DataStatus : PDataCopyStatus;

    constructor Init(MaxFiles: Integer); reintroduce;
    destructor Done; override;

    { reporting methods }
    procedure ReadMsg(const FName: FNameStr; Progress: int64); virtual;
    procedure WriteMsg(const FName: FNameStr; Progress: int64); virtual;
    procedure ReportError(S: shortString); virtual;

    { copy and support methods }
    function CopyFile(const SourceName, TargetName: FNameStr;
                      IsDuplicated : Boolean; Options: Word): Boolean;
    procedure FlushBuffers;
    procedure EraseByName(const FName: FNameStr);

    { error methods }
    function IOError(const FName: FNameStr; ECode:Integer) : erAction; virtual;
    function InternalError(ECode: Integer) : erAction; virtual;
    function ErrorMsg(ECode: Integer) : shortString; virtual;
    procedure SetCountFiles(ACount : Integer); virtual;

    function CanWriteTarget(const TargFileName: FNameStr) : Boolean;
  end;

  TClipCopy = class(TVObject)
    constructor Init(AOriginPath : PathStr); reintroduce;
    destructor Done; override;
    procedure SetupPath(AOriginPath : PathStr);
    function GetOriginPath : PathStr;
    function getCollFile : PCollection;
    function GetTotalSizeFiles : int64;
    function CounFile : Integer;
    function CountDuplicated : Integer;
    function addFileToList(AFileName : FNameStr; ASizeFile : int64) : Integer;
    function getFileName(const Indx : Integer) : FNameStr;
    function getFileSize(const Indx : Integer) : int64;
    function getPathFileNameAndSize(const Indx : Integer;
                                    var DirFile, FName : FNameStr;
                                    var AFileSize : int64;
                                    var IsDuplicated : Boolean): Boolean; overload;
    function getPathFileNameAndSize(PData : PVObject;
                                    var DirFile, FName : FNameStr;
                                    var AFileSize : int64;
                                    var IsDuplicated : Boolean): Boolean; overload;
    function CreateBuffWinClpBrd(var SizeBuf : Integer) : PAnsiChar;
  private
    OriginPath : PathStr;
    TotalSize  : int64;
    FileList   : PCollection;
    Duplicated : Integer;
    LenPathFN  : Integer;
    function Item(const Indx : Integer) : PVObject;
    function IfDuplicated(AFileName : FNameStr) : Boolean;
  end;

var
  GlbClipCopy : PClipCopy;


implementation

uses System.SysUtils, DRIVERS, Memory, VIEWS, Dialogs, App, EQU, Tools, MsgBox;

const
  fmReadOnly = 0;
  fmReadWrite = 2;
  MaxXFerSize = $F00000; { largest block to read from disk }
  INVALID_HANDLE_VALUE = THandle(-1);

type
  TPtrCollection = class;
  TFileRec = class;
  TDataFileToCopy = class;
  TOWPDlg = class;

  PPtrCollection = TPtrCollection;
  PFileRec = TFileRec;
  PDataFileToCopy = TDataFileToCopy;
  POWPDlg = TOWPDlg;

  String10 = String[10];

  { TPtrCollection implements a collection of pointers.  Instead of each  }
  { entry in the collection pointing to a pointer, the entries themselves }
  { are the actual pointers.                                              }


  TPtrCollection = class(TCollection)
    function GetItem(var S:TStream) : Pointer; override;
    procedure PutItem(var S: TStream; Item: Pointer); override;
    procedure FreeItem(Item:Pointer); override;
  end;

  { PFileRec represents a single file that is being processed. }


  TFileRec = class(TVObject)
    Filename  : PString;
    OrigName  : PString;
    FTime     : Longint;
    FSize     : int64;
    Buffers   : PPtrCollection;
    Offset    : int64;
    Create    : Boolean;
    OptFlags  : Word;
    Duplicated: Boolean;
    constructor Init(OldName, NewName: FNameStr; ADup : Boolean); reintroduce;
    destructor Done; override;
  end;

  TDataFileToCopy = class(TVObject)
    FFileName : FNameStr;
    SizeFile  : int64;
    Duplicated: Boolean;
    constructor Init(AFileName : FNameStr; ASizeFile : int64; ADup : Boolean); reintroduce;
    destructor Done; override;
  end;

  TOWPDlg = class(TDialog)
    OWP : POverWriteProtection;
    TargFile : FNameStr;
    constructor Init(pOWP : POverWriteProtection; ATarg : FNameStr); reintroduce;
    procedure HandleEvent(var Event : TEvent); override;
    function ProcessButton(CMD : Word) : Boolean;
  end;


{ TPtrCollection }

function TPtrCollection.GetItem(var S: TStream): Pointer;
var
  P : Pointer;
begin
  S.Read(P, SizeOf(Pointer));
  Result := P;
end;

procedure TPtrCollection.PutItem(var S: TStream; Item: Pointer);
begin
  S.Write(Item, SizeOf(Pointer));
end;

procedure TPtrCollection.FreeItem(Item:Pointer);
begin
  { do nothing }
end;

{ TFileRec }

constructor TFileRec.Init(OldName, NewName: FNameStr; ADup : Boolean);
var
  bTemp : Boolean;
begin
  inherited Init;
  bTemp := CONVERT_STRINGS_TO_OEMPAGE;
  if (IsENabledConvertANSIFileNameToOEMPage) then
    CONVERT_STRINGS_TO_OEMPAGE := FALSE;

  Filename := objects.NewStr(NewName);
  OrigName := objects.NewStr(OldName);
  Duplicated := ADup;
  CONVERT_STRINGS_TO_OEMPAGE := bTemp;
end;

destructor TFileRec.Done;
begin
  objects.DisposeStr(Filename);
  objects.DisposeStr(OrigName);
  if Buffers <> nil then
    Buffers.Done;
  inherited Done;
end;

{ TFileCopy }
constructor TFileCopy.Init(MaxFiles: Integer);
begin
  inherited Init;
  FileList := TCollection.Init(MaxFiles, MaxFiles div 2);
  if Filelist = nil then
  begin
    ReportError(ErrorMsg(erOutOfMemory));
    //Fail; only object constructor
  end;
  Memory.NewBuffer(Pointer(DataStatus), SizeOf(TDataCopyStatus));

  DataStatus^.CountFRead := 0;
  DataStatus^.CountFWrite:= 0;
  DataStatus^.CountFiles := 0;
  DataStatus^.StatusMsg  := '';
  OWP        := owp_none;
end;

destructor TFileCopy.Done;
begin
  if FileList.Count <> 0 then
    FlushBuffers;
  if FileList <> nil then
    FileList.Done;
  Memory.DisposeBuffer(Pointer(DataStatus));
  inherited Done;
end;

function TFileCopy.IOError(const FName: FNameStr; ECode: Integer): erAction;
begin
  ReportError(ErrorMsg(ECode));
  IOError := erAbort;
end;

function TFileCopy.InternalError(ECode: Integer): erAction;
begin
  ReportError(ErrorMsg(ECode));
  InternalError := erAbort;
end;

procedure TFileCopy.EraseByName(const FName: FNameStr);
var
  F: File;
  //I: Integer;
begin
  AssignFile(F, String(FName));
  {$I-}
    Reset(F);
  {$I+}
  if IOResult = 0 then
    Erase(F);
  //I := IOResult;   { read this so we don't leave any unused value there }
end;

  procedure doFlushFile(CurFile: PFileRec; DataTest: Pointer);
  var
    BufAddr       : Pointer;
    BytesToXFer   : Integer;
    BytesRead     : int64;
    TargetStrmFile: PDOSStream;
    RemainingBytes: int64;
    Attr          : Integer;
    fHandle       : THandle;
    fCopy         : PFileCopy;
    tSize         : int64;
  begin
    TargetStrmFile := nil;
    fCopy    := PFileCopy(DataTest^);
    FileMode := fmReadWrite;

    fCopy.Action := erRetry;
    fCopy.FResult := 1;
    while (fCopy.Action <> erAbort) and (fCopy.FResult <> 0) do
    begin
      if CurFile.Create then
      begin
        TargetStrmFile := TDOSStream.Init(CurFile.FileName^, stCreate);
      end
      else begin
        TargetStrmFile := TDOSStream.Init(CurFile.FileName^, stOpen);
      end;

      fCopy.FResult := TargetStrmFile.Status;
      if fCopy.FResult <> stOK then
      begin
        TargetStrmFile.Done;
        fCopy.Action := fCopy.IOError(CurFile.FileName^, erWriteOpen);
        if fCopy.Action = erAbort then Exit;
      end;
    end;

    TargetStrmFile.Seek(CurFile.Offset);


    if (fCopy.FileList.IndexOf(CurFile) = fCopy.FileList.Count-1) and fCopy.Incomplete then
      Inc(fCopy.Offset, CurFile.FSize);

    RemainingBytes := CurFile.FSize;
    tSize := RemainingBytes;

    repeat
      if RemainingBytes > MaxXFerSize then
        BytesToXFer := MaxXFerSize
      else
        BytesToXFer := RemainingBytes;

      BufAddr := CurFile.Buffers.At(0);  { get first address }

      BytesRead := TargetStrmFile.GetPos;
      TargetStrmFile.Write(BufAddr^, BytesToXFer);
      BytesRead := TargetStrmFile.GetPos - BytesRead;

      fCopy.WriteMsg(CurFile.Filename^, BytesRead);
      Dec(RemainingBytes, BytesRead);
      Dec(tSize, BytesRead);

      Memory.DisposeBuffer(Pointer(BufAddr));
      CurFile.Buffers.AtDelete(0);
    until RemainingBytes = 0;

    fHandle := TargetStrmFile.getFileHandle;
    if (not fCopy.Incomplete) and (fHandle <> INVALID_HANDLE_VALUE) then
      DRIVERS.SetFTime(fHandle, CurFile.FTime);
    TargetStrmFile.Done;

    if ((fCopy.FileList.IndexOf(CurFile) <> fCopy.FileList.Count-1) or not fCopy.Incomplete) then
    begin
      if (CurFile.OptFlags and coResetAFlag) <> 0 then
      begin
        Attr := GetFAttr(CurFile.OrigName^);
        if Attr <> tvfaInvalid then
        begin
          Attr := Attr and (not tvfaArchive);
          DosError := SetFAttr(CurFile.OrigName^, Attr);
          if DosError <> 0 then
            fCopy.IOError(CurFile.OrigName^, erResetAFlag);
        end;
      end;
    end;

    if tSize = 0 then
    begin
      DEC(fCopy.DataStatus^.CountFiles);
      DEC(fCopy.DataStatus^.CountFWrite);
      fCopy.WriteMsg(CurFile.Filename^, 0);
    end;
  end;

procedure TFileCopy.FlushBuffers;
var
  Leave : Integer;
begin
  FileList.ForEach(@doFlushFile, @Self);
  if Incomplete then
    Leave := 1
  else
    Leave := 0;
  while FileList.Count <> Leave do
    FileList.AtFree(0);
end;

function TFileCopy.CopyFile(const SourceName, TargetName: FNameStr;
                      IsDuplicated : Boolean; Options: Word): Boolean;
const
  Safety = 4096;
var
  Flush         : Boolean;
  ScrStrmFile   : PDOSStream;

  CurFile       : PFileRec;
  RemainingBytes: int64;
  BytesToXFer   : int64;
  DidXFer       : int64;
  DeltaStrm     : int64;

  BufAddr       : Pointer;
  CurMaxAvail   : Longint;
  SRec          : TSearchRec;
  fHandle       : THandle;
  sStr          : String;
  sScr, sTar    : FNameStr;
begin
  sScr   := SourceName;
  sTar   := TargetName;
  if (IsENabledConvertANSIFileNameToOEMPage) then
  begin
    sScr := ConvertAnsiToOEMPAGE(sScr);   //convertOEMPage
    sTar := ConvertAnsiToOEMPAGE(sTar);
  end;

  Result := False;
    { validate the coCopyAOnly flag }
  if Options and coCopyAOnly <> 0 then
  begin
    ClearSearchRec(SRec);
    sStr := String(sScr);
    DosError := SearchFFirst(sStr, tvfaAnyFile, SRec);
    if DosError = 0 then
    begin
      SearchFClose(SRec);
      if ((SRec.Attr and tvfaArchive) = 0) then
        Exit
    end
    else
      IOError(sScr, erNoFile);
  end;

  if not IsDuplicated then
  begin
    if not CanWriteTarget(sTar) then
    begin
      BytesToXFer := DRIVERS.FSize(sScr);
      DEC(DataStatus^.CountFRead);
      ReadMsg(sScr, BytesToXFer);

      DEC(DataStatus^.CountFiles);
      DEC(DataStatus^.CountFWrite);
      WriteMsg(sTar, BytesToXFer);
      Exit;
    end;
  end;

  CurFile := TFileRec.Init(sScr, sTar, IsDuplicated);
  CurFile.Buffers := TPtrCollection.Init(5,2);
  if (CurFile = nil) or (CurFile.Buffers = nil) then
  begin
    InternalError(erOutOfMemory);
    Exit;
  end;
  CurFile.OptFlags := Options;
  CurFile.Offset := 0;
  CurFile.Create := True;
  FileList.Insert(CurFile);

  Offset := 0;
  Incomplete := False;
  IsNewFile := False;
  Base := 0;

  repeat
    Flush := False;

    FileMode := fmReadOnly;

    ScrStrmFile := TDOSStream.Init(CurFile.OrigName^, stOpenRead);

    Action := erRetry;
    FResult := 1;
    //espera que el archivo ScrFile quede liberado
    while (Action <> erAbort) and (FResult <> 0) do
    begin
      FResult := ScrStrmFile.Status;
      if FResult <> stOK then
      begin
        ScrStrmFile.Done;
        if IOError(CurFile.OrigName^, erReadOpen) = erAbort then
        begin
          FileList.Free(CurFile);
          Exit;
        end
        else
          ScrStrmFile := TDOSStream.Init(CurFile.OrigName^, stOpenRead);
      end;
    end;

    if Incomplete then
    begin
      ScrStrmFile.Seek(Offset-Base);
      CurFile.Offset := Offset;
      if Incomplete then
        CurFile.Create := False;
    end;

    Incomplete := False;

    CurFile.FSize := ScrStrmFile.GetSize - Offset + Base;
    CurMaxAvail := MaxAvail - Safety;

    if CurFile.FSize > CurMaxAvail then
    begin
      CurFile.FSize := CurMaxAvail;
      Flush := True;
      Incomplete := True;
      CurFile.Offset := Offset;
    end;
    RemainingBytes := CurFile.FSize;

    repeat
      if RemainingBytes > MaxXFerSize then
        BytesToXFer := MaxXFerSize
      else
        BytesToXFer := RemainingBytes;

      DeltaStrm := ScrStrmFile.GetSize - ScrStrmFile.GetPos;
      if DeltaStrm < BytesToXFer then
        BytesToXFer := DeltaStrm;


      Memory.NewBuffer(BufAddr, BytesToXFer);
      CurFile.Buffers.Insert(BufAddr);

      ScrStrmFile.Read(BufAddr^, BytesToXFer);
      DidXFer := BytesToXFer;
      ReadMsg(CurFile.OrigName^, DidXFer);
      Dec(RemainingBytes, DidXFer);
    until RemainingBytes = 0;

    fHandle := ScrStrmFile.getFileHandle;
    DRIVERS.GetFTime(fHandle, CurFile.FTime);

    ScrStrmFile.Done;
    if not Incomplete then
      DEC(DataStatus^.CountFRead);

    if Flush then
      FlushBuffers;
  until not Incomplete;
  Result := True;
end;

procedure TFileCopy.ReadMsg(const FName: FNameStr; Progress: int64);
begin
  Writeln('Reading ', FName);
end;

procedure TFileCopy.WriteMsg(const FName: FNameStr; Progress: int64);
begin
  Writeln('Writing ', FName);
end;

procedure TFileCopy.ReportError(S: shortString);
begin
  Writeln(S);
end;

function TFileCopy.ErrorMsg(ECode: Integer): shortString;
begin
  case ECode of
    erWriteOpen   : Result := 'Unable to open for write access';
    erReadOpen    : Result := 'Unable to open for read access';
    erDiskFull    : Result := 'Unable to write to file.  Disk full?';
    erLostFile    : Result := 'File never flushed from buffers';
    erNoFile      : Result := 'File not found.';
    erRename      : Result := 'Unable to rename to final name.';
    erOutOfMemory : Result := 'Unable to allocate memory.';
    else
      Result := 'Unknown error.';
  end; { case }
end;

procedure TFileCopy.SetCountFiles(ACount : Integer);
begin
  DataStatus^.CountFRead := ACount;
  DataStatus^.CountFWrite:= ACount;
  DataStatus^.CountFiles := ACount;
end;

function TFileCopy.CanWriteTarget(const TargFileName: FNameStr) : Boolean;
var
  D    : POWPDlg;
  Attr : Integer;
  FN   : FNameStr;
  Msg  : shortString;
  L    : NativeInt;
begin
  Result := True;
  if (DRIVERS.FExist(TargFileName)) and (OWP <> owp_overwriteall) then
  begin
    if OWP = owp_skipall then
      Result := False
    else begin
      Self.WriteMsg(TargFileName, 0);

      Attr := DRIVERS.GetFAttr(TargFileName);
      Result := not (((Attr and tvfaReadOnly) <> 0) or
                     ((Attr and tvfaSysFile) <> 0) or
                     ((Attr and tvfaHidden) <> 0));
      if not Result then
      begin
        FN := getLastPathOfPathFile(TargFileName);
        if IsENabledConvertANSIFileNameToOEMPage then
          ConvertOEMPAGEToAnsi(@FN[1], Length(FN));
        L := NativeInt(@FN);
        Msg := GetRezString(sCanNotWriteFile);
        MessageBox(Msg, @L, mfWarning + mfOKButton);
        Exit;
      end;

      D := TOWPDlg.Init(@OWP, TargFileName);
      Application.ExecuteDialog(D, nil);
      Result := OWP in [owp_overwrite, owp_overwriteAll];
    end;
  end;
end;

{ TDataFileToCopy. }

constructor TDataFileToCopy.Init(AFileName : FNameStr; ASizeFile : int64; ADup : Boolean);
begin
  inherited Init;
  FFileName := AFileName;
  SizeFile  := ASizeFile;
  Duplicated:= ADup;
end;

destructor TDataFileToCopy.Done;
begin
  inherited Done;
end;

{ TClipCopy }

constructor TClipCopy.Init(AOriginPath : PathStr);
begin
  inherited Init;
  FileList := nil;
  SetupPath(AOriginPath);
end;

destructor TClipCopy.Done;
begin
  FileList.Done;
  FileList := nil;
  inherited Done;
end;

procedure TClipCopy.SetupPath(AOriginPath : PathStr);
begin
  if FileList = nil then
    FileList := TCollection.Init(10, 5)
  else
    FileList.FreeAll;
  OriginPath := AOriginPath;
  TotalSize := 0;
  Duplicated := 0;
  LenPathFN  := 0;
end;

function TClipCopy.GetOriginPath : PathStr;
begin
  Result := OriginPath;
end;

function TClipCopy.getCollFile : PCollection;
begin
  Result := Self.FileList;
end;

function TClipCopy.GetTotalSizeFiles : int64;
var
  P : PDataFileToCopy;
  I : Integer;
begin
  if (Duplicated > 0) and (not Tools.OverWriteFiles) then
  begin
    for I:=0 to FileList.Count-1 do
    begin
      P := FileList.At(I);
      if P.Duplicated then
        Dec(TotalSize, P.SizeFile)
    end;
  end;

  Result := TotalSize;
end;

function TClipCopy.CounFile : Integer;
begin
  Result := FileList.Count;
  if (Duplicated > 0) and (not Tools.OverWriteFiles) then
    Dec(Result, Self.Duplicated);
end;

function TClipCopy.CountDuplicated : Integer;
begin
  Result := Duplicated;
end;

function TClipCopy.addFileToList(AFileName : FNameStr; ASizeFile : int64) : Integer;
var
  P : PDataFileToCopy;
  DUP : Boolean;
begin
  DUP := False;
  if (OriginPath = '') and (FileList.Count > 0) then
    DUP := IfDuplicated(AFileName);

  if DUP then
    Inc(Self.Duplicated);

  P := TDataFileToCopy.Init(AFileName, ASizeFile, DUP);
  FileList.Insert(P);
  Inc(TotalSize, ASizeFile);

  if OriginPath = '' then
    LenPathFN := LenPathFN + Length(AFileName)
  else
    LenPathFN := LenPathFN + Length(OriginPath) + Length(AFileName) + 1;
  Result := FileList.Count-1;
end;

function TClipCopy.getFileName(const Indx : Integer) : FNameStr;
var
  P : PDataFileToCopy;
begin
  Result := '';
  P := PDataFileToCopy(Item(Indx));
  if P <> nil then
    Result := P.FFileName;
end;

function TClipCopy.getFileSize(const Indx : Integer) : int64;
var
  P : PDataFileToCopy;
begin
  Result := 0;
  P := PDataFileToCopy(Item(Indx));
  if P <> nil then
    Result := P.SizeFile;
end;

function TClipCopy.getPathFileNameAndSize(const Indx : Integer;
                                          var DirFile, FName : FNameStr;
                                          var AFileSize : int64;
                                          var IsDuplicated : Boolean): Boolean;
var
  P    : PDataFileToCopy;
  Dir  : PathStr;
  Name : FNameStr;
  Ext  : longExtStr;
begin
  FName   := '';
  DirFile := '';
  AFileSize := 0;
  IsDuplicated := False;
  P := PDataFileToCopy(Item(Indx));
  Result := P <> nil;

  if Result then
  begin
    FName := P.FFileName;
    AFileSize := P.SizeFile;
    IsDuplicated := P.Duplicated;
    if OriginPath = '' then
    begin
      DRIVERS.FSplit(FName, Dir, Name, Ext);
      DirFile := Dir;
      FName   := Name + Ext;
    end
    else begin
      DirFile := OriginPath;
    end;
  end;
end;

function TClipCopy.getPathFileNameAndSize(PData : PVObject;
                                          var DirFile, FName : FNameStr;
                                          var AFileSize : int64;
                                          var IsDuplicated : Boolean): Boolean;
var
  Indx : Integer;
begin
  FName   := '';
  DirFile := '';
  AFileSize := 0;
  IsDuplicated := False;
  Result := (FileList <> nil) and (FileList.Count > 0);
  if Result then
  begin
    Indx := FileList.IndexOf(PData);
    Result := (Indx > -1) and (Indx < FileList.Count);
    if Result then
      Result := getPathFileNameAndSize(Indx, DirFile, FName, AFileSize, IsDuplicated);
  end;
end;

function TClipCopy.CreateBuffWinClpBrd(var SizeBuf : Integer) : PAnsiChar;
var
  I : Integer;
  L : Byte;
  P : PDataFileToCopy;
  B : PByte;
  FN: PathStr;
begin
  Result := nil;
  SizeBuf:= Self.LenPathFN + FileList.Count + 2;
  if SizeBuf > FileList.Count + 2 then
  begin
    Memory.NewBuffer(Pointer(Result), SizeBuf);
    B := PByte(Result);
    for I:=0 to FileList.Count-1 do
    begin
      P := FileList.At(I);
      if OriginPath <> '' then
        FN := OriginPath + '\' + P.FFileName
      else
        FN := P.FFileName;

      if IsENabledConvertANSIFileNameToOEMPage then
        ConvertOEMPAGEToAnsi(@FN[1], Length(FN));              //convert to ansi

      L := Length(FN);
      Move(FN[1], B^, L);
      Inc(B, L+1);
    end;
  end;
end;

function TClipCopy.Item(const Indx : Integer) : PVObject;
begin
  Result := nil;
  if (FileList <> nil) and (Indx > -1) and (Indx < FileList.Count) then
    Result := FileList.At(Indx);
end;

function TClipCopy.IfDuplicated(AFileName : FNameStr) : Boolean;
var
  Dir1, Dir2 : PathStr;
  FN1, FN2   : FNameStr;
  Ext1, Ext2 : longExtStr;
  I : Integer;
  P : PDataFileToCopy;
begin
  Result := False;
  DRIVERS.FSplit(AFileName, Dir1, FN1, Ext1);
  FN1 := FN1 + Ext1;
  FN1 := DRIVERS.strUpper(FN1);
  for I:=0 to FileList.Count-1 do
  begin
    P := FileList.At(I);
    DRIVERS.FSplit(P.FFileName, Dir2, FN2, Ext2);
    FN2 := FN2 + Ext2;
    FN2 := DRIVERS.strUpper(FN2);
    Result := FN1 = FN2;
    if Result then
      Break;
  end;
end;

{ TOWPDlg }

constructor TOWPDlg.Init(pOWP : POverWriteProtection; ATarg : FNameStr);
var
  R   : TRect;
  FN  : longNameStr;
  Msg : shortString;
  Res : shortString;
  L   : NativeInt;
  Cntl: PView;
begin
  R.Assign(0, 0, 55, 11);
  inherited Init(R, 'Over Write Protection');
  Options := Options or ofCentered;
  Flags   := Flags and (not wfClose);
  OWP := pOWP;
  TargFile := ATarg;

  FN := getLastPathOfPathFile(TargFile);
  if IsENabledConvertANSIFileNameToOEMPage then
    ConvertOEMPAGEToAnsi(@FN[1], Length(FN));

  Msg := GetRezString(sOverWriteProt);
  L := nativeInt(@FN);
  DRIVERS.FormatStr(Res, Msg, L);

  R.Assign(2, 2, 54, 6);
  Cntl := TStaticText.Init(R, Res);
  Insert(Cntl);

  R.Assign(2, 8, 10, 10);
  Cntl := TButton.Init(R, '~S~kip', cmSkip, bfBroadcast);
  Insert(Cntl);

  R.Assign(26, 8, 37, 10);
  Cntl := TButton.Init(R, '~R~ewrite', cmOverWrite, bfBroadcast);
  Insert(Cntl);

  R.Assign(38, 8, 53, 10);
  Cntl := TButton.Init(R, 'Re~W~rite All', cmOverWriteAll, bfBroadcast);
  Insert(Cntl);

  R.Assign(11, 8, 23, 10);
  Cntl := TButton.Init(R, 'S~k~ip All', cmSkipAll, bfBroadcast);
  Insert(Cntl);
end;

procedure TOWPDlg.HandleEvent(var Event : TEvent);
begin
  inherited HandleEvent(Event);
  if (Event.What = evBroadcast) then
  begin
    if ProcessButton(Event.Command) then
    begin
      Event.What := evCommand;
      Event.Command := cmCancel;
      Event.InfoPtr := Pointer(Self);
      PutEvent(Event);
      ClearEvent(Event);
    end;
  end;
  if (Event.What = evCommand) then
  begin
    if Event.Command = cmCancel then
    begin
      Event.Command := Event.Command;
    end;
  end;
end;

function TOWPDlg.ProcessButton(CMD : Word) : Boolean;
begin
  Result := True;
  case CMD of
    cmSkip:
      begin
        OWP^ := owp_skip;
      end;
    cmSkipAll:
      begin
        OWP^ := owp_skipall;
      end;
    cmOverWrite:
      begin
        OWP^ := owp_overwrite;
      end;
    cmOverWriteAll:
      begin
        OWP^ := owp_overwriteall;
      end
    else begin
      Result := False;
    end;
  end;
end;


initialization
  GlbClipCopy := nil;

finalization
  if GlbClipCopy <> nil then
    GlbClipCopy.Done;

end.
