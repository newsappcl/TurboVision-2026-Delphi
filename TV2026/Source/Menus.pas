{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Standard Objects Unit                           }
{       Resurrected for Delphi 32/64 bits               }
{                                                       }
{*******************************************************}

unit Menus;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views;

const
  //Paletas de colores empaquetadas de la interfaz de menús
  CMenuView   : shortString = #2#3#4#5#6#7; //#7#7#7#10;
  CStatusLine : shortString = #2#3#4#5#6#7;

type
  { Forward declarations para resolver dependencias cruzadas }
  TMenuView = class;
  TMenuBar = class;
  TMenuBox = class;
  TMenuPopup = class;
  TStatusLine = class;

  { Redefiniciones de punteros planos históricos para compatibilidad }
  PMenuView   = TMenuView;
  PMenuBar    = TMenuBar;
  PMenuBox    = TMenuBox;
  PMenuPopup  = TMenuPopup;
  PStatusLine = TStatusLine;

  { Tipos y registros de la estructura binaria de Menús }
  TMenuStr  = string[31];

  PMenu     = ^TMenu;
  PMenuItem = ^TMenuItem;
  TMenuItem = packed record
    Next: PMenuItem;
    Name: PString;         { Objects.PString (ShortString plano) }
    Command: Word;
    Disabled: Boolean;
    KeyCode: Word;
    HelpCtx: Word;
    case Integer of
      0: (Param: PString);   { Si es un comando normal (ej: "Alt-X") }
      1: (SubMenu: PMenu);   { Si abre un sub-menú en cascada }
  end;

  TMenu = packed record
    Items: PMenuItem;
    Default: PMenuItem;
  end;

  { Estructuras de la Barra de Estado (Status Line) }
  PStatusItem = ^TStatusItem;
  TStatusItem = packed record
    Next: PStatusItem;
    Text: PString;
    KeyCode: Word;
    Command: Word;
  end;

  PStatusDef = ^TStatusDef;
  TStatusDef = packed record
    Next: PStatusDef;
    Min, Max: Word;
    Items: PStatusItem;
  end;

  { ==================================================================== }
  { JERARQUÍA DE CLASES DE MENÚS (COMPOSITE VISUAL DE REPOSITORIO)       }
  { ==================================================================== }

  { Clase abstracta intermedia que gobierna la lógica de los menús }
  TMenuView = class(TView)
  public
    ParentMenu: PMenuView;
    Menu: PMenu;
    Current: PMenuItem;
    LastSelect : PMenuItem;
    constructor Init(var Bounds: TRect); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override; { Reemplaza a Done virtual de TP7 }
    function Execute: Word; override;
    function FindItem(Ch: AnsiChar): PMenuItem;
    procedure GetItemRect(Item: PMenuItem; var R: TRect); virtual;
    function GetHelpCtx: Word; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    function HotKey(KeyCode: Word): PMenuItem;
    function NewSubView(var Bounds: TRect; AMenu: PMenu; AParentMenu: PMenuView): PMenuView; virtual;
    procedure Store(var S: TStream); override;
  end;

  { Barra de Menús Superior }
  TMenuBar = class(TMenuView)
  public
    constructor Init(var Bounds: TRect; AMenu: PMenu); reintroduce;
    destructor Done; override; { Reemplaza a Done virtual de TP7 }
    procedure HandleEvent(var Event: TEvent); override;
    procedure Draw; override;
    procedure GetItemRect(Item: PMenuItem; var R: TRect); override;
    function CanReSizeView : Boolean; override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
  private
    procedure DrawSelect(Selected: PMenuItem);
  end;

  { Caja contenedora genérica para sub-menús desplegables }
  TMenuBox = class(TMenuView)
  public
    constructor Init(var Bounds: TRect; AMenu: PMenu; AParentMenu: PMenuView); reintroduce;
    procedure Draw; override;
    procedure GetItemRect(Item: PMenuItem; var R: TRect); override;
  end;

  { Menú Popup / Emergente }
  TMenuPopup = class(TMenuBox)
  public
    constructor Init(var Bounds: TRect; AMenu: PMenu); reintroduce;
    procedure HandleEvent(var Event: TEvent); override;
  end;

  { Barra de Estado Inferior }
  TStatusLine = class(TView)
  public
    Items: PStatusItem;
    Defs: PStatusDef;

    constructor Init(var Bounds: TRect; ADefs: PStatusDef); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Draw; override;
    function GetPalette: PPalette; override;
    procedure HandleEvent(var Event: TEvent); override;
    function Hint(AHelpCtx: Word): shortString; virtual;
    procedure Store(var S: TStream); override;
    procedure Update; overload; virtual;
    procedure Update(withMenuBar : PMenuView); overload; virtual;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    function CanReSizeView : Boolean; override;
    procedure SetDefs(ADefs: PStatusDef); virtual;
  private
    LastSelect : PStatusItem;
    procedure DrawSelect(Selected: PStatusItem);
    procedure FindItems;
  end;

{ ==================================================================== }
{ FIRMAS DE FUNCIONES GLOBALES DE CONSTRUCCIÓN DINÁMICA DE MENÚS       }
{ ==================================================================== }

function NewItem(Name, Param: TMenuStr; KeyCode: Word; Command: Word;
                 AHelpCtx: Word; Next: PMenuItem): PMenuItem;
function NewLine(Next: PMenuItem): PMenuItem;
function NewSubMenu(Name: TMenuStr; AHelpCtx: Word; SubMenu: PMenu;
                    Next: PMenuItem): PMenuItem;

function NewMenu(Items: PMenuItem): PMenu;
procedure DisposeMenu(Menu: PMenu);

function NewStatusDef(AMin, AMax: Word; AItems: PStatusItem; ANext: PStatusDef): PStatusDef;
function NewStatusKey(const AText: shortString; AKeyCode: Word; ACommand: Word; ANext: PStatusItem): PStatusItem;
procedure DisposeStatusDef(ADefs : PStatusDef);

implementation

uses Memory;

{ ******** RUTINAS GLOBALES DE CONSTRUCCIÓN DINÁMICA DE MENÚS (HEAP) ******** }

function NewItem(Name, Param: TMenuStr; KeyCode: Word; Command: Word; AHelpCtx: Word; Next: PMenuItem): PMenuItem;
var
  P: PMenuItem;
