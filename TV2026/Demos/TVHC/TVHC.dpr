
{************************************************}
{                                                }
{   Turbo Vision Demo                            }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

{===== TVHC version 1.1 ================================================}
{  Turbo Vision help file compiler documentation.                       }
{=======================================================================}
{                                                                       }
{    Refer to DEMOHELP.TXT for an example of a help source file.        }
{                                                                       }
{    This program takes a help script and produces a help file (.HLP)   }
{    and a help context file (.PAS).  The format for the help file is   }
{    very simple.  Each context is given a symbolic name (i.e FileOpen) }
{    which is then put in the context file (i.e. hcFileOpen).  The text }
{    following the topic line is put into the help file.  Since the     }
{    help file can be resized, some of the text will need to be wrapped }
{    to fit into the window.  If a line of text is flush left with      }
{    no preceeding white space, the line will be wrapped.  All adjacent }
{    wrappable lines are wrapped as a paragraph.  If a line begins with }
{    a space it will not be wrapped. For example, the following is a    }
{    help topic for a File|Open menu item.                              }
{                                                                       }
{       |.topic FileOpen                                                }
{       |  File|Open                                                    }
{       |  ---------                                                    }
{       |This menu item will bring up a dialog...                       }
{                                                                       }
{    The "File|Open" will not be wrapped with the "----" line since     }
{    they both begin with a space, but the "This menu..." line will     }
{    be wrapped.                                                        }
{      The syntax for a ".topic" line is:                               }
{                                                                       }
{        .topic symbol[=number][, symbol[=number][...]]                 }
{                                                                       }
{    Note a topic can have multiple symbols that define it so that one  }
{    topic can be used by multiple contexts.  The number is optional    }
{    and will be the value of the hcXXX context in the context file     }
{    Once a number is assigned all following topic symbols will be      }
{    assigned numbers in sequence.  For example,                        }
{                                                                       }
{       .topic FileOpen=3, OpenFile, FFileOpen                          }
{                                                                       }
{    will produce the follwing help context number definitions,         }
{                                                                       }
{        hcFileOpen  = 3;                                               }
{        hcOpenFile  = 4;                                               }
{        hcFFileOpen = 5;                                               }
{                                                                       }
{    Cross references can be imbedded in the text of a help topic which }
{    allows the user to quickly access related topics.  The format for  }
{    a cross reference is as follows,                                   }
{                                                                       }
(*        {text[:alias]}                                               *)
{                                                                       }
{    The text in the brackets is highlighted by the help viewer.  This  }
{    text can be selected by the user and will take the user to the     }
{    topic by the name of the text.  Sometimes the text will not be     }
{    the same as a topic symbol.  In this case you can use the optional }
{    alias syntax.  The symbol you wish to use is placed after the text }
{    after a ':'. The following is a paragraph of text using cross      }
{    references,                                                        }
{                                                                       }
(*      |The {file open dialog:FileOpen} allows you specify which      *)
{       |file you wish to view.  If it also allow you to navigate       }
{       |directories.  To change to a given directory use the           }
(*      |{change directory dialog:ChDir}.                              *)
{                                                                       }
{    The user can tab or use the mouse to select more information about }
{    the "file open dialog" or the "change directory dialog". The help  }
{    compiler handles forward references so a topic need not be defined }
{    before it is referenced.  If a topic is referenced but not         }
{    defined, the compiler will give a warning but will still create a  }
{    useable help file.  If the undefined reference is used, a message  }
{    ("No help available...") will appear in the help window.           }
{=======================================================================}

program TVHC;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  System.AnsiStrings,
  Memory,
  Drivers,
  Objects,
  HelpFile;

{ If you get a FILE NOT FOUND error when compiling this program
  from a DOS IDE, change to the \BP\EXAMPLES\DOS\TVDEMO directory
  (use File|Change dir).

  This will enable the compiler to find all of the units used by
  this program.
}

{======================= File Management ===============================}


