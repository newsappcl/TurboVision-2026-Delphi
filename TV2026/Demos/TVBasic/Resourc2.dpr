{************************************************}
{                                                }
{   Turbo Vision 2.0 Demo                        }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

program Resourc2;

{$APPTYPE CONSOLE}

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

{$R 'MY.res' 'resources\MY.rc'}

uses
  System.SysUtils,
  objects,
  VALIDATE,
  DRIVERS,
  MEMORY,
  HISTLIST,
  MENUS,
  VIEWS,
  DIALOGS,
  APP;


type
  TMyApp = class;
  TReadTVRStream = class;

  PMyApp = TMyApp;
  PReadTVRStream = TReadTVRStream;


  TReadTVRStream = class(TWinResourceStream)
    procedure Error(Code, Info: Integer); override;
  end;

  TMyApp = class(TApplication)
    constructor Init; reintroduce;
    procedure InitStatusLine; override;
  end;

var
  MyRez     : PResourceFile;
  RezStream : PReadTVRStream;


procedure TReadTVRStream.Error(Code, Info: Integer);
begin
  DoneHistory;
  DoneSysError;
  DoneEvents;
  DoneVideo;
  DoneMemory;

  Writeln('Error in stream: Code = ', Code, ' Info = ', Info);
  System.Write('Press ENTER TO FINISH...');
  Readln;
  RezStream.Done;
  Halt(Info);
end;

constructor TMyApp.Init;
const
  MyRezId: FNameStr = 'MY';
var
  Err : Integer;

begin
  //If the TVR was created for 16-bit, then True (in IsWin16); otherwise, False.
  objects.isWin16 := True;
  RezStream := TReadTVRStream.Init(MyRezId, TV_RT_RCDATA);
  MyRez     := TResourceFile.Init(RezStream);
  Err       := MyRez.Stream.Status;
  if Err <> 0 then
  begin
    MyRez.Done;

    RezStream.Error(Err, 1);
  end;
  inherited Init;
end;

procedure TMyApp.InitStatusLine;
var
  R : TRect;
begin
  StatusLine := PStatusLine(MyRez.Get('Waldo'));

  //se requiere actualizar las coordenadas de status line.
  //Recordar que TV sobre consola es de tamaño variable
  GetExtent(R);
  R.A.Y := R.B.Y - 1;
  StatusLine.SetBounds(R);
end;

var
  WaldoApp: TMyApp;

begin
  //PARA EJECUTAR ESTE DEMO ES NECEASARIO CORERER PRIMERO EL DEMO Resourc1.dpr
  try
    WaldoApp := TMyApp.Init;
    WaldoApp.Run;
    WaldoApp.Done;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