begin
  if (Name <> '') and (Command <> 0) then
  begin
    { Asignación directa y controlada en el Heap para 32/64 bits }
    Memory.NewBuffer(Pointer(P), SizeOf(TMenuItem));
    if P <> nil then
    begin
      FillChar(P^, SizeOf(TMenuItem), 0);
      P.Next := Next;
      P.Name := NewStr(ShortString(Name)); { Objects.NewStr adaptado a ShortString }
      P.Command := Command;
      P.Disabled := False; { El estado inicial se evaluará en ejecución mediante CommandEnabled }
      P.KeyCode := KeyCode;
      P.HelpCtx := AHelpCtx;
      P.Param := NewStr(ShortString(Param));
    end;
    Result := P;
  end
  else
    Result := Next;
end;

function NewLine(Next: PMenuItem): PMenuItem;
var
  P: PMenuItem;
begin
  Memory.NewBuffer(Pointer(P), SizeOf(TMenuItem));
  if P <> nil then
  begin
    FillChar(P^, SizeOf(TMenuItem), 0);
    P.Next := Next;
    P.Name := nil; { En Turbo Vision, un ítem con Name = nil actúa como una línea separadora visual }
    P.HelpCtx := hcNoContext;
  end;
  Result := P;
end;

function NewSubMenu(Name: TMenuStr; AHelpCtx: Word; SubMenu: PMenu; Next: PMenuItem): PMenuItem;
var
  P: PMenuItem;
begin
  if (Name <> '') and (SubMenu <> nil) then
  begin
    Memory.NewBuffer(Pointer(P), SizeOf(TMenuItem));
    if P <> nil then
    begin
      P.Next := Next;
      P.Name := NewStr(ShortString(Name));
      P.Command := 0; { En la arquitectura original, un ítem que abre un sub-menú tiene Command = 0 }
      P.Disabled := False;
      P.HelpCtx := AHelpCtx;
      P.SubMenu := SubMenu; { Se superpone exactamente sobre el espacio binario de 'Param' }
    end;
    Result := P;
  end
  else
    Result := Next;
end;

function NewMenu(Items: PMenuItem): PMenu;
var
  P: PMenu;
begin
  Memory.NewBuffer(Pointer(P), SizeOf(TMenu));
  if P <> nil then
  begin
    P.Items := Items;
    P.Default := Items;
  end;
  Result := P;
end;

procedure DisposeMenu(Menu: PMenu);
var
  P, Q: PMenuItem;
begin
  if Menu <> nil then
  begin
    P := Menu^.Items;
    while P <> nil do
    begin
      if P^.Name <> nil then
      begin
        DisposeStr(P^.Name); { Libera la memoria del ShortString del texto }
        if P^.Command <> 0 then
          DisposeStr(P^.Param) { Libera el texto del atajo derecho }
        else begin
          DisposeMenu(P^.SubMenu); { Llamada recursiva si contenía otro sub-menú anidado }
          P^.SubMenu := nil;
        end;
      end;
      Q := P;
      P := P^.Next;
      Memory.DisposeBuffer(Pointer(Q)); { Liberación de bajo nivel de la estructura del ítem }
    end;
    Memory.DisposeBuffer(Pointer(Menu));
  end;
end;

{ ******** RUTINAS GLOBALES DE LA BARRA DE ESTADO (STATUS LINE) ******** }

function NewStatusDef(AMin, AMax: Word; AItems: PStatusItem; ANext: PStatusDef): PStatusDef;
var
  T: PStatusDef;
begin
  Memory.NewBuffer(Pointer(T), SizeOf(TStatusDef));
  if T <> nil then
  begin
    T.Next := ANext;
    T.Min := AMin;
    T.Max := AMax;
    T.Items := AItems;
  end;
  Result := T;
end;

function NewStatusKey(const AText: shortString; AKeyCode: Word; ACommand: Word; ANext: PStatusItem): PStatusItem;
var
  T: PStatusItem;
begin
  Memory.NewBuffer(Pointer(T), SizeOf(TStatusItem));
  if T <> nil then
  begin
    T.Text := NewStr(ShortString(AText));
    T.KeyCode := AKeyCode;
    T.Command := ACommand;
    T.Next := ANext;
  end;
  Result := T;
end;

procedure DisposeStatusDef(ADefs : PStatusDef);
var
  T: PStatusDef;

  procedure DisposeItems(Item: PStatusItem);
  var
    TempItem: PStatusItem;
  begin
    while Item <> nil do
    begin
      TempItem := Item;
      Item := Item^.Next;
      DisposeStr(TempItem^.Text);
      Memory.DisposeBuffer(Pointer(TempItem));
    end;
  end;

begin
  while ADefs <> nil do
  begin
    T := ADefs;
    ADefs := ADefs^.Next;
    DisposeItems(T^.Items);
    Memory.DisposeBuffer(Pointer(T));
  end;
end;


{
destructor TStatusLine.Done;
var
  T: PStatusDef;


begin
  inherited Done;
end;

}


{ ******** IMPLEMENTACIÓN DE TMENUVIEW (CLASE BASE DE MENÚS) ******** }

constructor TMenuView.Init(var Bounds: TRect);
begin
  inherited Init(Bounds);
  EventMask := EventMask or evBroadcast;
  ParentMenu := nil;
  Menu := nil;
  Current := nil;
end;

{
  procedure DoStoreMenu(AMenu: PMenu);
  var
    Item: PMenuItem;
  begin
    Tok := $FF;
    Item := AMenu^.Items;
    while Item <> nil do
    begin
      S.Write(Tok, SizeOf(Byte));
      S.WriteStr(Item^.Name);
      S.Write(Item^.Command, SizeOf(Word) * 3 + SizeOf(Boolean));
      if Item^.Name <> nil then
      begin
        if Item^.Command = 0 then
          DoStoreMenu(Item^.SubMenu)
        else
          S.WriteStr(Item^.Param);
      end;
      Item := Item^.Next;
    end;
    Tok := 0;
    S.Write(Tok, 1);
  end;

}

