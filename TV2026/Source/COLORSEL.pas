{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Turbo Vision Unit                               }
{                                                       }
{       Copyright (c) 1992 Borland International        }
{                                                       }
{*******************************************************}

unit COLORSEL;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface


uses Objects, Drivers, Views, Dialogs;

type
  TColorSelector = class;
  TMonoSelector = class;
  TColorDisplay = class;
  TColorGroupList = class;
  TColorItemList = class;
  TColorDialog = class;


  PColorSelector = TColorSelector;
  PMonoSelector = TMonoSelector;
  PColorDisplay = TColorDisplay;
  PColorGroupList = TColorGroupList;
  PColorItemList = TColorItemList;
  PColorDialog = TColorDialog;

  { TColorItem - Estructura packed record para persistencia lineal }
  PColorItem = ^TColorItem;
  TColorItem = packed record
    Name: PString; { Puntero ^ShortString de Objects.pas }
    Index: Byte;
    Next: PColorItem;
  end;

  { TColorGroup - Estructura packed record }
  PColorGroup = ^TColorGroup;
  TColorGroup = packed record
    Name: PString;
    Index: Byte;
    Items: PColorItem;
    Next: PColorGroup;
  end;

  { TColorIndexes - Registro de transferencia de bajo nivel }
  PColorIndex = ^TColorIndex;
  TColorIndex = packed record
    GroupIndex: Byte;
    ColorSize: Byte;
    ColorIndex: array[0..255] of Byte;
  end;

  TColorSel = (csBackground, csForeground);

  { TColorSelector Class }
  TColorSelector = class(TView)
  public
    Color: Byte;
    SelType: TColorSel;
    constructor Init(var Bounds: TRect; ASelType: TColorSel); reintroduce;
    constructor Load(var S: TStream); override;
    procedure Draw; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Store(var S: TStream); override;
  end;

  { TMonoSelector Class }
  TMonoSelector = class(TCluster)
  public
    constructor Init(var Bounds: TRect); reintroduce;
    procedure Draw; override;
    procedure HandleEvent(var Event: TEvent); override;
    function Mark(Item: Integer): Boolean; override;
    procedure NewColor;
    procedure Press(Item: Integer); override;
    procedure MovedTo(Item: Integer); override;
  end;

  { TColorDisplay Class }
  TColorDisplay = class(TView)
  public
    Color: PByte; { Puntero directo al byte de color indexado }
    Text: PString;
    constructor Init(var Bounds: TRect; AText: PString); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Draw; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure SetColor(var AColor: Byte); virtual;
    procedure Store(var S: TStream); override;
  end;

  { TColorGroupList Class }
  TColorGroupList = class(TListViewer)
  public
    Groups: PColorGroup;
    constructor Init(var Bounds: TRect; AScrollBar: TScrollBar; AGroups: PColorGroup); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure FocusItem(Item: Integer); override;
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Store(var S: TStream); override;
    procedure SetGroupIndex(GroupNum, ItemNum: Byte);
    function GetGroup(GroupNum: Byte): PColorGroup;
    function GetGroupIndex(GroupNum: Byte): Byte;
    function GetNumGroups: Byte;
  end;

  { TColorItemList Class }
  TColorItemList = class(TListViewer)
  public
    Items: PColorItem;
    constructor Init(var Bounds: TRect; AScrollBar: TScrollBar; AItems: PColorItem); reintroduce;
    procedure FocusItem(Item: Integer); override;
    function GetText(Item: Integer; MaxLen: Integer): ShortString; override;
    procedure HandleEvent(var Event: TEvent); override;
  end;

  { TColorDialog Class }
  TColorDialog = class(TDialog)
  public
    GroupIndex: Byte;
    Display: TColorDisplay;
    Groups: TColorGroupList;
    ForLabel: TLabel;
    ForSel: TColorSelector;
    BakLabel: TLabel;
    BakSel: TColorSelector;
    MonoLabel: TLabel;
    MonoSel: TMonoSelector;
    Pal: TPalette;
    constructor Init(APalette: TPalette; AGroups: PColorGroup); reintroduce;
    constructor Load(var S: TStream); override;
    function DataSize: DWord; override;
    procedure GetData(var Rec); override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure SetData(var Rec); override;
    procedure Store(var S: TStream); override;
    procedure GetIndexes(var Colors: PColorIndex);
    procedure SetIndexes(var Colors: PColorIndex);
  end;

const
  ColorIndexes: PColorIndex = nil;

