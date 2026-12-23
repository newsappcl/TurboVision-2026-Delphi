{************************************************}
{                                                }
{   Turbo Vision 2.0 Demo                        }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

program collect2;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  objects,
  DRIVERS,
  MEMORY;


type
  TClient = class;
  TClientCollection = class;

  PClient = TClient;
  PClientCollection = TClientCollection;


  TClient = class(TVObject)
    Account, Name, Phone: PString;
    constructor Init(NewAccount, NewName, NewPhone: shortString); reintroduce;
    destructor Done; override;
    procedure Print; virtual;
  end;


  TClientCollection = class(TSortedCollection)
    function KeyOf(Item: Pointer): Pointer; override;
    function Compare(Key1, Key2: Pointer): Integer; override;
  end;

{ TClient }
constructor TClient.Init(NewAccount, NewName, NewPhone: shortString);
begin
  Account := NewStr(NewAccount);
  Name := NewStr(NewName);
  Phone := NewStr(NewPhone);
end;

destructor TClient.Done;
begin
  DisposeStr(Account);
  DisposeStr(Name);
  DisposeStr(Phone);
end;

procedure TClient.Print;
begin
  Writeln('  ',
    Account^, '':10-Length(Account^),
    Name^, '':20-Length(Name^),
    Phone^, '':16-Length(Phone^));
end;

{ TClientCollection }
function TClientCollection.KeyOf(Item: Pointer): Pointer;
begin
  KeyOf := PClient(Item).Name;//.Account;
end;

function TClientCollection.Compare(Key1, Key2: Pointer): Integer;
begin
  if PString(Key1)^ = PString(Key2)^ then
    Compare := 0
  else if PString(Key1)^ < PString(Key2)^ then
    Compare := -1
  else
    Compare := 1;
end;


{ Use ForEach iterator to display client information }

  procedure CallPrint(P : PClient);
  begin
    P.Print;                   { Call Print method }
  end;

procedure PrintAll(C: PCollection);
begin { Print }
  Writeln;
  Writeln;
  Writeln('Client list:');
  C.ForEach(@CallPrint, nil);     { Print each client, without data testing}
end;

{ Use FirstThat iterator to search non-key field }

  function PhoneMatch(Client: PClient; DataTest : Pointer): Boolean;
  begin
    Result := Pos(PString(DataTest)^, Client.Phone^) <> 0;
  end;

procedure SearchPhone(C: PCollection; PhoneToFind: shortString; AFirst : Boolean);
var
  FoundClient: PClient;

begin { SearchPhone }
  Writeln;
  if AFirst then
    FoundClient := C.FirstThat(@PhoneMatch, @PhoneToFind)
  else
    FoundClient := C.LastThat(@PhoneMatch, @PhoneToFind);



  //FoundClient := C.FirstThat(@PhoneMatch);
  if FoundClient = nil then
    Writeln('No client met the search requirement')
  else begin
    if AFirst then
      Writeln('First Found client, datatest=', PhoneToFind,':')
    else
      Writeln('Last Found client, datatest=', PhoneToFind,':');
    FoundClient.Print;
  end;
end;

var
  ClientList: PClientCollection;



begin
  try
    ClientList := TClientCollection.Init(10, 54);

    { Build collection }
    with ClientList do
    begin
      Insert(TClient.Init('91-100', 'Anders, Smitty', '(406) 111-2222'));
      Insert(TClient.Init('90-167', 'Smith, Zelda', '(800) 555-1212'));
      Insert(TClient.Init('90-177', 'Smitty, John', '(406) 987-4321'));
      Insert(TClient.Init('90-160', 'Johnson, Agatha', '(302) 139-8913'));
    end;

    { Use ForEach iterator to print all }
    PrintAll(ClientList);

    { Use FirstThat iterator to find match with search pattern }
    SearchPhone(ClientList, '(406)', True);
    Writeln;
    SearchPhone(ClientList, '(406)', False);

    { Clean up }
    ClientList.Done;
    Readln;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
