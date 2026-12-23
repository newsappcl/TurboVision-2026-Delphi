unit OSshell;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses
  Winapi.Windows,
  System.SysUtils,
  Objects,
  Drivers,
  Views,
  Dialogs,
  TextView;

type
  TSpecialCMD = (cmd_none, cmd_cls, cmd_exit, cmd_directory, cmd_drive);

  TPairDirDrive = record
    Drive: String;
    Directory : String;
  end;

  TOSShellEmulated = class;

  POSShellEmulated = TOSShellEmulated;

  TOSShellEmulated = class(TWindow)
  public
    Terminal: PTerminal;
    TermText: Text;
    InputLine: PInputLine;
    Prompt : PLabel;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure SizeLimits(var Min, Max: TPoint); override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Store(var S: TStream); override;
    procedure ExecuteOSCMD(const Command: shortString);
  private
    LastCmdData : Pointer;
    LastDir : shortString;
    OwnerDir : String;
    WorkDir : String;
    LastWorkDir : String;
    cmdHistory : PCollection;
    IndxHist : Integer;
    SelDriveDir : TArray<TPairDirDrive>;
    LastSpCmd : TSpecialCMD;
    procedure InitData;
    function ExecuteCMD(const Command: shortString) : Pointer;
    function ProcessOSCommand(const Command: shortString) : Pointer;
    function ProcessDirCommand(const Command: shortString) : Boolean;
    function ProcessChgDriveCommand(const Command: shortString) : Boolean;
    procedure ProcessHistory(const KeyCmd : Word);
    procedure CheckOwnerDrive;
    procedure CheckWorkDir;
    procedure PreservesDirAndDrive(ALastDrive, ALastDir : String);
    function GetLastWorkDir(SDrive: String): String;
    procedure ResetPrompt(const CurrentDir: shortString);
    function CheckCMD(const Command: shortString) : TSpecialCMD;
  end;

var
  GenericOSShell: POSShellEmulated;

implementation

uses Winapi.TlHelp32, App, Memory; //, Winapi.ShellAPI;

const
  ROSShellEmulated: TStreamRec = (
     ObjType: 9;
     VmtLink: 0; //Ofs(TypeOf(TTerminal)^);
     Load:    @TOSShellEmulated.Load;
     Store:   @TOSShellEmulated.Store;
     Next:    nil);


function CreateJobObject(lpJobAttributes: PSecurityAttributes; lpName: PChar): THandle; stdcall;
  external 'kernel32.dll' name 'CreateJobObjectW';

function AssignProcessToJobObject(hJob: THandle; hProcess: THandle): BOOL; stdcall;
  external 'kernel32.dll' name 'AssignProcessToJobObject';

function TerminateJobObject(hJob: THandle; uExitCode: UINT): BOOL; stdcall;
  external 'kernel32.dll' name 'TerminateJobObject';

{ --- HILO SECUNDARIO PARA SUCCIÓN DE BYTES SIN CONGELAR TV --- }
type
  PCMDThreadData = ^TCMDThreadData;
  TCMDThreadData = record
    OwnerView : PView;
    Command: shortString;
    TerminalPtr: TOSShellEmulated;
    ProcessID: DWORD;
    HandleID : THandle;
    JobHandle: THandle;
    EndProc : Boolean;
  end;

  TPipeResult = (Failure, Success, Broken);

function getLinesOfBuf(Buff : Pointer; SizeBuf : DWord;
                       Pcoll : PCollection;
                       var iFrom, iTo : Integer) : PCollection;
var
  S : shortString;
  P : PByte;
  iPos : DWord;
  bTemp: Boolean;