procedure StoreIndexes(var S: TStream);
procedure LoadIndexes(var S: TStream);
function ColorItem(const Name: ShortString; Index: Byte; Next: PColorItem): PColorItem;
function ColorGroup(const Name: ShortString; Items: PColorItem; Next: PColorGroup): PColorGroup;
function DesktopColorItems(const Next: PColorItem): PColorItem;
function MenuColorItems(const Next: PColorItem): PColorItem;
function DialogColorItems(Palette: Word; const Next: PColorItem): PColorItem;
function WindowColorItems(Palette: Word; const Next: PColorItem): PColorItem;

implementation

uses Memory, App;

{ ******************************************************* }
{ TColorSelector Implementation                           }
{ ******************************************************* }

constructor TColorSelector.Init(var Bounds: TRect; ASelType: TColorSel);
begin
  inherited Init(Bounds); { Invoca TView.Init nativo }
  Options := Options or (ofSelectable or ofFirstClick or ofFramed);
  EventMask := EventMask or evBroadcast;
  SelType := ASelType;
  Color := 0;
end;


constructor TColorSelector.Load(var S: TStream);
begin
  inherited Load(S);
  S.Read(Color, SizeOf(Byte));
  S.Read(SelType, SizeOf(TColorSel));
end;

procedure TColorSelector.Draw;
var
  B: TDrawBuffer;
  C, I, J: Integer;