constructor TMenuView.Load(var S: TStream);

  function DoLoadMenu: PMenu;
  var
    Item: PMenuItem;
    LastItem: ^PMenuItem;
    LMenu: PMenu;
    Tok: Byte;
  begin
    Result := nil;
    S.Read(Tok, SizeOf(Byte));
    if (Tok = 0) then Exit;

    Memory.NewBuffer(Pointer(LMenu), SizeOf(TMenu));
    FillChar(LMenu^, SizeOf(TMenu), 0);
    LastItem := @LMenu.Items;
    //Item := nil;


    while Tok <> 0 do
    begin
      Memory.NewBuffer(Pointer(Item), SizeOf(TMenuItem));
      LastItem^ := Item;
      LastItem := @Item.Next;

      Item.Name := S.ReadStr;
      S.Read(Item.Command, SizeOf(Word));
      S.Read(Item.Disabled, SizeOf(Boolean));
      S.Read(Item.KeyCode, SizeOf(Word));
      S.Read(Item.HelpCtx, SizeOf(Word));

      if (Item.Name <> nil) then
      begin
        if Item.Command = 0 then
          Item.SubMenu := DoLoadMenu
        else
          Item.Param := S.ReadStr;
      end;
      S.Read(Tok, 1);
    end;
    LastItem^ := nil;
    LMenu.Default := LMenu.Items;
    Result := LMenu;
  end;

begin
  inherited Load(S);
  ParentMenu := nil;
  Current := nil;
  Menu := DoLoadMenu;
end;

destructor TMenuView.Done;
begin
  inherited Done;
end;

function TMenuView.Execute: Word;
type
  MenuAction = (DoNothing, DoSelect, DoReturn);
var
  AutoSelect: Boolean;
  Action: MenuAction;
  Ch: AnsiChar;
  ResultWord: Word;
  ItemShown, P: PMenuItem;
  Target: PMenuView;
  R: TRect;
  E: TEvent;
  MouseActive: Boolean;
  ATopMenu : PMenuView;

  { --- Funciones Locales Nativas --- }

  procedure TrackMouse;
  var
    Mouse: TPoint;
    LocalRect: TRect;
  begin
    MakeLocal(E.Where, Mouse); { Acceso nativo directo a la variante evMouse }
    Current := Menu^.Items;
    while Current <> nil do
    begin
      GetItemRect(Current, LocalRect);
      if LocalRect.Contains(Mouse) then
      begin
        MouseActive := True;
        Exit;
      end;
      Current := Current^.Next;
    end;
  end;

  procedure TrackKey(FindNext: Boolean);

    procedure NextItem;
    begin
      Current := Current^.Next;
      if Current = nil then Current := Menu^.Items;
    end;

    procedure PrevItem;
    var
      Prv: PMenuItem;
    begin
      Prv := Current;
      if Prv = Menu^.Items then Prv := nil;
      repeat
        NextItem;
      until Current^.Next = Prv;
    end;

  begin
    if Current <> nil then
    repeat
      if FindNext then NextItem else PrevItem;
    until Current^.Name <> nil;
  end;

  function MouseInOwner: Boolean;
  var
    Mouse: TPoint;
    LocalRect: TRect;
  begin
    Result := False;
    if (ParentMenu <> nil) and (ParentMenu.Size.Y = 1) then
    begin
      ParentMenu.MakeLocal(E.Where, Mouse);
      ParentMenu.GetItemRect(ParentMenu.Current, LocalRect);
      Result := LocalRect.Contains(Mouse);
    end;
  end;

  function MouseInMenus: Boolean;
  var
    PView: PMenuView;
  begin
    PView := ParentMenu;
    while (PView <> nil) and not PView.MouseInView(E.Where) do
      PView := PView.ParentMenu;
    Result := PView <> nil;
  end;

  function TopMenu: PMenuView;
  var
    PView: PMenuView;
  begin
    PView := Self;
    while PView.ParentMenu <> nil do
      PView := PView.ParentMenu;
    Result := PView;
  end;

