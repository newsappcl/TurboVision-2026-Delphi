unit OUTLINE;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views;

const
  { Constantes de estado de los nodos }
  ovExpanded = $01;
  ovChildren = $02;
  ovLast     = $04;

  { Paleta base de la barra de scroll y fondo }
  COutlineViewer  : shortString = #6#7#8#8;
  COutlineViewerGray: shortstring = #8#10#4#8;

type
  TOutlineViewer = class;
  TOutline = class;
  TNodeResource= class;

  POutlineViewer = TOutlineViewer;
  POutline = TOutline;
  PNodeResource = TNodeResource;

{ Structures for input and output data used in iteration processes }
  PDataFarDTL = ^TDataFarDTL;
  TDataFarDTL = record  //DTL==Draw Tree Loop
    pSelf  : POutlineViewer;
    EndLine: Integer;
    NrmColor, SelColor, FocColor: Word;
    I : Integer;
    B : TDrawBuffer;
  end;

  PDataFarCNL = ^TDataFarCNL;
  TDataFarCNL = record
    pSelf : TOutlineViewer;
    Count, MaxX: Integer;
  end;

  PDataFarIFChk = ^TDataFarIFChk;
  TDataFarIFChk = record //IFChk = Is Focused Check
    Lvl: Integer;
    Lns: LongInt;
    Flgs: Word;
    TargetFoc: Integer;
    FoundNode: Pointer;
  end;

  PDataFarGN = ^TDataFarGN;
  TDataFarGN = record  //GN = Get Node
    TargetPos: Integer;
    FoundNode: Pointer;
  end;


  { Firma del puntero procedimental esperado por el bucle iterador }
  TOutlineActionFunc = function(Cur, DataTest: Pointer;
                                Level, Position: Integer;
                                Lines: LongInt;
                                Flags: Word): Boolean;


  { TOutlineViewer Class (Abstracta) }
  TOutlineViewer = class(TScroller)
  public
    Foc: Integer;
    constructor Init(var Bounds: TRect; AHScrollBar, AVScrollBar: TScrollBar); reintroduce;
    constructor Load(var S: TStream); override;
    procedure Adjust(Node: Pointer; Expand: Boolean); virtual;
    function CreateGraph(Level: Integer; Lines: LongInt; Flags: Word; LevWidth, EndWidth: Integer; const Chars: ShortString): ShortString;
    procedure Draw; override;
    procedure ExpandAll(Node: Pointer);
    function FirstThat(Test, DataTest: Pointer): Pointer;
    procedure Focused(I: Integer); virtual;
    function ForEach(Action, DataTest: Pointer): Pointer;
    function GetChild(Node: Pointer; I: Integer): Pointer; virtual; abstract;
    function GetGraph(Level: Integer; Lines: LongInt; Flags: Word): ShortString; virtual;
    function GetNumChildren(Node: Pointer): Integer; virtual; abstract;
    function GetNode(I: Integer): Pointer; overload;
    function GetNode(Node: Pointer): Integer; overload;
    function GetPalette: PPalette; override;
    function GetRoot: Pointer; virtual; abstract;
    function GetText(Node: Pointer): ShortString; virtual; abstract;
    procedure HandleEvent(var Event: TEvent); override;
    function HasChildren(Node: Pointer): Boolean; virtual;
    function IsExpanded(Node: Pointer): Boolean; virtual; abstract;
    function IsSelected(I: Integer): Boolean; virtual;
    procedure Selected(I: Integer); virtual;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure Store(var S: TStream); override;
    procedure Update;
    function Iterate(Action, DataTest: Pointer; CheckRslt: Boolean): Pointer; virtual;
  private
    procedure AdjustFocus(NewFocus: Integer);
  end;

  { TNode / PNode - Registros empaquetados para la persistencia estructural }
  PNode = ^TNode;
  TNode = packed record
    Next     : PNode;
    Text     : PString; { Puntero ^ShortString de Objects.pas }
    ChildList: PNode;
    Expanded : Boolean;
    Parent   : PNode;
    Data     : Pointer;   { Data not owned by the node }
  end;

  { TOutline Class (Concreta) }
  TOutline = class(TOutlineViewer)
  public
    Root: PNode;
    constructor Init(var Bounds: TRect; AHScrollBar, AVScrollBar: TScrollBar; ARoot: PNode); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Adjust(Node: Pointer; Expand: Boolean); override;
    function GetRoot: Pointer; override;
    function GetNumChildren(Node: Pointer): Integer; override;
    function GetChild(Node: Pointer; I: Integer): Pointer; override;
    function GetText(Node: Pointer): ShortString; override;
    function IsExpanded(Node: Pointer): Boolean; override;
    function HasChildren(Node: Pointer): Boolean; override;
    procedure Store(var S: TStream); override;
  end;

  TNodeResource = class(TVObject)
    Root : PNode;
    constructor Init(ARoot : PNode); reintroduce;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure Store(var S : TStream); override;
  end;

