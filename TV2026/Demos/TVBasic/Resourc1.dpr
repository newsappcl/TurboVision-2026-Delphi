{************************************************}
{                                                }
{   Turbo Vision 2.0 Demo                        }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

program Resourc1;

{$APPTYPE CONSOLE}

{$R *.res}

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

const
  CTVRFilePath : FNameStr = '..\..\Demos\TVBasic\resources\MY.TVR';

type
  THaltStream = class;
  PHaltStream = THaltStream;

  THaltStream = class(TBufStream)
    procedure Error(Code, Info: Integer); override;
  end;

const
  cmNewDlg = 1001;

var
  MyRez: PResourceFile;
  MyStrm: PHaltStream;

  procedure THaltStream.Error(Code, Info: Integer);
  begin
    Writeln('Stream error: ', Code, ' (',Info,')');
    Halt(1);
  end;

procedure CreateStatusLine;
var
  R: TRect;
  StatusLine: PStatusLine;
begin
  R.Assign(0, 24, 80, 25);
  StatusLine := PStatusLine.Init(R,
      NewStatusDef(0, $FFFF,
      NewStatusKey('~Alt-X~ Exit', kbAltX, cmQuit,
      NewStatusKey('~F3~ Open', kbF3, cmNewDlg,
      NewStatusKey('~F5~ Zoom', kbF5, cmZoom,
      NewStatusKey('~Alt-F3~ Close', kbAltF3, cmClose,
      nil)))),
    nil));
  MyRez.Put(StatusLine, 'Waldo');
  StatusLine.Done;
end;

procedure CreateRCFile(TVFName : FNameStr);
var
  Dir    : PathStr;
  FN     : longNameStr;
  Ext    : longExtStr;
  RCName : FNameStr;
  RCLine : shortString;
  F      : TextFile;
begin
  FSplit(TVFName, Dir, FN, Ext);
  RCName := Dir + '\' + FN + '.rc';

  RCLine := FN + ' RCDATA ' + FN + Ext;

  AssignFile(F, String(RCName));
  ReWrite(F);
  Writeln(F, RCLine);
  CloseFile(F);
end;


begin
  try
    objects.isWin16  := True;  //16bits TVR / 32/64 bits FALSE (False is default)
    MyStrm := THaltStream.Init(CTVRFilePath, stCreate, 1024);
    if MyStrm.Status = stOK then
    begin
      MyRez := TResourceFile.Init(MyStrm);
      CreateStatusLine;
      CreateRCFile(MyStrm.FN);
      MyRez.Done;
    end;
    MyStrm.Done;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