{ --- Cuerpo Principal de TMenuView.Execute --- }
begin
  AutoSelect := False;
  ResultWord := 0;
  ItemShown := nil;
  Current := Menu^.Default;
  MouseActive := False;

  repeat
    Action := DoNothing;
    GetEvent(E);
    case E.What of
      evMouseDown:
        if MouseInView(E.Where) or MouseInOwner then
        begin
          TrackMouse;
          if Size.Y = 1 then AutoSelect := True;
        end else
          Action := DoReturn;

      evMouseUp:
        begin
          TrackMouse;
          if MouseInOwner then
            Current := Menu^.Default
          else if (Current <> nil) and (Current^.Name <> nil) then
            Action := DoSelect
          else if MouseActive or MouseInView(E.Where) then
            Action := DoReturn
          else
          begin
            Current := Menu^.Default;
            if Current = nil then Current := Menu^.Items;
            Action := DoNothing;
          end;
        end;

      evMouseMove:
        if E.Buttons <> 0 then { Acceso nativo a E.Buttons }
        begin
          TrackMouse;
          if not (MouseInView(E.Where) or MouseInOwner) and MouseInMenus then
            Action := DoReturn;
        end;

      evKeyDown:
        case CtrlToArrow(E.KeyCode) of { Acceso nativo a E.KeyCode }
          kbUp, kbDown:
            if Size.Y <> 1 then
              TrackKey(CtrlToArrow(E.KeyCode) = kbDown)
            else if E.KeyCode = kbDown then
              AutoSelect := True;

          kbLeft, kbRight:
            if ParentMenu = nil then
              TrackKey(CtrlToArrow(E.KeyCode) = kbRight)
            else
              Action := DoReturn;

          kbHome, kbEnd:
            if Size.Y <> 1 then
            begin
              Current := Menu^.Items;
              if E.KeyCode = kbEnd then TrackKey(False);
            end;

          kbEnter:
            begin
              if Size.Y = 1 then AutoSelect := True;
              Action := DoSelect;
            end;

          kbEsc:
            begin
              Action := DoReturn;
              if (ParentMenu = nil) or (ParentMenu.Size.Y <> 1) then
                ClearEvent(E);
            end;
        else
          //Target := @Self;
          Target := Self;
          Ch := GetAltChar(E.KeyCode);
          if Ch = #0 then
            Ch := E.CharCode { Acceso nativo a E.CharCode }
          else
            Target := TopMenu;

          P := Target.FindItem(Ch);
          if P = nil then
          begin
            P := TopMenu.HotKey(E.KeyCode);
            if (P <> nil) and CommandEnabled(P^.Command) then
            begin
              ResultWord := P^.Command;
              Action := DoReturn;
            end;
          end
          //else if Target = @Self then
          else if Target = Self then
          begin
            if Size.Y = 1 then AutoSelect := True;
            Action := DoSelect;
            Current := P;
          end else if (ParentMenu <> Target) or (ParentMenu.Current <> P) then
            Action := DoReturn;
        end;

      evCommand:
        if E.Command = cmMenu then { Acceso nativo a E.Command }
        begin
          AutoSelect := False;
          if ParentMenu <> nil then Action := DoReturn;
        end else
          Action := DoReturn;
    end;

    if ItemShown <> Current then
    begin
      ItemShown := Current;
      DrawView;
    end;

    if (Action = DoSelect) or ((Action = DoNothing) and AutoSelect) then
    begin
      if Current <> nil then
      begin
        if Current^.Name <> nil then
          if Current^.Command = 0 then
          begin
            if (E.What and (evMouseDown + evMouseMove)) <> 0 then PutEvent(E);
            GetItemRect(Current, R);
            R.A.X := R.A.X + Origin.X;
            R.A.Y := R.B.Y + Origin.Y;
            R.B := Owner.Size;
            if Size.Y = 1 then
              Dec(R.A.X);

            ATopMenu := TopMenu;
            if AtopMenu = nil then
              ATopMenu := Self;

            Target := ATopMenu.NewSubView(R, Current^.SubMenu, Self);
            Self.LastSelect := nil;
            ResultWord := Owner.ExecView(Target);
            Target.Done; // .Free; { Gestión VCL moderna para TVObject mutado a clase }
          end else if Action = DoSelect then
            ResultWord := Current^.Command;
      end;
    end;

    if (ResultWord <> 0) and CommandEnabled(ResultWord) then
    begin
      Action := DoReturn;
      ClearEvent(E);
    end else
      ResultWord := 0;

  until Action = DoReturn;

  if E.What <> evNothing then
    if (ParentMenu <> nil) or (E.What = evCommand) then PutEvent(E);

  if Current <> nil then
  begin
    Menu^.Default := Current;
    Current := nil;
    DrawView;
  end;

  Result := ResultWord;
  Message(Self, evBroadcast, vmShadowRepaint, nil);
end;

procedure TMenuView.Store(var S: TStream);
var
  Tok: Byte;

  procedure DoStoreMenu(AMenu: PMenu);
  var
    Item: PMenuItem;
  begin
    Tok := $FF;
    Item := AMenu^.Items;
    while Item <> nil do
    begin
      S.Write(Tok, SizeOf(Byte));
      S.WriteStr(Item^.Name);
      S.Write(Item.Command, SizeOf(Word));
      S.Write(Item.Disabled, SizeOf(Boolean));
      S.Write(Item.KeyCode, SizeOf(Word));
      S.Write(Item.HelpCtx, SizeOf(Word));

      if Item^.Name <> nil then
      begin
        if Item^.Command = 0 then
          DoStoreMenu(Item^.SubMenu)
        else
          S.WriteStr(Item^.Param);
      end;
      Item := Item^.Next;
      if Item <> nil then
        Tok := $FF;
    end;
    Tok := 0;
    S.Write(Tok, 1);
  end;

begin
  { TView.Store se invoca usando inherited al ser una clase de Delphi }
  inherited Store(S);
  if Menu <> nil then
  begin
    DoStoreMenu(Menu);
  end
  else begin
    Tok := 0;
    S.Write(Tok, SizeOf(Byte));
  end;
end;

function TMenuView.FindItem(Ch: AnsiChar): PMenuItem;
var
  P: PMenuItem;
  I: Integer;
begin
  Ch := UpCase(Ch);
  P := Menu^.Items; { Menu sigue siendo un packed record indexado por puntero, se mantiene ^ }
  while P <> nil do
  begin
    if (P^.Name <> nil) and not P^.Disabled then
    begin
      { Pos y la lectura del shortString operan nativamente sobre la estructura ShortString de P^.Name^ }
      I := Pos('~', String(P^.Name^));
      if (I <> 0) and (Ch = UpCase(P^.Name^[I + 1])) then
      begin
        FindItem := P;
        Exit;
      end;
    end;
    P := P^.Next;
  end;
  FindItem := nil;
end;

function TMenuView.HotKey(KeyCode: Word): PMenuItem;

  function FindHotKey(P: PMenuItem): PMenuItem;
  var
    T: PMenuItem;
  begin
    while P <> nil do
    begin
      if P^.Name <> nil then
        if P^.Command = 0 then
        begin
          T := FindHotKey(P^.SubMenu^.Items);
          if T <> nil then
          begin
            FindHotKey := T;
            Exit;
          end;
        end
        else if not P^.Disabled and (P^.KeyCode <> kbNoKey) and (P^.KeyCode = KeyCode) then
        begin
          FindHotKey := P;
          Exit;
        end;
      P := P^.Next;
    end;
    FindHotKey := nil;
  end;
begin
  HotKey := FindHotKey(Menu^.Items);
end;

function TMenuView.GetHelpCtx: Word;
var
  C: PMenuView;
begin
  C := Self;
  while (C <> nil) and
        ((C.Current = nil) or (C.Current^.HelpCtx = hcNoContext) or
        (C.Current^.Name = nil)) do
    C := C.ParentMenu; { Acceso directo a propiedades de clase sin '^' }

  if C <> nil then
    Result := C.Current^.HelpCtx
  else begin
    if LastSelect <> nil then
    begin
      Result := LastSelect^.HelpCtx;
    end
    else
      Result := hcNoContext;
  end;
end;

function TMenuView.GetPalette: PPalette;
const
  P : Pointer = @CMenuView;
begin
  GetPalette := P;
end;

procedure TMenuView.GetItemRect(Item: PMenuItem; var R: TRect);
begin
  { Método virtual abstracto base: será especializado por TMenuBar y TMenuBox }
  R.Assign(0, 0, 0, 0);
end;

