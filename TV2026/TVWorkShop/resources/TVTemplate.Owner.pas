unit TVTemplate.Owner;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Memory, Views, App, Dialogs, MsgBox;
     {others}

type
  TOwner = class;

  POwner = TOwner;

  PRec_Owner = ^TRec_Owner;
  TRec_Owner = packed record
    Rec1 : Boolean;
  end;

  TOwner = class(TDialog)
  public
    {Owner components}
    constructor Init; reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function Valid(Command: Word): Boolean; override;
    function GetPalette: PPalette; override;
    procedure SetData(var Rec); override;
    procedure GetData(var Rec); override;
    procedure SizeLimits(var Min, Max: TPoint); override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Store(var S : TStream); override;
  end;

implementation

uses TVTemplate.Globals;

const
  ROwner: TStreamRec = (
    ObjType: 111111;
    VmtLink: 0;
    Load: @TOwner.Load;
    Store: @TOwner.Store;
    Next: nil);


{ TOwner }
constructor TOwner.Init;
var
  R : objects.TRect;
begin
  R.Assign(0, 0, 0, 0);
  inherited Init(R, '');
end;

constructor TOwner.Load(var S: TStream);
begin
  inherited Load(S);
  { Code to read the stream }
end;

destructor TOwner.Done;
begin
  inherited Done;
end;

function TOwner.Valid(Command: Word): Boolean;
begin
  Result := True;
  if (Command = cmValid) then Exit;
end;

function TOwner.GetPalette: PPalette;
begin
  Result := inherited GetPalette;
end;

procedure TOwner.SetData(var Rec);
var
  Data  : TRec_Owner absolute Rec;
begin
  inherited SetData(Data);
end;

procedure TOwner.GetData(var Rec);
var
  Data  : TRec_Owner absolute Rec;
begin
  inherited GetData(Data);
end;

procedure TOwner.SizeLimits(var Min, Max: TPoint);
begin
  inherited SizeLimits(Min, Max);
end;

procedure TOwner.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  case Event.What of
    evMouseDown:
      begin

      end;
    evKeyDown:
      begin

      end;
    evCommand:
      begin

      end;
    evBroadCast:
      begin

      end;
  end;
end;

procedure TOwner.Store(var S : TStream);
begin
  inherited Store(S);
  { Code for writing the stream }
end;

procedure RegisterOwner;
begin
  ROwner.VmtLink := NativeInt(TOwner);
  //RegisterType(ROwner);
end;

initialization
  RegisterOwner;

end.
