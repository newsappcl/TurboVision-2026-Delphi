{************************************************}
{                                                }
{   Turbo Vision 2.0 Demo                        }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

program collect3;

{$APPTYPE CONSOLE}

{$R 'collect3.res' 'resources\collect3.rc'}

uses
  System.SysUtils,
  objects,
  DRIVERS,
  MEMORY;

const
  FileToRead = 'TestOldReadme.txt';

{ ********************************** }
{ ***********  Iterator  *********** }
{ ********************************** }

{ Given the entire collection, use the ForEach
  iterator to traverse and print all the words. }

  procedure PrintWord(P : PString);
  begin
    Writeln(P^);
  end;

procedure Print(C: PCollection);

{ Must be a local, far procedure. Receives one collection
  element at a time--a pointer to a string--to print. }

begin { Print }
  Writeln;
  Writeln;
  C.ForEach(@PrintWord, nil);        { Call PrintWord, without data testing}
end;

{ ********************************** }
{ **********    Globals    ********* }
{ ********************************** }

{ Abort the program and give a message }

procedure Abort(Msg: shortString);
begin
  Writeln;
  Writeln(Msg);
  Writeln('Program aborting');
  Halt(1);
end;

{ Given an open text file, read it and return the next word }

function GetWord(var F : Text) : shortString;
var
  S : shortString;
  C : AnsiChar;
begin
  S := '';
  C := #0;
  while not Eof(F) and not (UpCase(C) in ['A'..'Z']) do
    Read(F, C);
  if Eof(F) and (UpCase(C) in ['A'..'Z']) then
    S := C
  else
    while (UpCase(C) in ['A'..'Z']) and not Eof(F) do
    begin
      S := S + C;
      Read(F, C);
    end;
  GetWord := S;
end;

function SaveCollection(ACollection : PCollection; AFileName : FNameStr) : Boolean;
var
  AStrm : PDosStream;
begin
  Result := False;
  if (ACollection <> nil) and (AFileName <> '') then
  begin
    AStrm := TDosStream.Init(AFileName, stCreate);
    if AStrm.Status = 0 then
    begin
      AStrm.Put(ACollection);
      Result := True;
    end;
    AStrm.Done;
  end;
end;

function LoadCollection(AFileName : FNameStr) : PCollection;
var
  AStrm : PDosStream;
begin
  Result := nil;
  if (AFileName <> '') then
  begin
    AStrm := PDosStream.Init(AFileName, stOpenRead);
    if AStrm.Status = 0 then
      Result := PCollection(AStrm.Get);
    AStrm.Done;
  end;
end;


{ ********************************** }
{ **********  Main Program ********* }
{ ********************************** }

var
  WordList: PCollection;
  bkpWordList: PCollection;
  WordFile: Text;
  WordFileName: string[80];
  WordRead: shortString;


begin
  try
    { Initialize collection to hold 10 elements first, then grow by 5's }
    WordList := TStringCollection.Init(10, 5);
    if LowMemory then
      Abort('Out of memory');

    { Open file of words }
    if ParamCount = 1 then
      WordFileName := shortString(ParamStr(1))
    else begin
      SaveEmbeddedFileFromResource('FText', FileToRead);
      WordFileName := FileToRead;
    end;
    AssignFile(WordFile, String(WordFileName));
    {$I-}
      Reset(WordFile);
    {$I+}
    if IOResult <> 0 then
      Abort('Cannot find file "' + WordFileName + '"');

    { Read each word into the collection }
    repeat
      WordRead := GetWord(WordFile);
      if WordRead <> '' then
        WordList.Insert(NewStr(WordRead));
      if LowMemory then
        Abort('Out of memory');
    until WordRead = '';
    Close(WordFile);

    { Display collection contents }
    Print(WordList);

    Writeln;
    Writeln;

    {save list}
    if SaveCollection(WordList, 'WordList') then
    begin
      Writeln('The word list was recorded.....');
      Writeln;
      Writeln;
      bkpWordList := LoadCollection('WordList');
      Writeln;
      if bkpWordList <> nil then
      begin
        Writeln('Printing word list backup...');
        Print(WordList);
        bkpWordList.Done;
      end
      else begin
        Writeln('Backup word list could not be loaded...');
      end;
    end
    else begin
      Writeln('Word list could not be saved...');
    end;


    { Delete collection }
    WordList.Done;
    Write('Press Enter to exit...');
    Readln;

  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
