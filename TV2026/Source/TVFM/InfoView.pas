{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit InfoView;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views;

type
  TCntView = class;
  TTagView = class;

  PCntView = TCntView;
  PTagView = TTagView;


  TCntView = class(TView)
    Bytes: int64;
    Count: int64;
    constructor Init(var Bounds: TRect); reintroduce;
    procedure Draw; override;
    procedure HandleEvent(var Event: TEvent); override;
  private
    function GetText: shortString; virtual;
  end;

  TTagView = class(TCntView)
    procedure HandleEvent(var Event: TEvent); override;
  private
    function GetText: shortString; override;
  end;

implementation

uses Equ, FileView, Globals;

constructor TCntView.Init(var Bounds: TRect);
begin
  inherited Init(Bounds);
  Count := 0;
  Bytes := 0;
  GrowMode := gfGrowHiY + gfGrowLoY + gfGrowHiX;
  EventMask := evBroadcast;
end;

procedure TCntView.Draw;
var
  B: TDrawBuffer;
  Color: Byte;
begin
  Color := GetColor(6);
  MoveChar(B, ' ', Color, Size.X);
  MoveStr(B, GetText, Color);
  WriteLine(0, 0, Size.X, Size.Y, B);
end;

function TCntView.GetText: shortString;
var
  Param : array[0..1] of NativeInt;
  Str: shortString;
begin
  Param[1] := NativeInt(Count);
  if Bytes > 4294967295 then //max 4 GB
  begin
    Param[0] := NativeInt(Bytes div 1024);
    FormatStr(Str, '%10d KB in %5d files', Param);
  end
  else begin
    Param[0] := NativeInt(Bytes);
    FormatStr(Str, '%10d bytes in %5d files', Param);
  end;
  Result := Str;
end;

procedure TCntView.HandleEvent(var Event: TEvent);
var
  pData : PScanInfo;
begin
  inherited HandleEvent(Event);
  if (Event.What = evBroadcast) and ((Event.Command = cmScanComplete) or
                                     (Event.Command = cmScanning)) then
  begin
    if not (Self is TTagView) then   //only total files
    begin
      pData := PScanInfo(Event.InfoPtr);
      Count := pData^.ScanCount;
      Bytes := pData^.ScanBytes;
    end;
  end;
end;

{ TTagView }
function TTagView.GetText: shortString;
var
  Param : array[0..1] of NativeInt;
  Str: shortString;
begin
  Param[1] := NativeInt(Count);

  if Bytes > 4294967295 then //max 4 GB
  begin
    Param[0] := NativeInt(Bytes div 1024);
    FormatStr(Str, '%10d KB in %5d tagged files', Param);
  end
  else begin
    Param[0] := NativeInt(Bytes);
    FormatStr(Str, '%10d bytes in %5d tagged files', Param);
  end;
  Result := Str;
end;

procedure TTagView.HandleEvent(var Event: TEvent);
var
  F: PFileRec;
begin
  { don't execute the directly inherited HandleEvent }
  inherited HandleEvent(Event);
  if Event.What = evBroadcast then
  begin
    case Event.Command of
      cmNewDir,
      cmRescan,
      cmScanComplete :
        begin
          Bytes := 0;
          Count := 0;
        end;
      cmTagChanged :
        begin
          F := Event.InfoPtr;
          if F.Tagged then
          begin
            Inc(Count);
            Inc(Bytes, F.Size);
          end
          else
          begin
            Dec(Count);
            Dec(Bytes, F.Size);
          end;
          ClearEvent(Event);
        end;
    end;
  end;
end;

end.