procedure RegisterOutline;
function NewNode(const AText: ShortString; AChildren,
                 ANext: PNode; const AParent : PNode = nil): PNode;
procedure DisposeNode(Node: PNode);
function LoadNode(var S : TStream; AParent : PNode): PNode;
procedure StoreNode(var S : TStream; Node: PNode);

{ Functions that process iterator calls }
function DrawTreeLoop(Cur, DataTest: Pointer; Level, Position: Integer;
                      Lines: LongInt; Flags: Word): Boolean;



implementation

uses Memory;

{ ******************************************************* }
{ TOutlineViewer Implementation - Bloque 1                }
{ ******************************************************* }

constructor TOutlineViewer.Init(var Bounds: TRect; AHScrollBar, AVScrollBar: TScrollBar);
begin
  inherited Init(Bounds, AHScrollBar, AVScrollBar); { Invoca TScroller.Init }
  GrowMode := gfGrowHiX or gfGrowHiY;
  Foc := 0;
end;

constructor TOutlineViewer.Load(var S: TStream);
begin
  inherited Load(S);
  if NOT objects.isWin16 then
    S.Read(Foc, SizeOf(Integer))
  else begin
    Foc := 0;
    S.Read(Foc, SizeOf(smallInt));
  end;
end;

procedure TOutlineViewer.Adjust(Node: Pointer; Expand: Boolean);
begin
  Abstract; { Virtual puro en el diseño de Borland }
end;

procedure TOutlineViewer.AdjustFocus(NewFocus: Integer);
begin
  if NewFocus < 0 then
    NewFocus := 0
  else if NewFocus >= Limit.Y then
    NewFocus := Limit.Y - 1;

  if Foc <> NewFocus then
    Focused(NewFocus);

  if NewFocus < Delta.Y then
    ScrollTo(Delta.X, NewFocus)
  else if NewFocus - Size.Y >= Delta.Y then
    ScrollTo(Delta.X, NewFocus - Size.Y + 1);
end;

{ --- REESCRITURA DE CREATEGRAPH EN PASCAL PURO DE 32/64 BITS --- }
function TOutlineViewer.CreateGraph(Level: Integer; Lines: LongInt; Flags: Word;
  LevWidth, EndWidth: Integer; const Chars: ShortString): ShortString;
const
  FillerOrBar   = 1;
  YorL          = 3;
  StraightOrTee = 5;
  Retracted     = 7;
var
  Last, Children, Expanded: Boolean;
  ResultStr: ShortString;
  I, J, BitIdx: Integer;
  BitMask: LongInt;
begin
  { Desempaquetado limpio de banderas binarias }
  Last     := (Flags and ovLast) <> 0;
  Children := (Flags and ovChildren) <> 0;
  Expanded := (Flags and ovExpanded) <> 0;

  ResultStr := '';
  BitMask := Lines;

  { 1. Escribimos los caracteres de barra de nivel }
  for I := 1 to Level do
  begin
    BitIdx := 0;
    if (BitMask and 1) <> 0 then
      BitIdx := 1;

    { Concatenamos el carácter FillerOrBar correspondiente (0 o 1) }
    ResultStr := ResultStr + Chars[FillerOrBar + BitIdx];

    { Rellenamos el ancho de nivel menos el carácter inicial }
    for J := 1 to LevWidth - 1 do
      ResultStr := ResultStr + Chars[FillerOrBar];

    BitMask := BitMask shr 1;
  end;

  { 2. Escribimos los caracteres terminales del nodo }
  I := EndWidth - 1;
  if I > 0 then
  begin
    BitIdx := 0;
    if Last then
      BitIdx := 1;
    ResultStr := ResultStr + Chars[YorL + BitIdx];
    Dec(I);

    if I > 0 then
    begin
      Dec(I);
      if I > 0 then
      begin
        for J := 1 to I do
          ResultStr := ResultStr + Chars[StraightOrTee];
      end;

      BitIdx := 0;
      if Children then
        BitIdx := 1;
      ResultStr := ResultStr + Chars[StraightOrTee + BitIdx];
    end;
  end;

  { 3. Carácter terminal de expansión o retracción }
  BitIdx := 0;
  if Expanded then
    BitIdx := 1;
  ResultStr := ResultStr + Chars[Retracted + BitIdx];

  Result := ResultStr;
