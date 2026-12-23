program TestValidateForm;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  objects,
  DRIVERS,
  MEMORY,
  VIEWS,
  APP,
  DIALOGS,
  VALIDATE,
  HISTLIST,
  MENUS,
  MSGBOX,
  COLORTXT;

const
  cmOpenForm        = 1001;
  cmVerifyForm      = 1002;
  cmOpenColorTxtDlg = 1003;

type
  TValidateApp = class(TApplication)
  public
    constructor Init;
    procedure InitMenuBar; override;
    procedure HandleEvent(var Event: TEvent); override;
    procedure DoValidationDialog;
    procedure DoColorTxtDialog;
  end;

  PDataRecord = ^TDataRecord;
  TDataRecord = packed record
    Code: String[10];
    Age: String[3];
    Phone: String[14];
  end;

var
  DataRecord: PDataRecord = nil;


{ TValidateApp }

constructor TValidateApp.Init;
begin
  inherited Init;
end;

procedure TValidateApp.InitMenuBar;
var
  R: TRect;
begin
  GetExtent(R);
  R.B.Y := R.A.Y + 1;
  MenuBar := TMenuBar.Init(R, NewMenu(
    NewSubMenu('~F~orms', hcNoContext, NewMenu(
      NewItem('~P~ersonnel Record...', 'F2', kbF2, cmOpenForm, hcNoContext,
      NewItem('~C~olor text viewer...', 'F2', kbF2, cmOpenColorTxtDlg, hcNoContext,
      NewItem('~E~xit', 'Alt-X', kbAltX, cmQuit, hcNoContext, nil)))),
    nil)
  ));
end;

procedure TValidateApp.DoValidationDialog;
var
  D: PDialog;
  R: TRect;
  InputCode: PInputLine;
  InputAge: PInputLine;
  InputPhone: PInputLine;

  FilterVal: PFilterValidator;
  RangeVal: PRangeValidator;
  PictureVal: PPXPictureValidator;
  sAux : shortString;
  pTV : TTVPlatform;
  L : NativeInt;
begin
  GetExtent(R);
  R.Assign(10, 3, 70, 19);
  D := TDialog.Init(R, 'Validated Personnel Record');
  if D = nil then Exit;
  D.Options := D.Options or ofCentered;

  R.Assign(25, 3, 45, 4);
  InputCode := TInputLine.Init(R, 10);
  FilterVal := TFilterValidator.Init(['A'..'Z']);
  InputCode.Validator := FilterVal; //Filter link
  D.Insert(InputCode);

  R.Assign(2, 3, 24, 4);
  D.Insert(TLabel.Init(R, '~C~ode (UPPERCASE only):', InputCode));

  R.Assign(25, 6, 35, 7);
  InputAge := TInputLine.Init(R, 3);
  RangeVal := TRangeValidator.Init(18, 65);
  InputAge.Validator := RangeVal;
  D.Insert(InputAge);

  R.Assign(2, 6, 24, 7);
  D.Insert(TLabel.Init(R, '~A~ge (Range 18–65):', InputAge));

  R.Assign(25, 9, 50, 10);
  InputPhone := TInputLine.Init(R, 14);
  PictureVal := TPXPictureValidator.Init('(###)####-&', True);
  InputPhone.Validator := PictureVal;
  D.Insert(InputPhone);

  R.Assign(2, 9, 24, 10);
  D.Insert(TLabel.Init(R, '~P~hone num.(###)####-&:', InputPhone));

  R.Assign(18, 12, 32, 14);
  D.Insert(TButton.Init(R, '~S~ave', cmOK, bfDefault));

  R.Assign(36, 12, 50, 14);
  D.Insert(TButton.Init(R, 'Cancel', cmCancel, bfNormal));

  if DataRecord = nil then
  begin
    Memory.NewBuffer(Pointer(DataRecord), SizeOf(TDataRecord));
    DataRecord^.Code := 'STAF';
    DataRecord^.Age := '30';
    DataRecord^.Phone := '';
  end;

  if Application.ExecuteDialog(D, DataRecord) <> cmCancel then
  begin
    pTV := GetTVPlatform;
    case pTV of
      TV_WIN32:   sAux := ' <WIN32> ';
      TV_WIN64:   sAux := ' <WIN64> ';
    else
      sAux := ' <UNKNOWN> ';
    end;
    L := NativeInt(@sAux);;

    MessageBox('Data validated in %s:'#13#10 +
               'Code: ' + DataRecord^.Code + #13#10 +
               'Age: ' + DataRecord^.Age + #13#10 +
               'Phone: ' + DataRecord^.Phone,
               @L, mfOKButton or mfInformation);
  end;
