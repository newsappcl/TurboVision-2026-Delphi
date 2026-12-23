{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit Gauges;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Drivers, Objects, Views;

const
  cmUpdateGauge  = 12000;
  cmResetGauge   = 12001;
  cmAddGauge     = 12002;
  cmGaugeChanged = 12003;

  CColorBar : shortString = #6#12#16;

type
  TPercentGauge = class;
  TBarGauge = class;
  TProgressBar = class;

  PPercentGauge = TPercentGauge;
  PBarGauge = TBarGauge;
  PProgressBar = TProgressBar;

  PRecGauge = ^TRecGauge;
  TRecGauge = record
    MaxVal : int64;
    CurVal : int64;
  end;

  TPercentGauge = class(TView)
    MaxValue: int64;
    CurValue: int64;
    constructor Init(var Bounds: TRect; AMaxValue: int64); reintroduce;
    function DataSize: DWord; override;
    procedure Draw; override;
    procedure GetData(var Rec); override;
    procedure Update(Progress: int64); virtual;
    procedure SetData(var Rec); override;
    procedure AddProgress(Progress: int64);
    procedure HandleEvent(var Event: TEvent); override;
    function SolveForX(Y, Z: int64): int64;
    function SolveForY(X, Z: int64): int64;
  end;

  TBarGauge = class(TPercentGauge)
    procedure Draw; override;
  end;

  TProgressBar = class(TPercentGauge)
    ShowPercent : Boolean;
    CanSlide    : Boolean;
    constructor Init(var Bounds: TRect; AMaxValue: int64;
                     AShowPercent, ACanSlice : Boolean); reintroduce;
    constructor Load(var S : TStream); override;
    function GetPalette : PPalette; override;
    procedure Draw; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure Store(var S : TStream); override;
    function GetProgress : int64;
  end;

implementation

const
  RProgressBar: TStreamRec = (
    ObjType: 92;
    VmtLink: 0;
    Load: @TProgressBar.Load;
    Store: @TProgressBar.Store;
    Next: nil);

constructor TPercentGauge.Init(var Bounds: TRect; AMaxValue: int64);
begin
  inherited Init(Bounds);
  EventMask := EventMask or evBroadcast;
  MaxValue := AMaxValue;
  CurValue := 0;
end;

function TPercentGauge.DataSize: DWord;
begin
  Result := SizeOf(int64)*2;
end;

procedure TPercentGauge.Draw;
var
  B: TDrawBuffer;
  C: Word;
  S: string[10];
  PercentDone: int64;
begin
  C := GetColor(1);
  MoveChar(B, ' ', C, Size.X);
  PercentDone := SolveForY(CurValue, MaxValue);
  FormatStr(S, '%-3d%%', PercentDone);
  MoveStr(B, S, C);
  WriteLine(0,0,Size.X,Size.Y,B);
end;

procedure TPercentGauge.GetData(var Rec);
var
  Data  : TRecGauge absolute Rec;
begin
  Data.MaxVal := Self.MaxValue;
  Data.CurVal := Self.CurValue;
end;

procedure TPercentGauge.Update(Progress: int64);
begin
  CurValue := Progress;
  DrawView;
end;

procedure TPercentGauge.SetData(var Rec);
var
  Data  : TRecGauge absolute Rec;
begin
  MaxValue := Data.MaxVal;
  CurValue := Data.CurVal;
end;

procedure TPercentGauge.AddProgress(Progress: int64);
begin
  Update(Progress + CurValue);
end;

procedure TPercentGauge.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evBroadcast then
  begin
    case Event.Command of
      cmUpdateGauge :
        begin
          Update(Event.InfoLong);
        end;
      cmResetGauge:
        begin
          MaxValue := Event.InfoLong;
          Update(0);
        end;
      cmAddGauge:
        begin
          AddProgress(Event.InfoLong);
        end;
    end;
  end;
end;

{ This function solves for x in the equation "x is y% of z". }
function TPercentGauge.SolveForX(Y, Z: int64): int64;
begin
  Result := Trunc( Z * (Y * 0.01) );
end;

{ This function solves for y in the equation "x is y% of z". }
function TPercentGauge.SolveForY(X, Z: int64): int64;
begin
  if Z = 0 then
    Result := 0
  else
    Result := Round( (X  / Z ) * 100); //Result := Trunc( (X * 100) / Z );
end;


{ TBarGauge }
procedure TBarGauge.Draw;
var
  B          : TDrawBuffer;
  C          : Word;
  PercentDone: int64;
  FillSize   : Integer;
begin
  C := GetColor(1);
  MoveChar(B, #176, C, Size.X);
  PercentDone := SolveForY(CurValue, MaxValue);

  FillSize := SolveForX(PercentDone, Size.X);

  if FillSize > Size.X then
    FillSize := Size.X;

  MoveChar(B, #178, C, FillSize);
  WriteLine(0,0,Size.X,Size.Y,B);
end;


{ TProgressBar }
constructor TProgressBar.Init(var Bounds: TRect; AMaxValue: int64;
                              AShowPercent, ACanSlice : Boolean);
begin
  inherited Init(Bounds, AMaxValue);
  ShowPercent := AShowPercent;
  CanSlide := ACanSlice;
end;

constructor TProgressBar.Load(var S : TStream);
begin
  inherited Load(S);
  S.Read(ShowPercent, SizeOf(Boolean));
  S.Read(CanSlide, SizeOf(Boolean));
  S.Read(MaxValue, SizeOf(int64));
  S.Read(CurValue, SizeOf(int64));
end;

function TProgressBar.GetPalette : PPalette;
const
  P : Pointer = @CColorBar;
begin
  Result := P;
end;

procedure TProgressBar.Draw;
var
  B          : TDrawBuffer;
  C          : Word;
  PercentDone: int64;
  FillSize   : Integer;
  InitBarY   : Integer;
  S          : shortString;
  L          : array[0..1] of NativeInt;
  PosX       : Integer;
begin
  PercentDone := SolveForY(CurValue, MaxValue);
  FillSize := SolveForX(PercentDone, Size.X);
  if FillSize > Size.X then
    FillSize := Size.X;

  InitBarY := 0;
  if (ShowPercent) and (Size.Y > 1) then
  begin
    InitBarY := 1;
    C := GetColor(1);
    MoveChar(B, ' ', WordRec(C).Lo, Size.X);

    L[0] := NativeInt(Integer(TQWord(PercentDone).qLO));
    L[1] := NativeInt(ansichar('%'));

    FormatStr(S, '%d %c', L);
    PosX := (Size.X - Length(S)) div 2;
    MoveBuf(B[PosX], S[1], WordRec(C).Lo, Length(S));
    WriteLine(0, 0, Size.X, InitBarY, B);
  end;


  //Draw Bar
  C := GetColor(2);
  MoveChar(B, #176, C, Size.X);

  C := GetColor(3);
  MoveChar(B, #178, C, FillSize);
  WriteLine(0, InitBarY, Size.X, Size.Y-InitBarY, B);
end;

procedure TProgressBar.HandleEvent(var Event: TEvent);
var
  R          : TRect;
  P          : TPoint;
  Adv        : Integer;
  Cur        : int64;
  LastCur    : int64;
  FirstPos   : Integer;
  PercentDone: int64;
  Mouse      : TPoint;

  function MousePos: Integer;
  var
    PosIdx: Integer;
  begin
    MakeLocal(Event.Where, Mouse);
    Owner.MakeLocal(Event.Where, P);
    if Mouse.X < 1 then
      Mouse.X := 1;
    PosIdx := Mouse.X + FirstPos - 1;
    if PosIdx < 0 then
      PosIdx := 0;
    Result := PosIdx;
  end;

  procedure doProgress;
  begin
    Adv := P.X - R.A.X;
    if Adv > Size.X then
      Adv := Size.X;
    if Adv < 1 then
      Adv := 0;
    Cur := Trunc((Adv / Size.X) * Self.MaxValue);
    Self.Update(Cur);
  end;


begin
  inherited HandleEvent(Event);
  if not CanSlide then Exit;
  if (Event.What = evMouseDown) and (Event.Buttons = mbLeftButton) and (not Event.Double) then
  begin
    Owner.MakeLocal(Event.Where, P);
    Self.GetBounds(R);
    if not R.Contains(P) then Exit;
    if (ShowPercent) and (Size.Y > 1) and (P.Y = R.A.Y) then Exit;

    LastCur     := CurValue;
    PercentDone := SolveForY(LastCur, MaxValue);
    FirstPos    := SolveForX(PercentDone, Size.X);

    repeat
      if Event.What <> evMouseAuto then
        MousePos;

      if R.ContainsInclusive(P) then
      begin
        if (not ShowPercent) or
           ((ShowPercent) and ((Size.Y > 1) and (P.Y > R.A.Y)) or (Size.Y = 1)) then
        begin
          doProgress;
        end;
      end;
    until not MouseEvent(Event, evMouseMove or evMouseAuto);
    if LastCur <> CurValue then
      message(Self.Owner, evBroadCast, cmGaugeChanged, Self);
    ClearEvent(Event);
  end;
end;

procedure TProgressBar.Store(var S : TStream);
begin
  inherited Store(S);
  S.Write(ShowPercent, SizeOf(Boolean));
  S.Write(CanSlide, SizeOf(Boolean));
  S.Write(MaxValue, SizeOf(int64));
  S.Write(CurValue, SizeOf(int64));
end;

function TProgressBar.GetProgress : int64;
begin
  Result := SolveForY(CurValue, MaxValue);
end;


procedure InitGauge;
begin
  RProgressBar.VmtLink  := NativeInt(TProgressBar);
  RegisterType(RProgressBar);
end;

initialization
  InitGauge;


end.
