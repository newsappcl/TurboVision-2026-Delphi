{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Turbo Vision Unit                               }
{                                                       }
{       Copyright (c) 1992 Borland International        }
{                                                       }
{*******************************************************}

unit STDDLG;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views, Dialogs;

type
  TFileInputLine = class;
  TFileCollection = class;
  TSortedListBox = class;
  TFileList = class;
  TFileInfoPane = class;
  TFileDialog = class;
  TDirCollection = class;
  TDirListBox = class;
  TChDirDialog = class;


  PFileInputLine = TFileInputLine;
  PFileCollection = TFileCollection;
  PSortedListBox = TSortedListBox;
  PFileList = TFileList;
  PFileInfoPane = TFileInfoPane;
  PFileDialog = TFileDialog;
  PDirCollection = TDirCollection;
  PDirListBox = TDirListBox;
  PChDirDialog = TChDirDialog;

  { TTVSearchRec - Renombrado para evitar conflicto con System.SysUtils }
  PTVSearchRec = ^TTVSearchRec;
  TTVSearchRec = packed record
    Attr      : Byte;
    Time      : Longint;
    Size      : Longint;
    Name      : shortString;
    shortName : Name8_3;
  end;

  { TFileInputLine Class }
  TFileInputLine = class(TInputLine)
  public
    constructor Init(var Bounds: objects.TRect; AMaxLen: Integer); reintroduce;
    procedure HandleEvent(var Event: TEvent); override;
    function DataSize: DWord; override;
    procedure SetData(var Rec); override;
  end;

  { TFileCollection Class }
  TFileCollection = class(TSortedCollection)
  public
    destructor Done; override;
    function Compare(Key1, Key2: Pointer): Integer; override;
    procedure FreeItem(Item: Pointer); override;
    function GetItem(var S: TStream): Pointer; override;
    procedure PutItem(var S: TStream; Item: Pointer); override;
  end;

  { TSortedListBox Class }
  TSortedListBox = class(TListBox)
  public
    SearchPos: Word;
    ShiftState: Byte;
    constructor Init(var Bounds: objects.TRect; ANumCols: Word; AScrollBar: TScrollBar); reintroduce;
    procedure HandleEvent(var Event: TEvent); override;
    function GetKey(var S: ShortString): Pointer; virtual;
    procedure NewList(AList: TCollection); override;
  end;

  { TFileList Class }
  TFileList = class(TSortedListBox)
  public
    constructor Init(var Bounds: objects.TRect; AScrollBar: TScrollBar); reintroduce;
    destructor Done; override;
    function DataSize: DWord; override;
    procedure FocusItem(Item: Integer); override;
    procedure GetData(var Rec); override;
    function GetKey(var S: ShortString): Pointer; override;
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure ReadDirectory(AWildCard: ShortString);
    procedure SetData(var Rec); override;
  end;

  { TFileInfoPane Class }
  TFileInfoPane = class(TView)
  public
    S: TTVSearchRec;
    constructor Init(var Bounds: objects.TRect); reintroduce;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
  end;

  { TFileDialog Class }
  TWildStr = ShortString;
  TFileDialog = class(TDialog)
  public
    FileName: TFileInputLine;
    FileList: TFileList;
    WildCard: TWildStr;
    Directory: PString;
    constructor Init(AWildCard: TWildStr; const ATitle, InputName: ShortString; AOptions: Word; HistoryId: Byte); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure GetData(var Rec); override;
    procedure GetFileName(var S: ShortString);
    procedure HandleEvent(var Event: TEvent); override;
    procedure SetData(var Rec); override;
    procedure Store(var S: TStream); override;
    function Valid(Command: Word): Boolean; override;
    function GetFileRec : TTVSearchRec;
  private
    DlgOptions : Word;
    RecFile : PTVSearchRec;
    procedure ReadDirectory;
  end;

  { TDirEntry - Estructura empaquetada para el árbol de directorios }
  PDirEntry = ^TDirEntry;
  TDirEntry = packed record
    DisplayText: PString;
    Directory: PString;
  end;

  { TDirCollection Class }
  TDirCollection = class(TCollection)
  public
    function GetItem(var S: TStream): Pointer; override;
    procedure FreeItem(Item: Pointer); override;
    procedure PutItem(var S: TStream; Item: Pointer); override;
  end;

  { TDirListBox Class }
  TDirListBox = class(TListBox)
  public
    Dir: ShortString;
    Cur: Word;
    constructor Init(var Bounds: objects.TRect; AScrollBar: TScrollBar); reintroduce;
    destructor Done; override;
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
    procedure HandleEvent(var Event: TEvent); override;
    function IsSelected(Item: Integer): Boolean; override;
    procedure NewDirectory(var ADir: ShortString);
    procedure SetState(AState: Word; Enable: Boolean); override;
  end;

  { TChDirDialog Class }
  TChDirDialog = class(TDialog)
  public
    DirInput: TInputLine;
    DirList: TDirListBox;
    OkButton: TButton;
    ChDirButton: TButton;
    constructor Init(AOptions: Word; HistoryId: Word); reintroduce;
    destructor Done; override;
    constructor Load(var S: TStream); override;
    function DataSize: DWord; override;
    procedure GetData(var Rec); override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure SetData(var Rec); override;
    procedure Store(var S: TStream); override;
    function Valid(Command: Word): Boolean; override;
  private
    DlgOptions : Word;
    procedure SetUpDialog;
  end;

const
  CInfoPane = #30;

  { Constantes de opciones de diálogo estándar }
  fdOkButton      = $0001;
  fdOpenButton    = $0002;
  fdReplaceButton = $0004;
  fdClearButton   = $0008;
  fdHelpButton    = $0010;
  fdNoLoadDir     = $0100;

  cdNormal     = $0000;
  cdNoLoadDir  = $0001;
  cdHelpButton = $0002;

implementation

uses System.SysUtils, App, Memory, HistList, MsgBox;

function NewDirEntry(const DisplayText, Directory: ShortString): PDirEntry;
var
  Entry: PDirEntry;
begin
  Memory.NewBuffer(Pointer(Entry), SizeOf(TDirEntry));
  //GetMe(Entry, SizeOf(TDirEntry));
  if Entry <> nil then
  begin
    FillChar(Entry^, SizeOf(TDirEntry), 0);
    Entry^.DisplayText := Objects.NewStr(DisplayText, False);
    Entry^.Directory := Objects.NewStr(Directory);
  end;
  Result := Entry;
end;