{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

procedure Error(Text: shortString); forward;

type
  TBuiltInContext = packed record
    Text: PansiChar;
    Number: DWORD;
  end;

  PFixUp = ^TFixUp;
  TFixUp = packed record
    Pos: LongInt;        // 4 bytes planos para el offset del Stream
    Next: PFixUp;        // Puntero de salto (4 u 8 bytes según Win32/64)
  end;

  PReference = ^TReference;
  TReference = packed record
    Topic: PString;          // Puntero al nombre del tópico (ShortString)
    Resolved: Boolean;       // Flag de control de resolución
    Value: DWORD;             // El ID numérico real del contexto (hcXXXX)
    FixUpList: PFixUp;       // La lista enlazada de posiciones pendientes
  end;

  PCrossRefNode = ^TCrossRefNode;
  TCrossRefNode = packed record
    Topic: PString;
    Offset: Integer;
    Length: Byte;
    Next: PCrossRefNode;
  end;


  TProtectedStream = class;
  TRefTable = class;
  TTopicDefinition = class;

  PProtectedStream = TProtectedStream;
  PRefTable = TRefTable;
  PTopicDefinition = TTopicDefinition;


  TProtectedStream = class(TBufStream)
    FileName: FNameStr;
    Mode: Word;
    constructor Init(AFileName: FNameStr; AMode, Size: Word); reintroduce;
    destructor Done; override;
    procedure Error(Code, Info: Integer); override;
  end;

{====================== Topic Reference Management =====================}

  TRefTable = class(TSortedCollection)
    function Compare(Key1, Key2: Pointer): Integer; override;
    procedure FreeItem(Item: Pointer); override;
    function GetReference(var Topic: shortString): PReference;
    function KeyOf(Item: Pointer): Pointer; override;
  end;

{----- TopicDefinition -------------------------------------------------}
  TTopicDefinition = class(TVObject)
    Topic: PString;
    Value: DWORD;
    Next: PTopicDefinition;
    constructor Init(var ATopic: shortString; AValue: DWORD); reintroduce;
    destructor Done; override;
  end;


{ A list of all the help contexts defined in APP }
const
  BuiltInContextTable: array[0..21] of TBuiltInContext = (
    (Text: 'Cascade';   Number: $FF21),
    (Text: 'ChangeDir'; Number: $FF06),
    (Text: 'Clear';     Number: $FF14),
    (Text: 'Close';     Number: $FF27),
    (Text: 'CloseAll';  Number: $FF22),
    (Text: 'Copy';      Number: $FF12),
    (Text: 'Cut';       Number: $FF11),
    (Text: 'DosShell';  Number: $FF07),
    (Text: 'Dragging';  Number: 1),
    (Text: 'Exit';      Number: $FF08),
    (Text: 'New';       Number: $FF01),
    (Text: 'Next';      Number: $FF25),
    (Text: 'Open';      Number: $FF02),
    (Text: 'Paste';     Number: $FF13),
    (Text: 'Prev';      Number: $FF26),
    (Text: 'Resize';    Number: $FF23),
    (Text: 'Save';      Number: $FF03),
    (Text: 'SaveAll';   Number: $FF05),
    (Text: 'SaveAs';    Number: $FF04),
    (Text: 'Tile';      Number: $FF20),
    (Text: 'Undo';      Number: $FF10),
    (Text: 'Zoom';      Number: $FF24)
    );

  HelpStrm: PProtectedStream = nil;
  RefTable: PRefTable = nil;
  CommandChar = '.';
  BufferSize = 4096;


var
  Buffer: array[0..BufferSize-1] of Byte;
  Ofs: Integer;
  XRefs: PCrossRefNode;
  TextName, HelpName, SymbName: PathStr;
  TextStrm, SymbStrm: PProtectedStream;


constructor TProtectedStream.Init(AFileName: FNameStr; AMode, Size: Word);
begin
  inherited Init(AFileName, AMode, Size);
  FileName := AFileName;
  Mode := AMode;
end;

destructor TProtectedStream.Done;
var
  F: File;
begin
  inherited Done;
  if (Mode = stCreate) and ((Status <> stOk) or (ExitCode <> 0)) then
  begin
    AssignFile(F, String(FileName));
    Erase(F);
  end;
end;

procedure TProtectedStream.Error(Code, Info: Integer);
begin
  case Code of
    stError:
      begin
        TVHC.Error('Error encountered in file ' + FileName);
      end;
    stInitError:
      begin
        if Mode = stCreate then
          TVHC.Error('Could not create ' + FileName)
        else
          TVHC.Error('Could not find ' + FileName);
      end;
    stReadError:
      begin
        Status := Code; {EOF is "ok"}
      end;
    stWriteError:
      begin
        TVHC.Error('Disk full encountered writting file '+ FileName);
      end
  else
      TVHC.Error('Internal error.');
  end;
end;

{----- UpStr(Str) ------------------------------------------------------}
{  Returns a string with Str uppercased.				}
{-----------------------------------------------------------------------}

function UpStr(Str: shortString): shortString;
var
  I: Integer;
begin
  for I := 1 to Length(Str) do
    Str[I] := UpCase(Str[I]);
  UpStr := Str;
end;

{----- ReplaceExt(FileName, NExt, Force) -------------------------------}
{  Replace the extension of the given file with the given extension.    }
{  If the an extension already exists Force indicates if it should be   }
{  replaced anyway.                                                     }
{-----------------------------------------------------------------------}

function ReplaceExt(FileName: PathStr; NExt: ExtStr; Force: Boolean):
  PathStr;
var
  Dir: DirStr;
  Name: FNameStr;
  Ext: ExtStr;
begin
  FileName := UpStr(FileName);
  Drivers.FSplit(FileName, Dir, Name, Ext);
  if Force or (Ext = '') then
  begin
    if Dir <> '' then
      Result := Dir + '\' + Name + NExt
    else
      Result := Name + NExt
  end
  else
    Result := FileName;
end;

{----- FExist(FileName) ------------------------------------------------}
{  Returns true if the file exists false otherwise.                     }
{-----------------------------------------------------------------------}

function FExists(FileName: PathStr): Boolean;
var
  F: File;
  L: Word;
begin
  L := 0;
  AssignFile(F, String(FileName));
  {$I-}
    Reset(F);
  {$I+}
  if IOREsult = 0 then
  begin
    L := System.FileSize(F);
    CloseFIle(F);
  end;
  Result := (IOResult = 0) and (L > 0);
  if not Result then
    Result := System.SysUtils.FileExists(String(FileName), True);
end;

{======================== Line Management ==============================}

{----- GetLine(S) ------------------------------------------------------}
{  Return the next line out of the stream.                              }
{-----------------------------------------------------------------------}

const
  Line: shortString = '';
  LineInBuffer: Boolean = False;
  Count: Integer = 0;

function GetLine(var S: TStream): shortString;
var
  C, I: Byte;
begin
  if S.Status <> stOk then
  begin
    Result := #26;
    Exit;
  end;
  if not LineInBuffer then
  begin
    Line := '';
    C := 0;
    I := 0;
    while (Line[I] <> #13) and (I < 254) and (S.Status = stOk) do
    begin
      Inc(I);
      S.Read(Line[I], 1);
      if CONVERT_STRINGS_TO_OEMPAGE then
      begin
        if I > 0 then
          Line[I] := ansiToOEMPAGE(Line[I]);
      end;
    end;
    Dec(I);
    S.Read(C, 1); { Skip #10 }
    Line[0] := ansiChar(I);
  end;
  Inc(Count);

  { Return a blank line if the line is a comment }
  if Line[1] = ';' then Line[0] := #0;

  Result := Line;
  LineInBuffer := False;
end;

{----- UnGetLine(S) ----------------------------------------------------}
{  Return given line into the stream.                                   }
{-----------------------------------------------------------------------}

procedure UnGetLine(S: shortString);
begin
  Line := S;
  LineInBuffer := True;
  Dec(Count);
end;

{========================= Error routines ==============================}

{----- PrntMsg(Text) ---------------------------------------------------}
{  Used by Error and Warning to print the message.                      }
{-----------------------------------------------------------------------}

procedure PrntMsg(Pref: shortString; Text: shortString);
const
  Blank: String[1] = '';
var
  S: shortString;
  L: array[0..3] of NativeInt;
begin
  L[0] := NativeInt(@Pref);
  if HelpStrm <> nil then
    L[1] := NativeInt(@HelpStrm.FileName)
  else
    L[1] := NativeInt(@Blank);
  L[3] := NativeInt(@Text);
  if Count = 0 then
    Count := stError;
  L[2] := Count;
  FormatStr(S, '%s: %s(%d): %s'#13#10, L);
  PrintStr(S);
end;

{----- Error(Text) -----------------------------------------------------}
{  Used to indicate an error.  Terminates the program                   }
{-----------------------------------------------------------------------}

procedure Error(Text: shortString);
begin
  PrntMsg('Error', Text);
  GotoXY(1, WhereY+1);
  PrintStr('Press ENTER (ESC) TO EXIT');
  WaitKey([#13, #27]);
  Halt(1);
end;

{----- Warning(Text) ---------------------------------------------------}
{  Used to indicate an warning.                                         }
{-----------------------------------------------------------------------}

procedure Warning(Text: shortString);
begin
  PrntMsg('Warning', Text);
end;

{================ Built-in help context number managment ===============}


function IsBuiltInContext(Text: shortString; var Number: DWORD): Boolean;
var
  Hi, Lo, Mid, Cmp: Integer;
begin
  { Convert Text into a #0 terminted PChar }
  Inc(Text[0]);
  Text[Length(Text)] := #0;

  Hi := High(BuiltInContextTable);
  Lo := Low(BuiltInContextTable);
  while Lo <= Hi do
  begin
    Mid := (Hi + Lo) div 2;
    Cmp := System.AnsiStrings.StrComp(@Text[1], BuiltInContextTable[Mid].Text);
    if Cmp > 0 then
      Lo := Mid + 1
    else if Cmp < 0 then
      Hi := Mid - 1
    else
    begin
      Number := BuiltInContextTable[Mid].Number;
      Result := True;
      Exit;
    end;
  end;
  Result := False;
end;

procedure DisposeFixUps(P: PFixUp);
var
  Q: PFixUp;
begin
  while P <> nil do
  begin
    Q := P^.Next;
    Memory.DisposeBuffer(Pointer(P));
    P := Q;
  end;
end;

{----- TRefTable -------------------------------------------------------}
{  TRefTable is a collection of PReference's used as a symbol table.    }
{  If the topic has not been seen, a forward reference is inserted and  }
{  a fix-up list is started.  When the topic is seen all forward        }
{  references are resolved.  If the topic has been seen already the     }
{  value it has is used.                                                }
{-----------------------------------------------------------------------}

function TRefTable.Compare(Key1, Key2: Pointer): Integer;
var
  K1,K2: shortString;
begin
  K1 := UpStr(PString(Key1)^);
  K2 := UpStr(PString(Key2)^);
  if K1 > K2 then
    Result := 1
  else if K1 < K2 then
    Result := -1
  else
    Result := 0;
end;

procedure TRefTable.FreeItem(Item: Pointer);
var
  Ref: PReference absolute Item;
  //P, Q: PFixUp;
begin
  if not Ref^.Resolved then
    DisposeFixUps(Ref^.FixUpList);
  DisposeStr(Ref^.Topic);
  Memory.DisposeBuffer(Pointer(Ref));
end;

function TRefTable.GetReference(var Topic: shortString): PReference;
var
  Ref: PReference;
  I: Integer;
begin
  if Search(@Topic, I) then
    Ref := At(I)
  else begin
    Memory.NewBuffer(Pointer(Ref), SizeoF(TReference));
    Ref^.Topic := NewStr(Topic);
    Ref^.Resolved := False;
    Ref^.FixUpList := nil;
    Insert(Ref);
  end;
  Result := Ref;
end;

function TRefTable.KeyOf(Item: Pointer): Pointer;
begin
  Result := PReference(Item)^.Topic;
end;

{----- InitRefTable ----------------------------------------------------}
{  Make sure the reference table is initialized.                        }
{-----------------------------------------------------------------------}

procedure InitRefTable;
begin
  if RefTable = nil then
    RefTable := TRefTable.Init(5,5);
end;

{----- RecordReference -------------------------------------------------}
{  Record a reference to a topic to the given stream.  This routine     }
{  handles forward references.                                          }
{-----------------------------------------------------------------------}

procedure RecordReference(var Topic: shortString; var S: TStream);
var
  I: Integer;
  Ref: PReference;
  FixUp: PFixUp;
begin
  InitRefTable;
  Ref := RefTable.GetReference(Topic);
  if Ref^.Resolved then
    S.Write(Ref^.Value, SizeOf(DWORD))
  else begin
    Memory.NewBuffer(Pointer(FixUp), SizeOf(TFixUp));
    FixUp^.Pos := S.GetPos;
    I := -1;
    S.Write(I, SizeOf(Integer));
    FixUp^.Next := Ref^.FixUpList;
    Ref^.FixUpList := FixUp;
  end;
end;

{----- ResolveReference ------------------------------------------------}
{  Resolve a reference to a topic to the given stream.  This routine    }
{  handles forward references.                                          }
{-----------------------------------------------------------------------}

procedure ResolveReference(var Topic: shortString; Value: DWORD; var S: TStream);
var
  Ref: PReference;

  procedure DoFixUps(P: PFixUp);
  var
    Pos: LongInt;
  begin
    Pos := S.GetPos;
    while P <> nil do
    begin
      S.Seek(P^.Pos);
      S.Write(Value, SizeOf(DWORD));
      P := P^.Next;
    end;
    S.Seek(Pos);
  end;

begin
  InitRefTable;
  Ref := RefTable.GetReference(Topic);
  if Ref^.Resolved then
    Error('Redefinition of ' + Ref^.Topic^)
  else begin
    DoFixUps(Ref^.FixUpList);
    DisposeFixUps(Ref^.FixUpList);
    Ref^.Resolved := True;
    Ref^.Value := Value;
  end;
end;

{======================== Help file parser =============================}

{----- GetWord ---------------------------------------------------------}
{   Extract the next word from the given line at offset I.              }
{-----------------------------------------------------------------------}

function GetWord(var Line: shortString; var I: Integer): shortString;
var
  J: Integer;
const
  WordChars : TCAnsi = ['A'..'Z','a'..'z','0'..'9','_'];

  procedure SkipWhite;
  begin
    while (I <= Length(Line)) and (Line[I] = ' ') or (Line[I] = #8) do
      Inc(I);
  end;

  procedure SkipToNonWord;
  begin
    while (I <= Length(Line)) and (Line[I] in WordChars) do
      Inc(I);
  end;

begin
  SkipWhite;
  J := I;
  if J > Length(Line) then
    Result := ''
  else begin
    Inc(I);
    if Line[J] in WordChars then
      SkipToNonWord;
    Result := Copy(Line, J, I - J);
  end;
end;

{----- TopicDefinition -------------------------------------------------}
{  Extracts the next topic definition from the given line at I.         }
{-----------------------------------------------------------------------}

constructor TTopicDefinition.Init(var ATopic: shortString; AValue: DWORD);
begin
  Topic := NewStr(ATopic);
  Value := AValue;
  Next := nil;
end;

destructor TTopicDefinition.Done;
begin
  DisposeStr(Topic);
  if Next <> nil then
    Next.Done;
  inherited Done;
end;

function TopicDefinition(var Line: shortString; var I: Integer): PTopicDefinition;
const
  HelpCounter: DWORD = 2; {1 is hcDragging}
var
  J,K: Integer;
  //TopicDef: PTopicDefinition;
  //Value: Word;
  Topic, W: shortString;
  HelpNumber: DWORD;
begin
  Topic := GetWord(Line, I);
  if Topic = '' then
  begin
    Error('Expected topic definition');
    Result := nil;
  end
  else begin
    J := I;
    W := GetWord(Line, J);
    if W = '=' then
    begin
      I := J;
      W := GetWord(Line, I);
      Val(String(W), J, K);
      if K <> 0 then
        Error('Expected numeric')
      else begin
        HelpCounter := J;
        HelpNumber := J;
      end
    end
    else if not IsBuiltInContext(Topic, HelpNumber) then
    begin
      Inc(HelpCounter);
      HelpNumber := HelpCounter;
    end;
    Result := TTopicDefinition.Init(Topic, HelpNumber);
  end;
end;

{----- TopicDefinitionList----------------------------------------------}
{  Extracts a list of topic definitions from the given line at I.       }
{-----------------------------------------------------------------------}

function TopicDefinitionList(var Line: shortString; var I: Integer): PTopicDefinition;
var
  J: Integer;
  W: shortString;
  TopicList, P: PTopicDefinition;
begin
  J := I;
  TopicList := nil;
  repeat
    I := J;
    P := TopicDefinition(Line, I);
    if P = nil then
    begin
      if TopicList <> nil then
        TopicList.Done;
      Result := nil;
      Exit;
    end;
    P.Next := TopicList;
    TopicList := P;
    J := I;
    W := GetWord(Line, J);
  until W <> ',';
  Result := TopicList;
end;

{----- TopicHeader -----------------------------------------------------}
{  Parse a the Topic header                                             }
{-----------------------------------------------------------------------}

function TopicHeader(var Line: shortString): PTopicDefinition;
var
  I : Integer;
  W: shortString;
  //TopicDef: PTopicDefinition;
begin
  I := 1;
  W := GetWord(Line, I);
  if W <> CommandChar then
  begin
    Result := nil;
    Exit;
  end;
  W := UpStr(GetWord(Line, I));
  if W = 'TOPIC' then
    Result := TopicDefinitionList(Line, I)
  else begin
    Error('TOPIC expected');
    Result := nil;
  end;
end;

function ReadParagraph(var TextFile: TStream; var XRefs: PCrossRefNode; var Offset: Integer): PParagraph;
var
  Line: shortString;
  State: (Undefined, Wrapping, NotWrapping);
  P: PParagraph;

  procedure CopyToBuffer(var Line: shortString; Wrapping: Boolean); assembler;
  var
    DSSI, ESDI  : TSegOfs;
    AAX : TDWord;
    ACX : DWord;
  begin
    AAX  := nullTDWord;                   // PUSH DS / CLD
    ACX  := 0;                            // PUSH DS / POP ES
    ESDI := TSegOfs(@Buffer);             // MOV DI,OFFSET Buffer /
    INC(ESDI.Addr, Ofs);                  // ADD DI,Ofs

    DSSI := TSegOfs(@Line);               // LDS SI,Line
    AAX.DWordLo.WordLo := PByte(DSSI)^;   // LODSB
    INC(DSSI.Addr, 1);

    AAX.DWordLo.WordHi := 0;              // XOR AH,AH
    Ofs := Ofs + Integer(AAX);            // ADD ES:Ofs,AX

    XCHG(DWORD(AAX), ACX);                // XCHG AX,CX
    while ACX <> 0 do                     // REP MOVSB
    begin
      PAnsiChar(ESDI)^ := PAnsiChar(DSSI)^;
      INC(ESDI.Addr, 1);
      INC(DSSI.Addr, 1);
      DEC(ACX);
    end;
    AAX.DWordLo.WordLo := 0;              // XOR  AL,AL

       //Only add a #13, line terminator, if not
       //currently wrapping the text. Otherwise
       //add a ' '.
    if not Wrapping then                  // TEST Wrapping,1 / JE @@1
    begin

    end
    else begin
      AAX.DWordLo.WordLo := ORD(' ')-13;  // MOV AL,' '-13
    end;
    INC(AAX.DWordLo.WordLo, 13);        // @@1: ADD AL,13
    PByte(ESDI)^ := AAX.DWordLo.WordLo;   // @@2: STOSB
    INC(ESDI.Addr);
    INC(Ofs);                             // POP DS / INC Ofs
  end;

  procedure AddToBuffer(var Line: shortString; Wrapping: Boolean);
  begin
    if Length(Line) + Ofs > BufferSize - 1 then
      Error('Topic too large.')
    else
      CopyToBuffer(Line, Wrapping);
  end;

  procedure ScanForCrossRefs(var Line: shortString);
  var
    I, BegPos, EndPos, Alias: Integer;
  const
    BegXRef = '{';
    EndXRef = '}';
    AliasCh = ':';

    procedure AddXRef(XRef: shortString; Offset: Integer; Length: Byte);
    var
      P: PCrossRefNode;
      PP: ^PCrossRefNode;
    begin
      Memory.NewBuffer(Pointer(P), SizeOf(TCrossRefNode));
      P^.Topic := NewStr(XRef);
      P^.Offset := Offset;
      P^.Length := Length;
      P^.Next := nil;
      PP := @XRefs;
      while PP^ <> nil do
        PP := @PP^^.Next;
      PP^ := P;
    end;

    procedure ReplaceSpacesWithFF(var Line: shortString; Start: Integer; Length: Byte);
    var
      I: Integer;
    begin
      for I := Start to Start + Length do
        if Line[I] = ' ' then
          Line[I] := #$FF;
    end;

  begin
    I := 1;
    repeat
      BegPos := Pos(shortString(BegXRef), Copy(Line, I, 255));
      if BegPos = 0 then
        I := 0
      else begin
        Inc(I, BegPos);
        if Line[I] = BegXRef then
        begin
          Delete(Line, I, 1);
          Inc(I);
        end
        else begin
          EndPos := Pos(shortString(EndXRef), Copy(Line, I, 255));
          if EndPos = 0 then
          begin
            Error('Unterminated topic reference.');
            Inc(I);
          end
          else begin
            Alias := Pos(shortString(AliasCh), Copy(Line, I, 255));
            if (Alias = 0) or (Alias > EndPos) then
              AddXRef(Copy(Line, I, EndPos - 1), Offset + Ofs + I - 1, EndPos - 1)
            else begin
              AddXRef(Copy(Line, I + Alias, EndPos - Alias - 1),
                Offset + Ofs + I - 1, Alias - 1);
              Delete(Line, I + Alias - 1, EndPos - Alias);
              EndPos := Alias;
            end;
            ReplaceSpacesWithFF(Line, I, EndPos-1);
            Delete(Line, I + EndPos - 1, 1);
            Delete(Line, I - 1, 1);
            Inc(I, EndPos - 2);
          end;
        end;
      end;
    until I = 0;
  end;

  function IsEndParagraph: Boolean;
  begin
    Result :=
       (Line = '') or
       (Line[1] = CommandChar) or
       (Line = #26) or
       ((Line[1] =  ' ') and (State = Wrapping)) or
       ((Line[1] <> ' ') and (State = NotWrapping));
  end;

begin
  Ofs := 0;
  //ReadParagraph := nil;
  State := Undefined;
  Line := GetLine(TextFile);
  while Line = '' do
  begin
    AddToBuffer(Line, State = Wrapping);
    Line := GetLine(TextFile);
  end;

  if IsEndParagraph then
  begin
    Result := nil;
    UnGetLine(Line);
    Exit;
  end;
  while not IsEndParagraph do
  begin
    if State = Undefined then
    begin
      if Line[1] = ' ' then
        State := NotWrapping
      else
        State := Wrapping;
    end;
    ScanForCrossRefs(Line);
    AddToBuffer(Line, State = Wrapping);
    Line := GetLine(TextFile);
  end;
  UnGetLine(Line);
  Memory.NewBuffer(Pointer(P), SizeOf(P^) + Ofs);
  P^.Size := Ofs;
  P^.Wrap := State = Wrapping;
  Move(Buffer, P^.Text, Ofs);
  Inc(Offset, Ofs);
  Result := P;
end;

{----- ReadTopic -------------------------------------------------------}
{ Read a topic from the source file and write it to the help file       }
{-----------------------------------------------------------------------}

procedure HandleCrossRefs(var S: TStream; XRefValue: Integer);
var
  P: PCrossRefNode;
begin
  P := XRefs;
  while XRefValue > 1 do
  begin
    if P <> nil then P := P^.Next;
    Dec(XRefValue);
  end;
  if P <> nil then
    RecordReference(P^.Topic^, S);
end;

procedure ReadTopic(var TextFile: TStream; var HelpFile: THelpFile);
var
  Line: shortString;
  P: PParagraph;
  Topic: PHelpTopic;
  TopicDef: PTopicDefinition;
  I, J, Offset: Integer;
  Ref: TCrossRef;
  RefNode: PCrossRefNode;

  procedure SkipBlankLines(var S: TStream);
  var
    Line: shortString;
  begin
    Line := '';
    while Line = '' do
      Line := GetLine(S);
    UnGetLine(Line);
  end;

  function XRefCount: Integer;
  var
    I: Integer;
    P: PCrossRefNode;
  begin
    I := 0;
    P := XRefs;
    while P <> nil do
    begin
      Inc(I);
      P := P^.Next;
    end;
    Result := I;
  end;

  procedure DisposeXRefs(P: PCrossRefNode);
  var
    Q: PCrossRefNode;
  begin
    while P <> nil do
    begin
      Q := P;
      P := P^.Next;
      if Q^.Topic <> nil then
        DisposeStr(Q^.Topic);
      Memory.DisposeBuffer(Pointer(Q));
    end;
  end;

  procedure RecordTopicDefinitions(P: PTopicDefinition);
  begin
    while P <> nil do
    begin
      ResolveReference(P.Topic^, P.Value, HelpFile.Stream);
      HelpFile.RecordPositionInIndex(P.Value);
      P := P.Next;
    end;
  end;

begin
  { Get Screen command }
  SkipBlankLines(TextFile);
  Line := GetLine(TextFile);

  TopicDef := TopicHeader(Line);

  Topic := THelpTopic.Init;

  { Read paragraphs }
  XRefs := nil;
  Offset := 0;
  P := ReadParagraph(TextFile, XRefs, Offset);
  while P <> nil do
  begin
    Topic.AddParagraph(P);
    P := ReadParagraph(TextFile, XRefs, Offset);
  end;

  I := XRefCount;
  Topic.SetNumCrossRefs(I);
  RefNode := XRefs;
  for J := 1 to I do
  begin
    Ref.Ref := J;
    Ref.Offset := RefNode^.Offset;
    Ref.Length := RefNode^.Length;
    Topic.SetCrossRef(J, Ref);
    RefNode := RefNode^.Next;
  end;

  RecordTopicDefinitions(TopicDef);

  CrossRefHandler := @HandleCrossRefs;
  HelpFile.PutTopic(Topic);

  if Topic <> nil then
    Topic.Done;
  if TopicDef <> nil then
    TopicDef.Done;
  DisposeXRefs(XRefs);

  SkipBlankLines(TextFile);
end;

{----- WriteSymbFile ---------------------------------------------------}
{ Write the .PAS file containing all screen titles as constants.        }
{-----------------------------------------------------------------------}
  procedure DoWriteSymbol(P: PReference; DataTest: Pointer);
  var
    L: array[0..1] of NativeInt;
    Line: shortString;
    I: DWORD;
    SymbFile : TProtectedStream;
  begin
    SymbFile := TProtectedStream(DataTest^);
    if (P^.Resolved) then
    begin
      if not IsBuiltInContext(P^.Topic^, I) then
      begin
        L[0] := NativeInt(P^.Topic);
        L[1] := P^.Value;
        FormatStr(Line, '  hc%-20s = %d;'#13#10, L);
        SymbFile.Write(Line[1], Length(Line));
      end
    end
    else
      Warning('Unresolved forward reference "' + P^.Topic^ + '"');
  end;


procedure WriteSymbFile(var SymbFile: TProtectedStream);
const
  HeaderText0 = '{Generated by TVHC 32/64-bit Compiler - Turbo Vision 2026}'#13#10#13#10;
  HeaderText1 = 'unit ';
  HeaderText2 = ';'#13#10 + #13#10 + 'interface'#13#10 + #13#10 + 'const'#13#10 +
                #13#10;
  FooterText =  #13#10 + 'implementation'#13#10 + #13#10 + 'end.'#13#10;
  Header0: array[1..Length(HeaderText0)] of ansiChar = HeaderText0;
  Header1: array[1..Length(HeaderText1)] of ansiChar = HeaderText1;
  Header2: array[1..Length(HeaderText2)] of ansiChar = HeaderText2;
  Footer: array[1..Length(FooterText)] of ansiChar = FooterText;
var
  //I, Count: Integer;
  Dir: DirStr;
  Name: FNameStr;
  Ext: ExtStr;
begin
  SymbFile.Write(Header0, SizeOf(Header0));
  SymbFile.Write(Header1, SizeOf(Header1));
  FSplit(SymbFile.FileName, Dir, Name, Ext);
  SymbFile.Write(Name[1], Length(Name));
  SymbFile.Write(Header2, SizeOf(Header2));

  RefTable.ForEach(@DoWriteSymbol, @SymbFile);

  SymbFile.Write(Footer, SizeOf(Footer));
end;

 {----- ProcessText -----------------------------------------------------}
{ Compile the given stream, and output a help file.                     }
{-----------------------------------------------------------------------}

procedure ProcessText(var TextFile, HelpFile, SymbFile: TProtectedStream);
var
  HelpRez: THelpFile;
  I : Integer;
begin
  HelpRez:= THelpFile.Init(HelpFile);
  I := 0;
  while TextFile.Status = stOk do
  begin
    if I = 54 then
      I := I;
    ReadTopic(TStream(TextFile), HelpRez);
    Inc(I);
  end;
  WriteSymbFile(SymbFile);
  HelpRez.Done;
end;

{========================== Program Block ==========================}
procedure ExitClean;
var
  sExit : shortString;
begin
  { Print a message if an out of memory error encountered }
  if ExitCode = 201 then
  begin
    GotoXY(1, Drivers.WhereY + 1);
    Drivers.PrintStr('Error: Out of memory.');
    ErrorAddr := nil;
    ExitCode := 1;
  end;
  Str(ExitCode:4, sExit);

  { Clean up files }
  TextStrm.Done;
  SymbStrm.Done;

  GotoXY(1, Drivers.WhereY + 1);
  PrntMsg('Compile terminated', 'generated. ExitCode: '+sExit);
  GotoXY(1, Drivers.WhereY + 1);
  Drivers.PrintStr('Press ENTER OR EScape to exit...');
  DRIVERS.WaitKey([#13, #27]);
end;

procedure InitBanner;
var
  aPlat : TTVPlatform;
  sMsg : shortString;
begin
  { Banner messages }
  aPlat := GetTVPlatform;
  sMsg := 'Help Compiler  Version 1.1 ';
  if not isWin16 then
  begin
    if aPlat = TV_WIN64 then
      sMsg := sMsg + '64-Bits '
    else
      sMsg := sMsg + '32-Bits ';
  end
  else begin
    sMsg := sMsg + '16-Bits ';
  end;
  sMsg := sMsg + 'Copyright (c) 1992 - 2026 Borland International.'#13#10;


  GotoXY(1, 0);
  PrintStr(sMsg);
  if ParamCount < 1 then
  begin
    GotoXY(1, 2);
    PrintStr(
      #13#10 +
      '  Syntax:  TVHC <Help text>[.TXT] [<Help file>[.HLP] [<Symbol file>[.PAS]]'#13#10 +
      #13#10+
      '     Help text   = Help file source'#13#10 +
      '     Help file   = Compiled help file'#13#10 +
      '     Symbol file = A Pascal file containing all the screen names as CONST''s'#13#10);

      PrintStr('PRESS ENTER OE ESCape to exit...');
      DRIVERS.WaitKey([#13, #27]);
    Halt(0);
  end;
end;

procedure InitCompile;
begin
  { Calculate file names }
  TextName := ReplaceExt(shortString(ParamStr(1)), '.TXT', False);
  if not FExists(TextName) then
    Error('File "' + TextName + '" not found.');
  if ParamCount >= 2 then
    HelpName := ReplaceExt(shortString(ParamStr(2)), '.HLP', False)
  else
    HelpName := ReplaceExt(TextName, '.HLP',  True);
  if ParamCount >= 3 then
    SymbName := ReplaceExt(shortString(ParamStr(3)), '.PAS', False)
  else
    SymbName := ReplaceExt(HelpName, '.PAS', True);

  ExitProc := @ExitClean;

  //RegisterHelpFile;

  TextStrm := TProtectedStream.Init(TextName, stOpenRead, 1024);
  SymbStrm := TProtectedStream.Init(SymbName, stCreate,   1024);
  HelpStrm := TProtectedStream.Init(HelpName, stCreate, 1024);
  ProcessText(TextStrm, HelpStrm, SymbStrm);
end;

{'..\..\examples\resources\DEMOHELP.TXT'}

begin
  //isWin16 := True;
  CONVERT_STRINGS_TO_OEMPAGE := False;
  try
    InitVideo;
    try
      InitBanner;
    finally
      InitCompile;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
