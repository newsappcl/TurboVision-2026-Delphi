{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Turbo Vision Unit                               }
{                                                       }
{       Copyright (c) 1992 Borland International        }
{                                                       }
{*******************************************************}

unit DRIVERS;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}


interface

uses Winapi.Messages, Winapi.Windows, System.SysUtils, Objects;

{ Constantes de eventos, máscaras y códigos de teclado (ver) }
{ ******** EVENT MANAGER ******** }
const

{ Event codes }

  evMouseDown = $0001;
  evMouseUp   = $0002;
  evMouseMove = $0004;
  evMouseAuto = $0008;
  evKeyDown   = $0010;
  evCommand   = $0100;
  evBroadcast = $0200;
  evFocus     = $0400;
  evRestoring = $0800;

{ Event masks }

  evNothing   = $0000;
  evMouse     = $000F;
  evKeyboard  = $0010;
  evMessage   = $FF00;

{ Extended key codes }

  kbEsc       = $011B;  kbAltSpace  = $0200;  kbCtrlIns   = $0400;
  kbShiftIns  = $0500;  kbCtrlDel   = $0600;  kbShiftDel  = $0700;
  kbBack      = $0E08;  kbCtrlBack  = $0E7F;  kbShiftTab  = $0F00;
  kbTab       = $0F09;  kbAltQ      = $1000;  kbAltW      = $1100;
  kbAltE      = $1200;  kbAltR      = $1300;  kbAltT      = $1400;
  kbAltY      = $1500;  kbAltU      = $1600;  kbAltI      = $1700;
  kbAltO      = $1800;  kbAltP      = $1900;  kbCtrlEnter = $1C0A;
  kbEnter     = $1C0D;  kbAltA      = $1E00;  kbAltS      = $1F00;
  kbAltD      = $2000;  kbAltF      = $2100;  kbAltG      = $2200;
  kbAltH      = $2300;  kbAltJ      = $2400;  kbAltK      = $2500;
  kbAltL      = $2600;  kbAltZ      = $2C00;  kbAltX      = $2D00;
  kbAltC      = $2E00;  kbAltV      = $2F00;  kbAltB      = $3000;
  kbAltN      = $3100;  kbAltM      = $3200;  kbF1        = $3B00;
  kbF2        = $3C00;  kbF3        = $3D00;  kbF4        = $3E00;
  kbF5        = $3F00;  kbF6        = $4000;  kbF7        = $4100;
  kbF8        = $4200;  kbF9        = $4300;  kbF10       = $4400;
  kbF11       = $5700;  kbF12       = $5800;
  kbHome      = $4700;  kbUp        = $4800;  kbPgUp      = $4900;
  kbGrayMinus = $4A2D;  kbLeft      = $4B00;  kbRight     = $4D00;
  kbGrayPlus  = $4E2B;  kbEnd       = $4F00;  kbDown      = $5000;
  kbPgDn      = $5100;  kbIns       = $5200;  kbDel       = $5300;
  kbShiftF1   = $5400;  kbShiftF2   = $5500;  kbShiftF3   = $5600;
  kbShiftF4   = $5700;  kbShiftF5   = $5800;  kbShiftF6   = $5900;
  kbShiftF7   = $5A00;  kbShiftF8   = $5B00;  kbShiftF9   = $5C00;
  kbShiftF10  = $5D00;  kbShiftF11  = $7A01;  kbShiftF12  = $7A02;

  kbCtrlF1    = $5E00;  kbCtrlF2    = $5F00;
  kbCtrlF3    = $6000;  kbCtrlF4    = $6100;  kbCtrlF5    = $6200;
  kbCtrlF6    = $6300;  kbCtrlF7    = $6400;  kbCtrlF8    = $6500;
  kbCtrlF9    = $6600;  kbCtrlF10   = $6700;  kbAltF1     = $6800;
  kbAltF2     = $6900;  kbAltF3     = $6A00;  kbAltF4     = $6B00;
  kbAltF5     = $6C00;  kbAltF6     = $6D00;  kbAltF7     = $6E00;
  kbAltF8     = $6F00;  kbAltF9     = $7000;  kbAltF10    = $7100;
  kbCtrlPrtSc = $7200;  kbCtrlLeft  = $7300;  kbCtrlRight = $7400;
  kbCtrlEnd   = $7500;  kbCtrlPgDn  = $7600;  kbCtrlHome  = $7700;
  kbAlt1      = $7800;  kbAlt2      = $7900;  kbAlt3      = $7A00;
  kbAlt4      = $7B00;  kbAlt5      = $7C00;  kbAlt6      = $7D00;
  kbAlt7      = $7E00;  kbAlt8      = $7F00;  kbAlt9      = $8000;
  kbAlt0      = $8100;  kbAltMinus  = $8200;  kbAltEqual  = $8300;
  kbCtrlPgUp  = $8400;  kbCtrlF11   = $8500;  kbCtrlF12   = $8600;
  kbShiftUp   = $8700;  kbShiftDown = $8800;  kbCtrlUp    = $8900;
  kbCtrlDown  = $8A00;  kbShiftPgUp = $8B00;  kbShiftPgDn = $8C00;

  kbShiftEnd  = $4F23;  kbShiftHome = $4724;  kbShiftLeft = $4B25;
  kbShiftRight= $4D27;

  kbAltF11    = $8D00;  kbAltF12    = $8E00;
  kbAltBack   = $0800;  kbShiftBack = $0801;  kbNoKey     = $0000;
  kbCtrlA     = $1E01;  kbCtrlB     = $3002;  kbCtrlC     = $2E03;
  kbCtrlD     = $2004;  kbCtrlE     = $1205;  kbCtrlF     = $2106;
  kbCtrlG     = $2207;  kbCtrlH     = $2308;  kbCtrlI     = $1709;
  kbCtrlJ     = $240A;  kbCtrlK     = $250B;  kbCtrlL     = $260C;
  kbCtrlM     = $320D;  kbCtrlN     = $310E;  kbCtrlO     = $180F;
  kbCtrlP     = $1910;  kbCtrlQ     = $1011;  kbCtrlR     = $1312;
  kbCtrlS     = $1F13;  kbCtrlT     = $1414;  kbCtrlU     = $1615;
  kbCtrlV     = $2F16;  kbCtrlW     = $1117;  kbCtrlX     = $2D18;
  kbCtrlY     = $1519;  kbCtrlZ     = $2C1A;


{
K	Norm  Shif	Ctrl	Alt
A	1E61	1E41	1E01	1E00
B	3062	3042	3002	3000
C	2E63	2E42	2E03	2E00
D	2064	2044	2004	2000
E	1265	1245	1205	1200
F	2166	2146	2106	2100
G	2267	2247	2207	2200
H	2368	2348	2308	2300
I	1769	1749	1709	1700
J	246A	244A	240A	2400
K	256B	254B	250B	2500
L	266C	264C	260C	2600
M	326D	324D	320D	3200
N	316E	314E	310E	3100
O	186F	184F	180F	1800
P	1970	1950	1910	1900
Q	1071	1051	1011	1000
R	1372	1352	1312	1300
S	1F73	1F53	1F13	1F00
T	1474	1454	1414	1400
U	1675	1655	1615	1600
V	2F76	2F56	2F16	2F00
W	1177	1157	1117	1100
X	2D78	2D58	2D18	2D00
Y	1579	1559	1519	1500
Z	2C7A	2C5A	2C1A	2C00


K	Nor	 Shift	w/Ctrl	w/Alt
1	0231	0221		7800
2	0332	0340	  0300	7900
3	0433	0423		7A00
4	0534	0524		7B00
5	0635	0625		7C00
6	0736	075E	  071E	7D00
7	0837	0826		7E00
8	0938	092A		7F00
9	0A39	0A28		8000
0	0B30	0B29		8100

}

{ Keyboard state and shift masks }

  kbRightShift  = $0001;
  kbLeftShift   = $0002;
  kbCtrlShift   = $0004;
  kbAltShift    = $0008;
  kbScrollState = $0010;
  kbNumState    = $0020;
  kbCapsState   = $0040;
  kbInsState    = $0080;

  VK_NUMPAD0 = $60;
  VK_NUMPAD9 = $69;
  VK_MENU    = $12; { Código virtual de la tecla ALT pura }

{ Mouse button state masks }

  mbLeftButton  = $01;
  mbRightButton = $02;
  mbWheel       = $04;


    { Foreground color constants of original CRT unit }



{ COMMAND EVENT RESIZE CONSOLE }
  cmResizeConsole = 17;

  CMinSizeTV : TPoint = (X: 16; Y: 6);

{ Screen modes }

  smBW80    = $0002;
  smCO80    = $0003;
  smMono    = $0007;
  smFont8x8 = $0100;

{ Initialized variables }
  StartupMode: Word = $FFFF;

  IsConsoleResizing: Boolean = False;
  TV_RT_GROUP_ICON = PString(14);
  TV_RT_RCDATA     = PString(10);
  TV_RT_ICON       = PString(3);
  TV_RT_BITMAP     = PString(2);

  { flags file }
  tvfaInvalid     = -1;
  tvfaReadOnly    = $00000001;
  tvfaHidden      = $00000002;
  tvfaSysFile     = $00000004;
  tvfaVolumeID    = $00000008;
  tvfaDirectory   = $00000010;
  tvfaArchive     = $00000020;
  tvfaNormal      = $00000080;
  tvfaTemporary   = $00000100;
  tvfaSymLink     = $00000400;
  tvfaCompressed  = $00000800;
  tvfaEncrypted   = $00004000;
  tvfaVirtual     = $00010000;
  tvfaAnyFile     = $000001FF;

  //WIN_HKEY           = winapi.Windows.HKEY;
  //Win Regs ACCESS
  WIN_KEY_READ       = winapi.Windows.KEY_READ;
  WIN_KEY_WRITE      = winapi.Windows.KEY_WRITE;
  WIN_KEY_ALL_ACCESS = winapi.Windows.KEY_ALL_ACCESS;

  WIN_HKEY_CLASSES_ROOT  = HKEY_CLASSES_ROOT;
  WIN_HKEY_CURRENT_USER  = HKEY_CURRENT_USER;
  WIN_HKEY_LOCAL_MACHINE = HKEY_LOCAL_MACHINE;
  WIN_HKEY_USERS         = HKEY_USERS;

  // Flags de estados de bloqueo (Locks)
  NUMLOCK_ON         = $0020;
  SCROLLLOCK_ON      = $0040;
  CAPSLOCK_ON        = $0080;
  ENHANCED_KEY       = $0100; // Teclas como las flechas, Insert, Delete, etc.

  { Predefined Clipboard Formats }
  TVCF_TEXT         = winapi.Windows.CF_TEXT;
  TVCF_BITMAP       = winapi.Windows.CF_BITMAP;
  TVCF_METAFILEPICT = winapi.Windows.CF_METAFILEPICT;
  TVCF_SYLK         = winapi.Windows.CF_SYLK;
  TVCF_DIF          = winapi.Windows.CF_DIF;
  TVCF_TIFF         = winapi.Windows.CF_TIFF;
  TVCF_OEMTEXT      = winapi.Windows.CF_OEMTEXT;
  TVCF_DIB          = winapi.Windows.CF_DIB;
  TVCF_PALETTE      = winapi.Windows.CF_PALETTE;
  TVCF_PENDATA      = winapi.Windows.CF_PENDATA;
  TVCF_RIFF         = winapi.Windows.CF_RIFF;
  TVCF_WAVE         = winapi.Windows.CF_WAVE;
  TVCF_UNICODETEXT  = winapi.Windows.CF_UNICODETEXT;
  TVCF_ENHMETAFILE  = winapi.Windows.CF_ENHMETAFILE;
  TVCF_HDROP        = winapi.Windows.CF_HDROP;
  TVCF_LOCALE       = winapi.Windows.CF_LOCALE;
  TVCF_MAX          = winapi.Windows.CF_MAX;


  TVWAIT_FAILED        = winapi.Windows.WAIT_FAILED;
  TVWAIT_OBJECT_0      = winapi.Windows.WAIT_OBJECT_0;
  TVWAIT_TIMEOUT       = winapi.Windows.WAIT_TIMEOUT;
  TVWAIT_IO_COMPLETION = winapi.Windows.WAIT_IO_COMPLETION;
  TVWAIT_ABANDONED_0   = winapi.Windows.WAIT_ABANDONED_0;


type
  TMOUSEKEY = (MW_NORMAL, MW_ALT, MW_CONTROL, MW_SHIFT, MW_SHIFT_CTRL_ALT,
               MW_CTRL_ALT, MW_SHIFT_ALT_GR, MW_SHIFT_ALT, MW_SHIFT_CTRL,
               MW_ALT_GR);

  TControlKey = (ckNONE, ckSHIFT, ckCTRL, ckALT, ckALTGR, ckSHIFTCTRL,
                 ckSHIFTALT, ckSHIFTALTGR, ckCTRLALT, ckSHIFTCTRLALT);

  // Estructura para empaquetar el estado completo de la pulsación
  TKeyStrokeInfo = record
    VirtualCode: Word;
    ScanCode   : Word;
    WChar      : WideChar;
    asciiChar  : ansiChar;
    IsDown     : Boolean;
    IsEnhanced : Boolean;
    CTRLKEY    : TControlKey;
    CapsLock   : Boolean;
    NumLock    : Boolean;
    ScrollLock : Boolean;
  end;


  TTextEllipsis = (TE_none, TE_End, TE_Path);
  { Foreground and background color constants of original CRT unit: 0..15}
  TCRTCOLOR = (crtcl_Black, crtcl_Blue, crtcl_Green, crtcl_Cyan,
               crtcl_Red, crtcl_Magenta, crtcl_Brown, crtcl_LightGray,
               crtcl_DarkGray, crtcl_LightBlue, crtcl_LightGreen, crtcl_LightCyan,
               crtcl_LightRed, crtcl_LightMagenta, crtcl_Yellow,crtcl_White);

  PEvent = ^TEvent;         //32/64BITS SizeOf = 13 bytes;
  TEvent = packed record
    What: Word;
    case Word of
      evNothing: ();
      evMouse: (
        Buttons: Byte;
        Double: Boolean;
        Where: TPoint;
        MouseKey: TMOUSEKEY);
      evKeyDown: (
        case Integer of
          0: (KeyCode: Word);
          1: (CharCode: AnsiChar;
              ScanCode: Byte));
      evMessage: (
        Command: Word;
        case Word of
          0: (InfoPtr: Pointer);
          1: (InfoLong: Longint);
          2: (InfoWord: Word);
          3: (InfoInt: Integer);
          4: (InfoByte: Byte);
          5: (InfoChar: AnsiChar));
  end;

  TTVWndProc = function(Win: HWND; var Msg : TMessage) : LRESULT of object;
  TTVCallBackAssoc = procedure(Ext, CmdLine : String; DataTest : Pointer);


  TTVPlatform = (TV_UNKNOWN, TV_WIN32, TV_WIN64);

  TCAnsi = set of ansichar;

{ System error handler function type }

  TSysErrorFunc = function(ErrorCode: Integer; Drive: Byte): Integer;

{ resources windows api}
  THRSRC = Winapi.Windows.HRSRC;
  THGLOBAL = Winapi.Windows.HGLOBAL;
  THMODULE = Winapi.Windows.HMODULE;

{ Default system error handler routine }
{ ******** SYSTEM ERROR HANDLER ******** }
function SystemError(ErrorCode: Integer; Drive: Byte): Integer;

{ Screen & Event & cursor manager routines }

procedure InitEvents;
procedure DoneEvents;
procedure ShowMouse;
procedure HideMouse;
procedure GetMouseEvent(var Event: TEvent);
procedure GetKeyEvent(var Event: TEvent);
function GetShiftState: Byte;

procedure InitVideo;
procedure DoneVideo;
procedure SetVideoMode(Mode: Word);
procedure ClearScreen;
function CheckSizeScreen : Boolean;
function ReSizeScreen : Boolean;
procedure UpdateScreenRect(X1, Y1, X2, Y2: Integer);

function LastScreenBuffer : Pointer;
procedure ResetScreenBuffer;
procedure BackGroundScreen;

procedure ShowHideCursor(ShowOrHide : Boolean);
function CursorIsShow : Boolean;
procedure InvertStateINSkey;
function getStateKeyINS : Boolean;

procedure CriticalAcquire;
procedure CriticalRelease;
procedure SetAppMaxSpeed(const State : Boolean);
function GetStateMaxSpeed : Boolean;
function TickCount : NativeInt;
function NowDateTime : Double;
function DeltaTime(FromTime : Double) : Double;
function GetTimeFrom(FromTime : Double; var H, M, S, S1000 : word) : Double; overload;
function GetTimeFrom(FromTime : Double; var H, M, S : word) : Double; overload;
function GetTimeFrom(FromTime : Double; var H, M, S : NativeInt) : Double; overload;

{ System error handler routines }

procedure InitSysError;
procedure DoneSysError;

{ ******** UTILITY ROUTINES ******** }

{ Keyboard support routines }

function GetAltChar(KeyCode: Word): AnsiChar;
function GetAltCode(Ch: AnsiChar): Word;
function GetCtrlChar(KeyCode: Word): AnsiChar;
function GetCtrlCode(Ch: AnsiChar): Word;
function CtrlToArrow(KeyCode: Word): Word;

{ String routines }

procedure FormatStr(var ResultStr: ShortString; const FormatStr: ShortString; var Params);
function IsBlank(Ch: ansichar): Boolean; overload;
function IsBlank(S: shortString): Boolean; overload;
function TVHotKey(const S: shortString): ansichar;
function ScanChar(var P; Offset, Size: DWord; C: ansichar): DWord;
function IScan(var Block; Size: Integer; Str: shortString): Integer;
function Scan(var Block; Size: Integer; Str: shortString): Integer;
procedure TextToLine(var Text; Offset, Len: DWord; var Line: shortString);
function TextEllipsis(const sText : shortString; const MaxLen : Byte;
                       const Ellipsis : TTextEllipsis) : shortString;
function TextToLineText(sText : shortString; MaxLenLine : Integer) : TArray<shortString>;
function shortToVal(sVal : shortString; var Value : Byte) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : Word) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : DWord) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : QWord) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : smallInt) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : Integer) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : int64) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : Real) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : Single) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : Double) : Boolean; overload;
function shortToVal(sVal : shortString; var Value : NativeInt) : Boolean; overload;

function ValToshort(var sVal : shortString; Value : Byte) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : Word) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : DWord) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : QWord) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : smallInt) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : Integer) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : int64) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : Real) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : Single) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : Double) : Boolean; overload;
function ValToshort(var sVal : shortString; Value : NativeInt) : Boolean; overload;



{ Buffer move routines }

procedure MoveBuf(var Dest; var Source; Attr: Byte; Count: Word);
procedure MoveChar(var Dest; C: AnsiChar; Attr: Byte; Count: Word);
procedure MoveCStr(var Dest; const Str: ShortString; Attrs: Word);
procedure MoveStr(var Dest; const Str: ShortString; Attr: Byte); overload;
procedure MoveStr(var Dest; const Str: ShortString; Attr: Byte; LenMove : Integer); overload;
function CStrLen(const S: ShortString): Integer;

{ convert routines }

function ansiToOEMPAGE(aCHar : ansichar) : ansichar;
function OEMPAGEToansi(aCHar : ansichar) : ansichar;
function ConvertAnsiToOEMPAGE(Str: ShortString) : ShortString; overload;
procedure ConvertAnsiToOEMPAGE(Buff : Pointer; Count : Integer); overload;
procedure ConvertOEMPAGEToAnsi(Buff : Pointer; Count : Integer);
function DateTimeToDosDateTime(ADateTime: TDateTime): Longint;
function strUpper(const shortS : shortString) : shortString;
function ClearNullansiChar(const sStr : shortString; const ToUpper : Boolean = False) : shortString;
function shortReplaceChar(const sShort : shortString; oldChar, newChar : ansiChar) : shortString;


