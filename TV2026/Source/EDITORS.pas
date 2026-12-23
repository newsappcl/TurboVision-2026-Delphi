{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Turbo Vision Unit                               }
{                                                       }
{       Copyright (c) 1992 Borland International        }
{                                                       }
{*******************************************************}

unit Editors;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Drivers, Objects, Views, Dialogs;

const
  { Constantes de Error y Diálogos }
  edOutOfMemory   = 0;
  edReadError     = 1;
  edWriteError    = 2;
  edCreateError   = 3;
  edSaveModify    = 4;
  edSaveUntitled  = 5;
  edSaveAs        = 6;
  edFind          = 7;
  edSearchFailed  = 8;
  edReplace       = 9;
  edReplacePrompt = 10;

  { Banderas de Búsqueda }
  efCaseSensitive   = $0001;
  efWholeWordsOnly  = $0002;
  efPromptOnReplace = $0004;
  efReplaceAll      = $0008;
  efDoReplace       = $0010;
  efBackupFiles     = $0100;

  { Paletas estándar fijas }
  CIndicator : shortString = #2#3;
  CEditor    : shortString = #6#7;
  CMemo      : shortString = #26#27;

  MaxLineLength = 256;

type
  { Firma funcional para callbacks de diálogos }
  TEditorDialog = function(Dialog: Integer; Info: Pointer): Word;

  TIndicator = class;
  TEditor = class;
  TMemo = class;
  TFileEditor = class;
  TEditWindow = class;

  PIndicator = TIndicator;
  PEditor = TEditor;
  PMemo = TMemo;
  PFileEditor = TFileEditor;
  PEditWindow = TEditWindow;

  { TIndicator Class }

  TIndicator = class(TView)
  public
    Location: Objects.TPoint; { Calificación explícita de namespaces }
    Modified: Boolean;
    constructor Init(var Bounds: Objects.TRect); reintroduce;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure SetValue(ALocation: Objects.TPoint; AModified: Boolean);
  end;

  { TEditor Class - Ampliada quirúrgicamente a offsets de 32 bits }
  TEditor = class(TView)
  public
    HScrollBar: TScrollBar; { Enlaces de clases planos directos }
    VScrollBar: TScrollBar;
    Indicator: TIndicator;
    Buffer: PAnsiChar;     { Puntero a bloque de texto plano en el Heap }
    BufSize: Integer;      { Cambiado de Word a Integer para archivos grandes }
    BufLen: Integer;
    GapLen: Integer;
    SelStart: Integer;
    SelEnd: Integer;
    CurPtr: Integer;
    CurPos: Objects.TPoint;
    Delta: Objects.TPoint;
    Limit: Objects.TPoint;
    DrawLine: Integer;
    DrawPtr: Integer;
    DelCount: Integer;
    InsCount: Integer;
    IsValid: Boolean;
    CanUndo: Boolean;
    Modified: Boolean;
    Selecting: Boolean;
    Overwrite: Boolean;
    AutoIndent: Boolean;

    constructor Init(var Bounds: Objects.TRect; AHScrollBar, AVScrollBar: TScrollBar; AIndicator: TIndicator; ABufSize: Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function BufChar(P: Integer): AnsiChar;
    function BufPtr(P: Integer): Integer;
    procedure ChangeBounds(var Bounds: Objects.TRect); override;
    procedure ConvertEvent(var Event: TEvent); virtual;
    function CursorVisible: Boolean;
    procedure DeleteSelect;
    procedure DoneBuffer; virtual;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure InitBuffer; virtual;
    function InsertBuffer(var P: PAnsiChar; Offset, Length: Integer; AllowUndo, SelectText: Boolean): Boolean;
    function InsertFrom(Editor: TEditor): Boolean; virtual;
    function InsertText(Text: Pointer; Length: Integer; SelectText: Boolean): Boolean;
    procedure ScrollTo(X, Y: Integer);
    function Search(const FindStr: ShortString; Opts: Word): Boolean;
    function SetBufSize(NewSize: Integer; const AMemAlign : Boolean = True): Boolean; virtual;
    procedure SetCmdState(Command: Word; Enable: Boolean);
    procedure SetSelect(NewStart, NewEnd: Integer; CurStart: Boolean);
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure SetCursor(X, Y: Integer); override;
    procedure Store(var S: TStream); override;
    procedure TrackCursor(Center: Boolean);
    procedure Undo;
    procedure UpdateCommands; virtual;
    function Valid(Command: Word): Boolean; override;
    procedure UpdateClipboardWin; override;
  private
    LockCount: Byte;
    UpdateFlags: Byte;
    KeyState: Integer;
    MemAlign : Boolean;
    function CharPos(P, Target: Integer): Integer;
    function CharPtr(P: Integer; Target: Integer): Integer;
    function ClipCopy: Boolean;
    procedure ClipCut;
    procedure ClipPaste;
    procedure DeleteRange(StartPtr, EndPtr: Integer; DelSelect: Boolean);
    procedure DoUpdate;
    procedure DoSearchReplace;
    procedure DrawLines(Y, Count: Integer; LinePtr: Integer);
    procedure FormatLine(var DrawBuf; LinePtr: Integer; Width: Integer; Colors: Word);
    procedure Find;
    function GetMousePtr(Mouse: Objects.TPoint): Integer;
    function HasSelection: Boolean;
    procedure HideSelect;
    function IsClipboard: Boolean;
    function LineEnd(P: Integer): Integer;
    function LineMove(P: Integer; Count: Integer): Integer;
    function LineStart(P: Integer): Integer;
    procedure Lock;
    procedure NewLine;
    function NextChar(P: Integer): Integer;
    function NextLine(P: Integer): Integer;
    function NextWord(P: Integer): Integer;
    function PrevChar(P: Integer): Integer;
    function PrevLine(P: Integer): Integer;
    function PrevWord(P: Integer): Integer;
    procedure Replace;
    procedure SetBufLen(Length: Integer);
    procedure SetCurPtr(P: Integer; SelectMode: Byte);
    procedure StartSelect;
    procedure ToggleInsMode;
    procedure Unlock;
    procedure Update(AFlags: Byte);
  end;

  { Estructura packed record para transferencia de Memos }
  TMemoData = packed record
    Length: Integer;
    Buffer: array of AnsiChar;
  end;

  { TMemo Class }
  TMemo = class(TEditor)
  public
    constructor Load(var S: TStream); override;
    function DataSize: DWord; override;
    procedure GetData(var Rec); override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure SetData(var Rec); override;
    procedure Store(var S: TStream); override;
  end;

  { TFileEditor Class }
  TFileEditor = class(TEditor)
  public
    FileName: FNameStr; { Mutado a ShortString nativo }
    constructor Init(var Bounds: Objects.TRect; AHScrollBar, AVScrollBar: TScrollBar;
                     AIndicator: TIndicator; AFileName: FNameStr); reintroduce;
    constructor Load(var S: TStream); override;
    procedure DoneBuffer; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure InitBuffer; override;
    function LoadFile: Boolean; virtual;
    function Save: Boolean; virtual;
    function SaveAs: Boolean; virtual;
    function SaveFile: Boolean; virtual;
    function SetBufSize(NewSize: Integer; const AMemAlign : Boolean = True): Boolean; override;
    procedure Store(var S: TStream); override;
    procedure UpdateCommands; override;
    function Valid(Command: Word): Boolean; override;
  end;

  { TEditWindow Class }
  TEditWindow = class(TWindow)
  public
    Editor: TFileEditor;
    constructor Init(var Bounds: Objects.TRect; AFileName: ShortString; ANumber: Integer); reintroduce;
    constructor Load(var S: TStream); override;
    procedure Close; override;
    function GetTitle(MaxSize: Integer): TTitleStr; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure SizeLimits(var Min, Max: Objects.TPoint); override;
    procedure Store(var S: TStream); override;
  end;

function GetClipboardEditor : PEditor;
procedure SetClipboardEditor(const AClpb : PEditor);
function DefEditorDialog(Dialog: Integer; Info: Pointer): Word;
function CreateFindDialog: TDialog;
function CreateReplaceDialog: TDialog;
function StdEditorDialog(Dialog: Integer; Info: Pointer): Word;

const
  WordChars: set of AnsiChar = ['0'..'9', 'A'..'Z', '_', 'a'..'z'];
  EditorDialog: TEditorDialog = DefEditorDialog;
  EditorFlags: Word = efBackupFiles + efPromptOnReplace;
  FindStr: String[80] = '';
  ReplaceStr: String[80] = '';


type
  TFindDialogRec = packed record
    Options: DWord;
    Find: String[80];
  end;

  TReplaceDialogRec = packed record   //Z-ORDER GET DATA
    Options: DWord;
    Replace: String[80];
    Find: String[80];
  end;


implementation

uses Memory, App, StdDlg, MsgBox, winclpb, System.SysUtils, winapi.windows;

const
  ufUpdate = $01;
  ufLine   = $02;
  ufView   = $04;

const
  smExtend = $01;
  smDouble = $02;

const
  Clipboard: PEditor = nil;
  sfSearchFailed = INTEGER(-1); //$FFFF;

  FirstKeys: array[0..43 * 2] of Word = (43,
    Ord(^A),     cmWordLeft,      Ord(^C),    cmPageDown,
    Ord(^D),     cmCharRight,     Ord(^E),    cmLineUp,
    Ord(^F),     cmWordRight,     Ord(^G),    cmDelChar,
    Ord(^H),     cmBackSpace,     Ord(^K),    $FF02,
    Ord(^L),     cmSearchAgain,   Ord(^M),    cmNewLine,
    Ord(^O),     cmIndentMode,    Ord(^Q),    $FF01,
    Ord(^R),     cmPageUp,        Ord(^S),    cmCharLeft,
    Ord(^T),     cmDelWord,       Ord(^U),    cmUndo,
    Ord(^V),     cmInsMode,       Ord(^X),    cmLineDown,
    Ord(^Y),     cmDelLine,       kbLeft,     cmCharLeft,
    kbRight,     cmCharRight,     kbCtrlLeft, cmWordLeft,
    kbCtrlRight, cmWordRight,     kbHome,     cmLineStart,
    kbEnd,       cmLineEnd,       kbUp,       cmLineUp,
    kbDown,      cmLineDown,      kbPgUp,     cmPageUp,
    kbPgDn,      cmPageDown,      kbCtrlPgUp, cmTextStart,
    kbCtrlPgDn,  cmTextEnd,       kbIns,      cmInsMode,
    kbDel,       cmDelChar,       kbShiftIns, cmPaste,
    kbShiftDel,  cmCut,           kbCtrlIns,  cmCopy,
    kbCtrlDel,   cmClear,         kbCtrlEnd,  cmTextEnd,
    kbCtrlHome,  cmTextStart,     kbShiftUp,  cmLineUp,
    kbShiftDown, cmLineDown,      kbShiftPgUp,cmPageUp,
    kbShiftPgDn, cmPageDown
    );
  QuickKeys: array[0..8 * 2] of Word = (8,
    Ord('A'), cmReplace,     Ord('C'), cmTextEnd,
    Ord('D'), cmLineEnd,     Ord('F'), cmFind,
    Ord('H'), cmDelStart,    Ord('R'), cmTextStart,
    Ord('S'), cmLineStart,   Ord('Y'), cmDelEnd);
  BlockKeys: array[0..5 * 2] of Word = (5,
    Ord('B'), cmStartSelect, Ord('C'), cmPaste,
    Ord('H'), cmHideSelect,  Ord('K'), cmCopy,
    Ord('Y'), cmCut);
  KeyMap: array[0..2] of Pointer = (@FirstKeys, @QuickKeys, @BlockKeys);

{ ******************************************************* }
{ Global Dialog Helper Routines                           }
{ ******************************************************* }

function GetClipboardEditor : PEditor;
begin
  Result := Editors.Clipboard;
end;

procedure SetClipboardEditor(const AClpb : PEditor);
begin
  Clipboard := AClpb;
end;

function DefEditorDialog(Dialog: Integer; Info: Pointer): Word;
begin
  Result := cmCancel;
end;

function CreateFindDialog: TDialog;
var
  D: TDialog;
  Control: TView;
  R: Objects.TRect;
begin
  R.Assign(0, 0, 38, 12);
  D := TDialog.Init(R, 'Find');
  D.Options := D.Options or ofCentered;

  R.Assign(3, 3, 32, 4);
  Control := TInputLine.Init(R, 80);
  D.Insert(Control);

  R.Assign(2, 2, 15, 3);
  D.Insert(TLabel.Init(R, '~T~ext to find', Control));

  R.Assign(32, 3, 35, 4);
  D.Insert(THistory.Init(R, TInputLine(Control), 10));

  R.Assign(3, 5, 35, 7);
  D.Insert(TCheckBoxes.Init(R,
    NewSItem('~C~ase sensitive',
      NewSItem('~W~hole words only', nil))));

  R.Assign(14, 9, 24, 11);
  D.Insert(TButton.Init(R, 'O~K~', cmOk, bfDefault));

  Inc(R.A.X, 12); Inc(R.B.X, 12);
  D.Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));

  D.SelectNext(False);
  Result := D;