begin
  P := PByte(Buff);

  bTemp := CONVERT_STRINGS_TO_OEMPAGE;
  CONVERT_STRINGS_TO_OEMPAGE := FALSE;

  Result := PColl;
  iFrom := Result.Count;
  S := '';
  for iPos:=0 to SizeBuf-1 do
  begin
    if P^ = 10 then
    begin
      Result.Insert(TStringLine.Init(S + #10));
      S := '';
    end
    else if P^ <> 13 then
    begin
      S := S + OEMPAGEToansi(AnsiChar(P^));
      if Length(S) >= 254 then
      begin
        Result.Insert(TStringLine.Init(S + #10));
        S := '';
      end;
    end;
    Inc(P);
  end;
  if S <> '' then
    Result.Insert(TStringLine.Init(S));
  CONVERT_STRINGS_TO_OEMPAGE := bTemp;
  iTo := Result.Count;
end;

function RescatarProcesoIncompatible(Data: PCMDThreadData): Boolean;
var
  Snapshot: THandle;
  PE: TProcessEntry32;
  TargetPID: DWORD;
  ExeName: string;
begin
  Result := False;
  TargetPID := 0;
  Snapshot := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if Snapshot <> INVALID_HANDLE_VALUE then
  begin
    try
      PE.dwSize := SizeOf(TProcessEntry32);
      if Process32First(Snapshot, PE) then
      begin
        repeat
          if (PE.th32ParentProcessID = Data^.ProcessID) then
          begin
            ExeName := UpperCase(String(PE.szExeFile));
            if (ExeName <> 'CONHOST.EXE') and
               (ExeName <> 'CMD.EXE') and
               (ExeName <> 'CHCP.COM') then
            begin
              TargetPID := PE.th32ProcessID; // ¡Encontramos al culpable colgado! (ej: DRAGS.EXE)
              Break;
            end;
          end;
        until not Process32Next(Snapshot, PE);
      end;
    finally
      CloseHandle(Snapshot);
    end;
  end;
  if TargetPID <> 0 then
  begin
    DRIVERS.EXEC(Data^.Command, '');
    DosError := 0;
    {Winapi.ShellAPI.ShellExecute(0, 'open',
                                 PChar(String(Data^.Command)),
                                 nil, nil, SW_SHOWNORMAL);}

    if Data^.JobHandle <> 0 then
      TerminateJobObject(Data^.JobHandle, 5);

    Data^.EndProc := True;
    Result := True;
  end;
end;


function CMDExecutionThread(LPParameter: Pointer): DWORD; stdcall;
const
  BuffLen : Integer = 8192;
  MAXTIMESILENCE = 1000;
var
  Data: PCMDThreadData;
  StartupInfo: TStartupInfo;
  ProcessInfo: TProcessInformation;
  SecurityAttrs: TSecurityAttributes;
  ReadPipe, WritePipe: THandle;

  Buffer: Pointer;

  BytesRead: Integer;
  FullCommand: shortString;

  psTrColl : PCollection;
  J: Integer;
  iFrom, iTo : Integer;
  sDir : shortString;

  TotalSilenceTime: DWORD;
  AvailableBytes: DWORD;
  Intentos : Integer;
  S : String;
begin
  Result := 0;
  Data := PCMDThreadData(LPParameter);
  if (Data = nil) or (Data^.TerminalPtr = nil) then Exit;

  SecurityAttrs.nLength := SizeOf(TSecurityAttributes);
  SecurityAttrs.bInheritHandle := True;
  SecurityAttrs.lpSecurityDescriptor := nil;

  if not Winapi.Windows.CreatePipe(ReadPipe, WritePipe, @SecurityAttrs, BuffLen) then
  begin
    Memory.DisposeBuffer(Pointer(Data));
    Exit;
  end;

  FillChar(StartupInfo, SizeOf(TStartupInfo), 0);
  StartupInfo.cb := SizeOf(TStartupInfo);
  StartupInfo.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
  StartupInfo.wShowWindow := SW_HIDE;
  StartupInfo.hStdOutput := WritePipe;
  StartupInfo.hStdError := WritePipe;

  { Forzamos a cmd.exe a procesar el comando y cerrarse (/c) }
  FullCommand := 'cmd.exe /c ' + Data^.Command;

  if Winapi.Windows.CreateProcess(
       nil,
       PChar(String(FullCommand)),
       nil,
       nil,
       True,
       CREATE_NEW_CONSOLE,
       nil,
       nil,
       StartupInfo,
       ProcessInfo
     ) then
  begin
    Data^.ProcessID := ProcessInfo.dwProcessId;
    Data^.HandleID := ProcessInfo.hProcess;
    Data^.EndProc := False;

    Data^.JobHandle := CreateJobObject(nil, nil);
    if Data^.JobHandle <> 0 then
    begin
      // Asignamos de forma obligatoria el cmd.exe recién creado dentro de este Job
      AssignProcessToJobObject(Data^.JobHandle, ProcessInfo.hProcess);
    end;


    Winapi.Windows.CloseHandle(WritePipe);
    WritePipe := 0;
    Memory.NewBuffer(Buffer, BuffLen);
    psTrColl := TCollection.Init(50, 10);

    TotalSilenceTime:= 0;
    //BytesRead := 0;
    Intentos := 0;
    AvailableBytes := 0;
    repeat
      if PeekNamedPipe(ReadPipe, nil, 0, nil, @AvailableBytes, nil) then
      begin
        if AvailableBytes > 0 then
        begin
          Intentos := 3;
          TotalSilenceTime := 0;
          FillChar(Buffer^, BuffLen, 0);
          BytesRead := System.SysUtils.FileRead(ReadPipe, Buffer^, BuffLen);
          if (BytesRead > 0) then
          begin
            Intentos := 0;
            if (BytesRead = 1) and (PByte(Buffer)^ = 12) then  //cls cmd executed
            begin

            end
            else begin
              Data^.TerminalPtr.Terminal.FCircBuf.addBuf(Buffer, BytesRead);
              psTrColl := getLinesOfBuf(Buffer, BytesRead, psTrColl, iFrom, iTo);
              for J:=iFrom to iTo-1 do
              begin
                Write(Data^.TerminalPtr.TermText, PStringLine(psTrColl.At(J)).Line);
                objects.WaitTime(5);
                if Data^.EndProc then
                  Break;
              end;
            end;
          end;
        end
        else begin
          Inc(Intentos);
          if Intentos > 3 then
          begin
            BytesRead := 1;
            objects.WaitTime(100);
            Inc(TotalSilenceTime, 100);
            if (TotalSilenceTime >= MAXTIMESILENCE) and (Data^.ProcessID <> 0) then
            begin
              RescatarProcesoIncompatible(Data);
              BytesRead := 0;
            end;
          end
          else begin
            BytesRead := 1;
            objects.WaitTime(100);
          end;
        end;
      end
      else begin
        if Intentos < 3 then
        begin
          BytesRead := 1;
          objects.WaitTime(100);
          Inc(TotalSilenceTime, 100);
          if (TotalSilenceTime >= MAXTIMESILENCE) and (Data^.ProcessID <> 0) then
          begin
            BytesRead := 0;
            RescatarProcesoIncompatible(Data);
          end;
        end
        else
          BytesRead := 0;
      end;
    until (BytesRead < 1) or (Data^.EndProc);

    sDir := '';
    if GetCurrentDirectory(255, PWideChar(Buffer)) > 0 then
    begin
      S := String(PWideChar(Buffer));
      if Length(S) > 255 then
        S := Copy(S, 1, 255);
      sDir := shortString(S);
    end;
    message(Data^.OwnerView, evCommand, cmCmdTerminate, @sDir);

    psTrColl.FreeAll;
    psTrColl.Done;

    if Data^.JobHandle <> 0 then
      Winapi.Windows.CloseHandle(Data^.JobHandle);

    Winapi.Windows.CloseHandle(ProcessInfo.hProcess);
    Winapi.Windows.CloseHandle(ProcessInfo.hThread);
    Memory.DisposeBuffer(Buffer);
  end;

  if ReadPipe <> 0 then Winapi.Windows.CloseHandle(ReadPipe);
  if WritePipe <> 0 then Winapi.Windows.CloseHandle(WritePipe);

  Memory.DisposeBuffer(Pointer(Data));
end;

{ ******************************************************* }
{ TOSShellEmulated Implementation                           }
{ ******************************************************* }

constructor TOSShellEmulated.Init(var Bounds: TRect; ATitle: TTitleStr);
var
  R: Objects.TRect;
  HScrollBar, VScrollBar: TScrollBar;
begin
  InitData;

  R.Copy(Bounds);
  inherited Init(R, ATitle, wnNoNumber);
  Options := Options or ofTileable;

  R.Grow(-1, -1);
  HScrollBar := StandardScrollBar(sbHorizontal or sbHandleKeyboard);
  Insert(HScrollBar);
  VScrollBar := StandardScrollBar(sbVertical or sbHandleKeyboard);
  Insert(VScrollBar);

  Dec(R.B.Y, 2);
  Terminal := TTerminal.Init(R, HScrollBar, VScrollBar, 16384); { 16KB de búfer circular }

  if Application.ValidView(Terminal) <> nil then
  begin
    Terminal.Options := Terminal.Options or ofFramed;
    AssignDevice(TermText, Terminal);
    Rewrite(TermText);
    Insert(Terminal);
  end;

  R.Assign(3, Size.Y - 2, Size.X - 2, Size.Y - 1);
  InputLine := TInputLine.Init(R, 128); //Máximo 128 caracteres de comando
  InputLine.DragMode := dmLimitAll;
  InputLine.GrowMode := gfGrowAll;
  Insert(InputLine);

  R.Assign(1, Size.Y - 2, 3, Size.Y - 1);
  Prompt := PLabel.Init(R, '>', InputLine);
  Insert(Prompt);
  Prompt.DragMode := dmLimitAll;
  Prompt.GrowMode := gfGrowAll;


  LastDir := ShortString(OwnerDir);
  ResetPrompt(LastDir);
  LastSpCmd := cmd_none;

  if GenericOSShell = nil then
    GenericOSShell := Self;

  Palette := wpCyanWindow;
end;

constructor TOSShellEmulated.Load(var S: TStream);
var
  I, Len : Integer;
begin
  inherited Load(S);

  GetSubViewPtr(S, Terminal);
  GetSubViewPtr(S, InputLine);
  GetSubViewPtr(S, Prompt);

  objects.StreamToString(S, LastDir);
  objects.StreamToString(S, OwnerDir);
  objects.StreamToString(S, WorkDir);
  objects.StreamToString(S, LastWorkDir);

  cmdHistory := PCollection(S.Get);
  S.Read(IndxHist, SizeOf(Integer));
  S.Read(Len, SizeOf(Integer));

  setLength(SelDriveDir, Len);
  for I:=0 to Len-1 do
  begin
    objects.StreamToString(S, SelDriveDir[I].Drive);
    objects.StreamToString(S, SelDriveDir[I].Directory);
  end;
  S.Read(LastSpCmd, SizeOf(Byte));

  if Application.ValidView(Terminal) <> nil then
  begin
    AssignDevice(TermText, Terminal);
    Rewrite(TermText);
  end;

  OwnerDir := System.SysUtils.GetCurrentDir;
  WorkDir  := OwnerDir;
  LastWorkDir := WorkDir;
  LastDir := ShortString(OwnerDir);

  ResetPrompt(LastDir);
  LastSpCmd := cmd_none;
end;

destructor TOSShellEmulated.Done;
begin
  {$I-} CloseFile(Self.TermText); {$I+}
  System.SysUtils.SetCurrentDir(OwnerDir);

  cmdHistory.FreeAll;
  cmdHistory.Done;
  if (GenericOSShell <> nil) and (GenericOSShell = Self) then
    GenericOSShell := nil;
  inherited Done;
end;

procedure TOSShellEmulated.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  if AState = sfSelected then
  begin
    if not Enable then
      System.SysUtils.SetCurrentDir(OwnerDir)
    else
      System.SysUtils.SetCurrentDir(WorkDir);
  end;
end;

procedure TOSShellEmulated.SizeLimits(var Min, Max: TPoint);
begin
  inherited SizeLimits(Min, Max);
  Inc(Min.X);
end;

procedure TOSShellEmulated.HandleEvent(var Event: DRIVERS.TEvent);
var
  LastEvent: DRIVERS.TEvent;
  P : PCMDThreadData;
begin
  LastEvent := Event;
  inherited HandleEvent(Event);
  case LastEvent.What of
    evCommand:
      begin
        case LastEvent.Command of
          cmResize, cmZoom:
            begin
              ResetPrompt(LastDir);
              InputLine.SetState(sfActive, True);
            end;
          cmClose:
            begin

            end;
          cmCmdTerminate:
            begin
              if LastEvent.InfoPtr <> nil then
                Self.ResetPrompt(PString(LastEvent.InfoPtr)^);
              InputLine.SetState(sfActive, True);
            end;
        end;
      end;
    evKeyDown:
      begin
        if (Current = InputLine) then
        begin
          case LastEvent.KeyCode of
            kbEnter:
              begin
                if (InputLine.GetDataInput <> '') then
                begin
                  InputLine.SetState(sfActive, False);
                  LastCmdData := ExecuteCMD(InputLine.GetDataInput);
                  if LastSpCmd = cmd_exit then
                    message(Self, evCommand, cmClose, nil)
                  else begin
                    InputLine.ChangeDataInput('');
                    InputLine.CurPos := 0;
                    InputLine.FirstPos := 0;
                    InputLine.SelStart := 0;
                    InputLine.SelEnd := 0;
                    InputLine.SetCursor(0, 0);
                  end;
                end
                else begin
                  Writeln(Self.TermText, '> ');
                end;
              end;
            kbCtrlC, kbCtrlZ:
              begin
                if not BufferIsNil(LastCmdData) then
                begin
                  P := PCMDThreadData(LastCmdData);
                  if P^.ProcessID <> 0 then
                  begin
                    if LastEvent.KeyCode = kbCtrlC then
                      Writeln(Self.TermText, '> ^C')
                    else
                      Writeln(Self.TermText, '> ^Z');
                    if (P^.JobHandle <> 0) then
                    begin
                      TerminateJobObject(P^.JobHandle, 5);
                      Writeln(Self.TermText, '> Command and sub-processes interrupted...');
                      P^.EndProc := True;
                    end
                    else if Winapi.Windows.TerminateProcess(P^.HandleID, 5) then
                    begin
                      Writeln(Self.TermText, '> Base command interrupted...');
                      P^.EndProc := True;
                    end;
                  end;
                end;
              end;
            kbF3, kbCtrlF3, kbUp, kbDown, kbESC: //kbEnd, kbHome, kbESC:
              begin
                if InputLine.GetState(sfActive) then
                  ProcessHistory(LastEvent.KeyCode);
              end;
          end;
        end;
      end;
    evBroadCast:
      begin
        case LastEvent.Command of
          vmWindowChanged:
            begin
              ResetPrompt(LastDir);
              InputLine.SetState(sfActive, True);
            end;
        end;
      end;
  end;
  ClearEvent(LastEvent);
end;

procedure TOSShellEmulated.Store(var S: TStream);
var
  OwnerSave: PGroup;
  I, Len   : Integer;
begin
  inherited Store(S);

  OwnerSave := OwnerGroup;
  OwnerGroup := Self;
  PutPeerViewPtr(S, Terminal);
  PutPeerViewPtr(S, InputLine);
  PutPeerViewPtr(S, Prompt);
  OwnerGroup := OwnerSave;

  objects.StringToStream(S, LastDir);
  objects.StringToStream(S, OwnerDir);
  objects.StringToStream(S, WorkDir);
  objects.StringToStream(S, LastWorkDir);

  S.Put(cmdHistory);
  S.Write(IndxHist, SizeOf(Integer));

  Len := Length(SelDriveDir);
  S.Write(Len, SizeOf(Integer));
  for I:=0 to Len-1 do
  begin
    objects.StringToStream(S, SelDriveDir[I].Drive);
    objects.StringToStream(S, SelDriveDir[I].Directory);
  end;
  S.Write(LastSpCmd, SizeOf(Byte));
end;

procedure TOSShellEmulated.ExecuteOSCMD(const Command: shortString);
var
  EVent : TEvent;
begin
  if Command <> '' then
  begin
    InputLine.ChangeDataInput(Command);
    InputLine.Select;
    ClearEvent(Event);
    Event.What := evKeyDown;     //We simulated an Enter key press
    Event.KeyCode := kbEnter;
    Self.PutEvent(Event);
  end;
end;

procedure TOSShellEmulated.InitData;
begin
  LastCmdData := nil;
  OwnerDir := System.SysUtils.GetCurrentDir;
  WorkDir  := OwnerDir;
  LastWorkDir := WorkDir;

  PreservesDirAndDrive('', LastWorkDir);

  cmdHistory := TCollection.Init(10, 5);
  IndxHist := -1;
end;

function TOSShellEmulated.ExecuteCMD(const Command: shortString) : Pointer;
var
  exeCMD : shortString;
begin
  Result := nil;
  if Command = '' then Exit;

  exeCMD := '> ' + Command;
  Writeln(SElf.TermText, exeCMD);

  LastSpCmd := CheckCMD(Command);
  cmdHistory.Insert(TStringLine.Init(Command));
  IndxHist := cmdHistory.Count-1;
  case LastSpCmd of
    cmd_none:
      begin
        Result := ProcessOSCommand(Command);
      end;
    cmd_cls:
      begin
        Self.Terminal.TerminalClear;
        Writeln(SElf.TermText, exeCMD);
        message(Self, evCommand, cmCmdTerminate, nil);
      end;
    cmd_exit:
      begin
        //Self.Close; para no generar desbordamiento lo maneja HandleEvent
      end;
    cmd_directory:
      begin
        if not ProcessDirCommand(Command) then
          Result := ProcessOSCommand(Command)
        else
          message(Self, evCommand, cmCmdTerminate, nil);
      end;
    cmd_drive:
      begin
        ProcessChgDriveCommand(Command);
        message(Self, evCommand, cmCmdTerminate, nil);
      end;
  end;
end;

function TOSShellEmulated.CheckCMD(const Command: shortString) : TSpecialCMD;
var
  upperCMD : shortString;
begin
  Result := cmd_none;
  upperCMD := shortString(UpperCase(String(Command)));
  if upperCMD = 'CLS' then
    Result := cmd_cls
  else if upperCMD = 'EXIT' then
    Result := cmd_exit
  else if (Copy(upperCMD, 1, 2) = 'CD') then
    Result := cmd_directory
  else if (Length(upperCMD) = 2) and (upperCMD[2] = ':') and (upperCMD[1] in ['A'..'Z']) then
    Result := cmd_drive;
end;

function TOSShellEmulated.ProcessOSCommand(const Command: shortString) : Pointer;
var
  ThreadData: PCMDThreadData;
  ThreadHandle: THandle;
  ThreadId: DWORD;
begin
  Memory.NewBuffer(Pointer(ThreadData), SizeOf(TCMDThreadData), True);
  ThreadData^.OwnerView := Self;
  ThreadData^.Command := Command;
  ThreadData^.TerminalPtr := Self; //Terminal;

  { Levantamos el proceso en paralelo por hardware para no congelar los menús de TV }
  ThreadHandle := Winapi.Windows.CreateThread(nil, 0, @CMDExecutionThread, ThreadData, 0, ThreadId);
  if ThreadHandle <> 0 then
    Winapi.Windows.CloseHandle(ThreadHandle);
  Result := ThreadData;
end;

function TOSShellEmulated.ProcessDirCommand(const Command: shortString) : Boolean;
var
  CmdUpper: string;
  TargetDir: string;
  wError : DWord;
  sError : String;
begin
  CmdUpper := Trim(UpperCase(String(Command)));

  Result := (CmdUpper = 'CD') or
            (Copy(CmdUpper, 1, 3) = 'CD ') or
            (Copy(CmdUpper, 1, 4) = 'CD..');

  if Result then
  begin
    if not (CmdUpper = 'CD') then
    begin
      if Copy(CmdUpper, 1, 4) = 'CD..' then
        TargetDir := '..'
      else
        TargetDir := Trim(Copy(String(Command), 4, MaxInt));

      if (Length(TargetDir) > 1) and (TargetDir[1] = '"')
                                 and (TargetDir[Length(TargetDir)] = '"') then
      begin
        TargetDir := Copy(TargetDir, 2, Length(TargetDir) - 2);
      end;

      if not System.SysUtils.SetCurrentDir(TargetDir) then
      begin
        wError := winapi.Windows.GetLastError;
        if wError > 0 then
        begin
          sError := '> ' + DRIVERS.GetWindowErrorString(wError);
          Writeln(SElf.TermText, shortString(sError));
        end;
      end
      else begin
        CheckWorkDir;
        SElf.ResetPrompt('');
      end;
    end;
  end;
end;

function TOSShellEmulated.ProcessChgDriveCommand(const Command: shortString) : Boolean;
var
  wError : DWord;
  sError : String;
begin
  Result := System.SysUtils.SetCurrentDir(String(Command));
  if not Result then
  begin
    wError := winapi.Windows.GetLastError;
    if wError > 0 then
    begin
      sError := '> ' + DRIVERS.GetWindowErrorString(wError);
      Writeln(SElf.TermText, shortString(sError));
    end;
  end
  else begin
    CheckOwnerDrive;
  end;
  Self.ResetPrompt('');
end;

procedure TOSShellEmulated.ProcessHistory(const KeyCmd : Word);
var
  L : Integer;
  isESC : Boolean;
begin
  isESC := KeyCmd = kbESC;
  L := cmdHistory.Count;
  if (L > 0) and (not isESC) then
  begin
    case KeyCmd of
      kbCtrlF3:
        begin
          IndxHist := L - 1;
        end;
      kbUp:
        begin
          if IndxHist < 0 then
            IndxHist := 0
          else
            Dec(IndxHist);
          if IndxHist < 0 then
            IndxHist := L-1;
        end;
      kbDown:
        begin
          if IndxHist < 0 then
            IndxHist := 0
          else
            Inc(IndxHist);
          if IndxHist >= L then
            IndxHist := 0;
        end;
      kbEnd:
        begin
          //IndxHist := L-1;
        end;
      kbHome:
        begin
          //IndxHist := 0;
        end;
    end;
    InputLine.ChangeDataInput(PStringLine(cmdHistory.At(IndxHist)).Line);
    InputLine.CurPos := Length(InputLine.GetDataInput);
  end
  else if isEsc then
  begin
    InputLine.ChangeDataInput('');
    InputLine.CurPos := Length(InputLine.GetDataInput);
  end;
end;

procedure TOSShellEmulated.CheckOwnerDrive;
var
  ActualDir : String;
  ActualDrive: String;
  LastDir : String;
begin
  ActualDir := System.SysUtils.GetCurrentDir;
  ActualDrive := Copy(ActualDir, 1, 2);
  LastDir := GetLastWorkDir(ActualDrive);
  if LastDir = '' then
  begin
    PreservesDirAndDrive(ActualDrive, ActualDir);
    Self.LastWorkDir := ActualDir;
  end
  else begin
    Self.LastWorkDir := LastDir;
    System.SysUtils.SetCurrentDir(Self.LastWorkDir);
  end;
end;

procedure TOSShellEmulated.CheckWorkDir;
var
  ActualDir : String;
  ActualDrive: String;
begin
  ActualDir := System.SysUtils.GetCurrentDir;
  ActualDrive := Copy(ActualDir, 1, 2);

  Self.PreservesDirAndDrive(ActualDrive, ActualDir);
  Self.LastWorkDir := ActualDir;
end;

function TOSShellEmulated.GetLastWorkDir(SDrive: String): String;
var
  I, Len : Integer;
begin
  Result := '';
  if SDrive = '' then Exit;

  Len := Length(SelDriveDir);
  for I:=0 to Len-1 do
  begin
    if SelDriveDir[I].Drive = SDrive then
    begin
      Result := SelDriveDir[I].Directory;
      Exit;
    end;
  end;
end;

procedure TOSShellEmulated.PreservesDirAndDrive(ALastDrive, ALastDir : String);
var
  I, Len : Integer;
begin
  if ALastDrive = '' then
  begin
    if (Length(ALastDir) > 2)  then
    begin
      ALastDrive := Copy(ALastDir, 1, 2);
    end
    else Exit;
  end;

  Len := Length(SelDriveDir);
  for I:=0 to Len-1 do
  begin
    if SelDriveDir[I].Drive = ALastDrive then
    begin
      SelDriveDir[I].Directory := ALastDir;
      Exit;
    end;
  end;
  setLength(SelDriveDir, Len+1);
  SelDriveDir[Len].Drive := ALastDrive;
  SelDriveDir[Len].Directory := ALastDir;
end;

procedure TOSShellEmulated.ResetPrompt(const CurrentDir: shortString);
var
  PromptStr: shortString;
  sDir : shortString;
  L : Integer;
  R : objects.TRect;
begin
  LastDir := CurrentDir;
  if CurrentDir <> '' then
    sDir := CurrentDir
  else begin
    WorkDir := System.SysUtils.GetCurrentDir;
    sDir := ShortString(WorkDir);
    LastDir := sDir;
  end;

  L := Length(sDir);
  if L > ((Self.Size.X*3) div 4) - 1 then
  begin
    L := ((Self.Size.X*3) div 4) - 1;
    if L-3 > 3 then
    begin
      sDir := DRIVERS.TextEllipsis(sDir, L-3, TTextEllipsis.TE_Path);
      L := Length(sDir);
    end;
  end;

  PromptStr := sDir + '>';
  if Prompt <> nil then
  begin
    R.Assign(1, Size.Y - 2, L + 3, Size.Y - 1);
    Prompt.SetBounds(R);
    Prompt.SetText(PromptStr);
  end;

  if InputLine <> nil then
  begin
    R.Assign(L + 3, Size.Y - 2, Size.X - 1, Size.Y - 1);
    InputLine.SetBounds(R);
    InputLine.ChangeDataInput('');
    InputLine.Select;
    InputLine.ShowCursor;
  end;
end;


procedure RegisterOSshell;
begin
  ROSShellEmulated.VmtLink := NativeInt(TOSShellEmulated);
  RegisterType(ROSShellEmulated);
end;

initialization
  GenericOSShell := nil;
  RegisterOSshell;

end.