begin
  MoveChar(B, ' ', $70, Size.X);
  //for I := 0 to Size.Y - 1 do
  for I := 0 to Size.Y do
  begin
    if I < 4 then
    begin
      for J := 0 to 3 do
      begin
        C := I * 4 + J;
        MoveChar(B[J * 3], #219, C, 3);
        if C = Byte(Color) then
        begin
          WordRec(B[J * 3 + 1]).Lo := 8;
          if C = 0 then
            WordRec(B[J * 3 + 1]).Hi := $70;
        end;
      end;
    end;
    WriteLine(0, I, Size.X, 1, B);
  end;
end;

procedure TColorSelector.HandleEvent(var Event: TEvent);
const
  WidthVal = 4;
var
  MaxCol: Byte;
  Mouse: TPoint;
  OldColor: Byte;

  procedure ColorChanged;
  var
    Msg: Integer;
  begin
    if SelType = csForeground then
      Msg := cmColorForegroundChanged
    else
      Msg := cmColorBackgroundChanged;
    { Moldeado seguro para 32/64 bits en el traspaso de datos por puntero genérico }
    Message(Owner, evBroadcast, Msg, Pointer(NativeUInt(Color)));
    //Message(Owner, evBroadcast, cmColorChanged, Pointer(NativeUInt(Color)));
    Message(Owner, evBroadcast, cmColorChanged, Self);
  end;

begin
  inherited HandleEvent(Event);
  case Event.What of
    evMouseDown:
      begin
        OldColor := Color;
        repeat
          if MouseInView(Event.Where) then
          begin
            MakeLocal(Event.Where, Mouse);
            Color := Mouse.Y * 4 + Mouse.X div 3;
          end
          else
            Color := OldColor;
          ColorChanged;
          DrawView;
        until not MouseEvent(Event, evMouseMove);
      end;

    evKeyDown:
      begin
        if SelType = csBackground then
          MaxCol := 7
        else
          MaxCol := 15;

        case CtrlToArrow(Event.KeyCode) of
          kbLeft:
            if Color > 0 then Dec(Color) else Color := MaxCol;
          kbRight:
            if Color < MaxCol then Inc(Color) else Color := 0;
          kbUp:
            if Color > WidthVal - 1 then
              Dec(Color, WidthVal)
            else if Color = 0 then
              Color := MaxCol
            else
              Inc(Color, MaxCol - WidthVal);
          kbDown:
            if Color < MaxCol - (WidthVal - 1) then
              Inc(Color, WidthVal)
            else if Color = MaxCol then
              Color := 0
            else
              Dec(Color, MaxCol - WidthVal);
        else
          Exit;
        end;
        DrawView;
        ColorChanged;
        ClearEvent(Event);
      end;

    evBroadcast:
      if Event.Command = cmColorSet then
      begin
        if SelType = csBackground then
          Color := Event.InfoByte shr 4
        else
          Color := Event.InfoByte and $0F;
        DrawView;
        Exit;
      end;
  end;
end;

procedure TColorSelector.Store(var S: TStream);
begin
  inherited Store(S);
  S.Write(Color, SizeOf(Byte));
  S.Write(SelType, SizeOf(TColorSel));
end;

{ ******************************************************* }
{ TMonoSelector Implementation                            }
{ ******************************************************* }

const
  MonoColors: array[0..4] of Byte = ($07, $0F, $01, $70, $09);

constructor TMonoSelector.Init(var Bounds: TRect);
begin
  { Invocación estructurada nativa heredada de TCluster }
  inherited Init(Bounds,
    NewSItem('Normal',
      NewSItem('Highlight',
        NewSItem('Underline',
          NewSItem('Inverse', nil)))));
  EventMask := EventMask or evBroadcast;
end;

procedure TMonoSelector.Draw;
const
  ButtonIcon: ShortString = ' ( ) ';
begin
  DrawBox(ButtonIcon, #7);
end;

procedure TMonoSelector.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event); { Delega a TCluster.HandleEvent nativo }
  if (Event.What = evBroadcast) and (Event.Command = cmColorSet) then
  begin
    Value := Event.InfoByte;
    DrawView;
  end;
end;

function TMonoSelector.Mark(Item: Integer): Boolean;
begin
  Result := (MonoColors[Item] = Value);
end;

procedure TMonoSelector.NewColor;
begin
  Message(Owner, evBroadcast, cmColorForegroundChanged, Pointer(NativeUInt(Value and $0F)));
  Message(Owner, evBroadcast, cmColorBackgroundChanged, Pointer(NativeUInt((Value shr 4) and $0F)));
end;

procedure TMonoSelector.Press(Item: Integer);
begin
  Value := MonoColors[Item];
  NewColor;
end;

procedure TMonoSelector.MovedTo(Item: Integer);
begin
  Value := MonoColors[Item];
  NewColor;
end;

{ ******************************************************* }
{ TColorDisplay Implementation                            }
{ ******************************************************* }

constructor TColorDisplay.Init(var Bounds: TRect; AText: PString);
begin
  inherited Init(Bounds);
  EventMask := EventMask or evBroadcast;
  Text := AText;
  Color := nil;
end;

constructor TColorDisplay.Load(var S: TStream);
begin
  inherited Load(S);
  Text := S.ReadStr;
end;

destructor TColorDisplay.Done;
begin
  if Text <> nil then
  begin
    DisposeStr(Text);
    Text := nil;
  end;
  inherited Done;
end;

procedure TColorDisplay.Draw;
var
  B: TDrawBuffer;
  I: Integer;
  C: Byte;
begin
  if Color <> nil then
    C := Color^
  else
    C := 0;

  if C = 0 then
    C := ErrorAttr; { ErrorAttr es constante global de Views.pas }

  if (Text <> nil) and (Length(Text^) > 0) then
  begin
    //for I := 0 to Size.X div Length(Text^) - 1 do
    for I := 0 to Size.X div Length(Text^) do
      MoveStr(B[I * Length(Text^)], Text^, C);
  end;
  WriteLine(0, 0, Size.X, Size.Y, B);
end;

procedure TColorDisplay.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if Color = nil then Exit;

  if Event.What = evBroadcast then
  begin
    case Event.Command of
      cmColorBackgroundChanged:
        begin
          Color^ := (Color^ and $0F) or ((Event.InfoByte shl 4) and $F0);
          DrawView;
        end;
      cmColorForegroundChanged:
        begin
          Color^ := (Color^ and $F0) or (Event.InfoByte and $0F);
          DrawView;
        end;
    end;
  end;
end;

procedure TColorDisplay.SetColor(var AColor: Byte);
begin
  Color := @AColor;
  Message(Owner, evBroadcast, cmColorSet, Pointer(NativeUInt(Color^)));
  DrawView;
end;

procedure TColorDisplay.Store(var S: TStream);
begin
  inherited Store(S);
  S.WriteStr(Text);
end;

{ ******************************************************* }
{ TColorGroupList Implementation                          }
{ ******************************************************* }

constructor TColorGroupList.Init(var Bounds: TRect; AScrollBar: TScrollBar; AGroups: PColorGroup);
var
  I: Integer;
  P: PColorGroup;
begin
  inherited Init(Bounds, 1, nil, AScrollBar); { Invoca TListViewer.Init nativo }
  Groups := AGroups;
  I := 0;
  P := AGroups;
  while P <> nil do
  begin
    P := P^.Next;
    Inc(I);
  end;
  SetRange(I);
end;

constructor TColorGroupList.Load(var S: TStream);

  function ReadItems: PColorItem;
  var
    Itms, Cur, Prev: PColorItem;
    Count, I: Integer;
  begin
    if not objects.isWin16 then
      S.Read(Count, SizeOf(Integer))
    else begin
      Count := 0;
      S.Read(Count, SizeOf(smallInt));
    end;
    if Count = 0 then
    begin
      Result := nil;
      Exit;
    end;

    Itms := nil;
    Prev := nil;
    for I := 1 to Count do
    begin
      Memory.NewBuffer(Pointer(Cur), SizeOf(TColorItem));
      Cur^.Name := S.ReadStr;
      S.Read(Cur^.Index, SizeOf(Byte));
      Cur^.Next := nil;

      if Itms = nil then
        Itms := Cur
      else
        Prev^.Next := Cur;
      Prev := Cur;
    end;
    Result := Itms;
  end;

  function ReadGroups: PColorGroup;
  var
    Grps, Cur, Prev: PColorGroup;
    Count, I: Integer;
  begin
    if not objects.isWin16 then
      S.Read(Count, SizeOf(Integer))
    else begin
      Count := 0;
      S.Read(Count, SizeOf(smallInt));
    end;
    if Count = 0 then
    begin
      Result := nil;
      Exit;
    end;

    Grps := nil;
    Prev := nil;
    for I := 1 to Count do
    begin
      Memory.NewBuffer(Pointer(Cur), SizeOf(TColorGroup));
      Cur^.Name := S.ReadStr;
      Cur^.Items := ReadItems;
      Cur^.Next := nil;

      if Grps = nil then
        Grps := Cur
      else
        Prev^.Next := Cur;
      Prev := Cur;
    end;
    Result := Grps;
  end;
begin
  inherited Load(S);
  Groups := ReadGroups;
end;

destructor TColorGroupList.Done;

  procedure FreeItems(CurItem: PColorItem);
  var
    P: PColorItem;
  begin
    while CurItem <> nil do
    begin
      P := CurItem;
      if CurItem^.Name <> nil then
        DisposeStr(CurItem^.Name);
      CurItem := CurItem^.Next;
      Memory.DisposeBuffer(Pointer(P));
    end;
  end;

  procedure FreeGroups(CurGroup: PColorGroup);
  var
    P: PColorGroup;
  begin
    while CurGroup <> nil do
    begin
      P := CurGroup;
      if CurGroup^.Items <> nil then
        FreeItems(CurGroup^.Items);
      if CurGroup^.Name <> nil then
        DisposeStr(CurGroup^.Name);
      CurGroup := CurGroup^.Next;
      Memory.DisposeBuffer(Pointer(P));
    end;
  end;
begin
  FreeGroups(Groups);
  inherited Done;
end;

procedure TColorGroupList.FocusItem(Item: Integer);
var
  CurGroup: PColorGroup;
  Counter: Integer;
begin
  inherited FocusItem(Item);
  CurGroup := Groups;
  Counter := Item;
  while (Counter > 0) and (CurGroup <> nil) do
  begin
    CurGroup := CurGroup^.Next;
    Dec(Counter);
  end;
  if CurGroup <> nil then
    Message(Owner, evBroadcast, cmNewColorItem, CurGroup);
end;

function TColorGroupList.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  CurGroup: PColorGroup;
  Counter: Integer;
begin
  CurGroup := Groups;
  Counter := Item;
  while (Counter > 0) and (CurGroup <> nil) do
  begin
    CurGroup := CurGroup^.Next;
    Dec(Counter);
  end;
  if (CurGroup <> nil) and (CurGroup^.Name <> nil) then
    Result := CurGroup^.Name^
  else
    Result := '';
end;

procedure TColorGroupList.Store(var S: TStream);

  procedure WriteItems(Items: PColorItem);
  var
    CurItm: PColorItem;
    Count: Integer;
  begin
    Count := 0;
    CurItm := Items;
    while CurItm <> nil do
    begin
      CurItm := CurItm^.Next;
      Inc(Count);
    end;
    if NOT objects.isWin16 then
      S.Write(Count, SizeOf(Integer))
    else begin
      S.Write(TLong(Count).LongLo, SizeOf(smallInt))
    end;
    CurItm := Items;
    while CurItm <> nil do
    begin
      S.WriteStr(CurItm^.Name);
      S.Write(CurItm^.Index, SizeOf(Byte));
      CurItm := CurItm^.Next;
    end;
  end;

  procedure WriteGroups(AGroups: PColorGroup);
  var
    CurGrp: PColorGroup;
    Count: Integer;
  begin
    Count := 0;
    CurGrp := AGroups;
    while CurGrp <> nil do
    begin
      CurGrp := CurGrp^.Next;
      Inc(Count);
    end;
    if NOT objects.isWin16 then
      S.Write(Count, SizeOf(Integer))
    else begin
      S.Write(TLong(Count).LongLo, SizeOf(smallInt))
    end;
    CurGrp := AGroups;
    while CurGrp <> nil do
    begin
      S.WriteStr(CurGrp^.Name);
      WriteItems(CurGrp^.Items);
      CurGrp := CurGrp^.Next;
    end;
  end;
begin
  inherited Store(S);
  WriteGroups(Groups);
end;

procedure TColorGroupList.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evBroadcast then
    if Event.Command = cmSaveColorIndex then
      SetGroupIndex(Focused, Event.InfoByte);
end;

procedure TColorGroupList.SetGroupIndex(GroupNum, ItemNum: Byte);
var
  Group: PColorGroup;
begin
  Group := GetGroup(GroupNum);
  if Group <> nil then
    Group^.Index := ItemNum;
end;

function TColorGroupList.GetGroupIndex(GroupNum: Byte): Byte;
var
  Group: PColorGroup;
begin
  Group := GetGroup(GroupNum);
  if Group <> nil then
    Result := Group^.Index
  else
    Result := 0;
end;

function TColorGroupList.GetGroup(GroupNum: Byte): PColorGroup;
var
  Group: PColorGroup;
  Counter: Byte;
begin
  Group := Groups;
  Counter := GroupNum;
  while (Counter > 0) and (Group <> nil) do
  begin
    Group := Group^.Next;
    Dec(Counter);
  end;
  Result := Group;
end;

function TColorGroupList.GetNumGroups: Byte;
var
  Index: Byte;
  Group: PColorGroup;
begin
  Index := 0;
  Group := Groups;
  while Group <> nil do
  begin
    Inc(Index);
    Group := Group^.Next;
  end;
  Result := Index;
end;

{ ******************************************************* }
{ TColorItemList Implementation                           }
{ ******************************************************* }

constructor TColorItemList.Init(var Bounds: TRect; AScrollBar: TScrollBar; AItems: PColorItem);
var
  I: Integer;
  P: PColorItem;
begin
  inherited Init(Bounds, 1, nil, AScrollBar);
  EventMask := EventMask or evBroadcast;
  Items := AItems;
  I := 0;
  P := AItems;
  while P <> nil do
  begin
    P := P^.Next;
    Inc(I);
  end;
  SetRange(I);
end;

procedure TColorItemList.FocusItem(Item: Integer);
var
  CurItem: PColorItem;
  Counter: Integer;
begin
  inherited FocusItem(Item);
  Message(Owner, evBroadcast, cmSaveColorIndex, Pointer(NativeUInt(Item)));
  CurItem := Items;
  Counter := Item;
  while (Counter > 0) and (CurItem <> nil) do
  begin
    CurItem := CurItem^.Next;
    Dec(Counter);
  end;
  if CurItem <> nil then
    Message(Owner, evBroadcast, cmNewColorIndex, Pointer(NativeUInt(CurItem^.Index)));
end;

function TColorItemList.GetText(Item: Integer; MaxLen: Integer): ShortString;
var
  CurItem: PColorItem;
  Counter: Integer;
begin
  CurItem := Items;
  Counter := Item;
  while (Counter > 0) and (CurItem <> nil) do
  begin
    CurItem := CurItem^.Next;
    Dec(Counter);
  end;
  if (CurItem <> nil) and (CurItem^.Name <> nil) then
    Result := CurItem^.Name^
  else
    Result := '';
end;

procedure TColorItemList.HandleEvent(var Event: TEvent);
var
  CurItem: PColorItem;
  Group: PColorGroup;
  I: Integer;
begin
  inherited HandleEvent(Event);
  if Event.What = evBroadcast then
  begin
    case Event.Command of
      cmNewColorItem:
        begin
          Group := PColorGroup(Event.InfoPtr);
          if Group <> nil then
          begin
            Items := Group^.Items;
            CurItem := Items;
            I := 0;
            while CurItem <> nil do
            begin
              CurItem := CurItem^.Next;
              Inc(I);
            end;
            SetRange(I);
            FocusItem(Group^.Index);
            DrawView;
          end;
        end;
    end;
  end;
end;

{ ******************************************************* }
{ TColorDialog Implementation - Parte 1                   }
{ ******************************************************* }

constructor TColorDialog.Init(APalette: TPalette; AGroups: PColorGroup);
var
  R: TRect;
  PSB: TScrollBar;
  P: TView;
begin
  R.Assign(0, 0, 61, 18);
  inherited Init(R, 'Colors'); { Invoca TDialog.Init nativo }
  Options := Options or ofCentered;
  Pal := APalette;

  { 1. Construcción del panel de Grupos }
  R.Assign(18, 3, 19, 14);
  PSB := TScrollBar.Init(R);
  Insert(PSB);

  R.Assign(3, 3, 18, 14);
  Groups := TColorGroupList.Init(R, PSB, AGroups);
  Insert(Groups);

  R.Assign(2, 2, 8, 3);
  Insert(TLabel.Init(R, '~G~roup', Groups));

  { 2. Construcción del panel de Ítems }
  R.Assign(41, 3, 42, 14);
  PSB := TScrollBar.Init(R);
  Insert(PSB);

  R.Assign(21, 3, 41, 14);
  P := TColorItemList.Init(R, PSB, AGroups^.Items);
  Insert(P);

  R.Assign(20, 2, 25, 3);
  Insert(TLabel.Init(R, '~I~tem', P));

  { 3. Selectores de Color de Primer Plano y Fondo }
  R.Assign(45, 3, 57, 7);
  ForSel := TColorSelector.Init(R, csForeground);
  Insert(ForSel);

  Dec(R.A.Y); R.B.Y := R.A.Y + 1;
  ForLabel := TLabel.Init(R, '~F~oreground', ForSel);
  Insert(ForLabel);

  Inc(R.A.Y, 7); Inc(R.B.Y, 8);
  BakSel := TColorSelector.Init(R, csBackground);
  Insert(BakSel);

  Dec(R.A.Y); R.B.Y := R.A.Y + 1;
  BakLabel := TLabel.Init(R, '~B~ackground', BakSel);
  Insert(BakLabel);

  { 4. Panel de Visualización y Modo Monocromático }
  Dec(R.A.X); Inc(R.B.X); Inc(R.A.Y, 4); Inc(R.B.Y, 5);
  Display := TColorDisplay.Init(R, NewStr('Text '));
  Insert(Display);

  R.Assign(44, 3, 59, 8);
  MonoSel := TMonoSelector.Init(R);
  MonoSel.Hide;
  Insert(MonoSel);

  R.Assign(43, 2, 49, 3);
  MonoLabel := TLabel.Init(R, '~C~olor', MonoSel);
  MonoLabel.Hide;
  Insert(MonoLabel);

  if (AGroups <> nil) and (AGroups^.Items <> nil) then
    Display.SetColor(Byte(Pal[AGroups^.Items^.Index]));

  { 5. Botones de Control de Diálogo Estándar }
  R.Assign(36, 15, 46, 17);
  Insert(TButton.Init(R, 'O~K~', cmOk, bfDefault));

  R.Assign(48, 15, 58, 17);
  Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));

  SelectNext(False);
