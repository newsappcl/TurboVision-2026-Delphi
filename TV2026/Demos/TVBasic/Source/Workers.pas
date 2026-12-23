{************************************************}
{                                                }
{   Demo unit                                    }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit Workers;

interface

uses Objects;

const
  PayPeriods        =  26;       { per annum }
  OvertimeThreshold =  80;       { per pay period }
  OvertimeFactor    = 1.5;       { times normal hourly rate }



type
  TEmployee = class;
  THourly = class;
  TSalaried = class;
  TCommissioned = class;


  PEmployee = TEmployee;
  PHourly = THourly;
  PSalaried = TSalaried;
  PCommissioned = TCommissioned;


  TEmployee = class(TVobject)
    Name: string[25];
    Title: string[25];
    Rate: Real;
    constructor Init(AName, ATitle: shortString; ARate: Real); reintroduce;
    destructor Done; override;
    function GetName: shortString;
    function GetPayAmount: Real; virtual;
    function GetRate: Real;
    function GetTitle: shortString;
    procedure Show; virtual;
  end;


  THourly = class(TEmployee)
    Time: Integer;
    constructor Init(AName, ATitle: shortString; ARate: Real; ATime: Integer); reintroduce;
    function GetPayAmount: Real; override;
    function GetTime: Integer;
  end;


  TSalaried = class(TEmployee)
    function GetPayAmount: Real; override;
  end;


  TCommissioned = class(TSalaried)
    Commission: Real;
    SalesAmount: Real;
    constructor Init(AName, ATitle: shortString; ARate, ACommission, ASalesAmount: Real); reintroduce;
    function GetPayAmount: Real; override;
  end;


implementation

function RoundPay(Wages: Real): Real;
{ Round pay amount to ignore any pay less than 1 penny }
begin
  RoundPay := Trunc(Wages * 100) / 100;
end;


{ TEmployee }
constructor TEmployee.Init(AName, ATitle: shortString; ARate: Real);
begin
  inherited Init;
  Name := AName;
  Title := ATitle;
  Rate := ARate;
end;

destructor TEmployee.Done;
begin
  inherited Done;
end;

function TEmployee.GetPayAmount: Real;
begin
  Result := -9999.999;
  RunError(211);         { Give runtime error }
end;

function TEmployee.GetName: shortString;
begin
  GetName := Name;
end;

function TEmployee.GetRate: Real;
begin
  GetRate := Rate;
end;

function TEmployee.GetTitle: shortString;
begin
  GetTitle := Title;
end;

procedure TEmployee.Show;
var
  S: string[25];
begin
  S := GetName;
  Write(S, ' ':30 - Length(S));
  S := GetTitle;
  Write(S, ' ':30 - Length(S));
  Writeln(GetPayAmount:10:2);
end;

{ THourly }
constructor THourly.Init(AName, ATitle: shortString; ARate: Real; ATime: Integer);
begin
  inherited Init(AName, ATitle, ARate);
  Time := ATime;
end;

function THourly.GetPayAmount: Real;
var
  OverTime: Integer;
begin
  Overtime := Time - OvertimeThreshold;
  if Overtime > 0 then
    GetPayAmount := RoundPay(OvertimeThreshold * Rate +
      OverTime * OvertimeFactor * Rate)
  else
    GetPayAmount := RoundPay(Time * Rate);
end;

function THourly.GetTime: Integer;
begin
  GetTime := Time;
end;


{ TSalaried }
function TSalaried.GetPayAmount: Real;
begin
  GetPayAmount := RoundPay(Rate / PayPeriods);
end;


{ TCommissioned }
constructor TCommissioned.Init(AName, ATitle: shortString; ARate, ACommission, ASalesAmount: Real);
begin
  inherited Init(AName, ATitle, ARate);
  Commission := ACommission;
  SalesAmount := ASalesAmount;
end;

function TCommissioned.GetPayAmount: Real;
begin
  GetPayAmount := RoundPay(inherited GetPayAmount + Commission * SalesAmount);
end;

end.
