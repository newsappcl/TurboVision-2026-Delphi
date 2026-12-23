unit WSStrmRegs;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Objects, TVForm, WSMenus, WSStatusLine, WSForms, WSControls, WSStringMaker;

const
  RTVForm: TStreamRec = (
    ObjType: 110;
    VmtLink: 0;
    Load: @TTVForm.Load;
    Store: @TTVForm.Store;
    Next: nil);

  RWSBackground: TStreamRec = (
    ObjType: 111;
    VmtLink: 0;
    Load: @TWSBackground.Load;
    Store: @TWSBackground.Store;
    Next: nil);

  RWSStatusLine:  TStreamRec = (
    ObjType: 112;
    VmtLink: 0;
    Load: @TWSStatusLine.Load;
    Store: @TWSStatusLine.Store;
    Next: nil);

  RWSMenuBar:   TStreamRec = (
    ObjType: 113;
    VmtLink: 0;
    Load: @TWSMenuBar.Load;
    Store: @TWSMenuBar.Store;
    Next: nil);


  RWSMenuItem: TStreamRec = (
    ObjType: 120;
    VmtLink: 0;
    Load: @TWSMenuItem.Load;
    Store: @TWSMenuItem.Store;
    Next: nil);

  RRangeValidatorConstMenu: TStreamRec = (
    ObjType: 121;
    VmtLink: 0;
    Load: @TRangeValidatorConstMenu.Load;
    Store: @TRangeValidatorConstMenu.Store;
    Next: nil);

  RWSStLineItem: TStreamRec = (
    ObjType: 122;
    VmtLink: 0;
    Load: @TWSStLineItem.Load;
    Store: @TWSStLineItem.Store;
    Next: nil);

  RWSFormsDat: TStreamRec = (
    ObjType: 123;
    VmtLink: 0;
    Load: @TWSFormsDat.Load;
    Store: @TWSFormsDat.Store;
    Next: nil);

  RWSFormCntlDat:  TStreamRec = (
    ObjType: 124;
    VmtLink: 0;
    Load: @TWSFormCntlDat.Load;
    Store: @TWSFormCntlDat.Store;
    Next: nil);

  RWSFormDesign:  TStreamRec = (
    ObjType: 125;
    VmtLink: 0;
    Load: @TWSFormDesign.Load;
    Store: @TWSFormDesign.Store;
    Next: nil);

  RWSDataParams:  TStreamRec = (
    ObjType: 126;
    VmtLink: 0;
    Load: @TWSDataParams.Load;
    Store: @TWSDataParams.Store;
    Next: nil);

  RWSDatStrMaker:  TStreamRec = (
    ObjType: 127;
    VmtLink: 0;
    Load: @TWSDatStrMaker.Load;
    Store: @TWSDatStrMaker.Store;
    Next: nil);

  RWSButton: TStreamRec = (
    ObjType: 140;
    VmtLink: 0;
    Load: @TWSButton.Load;
    Store: @TWSButton.Store;
    Next: nil);

  RWSInputLine: TStreamRec = (
    ObjType: 141;
    VmtLink: 0;
    Load: @TWSInputLine.Load;
    Store: @TWSInputLine.Store;
    Next: nil);

  RWSLabel: TStreamRec = (
    ObjType: 142;
    VmtLink: 0;
    Load: @TWSLabel.Load;
    Store: @TWSLabel.Store;
    Next: nil);

  RWSStaticTxt: TStreamRec = (
    ObjType: 143;
    VmtLink: 0;
    Load: @TWSStaticTxt.Load;
    Store: @TWSStaticTxt.Store;
    Next: nil);

  RWSColoredTxt: TStreamRec = (
    ObjType: 144;
    VmtLink: 0;
    Load: @TWSColoredTxt.Load;
    Store: @TWSColoredTxt.Store;
    Next: nil);

  RWSParamTxt: TStreamRec = (
    ObjType: 145;
    VmtLink: 0;
    Load: @TWSParamTxt.Load;
    Store: @TWSParamTxt.Store;
    Next: nil);

  RWSHistory: TStreamRec = (
    ObjType: 146;
    VmtLink: 0;
    Load: @TWSHistory.Load;
    Store: @TWSHistory.Store;
    Next: nil);

  RWSBarGauge: TStreamRec = (
    ObjType: 147;
    VmtLink: 0;
    Load: @TWSBarGauge.Load;
    Store: @TWSBarGauge.Store;
    Next: nil);

  RWSRadioButtons: TStreamRec = (
    ObjType: 148;
    VmtLink: 0;
    Load: @TWSRadioButtons.Load;
    Store: @TWSRadioButtons.Store;
    Next: nil);

  RWSCheckBoxes: TStreamRec = (
    ObjType: 149;
    VmtLink: 0;
    Load: @TWSCheckBoxes.Load;
    Store: @TWSCheckBoxes.Store;
    Next: nil);

  RWSMultiCheck: TStreamRec = (
    ObjType: 150;
    VmtLink: 0;
    Load: @TWSMultiCheck.Load;
    Store: @TWSMultiCheck.Store;
    Next: nil);

  RWSMemo: TStreamRec = (
    ObjType: 151;
    VmtLink: 0;
    Load: @TWSMemo.Load;
    Store: @TWSMemo.Store;
    Next: nil);

  RWSListBox: TStreamRec = (
    ObjType: 152;
    VmtLink: 0;
    Load: @TWSListBox.Load;
    Store: @TWSListBox.Store;
    Next: nil);

  RWSTerminal: TStreamRec = (
    ObjType: 153;
    VmtLink: 0;
    Load: @TWSTerminal.Load;
    Store: @TWSTerminal.Store;
    Next: nil);

  RWSOutLine: TStreamRec = (
    ObjType: 154;
    VmtLink: 0;
    Load: @TWSOutLine.Load;
    Store: @TWSOutLine.Store;
    Next: nil);

  RWSColorSel: TStreamRec = (
    ObjType: 155;
    VmtLink: 0;
    Load: @TWSColorSel.Load;
    Store: @TWSColorSel.Store;
    Next: nil);