end;

constructor TColorDialog.Load(var S: TStream);
var
  Len: Byte;
begin
  inherited Load(S);
  GetSubViewPtr(S, Display);
  GetSubViewPtr(S, Groups);
  GetSubViewPtr(S, ForLabel);
  GetSubViewPtr(S, ForSel);
  GetSubViewPtr(S, BakLabel);
  GetSubViewPtr(S, BakSel);
  GetSubViewPtr(S, MonoLabel);
  GetSubViewPtr(S, MonoSel);

  S.Read(Len, SizeOf(Byte));
  S.Read(Pal[1], Len);
  Pal[0] := AnsiChar(Len);
end;

function TColorDialog.DataSize: DWord;
begin
  Result := SizeOf(TPalette);
end;

procedure TColorDialog.GetData(var Rec);
begin
  GetIndexes(ColorIndexes);
  { Transferencia directa de la paleta ShortString al búfer genérico }
  ShortString(Rec) := Pal;
end;

procedure TColorDialog.SetData(var Rec);
begin
  Pal := ShortString(Rec);
  SetIndexes(ColorIndexes);

  Groups.FocusItem(GroupIndex);
  if ShowMarkers then
  begin
    ForLabel.Hide;
    ForSel.Hide;
    BakLabel.Hide;
    BakSel.Hide;
    MonoLabel.Show;
    MonoSel.Show;
  end;
  Groups.Select;
