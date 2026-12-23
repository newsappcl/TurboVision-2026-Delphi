// WINDOWS CLIPBOARD TO TV
unit winclpb;

interface

uses System.SysUtils, Winapi.Windows, Winapi.Messages, Winapi.ShellAPI,
     Winapi.ShlObj, Objects, Drivers, Memory, MsgBox;

type
  TWinTVClpb = class;

  PWinTVClpb = TWinTVClpb;

  TWinTVClpb = class(TVObject)
  private
    FOpenRefCount: Integer;
    FClipboardWindow: HWND;
    FAllocated: Boolean;
    FEmptied: Boolean;
    FTVClipBoard : TVObject;
    FTVClpbWin : HWND;
    procedure Adding;
    procedure SetBuffer(Format: Word; var Buffer; Size: Integer);
  protected
    function MainWndProc(AWin: HWND; var Msg : TMessage) : NativeInt;
  public
    constructor Init; reintroduce;
    destructor Done; override;
    function OpenWinClpbRefCount : Integer;
    procedure Open; virtual;
    procedure Close; virtual;
    procedure Clear; virtual;
    function GetTextBuf(Buffer: PAnsiChar; BufSize: Integer;
                        const CanCovertChar : Boolean = True): Integer; overload;
    function GetTextBuf(var BufSize : Integer;
                        const CanCovertChar : Boolean = True) : PAnsiChar; overload;
    procedure SetTextBuf(Buffer: PAnsiChar; Size : Integer;
                         const CanCovertChar : Boolean = True); overload;
    procedure SetTextBuf(Buffer: PAnsiChar; Ofs, Size : Integer;
                         const CanCovertChar : Boolean = True); overload;
    procedure SetAsListFile(BufListFile: PAnsiChar; Size : Integer);

    function GetClipboardWindow: HWND;
    function GetFormatCount: Integer;
    function GetFormats(Index: Integer): Word;
    function GetAsHandle(Format: Word): THandle;
    function HasFormat(Format: Word): Boolean;
    function GetAsText(const CanCovertChar : Boolean = True): shortstring;
    procedure ForEachGetAsFile(AProcFarAddr: Pointer; DataTest: Pointer);
    procedure SetAsText(const Value: shortstring; const CanCovertChar : Boolean = True);
    procedure SetTVClipboard(AClpb : TVObject);
  end;

function WinClipboard: TWinTVClpb;
function SetWinClipboard(NewClipboard: TWinTVClpb): TWinTVClpb;

procedure SetClipWin(const AClipWin : TWinTVClpb);
function GetClipWin : TWinTVClpb;

implementation

uses Views, App;//, Editors;

const
  sExceopt1 = 'Failed to open Windows clipboard: ';
  sExceopt2 = 'Failed to request memory for the clipboard buffer.';
  sExceopt3 = 'Failed to obtain global memory handle';
  sExceopt4 = 'Failed to set buffer data in the clipboard';
  sExceopt5 = 'Invalid buffer offset (or size)';
  sExceopt6 = 'WndProc Exception';

var
  FClipboard: TWinTVClpb;
  FWinError : shortString;
  FClpbWin : PWinTVClpb = nil;


procedure DefClipBoardError(Error : Integer);
const
  sPredicado : shortString = 'Clipboard Error: ';
begin
  case Error of
    1: MsgBox.MessageBox(sPredicado + sExceopt1 + ' -> ' + FWinError, nil, mfError + mfOkButton);
    2: MsgBox.MessageBox(sPredicado + sExceopt2, nil, mfError + mfOkButton);
    3: MsgBox.MessageBox(sPredicado + sExceopt3, nil, mfError + mfOkButton);
    4: MsgBox.MessageBox(sPredicado + sExceopt4 + ' -> ' + FWinError, nil, mfError + mfOkButton);
    5: MsgBox.MessageBox(sPredicado + sExceopt5, nil, mfError + mfOkButton);
    6: MsgBox.MessageBox(sPredicado + sExceopt6 + ' -> ' + FWinError, nil, mfError + mfOkButton);
  else
    MsgBox.MessageBox('Unknown ClipBoard error message.', nil, mfError + mfOkButton);
  end;
end;

function WinClipboard: TWinTVClpb;
begin
  if FClipboard = nil then
    FClipboard := TWinTVClpb.Init;
  Result := FClipboard;
end;