procedure DisposeDirEntry(var DirItem: PDirEntry);
begin
  if DirItem^.DisplayText <> nil then
  begin
    Objects.DisposeStr(DirItem^.DisplayText);
  end;
  if DirItem^.Directory <> nil then
  begin
    Objects.DisposeStr(DirItem^.Directory);
  end;
  Memory.DisposeBuffer(Pointer(DirItem));
  //FreeMe(DirItem, SizeOf(TDirEntry));
  DirItem := nil;
end;


{ ******************************************************* }
{ TFileInputLine Implementation                           }
{ ******************************************************* }

constructor TFileInputLine.Init(var Bounds: Objects.TRect; AMaxLen: Integer);
begin
  inherited Init(Bounds, AMaxLen); { Invoca TInputLine.Init nativo }
  EventMask := EventMask or evBroadcast;
end;

procedure TFileInputLine.HandleEvent(var Event: TEvent);
var
  SearchRecPtr: PTVSearchRec;
begin
  inherited HandleEvent(Event);

  if (Event.What = evBroadcast) and (Event.Command = cmFileFocused) and ((State and sfSelected) = 0) then
  begin
    SearchRecPtr := PTVSearchRec(Event.InfoPtr);
    if SearchRecPtr <> nil then
    begin
      { Acceso riguroso con sombrero al registro contiguo del Heap }
      if (SearchRecPtr^.Attr and faDirectory) <> 0 then
      begin
        Self.ChangeDataInput(SearchRecPtr^.Name + '\' +
                             TFileDialog(Owner).WildCard);
      end
      else begin
        Self.ChangeDataInput(SearchRecPtr^.Name);
      end;

      DrawView;
    end;
  end;
end;

function TFileInputLine.DataSize: DWord;
begin
  Result := inherited DataSize;
end;

procedure TFileInputLine.SetData(var Rec);
var
  sFile : shortString;
begin
  sFile := shortString(Rec);
  Self.ChangeDataInput(sFile);
end;

{ ******************************************************* }
{ TFileCollection Implementation                          }
{ ******************************************************* }

destructor TFileCollection.Done;
begin
  inherited Done;
end;

function TFileCollection.Compare(Key1, Key2: Pointer): Integer;
var
  P1, P2: PTVSearchRec;
begin
  P1 := PTVSearchRec(Key1);
  P2 := PTVSearchRec(Key2);

  if P1^.Name = P2^.Name then
    Result := 0
  else if P1^.Name = '..' then
    Result := 1
  else if P2^.Name = '..' then
    Result := -1
  else if ((P1^.Attr and faDirectory) <> 0) and ((P2^.Attr and faDirectory) = 0) then
    Result := 1
  else if ((P2^.Attr and faDirectory) <> 0) and ((P1^.Attr and faDirectory) = 0) then
    Result := -1
  else if P1^.Name > P2^.Name then
    Result := 1
  else
    Result := -1;
end;

procedure TFileCollection.FreeItem(Item: Pointer);
begin
  if Item <> nil then
    Memory.DisposeBuffer(Item);
end;

function TFileCollection.GetItem(var S: TStream): Pointer;
var
  Item: PTVSearchRec;
begin
  Memory.NewBuffer(Pointer(Item), SizeOf(TTVSearchRec));
  S.Read(Item^, SizeOf(TTVSearchRec));
  Result := Item;
end;

procedure TFileCollection.PutItem(var S: TStream; Item: Pointer);
begin
  if Item <> nil then
    S.Write(Item^, SizeOf(TTVSearchRec));
end;

{ ******************************************************* }
{ TSortedListBox Implementation                           }
{ ******************************************************* }

constructor TSortedListBox.Init(var Bounds: Objects.TRect; ANumCols: Word; AScrollBar: TScrollBar);
begin
  inherited Init(Bounds, ANumCols, AScrollBar); { Invoca TListBox.Init nativo }
  SearchPos := 0;
  ShowCursor;
  SetCursor(1, 0);
end;

procedure TSortedListBox.HandleEvent(var Event: TEvent);
var
  CurString, NewString: ShortString;
  //K: Pointer;
  Value, OldPos, OldValue: Integer;
  //T: Boolean;

  function Equal(const S1, S2: ShortString; Count: Word): Boolean;
  var
    I: Word;
  begin
    Result := False;
    if (Length(S1) < Count) or (Length(S2) < Count) then Exit;
    for I := 1 to Count do
    begin
      if UpCase(Char(S1[I])) <> UpCase(Char(S2[I])) then
        Exit;
    end;
    Result := True;
  end;

begin
  OldValue := Focused;
  inherited HandleEvent(Event); { Invoca TListBox.HandleEvent }
  if OldValue <> Focused then
    SearchPos := 0;

  if Event.What = evKeyDown then
  begin
    if Event.CharCode <> #0 then
    begin
      Value := Focused;
      if Value < Range then
        CurString := GetText(Value, 255)
      else
        CurString := '';

      OldPos := SearchPos;
      if Event.KeyCode = kbBack then
      begin
        if SearchPos = 0 then Exit;
        Dec(SearchPos);
        if SearchPos = 0 then
          ShiftState := GetShiftState;
        CurString[0] := AnsiChar(SearchPos);
      end
      else if Event.CharCode = '.' then
        SearchPos := Pos(shortString('.'), CurString)
      else
      begin
        Inc(SearchPos);
        if SearchPos = 1 then
          ShiftState := GetShiftState;
        CurString[0] := AnsiChar(SearchPos);
        CurString[SearchPos] := AnsiChar(Event.CharCode);
      end;

      //K := GetKey(CurString);

      { List en Objects.pas es una clase TCollection; la moldeamos de forma segura }
      //T := TSortedCollection(List).Search(K, Value);
      if Value < Range then
      begin
        if Value < Range then
          NewString := GetText(Value, 255)
        else
          NewString := '';

        if Equal(NewString, CurString, SearchPos) then
        begin
          if Value <> OldValue then
          begin
            FocusItem(Value);
            { Ajustamos la coordenada X del cursor basándonos en tu Objects.TPoint }
            SetCursor(Cursor.X + SearchPos, Cursor.Y);
          end
          else
            SetCursor(Cursor.X + (SearchPos - OldPos), Cursor.Y);
        end
        else
          SearchPos := OldPos;
      end
      else
        SearchPos := OldPos;

      if (SearchPos <> OldPos) or (Event.CharCode in ['A'..'Z', 'a'..'z']) then
        ClearEvent(Event);
    end;
  end;
end;