end;

procedure TColorDialog.HandleEvent(var Event: TEvent);
begin
  if Event.What = evBroadcast then
  begin
    if Event.Command = cmNewColorItem then
      GroupIndex := Groups.Focused; { Acceso plano directo a la clase Groups }
  end;

  inherited HandleEvent(Event); { Invoca TDialog.HandleEvent nativo }

  if Event.What = evBroadcast then
  begin
    if Event.Command = cmNewColorIndex then
      Display.SetColor(Byte(Pal[Event.InfoByte])); { Acceso directo a Display }
  end;
end;

procedure TColorDialog.Store(var S: TStream);
begin
  inherited Store(S); { Serialización nativa de la clase base TDialog }
  PutSubViewPtr(S, Display);
  PutSubViewPtr(S, Groups);
  PutSubViewPtr(S, ForLabel);
  PutSubViewPtr(S, ForSel);
  PutSubViewPtr(S, BakLabel);
  PutSubViewPtr(S, BakSel);
  PutSubViewPtr(S, MonoLabel);
  PutSubViewPtr(S, MonoSel);

  { Guardamos la longitud y los caracteres en concordancia con el constructor Load }
  S.Write(Pal, Length(Pal) + 1);
end;

procedure TColorDialog.GetIndexes(var Colors: PColorIndex);
var
  NumGroups, Index: Byte;