end;

procedure TValidateApp.DoColorTxtDialog;
var
  D: PDialog;
  R: TRect;
  TxtVerde, TxtRojoCentrado, TxtMultiLinea: PColoredText;
begin
  R.Assign(10, 3, 70, 19);
  D := TDialog.Init(R, 'TColoredText Rendering Test');
  if D = nil then Exit;
  D.Options := D.Options or ofCentered;
  // --------------------------------------------------------------------------
  // CASE 1: Standard text with forced attribute (Bright green on  black)
  // Attribute: $0A -> Background 0 (Black), Text A (Light green)  // --------------------------------------------------------------------------
  R.Assign(3, 2, 57, 3);
  TxtVerde := TColoredText.Init(R, 'Forced text in light green, without using a palette.', $0A);
  D.Insert(TxtVerde);

  // --------------------------------------------------------------------------
  // CASE 2: Centered text with internal directive (#3) and Red/White attribute
  // Attribute: $4F -> Background 4 (Red), Text F (Bright white)  // --------------------------------------------------------------------------
  R.Assign(3, 5, 57, 6);
  // Adding #3 at the beginning activates the 'Center := True' flag in your COLORTXT Draw method.
  // Adding #5 at the beginning activates the 'Right := True' flag in your COLORTXT Draw method.
  TxtRojoCentrado := TColoredText.Init(R, #3'CENTERED ALERT TEXT IN RED', $4F);
  D.Insert(TxtRojoCentrado);

  // --------------------------------------------------------------------------
  // CASE 3: Multiline Text Block with physical line breaks (#13) and Yellow/Blue Attribute
  // Attribute: $1E -> Background 1 (Blue), Text E (Bright Yellow)  // --------------------------------------------------------------------------
  R.Assign(3, 8, 57, 12);
  TxtMultiLinea := TColoredText.Init(R,
  'Line 1: Adapted block of text.'#13 +
  'Line 2: Processing sequential line breaks.'#13 +
  #3'Line 3: Sub-line centered within the block.'#13 +
  #5'Line 4: End of AlignRight audit.', $1E);
  D.Insert(TxtMultiLinea);

  // --------------------------------------------------------------------------
  // STANDARD MODAL CLOSE BUTTON
  // --------------------------------------------------------------------------
  R.Assign(23, 13, 37, 15);
  D.Insert(TButton.Init(R, '~C~lose', cmOK, bfDefault));
  // We launch the dialog in a modal manner on the Desktop.
  Application.ExecuteDialog(D, nil);
end;

procedure TValidateApp.HandleEvent(var Event: TEvent);
begin
  inherited HandleEvent(Event);
  if Event.What = evCommand then
  begin
    case Event.Command of
      cmOpenForm:
      begin
        DoValidationDialog;
        ClearEvent(Event);
      end;
    cmOpenColorTxtDlg:
      begin
        DoColorTxtDialog;
        ClearEvent(Event);
      end;
    end;
  end;
end;

var
  App: TValidateApp;


begin
  try
    App := TValidateApp.Init;
    try
      App.Run;
    finally
      App.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