{ EX DOS routines and file and directory routines }

procedure EnableConvertANSIFileNameToOEMPage(Enable : Boolean);
function IsENabledConvertANSIFileNameToOEMPage : Boolean;

function GetTVPlatform : TTVPlatform;
function GetAppFileName: shortString;
function GetAppDirectory: shortString;
function GetAppDrive: shortString;
function RestoreDirectory : Boolean;
function FExpand(FileName: FNameStr) : PathStr;
procedure FSplit(PathFile : shortString; var Dir, FileName, FileExt : shortString);
function FExtractName(PathFile : FNameStr) : FNameStr;
function FExtractDir(PathFile : FNameStr) : PathStr;
function FExist(PathFile : shortString) : Boolean;
function FSize(PathFile : shortString) : int64;
function FDelete(PathFile : shortString; const RecycleBin : Boolean = True) : Boolean;
function FRename(OldFileName, NewFileName : FNameStr) : Boolean;
function FSearch(PathFile, Env : shortString) : shortString;
function SetFTime(AHandle : THandle; AFileDateTime : Longint) : Integer;
function GetFTime(AHandle : THandle; var AFileDateTime : Longint) : Integer;
function GetFAttr(PathFile : shortString) : Integer;
function SetFAttr(PathFile : shortString; Attr : Integer) : Integer;
function getFShort(const S : TSearchRec) : shortString;
function isFSameExt(PathFile : FNameStr; const AExt : longExtStr = '') : Boolean;
function isFValid(PathFile : FNameStr; const AExt : longExtStr = '') : Boolean;
function getFWinName(const S : TSearchRec) : shortString;
function FWatchDirFirst(const Dir : PathStr) : THandle;
function FWatchDirNext(const Handle : THandle) : Boolean;
function FWatchDirClose(const Handle : THandle) : Boolean;
procedure ForceEvent(const Handle : THandle);

function SearchFFirst(const Path: string; Attr: Integer;
                      var S: TSearchRec): Integer;
function SearchFNext(var S: TSearchRec) : Integer;
procedure SearchFClose(var S : TSearchRec);


procedure ClearSearchRec(var S : TSearchRec);
function GetEnv(Env : shortString) : shortString;
function EXEC(exePathFile : shortString; aParams : shortString; var MsgRet : shortString) : Boolean; overload;
function EXEC(exePathFile : shortString; aParams : shortString) : Boolean; overload;
function EXEC_CMD(DIR : shortString) : Boolean;
function LogicalDrives : DWORD;
function GetCurDrive: AnsiChar;
function DriveValid(Drive: ansiChar): Boolean;
function GetRedirEntry(Entry: Word; Local, Net: Pointer): Boolean;
function getOpenPath(const SPathFile : FNameStr) : TArray<FNameStr>;
function getLastPathOfPathFile(const SPathFile : FNameStr) : FNameStr;

{ console screen & cursor tools }

procedure PrintStr(const S: ShortString);
function DefaultAppTitle : shortString;
procedure setConsoleName(AName : shortString);
procedure MaximizeConsole;
function GetDriveWinHandle : HWND;
procedure GotoXY(X, Y : smallInt);
function WhereX: smallInt;
function WhereY: smallInt;
function KeyPressed : Boolean;
function ReadKey : ansiChar;
function WaitKey : ansichar; overload;
function WaitKey(CAnsis : TCAnsi) : ansichar; overload;
function getTextAttribute(ATextColor, ABackGroundColor : TCRTCOLOR) : Byte;
procedure SetTextAndBGDColor(ATextColor, ABackGroundColor : TCRTCOLOR);
procedure GetBkFrGoundColors(Color : Byte; var BKGround, FRGround : TCRTCOLOR);

{ windows error to string }
function GetWindowErrorString(const WinError : DWord) : String;

{ windows and resource file tools }
function FindResourceFromWinAPI(Module : THMODULE; ResName : shortString; RezType : PString) : THRSRC;
function SizeOfResourceFromWinAPI(Module : THMODULE; ResInfo: THRSRC): DWORD;
function LoadResourceFromWinAPI(Module : THMODULE; ResInfo: THRSRC) : THGLOBAL;
function LockResourceFromWinAPI(hResData: THGLOBAL) : Pointer;
function SaveEmbeddedFileFromResource(IdRes : shortString;
                                      PathFile : FNameStr;
                                      const TV_RT : PString = TV_RT_RCDATA) : boolean;


{ windows loop queue - clipboard tools}
function TVAllocateHWnd(Self : TVObject; AMethod: TTVWndProc): HWND;
procedure TVDeallocateHWnd(Wnd: HWND);
procedure WindowsaQueue;
function SingleWait(Handle : THandle; ATime : DWORD) : DWord;

{ windows associations }
function GetWindowsAssocc(FarProc : Pointer; DataTest : Pointer) : Boolean;

{ Initialized variables }

var
  ButtonCount: Byte;
  MouseEvents: Boolean;
  MouseReverse: Boolean;
  DoubleDelay: Word;
  RepeatDelay: Word;

{ Uninitialized variables }

  MouseIntFlag: Byte;
  MouseButtons: Byte;
  MouseWhere: TPoint;


{ ******** SCREEN MANAGER ******** }
{ Uninitialized variables }

  ScreenMode: Word;
  ScreenWidth: Word; //Byte;
  ScreenHeight: Word; //Byte;
  HiResScreen: Boolean;
  CheckSnow: Boolean;
  ScreenBuffer: Pointer;
  CursorLines: Word;

{ Initialized variables }

  SaveInt09: Pointer;
  SysErrorFunc: TSysErrorFunc;
  SysColorAttr: Word;
  SysMonoAttr: Word;
  CtrlBreakHit: Boolean;
  SaveCtrlBreak: Boolean;
  SysErrActive: Boolean;
  FailSysErrors: Boolean;

implementation

uses Winapi.ShellAPI, Winapi.ShlWApi,
     System.SyncObjs, System.IOUtils,
     Memory;

type
  PConsoleFontInfoEx = ^TConsoleFontInfoEx;
  TConsoleFontInfoEx = record
    cbSize: Cardinal;      // 4 bytes
    nFont: DWORD;          // 4 bytes
    dwFontSize: TCoord;    // 4 bytes (2x SmallInt)
    FontFamily: UINT;      // 4 bytes
    FontWeight: UINT;      // 4 bytes
    FaceName: array[0..LF_FACESIZE - 1] of WideChar; // UTF-16 estable en Delphi moderno
  end;

  PDataWndMethodProc = ^TDataWndMethodProc;
  TDataWndMethodProc = record
    Handle  : THandle;
    Self    : TVObject;
    WndProc : TTVWndProc;
    PtrProc : Pointer;
  end;


// Enlace dinámico con Kernel32.dll (Es mandatorio usar stdcall)
function GetCurrentConsoleFontEx(hConsoleOutput: THandle; bMaximumWindow: BOOL;
  lpConsoleCurrentFontEx: PConsoleFontInfoEx): BOOL; stdcall;
  external kernel32 name 'GetCurrentConsoleFontEx';

function SetCurrentConsoleFontEx(hConsoleOutput: THandle; bMaximumWindow: BOOL;
  lpConsoleCurrentFontEx: PConsoleFontInfoEx): BOOL; stdcall;
  external kernel32 name 'SetCurrentConsoleFontEx';

function GetConsoleWindow: THandle; stdcall;
  external kernel32 name 'GetConsoleWindow';


const
  ENABLE_EXTENDED_FLAGS = $0080;
  MethodTemp : PTMethodPointer = nil;
  CovertAnsiFileNameToOEM : Boolean = False;


var
  ConsoleScreenRect: TRect;
  AltNumAccumulator: Integer;
  AltNumActive: Boolean;

  FCritical : System.SyncObjs.TCriticalSection;

  { Handles internos de la API de Windows para controlar la Consola }
  HStdOut: THandle;
  HStdIn:  THandle;
  HWNDConsole: THandle;

  { Preservación del estado de la consola antes de iniciar Turbo Vision }
  OldConsoleCP: UINT;
  OldConsoleOutputCP: UINT;
  OldConsoleModeIn: DWORD;
  OldConsoleModeOut: DWORD;
  OldCursorInfo: CONSOLE_CURSOR_INFO;

  BackUpScreenBuffer: Pointer;
  SizeScreenBuffer : DWord;

  APP_NAME: shortString;
  APP_PATH: shortString;
  TEXT_ATRIBUTE : Byte;
  APP_MAX_SPEED : Boolean;

  LastTextColor : TCRTCOLOR;
  LastBkgColor : TCRTCOLOR;
  TempLastTextColor : TCRTCOLOR;
  TempLastBkgColor : TCRTCOLOR;
  KeyInsState : Boolean;

  WinOutBuffer: PCharInfo;
  SizeOutWinBuf : Integer;

  TVUtilWindowClass: TWndClass = (
    style: 0;
    lpfnWndProc: @DefWindowProc;
    cbClsExtra: 0;
    cbWndExtra: 0;
    hInstance: 0;
    hIcon: 0;
    hCursor: 0;
    hbrBackground: 0;
    lpszMenuName: nil;
    lpszClassName: 'TVUtilWindow');




{ ******** UTILITY ROUTINES: BUFFER MOVE & STRINGS ******** }

function LastScreenBuffer : Pointer;
begin
  Result := BackUpScreenBuffer;
end;

procedure ResetScreenBuffer;
begin
  FillChar(ScreenBuffer^, SizeScreenBuffer, 0);
  FillChar(BackUpScreenBuffer^, SizeScreenBuffer, 0);
end;

procedure BackGroundScreen;
begin
  if HStdOut <> INVALID_HANDLE_VALUE then
    Winapi.Windows.SetConsoleTextAttribute(HStdOut, $0707);
end;

procedure setConsoleName(AName : shortString);
begin
  if HWNDConsole <> 0 then
  begin
    SetWindowText(hwndConsole, PWideChar(String(AName)));
  end;
end;

{ Buffer move routines }
procedure MoveBuf(var Dest; var Source; Attr: Byte; Count: Word);
var
  I: Integer;
  SrcPtr: PByte;
  DstPtr: PByte;
begin
  if Count = 0 then Exit;
  SrcPtr := @Source;
  DstPtr := @Dest;
  { En TP7, cada celda de pantalla ocupa 2 bytes: [Char (1 byte) | Attr (1 byte)] }
  { Este bucle entrelaza el Atributo especificado con los caracteres del origen }
  for I := 0 to Count - 1 do
  begin
    DstPtr^ := SrcPtr^;   { Copia el Carácter }
    Inc(DstPtr);
    DstPtr^ := Attr;      { Aplica el Atributo de color }
    Inc(DstPtr);
    Inc(SrcPtr);
  end;
end;

procedure MoveChar(var Dest; C: AnsiChar; Attr: Byte; Count: Word);
var
  I: Integer;
  DstPtr: PByte;
begin
  if Count = 0 then Exit;
  DstPtr := @Dest;
  { Rellena el buffer destino replicando el mismo carácter y atributo }
  for I := 0 to Count - 1 do
  begin
    if C <> #0 then
      DstPtr^ := Byte(C);
    Inc(DstPtr);
    DstPtr^ := Attr;
    Inc(DstPtr);
  end;
end;

procedure MoveCStr(var Dest; const Str: ShortString; Attrs: Word);
var
  I, L, DX: Integer;
  DstPtr: PWord;
  Attr: Byte;
  ColorsRec: WordRec;
  highlighttext: Boolean;
begin
  L := Length(Str);
  if L = 0 then Exit;

  DstPtr := @Dest;
  ColorsRec := WordRec(Attrs);
  DX := 0;
  I := 1;

  highlighttext:= False;

  while I <= L do
  begin
    if Str[I] = '~' then
    begin
      Inc(I);
      if I > L then Break;

      highlighttext:= not highlighttext;
    end;

    if highlighttext then
      Attr := ColorsRec.Hi
    else
      Attr := ColorsRec.Lo;

    DstPtr[DX] := (Word(Attr) shl 8) or Byte(Str[I]);
    Inc(DX);
    Inc(I);
  end;
end;

procedure MoveStr(var Dest; const Str: ShortString; Attr: Byte);
var
  I, L: Integer;
  DstPtr: PWord;
begin
  L := Length(Str);
  if L = 0 then Exit;
  DstPtr := @Dest;
  for I := 1 to L do
  begin
    DstPtr[I - 1] := (Word(Attr) shl 8) or Byte(Str[I]);
  end;
end;

procedure MoveStr(var Dest; const Str: ShortString; Attr: Byte; LenMove : Integer);
var
  I, L: Integer;
  DstPtr: PWord;
begin
  L := Length(Str);
  if L = 0 then Exit;
  if LenMove > 0 then
  begin
    if LenMove < L then
      L := LenMove;
  end;
  DstPtr := @Dest;
  for I := 1 to L do
  begin
    DstPtr[I - 1] := (Word(Attr) shl 8) or Byte(Str[I]);
  end;
end;

function CStrLen(const S: ShortString): Integer;
var
  I, L, Len: Integer;
begin
  L := Length(S);
  Len := 0;
  I := 1;
  { Cuenta la longitud real visible de la cadena ignorando los delimitadores '~' }
  while I <= L do
  begin
    if S[I] <> '~' then
      Inc(Len)
    else
    begin
      { Si hay un '~' seguido de otro '~', cuenta como un carácter visible literal }
      if (I < L) and (S[I + 1] = '~') then
      begin
        Inc(Len);
        Inc(I);
      end;
    end;
    Inc(I);
  end;
  Result := Len;
end;

function ansiToOEMPAGE(aCHar : ansichar) : ansichar;
var
  cOrd   : Byte;
  iChr   : Word;
  srcWC  : widechar;
  destAC : AnsiChar;
begin
  Result := aCHar;
  cOrd := Ord(aCHar);
  if cOrd in [128..255] then
  begin
    iChr  := cOrd;
    srcWC := widechar(iChr);
    if Winapi.Windows.CharToOemA(@srcWC, @destAC) then
      Result := destAC;
  end
end;

function OEMPAGEToansi(aCHar : ansichar) : ansichar;
var
  cOrd   : Byte;
  iChr   : Word;
  srcWC  : widechar;
  destAC : AnsiChar;
begin
  Result := aCHar;
  cOrd := Ord(aCHar);
  if cOrd in [128..255] then
  begin
    iChr  := cOrd;
    srcWC := widechar(iChr);
    if Winapi.Windows.OemToCharA(@srcWC, @destAC) then
      Result := destAC;
  end
end;

function ConvertAnsiToOEMPAGE(Str: ShortString) : ShortString;
var
  I, Len : smallInt;
begin
  Result := Str;
  Len := Length(Result);
  for I:=1 to Len do
    Result[I] := ansiToOEMPAGE(Result[I]);
end;

procedure ConvertAnsiToOEMPAGE(Buff : Pointer; Count : Integer);
var
  P : PByte;
  I : smallInt;
begin
  P := PByte(Buff);
  if P = nil then Exit;
  for I:=0 to Count-1 do
  begin
    P^ := Byte(ansiToOEMPAGE(ansichar(P^)));
    Inc(P);
  end;
end;

procedure ConvertOEMPAGEToAnsi(Buff : Pointer; Count : Integer);
var
  P : PByte;
  I : smallInt;
begin
  P := PByte(Buff);
  if P = nil then Exit;
  for I:=0 to Count-1 do
  begin
    P^ := Byte(OEMPAGEToansi(ansichar(P^)));
    Inc(P);
  end;
end;

function DateTimeToDosDateTime(ADateTime: TDateTime): Longint;
var
  Year, MonthVal, Day, Hour, Min, Sec, MSec: Word;
  DosDate, DosTime: Word;
begin
  DecodeDate(ADateTime, Year, MonthVal, Day);
  DecodeTime(ADateTime, Hour, Min, Sec, MSec);

  if Year < 1980 then
    Year := 1980
  else if Year > 2107 then
    Year := 2107; { Límite teórico del formato de fecha DOS }

  DosDate := ((Year - 1980) shl 9) or (MonthVal shl 5) or Day;

  DosTime := (Hour shl 11) or (Min shl 5) or (Sec div 2);

  Result := (Longint(DosDate) shl 16) or DosTime;
end;





{ ******** SCREEN MANAGER: CONSOLE INITIALIZATION ******** }

procedure AdjustConsoleToGrid(Cols, Rows: Integer);
var
  Coord: TCoord;
  Rect: TSmallRect;
begin
  if HStdOut = INVALID_HANDLE_VALUE then Exit;

  { 1. Fijamos primero el tamaño de la ventana física visible a un espacio mínimo }
  Rect.Left := 0;
  Rect.Top := 0;
  Rect.Right := 1;
  Rect.Bottom := 1;
  Winapi.Windows.SetConsoleWindowInfo(HStdOut, True, Rect);

  { 2. Clavamos las dimensiones lógicas del búfer de caracteres exactas en RAM }
  Coord.X := Cols;
  Coord.Y := Rows;
  Winapi.Windows.SetConsoleScreenBufferSize(HStdOut, Coord);

  { 3. Expandimos la ventana física para que calce al milímetro con el búfer lógico }
  Rect.Right := Cols - 1;
  Rect.Bottom := Rows - 1;
  Winapi.Windows.SetConsoleWindowInfo(HStdOut, True, Rect);

  { Actualizamos tus variables globales del motor }
  ScreenWidth := Cols;
  ScreenHeight := Rows;
end;

procedure AjustarVentanaConsolaPerfecta(Columnas, Filas: Integer);
var
  FontInfo: TConsoleFontInfoEx;
  AnchoPixeles, AltoPixeles: Integer;
  RRect: winapi.Windows.TRect;
  Estilo: DWORD;
  BufferSize: TCoord; // Estructura nativa de Delphi en Winapi.Windows
begin
  if (HStdOut = INVALID_HANDLE_VALUE) or (HWndConsole = 0) then Exit;

  // 1. Obtener el tamaño de la fuente
  FillChar(FontInfo, SizeOf(FontInfo), 0);
  FontInfo.cbSize := SizeOf(FontInfo);

  if GetCurrentConsoleFontEx(HStdOut, False, @FontInfo) then
  begin
    // 2. FORZAR AL BUFFER A TENER EL TAMAÑO EXACTO DE CARACTERES
    // Esto elimina las barras de desplazamiento (scrollbars) automáticamente
    BufferSize.X := Columnas;
    BufferSize.Y := Filas;
    SetConsoleScreenBufferSize(HStdOut, BufferSize);

    // 3. Calcular los píxeles del área de texto
    AnchoPixeles := FontInfo.dwFontSize.X * Columnas;
    AltoPixeles := FontInfo.dwFontSize.Y * Filas;

    // 4. Calcular el tamaño de la ventana (Área de texto + Bordes de Windows)
    Estilo := GetWindowLong(HWNDConsole, GWL_STYLE);
    RRect.Create(0, 0, AnchoPixeles, AltoPixeles);
    AdjustWindowRectEx(RRect, Estilo, False, GetWindowLong(HWNDConsole, GWL_EXSTYLE));

    // 5. Redimensionar la ventana física
    SetWindowPos(HWNDConsole, 0, 0, 0,
      RRect.Right - RRect.Left,
      RRect.Bottom - RRect.Top,
      SWP_NOMOVE or SWP_NOZORDER or SWP_NOACTIVATE);
  end;