begin
  NumGroups := Groups.GetNumGroups; { Acceso plano directo a la clase }
  if Colors = nil then
  begin
    Memory.NewBuffer(Pointer(Colors), 2 + NumGroups);
    FillChar(Colors^, 2 + NumGroups, 0);
    Colors^.ColorSize := NumGroups;
  end;

  Colors^.GroupIndex := GroupIndex;
  for Index := 0 to NumGroups - 1 do
    Colors^.ColorIndex[Index] := Groups.GetGroupIndex(Index);
end;

procedure TColorDialog.SetIndexes(var Colors: PColorIndex);
var
  NumGroups, Index: Byte;
begin
  NumGroups := Groups.GetNumGroups;
  if (Colors <> nil) and (Colors^.ColorSize <> NumGroups) then
  begin
    Memory.DisposeBuffer(Pointer(Colors));
    Colors := nil;
  end;

  if Colors = nil then
  begin
    Memory.NewBuffer(Pointer(Colors), 2 + NumGroups);
    FillChar(Colors^, 2 + NumGroups, 0);
    Colors^.ColorSize := NumGroups;
  end;

  for Index := 0 to NumGroups - 1 do
    Groups.SetGroupIndex(Index, Colors^.ColorIndex[Index]);

  GroupIndex := Colors^.GroupIndex;