function SetWinClipboard(NewClipboard: TWinTVClpb): TWinTVClpb;
begin
  Result := FClipboard;
  if FClipboard <> nil then
    FClipboard.Done;
  FClipboard := NewClipboard;
end;

procedure SetClipWin(const AClipWin : TWinTVClpb);
begin
  if FClpbWin = nil then
    FClpbWin := AClipWin;
end;

function GetClipWin : TWinTVClpb;
begin
  Result := FClpbWin;
end;


procedure TWinTVClpb.Adding;
begin
  if (FOpenRefCount <> 0) and not FEmptied then
  begin
    Clear;
    FEmptied := True;
  end;
end;

procedure TWinTVClpb.SetBuffer(Format: Word; var Buffer; Size: Integer);
var
  DataPtr: Pointer;
  Data: THandle;
  winError: DWord;
begin
  Open;
  try
    NewBuffer(DataPtr, Size, True, True);
    if DataPtr <> nil then
    begin
      try
        Data := GetMemGlobalHandle(DataPtr);
        if Data <> 0 then
        begin
          Move(Buffer, DataPtr^, Size);
          Adding;
          GlobalUnLock(Data);
          if SetClipboardData(Format, Data) = 0 then
          begin
            FWinError := '';
            winError := GetLastError;
            if winError <> 0 then
              FWinError := shortString(GetWindowErrorString(winError));
            DefClipBoardError(4);
          end;
          GlobalLock(Data);
        end
        else begin
          DefClipBoardError(3);
        end;
      finally
        DisposeBuffer(DataPtr);
      end;
    end
    else begin
      DefClipBoardError(2);
    end;
  finally
    Close;
  end;
end;

function TWinTVClpb.MainWndProc(AWin: HWND; var Msg : TMessage) : NativeInt;
var
  OwnerWnd : HWND;
begin
  try
    Result := 0;
    if Msg.Msg = WM_CLIPBOARDUPDATE then
    begin
      OwnerWnd := GetClipboardOwner;
      if OwnerWnd <> 0 then
      begin
        if (FTVClipBoard <> nil) then
        begin
          if OwnerWnd <> FTVClpbWin then
          begin
            message(App.Application, evBroadCast, vmWinClpBrd, FTVClipBoard);
            Result := 1;
          end;
        end;
      end
      else begin
        if FClipboard <> nil then
        begin
          if FClipboard.FClipboardWindow <> 0 then
          begin
            TView(FTVClipBoard).UpdateClipboardWin;
            Result := 1;
          end;
        end;
      end;
    end;
    if Result = 0 then
      Result := DefWindowProc(AWin, Msg.Msg, Msg.wParam, Msg.lParam)
    else
      Result := 0;
  except
    on E:Exception do
    begin
      Result := -1;
      FWinError := shortString(E.Message);
      DefClipBoardError(6);
    end;
  end;
end;

constructor TWinTVClpb.Init;
begin
  inherited Init;
  FOpenRefCount:= 0;
  FClipboardWindow:= 0;
  FAllocated:= False;
  FEmptied:= True;
  FTVClipBoard := nil;
  FTVClpbWin:= 0;
end;

destructor TWinTVClpb.Done;
begin
  SetTVClipboard(nil);
  inherited Done;
end;

function TWinTVClpb.OpenWinClpbRefCount : Integer;
begin
  Result := FOpenRefCount;
end;

procedure TWinTVClpb.Open;
var
  isOpen : Boolean;
  winError : DWORD;
begin
  isOpen := False;
  if FOpenRefCount = 0 then
  begin
    if FClipboardWindow = 0 then
      FClipboardWindow := DRIVERS.TVAllocateHWnd(Self, MainWndProc);

    //FClipboardWindow := DRIVERS.GetDriveWinHandle;

    FAllocated := FClipboardWindow <> 0;
    if FAllocated then
      isOpen := OpenClipboard(FClipboardWindow);

    if not isOpen then
    begin
      FWinError := '';
      winError := GetLastError;
      if winError <> 0 then
        FWinError := shortString(GetWindowErrorString(winError));
      DefClipBoardError(1);
    end ;
    FEmptied := False;
  end;
  Inc(FOpenRefCount);
end;

procedure TWinTVClpb.Close;
begin
  if FOpenRefCount = 0 then
    Exit;
  Dec(FOpenRefCount);
  if FOpenRefCount = 0 then
  begin
    CloseClipboard;
    if FAllocated then
      DRIVERS.TVDeallocateHWnd(FClipboardWindow);
    FAllocated := False;
    FClipboardWindow := 0;
  end;