end;

function CreateReplaceDialog: TDialog;
var
  D: TDialog;
  Control: TView;
  R: Objects.TRect;
begin
  R.Assign(0, 0, 40, 16);
  D := TDialog.Init(R, 'Replace');
  D.Options := D.Options or ofCentered;

  R.Assign(3, 3, 34, 4);
  Control := TInputLine.Init(R, 80);
  D.Insert(Control);

  R.Assign(2, 2, 15, 3);
  D.Insert(TLabel.Init(R, '~T~ext to find', Control));

  R.Assign(34, 3, 37, 4);
  D.Insert(THistory.Init(R, TInputLine(Control), 10));

  R.Assign(3, 6, 34, 7);
  Control := TInputLine.Init(R, 80);
  D.Insert(Control);

  R.Assign(2, 5, 12, 6);
  D.Insert(TLabel.Init(R, '~N~ew text', Control));

  R.Assign(34, 6, 37, 7);
  D.Insert(THistory.Init(R, TInputLine(Control), 11));

  R.Assign(3, 8, 37, 12);
  D.Insert(TCheckBoxes.Init(R,
    NewSItem('~C~ase sensitive',
      NewSItem('~W~hole words only',
        NewSItem('~P~rompt on replace',
          NewSItem('~R~eplace all', nil))))));

  R.Assign(17, 13, 27, 15);
  D.Insert(TButton.Init(R, 'O~K~', cmOk, bfDefault));

  R.Assign(28, 13, 38, 15);
  D.Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));

  D.SelectNext(False);
  Result := D;
end;

function StdEditorDialog(Dialog: Integer; Info: Pointer): Word;
var
  R: Objects.TRect;
  T: Objects.TPoint;
  FD: TFileDialog;
begin
  Result := cmCancel;
  case Dialog of
    edOutOfMemory:
      Result := MsgBox.MessageBox('Not enough memory for this operation.', nil, mfError + mfOkButton);
    edReadError:
      Result := MsgBox.MessageBox('Error reading file %s.', Info, mfError + mfOkButton);
    edWriteError:
      Result := MsgBox.MessageBox('Error writing file %s.', Info, mfError + mfOkButton);
    edCreateError:
      Result := MsgBox.MessageBox('Error creating file %s.', Info, mfError + mfOkButton);
    edSaveModify:
      Result := MsgBox.MessageBox('%s has been modified. Save?', Info, mfInformation + mfYesNoCancel);
    edSaveUntitled:
      Result := MsgBox.MessageBox('Save untitled file?', nil, mfInformation + mfYesNoCancel);

    edSaveAs:
      begin
        FD := TFileDialog.Init('*.*', 'Save file as', '~N~ame', fdOkButton, 101);
        Result := Application.ExecuteDialog(FD, Info);
      end;

    edFind:
      Result := Application.ExecuteDialog(CreateFindDialog, Info);

    edSearchFailed:
      Result := MsgBox.MessageBox('Search string not found.', nil, mfError + mfOkButton);

    edReplace:
      Result := Application.ExecuteDialog(CreateReplaceDialog, Info);

    edReplacePrompt:
      begin
        R.Assign(0, 1, 40, 8);
        R.Move((Desktop.Size.X - R.B.X) div 2, 0);
        Desktop.MakeGlobal(R.B, T);
        Inc(T.Y);
        if Objects.TPoint(Info^).Y <= T.Y then
          R.Move(0, Desktop.Size.Y - R.B.Y - 2);
        Result := MsgBox.MessageBoxRect(R, 'Replace this occurrence?', nil, mfYesNoCancel + mfInformation);
      end;
  end;
end;

{ ******************************************************* }
{ TEditor Algorithmic Support Routines (Pascal Puro)      }
{ ******************************************************* }

function Min(X, Y: Integer): Integer;
var
  EAX : Integer;
begin
  EAX := X;                                                // MOV     AX,X
  if EAX <= Y then                                         // CMP     AX,Y
  begin
                                                           // JLE     @@1
  end
  else begin
    EAX := Y;                                              // MOV     AX,Y
  end;                                                     // @@1:
  Result := EAX;
end;

function Max(X, Y: Integer): Integer;
var
  EAX : Integer;
begin
  EAX := X;                                                // MOV     AX,X
  if EAX >= Y then                                         // CMP     AX,Y
  begin
                                                           // JGE     @@1
  end
  else begin
    EAX := Y;                                              // MOV     AX,Y
  end;
  Result := EAX;                                           // @@1:
end;

function MinWord(X, Y: Word): Word;
var
  AX : Word;
begin
  AX := X;                                                 // MOV     AX,X
  if AX <= Y then                                          // CMP     AX,Y
  begin                                                    // JBE     @@1

  end
  else begin
    AX := Y;                                               // MOV     AX,Y
  end;
  Result := Ax;                                            // @@1:
end;

function MaxWord(X, Y: Word): Word;
var
  AX : Word;
begin
  AX := X;                                                 // MOV     AX,X
  if AX >= Y then                                          // CMP     AX,Y
  begin
                                                           // JAE     @@1
  end
  else begin
    AX := Y;                                               // MOV     AX,Y
  end;
  Result := AX;                                            // @@1:
end;

function CountLines(var Buf; Count: Integer): Integer;
var
  ESDI : TSegOfs;
  ACX, ADX  : DWord;
  AL   : Byte;
  Etiqueta : Integer;
  ZF : Boolean;
begin
  ESDI := TSegOfs(@Buf);                                   // LES     DI,Buf
  ACX  := Count;                                           // MOV     CX,Count
  ADX  := 0;                                               // XOR     DX,DX
  AL   := $0D;                                             // MOV     AL,0DH
  Etiqueta := 1;                                           // CLD / Pone DF=0
  if ACX = 0 then                                          //       procesam. Adelante
    Etiqueta := 2;                                         // JCXZ    @@2
  repeat
    case Etiqueta of
      1:  //@@1:
        begin
          ZF := False;
          while (ACX <> 0) and (not ZF) do               // REPNE   SCASB
          begin
            ZF := PByte(ESDI)^ = AL;
            DEC(ACX);
            INC(ESDI.Addr);
          end;
          if ACX = 0 then
            Etiqueta := 2;                               // JNE     @@2
          if ZF then                                     // INC     DX
            INC(ADX);                                    // JMP     @@1
        end;
      2:  //@@2:
        begin

        end;
    end;
  until (Etiqueta = 2);
  Result := ADX;                                           // MOV     AX,DX
end;

function ScanKeyMap(KeyMap: Pointer; KeyCode: Word): Word;
var
  DSSI : TSegOfs;
  AAX, ABX, ACX, ADX  : Word;
  Etiqueta : Integer;