function TSortedListBox.GetKey(var S: ShortString): Pointer;
begin
  Result := @S;
end;

procedure TSortedListBox.NewList(AList: TCollection);
begin
  inherited NewList(AList); { Invoca TListBox.NewList nativo }
  SearchPos := 0;
end;


{ ******************************************************* }
{ TFileList Implementation                                }
{ ******************************************************* }

constructor TFileList.Init(var Bounds: Objects.TRect; AScrollBar: TScrollBar);
begin
  inherited Init(Bounds, 2, AScrollBar); { Invoca TSortedListBox.Init nativo }
end;

destructor TFileList.Done;
begin
  if List <> nil then
  begin
    List.Done;
    List := nil;
  end;
  inherited Done;
end;

function TFileList.DataSize: DWord;
begin
  Result := 0;
end;

procedure TFileList.FocusItem(Item: Integer);
begin
  inherited FocusItem(Item); { Invoca TSortedListBox.FocusItem }
  if List <> nil then
    Message(Owner, evBroadcast, cmFileFocused, List.At(Item));
end;

procedure TFileList.GetData(var Rec);
begin
  { Método vacío heredado }
end;

function TFileList.GetKey(var S: ShortString): Pointer;
const
  SR: TTVSearchRec = (Attr: 0; Time: 0; Size: 0; Name: '');
var
  I: Integer;
begin
  if (ShiftState and $03 <> 0) or ((S <> '') and (S[1] = '.')) then
    SR.Attr := faDirectory
  else
    SR.Attr := 0;

  SR.Name := S;
  for I := 1 to Length(SR.Name) do
    SR.Name[I] := AnsiChar(UpCase(Char(SR.Name[I])));

  Result := @SR;
end;

function TFileList.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  S: ShortString;
  SR: PTVSearchRec;
begin
  Result := '';
  if List = nil then Exit;

  SR := PTVSearchRec(List.At(Item));
  if SR <> nil then
  begin
    S := SR^.shortName;  //S := SR^.Name;
    if (SR^.Attr and faDirectory) <> 0 then
    begin
      S := S + '\';
    end;
    Result := S;
  end;
end;

procedure TFileList.HandleEvent(var Event: TEvent);
begin
  if (Event.What = evMouseDown) and Event.Double then
  begin
    Event.What := evCommand;
    Event.Command := cmOK;
    PutEvent(Event);
    ClearEvent(Event);
  end
  else
    inherited HandleEvent(Event); { Invoca TSortedListBox.HandleEvent nativo }
end;

{ --- REFACTORIZACIÓN COMPATIBLE 32/64 BITS DE READDIRECTORY --- }
procedure TFileList.ReadDirectory(AWildCard: ShortString);
const
  AllFiles: ShortString = '*.*';
  PrevDir: ShortString  = '..';
var
  SysSR         : System.SysUtils.TSearchRec;
  P             : PTVSearchRec;
  NewFileList   : TFileCollection;
  sDir          : ShortString;
  Name          : ShortString;
  Ext           : ShortString;
  BroadcastEvent: TEvent;
  TmpPath       : ShortString;
  SysDir        : string;
  sPath         : String;
begin
  { --- CORRECCIÓN QUIRÚRGICA: Uso de ExpandFileName de SysUtils --- }
  SysDir := System.SysUtils.ExpandFileName(string(AWildCard));
  sDir := ShortString(ExtractFilePath(SysDir));
  Name := ShortString(ExtractFileName(SysDir));
  Ext := ShortString(ExtractFileExt(SysDir));

  NewFileList := TFileCollection.Init(100, 10);

  sPath := string(AWildCard);
  DosError := DRIVERS.SearchFFirst(sPath, tvfaAnyFile and (not tvfaDirectory), SysSR);
  if DosError = 0 then
  begin
    repeat
      Memory.NewBuffer(Pointer(P), SizeOf(TTVSearchRec));
      if P <> nil then
      begin
        P^.Attr := Byte(SysSR.Attr);
        P^.Time := DateTimeToDosDateTime(SysSR.TimeStamp);
        P^.Size := SysSR.Size;
        P^.Name := ShortString(SysSR.Name);
        P^.shortName := getFShort(SysSR);
        if P^.shortName = '' then
          P^.shortName := P^.Name;
        NewFileList.Insert(P);
      end;
      DOSError := DRIVERS.SearchFNext(SysSR);
    until (DOSError <> 0);
    DRIVERS.SearchFClose(SysSR);
  end;

  TmpPath := sDir + AllFiles;
  sPath := string(TmpPath);
  DosError := DRIVERS.SearchFFirst(sPath, tvfaDirectory, SysSR);
  if DosError = 0 then
  begin
    repeat
      if ((SysSR.Attr and tvfaDirectory) <> 0) and (SysSR.Name <> '.') and (SysSR.Name <> '..') then
      begin
        Memory.NewBuffer(Pointer(P), SizeOf(TTVSearchRec));
        if P <> nil then
        begin
          P^.Attr := Byte(SysSR.Attr);
          P^.Time := DateTimeToDosDateTime(SysSR.TimeStamp); //SysSR.Time;
          P^.Size := SysSR.Size;
          P^.Name := ShortString(SysSR.Name);
          P^.shortName := getFShort(SysSR);
          if P^.shortName = '' then
            P^.shortName := P^.Name;
          NewFileList.Insert(P);
        end;
      end;
      DOSError := DRIVERS.SearchFNext(SysSR);
    until (DOSError <> 0);
    DRIVERS.SearchFClose(SysSR);
  end;

  if Length(sDir) > 3 then
  begin
    Memory.NewBuffer(Pointer(P), SizeOf(TTVSearchRec));
    if P <> nil then
    begin
      P^.Name := PrevDir;
      P^.Size := 0;
      P^.Time := $210000;
      P^.Attr := faDirectory;
      P^.shortName := ShortString(ExtractShortPathName(String(P^.Name)));
      if P^.shortName = '' then
        P^.shortName := P^.Name;
      NewFileList.Insert(P);
    end;
  end;

  Self.NewList(NewFileList);

  if (List <> nil) and (List.Count > 0) then
  begin
    BroadcastEvent.What := evBroadcast;
    BroadcastEvent.Command := cmFileFocused;
    BroadcastEvent.InfoPtr := List.At(0);
    Owner.HandleEvent(BroadcastEvent);
  end;
end;

