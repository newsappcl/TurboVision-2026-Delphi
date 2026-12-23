{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit Trash;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Drivers, Objects, Views, App, Globals, Tools, Equ, MsgBox;

type
  TTrashCan = class;

  PTrashCan = TTrashCan;

  { Trash can object }
  TTrashCan = class(TView)
    constructor Init(var Bounds: TRect); reintroduce;
    procedure Draw; override;
    procedure HandleEvent(var Event: TEvent); override;
    function GetPalette: PPalette; override;
    procedure SetState(AState: Word; Enable: Boolean); override;
    procedure Reposition(var R: TRect);
    procedure RepaintShadow; override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
  private
    MouseFoc : Boolean;
    procedure ProcDeleteFile(Data : Pointer);
  end;

implementation

type
  PDatDeleteFile = ^TDatDeleteFile;
  TDatDeleteFile = packed record
    Self : TTrashCan;
    Mover : PFileMover;
  end;

var
  CTrashCan : shortString;

{ TTrashCan }

constructor TTrashCan.Init(var Bounds: TRect);
begin
  inherited Init(Bounds);
  Options := Options or (ofSelectable + ofTopSelect);
  EventMask := EventMask or evBroadcast;
  Self.SetState(sfShadow, True);
  MouseFoc := false;
end;

function TTrashCan.GetPalette: PPalette;
const
  P : Pointer = @CTrashCan;
begin
  Result := P;
end;

procedure TTrashCan.Draw;
var
  B: TDrawBuffer;
  C: Word;
begin
  if (State and sfDragging <> 0) or (MouseFoc) then
    C := 3
  else if State and sfSelected = 0 then
    C := 1
  else
    C := 2;
  C := GetColor(C);
  MoveStr(B, #209#209#216#209#209, C);
  WriteLine(0, 0, Size.X, 1, B);
  MoveStr(B, 'Trash', C);
  WriteLine(0, 1, Size.X, 1, B);
  MoveStr(B, #192#193#193#193#217, C);
  WriteLine(0, 2, Size.X, 1, B);
end;

procedure TTrashCan.HandleEvent(var Event:TEvent);
var
  //Mover: PFileMover;
  Where      : TPoint;
  SaveConfirm: Boolean;
  Msg        : shortString;
  DataFar    : TDatDeleteFile;

  procedure doDragTrash;
  var
    Min, Max: TPoint;
    Extent  : TRect;
  begin
    Owner.GetExtent(Extent);
    Extent.Grow(-1, -1);
    SizeLimits(Min, Max);
    case Event.Buttons of
      mbLeftButton:
        begin
          DragView(Event, dmDragMove {or DragMode}, Extent, Min, Max);
          ClearEvent(Event);
        end;
      mbRightButton:
        begin
          //DragView(Event, dmDragGrow or DragMode, Extent, Min, Max);
          ClearEvent(Event);
        end;
    end;
  end;


begin
  inherited HandleEvent(Event);

  DataFar.Self := Self;

  if (Event.What = evBroadcast) and (Event.Command = cmItemDropped) then
  begin
    DataFar.Mover := Event.InfoPtr;
    Desktop.MakeGlobal(DataFar.Mover.Origin, Where);
    if MouseInView(Where) then
    begin
      ClearEvent(Event);
      if DataFar.Mover.Items.Count = 1 then
        Msg := RezStrings.Get(sDelSingle)
      else
        Msg := RezStrings.Get(sDelMult);
      if MessageBox(Msg, nil, mfConfirmation +
        mfYesButton + mfNoButton) = cmYes then
      begin
        SaveConfirm := ConfirmDelete;
        ConfirmDelete := False;

        ProcDeleteFile(@DataFar);

        ConfirmDelete := SaveConfirm;
        InvalidateDir(DataFar.Mover.Dir);
      end;
    end;
  end;

  if Event.What = evMouseDown then
  begin
    doDragTrash;
    //Owner.GetExtent(Extent);
    //DragView(Event, dmDragMove, Extent, Size, Size);
  end;
end;

procedure TTrashCan.SetState(AState: Word; Enable: Boolean);
begin
  inherited SetState(AState, Enable);
  if AState and sfSelected <> 0 then
  begin
    SetCmdState([cmNext, cmPrev], Enable);
  end;
  if (AState and (sfSelected + sfFocused) <> 0) or
    (AState and (sfActive + sfDragging) <> 0) then
  begin
    DrawView;
  end;
end;

procedure TTrashCan.Reposition(var R: TRect);
begin
  Inc(R.A.X);
  R.A.Y := R.B.Y - 4;
  MoveTo(R.A.X, R.A.Y);
end;

procedure TTrashCan.RepaintShadow;
var
  RB, RBTemp : TRect;
begin
  if Self.State and sfShadow = 0 then Exit;
  RB := GetViewChildBoundsToShadow(RBTemp);
  if RB.Equals(RBTemp) then
    inherited RepaintShadow
  else begin
    Self.SetBounds(RBTemp);
    inherited RepaintShadow;
    Self.SetBounds(RB);
  end;
end;

procedure TTrashCan.MouseEnter;
begin
  MouseFoc := True;
end;

procedure TTrashCan.MouseLeave;
begin
  MouseFoc := False;
end;

  procedure doDeleteFile(F: PFileRec; DataTest : Pointer);
  var
    pData    : PDatDeleteFile;
    PathFile : FNameStr;
  begin
    pData := PDatDeleteFile(DataTest);

    Tools.CStatusRec.Msg^ := RezStrings.Get(sDeleting) + F.longName + F.Ext;
    StatusBox.SetData(Tools.CStatusRec);

    Message(StatusBox, evBroadcast, cmStatusUpdate, nil);

    PathFile := pData^.Mover.Dir + '\' + F.LoadName; // F.longName + F.Ext;
    if SafeDelete(PathFile) = 0 then
    begin
      F.longName[1] := #0;  { mark as deleted }
      DEC(Tools.CStatusRec.Count);
    end;
  end;


procedure TTrashCan.ProcDeleteFile(Data : Pointer);
var
  pDataFar : PDatDeleteFile;
begin
  pDataFar := PDatDeleteFile(Data);

  Tools.CStatusRec.Count := pDataFar^.Mover.Items.Count;
  Tools.CStatusRec.Msg^  := '';
  ShowStatusBox;
  pDataFar^.Mover.Items.ForEach(@doDeleteFile, pDataFar);
  KillStatusBox;
end;

initialization
  CTrashCan := CPackGrayWindow;
end.