function TMenuView.NewSubView(var Bounds: TRect; AMenu: PMenu;
  AParentMenu: TMenuView): TMenuView;
begin
  { Retornamos la instancia de la clase directamente sin operadores de puntero }
  Result := TMenuBox.Init(Bounds, AMenu, AParentMenu);
  Message(Self, evBroadcast, vmShadowRepaint, nil);
  Message(Self, evBroadcast, cmCommandSetChanged, nil);
end;

procedure TMenuView.HandleEvent(var Event: TEvent);
var
  CallDraw: Boolean;
  P: PMenuItem;

  procedure UpdateMenu(AMenu: PMenu);
  var
    Item: PMenuItem;
    CommandState: Boolean;
  begin
    Item := AMenu^.Items;
    while Item <> nil do
    begin
      if Item^.Name <> nil then
        if Item^.Command = 0 then
          UpdateMenu(Item^.SubMenu)
        else begin
          { Owner es una clase nativa, no lleva desreferenciación '^' }
          //CommandState := Owner.CommandEnabled(Item^.Command);
          CommandState := CommandEnabled(Item^.Command);
          if Item^.Disabled = CommandState then
          begin
            Item^.Disabled := not CommandState;
            CallDraw := True;
          end;

        end;
      Item := Item^.Next;
    end;
  end;

  procedure DoSelect;
  begin
    PutEvent(Event);
    { Owner.ExecView se invoca directamente como método de clase }
    Event.Command := Owner.ExecView(Self);
    if (Event.Command <> 0) and Owner.CommandEnabled(Event.Command) then
    begin
      Event.What := evCommand;
      //Event.InfoPtr := nil;
      Event.InfoPtr := Self;
      PutEvent(Event);
    end;
    ClearEvent(Event);
  end;

begin
  if Menu <> nil then
  begin
    case Event.What of
      evMouseDown:
        DoSelect;
      evKeyDown:
        if FindItem(GetAltChar(Event.KeyCode)) <> nil then
          DoSelect
        else
        begin
          P := HotKey(Event.KeyCode);
          if (P <> nil) and Owner.CommandEnabled(P^.Command) then
          begin
            postmessage(Owner, evCommand, P^.Command, Self);
            //Event.What := evCommand;
            //Event.Command := P^.Command;
            //Event.InfoPtr := Self;
            //PutEvent(Event);
            ClearEvent(Event);
          end;
        end;
      evCommand:
        if Event.Command = cmMenu then DoSelect;
      evBroadcast:
        begin
          case Event.Command of
            cmCommandSetChanged:
              begin
                CallDraw := False;
                UpdateMenu(Menu);
                if CallDraw then
                  DrawView;
              end;
            vmShadowRepaint:
              begin
                RestoreCount := 0;
                IsRestoring := True;
                ClearEvent(Event);
              end;
          end;
        end;
    end;
  end;
end;

{*******************************************************}
{ TMenuBar Implementation                               }
{*******************************************************}

constructor TMenuBar.Init(var Bounds: TRect; AMenu: PMenu);
begin
  inherited Init(Bounds); { Invoca al constructor de TMenuView }
  GrowMode := gfGrowHiX;
  Menu := AMenu;
  Options := Options or ofPreProcess;
  LastSelect := nil;
end;

destructor TMenuBar.Done;
begin
  DisposeMenu(Menu);     { Libera la estructura packed record dinámica del menú }
  inherited Done;        { Destrucción segura en la jerarquía de clases }
end;

procedure TMenuBar.HandleEvent(var Event: TEvent);
var
  Mouse: TPoint;
  MenuSel : PMenuItem;

  function ItemMouseIsIn: PMenuItem;
  var
    I, K: Word;
    ItemPtr: PMenuItem;
  begin
    Result := nil;
    if Mouse.Y <> 0 then Exit;
    I := 0;
    ItemPtr := Menu.Items;
    while ItemPtr <> nil do
    begin
      if ItemPtr^.Name <> nil then
      begin
        K := I + CStrLen(ItemPtr^.Name^) + 2;
        if (Mouse.X >= I) and (Mouse.X < K) then
        begin
          Result := ItemPtr;
          Exit;
        end;
        I := K;
      end;
      ItemPtr := ItemPtr^.Next;
    end;
  end;


begin
  if Self.Menu = nil then Exit;
  inherited HandleEvent(Event);

  if Event.What = evMouseMove then
  begin
    MakeLocal(Event.Where, Mouse);
    MenuSel := ItemMouseIsIn;
    if MenuSel <> Self.Current then
      Self.LastSelect := ItemMouseIsIn
    else
      Self.LastSelect := nil;
  end;
end;

procedure TMenuBar.Draw;
begin
  DrawSelect(LastSelect);
end;

procedure TMenuBar.GetItemRect(Item: PMenuItem; var R: TRect);
var
  P: PMenuItem;
begin
  { Inicializa el rectángulo en la primera fila visible de la barra }
  R.Assign(1, 0, 1, 1);
  P := Menu^.Items;
  while P <> nil do
  begin
    R.A.X := R.B.X;
    if P^.Name <> nil then
      Inc(R.B.X, CStrLen(P^.Name^) + 2);

    if P = Item then
      Exit;

    P := P^.Next;
  end;
end;

function TMenuBar.CanReSizeView : Boolean;
begin
  Result := not inherited CanReSizeView;
end;

procedure TMenuBar.MouseEnter;
begin
  inherited MouseEnter;
end;

procedure TMenuBar.MouseLeave;
begin
  inherited MouseLeave;
  Self.LastSelect := nil;
end;

procedure TMenuBar.DrawSelect(Selected: PMenuItem);
var
  X, L: Integer;
  CNormal, CSelect, CNormDisabled, CSelDisabled, Color: Word;
  P: PMenuItem;
  B: TDrawBuffer;       { Asumiendo la estructura TDrawBuffer declarada en tu Drivers/Views }
  cPair : WordRec; //para par de colores
