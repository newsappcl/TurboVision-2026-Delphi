{************************************************}
{                                                }
{   Turbo Vision 2.0 Demo                        }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}
program NewBack;

{$APPTYPE CONSOLE}

{$R *.res}

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

uses
  winapi.Windows,
  System.SysUtils,
  objects,
  DRIVERS,
  VIEWS,
  APP,
  MENUS,
  DIALOGS,
  HISTLIST,
  MEMORY,
  VALIDATE;

const
  CNewBackground : array[0..003] of AnsiChar = #2#$01#$3F#0;

type
  TMyBackground = class;
  TMyDesktop = class;
  TMyApplication = class;

  PMyBackground = TMyBackground;
  PMyDesktop = TMyDesktop;


  TMyBackground = class(TBackground)
    Text: TTitleStr;
    lShow : smallint;
    wTime : DWord;
    constructor Init(var Bounds: TRect; AText: TTitleStr);  reintroduce;
    function GetPalette: PPalette; override;
    procedure Draw; override;
  end;


  TMyDesktop = class(TDesktop)
    procedure InitBackground; override;
  end;

  TMyApplication = class(TApplication)
    procedure InitDesktop; override;
  end;

constructor TMyBackground.Init(var Bounds: TRect; AText: TTitleStr);
begin
  inherited Init(Bounds, #176); //176=░
  Text := AText;
  lShow := Length(Text);
  wTime := winapi.Windows.GetTickCount;
end;

function TMyBackground.GetPalette: PPalette;
const
  P :Pointer = @CNewBackground;
begin
  Result := P;
end;

procedure TMyBackground.Draw;
var
  DrawBuffer: TDrawBuffer;
  AColor : Word;
  iB, L: smallInt;
  CanWrite: Boolean;
  IndxColor : Word;
begin
  IndxColor := $0001; // standar color TV
  //IndxColor := $0002; // BackGround = Black, TextColor = Light Green

  AColor := GetColor(IndxColor); //Retrieves the color from the TV palette.


  //Retrieves the color attribute directly from the CRT.
  //AColor := getTextAttribute(TCRTCOLOR.crtcl_LightGreen, TCRTCOLOR.crtcl_Black);


  //The console size varies; therefore, when rendering the
  //desktop background, you must check the console width.
  L  := Length(Text);
  if L = 1 then
    MoveChar(DrawBuffer[0], Text[1], WordRec(AColor).Lo, Size.X)
  else if L > 0 then
  begin
    CanWrite := Size.X > 0;
    iB := 0;
    while CanWrite do
    begin
      MoveStr(DrawBuffer[iB], Text, AColor, L);
      CanWrite := iB + L < Size.X;
      if not CanWrite then
      begin
        L := Size.X - iB;
        iB := iB + L;
      end
      else begin
        iB := iB + L;
      end;
    end;
  end
  else
    MoveChar(DrawBuffer[0], Self.Pattern, WordRec(AColor).Lo, Size.X);
  WriteLine(0, 0, Size.X, Size.Y, DrawBuffer);
end;

procedure TMyDesktop.InitBackground;
var
  R: TRect;

begin
  GetExtent(R);
  Background  := PMyBackground.Init(R, 'I Love Pascal! ');
end;

procedure TMyApplication.InitDesktop;
var
  R: TRect;
begin
  GetExtent(R);
  R.Grow(0, -1);
  Desktop := PMyDesktop.Init(R);
end;

var
  MyApp: TMyApplication;



begin
  try
    MyApp := TMyApplication.Init;
    try
      MyApp.Run;
    finally
      MyApp.Done;
    end;

  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