begin
  Etiqueta := 1;
  DSSI := TSegOfs(KeyMap);                                 // PUSH    DS / LDS     SI,KeyMap
  ADX := KeyCode;                                          // MOV     DX,KeyCode
                                                           // CLD / Pone DF=0 procesam. Adelante
  AAX := PWord(DSSI)^;                                     // LODSW
  INC(DSSI.Addr, SizeOf(Word));
  ACX := AAX;                                              // MOV     CX,AX
  while (ACX <> 0) and (Etiqueta <> 4) do
  begin
    case Etiqueta of
      1:  //@@1:
        begin
          AAX := PWord(DSSI)^;                             // LODSW
          INC(DSSI.Addr, SizeOf(Word));
          ABX := AAX;                                      // MOV     BX,AX
          AAX := PWord(DSSI)^;                             // LODSW
          INC(DSSI.Addr, SizeOf(Word));

          if TWord(ABX).WordLo <> TWord(ADX).WordLo then   // CMP     BL,DL
          begin
            Etiqueta := 3;                                 // JNE     @@3
          end
          else begin
            TWord(ABX).WordHi := TWord(ABX).WordHi or      // OR      BH,BH
                                 TWord(ABX).WordHi;
            if TWord(ABX).WordHi = 0 then
            begin
              Etiqueta := 4;                               // JE      @@4
            end
            else begin
              if TWord(ABX).WordHi = TWord(ADX).WordHi then // CMP     BH,DH
              begin
                Etiqueta := 4;                             // JE      @@4
              end
              else begin
                Etiqueta := 3;
              end;
            end;
          end;
        end;
      3:  //@@3:
        begin
          DEC(ACX);
          if ACX = 0 then
          begin
            AAX := 0;
            Etiqueta := 4;
          end
          else
            Etiqueta := 1;
        end;
    end;
  end;
  Result := AAX;                                           // @@4:    POP     DS
end;

{ ******************************************************* }
{ TIndicator Implementation                               }
{ ******************************************************* }

constructor TIndicator.Init(var Bounds: Objects.TRect);
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  GrowMode := gfGrowLoY or gfGrowHiY;
end;

procedure TIndicator.Draw;
var
  Color: Byte;
  Frame: AnsiChar;
  L: array[0..1] of NativeInt;
  S: ShortString;
  B: TDrawBuffer;
begin
  if (State and sfDragging) = 0 then
  begin
    Color := GetColor(1);
    Frame := #205; { Doble línea horizontal DOS }
  end
  else
  begin
    Color := GetColor(2);
    Frame := #196; { Línea horizontal simple DOS }
  end;

  MoveChar(B, Frame, Color, Size.X);
  if Modified then
    WordRec(B[0]).Lo := 15; { Muestra la marca de modificación }

  L[0] := Location.Y + 1;
  L[1] := Location.X + 1;
  FormatStr(S, ' %d:%d ', L);
  MoveStr(B[8 - Pos(':', String(S))], S, Color);
  WriteBuf(0, 0, Size.X, 1, B);
end;

function TIndicator.GetPalette: PPalette;
const
  P: Pointer = @CIndicator;
begin
  GetPalette := P;
end;

procedure TIndicator.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  if AState = sfDragging then
    DrawView;
end;

procedure TIndicator.SetValue(ALocation: Objects.TPoint; AModified: Boolean);
var
  P1, P2 : uint64;
begin
  P1 := uint64(Location);
  P2 := uint64(ALocation);
  if (P1 <> P2) or (Modified <> AModified) then
  begin
    Location := ALocation;
    Modified := AModified;
    DrawView;
  end;
end;

{ ******************************************************* }
{ TEditor Implementation - Bloque 1                       }
{ ******************************************************* }

constructor TEditor.Init(var Bounds: Objects.TRect; AHScrollBar, AVScrollBar: TScrollBar;
  AIndicator: TIndicator; ABufSize: Integer);
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  GrowMode := gfGrowHiX or gfGrowHiY;
  Options := Options or ofSelectable;
  EventMask := evMouseDown or evKeyDown or evCommand or evBroadcast;
  ShowCursor;

  HScrollBar := AHScrollBar;
  VScrollBar := AVScrollBar;
  Indicator := AIndicator;
  BufSize := ABufSize;
  CanUndo := True;
  MemAlign := True;

  InitBuffer;
  if Buffer <> nil then
    IsValid := True
  else
  begin
    EditorDialog(edOutOfMemory, nil);
    BufSize := 0;
  end;
  SetBufLen(0);
  Overwrite := not getStateKeyIns;
  SetState(sfCursorIns, Overwrite);
end;

constructor TEditor.Load(var S: TStream);
begin
  inherited Load(S);
  GetPeerViewPtr(S, HScrollBar);
  GetPeerViewPtr(S, VScrollBar);
  GetPeerViewPtr(S, Indicator);

  if NOT objects.isWin16 then
  begin
    S.Read(BufSize, SizeOf(Integer));
  end
  else begin
    BufSize := 0;
    S.Read(BufSize, SizeOf(smallInt));
  end;
  S.Read(CanUndo, SizeOf(Boolean));

  InitBuffer;
  if Buffer <> nil then
    IsValid := True
  else
  begin
    EditorDialog(edOutOfMemory, nil);
    BufSize := 0;
  end;
  Lock;
  SetBufLen(0);
end;

destructor TEditor.Done;
begin
  DoneBuffer;
  inherited Done; { Destrucción en cascada polimórfica segura }
end;

function TEditor.BufChar(P: Integer): AnsiChar;
var
  Idx: Integer;
begin
  Idx := P;
  if Idx >= CurPtr then
    Inc(Idx, GapLen);

  if (Buffer <> nil) and (Idx < BufSize) then
    Result := Buffer[Idx]
  else
    Result := #0;
end;

function TEditor.BufPtr(P: Integer): Integer;
begin
  Result := P;
  if Result >= CurPtr then
    Inc(Result, GapLen);
end;

procedure TEditor.InitBuffer;
begin
  { Invoca de forma limpia a tu Memory.pas adaptado }
  Memory.NewBuffer(Pointer(Buffer), BufSize);
end;

procedure TEditor.DoneBuffer;
begin
  { Liberación encapsulada transparente }
  Memory.DisposeBuffer(Pointer(Buffer));
end;

procedure TEditor.ChangeBounds(var Bounds: Objects.TRect);
begin
  SetBounds(Bounds); { Invoca TView.SetBounds nativo }
  Delta.X := Max(0, Min(Delta.X, Limit.X - Size.X));
  Delta.Y := Max(0, Min(Delta.Y, Limit.Y - Size.Y));
  Update(ufView);
end;

function TEditor.CharPos(P, Target: Integer): Integer;
var
  CurrentP: Integer;
  PosIdx: Integer;
begin
  PosIdx := 0;
  CurrentP := P;
  while CurrentP < Target do
  begin
    if BufChar(CurrentP) = #9 then
      PosIdx := PosIdx or 7;
    Inc(PosIdx);
    Inc(CurrentP);
  end;
  Result := PosIdx;
end;

function TEditor.CharPtr(P: Integer; Target: Integer): Integer;
var
  PosIdx: Integer;
  CurrentP: Integer;