begin
  CNormal := GetColor($0301);
  CSelect := GetColor($0604);
  CNormDisabled := GetColor($0202);
  CSelDisabled := GetColor($0505);


  //Rellena el buffer horizontal con espacios usando el color normal
  MoveChar(B, ' ', Byte(CNormal), Size.X);

  if Menu <> nil then
  begin
    X := 0; //original = 1
    P := Menu^.Items;
    while P <> nil do
    begin
      if P^.Name <> nil then
      begin
        L := CStrLen(P^.Name^);
        if X + L < Size.X then
        begin
          if P^.Disabled then
          begin
            if Self.LastSelect <> nil then
            begin
              if P = Self.LastSelect then
                Color := CSelDisabled
              else
                Color := CNormDisabled;
            end
            else begin
              if P = Current then
                Color := CSelDisabled
              else
                Color := CNormDisabled;
            end;
          end
          else begin
            if Self.LastSelect <> nil then
            begin
              if P = Self.LastSelect then
                Color := CSelect
              else
                Color := CNormal;
            end
            else begin
              if P = Current then
                Color := CSelect
              else
                Color := CNormal;
            end;
          end;

          cPair := WordRec(Color);
          MoveChar(B[X], ' ', cPair.Lo, 1); // inicio cion espacio
          MoveCStr(B[X + 1], P^.Name^, Word(cPair)); //Imprime texto del menu
          MoveChar(B[X + L + 1], ' ', cPair.Lo, 1);  //fin con espacio

        end;
        Inc(X, L + 2);
      end;
      P := P^.Next;
    end;
  end;

  //Escribe el buffer en la consola (0, 0, ancho, 1 línea)
  WriteBuf(0, 0, Size.X, 1, B);
end;

{*******************************************************}
{ TMenuBox Implementation                               }
{*******************************************************}

constructor TMenuBox.Init(var Bounds: TRect; AMenu: PMenu; AParentMenu: TMenuView);
var
  W, H, L: Integer;
  P  : PMenuItem;
  R  : TRect;
begin
  W := 10;
  H := 2;
  if AMenu <> nil then
  begin
    P := AMenu^.Items;
    while P <> nil do
    begin
      if P^.Name <> nil then
      begin
        L := CStrLen(P^.Name^) + 6;
        if P^.Command = 0 then
          Inc(L, 3)
        else if P^.Param <> nil then
          Inc(L, CStrLen(P^.Param^) + 2);

        if L > W then W := L;
      end;
      Inc(H);
      P := P^.Next;
    end;
  end;

  R.Copy(Bounds);
  if R.A.X + W < R.B.X then
    R.B.X := R.A.X + W
  else
    R.A.X := R.B.X - W;

  if R.A.Y + H < R.B.Y then
    R.B.Y := R.A.Y + H
  else
    R.A.Y := R.B.Y - H;

  inherited Init(R); { Invoca al constructor base de TMenuView }
  State := State or sfShadow;
  Options := Options or ofPreProcess;
  Menu := AMenu;
  ParentMenu := AParentMenu; { Asignación directa de referencia de clase }
end;

procedure TMenuBox.Draw;
var
  CNormal, CSelect, CNormDisabled, CSelDisabled, Color: Word;
  Y: Integer;
  P: PMenuItem;
  B: TDrawBuffer;
  L: Integer;

  procedure FrameLine(N: Integer);
  const
    AFrameChars: array[0..19] of AnsiChar = (
      ' ', 'Ú', 'Ä', '¿', ' ', ' ',
      'À', 'Ä', 'Ù', ' ', ' ', '³',
      ' ', '³', ' ', ' ', 'Ã', 'Ä',
      '´', ' '
    );
  var
    FrameChars: array[0..19] of AnsiChar;
  begin
    Move(AFrameChars[0], FrameChars[0], SizeOf(FrameChars));

    MoveBuf(B[0], FrameChars[N], WordRec(CNormal).Lo, 2);
    MoveChar(B[2], FrameChars[N + 2], WordRec(Color).Lo, Size.X - 4);
    MoveBuf(B[Size.X - 2], FrameChars[N + 3], WordRec(CNormal).Lo, 2);
  end;

  procedure DrawLine;
  begin
    WriteBuf(0, Y, Size.X, 1, B);
    Inc(Y);
  end;

