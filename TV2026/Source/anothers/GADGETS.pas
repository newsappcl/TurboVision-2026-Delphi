{************************************************}
{                                                }
{   Turbo Vision Demo                            }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit GADGETS;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

{ Useful gadgets: clock and heap available viewer }

interface

uses Memory, Objects, Views, App;

type
  DateTime = packed record
    Hour: Word;
    Min: Word;
    Sec: Word;
    mSec: Word;
  end;

  THeapView = class;
  TClockView = class;

  PHeapView = THeapView;
  PClockView = TClockView;


  THeapView = class(TView)
    //OldMem : LongInt;
    OldMem : QWORD;
    TypeRetMem : TRetMemSystemAvail;
    constructor Init(var Bounds: TRect); reintroduce;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    //requerido pq consola puede cambiar de tamaño
    function CanReSizeView: Boolean; override;
    procedure ChangeBounds(var Bounds: TRect); override;
    procedure Draw; override;
    procedure Update; virtual;
    procedure Store(var S : TStream); override;
  end;

  TClockView = class(TView)
    Refresh : Byte;
    LastTime: DateTime;
    TimeStr : string[12];
    constructor Init(var Bounds: TRect); reintroduce;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    //requerido pq consola puede cambiar de tamaño
    function CanReSizeView: Boolean; override;
    procedure ChangeBounds(var Bounds: TRect); override;
    procedure Draw; override;
    procedure Update; virtual;
    procedure Store(var S : TStream); override;
  end;


implementation

uses System.SysUtils, Drivers;

const
  RHeapView: TStreamRec = (
     ObjType: 10050;
     VmtLink: 0;
     Load:    @THeapView.Load;
     Store:   @THeapView.Store;
     Next: nil
  );

const
  RClockView: TStreamRec = (
     ObjType: 10051;
     VmtLink: 0;
     Load:    @TClockView.Load;
     Store:   @TClockView.Store;
     Next: nil
  );


{------ Heap Window object ----------}

constructor THeapView.Init(var Bounds: TRect);
begin
  inherited Init(Bounds);
  TypeRetMem := TRetMemSystemAvail.rma_mb;
  OldMem := 0;
end;

constructor THeapView.Load(var S : TStream);
begin
  inherited Load(S);
  if not isWin16 then
  begin
    S.Read(OldMem, SizeOf(QWORD));
  end
  else begin
    OldMem := 0;
    S.Read(TQWord(OldMem).qLO, SizeOf(DWORD));
  end;
  S.Read(TypeRetMem, SizeOf(TRetMemSystemAvail));
end;

destructor THeapView.Done;
begin
  inherited Done;
end;

function THeapView.CanReSizeView: Boolean;
begin
  if not IsDesignTime then
    Result := NOT inherited CanReSizeView
  else
    Result := inherited CanReSizeView
end;

procedure THeapView.ChangeBounds(var Bounds: TRect);
begin
  Bounds := Self.RePositionViewOnOwner;
  Self.SetBounds(Bounds);
end;

procedure THeapView.Draw;
var
  S: shortString;
  B: TDrawBuffer;
  C: Byte;
begin
  Update;
  Str(OldMem:(Size.X-3), S);
  case TypeRetMem of
    rma_bytes: S := S + ' _B';
    rma_kb: S := S + ' KB';
    rma_mb: S := S + ' MB';
    rma_gb: S := S + ' GB';
  end;
  C := GetColor(2);
  MoveChar(B, ' ', C, Size.X);
  MoveStr(B, S, C);
  WriteLine(0, 0, Size.X, 1, B);
end;

procedure THeapView.Update;
var
  ActualMem: QWORD;
begin
  ActualMem:= MemAvail(TypeRetMem);
  if ActualMem <> OldMem then
    OldMem := ActualMem;
end;

procedure THeapView.Store(var S : TStream);
begin
  inherited Store(S);
  if not isWin16 then
  begin
    S.Write(OldMem, SizeOf(QWORD));
  end
  else begin
    S.Write(TQWord(OldMem).qLO, SizeOf(DWORD));
  end;
  S.Write(TypeRetMem, SizeOf(TRetMemSystemAvail));
end;

{-------- ClockView Object --------}

constructor TClockView.Init(var Bounds: TRect);
begin
  inherited Init(Bounds);
  FillChar(LastTime.Hour, SizeOf(DateTime), #$FF);
  TimeStr := '';
  Refresh := 1;
end;

constructor TClockView.Load(var S : TStream);
begin
  inherited Load(S);
  S.Read(Refresh, SizeOf(Byte));
  S.Read(LastTime, SizeOf(DateTime));
  TimeStr := S.ReadShortString;
end;

destructor TClockView.Done;
begin
  inherited Done;
end;

function TClockView.CanReSizeView: Boolean;
begin
  if not IsDesignTime then
    Result := NOT inherited CanReSizeView
  else
    Result := inherited CanReSizeView
end;

procedure TClockView.ChangeBounds(var Bounds: TRect);
begin
  Bounds := Self.RePositionViewOnOwner;
  if IsDesignTime then
  begin
    Bounds.A.Y := 1;
    Bounds.B.Y := Bounds.A.Y + 1;
  end;
  Self.SetBounds(Bounds);
end;

procedure TClockView.Draw;
var
  B: TDrawBuffer;
  C: Byte;
begin
  Update;
  C := GetColor(2);
  MoveChar(B, ' ', C, Size.X);
  MoveStr(B, TimeStr, C);
  WriteLine(0, 0, Size.X, 1, B);
end;

procedure TClockView.Update;
var
  h,m,s,hund: word;
  L : array[0..2] of NativeInt;
  sRes : shortString;
begin
  System.SysUtils.DecodeTime(System.SysUtils.Time, h,m,s,hund);

  //GetTime(h,m,s,hund);
  if Abs(s - LastTime.sec) >= Refresh then
  begin
    with LastTime do
    begin
      Hour := h;
      Min := m;
      Sec := s;
    end;
    L[0] := h;
    L[1] := m;
    L[2] := s;
    DRIVERS.FormatStr(sRes, '%02d:%02d:%02d', L);
    TimeStr := sRes;
  end;
end;

procedure TClockView.Store(var S : TStream);
begin
  inherited Store(S);
  S.Write(Refresh, SizeOf(Byte));
  S.Write(LastTime, SizeOf(DateTime));
  S.WriteStr(TimeStr);
end;

procedure RegisterGadGets;
begin
  RHeapView.VmtLink := NativeInt(THeapView);
  RClockView.VmtLink := NativeInt(TClockView);

  RegisterType(RHeapView);
  RegisterType(RClockView);
end;

initialization
  RegisterGadGets;


end.