end;

{ --- REESCRITURA CRÍTICA DEL ITERADOR EN PASCAL PURO DE 32/64 BITS --- }

function TOutlineViewer.Iterate(Action, DataTest: Pointer; CheckRslt: Boolean): Pointer;
var
  Position: Integer;
  ActionFunc: TOutlineActionFunc;

  function TraverseTree(Cur, DataTest: Pointer; Level: Integer; Lines: LongInt; LastChild: Boolean): Pointer;
  var
    J, ChildCount: Integer;
    Ret: Pointer;
    Flags: Word;
    Children: Boolean;
    FuncResult: Boolean;
  begin
    Result := Cur;
    if Cur = nil then Exit;

    Children := HasChildren(Cur);
    Flags := 0;
    if LastChild then
      Inc(Flags, ovLast);
    if Children and IsExpanded(Cur) then
      Inc(Flags, ovChildren);
    if not Children or IsExpanded(Cur) then
      Inc(Flags, ovExpanded);

    Inc(Position);

    { Invocación segura mediante el puntero tipado de función en 32/64 bits }
    FuncResult := ActionFunc(Cur, DataTest, Level, Position, Lines, Flags);

    { Si CheckRslt es False, forzamos la salida simulando el comportamiento de Borland }
    if not CheckRslt then
      FuncResult := False;

    if FuncResult then
      Exit; { Retorna el nodo actual si la condición se cumple }

    if Children and IsExpanded(Cur) then
    begin
      ChildCount := GetNumChildren(Cur);
      if not LastChild then
        Lines := Lines or (LongInt(1) shl Level);

      for J := 0 to ChildCount - 1 do
      begin
        Ret := TraverseTree(GetChild(Cur, J), DataTest, Level + 1, Lines, J = (ChildCount - 1));
        Result := Ret;
        if Ret <> nil then
          Exit;
      end;
    end;
    Result := nil;
  end;

begin
  Position := -1;
  ActionFunc := TOutlineActionFunc(Action); { Cast seguro del puntero genérico de Borland }
  Result := TraverseTree(GetRoot, DataTest, 0, 0, True);
end;

function TOutlineViewer.FirstThat(Test, DataTest: Pointer): Pointer;
begin
  Result := Iterate(Test, DataTest, True);
end;

function TOutlineViewer.ForEach(Action, DataTest: Pointer): Pointer;
begin
  Result := Iterate(Action, DataTest, False);
end;

procedure TOutlineViewer.Focused(I: Integer);
begin
  Foc := I;
end;

