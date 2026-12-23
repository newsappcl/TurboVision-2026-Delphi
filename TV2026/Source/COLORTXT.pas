{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Turbo Vision Unit                               }
{                                                       }
{       Copyright (c) 1992 Borland International        }
{                                                       }
{*******************************************************}

unit COLORTXT;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views, Dialogs;

type
  TColoredText = class;

  PColoredText = TColoredText;

  TColoredText = class(TStaticText)
  public
    Attr: Byte;
    constructor Init(var Bounds: TRect; const AText: ShortString; Attribute: Byte); reintroduce;
    constructor Load(var S: TStream); override;
    function GetTheColor: Byte; virtual;
    procedure Draw; override;
    procedure Store(var S: TStream); override;
  end;

implementation

uses App;

constructor TColoredText.Init(var Bounds: TRect; const AText: ShortString; Attribute: Byte);
begin
  inherited Init(Bounds, AText); { Invoca TStaticText.Init nativo }
  Attr := Attribute;
end;

constructor TColoredText.Load(var S: TStream);
begin
  inherited Load(S);
  S.Read(Attr, SizeOf(Byte));
end;

procedure TColoredText.Store(var S: TStream);
begin
  inherited Store(S);
  S.Write(Attr, SizeOf(Byte));
end;

function TColoredText.GetTheColor: Byte;
begin
  if AppPalette = apColor then
    Result := Attr
  else
    Result := GetColor(1);
end;

procedure TColoredText.Draw;
var
  Color: Byte;
  Center: Boolean;
  Right: Boolean;
  I, J, L, P, Y: Integer;
  B: TDrawBuffer;
  S: ShortString;
begin
  Color := GetTheColor;
  GetText(S);
  L := Length(S);
  P := 1;
  Y := 0;
  Center := False;
  Right := False;

  while Y < Size.Y do
  begin
    MoveChar(B, ' ', Color, Size.X);
    if P <= L then
    begin
      if S[P] = #3 then
      begin
        Center := True;
        Inc(P);
      end
      else if S[P] = #5 then
      begin
        Right := True;
        Inc(P);
      end;

      I := P;
      repeat
        J := P;
        while (P <= L) and (S[P] = ' ') do Inc(P);
        while (P <= L) and (S[P] <> ' ') and (S[P] <> #13) do Inc(P);
      until (P > L) or (P >= I + Size.X) or (S[P] = #13);

      if P > I + Size.X then
        if J > I then P := J else P := I + Size.X;

      if Center then
        J := (Size.X - P + I) div 2
      else if Right then
        J := (Size.X - P + I)
      else
        J := 0;
      MoveBuf(B[J], S[I], Color, P - I);

      while (P <= L) and (S[P] = ' ') do
        Inc(P);
      if (P <= L) and (S[P] = #13) then
      begin
        Center := False;
        Right := False;
        Inc(P);
        if (P <= L) and (S[P] = #10) then
          Inc(P);
      end;
    end;
    WriteLine(0, Y, Size.X, 1, B);
    Inc(Y);
  end;
end;

const
  RColoredText: TStreamRec = (
    ObjType: 611;
    VmtLink: 0; //Pointer(TColoredText);
    Load: @TColoredText.Load;
    Store: @TColoredText.Store;
    Next: nil
  );

procedure RegisterColorTxt;
begin
  RColoredText.VmtLink := NativeInt(TColoredText);

  RegisterType(RColoredText);
end;

initialization
  RegisterColorTxt;

end.