end;

//// procedimeintos y funciones globales

procedure LoadIndexes(var S: TStream);
var
  ColorSize: Byte;
begin
  S.Read(ColorSize, SizeOf(ColorSize));
  if ColorSize > 0 then
  begin
    if ColorIndexes <> nil then
      Memory.DisposeBuffer(Pointer(ColorIndexes));

    // It is released when the application is closed using the memory manager
    // in finalization of Memory.pas
    Memory.NewBuffer(Pointer(ColorIndexes), ColorSize);
    S.Read(ColorIndexes^, ColorSize);
  end;
end;

procedure StoreIndexes(var S: TStream);
var
  ColorSize: Byte;
begin
  if ColorIndexes <> nil then
    ColorSize := 2 + ColorIndexes^.ColorSize
  else
    ColorSize := 0;

  S.Write(ColorSize, SizeOf(ColorSize));
  if ColorSize > 0 then
    S.Write(ColorIndexes^, ColorSize);
end;

function ColorItem(const Name: ShortString; Index: Byte; Next: PColorItem): PColorItem;
var
  Item: PColorItem;
begin
  Memory.NewBuffer(Pointer(Item), SizeOf(TColorItem)); //GetMe(Item, SizeOf(TColorItem));
  if Item <> nil then
  begin
    Item^.Name := NewStr(Name);
    Item^.Index := Index;
    Item^.Next := Next;
  end;
  Result := Item;
end;

function ColorGroup(const Name: ShortString; Items: PColorItem; Next: PColorGroup): PColorGroup;
var
  Group: PColorGroup;
begin
  Memory.NewBuffer(Pointer(Group), SizeOf(TColorGroup)); //GetMe(Group, SizeOf(TColorGroup));
  if Group <> nil then
  begin
    Group^.Name := NewStr(Name);
    Group^.Items := Items;
    Group^.Next := Next;
  end;
  Result := Group;
end;

function DesktopColorItems(const Next: PColorItem): PColorItem;
begin
  Result := ColorItem('Color', 1, Next);
end;

function MenuColorItems(const Next: PColorItem): PColorItem;
begin
  Result :=
    ColorItem('Normal', 2,
      ColorItem('Disabled', 3,
        ColorItem('Shortcut', 4,
          ColorItem('Selected', 5,
            ColorItem('Selected disabled', 6,
              ColorItem('Shortcut selected', 7,
                Next))))));
end;

function DialogColorItems(Palette: Word; const Next: PColorItem): PColorItem;
const
  COffset: array[dpBlueDialog..dpGrayDialog] of Byte =
    (64, 96, 32);
  var
    Offset: Byte;