procedure TFileList.SetData(var Rec);
begin
  { Llama dinámicamente al método ReadDirectory utilizando la ruta de la ventana de diálogo }
  if Owner = nil then Exit;

  if TFileDialog(Owner).Directory <> nil then
    ReadDirectory(TFileDialog(Owner).Directory^ + TFileDialog(Owner).WildCard)
  else
    ReadDirectory(TFileDialog(Owner).WildCard)
end;


{ ******************************************************* }
{ TFileInfoPane Implementation                            }
{ ******************************************************* }

constructor TFileInfoPane.Init(var Bounds: Objects.TRect);
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  EventMask := EventMask or evBroadcast;
  FillChar(S, SizeOf(TTVSearchRec), 0);
end;

procedure TFileInfoPane.Draw;
var
  B: TDrawBuffer;
  D: string[9];
  M: string[3];
  PM: Boolean;
  Color: Word;
  DT: TDateTime;
  Year, MonthVal, Day, Hour, Min, Sec, MSec: Word;
  Path: ShortString;
  FmtId: ShortString;
  Params: array[0..7] of NativeInt;
  Str: ShortString;
const
  sDirectoryLine: ShortString = ' %-12s %-9s %3s %2d, %4d %2d:%02d%cm';
  sFileLine: ShortString      = ' %-12s %-9d %3s %2d, %4d %2d:%02d%cm';
  MonthNames: array[1..12] of string[3] =
    ('Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec');
begin
  if Owner = nil then Exit;

  { 1. Renderizado de la ruta superior expandida usando la función corregida }
  if TFileDialog(Owner).Directory <> nil then
  begin
    Path := ShortString(System.SysUtils.ExpandFileName(
      string(TFileDialog(Owner).Directory^ + TFileDialog(Owner).WildCard)));

    Path := TextEllipsis(Path, Size.X, TTextEllipsis.TE_Path);
  end
  else begin
    Exit;
  end;


  Color := GetColor($01);
  MoveChar(B, ' ', Color, Size.X);
  MoveStr(B, Path, Color);
  WriteLine(0, 0, Size.X, 1, B);

  { 2. Renderizado de la línea de información de archivo inferior }
  MoveChar(B, ' ', Color, Size.X);
  Params[0] := NativeInt(@S.shortName); // .Name);

  if (S.Attr and faDirectory) <> 0 then
  begin
    FmtId := sDirectoryLine;
    D := 'Directory';
    Params[1] := NativeInt(@D);
  end
  else
  begin
    FmtId := sFileLine;
    Params[1] := S.Size;
  end;

  { Traducción segura a TDateTime moderna evitando interrupciones DOS antiguas }
  DT := System.SysUtils.FileDateToDateTime(S.Time);
  DecodeDate(DT, Year, MonthVal, Day);
  DecodeTime(DT, Hour, Min, Sec, MSec);

  if (MonthVal >= 1) and (MonthVal <= 12) then
    M := MonthNames[MonthVal]
  else
    M := '???';

  Params[2] := NativeInt(@M);
  Params[3] := Day;
  Params[4] := Year;

  PM := Hour >= 12;
  Hour := Hour mod 12;
  if Hour = 0 then Hour := 12;

  Params[5] := Hour;
  Params[6] := Min;

  if PM then
    Params[7] := Byte('p')
  else
    Params[7] := Byte('a');

  { Formateamos usando la rutina nativa de tu Drivers.pas }
  FormatStr(Str, FmtId, Params);
  MoveStr(B, Str, Color);
  WriteLine(0, 1, Size.X, 1, B);

  { 3. Relleno del resto del fondo visible }
  MoveChar(B, ' ', Color, Size.X);
  if Size.Y > 2 then
    WriteLine(0, 2, Size.X, Size.Y - 2, B);
end;

function TFileInfoPane.GetPalette: PPalette;
const
  P: String[Length(CInfoPane)] = CInfoPane;
begin
  GetPalette := @P;
end;

procedure TFileInfoPane.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if (Event.What = evBroadcast) and (Event.Command = cmFileFocused) then
  begin
    if Event.InfoPtr <> nil then
    begin
      S := PTVSearchRec(Event.InfoPtr)^; { Captura rígida con sombrero del Heap }
      DrawView;
    end;
  end;
end;

{ ******************************************************* }
{ TFileDialog Implementation - Parte 1                    }
{ ******************************************************* }

constructor TFileDialog.Init(AWildCard: TWildStr; const ATitle, InputName: ShortString; AOptions: Word; HistoryId: Byte);
var
  Control: TView;
  R: Objects.TRect;
  Opt: Word;
begin
  R.Assign(15, 1, 64, 20);
  inherited Init(R, ATitle); { Invoca TDialog.Init nativo }
  Options := Options or ofCentered;
  WildCard := AWildCard;

  { 1. Campo de Entrada del nombre del archivo }
  R.Assign(3, 3, 31, 4);
  FileName := TFileInputLine.Init(R, 79);
  FileName.ChangeDataInput(WildCard);
  Insert(FileName);

  R.Assign(2, 2, 3 + CStrLen(InputName), 3);
  Control := TLabel.Init(R, InputName, FileName);
  Insert(Control);

  R.Assign(31, 3, 34, 4);
  Control := THistory.Init(R, FileName, HistoryId);
  Insert(Control);

  { 2. Barra de Scroll y Lista de Archivos (TFileList) }
  R.Assign(3, 14, 34, 15);
  Control := TScrollBar.Init(R);
  Insert(Control);

  R.Assign(3, 6, 34, 14);
  FileList := TFileList.Init(R, TScrollBar(Control));
  Insert(FileList);

  R.Assign(2, 5, 8, 6);
  Control := TLabel.Init(R, '~F~iles', FileList);
  Insert(Control);

  { 3. Inyección dinámica de Botones según las banderas AOptions }
  R.Assign(35, 3, 46, 5);
  Opt := bfDefault;

  if (AOptions and fdOpenButton) <> 0 then
  begin
    Insert(TButton.Init(R, '~O~pen', cmFileOpen, Opt));
    Opt := bfNormal;
    Inc(R.A.Y, 3); Inc(R.B.Y, 3);
  end;

  if (AOptions and fdOkButton) <> 0 then
  begin
    Insert(TButton.Init(R, 'O~K~', cmFileOpen, Opt));
    Opt := bfNormal;
    Inc(R.A.Y, 3); Inc(R.B.Y, 3);
  end;

  if (AOptions and fdReplaceButton) <> 0 then
  begin
    Insert(TButton.Init(R, '~R~eplace', cmFileReplace, Opt));
    Opt := bfNormal;
    Inc(R.A.Y, 3); Inc(R.B.Y, 3);
  end;

  if (AOptions and fdClearButton) <> 0 then
  begin
    Insert(TButton.Init(R, '~C~lear', cmFileClear, Opt));
    //Opt := bfNormal;
    Inc(R.A.Y, 3); Inc(R.B.Y, 3);
  end;

  Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));
  Inc(R.A.Y, 3); Inc(R.B.Y, 3);

  if (AOptions and fdHelpButton) <> 0 then
  begin
    Insert(TButton.Init(R, 'Help', cmHelp, bfNormal));
    Inc(R.A.Y, 3); Inc(R.B.Y, 3);
  end;

  { 4. Panel Informativo Inferior }
  R.Assign(1, 16, 48, 18);
  Control := TFileInfoPane.Init(R);
  Insert(Control);

  SelectNext(False);
  if (AOptions and fdNoLoadDir) = 0 then
    ReadDirectory;

  DlgOptions := AOptions;
  RecFile := nil;
