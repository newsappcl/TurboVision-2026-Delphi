{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit DragDrop;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views, Dialogs, App;

type
  TDDList = class;
  TMover = class;

  PDDList = TDDList;
  PMover = TMover;

  { TListViewer that supports grabbing an item with the mouse }

  TDDList = class(TListViewer)
    procedure HandleEvent(var Event: TEvent); override;
    procedure PickUpItem(Item: Integer; Where: TPoint); virtual;
    procedure WantDragDrop(var Event : TEvent; MousePos : TPoint); override;
  end;

  { Moving view while item is dragged }

  TMover = class(TView)
    Dir: PathStr;
    Items: PCollection;
    constructor Init(Where: TPoint; const ADir: PathStr; AItems: PCollection); reintroduce;
    procedure Draw; override;
  end;

implementation

{ TDDList }

procedure TDDList.PickUpItem(Item: Integer; Where: TPoint);
begin
end;

procedure TDDList.WantDragDrop(var Event : TEvent; MousePos : TPoint);
begin
  { possibly a drag/drop operation }
  if (MousePos.X > 1) and (MousePos.X <= 13) and (Event.Buttons = mbLeftButton) then
  begin
    PickUpItem(Focused, MousePos);
    ClearEvent(Event);
  end;
end;

procedure TDDList.HandleEvent(var Event: TEvent);
//var
  //Mouse: TPoint;
  //NewItem, OldItem: Integer;
begin
  {if (Event.What = evMouseDown) and (Event.Buttons = mbLeftButton) then
  begin
    inherited HandleEvent(Event);
    if Event.What = evNothing then Exit;

    OldItem := Focused;
    MakeLocal(Event.Where, Mouse);
    NewItem := Mouse.Y + TopItem;
    if NewItem <> OldItem then
    begin
      if NewItem < 0 then
        NewItem := 0
      else if (NewItem >= Range) and (Range > 0) then
        NewItem := Range - 1;
      if Range <> 0 then
        FocusItem(NewItem);
      DrawView;
    end;

    //possibly a drag/drop operation
    if (Mouse.X > 1) and (Mouse.X <= 13) then
    begin
      if MouseEvent(Event, evMouseMove) and (Event.Buttons = mbLeftButton) then
      begin
        MakeLocal(Event.Where, Event.Where);
        if HasMoved(Event.Where, Mouse) then
        begin
          MakeGlobal(Event.Where, Mouse);
          PickUpItem(Focused, Mouse);
          ClearEvent(Event);
        end;
      end;
    end;

    if Event.Double and (Range > Focused) then
      SelectItem(Focused);
    ClearEvent(Event);
  end;}
  inherited HandleEvent(Event);
end;


{ TMover }

constructor TMover.Init(Where: TPoint; const ADir: PathStr;
  AItems: PCollection);
var
  R: TRect;
  YSize: Integer;
begin
  YSize := AItems.Count;
  if YSize > 3 then
    YSize := 3;
  R.Assign(Where.X, Where.Y, Where.X + 12, Where.Y + YSize);

  inherited Init(R);
  SetState(sfShadow, True);
  SetState(sfActive, True);
  Dir := ADir;
  Items := AItems;
end;

procedure TMover.Draw;
begin
  Abstract;
end;


end.