implementation

procedure WSRegisters;
begin
  RTVForm.VmtLink                  := NativeInt(TTVForm);
  RWSBackground.VmtLink            := NativeInt(TWSBackground);
  RWSStatusLine.VmtLink            := NativeInt(TWSStatusLine);
  RWSMenuBar.VmtLink               := NativeInt(TWSMenuBar);
  RWSMenuItem.VmtLink              := NativeInt(TWSMenuItem);
  RRangeValidatorConstMenu.VmtLink := NativeInt(TRangeValidatorConstMenu);
  RWSStLineItem.VmtLink            := NativeInt(TWSStLineItem);
  RWSFormsDat.VmtLink              := NativeInt(TWSFormsDat);
  RWSFormCntlDat.VmtLink           := NativeInt(TWSFormCntlDat);
  RWSFormDesign.VmtLink            := NativeInt(TWSFormDesign);
  RWSDataParams.VmtLink            := NativeInt(TWSDataParams);
  RWSDatStrMaker.VmtLink           := NativeInt(TWSDatStrMaker);

  RWSButton.VmtLink                := NativeInt(TWSButton);
  RWSInputLine.VmtLink             := NativeInt(TWSInputLine);
  RWSLabel.VmtLink                 := NativeInt(TWSLabel);
  RWSStaticTxt.VmtLink             := NativeInt(TWSStaticTxt);
  RWSColoredTxt.VmtLink            := NativeInt(TWSColoredTxt);
  RWSParamTxt.VmtLink              := NativeInt(TWSParamTxt);
  RWSHistory.VmtLink               := NativeInt(TWSHistory);
  RWSBarGauge.VmtLink              := NativeInt(TWSBarGauge);
  RWSRadioButtons.VmtLink          := NativeInt(TWSRadioButtons);
  RWSCheckBoxes.VmtLink            := NativeInt(TWSCheckBoxes);
  RWSMultiCheck.VmtLink            := NativeInt(TWSMultiCheck);
  RWSMemo.VmtLink                  := NativeInt(TWSMemo);
  RWSListBox.VmtLink               := NativeInt(TWSListBox);
  RWSTerminal.VmtLink              := NativeInt(TWSTerminal);
  RWSOutLine.VmtLink               := NativeInt(TWSOutLine);
  RWSColorSel.VmtLink              := NativeInt(TWSColorSel);

  RegisterType(RTVForm);
  RegisterType(RWSBackground);
  RegisterType(RWSStatusLine);
  RegisterType(RWSMenuBar);
  RegisterType(RWSMenuItem);
  RegisterType(RRangeValidatorConstMenu);
  RegisterType(RWSStLineItem);
  RegisterType(RWSFormsDat);
  RegisterType(RWSFormCntlDat);
  RegisterType(RWSFormDesign);
  RegisterType(RWSDataParams);
  RegisterType(RWSDatStrMaker);

  RegisterType(RWSButton);
  RegisterType(RWSInputLine);
  RegisterType(RWSLabel);
  RegisterType(RWSStaticTxt);
  RegisterType(RWSColoredTxt);
  RegisterType(RWSParamTxt);
  RegisterType(RWSHistory);
  RegisterType(RWSBarGauge);
  RegisterType(RWSRadioButtons);
  RegisterType(RWSCheckBoxes);
  RegisterType(RWSMultiCheck);
  RegisterType(RWSMemo);
  RegisterType(RWSListBox);
  RegisterType(RWSTerminal);
  RegisterType(RWSOutLine);
  RegisterType(RWSColorSel);
end;

initialization
  WSRegisters;


end.