begin
  FillChar(B, SizeOf(TDrawBuffer), 0);
  CNormal := GetColor($0301);
  CSelect := GetColor($0604);
  CNormDisabled := GetColor($0202);
  CSelDisabled := GetColor($0505);
  Y := 0;
  Color := CNormal;

  FrameLine(0); { Línea superior del marco }
  DrawLine;

  if Menu <> nil then
  begin
    P := Menu^.Items;
    while P <> nil do
    begin
      Color := CNormal;
      if P^.Name = nil then
        FrameLine(15) { Línea divisoria interna }
      else begin
        if P^.Disabled then
        begin
          if P = Current then
            Color := CSelDisabled
          else
            Color := CNormDisabled;
        end
        else begin
          if P = Current then
            Color := CSelect;
        end;

        FrameLine(10); { Cuerpo del menú con bordes laterales }
        MoveCStr(B[3], P^.Name^, Color);

        if P^.Command = 0 then
        begin
          MoveChar(B[Size.X - 4], #16, WordRec(Color).Lo, 1)
        end
        else if P^.Param <> nil then
        begin
          L := Length(P^.Param^);
          MoveStr(B[Size.X - 3 - L], P^.Param^, WordRec(Color).Lo);
        end;
      end;
      DrawLine;
      P := P^.Next;
    end;
  end;

  Color := CNormal;
  FrameLine(5); { Línea inferior del marco }
  DrawLine;
end;

procedure TMenuBox.GetItemRect(Item: PMenuItem; var R: TRect);
var
  Y: Integer;
  P: PMenuItem;
begin
  Y := 1;
  P := Menu^.Items;
  while P <> Item do
  begin
    Inc(Y);
    P := P^.Next;
  end;
  R.Assign(2, Y, Size.X - 2, Y + 1);
end;

{*******************************************************}
{ TMenuPopup Implementation                            }
{*******************************************************}

constructor TMenuPopup.Init(var Bounds: TRect; AMenu: PMenu);
begin
  inherited Init(Bounds, AMenu, nil); { AParentMenu pasa como nil nativo }
end;

procedure TMenuPopup.HandleEvent(var Event: TEvent);
var
  P: PMenuItem;
begin
  case Event.What of
    evKeyDown:
      begin
        P := FindItem(GetCtrlChar(Event.KeyCode));
        if P = nil then
          P := HotKey(Event.KeyCode);

        if (P <> nil) and Owner.CommandEnabled(P^.Command) then
        begin
          Event.What := evCommand;
          Event.Command := P^.Command;
          Event.InfoPtr := nil;
          PutEvent(Event);
          ClearEvent(Event);
        end
        else if GetAltChar(Event.KeyCode) <> #0 then
          ClearEvent(Event);
      end;
  end;
  inherited HandleEvent(Event); { Delegación limpia a TMenuBox }
end;

{*******************************************************}
{ TStatusLine Implementation                           }
{*******************************************************}

constructor TStatusLine.Init(var Bounds: TRect; ADefs: PStatusDef);
begin
  inherited Init(Bounds);
  Options := Options or ofPreProcess;
  EventMask := EventMask or evBroadcast;
  GrowMode := gfGrowLoY or gfGrowHiX or gfGrowHiY;
  Defs := ADefs;
  LastSelect:= nil;
  FindItems;
end;

constructor TStatusLine.Load(var S: TStream);

  function DoLoadStatusItems: PStatusItem;
  var
    Count: Integer;
    Cur, First: PStatusItem;
    Last: ^PStatusItem;
  begin
    Last := @First;
    if not objects.isWin16 then
      S.Read(Count, SizeOf(Integer))
    else begin
      Count := 0;
      S.Read(Count, SizeOf(smallInt))
    end;
    while Count > 0 do
    begin
      Memory.NewBuffer(Pointer(Cur), SizeOf(TStatusItem));
      Last^ := Cur;
      Last := @Cur^.Next;
      Cur^.Text := S.ReadStr;
      S.Read(Cur^.KeyCode, SizeOf(Word));
      S.Read(Cur^.Command, SizeOf(Word));
      Dec(Count);
    end;
    Last^ := nil;
    DoLoadStatusItems := First;
  end;

  function DoLoadStatusDefs: PStatusDef;
  var
    Cur, First: PStatusDef;
    Last: ^PStatusDef;
    Count: Integer;
  begin
    Last := @First;
    if not objects.isWin16 then
      S.Read(Count, SizeOf(Integer))
    else begin
      Count := 0;
      S.Read(Count, SizeOf(smallInt))
    end;
    while Count > 0 do
    begin
      Memory.NewBuffer(Pointer(Cur), SizeOf(TStatusDef));
      Last^ := Cur;
      Last := @Cur^.Next;
      S.Read(Cur^.Min, SizeOf(Word));
      S.Read(Cur^.Max, SizeOf(Word));
      Cur^.Items := DoLoadStatusItems;
      Dec(Count);
    end;
    Last^ := nil;
    DoLoadStatusDefs := First;
  end;

begin
  inherited Load(S);
  Defs := DoLoadStatusDefs;
  FindItems;
end;

destructor TStatusLine.Done;
begin
  DisposeStatusDef(Defs);
  inherited Done;
end;

procedure TStatusLine.Draw;
begin
  //DrawSelect(nil);
  DrawSelect(LastSelect);
end;

procedure TStatusLine.DrawSelect(Selected: PStatusItem);
var
  B: TDrawBuffer;
  T: PStatusItem;
  I, L: Integer;
  CSelect, CNormal, CSelDisabled, CNormDisabled, Color: Word;
  HintBuf: ShortString;
  cPair : WordRec;
begin
  CNormal := GetColor($0301);
  CSelect := GetColor($0604);
  CNormDisabled := GetColor($0202);
  CSelDisabled := GetColor($0505);

  MoveChar(B, ' ', Byte(CNormal), Size.X);
  T := Items;
  I := 0;
  while T <> nil do
  begin
    if T^.Text <> nil then
    begin
      L := CStrLen(T^.Text^);

      if I + L < Size.X then
      begin
        if CommandEnabled(T^.Command) then
        begin
          if T = Selected then
            Color := CSelect
          else
            Color := CNormal;
        end
        else if T = Selected then
          Color := CSelDisabled
        else
          Color := CNormDisabled;

        cPair := WordRec(Color);
        MoveChar(B[I], ' ', cPair.Lo, 1);
        MoveCStr(B[I + 1], T^.Text^, Word(cPair));
        MoveChar(B[I + L + 1], ' ', cPair.Lo, 1);
      end;
      Inc(I, L + 2);
    end;
    T := T^.Next;
  end;

  if I < Size.X - 2 then
  begin
    HintBuf := ShortString(Hint(HelpCtx));
    if HintBuf <> '' then
    begin
      MoveChar(B, #179, Byte(CNormal), 1);
      Inc(I, 2);
      if I + Length(HintBuf) > Size.X then
        HintBuf[0] := AnsiChar(Size.X - I);
      MoveStr(B, HintBuf, Byte(CNormal));
    end;
  end;
  WriteLine(0, 0, Size.X, 1, B);
end;

procedure TStatusLine.FindItems;
var
  P: PStatusDef;
begin
  P := Defs;
  while (P <> nil) and ((HelpCtx < P^.Min) or (HelpCtx > P^.Max)) do
    P := P^.Next;

  if P = nil then
    Items := nil
  else
    Items := P^.Items;
end;

function TStatusLine.GetPalette: PPalette;
const
  P : Pointer = @CStatusLine;
begin
  GetPalette := P;
end;

procedure TStatusLine.HandleEvent(var Event: TEvent);
var
  Mouse: TPoint;
  T: PStatusItem;

  function ItemMouseIsIn: PStatusItem;
  var
    I, K: Word;
    ItemPtr: PStatusItem;
  begin
    Result := nil;
    if Mouse.Y <> 0 then Exit;
    I := 0;
    ItemPtr := Items;
    while ItemPtr <> nil do
    begin
      if ItemPtr^.Text <> nil then
      begin
        K := I + CStrLen(ItemPtr^.Text^) + 2;
        if (Mouse.X >= I) and (Mouse.X < K) then
        begin
          Result := ItemPtr;
          Exit;
        end;
        I := K;
      end;
      ItemPtr := ItemPtr^.Next;
    end;
  end;

begin
  inherited HandleEvent(Event);

  case Event.What of
    evMouseDown:
      begin
        T := nil;
        repeat
          MakeLocal(Event.Where, Mouse);
          if T <> ItemMouseIsIn then
          begin
            T := ItemMouseIsIn;
            DrawSelect(T);
          end;
        until not MouseEvent(Event, evMouseMove);

        if (T <> nil) and Owner.CommandEnabled(T^.Command) then
        begin
          Event.What := evCommand;
          Event.Command := T^.Command;
          //Event.InfoPtr := nil;
          Event.InfoPtr := Self;
          PutEvent(Event);
        end;
        ClearEvent(Event);
        DrawView;
      end;
    evMouseMove:
      begin
        MakeLocal(Event.Where, Mouse);
        Self.LastSelect := ItemMouseIsIn;
      end;
    evKeyDown:
      begin
        if Event.CharCode <> #0 then
        begin
          Event.CharCode := Event.CharCode;  //proposito solo debug
        end;
        T := Items;
        while T <> nil do
        begin
          if (Event.KeyCode = T^.KeyCode) and Owner.CommandEnabled(T^.Command) then
          begin
            Event.What := evCommand;
            Event.Command := T^.Command;
            Event.InfoPtr := nil;
            Exit;
          end;
          T := T^.Next;
        end;
      end;
    evBroadcast:
      begin
        if Event.Command = cmCommandSetChanged then
          DrawView;
      end;
    else begin
      //Self.LastSelect := nil;
    end;
  end;
end;

function TStatusLine.Hint(AHelpCtx: Word): shortString;
begin
  Result := '';
end;

procedure TStatusLine.Store(var S: TStream);

  procedure DoStoreStatusItems(Cur: PStatusItem);
  var
    T: PStatusItem;
    Count: Integer;
  begin
    Count := 0;
    T := Cur;
    while T <> nil do
    begin
      Inc(Count);
      T := T^.Next;
    end;
    if not objects.isWin16 then
      S.Write(Count, SizeOf(Integer))
    else begin
      S.Write(TLong(Count).LongLo, SizeOf(smallInt))
    end;
    while Cur <> nil do
    begin
      S.WriteStr(Cur^.Text);
      S.Write(Cur^.KeyCode, SizeOf(Word));
      S.Write(Cur^.Command, SizeOf(Word));
      Cur := Cur^.Next;
    end;
  end;

  procedure DoStoreStatusDefs(Cur: PStatusDef);
  var
    Count: Integer;
    T: PStatusDef;
  begin
    Count := 0;
    T := Cur;
    while T <> nil do
    begin
      Inc(Count);
      T := T^.Next;
    end;
    if not objects.isWin16 then
      S.Write(Count, SizeOf(Integer))
    else begin
      S.Write(TLong(Count).LongLo, SizeOf(smallInt))
    end;

    while Cur <> nil do
    begin
      S.Write(Cur^.Min, SizeOf(Word));
      S.Write(Cur^.Max, SizeOf(Word));
      DoStoreStatusItems(Cur^.Items);
      Cur := Cur^.Next;
    end;
  end;
begin
  inherited Store(S);
  DoStoreStatusDefs(Defs);
end;

procedure TStatusLine.Update;
var
  H: Word;
  PView: TView;
begin
  PView := TopView;
  If (PView <> nil) then
    H := PView.GetHelpCtx
  else
    H := hcNoContext;
  if HelpCtx <> H then
  begin
    HelpCtx := H;
    FindItems;
    DrawView;
  end;
end;

procedure TStatusLine.Update(withMenuBar : PMenuView);
var
  H: Word;
  PView: TView;
begin
  PView := TopView;
  if (PView <> nil) then
  begin
    if (withMenuBar <> nil) and (withMenuBar.LastSelect <> nil) then
    begin
      H := withMenuBar.GetHelpCtx
    end
    else
      H := PView.GetHelpCtx;
  end
  else if withMenuBar <> nil then
    H := withMenuBar.GetHelpCtx
  else
    H := hcNoContext;
  if HelpCtx <> H then
  begin
    HelpCtx := H;
    FindItems;
    DrawView;
  end;
end;

procedure TStatusLine.MouseEnter;
begin
  inherited MouseEnter;
end;

procedure TStatusLine.MouseLeave;
begin
  inherited MouseLeave;
  Self.LastSelect := nil;
end;

function TStatusLine.CanReSizeView : Boolean;
begin
  Result := not inherited CanReSizeView;
end;

procedure TStatusLine.SetDefs(ADefs: PStatusDef);
begin
  if Defs <> nil then
    DisposeStatusDef(Defs);
  Defs := ADefs;
  FindItems;
  Update;
  if (Items = nil) and (Defs^.Items <> nil) then
    Items := Defs^.Items;
end;


const
  RMenuBar: TStreamRec = (
     ObjType: 40;
     VmtLink: 0; //Ofs(TypeOf(TMenuBar)^);
     Load:    @TMenuBar.Load;
     Store:   @TMenuBar.Store;
     Next: nil
  );

  RMenuBox: TStreamRec = (
     ObjType: 41;
     VmtLink: 0; //Ofs(TypeOf(TMenuBox)^);
     Load:    @TMenuBox.Load;
     Store:   @TMenuBox.Store;
     Next: nil
  );

  RStatusLine: TStreamRec = (
     ObjType: 42;
     VmtLink: 0; //Ofs(TypeOf(TStatusLine)^);
     Load:    @TStatusLine.Load;
     Store:   @TStatusLine.Store;
     Next: nil
  );

  RMenuPopup: TStreamRec = (
     ObjType: 43;
     VmtLink: 0; //Ofs(TypeOf(TMenuPopup)^);
     Load:    @TMenuPopup.Load;
     Store:   @TMenuPopup.Store;
     Next: nil
  );

procedure RegisterMenus;
begin
  RMenuBar.VmtLink := NativeInt(TMenuBar);
  RMenuBox.VmtLink := NativeInt(TMenuBox);
  RStatusLine.VmtLink := NativeInt(TStatusLine);
  RMenuPopup.VmtLink := NativeInt(TMenuPopup);

  RegisterType(RMenuBar);
  RegisterType(RMenuBox);
  RegisterType(RStatusLine);
  RegisterType(RMenuPopup);
end;

initialization
  RegisterMenus;




end.