end;

procedure InitVideo;
var
  CSBI: CONSOLE_SCREEN_BUFFER_INFO;
begin
  if HStdOut <> INVALID_HANDLE_VALUE then Exit;

  HStdOut := GetStdHandle(STD_OUTPUT_HANDLE);
  HStdIn := GetStdHandle(STD_INPUT_HANDLE);

  OldConsoleCP := GetConsoleCP;
  OldConsoleOutputCP := GetConsoleOutputCP;
  GetConsoleMode(HStdIn, OldConsoleModeIn);
  GetConsoleMode(HStdOut, OldConsoleModeOut);
  GetConsoleCursorInfo(HStdOut, OldCursorInfo);

  //SetConsoleCP(850);
  //SetConsoleOutputCP(850);

  SetConsoleCP(437);
  SetConsoleOutputCP(437);


  //SetConsoleOutputCP(CP_UTF8);

  SetConsoleMode(HStdIn, ENABLE_MOUSE_INPUT or ENABLE_WINDOW_INPUT or ENABLE_EXTENDED_FLAGS);

  if GetConsoleScreenBufferInfo(HStdOut, CSBI) then
  begin
    ScreenWidth := CSBI.srWindow.Right - CSBI.srWindow.Left + 1;
    ScreenHeight := CSBI.srWindow.Bottom - CSBI.srWindow.Top + 1;
    ScreenMode := smCO80;
    TEXT_ATRIBUTE := CSBI.wAttributes;
    ConsoleScreenRect.Assign(CSBI.srWindow.Left, CSBI.srWindow.Top,
                             CSBI.srWindow.Right, CSBI.srWindow.Bottom);
  end
  else begin
    ScreenWidth := 80;
    ScreenHeight := 25;
    ScreenMode := smCO80;
    TEXT_ATRIBUTE := 0;
  end;
  HiResScreen := True;
  CheckSnow := False;

  //AdjustConsoleToGrid(ScreenWidth, ScreenHeight);

  { --- SOLUCIÓN: Reservamos memoria física para el búfer contiguo de celdas de texto --- }
  { Cada celda en Windows (CHAR_INFO) mide exactamente 4 bytes planos (2 bytes Char + 2 bytes Attr) }

  SizeScreenBuffer := ScreenWidth * ScreenHeight * SizeOf(Word);
  Memory.NewBuffer(ScreenBuffer, SizeScreenBuffer);
  Memory.NewBuffer(BackUpScreenBuffer, SizeScreenBuffer);

  HWNDConsole := GetConsoleWindow;
  AjustarVentanaConsolaPerfecta(ScreenWidth, ScreenHeight);
  GotoXY(0, 0);
end;

procedure DoneVideo;
var
  S : shortString;
  L : NativeInt;
begin
  if HStdOut = INVALID_HANDLE_VALUE then Exit;

  FillChar(ScreenBuffer^, SizeScreenBuffer, 0);
  Drivers.UpdateScreenRect(0, 0, ScreenWidth - 1, ScreenHeight - 1);

  SetTextAndBGDColor(TCRTCOLOR.crtcl_LightGreen, TCRTCOLOR.crtcl_Black);

  GotoXY(0, 0);
  L := NativeiNT(@APP_NAME);
  FormatStr(S, ' *** Turbo Vision App. Name %s Finished *** ', L);
  PrintStr(s);
  GotoXY(0, 3);

  if ScreenBuffer <> nil then
    Memory.DisposeBuffer(Pointer(ScreenBuffer));
  if BackUpScreenBuffer <> nil then
    Memory.DisposeBuffer(Pointer(BackUpScreenBuffer));
  if WinOutBuffer <> nil then
    Memory.DisposeBuffer(Pointer(WinOutBuffer));

  ScreenBuffer := nil;
  BackUpScreenBuffer := nil;
  SizeScreenBuffer := 0;


  if HStdOut <> INVALID_HANDLE_VALUE then
  begin
    SetConsoleCursorInfo(HStdOut, OldCursorInfo);
    SetConsoleMode(HStdOut, OldConsoleModeOut);
    SetConsoleOutputCP(OldConsoleOutputCP);
    HStdOut := INVALID_HANDLE_VALUE;
  end;
  if HStdIn <> INVALID_HANDLE_VALUE then
  begin
    SetConsoleMode(HStdIn, OldConsoleModeIn);
    SetConsoleCP(OldConsoleCP);
    HStdIn := INVALID_HANDLE_VALUE;
  end;
end;

procedure SetVideoMode(Mode: Word);
begin
  { En Windows la consola es manejada por el S.O., ignoramos los cambios físicos de modo de video DOS }
  ScreenMode := Mode;
end;

procedure ClearScreen;
var
  Coord: TCoord;
  Count, Written: DWORD;
  CSBI: CONSOLE_SCREEN_BUFFER_INFO;
begin
  if HStdOut = INVALID_HANDLE_VALUE then Exit;

  Coord.X := 0;
  Coord.Y := 0;

  if GetConsoleScreenBufferInfo(HStdOut, CSBI) then
    Count := CSBI.dwSize.X * CSBI.dwSize.Y
  else
    Count := ScreenWidth * ScreenHeight;

  { Llenar la pantalla con espacios vacíos con el atributo gris/negro clásico }
  FillConsoleOutputCharacterA(HStdOut, ' ', Count, Coord, Written);
  FillConsoleOutputAttribute(HStdOut, $07, Count, Coord, Written);
  SetConsoleCursorPosition(HStdOut, Coord);
end;

function CheckSizeScreen : Boolean;
var
  CSBI: CONSOLE_SCREEN_BUFFER_INFO;
  NewWidth, NewHeight : Word;
begin
  Result := HStdOut <> INVALID_HANDLE_VALUE;
  if Result then
  begin
    if GetConsoleScreenBufferInfo(HStdOut, CSBI) then
    begin
      NewWidth := CSBI.srWindow.Right - CSBI.srWindow.Left + 1;
      NewHeight := CSBI.srWindow.Bottom - CSBI.srWindow.Top + 1;
      ScreenMode := smCO80;
    end
    else begin
      NewWidth := 80;
      NewHeight := 25;
      ScreenMode := smCO80;
    end;
    Result := (NewWidth = ScreenWidth) and (NewHeight = ScreenHeight);
  end;
end;

function ReSizeScreen : Boolean;
var
  CSBI: CONSOLE_SCREEN_BUFFER_INFO;
  NewWidth, NewHeight : Word;
begin
  Result := False;
  if HStdOut <> INVALID_HANDLE_VALUE then
  begin
    if GetConsoleScreenBufferInfo(HStdOut, CSBI) then
    begin
      NewWidth := CSBI.srWindow.Right - CSBI.srWindow.Left + 1;
      NewHeight := CSBI.srWindow.Bottom - CSBI.srWindow.Top + 1;
      ConsoleScreenRect.Assign(CSBI.srWindow.Left, CSBI.srWindow.Top,
                               CSBI.srWindow.Right, CSBI.srWindow.Bottom);
      ScreenMode := smCO80;
    end
    else begin
      NewWidth := 80;
      NewHeight := 25;
      ScreenMode := smCO80;
    end;

    Result := (NewWidth <> ScreenWidth) or (NewHeight <> ScreenHeight);
    if not Result then Exit;

    if NewWidth < CMinSizeTV.X  then
      NewWidth := CMinSizeTV.X;
    if NewHeight < CMinSizeTV.Y then
      NewHeight := CMinSizeTV.Y;

    ScreenWidth := NewWidth;
    ScreenHeight:= NewHeight;

    SizeScreenBuffer := ScreenWidth * ScreenHeight * SizeOf(Word);
    Memory.SetBufferSize(ScreenBuffer, SizeScreenBuffer);
    Memory.SetBufferSize(BackUpScreenBuffer, SizeScreenBuffer);

    AjustarVentanaConsolaPerfecta(ScreenWidth, ScreenHeight);
  end;
end;

function Screen_Buffer_Changed : Boolean;
var
  I : DWord;
  P1, P2 : PByte;
begin
  Result := True;
  P1 := ScreenBuffer;
  P2 := BackUpScreenBuffer;
  for I:=0 to SizeScreenBuffer-1 do
  begin
    Result := P1^ <> P2^;
    if Result then
      Break;
    Inc(P1);
    Inc(P2);
  end;
  if Result then
    Move(ScreenBuffer^, BackUpScreenBuffer^, SizeScreenBuffer);
end;

procedure UpdateScreenRect(X1, Y1, X2, Y2: Integer);
const
  sizeOfTCharInfo : Word = SizeOf(Winapi.Windows.TCHARINFO);
var
  BufferSize, BufferCoord: Winapi.Windows.TCOORD;
  WriteRegion: Winapi.Windows.TSmallRect;
  pBuf: PCharInfo;
  SrcPtr: PWord;
  I, TotalCells: Integer;
  WordCell: Word;
  //sizeOfTCharInfo : Word;
begin
  if (HStdOut = INVALID_HANDLE_VALUE) or (ScreenBuffer = nil) then Exit;

  //if DRIVERS.SizingWindows then
    //DRIVERS.SizingWindows := False;


  if not Screen_Buffer_Changed then Exit;

  TotalCells := ScreenWidth * ScreenHeight;


  if WinOutBuffer = nil then
  begin
    SizeOutWinBuf := TotalCells * sizeOfTCharInfo;
    Memory.NewBuffer(Pointer(WinOutBuffer), SizeOutWinBuf);
  end
  else if (TotalCells * sizeOfTCharInfo) <> SizeOutWinBuf then
  begin
    SizeOutWinBuf := TotalCells * sizeOfTCharInfo;
    Memory.SetBufferSize(Pointer(WinOutBuffer), SizeOutWinBuf);
  end;
  if WinOutBuffer = nil then Exit;

  try
    pBuf := WinOutBuffer;
    SrcPtr := PWord(ScreenBuffer);

    { 2. Traducimos celda por celda: desglosamos el Word de Pascal en Char y Atributo }
    for I := 0 to TotalCells - 1 do
    begin
      WordCell := SrcPtr^;

      { --- ALINEACIÓN QUIRÚRGICA TALIBÁN --- }
      { Forzamos a que el Word completo del carácter limpie su byte alto }
      WinOutBuffer[I].UnicodeChar := widechar(Word(Byte(Lo(WordCell))));

      { Asignamos el atributo de color en su Word correspondiente (bytes 2 y 3) }
      WinOutBuffer[I].Attributes := Hi(WordCell);

      Inc(SrcPtr);
      if pBuf^.AsciiChar <> #0 then //debug only
      begin
        pBuf := pBuf;
      end;

      Inc(pBuf);
    end;

    { 3. Configuramos la geometría exacta de la terminal }
    BufferSize.X := ScreenWidth;
    BufferSize.Y := ScreenHeight;

    BufferCoord.X := X1;
    BufferCoord.Y := Y1;

    WriteRegion.Left   := X1;
    WriteRegion.Top    := Y1;
    WriteRegion.Right  := X2;
    WriteRegion.Bottom := Y2;

    { 4. Volcamos el búfer traducido y alineado hacia la pantalla física }
    Winapi.Windows.WriteConsoleOutputA(
      HStdOut,
      WinOutBuffer,
      BufferSize,
      BufferCoord,
      WriteRegion
    );
  finally
    { 5. Liberamos el búfer temporal de forma segura }
  end;
end;

procedure ShowHideCursor(ShowOrHide : Boolean);
var
  CCI : TConsoleCursorInfo;
  ASizeCursor : DWord;
begin
  if (HStdOut = INVALID_HANDLE_VALUE) then Exit;
  GetConsoleCursorInfo(HStdOut, CCI);
  if KeyInsState then
    ASizeCursor := 25
  else
    ASizeCursor := 100;
  case ShowOrHide of
    True:
      begin
        if not CCI.bVisible then
        begin
          OldCursorInfo.dwSize := ASizeCursor;
          SetConsoleCursorInfo(HStdOut, OldCursorInfo);
        end;
      end;
    False:
      begin
        if CCI.bVisible then
        begin
          CCI.bVisible := False;
          CCI.dwSize := ASizeCursor;
          SetConsoleCursorInfo(HStdOut, CCI);
        end;
      end;
  end;
end;

function CursorIsShow : Boolean;
var
  CCI : TConsoleCursorInfo;
begin
  Result := False;
  if (HStdOut = INVALID_HANDLE_VALUE) then Exit;
  GetConsoleCursorInfo(HStdOut, CCI);
  Result := CCI.bVisible;
end;

procedure InvertStateINSkey;
var
  CCI : TConsoleCursorInfo;
begin
  if (HStdOut = INVALID_HANDLE_VALUE) then
  begin
    Exit;
  end;
  KeyInsState := not KeyInsState;
  GetConsoleCursorInfo(HStdOut, CCI);
  if KeyInsState then
    CCI.dwSize := 25
  else
    CCI.dwSize := 100;
  SetConsoleCursorInfo(HStdOut, CCI);
end;

function getStateKeyIns : Boolean;
begin
  Result := DRIVERS.KeyInsState;
end;

{ ******** EVENT MANAGER IMPLEMENTATION (WINDOWS CONSOLE) ******** }

var
  { Variables ocultas internas para la simulación del MouseAuto (repetición) }
  LastMouseEvent: TEvent;
  MouseAutoActive: Boolean;
  LastMouseTime: DWORD;

procedure InitEvents;
begin
  { El hardware en Windows ya está listo desde InitVideo. }
  { Inicializamos el contador de botones simulado si la API reporta soporte. }
  ButtonCount := 2; { Estándar en la arquitectura Win32/64 }
  MouseEvents := True;
  MouseReverse := False;
end;

procedure DoneEvents;
begin
  { No requiere liberar vectores de interrupción físicos de DOS ($33) }
end;

procedure ShowMouse;
begin
  { En consolas de Windows el cursor del mouse es controlado de forma nativa }
  { por el sistema operativo. Este procedimiento queda como stub estructural. }
end;

procedure HideMouse;
begin
  { Stub estructural por la misma razón que ShowMouse }
end;



function ParseKeyEvent(const KeyEvent: winapi.Windows.TKeyEventRecord): TKeyStrokeInfo;
var
  Flags: DWORD;
  HasShift, HasCtrl, HasAlt, HasAltGr: Boolean;
begin
  Flags := KeyEvent.dwControlKeyState;
  Result.VirtualCode := KeyEvent.wVirtualKeyCode;
  Result.ScanCode    := KeyEvent.wVirtualScanCode;
  Result.WChar       := KeyEvent.UnicodeChar;
  Result.asciiChar   := KeyEvent.AsciiChar;
  Result.IsDown      := KeyEvent.bKeyDown;
  Result.IsEnhanced  := (Flags and ENHANCED_KEY) <> 0;

  Result.CapsLock    := (Flags and CAPSLOCK_ON) <> 0;
  Result.NumLock     := (Flags and NUMLOCK_ON) <> 0;
  Result.ScrollLock  := (Flags and SCROLLLOCK_ON) <> 0;

  HasAltGr := ((Flags and RIGHT_ALT_PRESSED) <> 0) and
              ((Flags and LEFT_CTRL_PRESSED) <> 0);

  HasShift := (Flags and SHIFT_PRESSED) <> 0;

  HasCtrl  := ((Flags and RIGHT_CTRL_PRESSED) <> 0) or
              (((Flags and LEFT_CTRL_PRESSED) <> 0) and not HasAltGr);

  HasAlt   := ((Flags and LEFT_ALT_PRESSED) <> 0) or
              (((Flags and RIGHT_ALT_PRESSED) <> 0) and not HasAltGr);

  if HasShift and HasCtrl and HasAlt then
    Result.CTRLKEY :=ckSHIFTCTRLALT
  else if HasCtrl and HasAlt then
    Result.CTRLKEY := ckCTRLALT
  else if HasShift and HasAltGr then
    Result.CTRLKEY := ckSHIFTALTGR
  else if HasShift and HasAlt then
    Result.CTRLKEY := ckSHIFTALT
  else if HasShift and HasCtrl then
    Result.CTRLKEY := ckSHIFTCTRL
  else if HasAltGr then
    Result.CTRLKEY := ckALTGR
  else if HasAlt then
    Result.CTRLKEY := ckALT
  else if HasCtrl then
    Result.CTRLKEY := ckCTRL
  else if HasShift then
    Result.CTRLKEY := ckSHIFT
  else
    Result.CTRLKEY := ckNONE;
end;

function ParseMouseKey(const MouseEvent: winapi.Windows.TMouseEventRecord) : TMOUSEKEY;
var
  Flags : DWord;
  HasShift, HasCtrl, HasAlt, HasAltGr: Boolean;
begin
  Result := MW_NORMAL;
  Flags  := MouseEvent.dwControlKeyState;

  HasAltGr := ((Flags and RIGHT_ALT_PRESSED) <> 0) and
              ((Flags and LEFT_CTRL_PRESSED) <> 0);

  HasShift := (Flags and SHIFT_PRESSED) <> 0;

  HasCtrl  := ((Flags and RIGHT_CTRL_PRESSED) <> 0) or
              (((Flags and LEFT_CTRL_PRESSED) <> 0) and not HasAltGr);

  HasAlt   := ((Flags and LEFT_ALT_PRESSED) <> 0) or
              (((Flags and RIGHT_ALT_PRESSED) <> 0) and not HasAltGr);

  if HasShift and HasCtrl and HasAlt then
    Result := MW_SHIFT_CTRL_ALT
  else if HasCtrl and HasAlt then
    Result := MW_CTRL_ALT
  else if HasShift and HasAltGr then
    Result := MW_SHIFT_ALT_GR
  else if HasShift and HasAlt then
    Result := MW_SHIFT_ALT
  else if HasShift and HasCtrl then
    Result := MW_SHIFT_CTRL
  else if HasAltGr then
    Result := MW_ALT_GR
  else if HasAlt then
    Result := MW_ALT
  else if HasCtrl then
    Result := MW_CONTROL
  else if HasShift then
    Result := MW_SHIFT;
end;


const
  isKeyControl : boolean = false;

procedure ProcessWindowsEvent(const RecordIn: TInputRecord; var Event: TEvent);
var
  MW  : TMOUSEKEY;
  KSI : TKeyStrokeInfo;
  AW  : Word;