{ ******************************************************* }
{ TOutlineViewer Implementation - Bloque 2                }
{ ******************************************************* }

  function DrawTreeLoop(Cur, DataTest: Pointer; Level, Position: Integer; Lines: LongInt; Flags: Word): Boolean;
  var
    Color: Word;
    S, GraphPart: ShortString;
    PDataTest : PDataFarDTL;
  begin
    PDataTest := PDataFarDTL(DataTest);
    Result := False;
    if Position >= PDataTest^.pSelf.Delta.Y then
    begin
      if Position >= PDataTest^.EndLine then
      begin
        Result := True;
        Exit;
      end;

      if (Position = PDataTest^.pSelf.Foc) and ((PDataTest^.pSelf.State and sfFocused) <> 0) then
        Color := PDataTest^.FocColor
      else if PDataTest^.pSelf.IsSelected(Position) then
        Color := PDataTest^.SelColor
      else
        Color := PDataTest^.NrmColor;

      MoveChar(PDataTest^.B, ' ', TWord(Color).WordLo, PDataTest^.pSelf.Size.X);
      GraphPart := PDataTest^.pSelf.GetGraph(Level, Lines, Flags);

      if (Flags and ovExpanded) = 0 then
        S := GraphPart + '~' + PDataTest^.pSelf.GetText(Cur) + '~'
      else
        S := GraphPart + PDataTest^.pSelf.GetText(Cur);

      if PDataTest^.pSelf.Delta.X < Length(S) then
        S := Copy(S, PDataTest^.pSelf.Delta.X + 1, 255)
      else
        S := '';

      MoveCStr(PDataTest^.B, S, Color);
      PDataTest^.pSelf.WriteLine(0, Position - PDataTest^.pSelf.Delta.Y,
                                 PDataTest^.pSelf.Size.X, 1, PDataTest^.B);
      PDataTest^.I := Position;
    end;
  end;


procedure TOutlineViewer.Draw;
var
  RDataTest : TDataFarDTL;
begin
  RDataTest.pSelf := Self;
  RDataTest.EndLine := Delta.Y + Size.Y;
  RDataTest.NrmColor:= GetColor($0401);
  RDataTest.FocColor:= GetColor($0202);
  RDataTest.SelColor:= GetColor($0303);
  RDataTest.I       := Delta.Y - 1;


  { Ejecutamos el recorrido pasando la dirección de nuestra rutina adaptada }
  Iterate(@DrawTreeLoop, @RDataTest, True);

  { Limpieza visual de las líneas inferiores vacías en la consola }
  MoveChar(RDataTest.B, ' ', TWORD(RDataTest.NrmColor).WordLo, Size.X);
  if (RDataTest.I + 1 - Delta.Y) < Size.Y then
  begin
    WriteLine(0,      RDataTest.I + 1 - Delta.Y,
              Size.X, Size.Y - (RDataTest.I + 1 - Delta.Y),
              RDataTest.B);
  end;
end;

procedure TOutlineViewer.ExpandAll(Node: Pointer);
var
  I, N: Integer;
begin
  if HasChildren(Node) then
  begin
    Adjust(Node, True);
    N := GetNumChildren(Node) - 1;
    for I := 0 to N do
      ExpandAll(GetChild(Node, I));
  end;
end;

function TOutlineViewer.GetGraph(Level: Integer; Lines: LongInt; Flags: Word): ShortString;
const
  LevelWidth = 3;
  EndWidth   = LevelWidth;
  GraphChars: ShortString = ' '#179#195#192#196#196'+'#196;
begin
  Result := Copy(CreateGraph(Level, Lines, Flags, LevelWidth, EndWidth, GraphChars), EndWidth, 255);
end;

  function IsNodeCheck(Node, DataTest: Pointer; Level, Position: Integer; Lines: LongInt; Flags: Word): Boolean;
  var
    PData : PDataFarGN;
  begin
    PData := PDataFarGN(DataTest);
    if PData^.FoundNode = nil then
    begin
      Result := (PData^.TargetPos = Position);
      if Result then
        PData^.FoundNode := Node;
    end
    else begin
      Result := (PData^.FoundNode = Node);
      if Result then
        PData^.TargetPos := Position;
    end;
  end;

function TOutlineViewer.GetNode(I: Integer): Pointer;
var
  RDataFarGN : TDataFarGN;
begin
  RDataFarGN.TargetPos := I;
  RDataFarGN.FoundNode := nil;

  Iterate(@IsNodeCheck, @RDataFarGN, True);
  Result := RDataFarGN.FoundNode;
end;

function TOutlineViewer.GetNode(Node: Pointer): Integer;
var
  RDataFarGN : TDataFarGN;
begin
  Result := -1;
  if Node = nil then Exit;
  RDataFarGN.TargetPos := -1;
  RDataFarGN.FoundNode := Node;

  Iterate(@IsNodeCheck, @RDataFarGN, True);
  Result := RDataFarGN.TargetPos;
end;


function TOutlineViewer.GetPalette: PPalette;
const
  P1 : Pointer = @COutlineViewer;
  P2 : POinter = @COutlineViewerGray;
