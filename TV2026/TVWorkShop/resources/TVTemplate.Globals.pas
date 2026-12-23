unit TVTemplate.Globals;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects;

type
  TProtectedStream = class;

  PProtectedStream = TProtectedStream;

  TProtectedStream = class(TWinResourceStream)
    procedure Error(Code, Info: Integer); override;
  end;

{ Global Command Constant (cm) and Context Help (hc) Declarations }



{ Global variables for extracting embedded resources }
var
  RezFile    : PResourceFile = nil;
  RezStream  : PStream = nil;
  RezStrings : PStringList = nil;

implementation

uses Memory, Drivers, HistList;

{ TProtectedStream }

procedure TProtectedStream.Error(Code, Info: Integer);
begin
  DoneHistory;
  DoneSysError;
  DoneEvents;
  DoneVideo;
  DoneMemory;

  Writeln('Error in stream: Code = ', Code, ' Info = ', Info);
  System.Write('Press ENTER TO FINISH...');
  Readln;
  Halt(1);
end;

end.