begin
  Event.What := evNothing;
  case RecordIn.EventType of
    KEY_EVENT:
      begin
        KSI := ParseKeyEvent(RecordIn.Event.KeyEvent);
        case KSI.IsDown of
          FALSE:
            begin
              if (KSI.VirtualCode = VK_MENU) and AltNumActive then
              begin
                AltNumActive := False;
                if (AltNumAccumulator > 0) and (AltNumAccumulator <= 255) then
                begin
                  Event.What := evKeyDown;
                  Event.CharCode := AnsiChar(AltNumAccumulator);
                  // En caracteres directos Alt, la parte alta es 0 o el byte crudo
                  Event.KeyCode := Byte(Event.CharCode);
                  Event.ScanCode := 0;
                end;

                //Reiniciamos el acumulador
                AltNumAccumulator := 0;
              end;
            end;
          TRUE:
            begin
              Event.What     := evKeyDown;
              Event.CharCode := #0;
              Event.ScanCode := WordRec(KSI.ScanCode).Lo;
              Event.KeyCode  := KSI.ScanCode shl 8;
              Event.MouseKey := MW_NORMAL;

              case KSI.CTRLKEY of
                ckNONE:
                  begin
                    Event.KeyCode := Event.KeyCode or Byte(KSI.asciiChar);
                    if isKeyControl then
                      isKeyControl := False
                    else begin
                      if KSI.asciiChar in [#128..#255] then
                        KSI.asciiChar :=ansiToOEMPAGE(KSI.asciiChar);
                      WordRec(Event.KeyCode).Lo := Ord(KSI.asciiChar);
                      Event.CharCode := KSI.asciiChar;
                    end;
                  end;
                ckSHIFT:
                  begin
                    Event.MouseKey:= MW_SHIFT;
                    case KSI.VirtualCode of
                      VK_F1..VK_F10:  //kbShiftF1..kbShiftF10
                        begin
                          Event.KeyCode := kbShiftF1;
                          WordRec(Event.KeyCode).Hi := WordRec(Event.KeyCode).Hi +
                                                       KSI.VirtualCode - VK_F1;
                        end;
                      VK_F11..VK_F12:
                        begin
                          Event.KeyCode := kbShiftF11 + (KSI.VirtualCode - VK_F11);
                        end;
                      VK_INSERT:
                        begin
                          Event.KeyCode := kbShiftIns;
                        end;
                      VK_DELETE:
                        begin
                          Event.KeyCode := kbShiftDel;
                        end;
                      VK_BACK:
                        begin
                          Event.KeyCode := kbShiftBack;
                        end;
                      VK_TAB:
                        begin
                          Event.KeyCode := kbShiftTab;
                        end;
                      VK_UP:
                        begin
                          Event.KeyCode := kbShiftUp;
                       end;
                      VK_DOWN:
                        begin
                          Event.KeyCode := kbShiftDown;
                        end;
                      VK_PRIOR:
                        begin
                          Event.KeyCode := kbShiftPgUp;
                        end;
                      VK_NEXT:
                        begin
                          Event.KeyCode := kbShiftPgDn;
                        end;
                      VK_END:
                        begin
                          Event.KeyCode := kbShiftEnd;   //kbShiftEnd; kbShiftHome; kbShiftLeft; kbShiftRight;
                        end;
                      VK_HOME:
                        begin
                          Event.KeyCode := kbShiftHome;
                        end;
                      VK_LEFT:
                        begin
                          Event.KeyCode := kbShiftLeft;
                        end;
                      VK_RIGHT:
                        begin
                          Event.KeyCode := kbShiftRight;
                        end
                      else begin
                        if KSI.asciiChar <> #0 then
                          Event.KeyCode := Event.KeyCode or Byte(ksi.asciiChar);
                      end;
                    end;
                  end;
                ckCTRL:
                  begin
                    Event.MouseKey := MW_CONTROL;
                    isKeyControl := True;
                    case KSI.VirtualCode of
                      VK_F1..VK_F10:  //kbCtrlF1..kbCtrlF10
                        begin
                          Event.KeyCode := kbCtrlF1;
                          WordRec(Event.KeyCode).Hi := WordRec(Event.KeyCode).Hi +
                                                       KSI.VirtualCode - VK_F1;
                        end;
                      VK_F11..VK_F12: //kbCtrlF11..kbCtrlF12
                        begin
                          Event.KeyCode := kbCtrlF11;
                          WordRec(Event.KeyCode).Hi := WordRec(Event.KeyCode).Hi +
                                                       KSI.VirtualCode - VK_F11;
                        end;
                      VK_BACK:
                        begin
                          Event.KeyCode := kbCtrlBack;
                        end;
                      VK_RETURN:
                        begin
                          Event.KeyCode := kbCtrlEnter;
                        end;
                      VK_PRIOR:
                        begin
                          Event.KeyCode := kbCtrlPgUp;
                        end;
                      VK_NEXT:
                        begin
                          Event.KeyCode := kbCtrlPgDn;
                        end;
                      VK_END:
                        begin
                          Event.KeyCode := kbCtrlEnd;
                        end;
                      VK_HOME:
                        begin
                          Event.KeyCode := kbCtrlHome;
                        end;
                      VK_LEFT:
                        begin
                          Event.KeyCode := kbCtrlLeft;
                        end;
                      VK_UP:
                        begin
                          Event.KeyCode := kbCtrlUp;
                        end;
                      VK_RIGHT:
                        begin
                          Event.KeyCode := kbCtrlRight;
                        end;
                      VK_DOWN:
                        begin
                          Event.KeyCode := kbCtrlDown;
                        end;
                      VK_SNAPSHOT:
                        begin
                          Event.KeyCode := kbCtrlPrtSc;
                        end;
                      VK_INSERT:
                        begin
                          Event.KeyCode := kbCtrlIns;
                        end;
                      VK_DELETE:
                        begin
                          Event.KeyCode := kbCtrlDel;
                        end
                      else begin
                        if KSI.asciiChar <> #0 then
                          Event.KeyCode := Event.KeyCode or Byte(ksi.asciiChar);
                      end;
                    end;
                    Exit;
                  end;
                ckALT:
                  begin
                    //Acumula código para obtener caracter del código ascii
                    if (KSI.VirtualCode >= VK_NUMPAD0) and (KSI.VirtualCode <= VK_NUMPAD9) then
                    begin
                      AltNumActive := True;
                      AltNumAccumulator := (AltNumAccumulator * 10) + (KSI.VirtualCode - VK_NUMPAD0);
                      Event.What := evNothing;
                    end
                    else if not AltNumActive then
                    begin
                      Event.MouseKey := MW_ALT;
                      case KSI.VirtualCode of
                        VK_F1..VK_F10:  //kbAltF1..kbAltF10
                          begin
                            Event.KeyCode := kbAltF1;
                            WordRec(Event.KeyCode).Hi := WordRec(Event.KeyCode).Hi +
                                                         KSI.VirtualCode - VK_F1;
                          end;
                        VK_F11..VK_F12: //kbAltF11..kbAltF12
                          begin
                            Event.KeyCode := kbAltF11;
                            WordRec(Event.KeyCode).Hi := WordRec(Event.KeyCode).Hi +
                                                         KSI.VirtualCode - VK_F11;
                          end;
                        else begin  //OTHER ALT + KEYS
                          if KSI.asciiChar <> #0 then
                          begin
                            Event.CharCode := #0;
                            if KSI.asciiChar in ['0'..'9'] then
                            begin
                              Event.KeyCode := kbAlt0;
                              AW := ord(KSI.asciiChar) - 48;
                              if AW <> 0 then
                                AW := 10 - AW;
                              TWord(Event.KeyCode).WordHi :=
                                    TWord(Event.KeyCode).WordHi - AW;
                            end
                            else begin
                              if KSI.asciiChar <> #0 then
                              begin
                                Event.KeyCode := GetAltCode(KSI.asciiChar);
                                if Event.KeyCode = 0 then
                                begin
                                  Event.KeyCode := Event.KeyCode or Byte(ksi.asciiChar);
                                  if Event.KeyCode = kbBack then
                                    Event.KeyCode := kbAltBack;
                                end;
                              end;
                            end;
                          end;
                        end;
                      end;
                    end;
                  end;
                ckALTGR:
                  begin
                    Event.MouseKey := MW_ALT_GR;
                    if (KSI.AsciiChar <> #0) then  //check bit0=1
                    begin
                      Event.CharCode := KSI.asciiChar;
                      Event.KeyCode := (KSI.ScanCode shl 8) or Byte(KSI.AsciiChar);
                    end;
                  end;
                ckSHIFTCTRL:
                  begin
                    Event.MouseKey := MW_SHIFT_CTRL;
                  end;
                ckSHIFTALT:
                  begin
                    Event.MouseKey := MW_SHIFT_ALT;
                  end;
                ckSHIFTALTGR:
                  begin
                    Event.MouseKey := MW_SHIFT_ALT_GR;
                  end;
                ckCTRLALT:
                  begin
                    Event.MouseKey := MW_CTRL_ALT;
                  end;
                ckSHIFTCTRLALT:
                  begin
                    Event.MouseKey := MW_SHIFT_CTRL_ALT;
                  end;
              end;
            end;
        end;
      end; //end case key event
    _MOUSE_EVENT:
      begin
        MW := ParseMouseKey(RecordIn.Event.MouseEvent);

        //Captura de coordenadas relativas basadas en la ventana de TV
        //1. Captura de coordenadas relativas basadas en la ventana de la terminal
        Event.Where.X := RecordIn.Event.MouseEvent.dwMousePosition.X;
        Event.Where.Y := RecordIn.Event.MouseEvent.dwMousePosition.Y;
        Event.Double := (RecordIn.Event.MouseEvent.dwEventFlags and DOUBLE_CLICK) <> 0;

        //2. Extraer los estados físicos de los botones del ratón de Windows
        Event.Buttons := 0;
        if (RecordIn.Event.MouseEvent.dwButtonState and FROM_LEFT_1ST_BUTTON_PRESSED) <> 0 then
          Event.Buttons := Event.Buttons or mbLeftButton;
        if (RecordIn.Event.MouseEvent.dwButtonState and RIGHTMOST_BUTTON_PRESSED) <> 0 then
          Event.Buttons := Event.Buttons or mbRightButton;

        Event.MouseKey := MW;

        // --- NUEVO: INTEGRACIÓN QUIRÚRGICA DE LA RUEDA DEL RATÓN (MOUSE WHEEL) ---
        if (RecordIn.Event.MouseEvent.dwEventFlags and mbWheel) <> 0 then // $0004 = MOUSE_WHEELED
        begin
          // Transformamos el evento de mouse en un evento de teclado virtual (evKeyDown)
          Event.What := evKeyDown;
          Event.CharCode := #0;

          // Evaluamos el bit más alto del dwButtonState para determinar la dirección del giro
          if SmallInt(HiWord(RecordIn.Event.MouseEvent.dwButtonState)) > 0 then
          begin
            case MW of
              MW_Normal: Event.KeyCode := kbUp;
              MW_ALT:    Event.KeyCode := kbPgup;
              MW_SHIFT:  Event.KeyCode := kbLeft;
            end;
          end
          else begin
            case MW of
              MW_Normal: Event.KeyCode := kbDown;
              MW_ALT:    Event.KeyCode := kbPgDn;
              MW_SHIFT:  Event.KeyCode := kbRight;
            end;
          end;
          Exit; // Salimos de inmediato inyectando el evento de movimiento al loop principal
        end;

        //3. --- RECONEXIÓN ATÓMICA DEL RATÓN CON EL LOOP MODAL ---
        //Si el S.O. reporta la bandera de movimiento, es un evMouseMove puro
        if (RecordIn.Event.MouseEvent.dwEventFlags and MOUSE_MOVED) <> 0 then
          Event.What := evMouseMove
        else begin
          //Si no hay movimiento, discriminamos por el estado físico de los botones
          if RecordIn.Event.MouseEvent.dwButtonState <> 0 then
            Event.What := evMouseDown
          else begin
            //¡SOLUCIÓN! Si dwButtonState es 0, el botón fue soltado.
            //Forzamos la desactivación del flag de botones para destrabar a TMenuView.Execute
            Event.What := evMouseUp;
            Event.Buttons := 0;
          end;
        end;

        //4. Almacenar el estado para la emulación automática del evMouseAuto posterior
        if Event.What = evMouseDown then
        begin
          LastMouseEvent := Event;
          MouseAutoActive := True;
          LastMouseTime := GetTickCount;
        end
        else if Event.What = evMouseUp then
        begin
          MouseAutoActive := False;
        end;
      end;
    WINDOW_BUFFER_SIZE_EVENT:
      begin
        Event.What := evCommand;
        Event.Command := cmResizeConsole;
      end;
    FOCUS_EVENT:
      begin
        Event.What := evFocus;
      end;
  end;
end;

procedure GetMouseEvent(var Event: TEvent);
var
  NumRead: DWORD;
  InputRec: TInputRecord;
begin
  Event.What := evNothing;
  if HStdIn = INVALID_HANDLE_VALUE then Exit;

  { Revisamos si hay eventos pendientes en la cola de Windows sin bloquear el hilo }
  GetNumberOfConsoleInputEvents(HStdIn, NumRead);
  if NumRead > 0 then
  begin
    ReadConsoleInput(HStdIn, InputRec, 1, NumRead);
    if NumRead > 0 then
      ProcessWindowsEvent(InputRec, Event);
  end;

  { Emulación de la repetición automática (evMouseAuto) si el usuario mantiene presionado el botón }
  if (Event.What = evNothing) and MouseAutoActive then
  begin
    { Si pasaron más de 200ms (ajustable por RepeatDelay), dispara un evento repetido }
    if GetTickCount - LastMouseTime > DWORD(RepeatDelay * 25) then
    begin
      Event := LastMouseEvent;
      Event.What := evMouseAuto;
      LastMouseTime := GetTickCount;
    end;
  end;
end;

procedure GetKeyEvent(var Event: TEvent);
var
  NumRead: DWORD;
  InputRec: TInputRecord;
begin
  Event.What := evNothing;
  if HStdIn = INVALID_HANDLE_VALUE then Exit;

  GetNumberOfConsoleInputEvents(HStdIn, NumRead);
  while NumRead > 0 do
  begin
    { Leemos el registro de la cola }
    ReadConsoleInput(HStdIn, InputRec, 1, NumRead);
    if NumRead > 0 then
    begin
      ProcessWindowsEvent(InputRec, Event);
      { Si capturamos un evento de teclado genuino, salimos del ciclo inmediatamente }
      if Event.What = evKeyDown then Exit;
      if (Event.What = evCommand) and (Event.Command = cmResizeConsole) then Exit;
      if Event.What = evFocus then
      begin
        Event.What := evNothing;
        if DRIVERS.IsConsoleResizing then
          Exit;
      end;
    end;
    { Si era un evento de mouse u otra señal, lo descarta y continúa buscando un KeyDown }
    GetNumberOfConsoleInputEvents(HStdIn, NumRead);
  end;
end;

function GetShiftState: Byte;
var
  Shift: Byte;
begin
  Shift := 0;

  { 1. Interrogamos de forma directa el estado físico en tiempo real de los modificadores }
  if Winapi.Windows.GetAsyncKeyState(VK_RSHIFT) < 0 then
    Shift := Shift or kbRightShift;

  if Winapi.Windows.GetAsyncKeyState(VK_LSHIFT) < 0 then
    Shift := Shift or kbLeftShift;

  if Winapi.Windows.GetAsyncKeyState(VK_CONTROL) < 0 then
    Shift := Shift or kbCtrlShift;

  if Winapi.Windows.GetAsyncKeyState(VK_MENU) < 0 then { Tecla ALT }
    Shift := Shift or kbAltShift;

  { 2. Para los interruptores con retención (Lock States), leemos el bit de conmutación }
  { Usamos GetKeyState que es síncrona con la cola de hilos de la terminal }
  if (Winapi.Windows.GetKeyState(VK_SCROLL) and $0001) <> 0 then
    Shift := Shift or kbScrollState;

  if (Winapi.Windows.GetKeyState(VK_NUMLOCK) and $0001) <> 0 then
    Shift := Shift or kbNumState;

  if (Winapi.Windows.GetKeyState(VK_CAPITAL) and $0001) <> 0 then
    Shift := Shift or kbCapsState;

  Result := Shift;
end;



{ Default system error handler routine }

{ ******** SYSTEM ERROR HANDLER ROUTINES ******** }

function SystemError(ErrorCode: Integer; Drive: Byte): Integer;
begin
  { Retorna 1 (Fail/Ignore) de manera predeterminada en entornos modernos }
  Result := 1;
end;

procedure InitSysError;
begin
  { Stub de compatibilidad: Inicializa los punteros de manejo de errores de la arquitectura TV }
  SysErrorFunc := SystemError;
  SysColorAttr := $4E4F;
  SysMonoAttr  := $7070;
  CtrlBreakHit := False;
end;

procedure DoneSysError;
begin
  { Stub de compatibilidad: No requiere liberar interrupciones físicas en Windows }
end;


{ ******** UTILITY ROUTINES: KEYBOARD SUPPORT ******** }

function GetAltChar(KeyCode: Word): AnsiChar;
begin
  { En TV, el byte alto de KeyCode suele contener el scan code de Alt + Tecla }
  { Mapeo clásico de combinaciones Alt comunes a su carácter ASCII correspondiente }
  case KeyCode of
    $1000..$1900: { Alt-Q hasta Alt-P }
      case KeyCode of
        $1000: Result := 'q'; $1100: Result := 'w'; $1200: Result := 'e';
        $1300: Result := 'r'; $1400: Result := 't'; $1500: Result := 'y';
        $1600: Result := 'u'; $1700: Result := 'i'; $1800: Result := 'o';
        $1900: Result := 'p';
        else Result := #0;
      end;
    $1E00..$2600: { Alt-A hasta Alt-L }
      case KeyCode of
        $1E00: Result := 'a'; $1F00: Result := 's'; $2000: Result := 'd';
        $2100: Result := 'f'; $2200: Result := 'g'; $2300: Result := 'h';
        $2400: Result := 'j'; $2500: Result := 'k'; $2600: Result := 'l';
        else Result := #0;
      end;
    $2C00..$3200: { Alt-Z hasta Alt-M }
      case KeyCode of
        $2C00: Result := 'z'; $2D00: Result := 'x'; $2E00: Result := 'c';
        $2F00: Result := 'v'; $3000: Result := 'b'; $3100: Result := 'n';
        $3200: Result := 'm';
        else Result := #0;
      end;
    else
      Result := #0;
  end;
end;

function GetAltCode(Ch: AnsiChar): Word;
begin
  { Devuelve el KeyCode compuesto (Scan code en byte alto) para un carácter Alt dado }
  case UpCase(Ch) of
    'Q': Result := $1000; 'W': Result := $1100; 'E': Result := $1200;
    'R': Result := $1300; 'T': Result := $1400; 'Y': Result := $1500;
    'U': Result := $1600; 'I': Result := $1700; 'O': Result := $1800;
    'P': Result := $1900; 'A': Result := $1E00; 'S': Result := $1F00;
    'D': Result := $2000; 'F': Result := $2100; 'G': Result := $2200;
    'H': Result := $2300; 'J': Result := $2400; 'K': Result := $2500;
    'L': Result := $2600; 'Z': Result := $2C00; 'X': Result := $2D00;
    'C': Result := $2E00; 'V': Result := $2F00; 'B': Result := $3000;
    'N': Result := $3100; 'M': Result := $3200;
    else Result := 0;
  end;
end;

function GetCtrlChar(KeyCode: Word): AnsiChar;
begin
  { El byte bajo contiene el carácter ASCII de control generado (Ctrl-A = 1, etc.) }
  if (Lo(KeyCode) >= 1) and (Lo(KeyCode) <= 26) then
    Result := AnsiChar(Chr(Lo(KeyCode) + 64))
  else
    Result := #0;
end;

function GetCtrlCode(Ch: AnsiChar): Word;
begin
  { Devuelve el código de tecla correspondiente a la combinación Ctrl }
  if UpCase(Ch) in ['A'..'Z'] then
    Result := Ord(UpCase(Ch)) - 64
  else
    Result := 0;
end;

function CtrlToArrow(KeyCode: Word): Word;
begin
  { En WordStar y Turbo Pascal clásico, Ctrl-E era Arriba, Ctrl-X Abajo, etc. }
  { Este mapeo de compatibilidad histórica traduce esos códigos a códigos de flechas extendidos }
  case Lo(KeyCode) of
    $05: Result := kbUp;    { Ctrl-E }
    $18: Result := kbDown;  { Ctrl-X }
    $13: Result := kbLeft;  { Ctrl-S }
    $04: Result := kbRight; { Ctrl-D }
    $01: Result := kbHome;  { Ctrl-A }
    $06: Result := kbEnd;   { Ctrl-F }
    $12: Result := kbPgUp;  { Ctrl-R }
    $03: Result := kbPgDn;  { Ctrl-C }
    else Result := KeyCode;
  end;
end;


{ ******** UTILITY ROUTINES: STRING ROUTINES ******** }
// NOTE: ******* Params must be an array of nativeInt. ************
procedure FormatStr(var ResultStr: ShortString; const FormatStr: ShortString; var Params);
var
  AAX, ABX    : TWord;
  ACX, ADX    : Word;
  ParOfs      : Word;
  DSSI, ESDI  : TSegOfs;
  pAX, BXAX   : TSegOfs;
  SSSP        : TSegOfs;
  Etiqueta    : Integer;
  stack       : array of UINT64;
  Buffer      : array[0..127] of ansichar;

  procedure PUSH(AREG : UINT64);
  var
    L : Integer;
  begin
    L := Length(stack);
    setLength(stack, L+1);
    stack[L] := AREG;
  end;

  function POP : UINT64;
  var
    L : Integer;
  begin
    Result := 0;
    L := Length(stack);
    if L > 0 then
    begin
      L := L - 1;
      Result := stack[L];
      setLength(stack, L);
    end;
  end;

  procedure ConvertChar;
  var
    AL : Byte;
  begin
    INC(ACX);                                              // INC	CX
    DEC(DSSI.Addr);                                        // DEC	SI
    {$IFDEF WIN64}
      AL := BXAX.RSeg.DataLoLo;
    {$ELSE}
      AL := BXAX.RSeg.DataLo;
    {$ENDIF}
    PAnsiChar(DSSI.Addr)^ := ansichar(AL);                 // MOV	[SI],AL
  end;                                                     // RET

  procedure ConvertStr;
  begin
    if BXAX.Addr = 0 then  //nil                           // MOV	DX,AX
    begin                                                  // OR	DX,BX
                                                           // JE	@@1
    end
    else begin                                             // MOV	SI,AX
      DSSI := BXAX;                                        // MOV	DS,BX
      AAX.WordLo := Byte(PAnsiChar(DSSI)^);                // LODSB
      INC(DSSI.Addr);
      TWORD(ACX).WordLo := AAX.WordLo;                     // MOV	CL,AL
    end;                                                   // @@1:	RET
  end;

  procedure ConvertNum;
  var
    ALabel : Integer;
    pCX    : TSegOfs;
  begin
    ALabel := 1;
    PUSH(DSSI.Addr);                                       // PUSH	SI
    repeat
      case ALabel of
        1:  //@@1:
          begin
            ADX := 0;                                      // XOR	DX,DX
            ADX := UINT64(BXAX.Addr) MOD ACX;              // XCHG	AX,BX / DIV	CX
            BXAX.Addr := BXAX.Addr DIV ACX;                // XCHG	AX,BX / DIV	CX
            INC(TWORD(ADX).WordLo, ORD('0'));              // ADD	DL,'0'
            if (TWORD(ADX).WordLo < (ORD('0') + 10)) then  // CMP	DL,'0'+10
              ALabel := 2                                  // JB	@@2
            else begin
              TWORD(ADX).WordLo := TWORD(ADX).WordLo +
                                 ORD('A') - ORD('0') - 10; // ADD	DL,'A'-'0'-10
              ALabel := 2;
            end;

          end;
        2:  //@@2:
          begin
            DEC(DSSI.Addr);                                // DEC	SI
            PAnsiChar(DSSI)^ :=                            // MOV	[SI],DL
                      ansichar(TWORD(ADX).WordLo);
            if BXAX.Addr <> 0 then                         // MOV	DX,AX / OR	DX,BX
              ALabel := 1                                  // JNE	@@1
            else begin
              pCX.Addr := POP;                             // POP	CX
              ACX := pCX.Addr - DSSI.Addr;                 // SUB	CX,SI
              ALabel := 3;
            end;
          end;
      end;
    until (ALabel = 3);
  end;                                                     // RET

  procedure ConvertDec;
  var
    AuxVal : NativeInt;
  begin
    AuxVal := NativeInt(BXAX.Addr);
    TWORD(ACX).WordLo := 10;                               // MOV	CL,10
    if AuxVal >= 0 then                                    // OR	BX,BX
      ConvertNum                                           // JNS	ConvertNum
    else begin
      BXAX.Addr := NativeInt(AuxVal * -1);                 // NEG	BX / NEG	AX / SBB	BX,0
      ConvertNum;                                          // CALL	ConvertNum
      AAX.WordLo := ORD('-');                              // MOV	AL,'-'
      INC(ACX);                                            // INC	CX
      DEC(DSSI.Addr);                                      // DEC	SI
      PAnsiChar(DSSI.Addr)^ := ansichar(AAX.WordLo); //negative sign
    end;
  end;

  procedure ConvertHex;
  begin
    TWORD(ACX).WordLo := 16;
    ConvertNum;
  end;

  procedure Convert;
  var
    Param : Pointer;
  begin
    XCHG(WORD(AAX), ADX);                                  // XCHG	AX,DX
    DSSI := TSegOfs(SSSP);                                 // LDS	SI,Params
    //LODSW: Load word at DS:[SI] into AX. Update SI=SI+2
    //2 llamadas a LODSW incr. SI = SI + 4

    Param := Pointer(Pointer(DSSI)^);                      // LODSW / XCHG	AX,BX
    BXAX := TSegOfs(Param);                                // LODSW / XCHG	AX,BX

    DSSI.Addr := DSSI.Addr + ParOfs;
    SSSP := DSSI;                                          // MOV	WORD PTR Params,SI

    ACX := 0;                                              // XOR	CX,CX

    DSSI := TSegOfs(@Buffer[12]);                          // LEA	SI,Buffer[12]
                                                           // PUSH	SS
                                                           // POP	DS
    TWORD(ADX).WordLo := TWORD(ADX).WordLo and $0DF;       // AND	DL,0DFH
    if TWORD(ADX).WordLo = ORD('C') then                   // CMP	DL,'C'
      ConvertChar                                          // JE	ConvertChar
    else if TWORD(ADX).WordLo = ORD('S') then              // CMP	DL,'S'
      ConvertStr                                           // JE	ConvertStr
    else if TWORD(ADX).WordLo = ORD('D') then              // CMP	DL,'D'
      ConvertDec                                           // JE	ConvertDec
    else if TWORD(ADX).WordLo = ORD('X') then              // CMP	DL,'X'
      ConvertHex;                                          // JE	ConvertHex
  end;                                                     // RET

begin
  FillChar(Buffer, SizeOf(Buffer), #0);
  FillChar(ResultStr, sizeOf(shortString), #0);
  Etiqueta := 1;
  ParOfs   := SizeOf(NativeInt);
  AAX := NullTWord;                                       // PUSH	BP
  ABX := AAX;                                             // MOV	BP,SP
                                                          // PUSH	WORD PTR Params
  ACX := 0;                                               // SUB	SP,12 / PUSH	DS
  ADX := 0;
  SSSP := TSegOfs(@Params);   //auxiliar register
  DSSI := TSegOfs(@FormatStr);                            // LDS	SI,Format
  ESDI := TSegOfs(@ResultStr);                            // LES	DI,Result
  INC(ESDI.Addr);   //ResultStr[1]                        // INC	DI

  // CLD: Clear Direction flag. SI will be incremented by // CLD
  // chain instructions: LODSB

  // LODSB: Load byte at DS:[SI] into AL. Update SI
  AAX.WordLo := Byte(PAnsiChar(DSSI)^);                   // CLD
  INC(DSSI.Addr);                                         // LODSB
  AAX.WordHi := 0;                                        // XOR	AH,AH
  XCHG(WORD(AAX), ACX);                                   // XCHG	AX,CX

  repeat
    case Etiqueta of
      1:  //@@1:
        begin
          if ACX = 0 then                                 // JCXZ	@@9
            Etiqueta := 9
          else begin
            AAX.WordLo := Byte(PAnsiChar(DSSI)^);         // LODSB
            INC(DSSI.Addr);
            DEC(ACX);                                     // DEC	CX
            if AAX.WordLo = Ord('%') then                 // CMP	AL,'%'
              Etiqueta := 3                               // JE	@@3
            else
              Etiqueta := 2; //continua
          end;
        end;
      2:  //@@2:
        begin
          //STOSB: Store byte in AL into ES:[DI]. Update SI.
          PAnsiChar(ESDI)^ := ansichar(AAX.WordLo);       // STOSB
          INC(ESDI.Addr);
          Etiqueta := 1;                                  // JMP	@@1
        end;
      3:
        begin
          if ACX = 0 then                                 // JCXZ	@@9
            Etiqueta := 9
          else begin
            AAX.WordLo := Byte(PAnsiChar(DSSI)^);         // LODSB
            INC(DSSI.Addr);
            DEC(ACX);                                     // DEC	CX
            if AAX.WordLo = Ord('%') then                 // CMP	AL,'%'
              Etiqueta := 2                               // JE	@@2
            else begin
               Word(ABX) := Ord(' ');                     // MOV	BX,' '
               ADX := 0;                                  // XOR	DX,DX
               if AAX.WordLo <> Ord('0') then             // CMP	AL,'0'
                 Etiqueta := 4                            // JNE	@@4
               else begin
                 ABX.WordLo := AAX.WordLo;                // MOV	BL,AL
                 Etiqueta := 4;
               end;
            end;
          end;
        end;
      4:  //@@4:
        begin
          if AAX.WordLo <> Ord('-') then                   // CMP	AL,'-'
            Etiqueta := 5                                  // JNE	@@5
          else begin
            INC(ABX.WordHi);                               // INC	BH
            if ACX = 0 then                                // JCXZ	@@9
              Etiqueta := 9
            else begin
              AAX.WordLo := Byte(PAnsiChar(DSSI)^);        // LODSB
              INC(DSSI.Addr);
              DEC(ACX);                                    // DEC	CX
              Etiqueta := 5;
            end;
          end;
        end;
      5:  //@@5: JB:Short Jump if first operand is Below second operand
        begin
          if AAX.WordLo < Ord('0') then                    // CMP	AL,'0'
            Etiqueta := 6                                  // JB	@@6
          else begin
            //JA: Short Jump if first operand is Above second operand
            if AAX.WordLo > Ord('9') then                  // CMP	AL,'9'
              Etiqueta := 6                                // JA	@@6
            else begin
              AAX.WordLo := AAX.WordLo - Ord('0');         // SUB	AL,'0'
              XCHG(WORD(AAX), ADX);                        // XCHG	AX,DX
              AAX.WordHi := 10;                            // MOV	AH,10
              WORD(AAX)  := AAX.WordLo * AAX.WordHi;       // MUL	AH
              AAX.WordLo := AAX.WordLo + TWORD(ADX).WordLo;// ADD	AL,DL
              XCHG(WORD(AAX), ADX);                        // XCHG	AX,DX
              if ACX = 0 then                              // JCXZ	@@9
                Etiqueta := 9
              else begin
                AAX.WordLo := Byte(PAnsiChar(DSSI)^);      // LODSB
                INC(DSSI.Addr);
                DEC(ACX);                                  // DEC	CX
                Etiqueta := 5;
              end;
            end;
          end;
        end;
      6:  //@@6:
        begin
          if AAX.WordLo <> Ord('#') then                   // CMP	AL,'#'
            Etiqueta := 10                                 // JNE	@@10
          else begin
            ADX := ADX SHL 1;                              // SHL	DX,1
            ADX := ADX SHL 1;                              // SHL	DX,1
            ADX := ADX + ParOfs;                           // ADD	DX,ParOfs
            SSSP.Addr := SSSP.Addr; //+ ADX;               // MOV	WORD PTR Params,DX
            Etiqueta := 1;                                 // JMP	@@1
          end;
        end;
      7:
        begin
          /////
        end;
      8:
        begin
          /////
        end;
      9:
        begin
          pAX := ESDI;                                     // XCHG	AX,DI
          ESDI := TSegOfs(@ResultStr);                     // LES	DI,Result
          pAX.Addr := pAX.Addr - ESDI.Addr;                // SUB	AX,DI
          DEC(pAX.Addr);
          {$IFDEF WIN64}
             AAX := TWord(pAX.RSeg.DataLo);
          {$ELSE}
             AAX := TWord(pAX.RSeg.Data);
          {$ENDIF}
          PAnsiChar(ESDI)^ := ansichar(AAX.WordLo);        // STOSB
          Etiqueta := 14;                                  // POP	DS / MOV	SP,BP / POP	BP
        end;                                               // RETF	12
      10:  //@@10:
        begin
          PUSH(DSSI.Addr);                                 // PUSH	DS / PUSH	SI
          PUSH(ACX);                                       // PUSH	CX
          PUSH(ADX);                                       // PUSH	DX
          PUSH(WORD(ABX));                                 // PUSH	BX

          try
            Convert;                                       // CALL	Convert
          except
            on E: Exception do
            begin
              ResultStr := shortString(E.ClassName + ': ' + E.Message);
              ResultStr := 'Error: ' + ResultStr;
              Exit;
            end;
          end;


          WORD(ABX) := POP;                                // POP	BX
          ADX := POP;                                      // POP	DX
          if ADX = 0 then                                  // OR	DX,DX
            Etiqueta := 12                                 // JE	@@12
          else begin
            if ACX > ADX then     //numero de decimales supera formato
              ACX := ADX;
            USUB(ADX, ACX, ADX);                           // SUB	DX,CX
            //ADX := ADX - ACX;
            if ADX <> 0 then
              Etiqueta := 12                               // JAE	@@12
            else begin
              if ABX.WordHi <> 0 then                      // OR	BH,BH
                Etiqueta := 11                             // JNE	@@11
              else begin
                DSSI.Addr := DSSI.Addr - ADX;   //OJO      // SUB	SI,DX
                Etiqueta := 11;                 //CON ESA DIRECCION
              end;
            end;
          end;
        end;
      11:  //@@11:
        begin
          ACX := ACX + ADX;                                // ADD	CX,DX
          ADX := 0;                                        // XOR	DX,DX
          Etiqueta := 12;
        end;
      12:  //@@12:
        begin
          if ABX.WordHi = 0  then                          // OR	BH,BH
            Etiqueta := 13                                 // JE	@@13
          else begin
            //REP: Repeat following MOVSB
               // Algorithm: --> check_cx:
               // if CX <> 0 then
               //   do following chain instruction (MOVSB)
               //   CX = CX - 1: --> go back to check_cx
               // else
               //   exit from REP cycle
               // MOVSB: Copy byte at DS:[SI] to ES:[DI]. Update SI and DI.
            while ACX <> 0 do                              // REP	MOVSB
            begin
              PAnsiChar(ESDI)^ := PAnsiChar(DSSI)^;
              INC(ESDI.Addr);
              INC(DSSI.Addr);
              DEC(ACX);
            end;
            Etiqueta := 13;
          end;
        end;
      13:  //@@13:
        begin
          XCHG(ACX, ADX);                                  // XCHG	CX,DX
          AAX.WordLo := ABX.WordLo;                        // MOV	AL,BL
          //REP STOSB: Store byte in AL into ES:[DI].
          while ACX <> 0 do                                // REP	STOSB
          begin
            PAnsiChar(ESDI)^ := AnsiChar(AAX.WordLo);
            INC(ESDI.Addr);
            DEC(ACX);
          end;
          XCHG(ACX, ADX);                                  // XCHG	CX,DX
          //REP	MOVSB: Copy byte at DS:[SI] to ES:[DI].
          //Update SI and DI.
          while ACX <> 0 do                                // REP	MOVSB
          begin
            PAnsiChar(ESDI)^ := PAnsiChar(DSSI)^;
            INC(ESDI.Addr);
            INC(DSSI.Addr);
            DEC(ACX);
          end;
          ACX := POP;                                      // POP	CX
          DSSI.Addr := POP;                                // POP	SI / POP	DS
          Etiqueta := 1;                                   // JMP	@@1
        end;
    end;
  until (Etiqueta = 14);
end;

function IsBlank(Ch: ansichar): Boolean;
begin
  Result := (Ch = ' ') or (Ch = #13) or (Ch = #10);
end;

function IsBlank(S: shortString): Boolean;
var
  I : Integer;
begin
  Result := True;
  for I:=1 to Length(S) do
  begin
    Result := IsBlank(S[I]);
    if not Result then
      Break;
  end;
end;

function TVHotKey(const S: shortString): ansichar;
var
  iPos: Integer;
begin
  iPos := Pos(shortString('~'), S);
  if iPos <> 0 then
    Result := ansichar(UpCase(S[iPos + 1]))
  else
    Result := #0;
end;


function ScanChar(var P; Offset, Size: DWord; C: ansichar): DWord;
var
  ESDI : TSegOfs;
  CX     : DWORD;
  DX     : DWORD;
  AL     : Byte;
  ZF     : Boolean;
begin
  //DX        := 0;
  //CX        := 0;                                      // CLD
  ESDI      := TSegOfs(@P);                              // LES	DI,P
  INC(ESDI.Addr, offset);                                // ADD	DI,&Offset
  DX        := Size;                                     // MOV	DX,Size
  DX        := DX - Offset;                              // SUB	DX,&Offset
  if Integer(DX) < 0 then                                // OR	DH,DH
  begin
    DX := 256;                                           // JZ	@@1
    Result := DX;                                        // MOV	DX,256
    Result := DWord(Result * DWORD(-1)); //$FFFFFF00
    Exit;
  end;

  ZF := False;
  CX := DX;                                              // @@1: MOV	CX,DX
  AL := Byte(C);                                         // MOV	AL, C
  while (CX <> 0) and (not ZF) do                        // REPNE	SCASB
  begin
    ZF := PByte(ESDI)^ = AL;
    INC(ESDI.Addr);
    DEC(CX);
  end;

  USUB(CX, DX, CX); //CX := CX - DX;                     // SUB	CX,DX
  UNOT(CX, CX);                                          // NEG	CX
  if DX > 0 then
    INC(CX);
  Result := CX;                                          // XCHG	AX,CX
end;


//Case Sensitive SCAN
function Scan(var Block; Size: Integer; Str: shortString): Integer;
var
  DSSI, ESDI : TSegOfs;
  ABX, ACX, ADX : DWORD;
  AAX : TDWORD;
  ZF, CF: Boolean;
  Etiqueta : Integer;
begin                                                      // PUSH    DS
  AAX := nullTDWord;
  ABX  := 0;
  ADX  := 0;
  ESDI := TSegOfs(@Block);                                 // LES     DI,Block
  DSSI := TSegOfs(@Str);                                   // LDS     SI,Str
  ACX  := Size;                                            // MOV     CX,Size
  if ACX = 0 then
    Etiqueta := 3                                          // JCXZ    @@3
  else begin                                               // CLD / Prepara inc. DI, SI
    AAX.DWordLo.WordLo := PByte(DSSI.Addr)^;                       // LODSB
    INC(DSSI.Addr);
    if AAX.DWordLo.WordLo < 1 then                         // CMP     AL,1
      Etiqueta := 5                                        // JB      @@5
    else if AAX.DWordLo.WordLo > 1 then
      Etiqueta := 1                                        // JA      @@1
    else begin
      AAX.DWordLo.WordLo := PByte(DSSI)^;                          // LODSB
      INC(DSSI.Addr);
      ZF := False;
      while (ACX <> 0) and (not ZF) do                     // REPNE   SCASB
      begin
        ZF := AAX.DWordLo.WordLo = PByte(ESDI)^;
        INC(ESDI.Addr);
        DEC(ACX);
      end;
      if not ZF then
        Etiqueta := 3                                      // JNE     @@3
      else
        Etiqueta := 5;                                     // JMP     @@5
    end;
  end;
  repeat
    case Etiqueta of
      1:  //@@1:
        begin
          AAX.DWordLo.WordHi := 0;                         // XOR     AH,AH
          ABX := DWORD(AAX);                               // MOV     BX,AX
          DEC(ABX);                                        // DEC     BX
          ADX := ACX;                                      // MOV     DX,CX
          CF := ADX < DWORD(AAX);                          // SUB     DX,AX
          if CF then
            Etiqueta := 3                                  // JB      @@3
          else begin                 //solo hacemos resta
            ADX := ADX - DWORD(AAX); //si ADX >= AAX
            AAX.DWordLo.WordLo := PByte(DSSI)^;            // LODSB
            INC(DSSI.Addr);
            INC(ADX, 2);                                   // INC     DX / INC     DX
            Etiqueta := 2;
          end;
        end;
      2:  //@@2:
        begin
          DEC(ADX);                                        // DEC     DX
          ACX := ADX;                                      // MOV     CX,DX
          ZF := False;
          while (ACX <> 0) and (not ZF) do                 // REPNE   SCASB
          begin
            ZF := AAX.DWordLo.WordLo = PByte(ESDI)^;
            INC(ESDI.Addr);
            DEC(ACX);
          end;
          if not ZF then
            Etiqueta := 3                                  // JNE     @@3
          else begin
            ADX := ACX;                                    // MOV     DX,CX
            ACX := ABX;                                    // MOV     CX,BX
            ZF := True;
            while (ACX <> 0) and (ZF) do                   // REP     CMPSB
            begin
              ZF := PByte(ESDI)^ = PByte(DSSI)^;
              INC(ESDI.Addr);
              INC(DSSI.Addr);
              DEC(ACX);
            end;
            if ZF then
              Etiqueta := 4                                // JE      @@4
            else begin
              if ACX >= ABX then
              begin
                //ACX := ACX - ABX;
                USUB(ACX, ABX, ACX);                       // SUB     CX,BX
                DSSI.Addr := DSSI.Addr + ACX;              // ADD     SI,CX
                ESDI.Addr := ESDI.Addr + ACX;              // ADD     DI,CX
              end
              else begin
                DSSI.Addr := DSSI.Addr + ACX - ABX;        // ADD     SI,CX
                ESDI.Addr := ESDI.Addr + ACX - ABX;        // ADD     DI,CX
                USUB(ACX, ABX, ACX);                       // SUB     CX,BX
                //ACX := ACX - ABX;
              end;

              INC(ESDI.Addr);                              // INC     DI
              ADX := ADX or ADX;                           // OR      DX,DX
              if ADX <> 0 then
                Etiqueta := 2                              // JNE     @@2
              else
                Etiqueta := 3;
            end;
          end;
        end;
      3:
        begin
          AAX := nullTDWord;                               // XOR     AX,AX
          Etiqueta := 6;                                   // JMP     @@6
        end;
      4:  //@@4:
        begin
          ESDI.Addr := ESDI.Addr - ABX;                    // SUB     DI,BX
          Etiqueta := 5;
        end;
      5:  //@@5:
        begin                                              // MOV     AX,DI
          DWORD(AAX) := ESDI.Addr - TSegOfs(@Block).Addr;  // SUB     AX,WORD PTR Block
          Etiqueta := 6;
        end;
      6:
        begin
          DEC(Integer(AAX));                               // DEC     AX
          Etiqueta := 7;
        end;
    end;
  until (Etiqueta = 7);
  Result := Integer(AAX);
end;                                                       // POP     DS

//Case NOT Sensitive SCAN
function IScan(var Block; Size: Integer; Str: shortString): Integer;
var
  S: shortString;
  DSSI, ESDI    : TSegOfs;
  ABX, ACX, ADX : DWORD;
  AAX : TDWord;
  ZF: Boolean;
  //CF: Boolean;
  C1, C2: Byte;
  Etiqueta : Integer;
begin                                                      // PUSH    DS
  FillChar(S[0], SizeOf(shortString), #0);
  ZF := False;
  //CF := ZF;
  AAX := nullTDWord;
  ADX := 0;
  ESDI := TSegOfs(@S);                                     // MOV     AX,SS
                                                           // MOV     ES,AX
                                                           // LEA     DI,S
  DSSI := TSegOfs(@Str);                                   // LDS     SI,Str
  AAX.DWordLo.WordHi := 0;                                 // XOR     AH,AH
  AAX.DWordLo.WordLo := PByte(DSSI)^;                      // LODSB
  INC(DSSI.Addr);
  PByte(ESDI)^ := AAX.DWordLo.WordLo;                      // STOSB
  INC(ESDI.Addr);
  ACX := DWORD(AAX);                                       // MOV     CX,AX
  ABX := DWORD(AAX);                                       // MOV     BX,AX
  if ACX = 0 then
    Etiqueta := 9                                          // JCXZ    @@9
  else  begin
    Etiqueta := 1;
  end;
  repeat
    case Etiqueta of
      1:
        begin
          AAX.DWordLo.WordLo := PByte(DSSI)^;             // LODSB
          INC(DSSI.Addr);
          if AAX.DWordLo.WordLo < ORD('a') then            // CMP     AL,'a'
            Etiqueta := 2                                  // JB      @@2
          else if AAX.DWordLo.WordLo > ORD('z') then       // CMP     AL,'z'
            Etiqueta := 2                                  // JA      @@2
          else begin
            AAX.DWordLo.WordLo := AAX.DWordLo.WordLo - $20;// SUB     AL,20H
            Etiqueta := 2;
          end;
        end;
      2:  //@@2:
        begin
          if ACX <> 0 then
          begin
            PByte(ESDI)^ := AAX.DWordLo.WordLo;            // STOSB
            INC(ESDI.Addr);
            DEC(ACX);
            if ACX <> 0 then
              Etiqueta := 1                                // LOOP    @@1
          end
          else begin
            ESDI.Addr := ESDI.Addr - ABX;                  // SUB     DI,BX
            DSSI := TSegOfs(@Block);                       // LDS     SI,Block
            ACX := Size;                                   // MOV     CX,Size
            if ACX = 0 then
              Etiqueta := 8
            else begin
              //ZF := False; CF :=  False;                 // CLD
              if ACX < ABX then                            // SUB     CX,BX
                Etiqueta := 8                              // JB      @@8
              else begin
                ACX := ACX - ABX;
                INC(ACX);                                  // INC     CX
                Etiqueta := 4; //continua
              end;
            end;
          end;
        end;
      4:  //@@4:
        begin
          AAX.DWordLo.WordHi := PByte(ESDI)^;              // MOV     AH,ES:[DI]
          AAX.DWordLo.WordHi := AAX.DWordLo.WordHi AND $DF;// AND     AH,$DF
          Etiqueta := 5;
        end;
      5: // @@5:
        begin
          AAX.DWordLo.WordLo := PByte(DSSI)^;              // LODSB
          INC(DSSI.Addr);
          AAX.DWordLo.WordLo := AAX.DWordLo.WordLo AND $DF;// AND     AL,$DF
          if AAX.DWordLo.WordLo = AAX.DWordLo.WordHi then  // CMP     AL,AH
            ZF := True;
          DEC(ACX);
          if (ACX > 0) and (not ZF) then                   // LOOPNE  @@5
            Etiqueta := 5
          else if NOT ZF then
          begin
            Etiqueta := 8;                                 // JNE     @@8
          end
          else begin
            DEC(DSSI.Addr);                                // DEC     SI
            ADX := ACX;                                    // MOV     DX,CX
            ACX := ABX;                                    // MOV     CX,BX
            Etiqueta := 6;  //continue
          end;
        end;
      6:  //@@6:
        begin
          while (ACX <> 0) and (ZF) do                     // REPE    CMPSB
          begin
            C1 := PByte(ESDI)^ AND $DF;
            C2 := PByte(DSSI)^ AND $DF;
            ZF := C1 = C2;
            //ZF := PByte(ESDI)^ = PByte(DSSI)^;
            INC(ESDI.Addr);
            INC(DSSI.Addr);
            DEC(ACX);
          end;
          if ZF then
            Etiqueta := 10                                 // JE      @@10
          else begin
            AAX.DWordLo.WordLo := PByte(DSSI.Addr-1)^;     // MOV     AL,DS:[SI-1]
            if AAX.DWordLo.WordLo < ORD('a') then          // CMP     AL,'a'
              Etiqueta := 7                                // JB      @@7
            else if AAX.DWordLo.WordLo > ORD('z') then     // CMP     AL,'z'
              Etiqueta := 7                                // JA     @@7
            else begin
              AAX.DWordLo.WordLo := AAX.DWordLo.WordLo - $20;// SUB     AL,20H
              Etiqueta := 7; //continue
            end;
          end;
        end;
      7:  //@@7:
        begin
          //if (ACX > 0) and
             //(AAX.DWordLo.WordLo = PByte(ESDI.Addr-1)^) then // CMP     AL,ES:[DI-1]
          if (AAX.DWordLo.WordLo = PByte(ESDI.Addr-1)^) then // CMP     AL,ES:[DI-1]
          begin
            //ZF := True;
            Etiqueta := 6;                                 // JE      @@6
          end
          else begin
            if ACX >= ABX then
            begin
              ACX := ACX - ABX;                          // SUB     CX,BX
              DSSI.Addr := DSSI.Addr + ACX;              // ADD     SI,CX
              ESDI.Addr := ESDI.Addr + ACX;              // ADD     DI,CX
            end
            else begin
              DSSI.Addr := DSSI.Addr + ACX - ABX;        // ADD     SI,CX
              ESDI.Addr := ESDI.Addr + ACX - ABX;        // ADD     DI,CX
              //ACX := ACX - ABX;                          // SUB     CX,BX
            end;

            INC(DSSI.Addr);                                // INC     SI
            ACX := ADX;                                    // MOV     CX,DX
            ACX := ACX OR ACX;                             // OR      CX,CX
            if ACX <> 0 then
              Etiqueta := 4                                // JNE     @@4
            else
              Etiqueta := 8; //contunue
          end;
        end;
      8:  //@@8:
        begin
          AAX := NULLTDWORD;                               // XOR     AX,AX
          Etiqueta := 11;                                  // JMP     @@11
        end;
      9:  //@@9:
        begin
          DWORD(AAX) := 1;                                 // MOV     AX, 1
          Etiqueta := 11;                                  // JMP     @@11
        end;
      10:  //@@10:
        begin
          DSSI.Addr := DSSI.Addr - ABX;                    // SUB     SI,BX
                                                           // MOV     AX,SI
          DWORD(AAX) := DSSI.Addr - TSegOfs(@Block).Addr;  // SUB     AX,WORD PTR Block
          INC(DWORD(AAX));                                 // INC     AX
          Etiqueta := 11;
        end;
      11:  //@@11:
        begin
          DEC(Integer(AAX));                               // DEC     AX
          Etiqueta := 12;
        end;
    end;
  until (Etiqueta = 12);
  Result := Integer(AAX);
end;                                                       // POP     DS

procedure TextToLine(var Text; Offset, Len: DWord; var Line: shortString);
var
  DSSI, ESDI : TSegOfs;
  AX : DWord;
begin
  DSSI := TSegOfs(@Text);                                // LDS	SI,Text
  INC(DSSI.Addr, Offset);                                // ADD	SI,&Offset
  ESDI := TSegOfs(@Line);                                // LES DI,Line
  AX := Len;                                             // MOV	AX,Length
  if AX > 255 then                                       //
    AX := 255;                                           // STOSB
  Move(PByte(DSSI.Addr)^, Line[1], AX);                  // XCHG	AX,CX
  Line[0] := ansichar(TDWord(AX).DWordLo.WordLo);        // REP	MOVSB
end;

function EndEllipsis(const S: ShortString; const MaxLen: Byte): ShortString;
begin
  if MaxLen <= 3 then
    Result := Copy(S, 1, MaxLen)
  else
    Result := Copy(S, 1, MaxLen - 3) + '...';
end;

function PathEllipsis(const Path: ShortString; MaxLen: Integer): ShortString;
var
  Inicio, TheEnd : ShortString;
  I, LenInicio   : Integer;
begin
  if MaxLen < 10 then
    Result := EndEllipsis(Path, MaxLen)
  else begin
    I := Length(Path);
    while (I > 0) and (Path[I] <> '\') and (Path[I] <> '/') do
      Dec(I);
    if (I = 0) or (I = Length(Path)) then
      Result := EndEllipsis(Path, MaxLen)
    else begin
      TheEnd := Copy(Path, I, MaxLen);
      LenInicio := MaxLen - Length(TheEnd) - 3;

      if LenInicio > 0 then
      begin
        Inicio := Copy(Path, 1, LenInicio);
        Result := Inicio + '...' + TheEnd;
      end
      else begin
        Result := '...' + Copy(TheEnd, Length(TheEnd) - (MaxLen - 4), MaxLen);
      end;
    end;
  end;
end;

function TextEllipsis(const sText : shortString; const MaxLen : Byte;
                       const Ellipsis : TTextEllipsis) : shortString;
var
  L : Byte;
begin
  L := Length(sText);
  if (L <= MaxLen) or (L = 0) or (MaxLen = 0) or (Ellipsis = TE_none) then
    Result := sText
  else begin
    if Ellipsis = TE_End then
      Result := EndEllipsis(sText, MaxLen)
    else
      Result := PathEllipsis(sText, MaxLen);
  end;
end;

function TextToLineText(sText : shortString; MaxLenLine : Integer) : TArray<shortString>;
var
  I, L, P, Y: Integer;
  S1        : shortString;
begin
  setLength(Result, 0);
  if (sText = '') or (MaxLenLine = 0) then Exit;

  L := Length(sText);
  P := 1;
  Y := 0;
  while P < L do
  begin
    I := 1;
    S1 := '';
    while (P <= L) and (I <= MaxLenLine) and (sText[P] <> #13) and (sText[P] <> #10) do
    begin
      S1 := S1 + sText[P];
      Inc(P);
      Inc(I);
    end;
    while (P < 255) and (sText[P] = #13) do
      Inc(P);
    while (P < 255) and (sText[P] = #10) do
      Inc(P);

    I := 1;
    while (I <= Length(S1)) and (s1[I] = ' ') do
      Inc(I);

    if (I > 1) then
    begin
      if I < Length(S1) then
        S1 := Copy(S1, I, 255);
    end;

    if S1 <> '' then
    begin
      Inc(Y);
      setLength(Result, Y);
      Result[Y-1] := s1;
    end;

    while (P <= L) and (sText[P] = ' ') do
      Inc(P);

    while (P <= L) and (sText[P] = #13) do
      Inc(P);

    while (P <= L) and (sText[P] = #10) do
      Inc(P);
  end;
end;

function shortToVal(sVal : shortString; var Value : Byte) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : Word) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : DWord) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : QWord) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : smallInt) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : Integer) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : int64) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : Real) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : Single) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : Double) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;

function shortToVal(sVal : shortString; var Value : NativeInt) : Boolean;
var
  S : String;
  Cod : Integer;
begin
  S := String(sVal);
  Val(S, Value, Cod);
  Result := Cod = 0;
end;


function ValToshort(var sVal : shortString; Value : Byte) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : Word) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : DWord) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : QWord) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : smallInt) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : Integer) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : int64) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : Real) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : Single) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : Double) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function ValToshort(var sVal : shortString; Value : NativeInt) : Boolean;
begin
  System.Str(Value, SVal);
  Result := sVal <> '';