begin
  Result := P2;
end;

function TOutlineViewer.IsSelected(I: Integer): Boolean;
begin
  Result := (Foc = I);
end;

procedure TOutlineViewer.Selected(I: Integer);
begin
  if Self.Owner <> nil then
    message(Owner, evBroadCast, cmOutLineNodeSelected, Self);
end;

procedure TOutlineViewer.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  if (AState and sfFocused) <> 0 then
    DrawView;
end;

procedure TOutlineViewer.Store(var S: TStream);
begin
  inherited Store(S);
  if NOT objects.isWin16 then
    S.Write(Foc, SizeOf(Integer))
  else
    S.Write(Foc, SizeOf(smallInt));
end;

  function CountNodeLoop(P, DataTest: Pointer; Level, Position: Integer; Lines: LongInt; Flags: Word): Boolean;
  var
    Len: Integer;
    PDFCNL : PDataFarCNL;
  begin
    PDFCNL := PDataFarCNL(DataTest);
    Inc(PDFCNL^.Count);
    Len := Length(PDFCNL^.pSelf.GetText(P)) +
           Length(PDFCNL^.pSelf.GetGraph(Level, Lines, Flags));
    if PDFCNL^.MaxX < Len then
      PDFCNL^.MaxX := Len;
    Result := False;
  end;

procedure TOutlineViewer.Update;
var
  RDataFarCNL: TDataFarCNL;
begin
  RDataFarCNL.pSelf := Self;
  RDataFarCNL.Count := 0;
  RDataFarCNL.MaxX  := 0;
  Iterate(@CountNodeLoop, @RDataFarCNL, True);
  SetLimit(RDataFarCNL.MaxX, RDataFarCNL.Count);
  AdjustFocus(Foc);
end;


    function IsFocusedCheck(Node, DataTest: Pointer; Level, Position: Integer; Lines: LongInt; Flags: Word): Boolean;
    var
      pData : PDataFarIFChk;
    begin
      pData := PDataFarIFChk(DataTest);
      Result := (Position = pData^.TargetFoc);
      if Result then
      begin
        pData^.FoundNode := Node;
        pData^.Lvl := Level;
        pData^.Lns := Lines;
        pData^.Flgs := Flags;
      end;
    end;


procedure TOutlineViewer.HandleEvent(var Event: TEvent);
const
  MouseAutoToSkip = 3;
var
  Mouse: TPoint;
  Cur: Pointer;
  NewFocus: Integer;
  Count: Integer;
  GraphPart: ShortString;
  Dragged: Byte;
  IsDouble : Boolean;
  LastFocus: Integer;

  function GetFocusedGraphic(var Graph: ShortString): Pointer;
  var
    RDataFarIFChk : TDataFarIFChk;
  begin
    RDataFarIFChk.TargetFoc := Self.Foc;
    RDataFarIFChk.FoundNode := nil;

    Iterate(@IsFocusedCheck, @RDataFarIFChk, True);
    if RDataFarIFChk.FoundNode <> nil then
      Graph := GetGraph(RDataFarIFChk.Lvl, RDataFarIFChk.Lns, RDataFarIFChk.Flgs);
    Result := RDataFarIFChk.FoundNode;
  end;