end;

procedure TWinTVClpb.Clear;
begin
  Open;
  try
    EmptyClipboard;
  finally
    Close;
  end;
end;

function TWinTVClpb.GetTextBuf(Buffer: PAnsiChar; BufSize: Integer;
                               const CanCovertChar : Boolean = True): Integer;
var
  Data: THandle;
  P : Pointer;
begin
  Result := 0;
  Open;
  try
    Data := GetClipboardData(CF_TEXT);
    if Data <> 0 then
    begin
      P := GlobalLock(Data);
      Move(P^, Buffer^, BufSize-1);
      if (CONVERT_STRINGS_TO_OEMPAGE) and (CanCovertChar) then
        ConvertAnsiToOEMPAGE(Buffer, BufSize);
      GlobalUnLock(Data);
    end;
  finally
    Close;
  end;
end;

function TWinTVClpb.GetTextBuf(var BufSize : Integer;
                               const CanCovertChar : Boolean = True) : PAnsiChar;
var
  Data: THandle;
  P   : Pointer;
begin
  Result := nil;
  Open;
  try
    Data := GetClipboardData(CF_TEXT);
    if Data <> 0 then
    begin
      BufSize := winapi.windows.GlobalSize(Data);
      if BufSize > 0 then
      begin
        P := GlobalLock(Data);
        try
          Memory.NewBuffer(Pointer(Result), BufSize);
          Move(P^, Result^, BufSize-1);
          if (CONVERT_STRINGS_TO_OEMPAGE) and (CanCovertChar) then
            ConvertAnsiToOEMPAGE(Result, BufSize);
        finally
          GlobalUnLock(Data);
        end;
      end;
    end;
  finally
    Close;
  end;
end;


procedure TWinTVClpb.SetTextBuf(Buffer: PAnsiChar; Size : Integer;
                                const CanCovertChar : Boolean = True);
var
  P : Pointer;
begin
  if Size < 1 then Exit;
  Memory.NewBuffer(P, Size);
  try
    if P <> nil then
    begin
      Move(Buffer^, P^, Size);
      if (CONVERT_STRINGS_TO_OEMPAGE) and (CanCovertChar) then
        ConvertOEMPAGEToAnsi(P, Size);
      SetBuffer(CF_TEXT, P^, Size);
    end
    else begin
      DefClipBoardError(2);
    end;
  finally
    Memory.DisposeBuffer(P);
  end;
end;

procedure TWinTVClpb.SetTextBuf(Buffer: PAnsiChar; Ofs, Size : Integer;
                                const CanCovertChar : Boolean = True);
var
  P : PAnsiChar;
begin
  if (ofs > -1) and (Size > 0) then
  begin
    P := Buffer;
    Inc(P, Ofs);
    SetTextBuf(P, Size, CanCovertChar);
  end
  else
    DefClipBoardError(5);
end;

procedure TWinTVClpb.SetAsListFile(BufListFile: PAnsiChar; Size : Integer);
var
  DropFiles: PDropFiles;
  SizeDP   : Integer;
  Pofs     : PAnsiChar;
begin
  if (BufListFile <> nil) and (Size > 0) then
  begin
    SizeDP := SizeOf(TDropFiles);
    Memory.NewBuffer(Pointer(DropFiles), SizeDP); //retorna puntero ZEROBYTES
    DropFiles^.pFiles := SizeDP; //los archivos comienzan luego del encabezado

    Memory.SetBufferSize(Pointer(BufListFile), Size + SizeDP);
    Pofs := BufListFile;
    Inc(Pofs, SizeDP);
    System.Move(BufListFile^, Pofs^, Size);
    System.Move(DropFiles^, BufListFile^, SizeDP);

    Self.SetBuffer(CF_HDROP, BufListFile^, Size + SizeDP);

    Memory.DisposeBuffer(Pointer(DropFiles));
  end;
end;


function TWinTVClpb.GetClipboardWindow: HWND;
begin
  if FClipboardWindow = 0 then
    Open;
  Result := FClipboardWindow;
end;

function TWinTVClpb.GetFormatCount: Integer;
begin
  Result := CountClipboardFormats;
end;

function TWinTVClpb.GetFormats(Index: Integer): Word;
begin
  Result := 0;
  Open;
  try
    Result := EnumClipboardFormats(Result);
    while Index > 0 do
    begin
      Dec(Index);
      Result := EnumClipboardFormats(Result);
    end;
  finally
    Close;
  end;
