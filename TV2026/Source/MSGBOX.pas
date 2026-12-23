{*******************************************************}
{                                                       }
{       Turbo Pascal Version 7.0                        }
{       Turbo Vision Unit                               }
{                                                       }
{       Copyright (c) 1992 Borland International        }
{                                                       }
{*******************************************************}

unit MSGBOX;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, Drivers, Views, Dialogs;

const
  { Message box classes }
  mfWarning     = $0000;
  mfError       = $0001;
  mfInformation = $0002;
  mfConfirmation = $0003;
  mfInsertInApp = $0080;

  { Message box button flags }
  mfYesButton    = $0100;
  mfNoButton     = $0200;
  mfOKButton     = $0400;
  mfCancelButton = $0800;
  mfYesNoCancel  = mfYesButton + mfNoButton + mfCancelButton;
  mfOKCancel     = mfOKButton + mfCancelButton;

function MessageBox(const Msg: ShortString; Params: Pointer; AOptions: Word): Word;
function MessageBoxRect(var R: TRect; const Msg: ShortString; Params: Pointer; AOptions: Word): Word;
function InputBox(const Title, ALabel: ShortString; var S: ShortString; Limit: Byte): Word;
function InputBoxRect(var Bounds: TRect; const Title, ALabel: ShortString; var S: ShortString; Limit: Byte): Word;

implementation

uses App;

function MessageBox(const Msg: ShortString; Params: Pointer; AOptions: Word): Word;
var
  R: TRect;
begin
  R.Assign(0, 0, 40, 11);
  if (AOptions and mfInsertInApp) = 0 then
    R.Move((Desktop.Size.X - R.B.X) div 2, (Desktop.Size.Y - R.B.Y) div 2)
  else
    R.Move((Application.Size.X - R.B.X) div 2, (Application.Size.Y - R.B.Y) div 2);

  Result := MessageBoxRect(R, Msg, Params, AOptions);
end;

function MessageBoxRect(var R: TRect; const Msg: ShortString; Params: Pointer; AOptions: Word): Word;
const
  ButtonName: array[0..3] of string[6] = ('~Y~es', '~N~o', 'O~K~', 'Cancel');
  Commands: array[0..3] of Word = (cmYes, cmNo, cmOK, cmCancel);
  Titles: array[0..3] of string[11] = ('Warning', 'Error', 'Information', 'Confirm');
var
  I, X, ButtonCount: Integer;
  Dialog: TDialog;
  Control: TView;
  ButtonList: array[0..4] of TView;
  S: ShortString;
begin
  { Instanciación moderna de la clase TDialog en el Heap }
  Dialog := TDialog.Init(R, Titles[AOptions and $3]);
  try
    R.Assign(3, 2, Dialog.Size.X - 2, Dialog.Size.Y - 3);

    { Extraemos los parámetros secuenciales usando tu rutina de Drivers.pas }
    if Params = nil then
      S := Msg
    else
      FormatStr(S, Msg, Params^);

    Control := TStaticText.Init(R, S);
    Dialog.Insert(Control);

    X := -2;
    ButtonCount := 0;
    for I := 0 to 3 do
    begin
      if (AOptions and ($0100 shl I)) <> 0 then
      begin
        R.Assign(0, 0, 10, 2);
        Control := TButton.Init(R, ButtonName[I], Commands[I], bfNormal);
        Inc(X, Control.Size.X + 2);
        ButtonList[ButtonCount] := Control;
        Inc(ButtonCount);
      end;
    end;

    X := (Dialog.Size.X - X) shr 1;
    for I := 0 to ButtonCount - 1 do
    begin
      Control := ButtonList[I];
      Dialog.Insert(Control);
      Control.MoveTo(X, Dialog.Size.Y - 3);
      Inc(X, Control.Size.X + 2);
    end;

    Dialog.SelectNext(False);

    if (AOptions and mfInsertInApp) = 0 then
      Result := Desktop.ExecView(Dialog)
    else
      Result := Application.ExecView(Dialog);

  finally
    Dialog.Done;
  end;
end;

function InputBox(const Title, ALabel: ShortString; var S: ShortString; Limit: Byte): Word;
var
  R: TRect;
begin
  R.Assign(0, 0, 60, 8);
  R.Move((Desktop.Size.X - R.B.X) div 2, (Desktop.Size.Y - R.B.Y) div 2);
  Result := InputBoxRect(R, Title, ALabel, S, Limit);
end;

function InputBoxRect(var Bounds: TRect; const Title, ALabel: ShortString; var S: ShortString; Limit: Byte): Word;
var
  Dialog: TDialog;
  Control: TView;
  R: TRect;
  C: Word;
begin
  Dialog := TDialog.Init(Bounds, Title);
  try
    R.Assign(4 + CStrLen(ALabel), 2, Dialog.Size.X - 3, 3);
    Control := TInputLine.Init(R, Limit);
    Dialog.Insert(Control);

    R.Assign(2, 2, 3 + CStrLen(ALabel), 3);
    Dialog.Insert(TLabel.Init(R, ALabel, Control));

    R.Assign(Dialog.Size.X - 24, Dialog.Size.Y - 4, Dialog.Size.X - 14, Dialog.Size.Y - 2);
    Dialog.Insert(TButton.Init(R, 'O~K~', cmOk, bfDefault));

    Inc(R.A.X, 12); Inc(R.B.X, 12);
    Dialog.Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));

    Dialog.SelectNext(False);
    Dialog.SetData(S);

    C := Desktop.ExecView(Dialog);
    if C <> cmCancel then
      Dialog.GetData(S);

    Result := C;
  finally
    Dialog.Done; { Liberación de la ventana de diálogo }
  end;
end;


end.