end;

function getOpenPath(const SPathFile : FNameStr) : TArray<FNameStr>;
var
  Count, Len : Integer;
  iOfs       : Integer;
  S, S1      : shortString;

  procedure addPath(const sPath : FNameStr);
  begin
    Inc(Count);
    setLength(Result, Count);
    Result[Count-1] := sPath;
  end;

begin
  Count := 0;
  S     := SPathFile;
  Len := Length(S);
  repeat
    iOfs := DRIVERS.Scan(S[1], Len, '\');
    if iOfs > -1 then
    begin
      S1 := Copy(S, 1, iOfs);
      S := Copy(S, iOfs+2, Len-iOfs);
      Len := Length(S);

      addPath(S1);
    end;
  until (iOfs < 0) or (S = '');
  if S <> '' then
  begin
    addPath(S); //end of file
  end;
end;

function getLastPathOfPathFile(const SPathFile : FNameStr) : FNameStr;
var
  TA : TArray<FNameStr>;
  Dir: DirStr;
  FN : longNameStr;
  Ext: longExtStr;
begin
  TA := getOpenPath(SPathFile);
  if Length(TA) > 0 then
  begin
    Result := TA[Length(TA)-1];
    setLength(TA, 0);
  end
  else begin
    FSplit(SPathFile, Dir, FN, Ext);
    Result := FN + Ext;
  end;
end;

procedure PrintStr(const S: ShortString);
var
  Written: DWORD;
begin
  if Length(S) = 0 then Exit;

  if (HStdOut = INVALID_HANDLE_VALUE) then
  begin
    InitVideo;
  end;
  WriteConsoleA(HStdOut, @S[1], Length(S), Written, nil);
end;

procedure EnableConvertANSIFileNameToOEMPage(Enable : Boolean);
begin
  CovertAnsiFileNameToOEM := Enable;
end;

function IsENabledConvertANSIFileNameToOEMPage : Boolean;
begin
  Result := CovertAnsiFileNameToOEM;
end;

function GetTVPlatform : TTVPlatform;
begin
  {$IF Defined(WIN32)}
    Result := TV_WIN32;
  {$ELSEIF Defined(WIN64)}
    Result := TV_WIN64;
  {$ELSE}
    Result := TV_UNKNOWN;
  {$IFEND}
end;

function GetAppFileName: shortString;
begin
  Result := APP_NAME;
end;

function GetAppDirectory: shortString;
begin
  Result := APP_PATH;
end;

function GetAppDrive: shortString;
begin
  Result := Copy(APP_PATH, 1, 2);
end;

function RestoreDirectory : Boolean;
var
  oDir : PathStr;
  aDir : PathStr;
  sDir : String;
begin
  Result := True;
  sDir := System.SysUtils.GetCurrentDir;
  aDir := PathStr(sDir);
  if aDir[Length(aDir)] = '\' then
    Dec(aDir[0]);

  oDir := APP_PATH;
  if oDir[Length(oDir)] = '\' then
    Dec(oDir[0]);

  aDir := strUpper(aDir);
  oDir := strUpper(oDir);
  if aDir <> oDir then
    Result := System.SysUtils.SetCurrentDir(string(oDir));
end;

{$WARN SYMBOL_PLATFORM OFF}
  {$WARN SYMBOL_DEPRECATED OFF}
function FExpand(FileName: FNameStr) : PathStr;
var
  D : PathStr;
  FN: FNameStr;
  FE: longExtStr;
begin
  if (Length(FileName) > 1) and (FileName[2] = ':') then
  begin
    DRIVERS.FSplit(FileName, D, FN, FE);
    if (D <> '') and (FN <> '') then
    begin
      Result := D + '\' + FN + FE;
    end
    else if D <> '' then
      Result := D + '\'
    else
      Result := FileName;
  end
  else begin
    Result := APP_PATH;
    if Result[Length(Result)] <> '\' then
      Result := Result + '\';
    Result := Result + FileName;
  end;
end;

procedure FSplit(PathFile : shortString; var Dir, FileName, FileExt : shortString);
var
  iPos : Byte;
  sPath : String;
  sDir  : String;
  sFile : String;
  sExt  : String;
begin
  Dir := '';
  FileName := '';
  FileExt := '';
  if PathFile = '' then Exit;

  sPath  := String(PathFile);
  sDir   := System.SysUtils.ExtractFileDir(sPath);
  sFile  := System.SysUtils.ExtractFileName(sPath);
  sExt   := System.SysUtils.ExtractFileExt(sPath);

  Dir      := shortString(sDir);
  FileName := shortString(sFile);
  FileExt  := shortString(sExt);

  iPos := Pos(shortString('.'), FileName);
  if iPos > 0 then
    FileName := Copy(FIleName, 1, iPos-1);
end;

function FExtractName(PathFile : FNameStr) : FNameStr;
var
  Dir, FileName, FileExt : shortString;
begin
  FSplit(PathFile, Dir, FileName, FileExt);
  Result := FileName + FileExt;
end;

function FExtractDir(PathFile : FNameStr) : PathStr;
var
  Dir, FileName, FileExt : shortString;
begin
  FSplit(PathFile, Dir, FileName, FileExt);
  Result := Dir;
end;

function FExist(PathFile : shortString) : Boolean;
var
  Attr :Integer;
begin
  //Result := System.SysUtils.FileExists(String(PathFile));
  Attr   := GetFAttr(PathFile);

  Result := (Attr <> tvfaInvalid) and (Attr <> tvfaDirectory);
end;

function FSize(PathFile : shortString) : int64;
var
  P : PDosStream;
begin
  Result := 0;
  if PathFile <> '' then
  begin
    P := TDOSStream.Init(PathFile, stOpenRead);
    if P.Status = stOK then
      Result := P.GetSize;
    P.Done;
  end;
end;

function FDelete(PathFile : shortString; const RecycleBin : Boolean = True) : Boolean;
var
  ShOp      : winapi.ShellAPI.TSHFileOpStructA;
  ResultCode: Integer;
  sPath     : String;
  shPath    : FNameStr;
begin
  shPath := PathFile;
  if CovertAnsiFileNameToOEM then
    ConvertOEMPAGEToAnsi(@shPath[1], Length(shPath));
  if RecycleBin then
  begin

    sPath := String(shPath) + #0#0;

    FillChar(ShOp, SizeOf(ShOp), 0);
    ShOp.wFunc  := FO_DELETE;
    ShOp.pFrom  := PAnsiChar(AnsiString(sPath));
    ShOp.fFlags := FOF_ALLOWUNDO or FOF_NOCONFIRMATION or FOF_NOERRORUI or FOF_SILENT;
    ResultCode  := winapi.ShellAPI.SHFileOperationA(ShOp);

    Result := (ResultCode = 0) and (not ShOp.fAnyOperationsAborted);
    if Result then Exit;
  end;
  Result := System.SysUtils.DeleteFile(String(shPath));
end;

function FSearch(PathFile, Env : shortString) : shortString;
var
  shPath : FNameStr;
begin
  shPath := PathFile;
  if CovertAnsiFileNameToOEM then
    ConvertOEMPAGEToAnsi(@shPath[1], Length(shPath));

  if TFile.Exists(String(shPath)) then
  begin
    Result := shortString(TPath.GetFullPath(String(shPath)));
    Exit;
  end;
  Result := shortString(System.SysUtils.FileSearch(String(shPath), String(Env)));
end;

function FRename(OldFileName, NewFileName : FNameStr) : Boolean;
var
  Dir1, Dir2 : PathStr;
  N1, N2     : objects.longNameStr;
  E1, E2     : objects.longExtStr;
  F          : File;
  L          : Integer;
begin
  Result := (OldFileName <> NewFileName) and
            (OldFileName <> '') and (NewFileName <> '') and
            FExist(OldFileName) and (not FExist(NewFileName));

  Result := Result and IsFValid(NewFileName);

  if Result then
  begin
    FSplit(OldFileName, Dir1, N1, E1);
    FSplit(NewFileName, Dir2, N2, E2);
    Dir1 := strUpper(Dir1);
    Dir2 := strUpper(Dir2);
    Result := Dir1 = Dir2;
    if Result then
    begin
      AssignFile(F, String(OldFileName));
      {$I-}
        System.Rename(F, String(NewFileName));
      {$I+}
      L := IOResult;
      Result := L = 0;
    end;
  end;
end;

function SetFTime(AHandle : THandle; AFileDateTime : Longint) : Integer;
begin
  Result := -1;
  if (AHandle <> 0) and (AHandle <> INVALID_HANDLE_VALUE) then
    Result := System.SysUtils.FileSetDate(AHandle, AFileDateTime);
end;

function GetFTime(AHandle : THandle; var AFileDateTime : Longint) : Integer;
begin
  Result := -1;
  AFileDateTime := 0;
  if (AHandle <> 0) and (AHandle <> INVALID_HANDLE_VALUE) then
  begin
    AFileDateTime := System.SysUtils.FileGetDate(AHandle);
    Result := AFileDateTime;
  end;
end;

function GetFAttr(PathFile : shortString) : Integer;
var
  shPath : FNameStr;
  sPath  : String;
begin
  shPath := PathFile;
  if CovertAnsiFileNameToOEM then
    ConvertOEMPAGEToAnsi(@shPath[1], Length(shPath));

  sPath := String(shPath);
  Result := System.SysUtils.FileGetAttr(sPath);
end;

function SetFAttr(PathFile : shortString; Attr : Integer) : Integer;
var
  shPath : FNameStr;
  sPath  : String;
begin
  shPath := PathFile;
  if CovertAnsiFileNameToOEM then
    ConvertOEMPAGEToAnsi(@shPath[1], Length(shPath));

  sPath := String(shPath);
  Result := System.SysUtils.FileSetAttr(sPath, Attr);
end;

function GetEnv(Env : shortString) : shortString;
begin
  Result := shortString(GetEnvironmentVariable(String(Env)));
end;

function getFShort(const S : TSearchRec) : shortString;
var
  sAux : String;
begin
  Result := shortString(S.Name);
  sAux := String(S.FindData.cAlternateFileName);
  if sAux <> '' then
    Result := shortString(sAux);
end;

function CheckValidCharFile(const FN : FNameStr) : Boolean;
var
  I, Len : Integer;
  upFN   : FNameStr;
begin
  Result := False;
  upFN   := strUpper(FN);
  Len := Length(upFN);
  for I:=1 to Len do
  begin
    if upFN[I] in [#0..#31, '\', '/', ':', '*', '?', '"', '<', '>', '|'] then Exit;
  end;
  Result := True;
end;

//AExt UpperCase Format = '.ABC'

function isFSameExt(PathFile : FNameStr; const AExt : longExtStr = '') : Boolean;
var
  D   : DirStr;
  N   : longNameStr;
  E   : longExtStr;
begin
  FSplit(PathFile, D, N, E);
  E := strUpper(E);
  Result := AExt = E;
end;

//AExt Format = '.abc'

function isFValid(PathFile : FNameStr; const AExt : longExtStr = '') : Boolean;
var
  D   : DirStr;
  N   : longNameStr;
  E   : longExtStr;
  iP  : Integer;
  sAux: longExtStr;
  S   : TSearchRec;
  Dos : PDosStream;
  testPath : FNameStr;
begin
  FSplit(PathFile, D, N, E);
  if D <> '' then
  begin
    DosError := SearchFFirst(String(D), tvfaDirectory, S);
    Result := DosError = 0;
    if not Result then Exit;
    SearchFClose(S);
  end;
  if AExt <> '' then
  begin
    sAux := strUpper(AExt);
    E := strUpper(E);
    iP := Pos(shortString('.'), sAux);
    if iP > 0 then
      sAux := Copy(sAux, iP+1, Length(sAux)-iP+1);

    iP := Pos(shortString('.'), E);
    if iP > 0 then
      E := Copy(E, iP+1, Length(E)-iP+1);
    E := strUpper(E);

    Result := sAux = E;
    if not Result then Exit;
  end;
  Result := (N <> '');
  if Result then
  begin
    Result := CheckValidCharFile(N);
    if Result then
    begin
      testPath := D + '\' + N + '.testTV';
      Dos := TDosStream.Init(testPath, stCreate);
      Result := Dos.Status = stOK;
      Dos.Done;
      if Result then
        FDelete(testPath, False);
    end;
  end;
end;

function getFWinName(const S : TSearchRec) : shortString;
var
  sAux : String;
begin
  Result := shortString(S.Name);
  sAux := String(S.FindData.cFileName);
  if sAux <> '' then
    Result := shortString(sAux);
end;

function FWatchDirFirst(const Dir : PathStr) : THandle;
var
  sDir   : String;
  wDir   : PWideChar;
  shPath : FNameStr;
begin
  shPath := Dir;
  if CovertAnsiFileNameToOEM then
    ConvertOEMPAGEToAnsi(@shPath[1], Length(shPath));

  sDir := String(shPath);
  wDir := PWideChar(sDir);

  Result := FindFirstChangeNotification(
    wDir,
    False, // True Para monitorear carpetas recursivamente
    FILE_NOTIFY_CHANGE_FILE_NAME or  // Creación, borrado y rebname de archivos
    FILE_NOTIFY_CHANGE_DIR_NAME or   // Creación y borrado de carpetas
    FILE_NOTIFY_CHANGE_LAST_WRITE);  // Archivo fue modificado/guardado
end;

function FWatchDirNext(const Handle : THandle) : Boolean;
begin
  Result := FindNextChangeNotification(Handle);
end;

function FWatchDirClose(const Handle : THandle) : Boolean;
begin
  Result := FindCloseChangeNotification(Handle);
end;

procedure ForceEvent(const Handle : THandle);
begin
  if Handle <> INVALID_HANDLE_VALUE then
    winapi.Windows.SetEvent(Handle);
end;

function SearchFMatching(var S: TSearchRec): Integer;
var
  LocalFileTime: TFileTime;
begin
  while S.FindData.dwFileAttributes and S.ExcludeAttr <> 0 do
    if not FindNextFile(S.FindHandle, S.FindData) then
    begin
      Result := GetLastError;
      Exit;
    end;
  FileTimeToLocalFileTime(S.FindData.ftLastWriteTime, LocalFileTime);
  FileTimeToDosDateTime(LocalFileTime, LongRec(S.Time).Hi, LongRec(S.Time).Lo);
  S.Size := S.FindData.nFileSizeLow or Int64(S.FindData.nFileSizeHigh) shl 32;
  S.Attr := S.FindData.dwFileAttributes;
  S.Name := S.FindData.cFileName;
  Result := 0;
end;

procedure ClearSearchRec(var S : TSearchRec);
begin
  S.Name := '';
  FillChar(S, SizeOf(TSearchRec), 0);
  S.FindHandle := INVALID_HANDLE_VALUE;
end;

procedure doConvertAnsiFileNameToOEMPage(var S : TSearchRec);
var
  FN   : FNameStr;
  SName: String;
begin
  FN := shortString(S.Name);
  FN := ConvertAnsiToOEMPAGE(FN);
  S.Name := String(FN);

  SName := String(S.FindData.cFileName);
  FN := shortString(SName);
  FN := ConvertAnsiToOEMPAGE(FN);
  SName := String(FN);
  move(Pointer(SName)^, S.FindData.cFileName[0], Length(SName)*SizeOf(WideChar));

  SName := String(S.FindData.cAlternateFileName);
  FN := shortString(SName);
  FN := ConvertAnsiToOEMPAGE(FN);
  SName := String(FN);
  move(Pointer(SName)^, S.FindData.cAlternateFileName[0], Length(SName)*SizeOf(WideChar));
end;

function SearchFFirst(const Path: string; Attr: Integer;
                      var S: TSearchRec): Integer;
const
  tvfaSpecial = tvfaHidden or tvfaSysFile or tvfaDirectory;
  FIND_FIRST_EX_LARGE_FETCH = 2;
var
  shPath : FNameStr;
  sPath  : String;

begin
  ClearSearchRec(S);
  S.ExcludeAttr := not Attr and tvfaSpecial;
  sPath := Path;

  if CovertAnsiFileNameToOEM then
  begin
    shPath := FNameStr(sPath);
    ConvertOEMPAGEToAnsi(@shPath[1], Length(shPath));
    sPath := String(shPath);
  end;

  S.FindHandle := FindFirstFileEx(PWideChar(sPath), FindExInfoStandard,
                                  @S.FindData,
                                  FindExSearchNameMatch,
                                  nil,
                                  FIND_FIRST_EX_LARGE_FETCH);


  if S.FindHandle <> INVALID_HANDLE_VALUE then
  begin
    Result := SearchFMatching(S);
    if Result <> 0 then
      SearchFClose(S);
  end
  else
    Result := GetLastError;

  if (Result = 0) and (CovertAnsiFileNameToOEM) then
  begin
    doConvertAnsiFileNameToOEMPage(S);
  end;
end;

function SearchFNext(var S: TSearchRec) : Integer;
begin
  if FindNextFile(S.FindHandle, S.FindData) then
    Result := SearchFMatching(S)
  else
    Result := GetLastError;

  if (Result = 0) and (CovertAnsiFileNameToOEM) then
  begin
    doConvertAnsiFileNameToOEMPage(S);
  end;
end;

procedure SearchFClose(var S : TSearchRec);
var
  AHandle : THandle;
begin
  if S.FindHandle <> INVALID_HANDLE_VALUE then
  begin
    S.Name := '';
    AHandle := S.FindHandle;
    S.FindHandle := INVALID_HANDLE_VALUE;;
    try
      winapi.Windows.FindClose(AHandle);
    except
      on E: Exception do
      begin

      end;
    end;
  end;
end;

function EXEC(exePathFile : shortString; aParams : shortString; var MsgRet : shortString) : Boolean;
var
  RetVal  : uint64;
  pParams : PWideChar;
  shPath  : FNameStr;
begin
  shPath := exePathFile;
  if CovertAnsiFileNameToOEM then
    ConvertOEMPAGEToAnsi(@shPath[1], Length(shPath));

  MsgRet := 'EXEOK';
  if aParams = '' then
    pParams := nil
  else
    pParams := PChar(String(aParams));


  RetVal := Winapi.ShellAPI.ShellExecute(0, 'open',
                                         PChar(String(shPath)),
                                         pParams,
                                         nil,
                                         SW_SHOWNORMAL);

  Result := RetVal > 32;
  if not Result then
  begin
    case RetVal of
      0, SE_ERR_OOM:          MsgRet := 'OUT_OF_MEMORY';
      SE_ERR_FNF:             MsgRet := 'FILE_NOT_FOUND';
      SE_ERR_PNF:             MsgRet := 'PATH_NOT_FOUND';
      SE_ERR_ACCESSDENIED:    MsgRet := 'ACCESS_DENIED';
      SE_ERR_DLLNOTFOUND :    MsgRet := 'DLL_NOT_FOUND';
      SE_ERR_SHARE:           MsgRet := 'SHARING_VIOLATION';
      SE_ERR_ASSOCINCOMPLETE: MsgRet := 'ASSOC_INCOMPLETE';
      SE_ERR_DDETIMEOUT:      MsgRet := 'DDE_TIMEOUT';
      SE_ERR_DDEFAIL:         MsgRet := 'DDE_FAIL';
      SE_ERR_DDEBUSY:         MsgRet := 'DDE_BUSY';
      SE_ERR_NOASSOC:         MsgRet := 'NO_ASSOC';
    else
      MsgRet := 'FAIL_NOT_FOUND';
    end;
  end;
  DosError := RetVal;
end;

function EXEC(exePathFile : shortString; aParams : shortString) : Boolean;
var
  AMsg : shortString;
begin
  Result := EXEC(exePathFile, aParams, AMsg);
end;

function EXEC_CMD(DIR : shortString) : Boolean;
var
  StartupInfo: TStartupInfo;
  ProcessInfo: TProcessInformation;
  CommandLine: string;
begin
  FillChar(StartupInfo, SizeOf(StartupInfo), 0);
  StartupInfo.cb := SizeOf(StartupInfo);
  FillChar(ProcessInfo, SizeOf(ProcessInfo), 0);

  CommandLine := 'cmd.exe /k';
  if DIR <> '' then
  begin
    CommandLine := CommandLine + ' CD ' + String(DIR);
  end;

  Result := CreateProcess(nil, PChar(CommandLine), nil, nil, True, 0,
                          nil, nil, StartupInfo,ProcessInfo);
  if Result then
  begin
    CloseHandle(ProcessInfo.hProcess);
    CloseHandle(ProcessInfo.hThread);
  end;
end;

function LogicalDrives : DWORD;
begin
  Result := Winapi.Windows.GetLogicalDrives;
end;

function GetCurDrive: AnsiChar;
var
  Len: DWORD;
  Sdir : String;
  SshortDir : shortString;
begin
  Result := 'C';
  Sdir := system.SysUtils.GetCurrentDir;
  Len := Length(Sdir);
  if (Len > 0) then
  begin
    SshortDir := shortString(Sdir);
    if SshortDir[2] = ':' then
    begin
      Result := System.UpCase(SshortDir[1]);
    end;
  end;
end;

function DriveValid(Drive: ansiChar): Boolean;
var
  AllDrives : DWord;
  Bits32 : TBits32;
  Indx : Byte;
begin
  Result := False;
  AllDrives := DRIVERS.LogicalDrives;
  if AllDrives <> 0 then
  begin
    objects.MakeDWord32Bits(AllDrives, @Bits32);
    Drive := UpCase(Drive);
    Indx := Ord(Drive) - Ord('A');
    Result := Bits32[Indx] = 1;
  end;
end;

  {$WARN SYMBOL_DEPRECATED ON}
{$WARN SYMBOL_PLATFORM ON}

function GetRedirEntry(Entry: Word; Local, Net: Pointer): Boolean;
var
  Buffer: Pointer;
  EnumHandle: THandle;
  Count, BufferSize: DWORD;
  NetResource: PNetResourceA;
begin
  Result := False;
  if WNetOpenEnumA(RESOURCE_CONNECTED, RESOURCETYPE_DISK, 0, nil, EnumHandle) <> NO_ERROR then
    Exit;

  try
    BufferSize := 4096;
    Memory.NewBuffer(Buffer, BufferSize);
    Count := Entry + 1; // Le pedimos que lea hasta la posición que necesitamos


    if WNetEnumResourceA(EnumHandle, Count, Buffer, BufferSize) = NO_ERROR then
    begin
      NetResource := PNetResourceA(Buffer);
      Inc(NetResource, Entry);

      if Assigned(NetResource^.lpLocalName) then   // Ej: "Z:"
        PString(Local)^ := shortString(String(NetResource^.lpLocalName));

      if Assigned(NetResource^.lpRemoteName) then      // Ej: "\\servidor\compartido"
        PString(Net)^ := shortString(String(NetResource^.lpRemoteName));

      Result := True;
    end;
  finally
    WNetCloseEnum(EnumHandle);
    Memory.DisposeBuffer(Buffer);
  end;
end;



function GetFileVersion(exeName: shortString): shortString;
const
  c_StringInfo = 'StringFileInfo\040904E4\FileVersion';
var
  n, Len: Cardinal;
  Buf, Value: PChar;
begin
  Result := '';
  n := GetFileVersionInfoSize(PChar(String(exeName)), n);
  if n > 0 then
  begin
    Memory.NewBuffer(Pointer(Buf), n); //GetMe(Buf, n);
    try
      GetFileVersionInfo(PChar(String(exeName)), 0, n, Buf);
      if VerQueryValue(Buf, PChar(c_StringInfo), Pointer(Value), Len) then
      begin
        Result := shortString(Trim(Value));
      end;
    finally
      Memory.DisposeBuffer(Pointer(Buf)); //FreeMe(Buf, n);
    end;
  end;
end;

function GetInternalName(exeName: shortString): shortString;
const
  c_StringInfo = 'StringFileInfo\040904E4\InternalName';
var
  n, Len: Cardinal;
  Buf, Value: PChar;
begin
  Result := '';
  n := GetFileVersionInfoSize(PWideChar(String(exeName)), n);
  if n > 0 then
  begin
    Memory.NewBuffer(Pointer(Buf), n); //GetMe(Buf, n);
    try
      GetFileVersionInfo(PWideChar(String(exeName)), 0, n, Buf);
      if VerQueryValue(Buf, PChar(c_StringInfo), Pointer(Value), Len) then
      begin
        Result := shortstring(Trim(Value));
      end;
    finally
      Memory.DisposeBuffer(Pointer(Buf)); //FreeMe(Buf, n);
    end;
  end;
end;

function DefaultAppTitle : shortString;
var
  sApp: shortString;
  S: shortString;
  S1: shortString;
  pTV : TTVPlatform;
begin
  sApp := GetAppFileName;
  S := GetFileVersion(sApp);
  S1 := GetInternalName(sApp);
  Result := 'Tribute to Borland Turbo Vision -> ';

  pTV := GetTVPlatform;
  case pTV of
    TV_UNKNOWN:Result := Result + 'Running UNKNOWN';
    TV_WIN32:  Result := Result + 'Running WIN32';
    TV_WIN64:  Result := Result + 'Running WIN64';
  end;

  Result := Result + ' [' + sApp + ':';
  if S1 <> '' then
  begin
    Result := Result + ' ['+ S1;
  end;
  if S <> '' then
  begin
    if S1 <> '' then
      Result := Result + ' ';
    Result := Result + '(BUILD: ' + S + ')'
  end;
  if S1 <> '' then
    Result := Result + ']';
  Result := Result + ']';
end;

procedure TextColor(TxtColor: TCRTCOLOR);
begin
  LastTextColor := TempLastTextColor;
  TempLastTextColor := TxtColor;
  TEXT_ATRIBUTE:= (BYTE(TxtColor) and $0F) or (TEXT_ATRIBUTE and $F0);
end;

procedure TextBackground(bgColor: TCRTCOLOR);
begin
  LastBkgColor := TempLastBkgColor;
  TempLastBkgColor := bgColor;
  TEXT_ATRIBUTE:= (BYTE(bgColor) shl 4) or (TEXT_ATRIBUTE and $0F);
end;


function getTextAttribute(ATextColor, ABackGroundColor : TCRTCOLOR) : Byte;
begin
  TextColor(ATextColor);
  TextBackground(ABackGroundColor);
  Result := TEXT_ATRIBUTE;
end;

procedure SetTextAndBGDColor(ATextColor, ABackGroundColor : TCRTCOLOR);
begin
  if HStdOut = INVALID_HANDLE_VALUE then Exit;
  TEXT_ATRIBUTE := getTextAttribute(ATextColor, ABackGroundColor);
  SetConsoleTextAttribute(HStdOut, TEXT_ATRIBUTE);
end;

procedure GetBkFrGoundColors(Color : Byte; var BKGround, FRGround : TCRTCOLOR);
var
  B1, B2 : Byte;
  P, P1  : TBits8;
begin
  MakeByte8Bits(Color, @P);
  FillChar(P1, SizeOf(TBits8), 0);
  Move(P[0], P1[0], 4);
  Make8BitsByte(B1, @P1);
  FillChar(P1, SizeOf(TBits8), 0);
  Move(P[4], P1[0], 4);
  Make8BitsByte(B2, @P1);
  BKGround := TCRTCOLOR(B2);
  FRGround := TCRTCOLOR(B1);
end;

procedure GotoXY(X, Y : smallInt);
var
  Coord :TCoord;
begin
  if HStdOut = INVALID_HANDLE_VALUE then Exit;

  Coord.X:= X + ConsoleScreenRect.A.X; // - 1;
  Coord.Y:= Y + ConsoleScreenRect.A.Y; // - 1;
  SetConsoleCursorPosition(HStdOut, Coord);
end;

function WhereX: smallInt;
var
  CBI: TConsoleScreenBufferInfo;
begin
  Result := -1;
  if HStdOut = INVALID_HANDLE_VALUE then Exit;
  GetConsoleScreenBufferInfo(HStdOut, CBI);
  Result:= TCoord(CBI.dwCursorPosition).X - ConsoleScreenRect.A.X + 1;
end;

function WhereY: smallInt;
var
  CBI: TConsoleScreenBufferInfo;
begin
  Result := -1;
  if HStdOut = INVALID_HANDLE_VALUE then Exit;
  GetConsoleScreenBufferInfo(HStdOut, CBI);
  Result:= TCoord(CBI.dwCursorPosition).Y - ConsoleScreenRect.A.Y + 1;
end;

function GetCh(handle: THandle): ansiChar;
var
  nEvents : Cardinal;
  events : array of TInputRecord;
  EventsRead : Cardinal;
  I : Integer;
begin
  Result := #0;
  repeat
    GetNumberOfConsoleInputEvents(handle, nEvents);
    if nEvents > 0 then
    begin
      SetLength(events, nEvents);
      for I:=0 to nEvents-1 do
      begin
        ReadConsoleInput(handle, events[0], 1, EventsRead);
        if (events[0].EventType = key_event) and (events[0].Event.KeyEvent.bKeyDown) then
        begin
          Result := events[0].Event.KeyEvent.AsciiChar;
          Break;
        end;
      end;
    end;
  until (Result <> #0) or (nEvents =0);
end;

function KeyAvail(Handle: THandle): Boolean;
var
  I, NumEvents: Cardinal;
  Events : array of TInputRecord;
begin
  Result := False;
  if not winapi.Windows.GetNumberOfConsoleInputEvents(Handle, NumEvents) then Exit;
  if NumEvents > 0 then
  begin
    SetLength(Events, NumEvents);
    winapi.Windows.PeekConsoleInput(Handle, Events[0], NumEvents, NumEvents);
    for I:= 0 to NumEvents-1 do
    begin
      if (Events[i].EventType = key_event) and (Events[i].Event.KeyEvent.bKeyDown) then
      begin
        Result := true;
        Break;
      end;
    end;
  end;
end;

function KeyPressed : Boolean;
begin
  Result := True;
  if HStdIn <> INVALID_HANDLE_VALUE  then
    Result := KeyAvail(HStdIn);
end;

function ReadKey : ansiChar;
begin
  Result := #13;
  if HStdIn <> INVALID_HANDLE_VALUE  then
  begin
    if KeyPressed then
      Result := GetCh(HStdIn)
    else
      Result := #0;
  end;
end;

function WaitKey : ansichar;
begin
  while not KeyPressed do
  begin

  end;
  Result := ReadKey;
end;

function WaitKey(CAnsis : TCAnsi) : ansichar;
begin
  if CAnsis = [] then
    Result := WaitKey
  else begin
    repeat
      Result := WaitKey;
      if not (Result in CAnsis) then
        Result := #0;
    until Result <> #0 ;
  end;
end;


procedure CriticalAcquire;
begin
  FCritical.Acquire;
end;

procedure CriticalRelease;
begin
  FCritical.Release;
end;

procedure SetAppMaxSpeed(const State : Boolean);
begin
  DRIVERS.APP_MAX_SPEED := State;
end;

function GetStateMaxSpeed : Boolean;
begin
  Result := DRIVERS.APP_MAX_SPEED;
end;

function TickCount : NativeInt;
begin
  Result := winapi.Windows.GetTickCount;
end;

function NowDateTime : Double;
begin
  Result := System.SysUtils.Now;
end;

function DeltaTime(FromTime : Double) : Double;
var
  T : Double;
begin
  T := NowDateTime;
  if T > FromTime then
    Result := T - FromTime
  else
    Result := FromTime - T;
end;

function GetTimeFrom(FromTime : Double; var H, M, S, S1000 : word) : Double;
begin
  Result := FromTime;
  System.SysUtils.DecodeTime(FromTime, H, M, S, S1000);
end;

function GetTimeFrom(FromTime : Double; var H, M, S : word) : Double;
var
  S1000 : Word;
begin
  Result := GetTimeFrom(FromTime,  H, M, S, S1000);
end;

function GetTimeFrom(FromTime : Double; var H, M, S : NativeInt) : Double;
var
  aH, aM, aSec : word;
begin
  Result := GetTimeFrom(FromTime, aH, aM, aSec);
  H := NativeInt(aH);
  M := NativeInt(aM);
  S := NativeInt(aSec);
end;

function strUpper(const shortS : shortString) : shortString;
var
  I : Byte;
begin
  Result := '';
  for I:=1 to Length(shortS) do
    Result := Result + System.UpCase(shortS[I]);
end;

function ClearNullansiChar(const sStr : shortString; const ToUpper : Boolean = False) : shortString;
var
  I : Byte;
begin
  Result := '';
  for I:=1 to Length(sStr) do
  begin
    if sStr[I] <> #0 then
    begin
      if ToUpper then
        Result := Result + System.UpCase(sStr[I])
      else
        Result := Result + sStr[I];
    end;
  end;
end;

function shortReplaceChar(const sShort : shortString; oldChar, newChar : ansiChar) : shortString;
var
  I : Integer;
begin
  Result := '';
  for I:=1 to Length(sShort) do
  begin
    if sShort[I] = oldChar then
    begin
      if NewChar <> #0 then
        Result := Result + newChar;
    end
    else
      Result := Result + sShort[I];
  end;
end;

function GetWindowErrorString(const WinError : DWord) : String;
var
  Len  : Cardinal;
  pBuf : Pointer;
  hBuf : Cardinal;
  hBuf2: Cardinal;
  P2   : Pointer;
begin
  Result := 'NO ERROR / CODE: SUCCESS';
  if (WinError <> 0) then
  begin
    hBuf:= LocalAlloc(LPTR, SizeOf(NativeInt));
    pBuf:= Pointer(hBuf);
    Len := Winapi.Windows.FormatMessage(FORMAT_MESSAGE_FROM_SYSTEM or
                                        FORMAT_MESSAGE_IGNORE_INSERTS or
                                        FORMAT_MESSAGE_ALLOCATE_BUFFER,
                                        nil,
                                        WinError,
                                        LANG_SYSTEM_DEFAULT,
                                        pBuf,
                                        0,
                                        nil);
    P2 := Pointer(pBuf^);
    if (Len <> 0) and (assigned(P2)) then
    begin
      Result := 'Error Code: ' + inttostr(WinError) + ' -> ' +
                 String(PWideChar(P2));
      hBuf2 := Cardinal(pBuf^);
      LocalFree(hBuf2);
    end;
    LocalFree(hBuf);
  end;
end;


function FindResourceFromWinAPI(Module : THMODULE; ResName : shortString; RezType : PString) : THRSRC;
var
  wcResName, wcRezType :PWideChar;
  LModule: PLibModule;
begin
  wcResName := PWideChar(String(ResName));
  wcRezType := PWideChar(RezType);
  LModule := LibModuleList;
  while Assigned(LModule) do
  begin
    if (LModule.Instance <> 0) then
    begin
      Result := FindResource(LModule.Instance, wcResName, wcRezType);
      if (Result <> 0) then
        Exit
      else begin
        Result := FindResource(0, wcResName, wcRezType);
        if Result <> 0 then
        begin
          Exit;
        end;
      end;
    end;
    LModule := LModule^.Next;
  end;
  Result := 0;
end;

function SizeOfResourceFromWinAPI(Module : THMODULE; ResInfo: THRSRC): DWORD;
begin
  Result := Winapi.Windows.SizeofResource(Module, ResInfo);
end;

function LoadResourceFromWinAPI(Module : THMODULE; ResInfo: THRSRC) : THGLOBAL;
begin
  Result := Winapi.Windows.LoadResource(Module, ResInfo);
end;

function LockResourceFromWinAPI(hResData: THGLOBAL) : Pointer;
begin
  Result := Winapi.Windows.LockResource(HResData);
end;

function SaveEmbeddedFileFromResource(IdRes : shortString;
                                      PathFile : FNameStr;
                                      const TV_RT : PString = TV_RT_RCDATA) : boolean;
var
  Rez  : PWinResourceStream;
  DOS  : PDosStream;
  Buff : Pointer;
  Size : int64;
begin
  Result := DRIVERS.isFValid(PathFile);
  if not Result then Exit;

  Rez := TWinResourceStream.Init(IdRes, TV_RT);
  Result := Rez.Status = stOK;
  if Result then
  begin
    Rez.Seek(0);
    Size := Rez.GetSize;
    if Size > 0 then
    begin
      Memory.NewBuffer(Buff, Size);
      Rez.Read(Buff^, Size);

      DOS := TDosStream.Init(PathFile, stCreate);
      DOS.Write(Buff^, Size);
      DOS.Done;

      Memory.DisposeBuffer(Buff);
    end;
  end;
  Rez.Done;
end;

procedure MaximizeConsole;
begin
  if HWNDConsole <> 0 then
  begin
    winapi.Windows.ShowWindow(HWNDConsole, SW_MAXIMIZE);
    OBJECTS.WaitTime(250);
  end;
end;

function GetDriveWinHandle : HWND;
begin
  Result := HWNDConsole;
end;

//TVUtilWindowClass
function FindWndProcMem(P: Pointer; DataTest: Pointer): Boolean;
var
  Wnd: HWND;
  pDMP : PDataWndMethodProc;
begin
  Result := False;
  if (DataTest <> nil) and (P <> nil) then
  begin
    Wnd := NativeInt(DataTest^);
    pDMP := PDataWndMethodProc(P);
    Result := pDMP^.Handle = Wnd;
  end;
end;

function TVWndProc(Window: HWND; AMsg: UINT; WParam: WPARAM; LParam: WPARAM): LRESULT; stdcall;
var
  pDMP : PDataWndMethodProc;
  RMsg : TMessage;
  AMethod: TTVWndProc;
begin
  pDMP := Memory.FirstThatBuffer(@FindWndProcMem, @Window);
  if pDMP <> nil then
  begin
    RMsg.Msg := AMsg;
    RMsg.WParam := WPARAM;
    RMsg.LParam := LParam;
    AMethod := TTVWndProc(ProcedureToMethod(pDMP^.Self, @pDMP^.WndProc));
    Result := AMethod(Window, RMsg);
  end
  else begin
    Result := DefWindowProc(Window, AMsg, WPARAM, LParam);
  end;
end;

function TVAllocateHWnd(Self : TVObject; AMethod: TTVWndProc): HWND;
var
  TempClass: TWndClass;
  ClassReg : Boolean;
  pDMP     : PDataWndMethodProc;
begin
  TVUtilWindowClass.hInstance := HInstance;

  ClassReg := GetClassInfo(HInstance, TVUtilWindowClass.lpszClassName, TempClass);

  if (not ClassReg) or (TempClass.lpfnWndProc <> @DefWindowProc) then
  begin
    if ClassReg then
    begin
      Winapi.Windows.UnregisterClass(TVUtilWindowClass.lpszClassName, HInstance);
    end;
    Winapi.Windows.RegisterClass(TVUtilWindowClass);
  end;
  Result := CreateWindowEx(WS_EX_TOOLWINDOW, TVUtilWindowClass.lpszClassName,
                           '', WS_POPUP, 0, 0, 0, 0, 0, 0, HInstance, nil);
  if Assigned(AMethod) then
  begin
    Memory.NewBuffer(Pointer(pDMP), SizeOf(TDataWndMethodProc));
    pDMP^.Handle  := Result;
    pDMP^.Self    := Self;
    pDMP^.WndProc := AMethod;
    pDMP^.PtrProc := Pointer(SetWindowLongPtr(Result, GWLP_WNDPROC, IntPtr(@TVWndProc)));
  end;
end;

procedure TVDeallocateHWnd(Wnd: HWND);
var
  Instance: Pointer;
  pDMP : PDataWndMethodProc;
begin
  Instance := Pointer(GetWindowLongPtr(Wnd, GWLP_WNDPROC));
  DestroyWindow(Wnd);
  if Instance <> @DefWindowProc then
  begin
    pDMP := Memory.FirstThatBuffer(@FindWndProcMem, @Wnd);
    if pDMP <> nil then
      Memory.DisposeBuffer(Pointer(pDMP));
  end;
end;

procedure WindowsaQueue;
var
  Msg: TMsg;
begin
  while PeekMessage(Msg, 0, 0, 0, PM_REMOVE) do
  begin
    TranslateMessage(Msg);
    DispatchMessage(Msg);
  end;
  ExecuteSyncronize;
end;

function SingleWait(Handle : THandle; ATime : DWORD) : DWord;
begin
  Result := winapi.Windows.WaitForSingleObject(Handle, ATime);
end;


{ windows associations }
function GetWindowsAssocc(FarProc : Pointer; DataTest : Pointer) : Boolean;
var
  CallProc : TTVCallBackAssoc;


  KeyList   : PCollection;
  ExtName   : string;
  Buffer    : array[0..MAX_PATH] of WideChar;
  BufferSize: DWORD;
  HRes      : HRESULT;
  I         : Integer;
  P         : PStringLine;
begin
  Result := FarProc <> nil;
  if not Result then Exit;
  CallProc := TTVCallBackAssoc(FarProc);

  KeyList := getListWinReg(System.UIntPtr(WIN_HKEY_CLASSES_ROOT));
  try
    for I:=0 to KeyList.Count-1 do
    begin
      P := KeyList.At(I);
      ExtName := String(P.Line);
      BufferSize := Length(Buffer);
      HRes := AssocQueryString(ASSOCF_NOTRUNCATE,
                               ASSOCSTR_EXECUTABLE, //ASSOCSTR_COMMAND, // <- IMPORTANTE: ASSOCSTR_COMMAND te da la ruta + los parámetros (ej: notepad.exe "%1")
                               PWideChar(ExtName),
                               'open',
                               Buffer,
                               @BufferSize);
      if HRes = S_OK then
        CallProc(ExtName, String(Buffer), DataTest);
    end;
  finally
    KeyList.Done;
  end;


end;




procedure InitVar;
begin
  ButtonCount:= 0;
  MouseEvents:= False;
  MouseReverse:= False;
  DoubleDelay:= 8;
  RepeatDelay:= 8;

  SaveInt09:= nil;
  SysErrorFunc:= SystemError;
  SysColorAttr:= $4E4F;
  SysMonoAttr:= $7070;
  CtrlBreakHit:= False;
  SaveCtrlBreak:= False;
  SysErrActive:= False;
  FailSysErrors:= False;
  AltNumAccumulator:= 0;
  AltNumActive:= False;
  KeyInsState:= True;


  HStdOut:= INVALID_HANDLE_VALUE;
  HStdIn:= INVALID_HANDLE_VALUE;
  HWNDConsole := 0;

  MouseAutoActive:= False;
  LastMouseTime:= 0;

  ScreenBuffer:= nil;
  BackUpScreenBuffer:= nil;
  SizeScreenBuffer := 0;

  LastTextColor := TCRTCOLOR.crtcl_White;
  LastBkgColor := TCRTCOLOR.crtcl_Black;
  TempLastTextColor := LastTextColor;
  TempLastBkgColor := LastBkgColor;

  APP_PATH := shortString(System.SysUtils.ExtractFilePath(System.ParamStr(0)));
  APP_NAME := shortString(System.SysUtils.ExtractFileName(System.ParamStr(0)));
  FCritical := System.SyncObjs.TCriticalSection.Create;

  APP_MAX_SPEED:= False;

  WinOutBuffer := nil;
  SizeOutWinBuf := 0;
end;


initialization
  InitVar;

finalization
  FreeAndNil(FCritical);
  DoneVideo;

end.