begin
  PosIdx := 0;
  CurrentP := P;
  while (PosIdx < Target) and (CurrentP < BufLen) and (BufChar(CurrentP) <> #13) do
  begin
    if BufChar(CurrentP) = #9 then
      PosIdx := PosIdx or 7;
    Inc(PosIdx);
    Inc(CurrentP);
  end;
  if PosIdx > Target then
    Dec(CurrentP);
  Result := CurrentP;
end;

function TEditor.CursorVisible: Boolean;
begin
  Result := (CurPos.Y >= Delta.Y) and (CurPos.Y < Delta.Y + Size.Y);
end;

procedure TEditor.ScrollTo(X, Y: Integer);
begin
  X := Max(0, Min(X, Limit.X - Size.X));
  Y := Max(0, Min(Y, Limit.Y - Size.Y));
  if (X <> Delta.X) or (Y <> Delta.Y) then
  begin
    Delta.X := X;
    Delta.Y := Y;
    Update(ufView);
  end;
end;

procedure TEditor.SetBufLen(Length: Integer);
begin
  BufLen := Length;
  GapLen := BufSize - Length;
  SelStart := 0;
  SelEnd := 0;
  CurPtr := 0;

  { Lógica de empaquetado de 64 bits limpia e impecable adoptada }
  CurPos.X := 0;
  CurPos.Y := 0;
  Delta.X := 0;
  Delta.Y := 0;

  Limit.X := MaxLineLength;
  Limit.Y := CountLines(Buffer[GapLen], BufLen) + 1;
  DrawLine := 0;
  DrawPtr := 0;
  DelCount := 0;
  InsCount := 0;
  Modified := False;
  Update(ufView);
end;

function TEditor.SetBufSize(NewSize: Integer; const AMemAlign : Boolean = True): Boolean;
var
  N: Integer;
  NewBufferPtr: PAnsiChar;
begin
  if not AMemAlign then
    MemAlign := False;

  Result := False;
  if NewSize = 0 then
    NewSize := $1000
  else if (AMemAlign) and (MemAlign) then
    NewSize := (NewSize + $0FFF) and (not $0FFF); { Alineación a bloques contiguos }

  if NewSize <> BufSize then
  begin
    if NewSize > BufSize then
    begin
      Memory.NewBuffer(Pointer(NewBufferPtr), NewSize); //GetMe(NewBufferPtr, NewSize);
      if NewBufferPtr = nil then Exit;
      if Buffer <> nil then
      begin
        Move(Buffer^, NewBufferPtr^, BufSize);
        Memory.DisposeBuffer(Pointer(Buffer)); //FreeMe(Buffer, BufSize);
      end;
      Buffer := NewBufferPtr;
    end;

    N := BufLen - CurPtr + DelCount;
    if (Buffer <> nil) and (N > 0) then
    begin
      Move(Buffer[BufSize - N], Buffer[NewSize - N], N);
    end;

    if NewSize < BufSize then
    begin
      Memory.NewBuffer(Pointer(NewBufferPtr), NewSize); //GetMe(NewBufferPtr, NewSize);
      if (NewBufferPtr <> nil) and (Buffer <> nil) then
      begin
        Move(Buffer^, NewBufferPtr^, NewSize);
        Memory.DisposeBuffer(Pointer(Buffer)); //FreeMe(Buffer, BufSize);
        Buffer := NewBufferPtr;
      end;
    end;

    BufSize := NewSize;
    GapLen := BufSize - BufLen;
  end;
  Result := True;
end;

procedure TEditor.FormatLine(var DrawBuf; LinePtr: Integer; Width: Integer; Colors: Word);
var
  PBuf: PWord;
  CurSI, DX: Integer;
  Attr: Byte;
  Ch: AnsiChar;
  ColorsRec: WordRec;

  procedure ProcessSegment(LimitPtr: Integer);
  begin
    while (CurSI < LimitPtr) and (DX < Width) do
    begin
      Ch := BufChar(CurSI);
      if Ch = #13 then
        Break;

      if Ch = #9 then
      begin
        repeat
          PBuf[DX] := (Word(Attr) shl 8) or Byte(' ');
          Inc(DX);
        until (DX >= Width) or ((DX and 7) = 0);
      end
      else
      begin
        PBuf[DX] := (Word(Attr) shl 8) or Byte(Ch);
        Inc(DX);
      end;
      Inc(CurSI);
    end;
  end;

begin
  PBuf := @DrawBuf;
  CurSI := LinePtr;
  DX := 0;
  ColorsRec := WordRec(Colors);

  { 1. Tramo inicial de texto normal (atrás de SelStart) }
  Attr := ColorsRec.Lo;
  ProcessSegment(SelStart);

  { 2. Tramo de texto seleccionado (entre SelStart y CurPtr) }
  Attr := ColorsRec.Hi;
  ProcessSegment(CurPtr);

  { 3. Tramo de texto seleccionado expandido tras el Gap (hasta SelEnd) }
  Attr := ColorsRec.Hi;
  ProcessSegment(SelEnd);

  { 4. Tramo de texto regular posterior (hasta el final de la línea o buffer) }
  Attr := ColorsRec.Lo;
  ProcessSegment(BufLen);

  { 5. Relleno con espacios en blanco del área remanente de la línea visual }
  Attr := ColorsRec.Lo;
  while DX < Width do
  begin
    PBuf[DX] := (Word(Attr) shl 8) or Byte(' ');
    Inc(DX);
  end;
end;

procedure TEditor.DrawLines(Y, Count: Integer; LinePtr: Integer);
var
  Color: Word;
  B: array[0..MaxLineLength - 1] of Word;
  CurrentLinePtr: Integer;
  CurrentY: Integer;
  Remaining: Integer;
begin
  Color := GetColor($0201);
  CurrentLinePtr := LinePtr;
  CurrentY := Y;
  Remaining := Count;

  while Remaining > 0 do
  begin
    FormatLine(B, CurrentLinePtr, Delta.X + Size.X, Color);
    { Volcamos la porción del buffer basándonos en el desplazamiento horizontal Delta.X }
    WriteBuf(0, CurrentY, Size.X, 1, B[Delta.X]);
    CurrentLinePtr := NextLine(CurrentLinePtr);
    Inc(CurrentY);
    Dec(Remaining);
  end;
end;

procedure TEditor.Draw;
begin
  if DrawLine <> Delta.Y then
  begin
    DrawPtr := LineMove(DrawPtr, Delta.Y - DrawLine);
    DrawLine := Delta.Y;
  end;
  DrawLines(0, Size.Y, DrawPtr);
  SetCursor(CurPos.X - Delta.X, CurPos.Y - Delta.Y);
end;

function TEditor.GetMousePtr(Mouse: Objects.TPoint): Integer;
var
  LocalMouse: Objects.TPoint;
begin
  MakeLocal(Mouse, LocalMouse);
  LocalMouse.X := Max(0, Min(LocalMouse.X, Size.X - 1));
  LocalMouse.Y := Max(0, Min(LocalMouse.Y, Size.Y - 1));

  Result := CharPtr(LineMove(DrawPtr, LocalMouse.Y + Delta.Y - DrawLine), LocalMouse.X + Delta.X);
end;

{ ******************************************************* }
{ TEditor Implementation - Soporte de Eventos             }
{ ******************************************************* }

procedure TEditor.ConvertEvent(var Event: TEvent);
var
  CurrentShiftState: Byte;
  Key: Word;
begin
  if Event.What = evKeyDown then
  begin
    { --- REEMPLAZO SEGURO DE LA BIOS $40:$17 MEDIANTE DRIVERS --- }
    CurrentShiftState := Drivers.GetShiftState;

    if ((CurrentShiftState and $03) <> 0) and (Event.ScanCode >= $47) and (Event.ScanCode <= $51) then
      Event.CharCode := #0;

    Key := Event.KeyCode;
    if KeyState <> 0 then
    begin
      if (Lo(Key) >= $01) and (Lo(Key) <= $1A) then Inc(Key, $40);
      if (Lo(Key) >= $61) and (Lo(Key) <= $7A) then Dec(Key, $20);
    end;

    Key := ScanKeyMap(KeyMap[KeyState], Key);
    KeyState := 0;
    if Key <> 0 then
    begin
      if Hi(Key) = $FF then
      begin
        KeyState := Lo(Key);
        ClearEvent(Event);
      end
      else
      begin
        Event.What := evCommand;
        Event.Command := Key;
      end;
    end;
  end;
end;

procedure TEditor.DoUpdate;
begin
  if UpdateFlags <> 0 then
  begin
    SetCursor(CurPos.X - Delta.X, CurPos.Y - Delta.Y);
    if (UpdateFlags and ufView) <> 0 then
      DrawView
    else if (UpdateFlags and ufLine) <> 0 then
      DrawLines(CurPos.Y - Delta.Y, 1, LineStart(CurPtr));

    if HScrollBar <> nil then
      HScrollBar.SetParams(Delta.X, 0, Limit.X - Size.X, Size.X div 2, 1);

    if VScrollBar <> nil then
      VScrollBar.SetParams(Delta.Y, 0, Limit.Y - Size.Y, Size.Y - 1, 1);

    if Indicator <> nil then
      Indicator.SetValue(CurPos, Modified); { Invocación directa y plana }

    if (State and sfActive) <> 0 then
      UpdateCommands;

    UpdateFlags := 0;
  end;
end;

procedure TEditor.SetCmdState(Command: Word; Enable: Boolean);
var
  S: TCommands;
begin
  S := [Command];
  if Enable and ((State and sfActive) <> 0) then
    EnableCommands(S)
  else
    DisableCommands(S);
end;

{ ******************************************************* }
{ TEditor Implementation - Gestión de Selección y Bloqueo  }
{ ******************************************************* }

procedure TEditor.DeleteSelect;
begin
  InsertText(nil, 0, False);
end;

function TEditor.HasSelection: Boolean;
begin
  Result := (SelStart <> SelEnd);
end;

procedure TEditor.HideSelect;
begin
  Selecting := False;
  SetSelect(CurPtr, CurPtr, False);
end;

procedure TEditor.StartSelect;
begin
  HideSelect;
  Selecting := True;
end;

procedure TEditor.ToggleInsMode;
begin
  Overwrite := not Overwrite;
  SetState(sfCursorIns, not GetState(sfCursorIns));

  DRIVERS.InvertStateINSkey;
  SetState(sfCursorVis, True); //getStateKeyIns);
end;

procedure TEditor.Lock;
begin
  Inc(LockCount);
end;

procedure TEditor.Unlock;
begin
  if LockCount > 0 then
  begin
    Dec(LockCount);
    if LockCount = 0 then
      DoUpdate;
  end;
end;

procedure TEditor.Update(AFlags: Byte);
begin
  UpdateFlags := UpdateFlags or AFlags;
  if LockCount = 0 then
    DoUpdate;
end;

{ ******************************************************* }
{ TEditor Implementation - Paleta y Manejo de Eventos     }
{ ******************************************************* }

function TEditor.GetPalette: PPalette;
const
  P: Pointer = @CEditor;
begin
  GetPalette := P;
end;

procedure TEditor.HandleEvent(var Event: TEvent);
var
  CurrentShiftState: Byte;
  CenterCursor: Boolean;
  LocalSelectMode: Byte;
  D, MouseLoc: Objects.TPoint;

  procedure CheckScrollBar(P: TScrollBar; var DOffset: Integer);
  begin
    { Moldeado seguro y lineal de punteros de clase a NativeUInt para 32/64 bits }
    if (NativeUInt(Event.InfoPtr) = NativeUInt(P)) and (P <> nil) and (P.Value <> DOffset) then
    begin
      DOffset := P.Value;
      Update(ufView);
    end;
  end;

begin
  inherited HandleEvent(Event); { Invoca TView.HandleEvent nativo }
  ConvertEvent(Event);
  CenterCursor := not CursorVisible;
  LocalSelectMode := 0;

  CurrentShiftState := Drivers.GetShiftState;
  if Selecting or ((CurrentShiftState and $03) <> 0) then
    LocalSelectMode := smExtend;

  case Event.What of
    evMouseDown:
      begin
        if Event.Double then
          LocalSelectMode := LocalSelectMode or smDouble;
        repeat
          Lock;
          if Event.What = evMouseAuto then
          begin
            MakeLocal(Event.Where, MouseLoc);
            D := Delta;
            if MouseLoc.X < 0 then
              Dec(D.X);
            if MouseLoc.X >= Size.X then
              Inc(D.X);
            if MouseLoc.Y < 0 then
              Dec(D.Y);
            if MouseLoc.Y >= Size.Y then
              Inc(D.Y);
            ScrollTo(D.X, D.Y);
          end;
          SetCurPtr(GetMousePtr(Event.Where), LocalSelectMode);
          LocalSelectMode := LocalSelectMode or smExtend;
          Unlock;
        //until not MouseEvent(Event, evMouseMove or evMouseAuto);
        until not MouseEvent(Event, evMouseMove);
        ClearEvent(Event);
      end;
    evKeyDown:
      begin
        case Event.CharCode of
          #9, #32..#255:
            begin
              Lock;
              if Overwrite and not HasSelection then
              begin
                if CurPtr <> LineEnd(CurPtr) then
                  SelEnd := NextChar(CurPtr);
              end;
              InsertText(@Event.CharCode, 1, False);
              TrackCursor(CenterCursor);
              Unlock;
            end;
        else
          Exit;
        end;
      end;

    evCommand:
      begin
        case Event.Command of
          cmFind: Find;
          cmReplace: Replace;
          cmSearchAgain: DoSearchReplace;
        else
          Lock;
          case Event.Command of
            cmCut: ClipCut;
            cmCopy: ClipCopy;
            cmPaste: ClipPaste;
            cmUndo: Undo;
            cmClear: DeleteSelect;
            cmCharLeft: SetCurPtr(PrevChar(CurPtr), LocalSelectMode);
            cmCharRight: SetCurPtr(NextChar(CurPtr), LocalSelectMode);
            cmWordLeft: SetCurPtr(PrevWord(CurPtr), LocalSelectMode);
            cmWordRight: SetCurPtr(NextWord(CurPtr), LocalSelectMode);
            cmLineStart: SetCurPtr(LineStart(CurPtr), LocalSelectMode);
            cmLineEnd: SetCurPtr(LineEnd(CurPtr), LocalSelectMode);
            cmLineUp: SetCurPtr(LineMove(CurPtr, -1), LocalSelectMode);
            cmLineDown: SetCurPtr(LineMove(CurPtr, 1), LocalSelectMode);
            cmPageUp: SetCurPtr(LineMove(CurPtr, -(Size.Y - 1)), LocalSelectMode);
            cmPageDown: SetCurPtr(LineMove(CurPtr, Size.Y - 1), LocalSelectMode);
            cmTextStart: SetCurPtr(0, LocalSelectMode);
            cmTextEnd: SetCurPtr(BufLen, LocalSelectMode);
            cmNewLine: NewLine;
            cmBackSpace: DeleteRange(PrevChar(CurPtr), CurPtr, True);
            cmDelChar: DeleteRange(CurPtr, NextChar(CurPtr), True);
            cmDelWord: DeleteRange(CurPtr, NextWord(CurPtr), False);
            cmDelStart: DeleteRange(LineStart(CurPtr), CurPtr, False);
            cmDelEnd: DeleteRange(CurPtr, LineEnd(CurPtr), False);
            cmDelLine: DeleteRange(LineStart(CurPtr), NextLine(CurPtr), False);
            cmInsMode: ToggleInsMode;
            cmStartSelect: StartSelect;
            cmHideSelect: HideSelect;
            cmIndentMode: AutoIndent := not AutoIndent;
          else
            Unlock;
            Exit;
          end;
          TrackCursor(CenterCursor);
          Unlock;
        end;
      end;

    evBroadcast:
      begin
        if Event.Command = cmScrollBarChanged then
        begin
          CheckScrollBar(HScrollBar, Delta.X);
          CheckScrollBar(VScrollBar, Delta.Y);
        end
        else
          Exit;
      end;
  else
    Exit;
  end;
  ClearEvent(Event);
end;

{ ******************************************************* }
{ TEditor Implementation - Motores de Inserción de Texto   }
{ ******************************************************* }

function TEditor.InsertBuffer(var P: PAnsiChar; Offset, Length: Integer;
  AllowUndo, SelectText: Boolean): Boolean;
var
  SelLen, DelLen, SelLines, Lines: Integer;
  NewSize: Int64;
begin
  Result := True;
  Selecting := False;
  SelLen := SelEnd - SelStart;
  if (SelLen = 0) and (Length = 0) then Exit;

  DelLen := 0;
  if AllowUndo then
  begin
    if CurPtr = SelStart then
      DelLen := SelLen
    else if SelLen > InsCount then
      DelLen := SelLen - InsCount;
  end;

  NewSize := Int64(BufLen + DelCount - SelLen + DelLen) + Length;
  if NewSize > (BufLen + DelCount) then
  begin
    { Validación adaptada al Heap ilimitado de 32/64 bits nativo }
    if not SetBufSize(NewSize) then
    begin
      EditorDialog(edOutOfMemory, nil);
      Result := False;
      SelEnd := SelStart;
      Exit;
    end;
  end;

  SelLines := CountLines(Buffer[BufPtr(SelStart)], SelLen);
  if CurPtr = SelEnd then
  begin
    if AllowUndo then
    begin
      if (DelLen > 0) and (Buffer <> nil) then
        Move(Buffer[SelStart], Buffer[CurPtr + GapLen - DelCount - DelLen], DelLen);
      Dec(InsCount, SelLen - DelLen);
    end;
    CurPtr := SelStart;
    Dec(CurPos.Y, SelLines);
  end;

  if Delta.Y > CurPos.Y then
  begin
    Dec(Delta.Y, SelLines);
    if Delta.Y < CurPos.Y then
      Delta.Y := CurPos.Y;
  end;

  if (Length > 0) and (P <> nil) and (Buffer <> nil) then
    Move(P[Offset], Buffer[CurPtr], Length);

  Lines := CountLines(Buffer[CurPtr], Length);
  Inc(CurPtr, Length);
  Inc(CurPos.Y, Lines);
  DrawLine := CurPos.Y;
  DrawPtr := LineStart(CurPtr);
  CurPos.X := CharPos(DrawPtr, CurPtr);

  if not SelectText then
    SelStart := CurPtr;

  SelEnd := CurPtr;
  Inc(BufLen, Length - SelLen);
  Dec(GapLen, Length - SelLen);

  if AllowUndo then
  begin
    Inc(DelCount, DelLen);
    Inc(InsCount, Length);
  end;

  Inc(Limit.Y, Lines - SelLines);
  Delta.Y := Max(0, Min(Delta.Y, Limit.Y - Size.Y));

  if not IsClipboard then
    Modified := True;

  SetBufSize(BufLen + DelCount);

  if (SelLines = 0) and (Lines = 0) then
    Update(ufLine)
  else
    Update(ufView);

  if IsClipboard then
    Message(Self, evBroadcast, vmShadowRepaint, nil);
end;

function TEditor.InsertFrom(Editor: TEditor): Boolean;
var
  ofs, Len : Integer;
begin
  if Editor = nil then
  begin
    Result := False;
    Exit;
  end;
  ofs := Editor.BufPtr(Editor.SelStart);
  Len := Editor.SelEnd - Editor.SelStart;
  Result := InsertBuffer(Editor.Buffer, ofs, Len, CanUndo, IsClipboard);
  if Result and (Clipboard = Self) then
    WinClipboard.SetTextBuf(Editor.Buffer, ofs, Len);
end;

function TEditor.InsertText(Text: Pointer; Length: Integer; SelectText: Boolean): Boolean;
var
  P: PAnsiChar;
begin
  P := PAnsiChar(Text);
  Result := InsertBuffer(P, 0, Length, CanUndo, SelectText);
end;

function TEditor.IsClipboard: Boolean;
begin
  Result := (Clipboard = Self);
end;

{ ******************************************************* }
{ TEditor Implementation - Motores de Búsqueda y Líneas   }
{ ******************************************************* }

function TEditor.Search(const FindStr: ShortString; Opts: Word): Boolean;
var
  I, PosIdx: Integer;
begin
  Result := False;
  PosIdx := CurPtr;
  repeat
    if (Opts and efCaseSensitive) <> 0 then
      I := DRIVERS.Scan(Buffer[BufPtr(PosIdx)], BufLen - PosIdx, FindStr)
    else
      I := DRIVERS.IScan(Buffer[BufPtr(PosIdx)], BufLen - PosIdx, FindStr);

    if I <> sfSearchFailed then
    begin
      Inc(I, PosIdx);
      if ((Opts and efWholeWordsOnly) = 0) or
         not (((I <> 0) and (BufChar(I - 1) in WordChars)) or
         ((I + Length(FindStr) <> BufLen) and (BufChar(I + Length(FindStr)) in WordChars))) then
      begin
        Lock;
        { Seleccionamos visualmente la coincidencia encontrada }
        SetSelect(I, I + Length(FindStr), False);
        TrackCursor(not CursorVisible);
        Unlock;
        Result := True;
        Exit;
      end
      else
        PosIdx := I + 1;
    end;
  until I = sfSearchFailed;
end;

procedure TEditor.DoSearchReplace;
var
  I: Word;
  C: Objects.TPoint; { Calificación explícita }
begin
  repeat
    I := cmCancel;
    if not Search(FindStr, EditorFlags) then
    begin
      if (EditorFlags and (efReplaceAll or efDoReplace)) <> (efReplaceAll or efDoReplace) then
        EditorDialog(edSearchFailed, nil);
    end
    else if (EditorFlags and efDoReplace) <> 0 then
    begin
      I := cmYes;
      if (EditorFlags and efPromptOnReplace) <> 0 then
      begin
        MakeGlobal(Cursor, C);
        { Pasamos la dirección de nuestro Objects.TPoint }
        I := EditorDialog(edReplacePrompt, @C);
      end;
      if I = cmYes then
      begin
        Lock;
        InsertText(@ReplaceStr[1], Length(ReplaceStr), False);
        TrackCursor(False);
        Unlock;
      end;
    end;
  until (I = cmCancel) or ((EditorFlags and efReplaceAll) = 0);
end;

function TEditor.LineStart(P: Integer): Integer;
var
  Idx: Integer;
begin
  Idx := P;
  while (Idx > 0) and (BufChar(Idx - 1) <> #10) and (BufChar(Idx - 1) <> #13) do
    Dec(Idx);
  Result := Idx;
end;

function TEditor.LineEnd(P: Integer): Integer;
var
  Idx: Integer;
begin
  Idx := P;
  while (Idx < BufLen) and (BufChar(Idx) <> #13) and (BufChar(Idx) <> #10) do
    Inc(Idx);
  Result := Idx;
end;

function TEditor.LineMove(P: Integer; Count: Integer): Integer;
var
  PosIdx: Integer;
  I: Integer;
  Counter: Integer;
begin
  I := P;
  PosIdx := P;
  PosIdx := LineStart(PosIdx);
  Counter := CharPos(PosIdx, I);

  while Count <> 0 do
  begin
    I := PosIdx;
    if Count < 0 then
    begin
      PosIdx := PrevLine(PosIdx);
      Inc(Count);
    end
    else
    begin
      PosIdx := NextLine(PosIdx);
      Dec(Count);
    end;
  end;

  if PosIdx <> I then
    PosIdx := CharPtr(PosIdx, Counter);

  Result := PosIdx;
end;

function TEditor.NextChar(P: Integer): Integer;
var
  Idx: Integer;
begin
  Idx := P;
  if Idx < BufLen then
  begin
    Inc(Idx);
    { Sincronización del salto de línea de doble carácter de DOS (#13#10) }
    if (Idx < BufLen) and (BufChar(Idx - 1) = #13) and (BufChar(Idx) = #10) then
      Inc(Idx);
  end;
  Result := Idx;
end;

function TEditor.NextLine(P: Integer): Integer;
begin
  Result := NextChar(LineEnd(P));
end;

function TEditor.NextWord(P: Integer): Integer;
var
  Idx: Integer;
begin
  Idx := P;
  while (Idx < BufLen) and (BufChar(Idx) in WordChars) do
    Idx := NextChar(Idx);
  while (Idx < BufLen) and not (BufChar(Idx) in WordChars) do
    Idx := NextChar(Idx);
  Result := Idx;
end;

function TEditor.PrevChar(P: Integer): Integer;
var
  Idx: Integer;
begin
  Idx := P;
  if Idx > 0 then
  begin
    Dec(Idx);
    if (Idx > 0) and (BufChar(Idx - 1) = #13) and (BufChar(Idx) = #10) then
      Dec(Idx);
  end;
  Result := Idx;
end;

function TEditor.PrevLine(P: Integer): Integer;
begin
  Result := LineStart(PrevChar(P));
end;

function TEditor.PrevWord(P: Integer): Integer;
var
  Idx: Integer;
begin
  Idx := P;
  while (Idx > 0) and not (BufChar(PrevChar(Idx)) in WordChars) do
    Idx := PrevChar(Idx);
  while (Idx > 0) and (BufChar(PrevChar(Idx)) in WordChars) do
    Idx := PrevChar(Idx);
  Result := Idx;
end;

procedure TEditor.NewLine;
const
  CrLf: array[1..2] of AnsiChar = #13#10;
var
  I, P: Integer;
begin
  P := LineStart(CurPtr);
  I := P;
  while (I < CurPtr) and ((BufChar(I) = ' ') or (BufChar(I) = #9)) do
    Inc(I);

  InsertText(@CrLf, 2, False);
  if AutoIndent and (Buffer <> nil) then
    InsertText(@Buffer[BufPtr(P)], I - P, False);
end;

{ ******************************************************* }
{ TEditor Implementation - Gestión de Cursor y Clipboard  }
{ ******************************************************* }

procedure TEditor.SetSelect(NewStart, NewEnd: Integer; CurStart: Boolean);
var
  Flags: Byte;
  P, L: Integer;
begin
  if CurStart then
    P := NewStart
  else
    P := NewEnd;

  Flags := ufUpdate;
  if (NewStart <> SelStart) or (NewEnd <> SelEnd) then
  begin
    if (NewStart <> NewEnd) or (SelStart <> SelEnd) then
      Flags := ufView;
  end;

  if P <> CurPtr then
  begin
    if P > CurPtr then
    begin
      L := P - CurPtr;
      if Buffer <> nil then
        Move(Buffer[CurPtr + GapLen], Buffer[CurPtr], L);
      Inc(CurPos.Y, CountLines(Buffer[CurPtr], L));
      CurPtr := P;
    end
    else
    begin
      L := CurPtr - P;
      CurPtr := P;
      Dec(CurPos.Y, CountLines(Buffer[CurPtr], L));
      if Buffer <> nil then
        Move(Buffer[CurPtr], Buffer[CurPtr + GapLen], L);
    end;
    DrawLine := CurPos.Y;
    DrawPtr := LineStart(P);
    CurPos.X := CharPos(DrawPtr, P);
    DelCount := 0;
    InsCount := 0;
    SetBufSize(BufLen);
  end;
  SelStart := NewStart;
  SelEnd := NewEnd;
  Update(Flags);
end;

procedure TEditor.SetCurPtr(P: Integer; SelectMode: Byte);
var
  Anchor: Integer;
begin
  if (SelectMode and smExtend) = 0 then
    Anchor := P
  else if CurPtr = SelStart then
    Anchor := SelEnd
  else
    Anchor := SelStart;

  if P < Anchor then
  begin
    if (SelectMode and smDouble) <> 0 then
    begin
      P := PrevLine(NextLine(P));
      Anchor := NextLine(PrevLine(Anchor));
    end;
    SetSelect(P, Anchor, True);
  end
  else
  begin
    if (SelectMode and smDouble) <> 0 then
    begin
      P := NextLine(P);
      Anchor := PrevLine(NextLine(Anchor));
    end;
    SetSelect(Anchor, P, False);
  end;
end;

procedure TEditor.TrackCursor(Center: Boolean);
begin
  if Center then
    ScrollTo(CurPos.X - Size.X + 1, CurPos.Y - Size.Y div 2)
  else
  begin
    ScrollTo(Max(CurPos.X - Size.X + 1, Min(Delta.X, CurPos.X)),
             Max(CurPos.Y - Size.Y + 1, Min(Delta.Y, CurPos.Y)));
  end;
end;

procedure TEditor.Undo;
var
  LengthVal: Integer;
begin
  if (DelCount <> 0) or (InsCount <> 0) then
  begin
    SelStart := CurPtr - InsCount;
    SelEnd := CurPtr;
    LengthVal := DelCount;
    DelCount := 0;
    InsCount := 0;
    InsertBuffer(Buffer, CurPtr + GapLen - LengthVal, LengthVal, False, True);
  end;
end;

function TEditor.ClipCopy: Boolean;
begin
  Result := False;
  { Modificación plana directa sobre la clase Clipboard }
  if (Clipboard <> nil) and (Clipboard <> Self) then
  begin
    Result := Clipboard.InsertFrom(Self);
    Selecting := False;
    Update(ufUpdate);
  end;
end;

procedure TEditor.ClipCut;
begin
  if ClipCopy then
    DeleteSelect;
end;

procedure TEditor.ClipPaste;
begin
  if (Clipboard <> nil) and (Clipboard <> Self) then
    InsertFrom(Clipboard);
end;

procedure TEditor.DeleteRange(StartPtr, EndPtr: Integer; DelSelect: Boolean);
begin
  if HasSelection and DelSelect then
    DeleteSelect
  else
  begin
    SetSelect(CurPtr, EndPtr, True);
    DeleteSelect;
    SetSelect(StartPtr, CurPtr, False);
    DeleteSelect;
  end;
end;

procedure TEditor.Find;
var
  FindRec: TFindDialogRec;
begin
  { Inicialización limpia de la estructura estricta packed record de AnsiChar }
  FillChar(FindRec, SizeOf(TFindDialogRec), 0);
  FindRec.Find := FindStr;
  FindRec.Options := EditorFlags;

  if EditorDialog(edFind, @FindRec) <> cmCancel then
  begin
    FindStr := FindRec.Find; //ShortString(PAnsiChar(@FindRec.Find));
    EditorFlags := FindRec.Options and (not efDoReplace);
    DoSearchReplace;
  end;
end;

procedure TEditor.Replace;
var
  ReplaceRec: TReplaceDialogRec;
begin
  FillChar(ReplaceRec, SizeOf(TReplaceDialogRec), 0);
  ReplaceRec.Find := FindStr;
  ReplaceRec.Replace := ReplaceStr;
  ReplaceRec.Options := EditorFlags;

  if EditorDialog(edReplace, @ReplaceRec) <> cmCancel then
  begin
    FindStr := ReplaceRec.Find;
    ReplaceStr := ReplaceRec.Replace;
    EditorFlags := ReplaceRec.Options or efDoReplace;
    DoSearchReplace;
  end;
end;

procedure TEditor.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable); { Invoca TView.SetState nativo }
  case AState of
    sfActive:
      begin
        if HScrollBar <> nil then HScrollBar.SetState(sfVisible, Enable);
        if VScrollBar <> nil then VScrollBar.SetState(sfVisible, Enable);
        if Indicator <> nil then Indicator.SetState(sfVisible, Enable);
        UpdateCommands;
      end;
    sfExposed:
      begin
        if Enable then
          Unlock;
      end;
  end;

  if (AState = sfFocused) or (AState = sfCursorVis) then
  begin
    Drivers.ShowHideCursor(Enable and ((State and sfSelected) <> 0));
    if Enable then
    begin
      SetCursor(CurPos.X - Delta.X, CurPos.Y - Delta.Y);
      //SetCursor(CurPos - FirstPos, 0);
    end;
  end;
end;

procedure TEditor.SetCursor(X, Y: Integer);
var
  LocalPoint: Objects.TPoint;
  GlobalPoint: Objects.TPoint;
  R : Objects.TRect;
  CursorVisible : Boolean;
begin
  inherited SetCursor(X, Y);
  if Self.State and sfFocused <> 0 then
  begin
    LocalPoint.Assign(X, Y);
    Self.GetClipRect(R);
    CursorVisible := R.Contains(LocalPoint);
    if CursorVisible then
    begin
      Self.MakeGlobal(LocalPoint, GlobalPoint);
      if (DRIVERS.WhereX <> GlobalPoint.X) or (DRIVERS.WhereY <> GlobalPoint.Y) then
        DRIVERS.GotoXY(GlobalPoint.X, GlobalPoint.Y);
    end;
    if (Self.State and sfCursorVis <> 0) and (not DRIVERS.CursorIsShow) then
      Drivers.ShowHideCursor(CursorVisible)
    else if (Self.State and sfCursorVis = 0) and (DRIVERS.CursorIsShow) then
      Drivers.ShowHideCursor(False);
  end;
end;

procedure TEditor.Store(var S: TStream);
begin
  inherited Store(S); { Serialización nativa de la clase base }
  PutPeerViewPtr(S, HScrollBar);
  PutPeerViewPtr(S, VScrollBar);
  PutPeerViewPtr(S, Indicator);
  if NOT objects.isWin16 then
    S.Write(BufSize, SizeOf(Integer))
  else
    S.Write(TLong(BufSize).LongLo, SizeOf(smallInt));

  S.Write(CanUndo, SizeOf(Boolean));
end;

function TEditor.Valid(Command: Word): Boolean;
begin
  Result := IsValid;
end;

{ ******************************************************* }
{ TMemo Implementation                                    }
{ ******************************************************* }

constructor TMemo.Load(var S: TStream);
var
  LengthVal: Integer;
begin
  inherited Load(S);
  if NOT objects.isWin16 then
  begin
    S.Read(LengthVal, SizeOf(Integer));
  end
  else begin
    LengthVal := 0;
    S.Read(LengthVal, SizeOf(smallInt));
  end;
  if IsValid then
  begin
    if Buffer <> nil then
      S.Read(Buffer[BufSize - LengthVal], LengthVal);
    SetBufLen(LengthVal);
  end
  else
    S.Seek(S.GetPos + LengthVal);
end;

function TMemo.DataSize: DWord;
begin
  Result := SizeOf(TMemoData);
end;

procedure TMemo.GetData(var Rec);
var
  Data: TMemoData absolute Rec;
begin
  if Length(Data.Buffer) <= Self.BufSize then   //16
    setLength(Data.Buffer, Self.BufSize+1);     //buffer 0..16

  Data.Length := BufLen;    //16
  if Buffer <> nil then
  begin
    Move(Buffer^, Data.Buffer[0], CurPtr);  //CurPtr=18
    Move(Buffer[CurPtr + GapLen], Data.Buffer[CurPtr], BufLen - CurPtr);
    FillChar(Data.Buffer[BufLen], BufSize - BufLen, 0);
  end;
end;

function TMemo.GetPalette: PPalette;
const
  P1 : Pointer = @CMemo;
  P2 : Pointer = @CEditor;
begin
  Result := P1;
  if (Owner <> nil) and (not IsDesignTime) then
  begin
    if not (Owner is PDialog) then
      Result := P2;
  end;
end;

procedure TMemo.HandleEvent(var Event: TEvent);
begin
  { El campo de notas TMemo ignora las tabulaciones de salto para permitir indentar textualmente }
  if (Event.What <> evKeyDown) or (Event.KeyCode <> kbTab) then
    inherited HandleEvent(Event);
end;

procedure TMemo.SetData(var Rec);
var
  Data: TMemoData absolute Rec;
  L   : Integer;
begin
  if Buffer <> nil then
  begin
    L := Length(Data.Buffer);
    if L = 0 then
    begin
      setLength(Data.Buffer, Self.BufSize);
      FillChar(Data.Buffer[0], Self.BufSize, 0);
      Data.Length := 0;
    end
    else if L <> Self.BufSize then
    begin
      setLength(Data.Buffer, Self.BufSize);
      if Data.Length > Self.BufSize then
        Data.Length := Self.BufSize;
    end;
    Move(Data.Buffer[0], Buffer[BufSize - Data.Length], Data.Length);
  end;
  SetBufLen(Data.Length);
end;

procedure TMemo.Store(var S: TStream);
begin
  inherited Store(S);
  if NOT objects.isWin16 then
  begin
    S.Write(BufLen, SizeOf(Integer));
  end
  else begin
    S.Write(TLong(BufLen).LongLo, SizeOf(smallInt));
  end;

  if Buffer <> nil then
  begin
    S.Write(Buffer^, CurPtr);
    if BufLen - CurPtr > 0 then
      S.Write(Buffer[CurPtr + GapLen], BufLen - CurPtr);
  end;
end;

{ ******************************************************* }
{ TEditor Implementation - Cierre de Comandos             }
{ ******************************************************* }

procedure TEditor.UpdateCommands;
begin
  SetCmdState(cmUndo, (DelCount <> 0) or (InsCount <> 0));
  if not IsClipboard then
  begin
    SetCmdState(cmCut, HasSelection);
    SetCmdState(cmCopy, HasSelection);
    SetCmdState(cmPaste, (Clipboard <> nil) and Clipboard.HasSelection);
  end;
  SetCmdState(cmClear, HasSelection);
  SetCmdState(cmFind, True);
  SetCmdState(cmReplace, True);
  SetCmdState(cmSearchAgain, True);
end;

//call from windows clipboard
procedure TEditor.UpdateClipboardWin;
var
  pText : PAnsiChar;
  pAux  : Pointer;
  Size  : Integer;
begin
  if (WinClipboard.HasFormat(CF_TEXT)) and (IsClipboard) then
  begin
    pText := WinClipboard.GetTextBuf(Size);
    if pText <> nil then
    begin
      pAux := pText;
      Self.InsertBuffer(pText, 0, Size, CanUndo, IsClipboard);
      Memory.DisposeBuffer(pAux);
      UpdateCommands;
    end;
  end;
end;

{ ******************************************************* }
{ TFileEditor Implementation                              }
{ ******************************************************* }

constructor TFileEditor.Init(var Bounds: Objects.TRect; AHScrollBar, AVScrollBar: TScrollBar;
  AIndicator: TIndicator; AFileName: FNameStr);
begin
  inherited Init(Bounds, AHScrollBar, AVScrollBar, AIndicator, 0); { Invoca TEditor.Init base con búfer 0 }
  if AFileName <> '' then
  begin
    FileName := DRIVERS.FExpand(AFileName);

    if IsValid then
      IsValid := LoadFile;
  end;
end;

constructor TFileEditor.Load(var S: TStream);
var
  SStart, SEnd, Curs: Integer;
  Len: Byte;
begin
  inherited Load(S);
  BufSize := 0;
  S.Read(Len, SizeOf(Byte));
  S.Read(FileName[1], Len);
  FileName[0] := AnsiChar(Len);

  if IsValid then
    IsValid := LoadFile;

  if NOT objects.isWin16 then
  begin
    S.Read(SStart, SizeOf(Integer));
    S.Read(SEnd, SizeOf(Integer));
    S.Read(Curs, SizeOf(Integer));
  end
  else begin
    SStart := 0;
    SEnd   := 0;
    Curs   := 0;
    S.Read(SStart, SizeOf(smallInt));
    S.Read(SEnd, SizeOf(smallInt));
    S.Read(Curs, SizeOf(smallInt));
  end;

  if IsValid and (SEnd <= BufLen) then
  begin
    SetSelect(SStart, SEnd, Curs = SStart);
    TrackCursor(True);
  end;
end;

procedure TFileEditor.DoneBuffer;
begin
  Memory.DisposeBuffer(Pointer(Buffer));
end;

procedure TFileEditor.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmSave: Save;
      cmSaveAs: SaveAs;
    else
      Exit;
    end;
    ClearEvent(Event);
  end;
end;

procedure TFileEditor.InitBuffer;
begin
  { El FileEditor inicializa un bloque base inicial de 4KB nativo }
  Memory.NewBuffer(Pointer(Buffer), $1000);
  BufSize := $1000;
end;

{ --- REFACTORIZACIÓN COMPATIBLE 32/64 BITS DE LOADFILE VIA SYSUTILS --- }
function TFileEditor.LoadFile: Boolean;
var
  FileHandle: THandle;
  FSize: Int64;
  ReadBytes: Integer;
  Dir, FN, Ext : FNameStr;
begin
  Result := False;
  if FileName = '' then Exit;

  if not DRIVERS.FExist(FileName) then
  begin
    DRIVERS.FSplit(FileName, Dir, FN, Ext);
    if Ext <> '.' then
      FN := FN + Ext;

    if DRIVERS.FExist(FN) then
    begin
      Dir := DRIVERS.GetAppDirectory;
      if Dir[Length(Dir)] = '\' then
        Dec(Dir[0]);
      FileName := Dir + '\' + FN;
    end;
  end;

  FileHandle := System.SysUtils.FileOpen(string(FileName), fmOpenRead or fmShareDenyNone);
  if FileHandle = INVALID_HANDLE_VALUE then
  begin
    EditorDialog(edReadError, @FileName);
    SetBufLen(0);
    Exit;
  end;

  try
    FSize := System.SysUtils.FileSeek(FileHandle, Int64(0), 2); { Obtiene tamaño físico del archivo }
    System.SysUtils.FileSeek(FileHandle, Int64(0), 0);

    if not SetBufSize(FSize) then
    begin
      EditorDialog(edOutOfMemory, nil);
      Exit;
    end;

    if FSize > 0 then
    begin
      ReadBytes := System.SysUtils.FileRead(FileHandle, Buffer[BufSize - FSize], FSize);
      if ReadBytes <> FSize then
      begin
        EditorDialog(edReadError, @FileName);
        SetBufLen(0);
        Exit;
      end;
    end;

    SetBufLen(FSize);
    Result := True;
  finally
    System.SysUtils.FileClose(FileHandle);
  end;
end;

function TFileEditor.Save: Boolean;
begin
  if FileName = '' then
    Result := SaveAs
  else
    Result := SaveFile;
end;

function TFileEditor.SaveAs: Boolean;
begin
  Result := False;
  if EditorDialog(edSaveAs, @FileName) <> cmCancel then
  begin
    FileName := ShortString(System.SysUtils.ExpandFileName(string(FileName)));
    Message(Owner, evBroadcast, cmUpdateTitle, nil);
    Result := SaveFile;
    if IsClipboard then
      FileName := '';
  end;
end;

{ --- REFACTORIZACIÓN COMPATIBLE 32/64 BITS DE SAVEFILE VIA SYSUTILS --- }
function TFileEditor.SaveFile: Boolean;
var
  FileHandle: THandle;
  BackupName: ShortString;
  Dir, Name, Ext: ShortString;
  SysStr: string;
begin
  Result := False;
  if (EditorFlags and efBackupFiles) <> 0 then
  begin
    SysStr := string(FileName);
    Dir := ShortString(ExtractFilePath(SysStr));
    Name := ShortString(ExtractFileName(SysStr));
    Ext := ShortString(ExtractFileExt(SysStr));
    BackupName := Dir + Name + '.BAK';

    { En Windows plano eliminamos el BAK previo si existe antes de renombrar }
    if System.SysUtils.FileExists(string(BackupName)) then
      System.SysUtils.DeleteFile(string(BackupName));

    System.SysUtils.RenameFile(string(FileName), string(BackupName));
  end;

  FileHandle := System.SysUtils.FileCreate(string(FileName));
  if FileHandle = INVALID_HANDLE_VALUE then
  begin
    EditorDialog(edCreateError, @FileName);
    Exit;
  end;

  try
    if CurPtr > 0 then
    begin
      if System.SysUtils.FileWrite(FileHandle, Buffer^, CurPtr) <> CurPtr then
      begin
        EditorDialog(edWriteError, @FileName);
        Exit;
      end;
    end;

    if BufLen - CurPtr > 0 then
    begin
      if System.SysUtils.FileWrite(FileHandle, Buffer[CurPtr + GapLen], BufLen - CurPtr) <> (BufLen - CurPtr) then
      begin
        EditorDialog(edWriteError, @FileName);
        Exit;
      end;
    end;

    Modified := False;
    Update(ufUpdate);
    Result := True;
  finally
    System.SysUtils.FileClose(FileHandle);
  end;
end;

function TFileEditor.SetBufSize(NewSize: Integer; const AMemAlign : Boolean = True): Boolean;
var
  N: Integer;
begin
  Result := False;
  if NewSize = 0 then
    NewSize := $1000
  else if AMemAlign then
    NewSize := (NewSize + $0FFF) and (not $0FFF);

  if NewSize <> BufSize then
  begin
    if NewSize > BufSize then
    begin
      { Expandimos usando el asignador maestro dinámico de tu Memory.pas }
      if not Memory.SetBufferSize(Pointer(Buffer), NewSize) then
        Exit;
    end;

    N := BufLen - CurPtr + DelCount;
    if (Buffer <> nil) and (N > 0) then
    begin
      Move(Buffer[BufSize - N], Buffer[NewSize - N], N);
    end;

    if NewSize < BufSize then
    begin
      if not Memory.SetBufferSize(Pointer(Buffer), NewSize) then
        Exit;
    end;

    BufSize := NewSize;
    GapLen := BufSize - BufLen;
  end;
  Result := True;
end;

procedure TFileEditor.Store(var S: TStream);
var
  Len: Byte;
begin
  inherited Store(S);
  Len := Length(FileName);
  S.Write(Len, SizeOf(Byte));
  if Len > 0 then
    S.Write(FileName[1], Len);

  if NOT objects.isWin16 then
  begin
    S.Write(SelStart, SizeOf(Integer));
    S.Write(SelEnd, SizeOf(Integer));
    S.Write(CurPtr, SizeOf(Integer));
  end
  else begin
    S.Write(TLong(SelStart).LongLo, SizeOf(smallInt));
    S.Write(TLong(SelEnd).LongLo, SizeOf(smallInt));
    S.Write(TLong(CurPtr).LongLo, SizeOf(smallInt));
  end;
end;

procedure TFileEditor.UpdateCommands;
begin
  inherited UpdateCommands;
  SetCmdState(cmSave, True);
  SetCmdState(cmSaveAs, True);
end;

function TFileEditor.Valid(Command: Word): Boolean;
var
  D: Integer;
  FN: FNameStr;
begin
  if Command = cmValid then
    Result := IsValid
  else
  begin
    Result := True;
    if Modified then
    begin
      if FileName = '' then
        D := edSaveUntitled
      else
        D := edSaveModify;

      FN := FExtractName(FileName);

      case EditorDialog(D, @FN) of
        cmYes: Result := Save;
        cmNo: Modified := False;
        cmCancel: Result := False;
      end;
    end;
  end;
end;

{ ******************************************************* }
{ TEditWindow Implementation                              }
{ ******************************************************* }

constructor TEditWindow.Init(var Bounds: Objects.TRect; AFileName: ShortString; ANumber: Integer);
var
  HScrollBar, VScrollBar: TScrollBar;
  IndicatorComp: TIndicator;
  R: Objects.TRect;
begin
  inherited Init(Bounds, '', ANumber); { Invoca TWindow.Init nativo }
  Options := Options or ofTileable;

  { 1. Construcción e inserción de la Barra de Desplazamiento Horizontal }
  R.Assign(18, Size.Y - 1, Size.X - 2, Size.Y);
  HScrollBar := TScrollBar.Init(R);
  HScrollBar.Hide;
  Insert(HScrollBar);

  { 2. Construcción e inserción de la Barra de Desplazamiento Vertical }
  R.Assign(Size.X - 1, 1, Size.X, Size.Y - 1);
  VScrollBar := TScrollBar.Init(R);
  VScrollBar.Hide;
  Insert(VScrollBar);

  { 3. Construcción e inserción del Indicador de Posición de Cursor }
  R.Assign(2, Size.Y - 1, 16, Size.Y);
  IndicatorComp := TIndicator.Init(R);
  IndicatorComp.Hide;
  Insert(IndicatorComp);

  { 4. Inicialización e inserción del Editor de Archivo Principal }
  GetExtent(R);
  R.Grow(-1, -1);
  Editor := TFileEditor.Init(R, HScrollBar, VScrollBar, IndicatorComp, AFileName);
  Insert(Editor);
end;

constructor TEditWindow.Load(var S: TStream);
begin
  inherited Load(S); { Invoca TWindow.Load nativo }
  GetSubViewPtr(S, Editor);
end;

procedure TEditWindow.Close;
begin
  if (Editor <> nil) and Editor.IsClipboard then
    Hide
  else
    inherited Close; { Destrucción segura estilo Delphi }
end;

function TEditWindow.GetTitle(MaxSize: Integer): TTitleStr;
begin
  if Editor = nil then
    Result := 'Untitled'
  else if Editor.IsClipboard then
    Result := 'Clipboard'
  else if Editor.FileName = '' then
    Result := 'Untitled'
  else begin
    //Result := TTitleStr(Editor.FileName);
    Result := TTitleStr(System.SysUtils.ExtractFileName(String(Editor.FileName)));
  end;
end;

procedure TEditWindow.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event); { Invoca TWindow.HandleEvent }
  if (Event.What = evBroadcast) and (Event.Command = cmUpdateTitle) then
  begin
    if Frame <> nil then
      Frame.DrawView;
    ClearEvent(Event);
  end;
end;

procedure TEditWindow.SizeLimits(var Min, Max: Objects.TPoint);
begin
  inherited SizeLimits(Min, Max);
  Min.X := 23;
end;

procedure TEditWindow.Store(var S: TStream);
begin
  inherited Store(S);
  PutSubViewPtr(S, Editor);
end;



//TStream registration records
const
  REditor: TStreamRec = (
    ObjType: 70;
    VmtLink: 0; //Ofs(TypeOf(TEditor)^);
    Load: @TEditor.Load;
    Store: @TEditor.Store;
    Next: nil
  );

  RMemo: TStreamRec = (
    ObjType: 71;
    VmtLink: 0; //Ofs(TypeOf(TMemo)^);
    Load: @TMemo.Load;
    Store: @TMemo.Store;
    Next: nil
  );

  RFileEditor: TStreamRec = (
    ObjType: 72;
    VmtLink: 0; //Ofs(TypeOf(TFileEditor)^);
    Load: @TFileEditor.Load;
    Store: @TFileEditor.Store;
    Next: nil
  );

  RIndicator: TStreamRec = (
    ObjType: 73;
    VmtLink: 0; //Ofs(TypeOf(TIndicator)^);
    Load: @TIndicator.Load;
    Store: @TIndicator.Store;
    Next: nil
  );

  REditWindow: TStreamRec = (
    ObjType: 74;
    VmtLink: 0; //Ofs(TypeOf(TEditWindow)^);
    Load: @TEditWindow.Load;
    Store: @TEditWindow.Store;
    Next: nil
  );

procedure RegisterEditors;
begin
  REditor.VmtLink := NativeInt(TEditor);
  RMemo.VmtLink := NativeInt(TMemo);
  RFileEditor.VmtLink := NativeInt(TFileEditor);
  RIndicator.VmtLink := NativeInt(TIndicator);
  REditWindow.VmtLink := NativeInt(TEditWindow);

  RegisterType(REditor);
  RegisterType(RMemo);
  RegisterType(RFileEditor);
  RegisterType(RIndicator);
  RegisterType(REditWindow);
end;

initialization
  RegisterEditors;

end.