begin
  inherited HandleEvent(Event);
  case Event.What of
    evMouseDown:
      begin
        IsDouble := (Event.Double) and (Event.Buttons = mbLeftButton);
        Count := 0;
        Dragged := 0;
        NewFocus := Foc;
        LastFocus:= Foc;
        repeat
          if Dragged < 2 then Inc(Dragged);
          MakeLocal(Event.Where, Mouse);
          if MouseInView(Event.Where) then
            NewFocus := Delta.Y + Mouse.Y
          else
          begin
            if Event.What = evMouseAuto then Inc(Count);
            if Count = MouseAutoToSkip then
            begin
              Count := 0;
              if Mouse.Y < 0 then Dec(NewFocus);
              if Mouse.Y >= Size.Y then Inc(NewFocus);
            end;
          end;
          if Foc <> NewFocus then
          begin
            AdjustFocus(NewFocus);
            DrawView;
          end;
        until not MouseEvent(Event, evMouseMove or evMouseAuto);

        if (Self.Owner <> nil) and (LastFocus <> Foc) then
          message(Owner, evBroadCast, cmOutLineNodeChange, Self);


        if IsDouble then //if Event.Double then
          Selected(Foc)
        else
        begin
          if Dragged < 2 then
          begin
            Cur := GetFocusedGraphic(GraphPart);
            if (Cur <> nil) and (Mouse.X < Length(GraphPart)) then
            begin
              Adjust(Cur, not IsExpanded(Cur));
              Update;
              DrawView;
            end;
          end;
        end;
      end;

    evKeyboard:
      begin
        NewFocus := Foc;
        LastFocus:= Foc;
        //case CtrlToArrow(Event.KeyCode) of
        case Event.KeyCode of
          kbUp, kbLeft: Dec(NewFocus);
          kbDown, kbRight: Inc(NewFocus);
          kbPgDn: Inc(NewFocus, Size.Y - 1);
          kbPgUp: Dec(NewFocus, Size.Y - 1);
          kbHome: NewFocus := Delta.Y;
          kbEnd: NewFocus := Delta.Y + Size.Y - 1;
          kbCtrlPgUp: NewFocus := 0;
          kbCtrlPgDn: NewFocus := Limit.Y - 1;
          kbCtrlEnter, kbEnter: Selected(NewFocus);
        else
          case Event.CharCode of
            '-', '+': Adjust(GetNode(NewFocus), Event.CharCode = '+');
            '*': ExpandAll(GetNode(NewFocus));
          else
            Exit;
          end;
          Update;
        end;
        ClearEvent(Event);
        AdjustFocus(NewFocus);
        if (Self.Owner <> nil) and (LastFocus <> Foc) then
          message(Owner, evBroadCast, cmOutLineNodeChange, Self);

        DrawView;
      end;
    evBroadcast:
      begin
        case Event.Command of
          vmUpdate:
            begin
              if IsDesktopVisible then
              begin
                Self.Update;
                if Self.Owner <> nil then
                  Message(Self.Owner, evBroadcast, vmShadowRepaint, nil);
              end;
            end;
        end;
      end;
  end;
end;

function TOutlineViewer.HasChildren(Node: Pointer): Boolean;
begin
  Result := False; { Virtual base predeterminada }
end;

{ ******************************************************* }
{ TOutline Implementation                                 }
{ ******************************************************* }

constructor TOutline.Init(var Bounds: TRect; AHScrollBar, AVScrollBar: TScrollBar; ARoot: PNode);
begin
  inherited Init(Bounds, AHScrollBar, AVScrollBar); { Invoca TOutlineViewer.Init }
  Root := ARoot;
  Update; { Invoca al método heredado que recalcula dimensiones }
end;

constructor TOutline.Load(var S: TStream);
begin
  inherited Load(S); { Invoca TOutlineViewer.Load }
  Root := LoadNode(S, nil);
end;

destructor TOutline.Done;
begin
  if Root <> nil then
  begin
    DisposeNode(Root);
    Root := nil;
  end;
  inherited Done; { Destrucción segura en cascada hacia la clase padre }
end;

procedure TOutline.Adjust(Node: Pointer; Expand: Boolean);
var
  ExpandChg : Boolean;
begin
  if Node <> nil then
  begin
    ExpandChg := PNode(Node)^.Expanded <> Expand;
    PNode(Node)^.Expanded := Expand;
    if (Owner <> nil) and (ExpandChg) then
      message(Owner, evBroadCast, cmOutLineNodeExpanded, Self);
  end;
end;

function TOutline.GetRoot: Pointer;
begin
  Result := Root;
end;

function TOutline.GetNumChildren(Node: Pointer): Integer;
var
  I: Integer;
  P: PNode;
begin
  I := 0;
  if Node <> nil then
  begin
    P := PNode(Node)^.ChildList;
    while P <> nil do
    begin
      P := P^.Next;
      Inc(I);
    end;
  end;
  Result := I;
end;

function TOutline.GetChild(Node: Pointer; I: Integer): Pointer;
var
  P: PNode;
  Counter: Integer;
begin
  Counter := I;
  Result := nil;
  if Node <> nil then
  begin
    P := PNode(Node)^.ChildList;
    while (Counter <> 0) and (P <> nil) do
    begin
      P := P^.Next;
      Dec(Counter);
    end;
    Result := P;
  end;