end;

constructor TFileDialog.Load(var S: TStream);
begin
  inherited Load(S); { Invoca TDialog.Load nativo }
  S.Read(WildCard, SizeOf(TWildStr));
  S.Read(DlgOptions, SizeOf(Word));
  GetSubViewPtr(S, FileName);
  GetSubViewPtr(S, FileList);
  if (DlgOptions and fdNoLoadDir) = 0 then
    ReadDirectory;
end;

destructor TFileDialog.Done;
begin
  if Directory <> nil then
  begin
    Objects.DisposeStr(Directory);
    Directory := nil;
  end;
  inherited Done; { Destrucción en cascada polimórfica hacia TDialog.Done }
end;

procedure TFileDialog.Store(var S: TStream);
var
  OwnerSave: PGroup;
begin
  inherited Store(S);
  S.Write(WildCard, SizeOf(TWildStr));
  S.Write(DlgOptions, SizeOf(Word));
  OwnerSave := OwnerGroup;
  OwnerGroup := Self;
  PutSubViewPtr(S, FileName);
  PutSubViewPtr(S, FileList);
  OwnerGroup := OwnerSave;
end;

procedure TFileDialog.GetData(var Rec);
begin
  GetFileName(ShortString(Rec));
  if (FileList.Focused > -1) and (FileList.Focused < FileList.List.Count) then
    RecFile := FileList.List.At(FileList.Focused);
end;