end;

function TWinTVClpb.GetAsHandle(Format: Word): THandle;
begin
  Open;
  try
    Result := GetClipboardData(Format);
  finally
    Close;
  end;
end;

function TWinTVClpb.HasFormat(Format: Word): Boolean;
begin
  Result := IsClipboardFormatAvailable(Format);
end;

function TWinTVClpb.GetAsText(const CanCovertChar : Boolean = True): shortstring;
var
  Data: THandle;
  Len : NativeInt;
  L   : Byte;
  P   : Pointer;
begin
  Result := '';
  Open;
  Data := GetClipboardData(CF_TEXT);
  try
    if Data <> 0 then
    begin
      Len := winapi.Windows.GlobalSize(Data);
      if Len > 255 then
        L := 255
      else
        L := Len;
      P := GlobalLock(Data);
      if (CONVERT_STRINGS_TO_OEMPAGE) and (CanCovertChar) then
        ConvertAnsiToOEMPAGE(P, L);
      Move(P^, Result[1], L);
      Result[0] := AnsiChar(L);
    end;
  finally
    if Data <> 0 then
      GlobalUnlock(Data);
    Close;
  end;
end;

procedure TWinTVClpb.ForEachGetAsFile(AProcFarAddr: Pointer; DataTest: Pointer);
var
  ProcFar: TProcFarTest;
  Data   : THandle;
  Len    : Integer;
  I      : Integer;
  FCount : Integer;
  Drop   : HDROP;
  ansiBuf: array[0..MAX_PATH] of ansiChar;
  PS     : PString;
begin
  if (not HasFormat(CF_HDROP)) or (AProcFarAddr = nil) or (DataTest = nil) then Exit;
  Open;
  ProcFar:= TProcFarTest(AProcFarAddr);
  PS     := PString(DataTest);
  Data   := GetClipboardData(CF_HDROP);
  try
    if Data <> 0 then
    begin
      //Len    := winapi.Windows.GlobalSize(Data);
      Drop   := HDROP(GlobalLock(Data));
      FCount := DragQueryFileA(Drop, $FFFFFFFF, nil, 0);
      for I:=0 to FCount-1 do
      begin
        Len := DragQueryFileA(Drop, I, ansiBuf, MAX_PATH);
        if (Len > 0) and (Len < SizeOf(FNameStr)) then
        begin
          PS^[0] := ansichar(TDWORD(Len).DWordLo.WordLo);
          Move(ansiBuf[0], PS^[1], Len);
          ProcFar(Self, PS);
        end;
      end;
    end;
  finally
    if Data <> 0 then
      GlobalUnlock(Data);
    Close;
  end;
end;

procedure TWinTVClpb.SetAsText(const Value: shortstring; const CanCovertChar : Boolean = True);
var
  P : Pointer;
  L : Byte;
begin
  L := Length(Value);
  if L > 0 then
  begin
    Memory.NewBuffer(P, L+1);
    if P <> nil then
    begin
      Move(Value[1], P^, L);
      if (CONVERT_STRINGS_TO_OEMPAGE) and (CanCovertChar) then
        ConvertOEMPAGEToAnsi(P, L);
      SetBuffer(CF_TEXT, P^, L+1);
      Memory.DisposeBuffer(P);
    end
    else begin
      DefClipBoardError(2);
    end;
  end;
end;

procedure TWinTVClpb.SetTVClipboard(AClpb : TVObject);
begin
  if FTVClipBoard <> nil then
  begin
    if FTVClpbWin <> 0 then
    begin
      winapi.Windows.RemoveClipboardFormatListener(FTVClpbWin);
      DRIVERS.TVDeallocateHWnd(FTVClpbWin);
    end;
    FTVClipBoard := nil;
    FTVClpbWin := 0;
  end;
  if AClpb <> nil then
  begin
    FTVClpbWin := DRIVERS.TVAllocateHWnd(Self, MainWndProc);
    if FTVClpbWin <> 0 then
    begin
      FTVClipBoard := AClpb;
      winapi.Windows.AddClipboardFormatListener(FTVClpbWin);
    end;
  end;
end;


initialization
  FClipboard := nil;

finalization
  if FClipboard <> nil then
    FClipboard.Done;
  if FClpbWin <> nil then
    FClpbWin.Done;

end.
