{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit Colors;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

procedure SelectNewColors;

implementation

uses Memory, Drivers, Objects, Views, Dialogs, StdDlg, App, Equ,
  MsgBox;

const
  cmPreview = 100;

const
  PaletteMask : shortString = '*.PAL';

type
  TColorDialog = class;

  PColorDialog = TColorDialog;

  TColorDialog = class(TFileDialog)
    NewPalette: PPalette;
    SavePalette: PPalette;
    constructor Init(AWildCard: TWildStr; const ATitle,
      InputName: shortString; AOptions: Word; HistoryId: Byte); reintroduce;
    destructor Done; override;
    procedure HandleEvent(var Event: TEvent); override;
    function LoadPalette(const PathFile : FNameStr): Boolean;
    function Valid(Command: Word): Boolean; override;
  end;


{ TColorDialog }
constructor TColorDialog.Init(AWildCard: TWildStr; const ATitle,
  InputName: shortString; AOptions: Word; HistoryId: Byte);
var
  R: TRect;
begin
  inherited Init(AWildCard, ATitle, InputName, AOptions, HistoryId);
  SavePalette := PPalette(objects.NewStr(PString(Application.GetPalette)^, False));
  NewPalette  := nil;
  R.Assign(35,10,46,12);
  Insert(TButton.Init(R, 'Pre~v~iew', cmPreview, bfNormal));
  SelectNext(False);
end;

destructor TColorDialog.Done;
begin
  objects.DisposeStr(PString(SavePalette));
  objects.DisposeStr(PString(NewPalette));
  inherited Done;
end;

{ Loads the specified palette into the NewPalette variable }
function TColorDialog.LoadPalette(const PathFile : FNameStr): Boolean;
var
  PalSize: int64;
  //Name   : FNameStr;
  Buff   : Pointer;
  AMsg, S: shortString;
  ActPal : PString;
  L      : Byte;
begin
  Buff := PString(FileToBuffer(PathFile, PalSize, AMsg));

  Result := Buff <> nil;
  if not Result then
  begin
    AMsg := AMsg + ' -> ' + 'Unable to load ' + PathFile;
    MessageBox(AMsg, nil, mfError + mfOKButton);
  end
  else begin
    ActPal     := PString(Application.GetPalette);

    Move(Buff^, S[1], PalSize);
    L := TQWORD(PalSize).qLO.DWordLo.WordLo;

    S[0] := ansichar(L);

    NewPalette := PPalette(objects.NewStr(S, False));
    Move(NewPalette^[1], ActPal^[1], L);
  end;
  Application.ReDraw;
end;

procedure TColorDialog.HandleEvent(var Event: TEvent);
var
  PathFile : FNameStr;
begin
  if (Event.What = evCommand) and ((Event.Command = cmPreview) or
    (Event.Command = cmOK)) then
  begin
    GetFileName(PathFile);
    if isFValid(PathFile, PaletteMask) then
      LoadPalette(PathFile);
  end;
  inherited HandleEvent(Event);
end;

function TColorDialog.Valid(Command: Word): Boolean;
var
  ActPal : PString;
  PathFile : FNameStr;
begin
  Result := inherited Valid(Command);
  if Command = cmFileOpen then
  begin
    GetFileName(PathFile);
    Result := isFValid(PathFile, PaletteMask);
    if Result then
      LoadPalette(PathFile);
  end
  else if Command = cmCancel then
  begin
    ActPal     := PString(Application.GetPalette);
    Move(SavePalette^, ActPal^, Length(SavePalette^) + 1);
    Application.ReDraw;
  end;
end;

procedure SelectNewColors;
var
  D: PColorDialog;
begin
  D := TColorDialog.Init(PaletteMask, 'Select Color', '~P~alette Name',
    fdOpenButton, 100);
  Application.ExecuteDialog(D, nil);
end;

end.