begin
  Offset := COffset[Palette];
  Result :=
    ColorItem('Frame/background',  Offset + 1,
    ColorItem('Frame icons',       Offset + 2,
    ColorItem('Scroll bar page',   Offset + 3,
    ColorItem('Scroll bar icons',  Offset + 4,
    ColorItem('Static text',       Offset + 5,

    ColorItem('Label normal',      Offset + 6,
    ColorItem('Label selected',    Offset + 7,
    ColorItem('Label shortcut',    Offset + 8,

    ColorItem('Button normal',     Offset + 9,
    ColorItem('Button default',    Offset + 10,
    ColorItem('Button selected',   Offset + 11,
    ColorItem('Button disabled',   Offset + 12,
    ColorItem('Button shortcut',   Offset + 13,
    ColorItem('Button shadow',     Offset + 14,

    ColorItem('Cluster normal',    Offset + 15,
    ColorItem('Cluster selected',  Offset + 16,
    ColorItem('Cluster shortcut',  Offset + 17,

    ColorItem('Input normal',      Offset + 18,
    ColorItem('Input selected',    Offset + 19,
    ColorItem('Input arrow',       Offset + 20,

    ColorItem('History button',    Offset + 21,
    ColorItem('History sides',     Offset + 22,
    ColorItem('History bar page',  Offset + 23,
    ColorItem('History bar icons', Offset + 24,

    ColorItem('List normal',       Offset + 25,
    ColorItem('List focused',      Offset + 26,
    ColorItem('List selected',     Offset + 27,
    ColorItem('List divider',      Offset + 28,

    ColorItem('Information pane',  Offset + 29,
    Next)))))))))))))))))))))))))))));
end;

function WindowColorItems(Palette: Word;
  const Next: PColorItem): PColorItem;
const
  COffset: array[wpBlueWindow..wpGrayWindow] of Byte =
    (8, 16, 24);
var
  Offset: Word;
begin
  Offset := COffset[Palette];
  Result :=
    ColorItem('Frame passive',     Offset + 0,
    ColorItem('Frame active',      Offset + 1,
    ColorItem('Frame icons',       Offset + 2,
    ColorItem('Scroll bar page',   Offset + 3,
    ColorItem('Scroll bar icons',  Offset + 4,
    ColorItem('Normal text',       Offset + 5,
    Next))))));
end;


{ Stream registration records }

const
  RColorSelector: TStreamRec = (
     ObjType: 21;
     VmtLink: 0; //Ofs(TypeOf(TColorSelector)^);
     Load:    @TColorSelector.Load;
     Store:   @TColorSelector.Store;
     Next: nil
  );

  RMonoSelector: TStreamRec = (
     ObjType: 22;
     VmtLink: 0; //Ofs(TypeOf(TMonoSelector)^);
     Load:    @TMonoSelector.Load;
     Store:   @TMonoSelector.Store;
     Next: nil
  );

  RColorDisplay: TStreamRec = (
     ObjType: 23;
     VmtLink: 0; //Ofs(TypeOf(TColorDisplay)^);
     Load:    @TColorDisplay.Load;
     Store:   @TColorDisplay.Store;
     Next: nil
  );

  RColorGroupList: TStreamRec = (
     ObjType: 24;
     VmtLink: 0; //Ofs(TypeOf(TColorGroupList)^);
     Load:    @TColorGroupList.Load;
     Store:   @TColorGroupList.Store;
     Next: nil
  );

  RColorItemList: TStreamRec = (
     ObjType: 25;
     VmtLink: 0; //Ofs(TypeOf(TColorItemList)^);
     Load:    @TColorItemList.Load;
     Store:   @TColorItemList.Store;
     Next: nil
  );

  RColorDialog: TStreamRec = (
     ObjType: 26;
     VmtLink: 0; //Ofs(TypeOf(TColorDialog)^);
     Load:    @TColorDialog.Load;
     Store:   @TColorDialog.Store;
     Next: nil
  );

{ ColorSel registration procedure }

procedure RegisterColorSel;
begin
  RColorSelector.VmtLink := NativeInt(TColorSelector);
  RMonoSelector.VmtLink := NativeInt(TMonoSelector);
  RColorDisplay.VmtLink := NativeInt(TColorDisplay);
  RColorGroupList.VmtLink := NativeInt(TColorGroupList);
  RColorItemList.VmtLink := NativeInt(TColorItemList);
  RColorDialog.VmtLink := NativeInt(TColorDialog);

  RegisterType(RColorSelector);
  RegisterType(RMonoSelector);
  RegisterType(RColorDisplay);
  RegisterType(RColorGroupList);
  RegisterType(RColorItemList);
  RegisterType(RColorDialog);
end;

initialization
  RegisterColorSel;

end.