end;

function TOutline.GetText(Node: Pointer): ShortString;
begin
  if (Node <> nil) and (PNode(Node)^.Text <> nil) then
    Result := PNode(Node)^.Text^
  else
    Result := '';
end;

function TOutline.IsExpanded(Node: Pointer): Boolean;
begin
  if Node <> nil then
    Result := PNode(Node)^.Expanded
  else
    Result := False;
end;

function TOutline.HasChildren(Node: Pointer): Boolean;
begin
  Result := (Node <> nil) and (PNode(Node)^.ChildList <> nil);
end;

procedure TOutline.Store(var S: TStream);
begin
  inherited Store(S); { Invoca TOutlineViewer.Store }
  StoreNode(S, Root);
end;

{ TNodeResource }
constructor TNodeResource.Init(ARoot : PNode);
begin
  inherited Init;
  Root := ARoot;
end;

constructor TNodeResource.Load(var S : TStream);
begin
  Root := LoadNode(S, nil);
end;

destructor TNodeResource.Done;
begin
  inherited Done;
end;

procedure TNodeResource.Store(var S : TStream);
begin
  StoreNode(S, Root);
end;


{ ******************************************************* }
{ Global Support Routines for TNode Management            }
{ ******************************************************* }

function NewNode(const AText: ShortString; AChildren,
                 ANext: PNode; const AParent : PNode = nil): PNode;
var
  P: PNode;
begin
  Memory.NewBuffer(Pointer(P), SizeOf(TNode));
  if P <> nil then
  begin
    P^.Text := NewStr(AText);
    P^.Next := ANext;
    P^.ChildList := AChildren;
    P^.Expanded := True;
    P^.Parent := AParent;
    P^.Data := nil;
  end;
  Result := P;
end;

procedure DisposeNode(Node: PNode);
begin
  if Node <> nil then
  begin
    if Node^.ChildList <> nil then
      DisposeNode(Node^.ChildList);
    if Node^.Next <> nil then
      DisposeNode(Node^.Next);

    if Node^.Text <> nil then
      DisposeStr(Node^.Text);

    Memory.DisposeBuffer(Pointer(Node));
  end;
end;

function LoadNode(var S : TStream; AParent : PNode): PNode;
var
  IsNode: Boolean;
  Node: PNode;
begin
  S.Read(IsNode, SizeOf(Boolean));
  if IsNode then
  begin
    Memory.NewBuffer(Pointer(Node), SizeOf(TNode));
    S.Read(Node^.Expanded, SizeOf(Boolean));
    Node^.Text := S.ReadStr; { PString estructural ^ShortString }
    Node^.Parent := AParent;

    Node^.ChildList := LoadNode(S, Node);
    Node^.Next := LoadNode(S, AParent);
    Result := Node;
  end
  else
    Result := nil;
end;

procedure StoreNode(var S : TStream; Node: PNode);
var
  IsNode: Boolean;
begin
  IsNode := Node <> nil;
  S.Write(IsNode, SizeOf(Boolean));
  if IsNode then
  begin
    S.Write(Node^.Expanded, SizeOf(Boolean));
    S.WriteStr(Node^.Text);
    StoreNode(S, Node^.ChildList);
    StoreNode(S, Node^.Next);
  end;
end;


{ ******************************************************* }
{ Outline stream registration records                     }
{ ******************************************************* }

const
  RNodeResource: TStreamRec = (
     ObjType: 90;
     VmtLink: 0; //Ofs(TypeOf(TOutline)^);
     Load:    @TNodeResource.Load;
     Store:   @TNodeResource.Store;
     Next: nil
  );

  ROutline: TStreamRec = (
     ObjType: 91;
     VmtLink: 0; //Ofs(TypeOf(TOutline)^);
     Load:    @TOutline.Load;
     Store:   @TOutline.Store;
     Next: nil
  );


procedure RegisterOutline;
begin
  RNodeResource.VmtLink := NativeInt(TNodeResource);
  ROutline.VmtLink      := NativeInt(TOutline);
  RegisterType(RNodeResource);
  RegisterType(ROutline);
end;


initialization
  RegisterOutline;

end.