procedure TFileDialog.GetFileName(var S: ShortString);
var
  Path, Name, Ext: ShortString;
  TPath, TName, TExt: ShortString;
  SysStr: string;

  function LTrim(const Str: ShortString): ShortString;
  var
    I: Integer;
  begin
    I := 1;
    while (I < Length(Str)) and (Str[I] = ' ') do Inc(I);
    Result := Copy(Str, I, 255);
  end;

  function RTrim(const Str: ShortString): ShortString;
  var
    I: Integer;
  begin
    I := Length(Str);
    while (I > 0) and (Str[I] = ' ') do Dec(I);
    Result := Copy(Str, 1, I);
  end;

  function RelativePath(var Str: ShortString): Boolean;
  begin
    Str := LTrim(RTrim(Str));

    Result := not (Str <> '') and ((Str[1] = '\') or (Str[2] = ':'));
    if not Result then
      Result := (Pos(shortString('..'), Str) > 0) or
                (Pos(shortString('\'), Str) > 0);
  end;

  function NoWildChars(const InStr: ShortString): ShortString;
  var
    Idx: Integer;
    Tmp: ShortString;
  begin
    Tmp := '';
    for Idx := 1 to Length(InStr) do
    begin
      if not (InStr[Idx] in ['?', '*']) then
        Tmp := Tmp + InStr[Idx];
    end;
    Result := Tmp;
  end;

begin
  if FileName = nil then Exit;
  S := FileName.GetDataInput;

  if RelativePath(S) then
  begin
    if Directory <> nil then
      SysStr := System.SysUtils.ExpandFileName(string(Directory^ + S))
    else
      SysStr := System.SysUtils.ExpandFileName(string(S));
  end
  else begin
    if Directory <> nil then
      SysStr := System.SysUtils.ExpandFileName(string(Directory^ + S))
    else
      SysStr := System.SysUtils.ExpandFileName(string(S));
  end;

  S := ShortString(SysStr);

  Path := ShortString(ExtractFilePath(SysStr));
  Name := ShortString(ExtractFileName(SysStr));
  Ext := ShortString(ExtractFileExt(SysStr));

  if ((Name = '') or (Ext = '')) and not DirectoryExists(string(S)) then
  begin
    SysStr := string(WildCard);
    TPath := ShortString(ExtractFilePath(SysStr));
    TName := ShortString(ExtractFileName(SysStr));
    TExt := ShortString(ExtractFileExt(SysStr));

    if (Name = '') and (Ext = '') then
      S := Path + TName + TExt
    else if Name = '' then
      S := Path + TName + Ext
    else if Ext = '' then
    begin
      if (Pos(shortString('?'), Name) > 0) or (Pos(shortString('*'), Name) > 0) then
        S := Path + Name + TExt
      else
        S := Path + Name + NoWildChars(TExt);
    end;
  end;
end;

procedure TFileDialog.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event); { Invoca TDialog.HandleEvent }
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmFileOpen, cmFileReplace, cmFileClear:
        begin
          EndModal(Event.Command);
          ClearEvent(Event);
        end;
    end;
  end;
end;

procedure TFileDialog.SetData(var Rec);
begin
  inherited SetData(Rec);
  if (ShortString(Rec) <> '') and ((Pos(shortString('?'), ShortString(Rec)) > 0) or
                                   (Pos(shortString('*'), ShortString(Rec)) > 0)) then
  begin
    Valid(cmFileInit);
    FileName.Select;
  end;
end;

function TFileDialog.GetFileRec : TTVSearchRec;
begin
  FillChar(Result, SizeOf(TTVSearchRec), 0);
  if RecFile <> nil then
    Move(RecFile^, Result, SizeOf(TTVSearchRec));
end;

procedure TFileDialog.ReadDirectory;
begin
  FileList.ReadDirectory(WildCard);
  if Directory <> nil then
    objects.DisposeStr(Directory);
  { Obtiene el directorio actual de trabajo de forma segura }
  Directory := objects.NewStr(ShortString(GetCurrentDir + '\'));
end;

function TFileDialog.Valid(Command: Word): Boolean;
var
  FName: ShortString;
  sDir, Name, Ext: ShortString;
  SysStr: string;

  function CheckDirectory(var S: ShortString): Boolean;
  begin
    Result := True;
    if not DirectoryExists(string(S)) then
    begin
      { Calificación estricta hacia tu unit MsgBox }
      MsgBox.MessageBox('Invalid drive or directory.', nil, mfError + mfOkButton);
      FileName.Select;
      Result := False;
    end;
  end;

begin
  if Command = 0 then
  begin
    Result := True;
    Exit;
  end
  else
    Result := False;

  if inherited Valid(Command) then
  begin
    GetFileName(FName);
    if (Command <> cmCancel) and (Command <> cmFileClear) then
    begin
      if (Pos(shortString('?'), FName) > 0) or (Pos(shortString('*'), FName) > 0) then
      begin
        SysStr := string(FName);
        sDir := ShortString(ExtractFilePath(SysStr));
        Name := ShortString(ExtractFileName(SysStr));

        Ext := ''; //ShortString(ExtractFileExt(SysStr));

        //System.SysUtils.ExtractShortPathName()

        if CheckDirectory(sDir) then
        begin
          if Directory <> nil then
            Objects.DisposeStr(Directory);
          Directory := Objects.NewStr(sDir);
          WildCard := Name + Ext;
          if Command <> cmFileInit then
            FileList.Select;
          FileList.ReadDirectory(Directory^ + WildCard);
        end;
      end
      else if DirectoryExists(string(FName)) then
      begin
        if CheckDirectory(FName) then
        begin
          if Directory <> nil then Objects.DisposeStr(Directory);
          Directory := Objects.NewStr(FName + '\');
          if Command <> cmFileInit then
            FileList.Select;
          FileList.ReadDirectory(Directory^ + WildCard);
        end;
      end
      else if (FName <> '') and not ((Pos(shortString('?'), FName) > 0) or
                                     (Pos(shortString('*'), FName) > 0)) then
      begin
        Result := True;
      end
      else
      begin
        MsgBox.MessageBox('Invalid file name.', nil, mfError + mfOkButton);
        Result := False;
      end;
    end
    else
      Result := True;
  end;
end;

{ ******************************************************* }
{ TDirCollection Implementation                           }
{ ******************************************************* }

function TDirCollection.GetItem(var S: TStream): Pointer;
var
  DirItem: PDirEntry;
begin
  Memory.NewBuffer(Pointer(DirItem), SizeOf(TDirEntry));
  //GetMe(DirItem, SizeOf(TDirEntry));
  DirItem^.DisplayText := S.ReadStr;
  DirItem^.Directory := S.ReadStr;
  Result := DirItem;
end;

procedure TDirCollection.FreeItem(Item: Pointer);
var
  DirItem: PDirEntry;
begin
  if Item <> nil then
  begin
    DirItem := PDirEntry(Item);
    DisposeDirEntry(DirItem);
  end;
end;

procedure TDirCollection.PutItem(var S: TStream; Item: Pointer);
var
  DirItem: PDirEntry;
begin
  if Item <> nil then
  begin
    DirItem := PDirEntry(Item);
    S.WriteStr(DirItem^.DisplayText);
    S.WriteStr(DirItem^.Directory);
  end;
end;

{ ******************************************************* }
{ TDirListBox Implementation - Parte 1                    }
{ ******************************************************* }

constructor TDirListBox.Init(var Bounds: Objects.TRect; AScrollBar: TScrollBar);
begin
  inherited Init(Bounds, 1, AScrollBar); { Invoca TListBox.Init nativo }
  Dir := '';
end;

destructor TDirListBox.Done;
begin
  if List <> nil then
    List.Done;
  inherited Done;
end;

function TDirListBox.GetText(Item: Integer; MaxLen: Integer): ShortString;
begin
  if (List <> nil) and (Item < List.Count) then
    Result := PDirEntry(List.At(Item))^.DisplayText^
  else
    Result := '';
end;

procedure TDirListBox.HandleEvent(var Event: TEvent);
begin
  if (Event.What = evMouseDown) and Event.Double then
  begin
    Event.What := evCommand;
    Event.Command := cmChangeDir;
    PutEvent(Event);
    ClearEvent(Event);
  end
  else
    inherited HandleEvent(Event); { Delega a TListBox.HandleEvent nativo }
end;

function TDirListBox.IsSelected(Item: Integer): Boolean;
begin
  Result := (Item = Cur);
end;

procedure TDirListBox.NewDirectory(var ADir: ShortString);
const
  PathDir    : ShortString = #192#196#194; //'ÀÄÂ';
  FirstDir   : ShortString = #192#194#196; //'ÀÂÄ';
  MiddleDir  : ShortString = #32#195#196; //' ÃÄ';
  LastDir    : ShortString = #32#192#196; //' ÀÄ';
  IndentSize : ShortString = '  ';
  DrivesS    : ShortString = 'Drives';
var
  AList           : TDirCollection;
  NewDir, Dirct   : ShortString;
  Drive           : AnsiChar;
  oldDrive        : AnsiChar;
  S, Indent       : ShortString;
  P               : PString;
  isFirst         : Boolean;
  SysSR           : System.SysUtils.TSearchRec;
  I               : Integer;
  DriveBits       : DWORD;
  CurrentDriveChar: AnsiChar;
  NewEntry        : PDirEntry;
  sAux, sAux2     : shortString;
  sPath           : String;

  function DriveValid(DriveChar: AnsiChar): Boolean;
  var
    Shift: Integer;
  begin
    Shift := Byte(UpCase(Char(DriveChar))) - Byte('A');
    Result := (DriveBits and (DWORD(1) shl Shift)) <> 0;
  end;

begin
  Dir := ADir;
  AList := TDirCollection.Init(5, 5);
  NewEntry := NewDirEntry(DrivesS, DrivesS);
  AList.Insert(NewEntry);

  { Capturamos de forma segura la máscara de bits de las unidades instaladas en Windows }
  DriveBits := LogicalDrives;
  CurrentDriveChar := GetCurDrive;

  if Dir = DrivesS then
  begin
    isFirst := True;
    OldDrive := #32;
    for Drive := 'A' to 'Z' do
    begin
      { En entornos x86/x64 modernos validamos la unidad mediante la máscara lógica de bits }
      if DRIVERS.DriveValid(Drive) then
      begin
        if OldDrive <> #32 then
        begin
          if IsFirst then
          begin
            S := FirstDir + OldDrive;
            isFirst := False;
          end
          else begin
            S := MiddleDir + OldDrive;
          end;
          NewEntry := NewDirEntry(S, ShortString(OldDrive + ':\'));
          AList.Insert(NewEntry);
        end;
        if Drive = CurrentDriveChar then
          Cur := AList.Count;
        OldDrive := Drive;
      end;
    end;
    if OldDrive <> #32 then
    begin
      NewEntry := NewDirEntry(LastDir + OldDrive, ShortString(OldDrive + ':\'));
      AList.Insert(NewEntry);
    end;
  end
  else begin
    Indent := IndentSize;
    NewDir := Dir;
    Dirct := Copy(NewDir, 1, 3);
    sAux := PathDir + Dirct;
    NewEntry := NewDirEntry(sAux, Dirct);
    AList.Insert(NewEntry);
    if Length(NewDir) > 3 then
      NewDir := Copy(NewDir, 4, Length(NewDir)-3);

    while NewDir <> '' do
    begin
      I := Pos(shortString('\'), NewDir);
      if (I <> 0) and (NewDir[2] <> ':') then
      begin
        S := Copy(NewDir, 1, I - 1);
        Dirct := Dirct + S;

        sAux := Indent + PathDir + S;
        NewEntry := NewDirEntry(sAux, Dirct);
        AList.Insert(NewEntry);
        NewDir := Copy(NewDir, I + 1, Length(NewDir)-I);
      end
      else if (NewDir[2] <> ':') then
      begin
        Dirct := Dirct + NewDir;

        sAux := Indent + PathDir + NewDir;
        NewEntry := NewDirEntry(sAux, Dirct);
        AList.Insert(NewEntry);
        NewDir := '';
      end
      else begin
        Dirct := NewDir;
        NewDir := '';
        Indent := '';
      end;
      Indent := Indent + IndentSize;
      if (Dirct[Length(Dirct)] <> '\') then
        Dirct := Dirct + '\';
    end;

    Cur := AList.Count - 1;
    isFirst := True;
    NewDir := Dirct + '*.*';

    sPath := string(NewDir);
    DosError := DRIVERS.SearchFFirst(sPath, tvfaDirectory, SysSR);

    { Escaneo protegido y seguro de subdirectorios usando System.SysUtils }
    if DosError = 0 then
    begin
      repeat
        if ((SysSR.Attr and tvfaDirectory) <> 0) and (SysSR.Name <> '.') and (SysSR.Name <> '..') then
        begin
          if isFirst then
          begin
            S := FirstDir;
            isFirst := False;
          end
          else
            S := MiddleDir;

          sAux := ShortString(SysSR.Name);
          sAux2:= sAux;
          sAux := Indent + S + sAux;
          sAux2:= Dirct +  sAux2;
          NewEntry := NewDirEntry(sAux, sAux2);
          AList.Insert(NewEntry);
        end;
        DosError := DRIVERS.SearchFNext(SysSR);
      until (DosError <> 0);
      DRIVERS.SearchFClose(SysSR);
    end;

    if AList.Count > 1 then
    begin
      P := PString(PDirEntry(AList.At(AList.Count - 1))^.DisplayText);
      I := Pos(shortString('À'), P^);
      if I = 0 then
      begin
        I := Pos(shortString('Ã'), P^);
        if I <> 0 then
          P^[I] := ansiChar('À');
      end
      else
      begin
        P^[I + 1] := ansiChar('Ä');
        P^[I + 2] := ansiChar('Ä');
      end;
    end;
  end;

  NewList(AList);
  FocusItem(Cur);
end;

procedure TDirListBox.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  if (AState and sfFocused) <> 0 then
  begin
    if (Owner <> nil) and (TChDirDialog(Owner).ChDirButton <> nil) then
      TChDirDialog(Owner).ChDirButton.MakeDefault(Enable);
  end;
end;

{ ******************************************************* }
{ TChDirDialog Implementation                             }
{ ******************************************************* }

constructor TChDirDialog.Init(AOptions: Word; HistoryId: Word);
var
  R: Objects.TRect;
  Control: TView;
begin
  R.Assign(16, 2, 64, 20);
  inherited Init(R, 'Change Directory'); { Invoca TDialog.Init nativo }
  Options := Options or ofCentered;

  { 1. Campo de texto de entrada de la ruta }
  R.Assign(3, 3, 30, 4);
  DirInput := TInputLine.Init(R, 80);
  Insert(DirInput);

  R.Assign(2, 2, 17, 3);
  Control := TLabel.Init(R, 'Directory ~n~ame', DirInput);
  Insert(Control);

  R.Assign(30, 3, 33, 4);
  Control := THistory.Init(R, DirInput, HistoryId);
  Insert(Control);

  { 2. Panel del árbol de directorios (TDirListBox) }
  R.Assign(32, 6, 33, 16);
  Control := TScrollBar.Init(R);
  Insert(Control);

  R.Assign(3, 6, 32, 16);
  DirList := TDirListBox.Init(R, TScrollBar(Control));
  Insert(DirList);

  R.Assign(2, 5, 17, 6);
  Control := TLabel.Init(R, 'Directory ~t~ree', DirList);
  Insert(Control);

  { 3. Botones de Control Estándar }
  R.Assign(35, 6, 45, 8);
  OkButton := TButton.Init(R, 'O~K~', cmOK, bfDefault);
  Insert(OkButton);

  Inc(R.A.Y, 3); Inc(R.B.Y, 3);
  ChDirButton := TButton.Init(R, '~C~hdir', cmChangeDir, bfNormal);
  Insert(ChDirButton);

  Inc(R.A.Y, 3); Inc(R.B.Y, 3);
  Insert(TButton.Init(R, '~R~evert', cmRevert, bfNormal));

  if (AOptions and cdHelpButton) <> 0 then
  begin
    Inc(R.A.Y, 3); Inc(R.B.Y, 3);
    Insert(TButton.Init(R, 'Help', cmHelp, bfNormal));
  end;

  if (AOptions and cdNoLoadDir) = 0 then
    SetUpDialog;

  SelectNext(False);
  DlgOptions := AOptions;
end;

destructor TChDirDialog.Done;
begin
  inherited Done;
end;

constructor TChDirDialog.Load(var S: TStream);
begin
  inherited Load(S);
  S.Read(DlgOptions, SizeOf(Word));
  GetSubViewPtr(S, DirList);
  GetSubViewPtr(S, DirInput);
  GetSubViewPtr(S, OkButton);
  GetSubViewPtr(S, ChDirButton);
  SetUpDialog;
end;

function TChDirDialog.DataSize: DWord;
begin
  Result := 0;
end;

procedure TChDirDialog.GetData(var Rec);
begin
  { Método vacío heredado }
end;

procedure TChDirDialog.HandleEvent(var Event: TEvent);
var
  CurDir: ShortString;
  P: PDirEntry;
  sDir: String;
  pPtr: Pointer;
  iC : Byte;
  L: smallInt;
begin
  inherited HandleEvent(Event); { Delega nativamente a TDialog.HandleEvent }

  if Event.What = evCommand then
  begin
    case Event.Command of
      cmRevert:
        begin
          ClearEvent(Event);
          sDir := GetCurrentDir;
          CurDir := ShortString(sDir);
        end;

      cmChangeDir:
        begin
          ClearEvent(Event);
          if (DirList <> nil) and (DirList.List <> nil) then
          begin
            pPtr := DirList.List.At(DirList.Focused);
            P := PDirEntry(pPtr);
            if P <> nil then
            begin
              L := Length(P^.Directory^);
              if (P^.Directory^ = shortString('Drives')) or (L > 0)  then
                CurDir := P^.Directory^
              else Exit;
            end
            else Exit;
          end
          else
            Exit;
        end;
    else
      Exit;
    end;

    iC := Length(CurDir);
    if (iC > 3) and (CurDir[iC] = ansichar('\')) then
      CurDir := Copy(CurDir, 1, iC - 1);


    if DirList <> nil then
      DirList.NewDirectory(CurDir);

    if DirInput <> nil then
    begin
      DirInput.ChangeDataInput(CurDir);
      DirInput.DrawView;
    end;

    if DirList <> nil then
      DirList.Select;
  end;
end;

procedure TChDirDialog.SetData(var Rec);
begin
  { Método vacío heredado }
end;

procedure TChDirDialog.SetUpDialog;
var
  CurDir: ShortString;
  sDir: String;
  L : Byte;
begin
  if DirList <> nil then
  begin
    sDir := GetCurrentDir;
    CurDir := ShortString(sDir);
    DirList.NewDirectory(CurDir);

    L := Length(CurDir);
    if (L > 3) and (CurDir[L] = ansichar('\')) then
      CurDir := Copy(CurDir, 1, L - 1);

    if DirInput <> nil then
    begin
      DirInput.ChangeDataInput(CurDir);
      DirInput.DrawView;
    end;
  end;
end;

procedure TChDirDialog.Store(var S: TStream);
begin
  inherited Store(S);
  S.Write(DlgOptions, SizeOf(Word));
  PutSubViewPtr(S, DirList);
  PutSubViewPtr(S, DirInput);
  PutSubViewPtr(S, OkButton);
  PutSubViewPtr(S, ChDirButton);
end;

function TChDirDialog.Valid(Command: Word): Boolean;
var
  P: ShortString;
begin
  Result := True;
  if Command = cmOk then
  begin
    if DirInput = nil then Exit;
    P := ShortString(System.SysUtils.ExpandFileName(string(DirInput.GetDataInput)));

    { --- REEMPLAZO SEGURO DE CONSOLA DE CHDIR DE IORESULT --- }
    if not System.SysUtils.SetCurrentDir(string(P)) then
    begin
      MsgBox.MessageBox('Invalid directory.', nil, mfError + mfOkButton);
      Result := False;
    end;
  end;
end;



//TStream registration records
const
  RFileInputLine: TStreamRec = (
     ObjType: 60;
     VmtLink: 0; //Ofs(TypeOf(TFileInputLine)^);
     Load:    @TFileInputLine.Load;
     Store:   @TFileInputLine.Store
  );

  RFileCollection: TStreamRec = (
     ObjType: 61;
     VmtLink: 0; //Ofs(TypeOf(TFileCollection)^);
     Load:    @TFileCollection.Load;
     Store:   @TFileCollection.Store
  );

  RFileList: TStreamRec = (
     ObjType: 62;
     VmtLink: 0; //Ofs(TypeOf(TFileList)^);
     Load:    @TFileList.Load;
     Store:   @TFileList.Store
  );

  RFileInfoPane: TStreamRec = (
     ObjType: 63;
     VmtLink: 0; //Ofs(TypeOf(TFileInfoPane)^);
     Load:    @TFileInfoPane.Load;
     Store:   @TFileInfoPane.Store
  );

  RFileDialog: TStreamRec = (
     ObjType: 64;
     VmtLink: 0; //Ofs(TypeOf(TFileDialog)^);
     Load:    @TFileDialog.Load;
     Store:   @TFileDialog.Store
  );

  RDirCollection: TStreamRec = (
     ObjType: 65;
     VmtLink: 0; //Ofs(TypeOf(TDirCollection)^);
     Load:    @TDirCollection.Load;
     Store:   @TDirCollection.Store
  );

  RDirListBox: TStreamRec = (
     ObjType: 66;
     VmtLink: 0; //Ofs(TypeOf(TDirListBox)^);
     Load:    @TDirListBox.Load;
     Store:   @TDirListBox.Store
  );

  RChDirDialog: TStreamRec = (
     ObjType: 67;
     VmtLink: 0; //Ofs(TypeOf(TChDirDialog)^);
     Load:    @TChDirDialog.Load;
     Store:   @TChDirDialog.Store
  );

  RSortedListBox: TStreamRec = (
     ObjType: 68;
     VmtLink: 0; //Ofs(TypeOf(TSortedListBox)^);
     Load:    @TSortedListBox.Load;
     Store:   @TSortedListBox.Store
  );


procedure RegisterStdDlg;
begin
  RFileInputLine.VmtLink := NativeInt(TFileInputLine);
  RFileCollection.VmtLink := NativeInt(TFileCollection);
  RFileList.VmtLink := NativeInt(TFileList);
  RFileInfoPane.VmtLink := NativeInt(TFileInfoPane);
  RFileDialog.VmtLink := NativeInt(TFileDialog);
  RDirCollection.VmtLink := NativeInt(TDirCollection);
  RDirListBox.VmtLink := NativeInt(TDirListBox);
  RSortedListBox.VmtLink := NativeInt(TSortedListBox);
  RChDirDialog.VmtLink := NativeInt(TChDirDialog);

  RegisterType(RFileInputLine);
  RegisterType(RFileCollection);
  RegisterType(RFileList);
  RegisterType(RFileInfoPane);
  RegisterType(RFileDialog);
  RegisterType(RDirCollection);
  RegisterType(RDirListBox);
  RegisterType(RSortedListBox);
  RegisterType(RChDirDialog);
end;

initialization
  RegisterStdDlg;

end.


