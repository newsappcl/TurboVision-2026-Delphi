unit WSDefs;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses DRIVERS, objects;

const
  CountPairKey         = 156;
  CountPairReservedCmd =  92;
  CountPairReservedHC  =  23;
  CountCntlForm        =  17;
  CountParamText       = 128;
  CountCmdBroadCast    =  14;

type
  TStrKeys = String[32];
  TcmName  = String[24];
  thcName  = String[24];
  TStrAnsi = String[4];

//Do not modify the TChildsForm enumerator.
//If you add new controls, they must be placed at the end, after "chd_reserved".
  TChildsForm = (chd_BarGauge, chd_Button, chd_CheckBoxes, chd_ColoredText,
                 chd_History, chd_InputLine, chd_Label, chd_ListBox,
                 chd_Memo, chd_MultiCheckBoxes, chd_Outline,
                 chd_ParamText, chd_RadioButtons, chd_StaticText,
                 chd_Terminal, chd_reserved, chd_ColorSelector);

  TConstcmhcFrom = (from_menu, from_stline, from_windlg, from_cntl, from_nothing);

  TFormType = (ft_dialog, ft_window);

  TWSParamType = (wsdt_ansichar, wsdt_pstring, wsdt_dec, wsdt_hex);

  PPairKey = ^TPairKey;
  TPairKey = packed record
    KeyStr  : TStrKeys;
    KeyCode : Word;
  end;
  TPairArray = array of TPairKey;

  TPairCntlForm = record
    KeyStr  : TStrKeys;
    KeyCode : TChildsForm;
  end;

  TDimCntls = record
    Id  : TChildsForm;
    Min : TPoint;
    Max : TPoint;
  end;

  TNativeArray = array[0..CountParamText-1] of NativeInt;
  //TNativeArray = array of NativeInt;


  TAPairKey         = array[0..CountPairKey-1]         of TPairKey;
  TAReservedCmdCode = array[0..CountPairReservedCmd-1] of TPairKey;
  TAReservedHCCode  = array[0..CountPairReservedHC-1]  of TPairKey;
  TACntlsForm       = array[0..CountCntlForm-1]        of TPairCntlForm;
  TADimCntls        = array[0..CountCntlForm-1]        of TDimCntls;
  TDefCommandEvent  = array[0..2] of shortString;
  TDefCommand       = array[0..4] of shortString;
  TDefCmdBroadcast  = array[0..CountCmdBroadCast-1] of shortString;



const
  TVWSProjFolder    = 'TVWSProj';
  TVWSTemplateDPR   = 'TVTemplate.dpr';
  TVWSTemplateDPROJ = 'TVTemplate.dproj';
  TVWSIcon          = 'Turbo.ico';
  TVWSGlobals       = 'TVTemplate.Globals.pas';
  TVWSOwnerPAS      = 'TVTemplate.Owner.pas';

  cmOwner      = 1023;
  cmWSQuit     = cmOwner + 1;
  cmEditProj   = cmWSQuit + 1;
  cmAddMenuBar = cmEditProj + 1;
  cmAddStLine  = cmAddMenuBar + 1;
  cmAddGadGets = cmAddStLine + 1;
  cmNewWindow  = cmAddGadGets + 1;
  cmAddHScroll = cmNewWindow + 1;
  cmAddMenu    = cmAddHScroll + 1;
  cmAddLineMenu= cmAddMenu + 1;
  cmDeleteMenu = cmAddLineMenu + 1;
  cmEditMenu   = cmDeleteMenu + 1;

  cmAddDefStLine = cmEditMenu + 1;
  cmAddKeyStLine = cmAddDefStLine + 1;
  cmEditStLine   = cmAddKeyStLine + 1;
  cmDelStLine    = cmEditStLine + 1;
  cmSelMenuStLine= cmDelStLine + 1;
  cmSelectedMenu = cmSelMenuStLine + 1;
  cmDataTransf   = cmSelectedMenu + 1;
  cmWSForms      = cmDataTransf + 1;
  cmWSPalette    = cmWSForms + 1;
  cmWSStrMaker   = cmWSPalette + 1;
  cmWSControls   = cmWSStrMaker + 1;
  cmNewForm      = cmWSControls +1;
  cmEditForm     = cmNewForm + 1;
  cmDelForm      = cmEditForm + 1;
  cmOpenForm     = cmDelForm + 1;
  cmInsForm      = cmOpenForm + 1;
  cmFreeForm     = cmInsForm + 1;
  cmBeginSave    = cmFreeForm + 1;
  cmEndSave      = cmBeginSave + 1;
  cmClosing      = cmEndSave + 1;
  cmCntlDropped  = cmClosing + 1;
  cmCommonChg    = cmCntlDropped + 1;
  cmFormFocused  = cmCommonChg + 1;
  cmReloadForms  = cmFormFocused + 1;
  cmSetupView    = cmReloadForms + 1;
  cmRestoreChild = cmSetupView + 1;
  cmCntlsToLink  = cmRestoreChild + 1;
  cmCntlChanged  = cmCntlsToLink + 1;
  cmGetCntrlName = cmCntlChanged + 1;
  cmPropChild    = cmGetCntrlName + 1;
  cmDelChild     = cmPropChild + 1;
  cmControlCmd   = cmDelChild + 1;
  cmAddParam     = cmControlCmd + 1;
  cmDelParam     = cmAddParam + 1;
  cmPressRadioBut= cmDelParam + 1;
  cmEditParam    = cmPressRadioBut + 1;
  cmGetCntlType  = cmEditParam + 1;
  cmAddHist      = cmGetCntlType + 1;
  cmEditHist     = cmAddHist + 1;
  cmDelHist      = cmEditHist + 1;
  cmAddItem      = cmDelHist + 1;
  cmInsertItem   = cmAddItem + 1;
  cmEditItem     = cmInsertItem + 1;
  cmDeleteItem   = cmEditItem + 1;
  cmBoundsTVForm = cmDeleteItem + 1;

  cmCompileProj  = cmBoundsTVForm + 1;
  cmGetFormName  = cmCompileProj + 1;
  cmGetTVRName   = cmGetFormName + 1;
  cmGetFormType  = cmGetTVRName + 1;


  hcWSQuit        = cmWSQuit;
  hcEditProj      = cmEditProj;
  hcAddMenuBar    = cmAddMenuBar;
  hcAddStLine     = cmAddStLine;
  hcAddGadGets    = cmAddGadGets;
  hcNewWindow     = cmNewWindow;
  hcAddHScroll    = cmAddHScroll;
  hcEditStLine    = cmEditStLine;
  hcDelStLine     = cmDelStLine;
  hcSelMenuStLine = cmSelMenuStLine;
  hcWSForms       = cmWSForms;
  hcWSPalette     = cmWSPalette;
  hcWSStrMaker    = cmWSStrMaker;
  hcWSControls    = cmWSControls;
  hcNewForm       = cmNewForm;
  hcEditForm      = cmEditForm;
  hcDelForm       = cmDelForm;
  hcOpenForm      = cmOpenForm;
  hcInsForm       = cmInsForm;
  hcFreeForm      = cmFreeForm;
  hcBeginSave     = cmBeginSave;
  hcEndSave       = cmEndSave;
  hcClosing       = cmClosing;
  hcCntlDropped   = cmCntlDropped;
  hcCommonChg     = cmCommonChg;
  hcFormFocused   = cmFormFocused;
  hcReloadForms   = cmReloadForms;
  hcSetupView     = cmSetupView;
  hcRestoreChiuld = cmRestoreChild;
  hcCntlsToLink   = cmCntlsToLink;
  hcCntlChanged   = cmCntlChanged;
  hcGetCntrlName  = cmGetCntrlName;
  hcPropChild     = cmPropChild;
  hcDelChild      = cmDelChild;
  hcControlCmd    = cmControlCmd;
  hcAddParam      = cmAddParam;
  hcDelParam      = cmDelParam;
  hcPressRadioBut = cmPressRadioBut;
  hcEditParam     = cmEditParam;
  hcGetCntlType   = cmGetCntlType;
  hcAddHist       = cmAddHist;
  hcEditHist      = cmEditHist;
  hcDelHist       = cmDelHist;
  hcAddItem       = cmAddItem;
  hcInsertItem    = cmInsertItem;
  hcEditItem      = cmEditItem;
  hcDeleteItem    = cmDeleteItem;
  hcBoundsTVForm  = cmBoundsTVForm;

  hcCompileProj   = cmCompileProj;
  hcGetFormName   = cmGetFormName;
  hcGetTVRName    = cmGetTVRName;
  hcGetFormType   = cmGetFormType;


  hcAddDefStLine = cmAddDefStLine;
  hcAddKeyStLine = cmAddKeyStLine;

  hcOwner              = cmOwner;
  hcDefContext         = $FE00;
  hcSubDesktop         = hcDefContext + 1;
  hcSubWindow          = hcSubDesktop + 1;
  hcAddWindowComponent = hcSubWindow + 1;

  CPairCntlsForm : TACntlsForm = ((KeyStr : 'BarGauge';        KeyCode : chd_BarGauge),
                                  (KeyStr : 'Button';          KeyCode : chd_Button),
                                  (KeyStr : 'CheckBoxes';      KeyCode : chd_CheckBoxes),
                                  (KeyStr : 'ColoredText';     KeyCode : chd_ColoredText),
                                  (KeyStr : 'History';         KeyCode : chd_History),
                                  (KeyStr : 'InputLine';       KeyCode : chd_InputLine),
                                  (KeyStr : 'Label';           KeyCode : chd_Label),
                                  (KeyStr : 'ListBox';         KeyCode : chd_ListBox),
                                  (KeyStr : 'Memo';            KeyCode : chd_Memo),
                                  (KeyStr : 'MultiCheckBoxes'; KeyCode : chd_MultiCheckBoxes),
                                  (KeyStr : 'Outline';         KeyCode : chd_Outline),
                                  (KeyStr : 'ParamText';       KeyCode : chd_ParamText),
                                  (KeyStr : 'RadioButtons';    KeyCode : chd_RadioButtons),
                                  (KeyStr : 'StaticText';      KeyCode : chd_StaticText),
                                  (KeyStr : 'Terminal';        KeyCode : chd_Terminal),
                                  (KeyStr : '-------------';   KeyCode : chd_reserved),
                                  (KeyStr : 'ColorSelector';   KeyCode : chd_ColorSelector));


{ Pair KEY }
  CPairKey : TAPairKey = ((KeyStr : 'NO KEY'; KeyCode : kbNoKey),
                          (KeyStr : 'ALT+0';      KeyCode : kbAlt0),          //Indx=1
                          (KeyStr : 'ALT+1';      KeyCode : kbAlt1),          //Indx=2
                          (KeyStr : 'ALT+2';      KeyCode : kbAlt2),          //Indx=3
                          (KeyStr : 'ALT+3';      KeyCode : kbAlt3),          //Indx=4
                          (KeyStr : 'ALT+4';      KeyCode : kbAlt4),          //Indx=5
                          (KeyStr : 'ALT+5';      KeyCode : kbAlt5),          //Indx=6
                          (KeyStr : 'ALT+6';      KeyCode : kbAlt6),          //Indx=7
                          (KeyStr : 'ALT+7';      KeyCode : kbAlt7),          //Indx=8
                          (KeyStr : 'ALT+8';      KeyCode : kbAlt8),          //Indx=9
                          (KeyStr : 'ALT+9';      KeyCode : kbAlt9),          //Indx=10
                          (KeyStr : 'ALT+A';      KeyCode : kbAltA),          //Indx=11
                          (KeyStr : 'ALT+B';      KeyCode : kbAltB),          //Indx=12
                          (KeyStr : 'ALT+BACK';   KeyCode : kbAltBack),       //Indx=13
                          (KeyStr : 'ALT+C';      KeyCode : kbAltC),          //Indx=14
                          (KeyStr : 'ALT+D';      KeyCode : kbAltD),          //Indx=15
                          (KeyStr : 'ALT+E';      KeyCode : kbAltE),          //Indx=16
                          (KeyStr : 'ALT+EQUAL';  KeyCode : kbAltEqual),      //Indx=17
                          (KeyStr : 'ALT+F';      KeyCode : kbAltF),          //Indx=18
                          (KeyStr : 'ALT+F1';     KeyCode : kbAltF1),         //Indx=19
                          (KeyStr : 'ALT+F10';    KeyCode : kbAltF10),        //Indx=20
                          (KeyStr : 'ALT+F11';    KeyCode : kbAltF11),        //Indx=21
                          (KeyStr : 'ALT+F12';    KeyCode : kbAltF12),        //Indx=22
                          (KeyStr : 'ALT+F2';     KeyCode : kbAltF2),         //Indx=23
                          (KeyStr : 'ALT+F3';     KeyCode : kbAltF3),         //Indx=24
                          (KeyStr : 'ALT+F4';     KeyCode : kbAltF4),         //Indx=25
                          (KeyStr : 'ALT+F5';     KeyCode : kbAltF5),         //Indx=26
                          (KeyStr : 'ALT+F6';     KeyCode : kbAltF6),         //Indx=27
                          (KeyStr : 'ALT+F7';     KeyCode : kbAltF7),         //Indx=28
                          (KeyStr : 'ALT+F8';     KeyCode : kbAltF8),         //Indx=29
                          (KeyStr : 'ALT+F9';     KeyCode : kbAltF9),         //Indx=30
                          (KeyStr : 'ALT+G';      KeyCode : kbAltG),          //Indx=31
                          (KeyStr : 'ALT+H';      KeyCode : kbAltH),          //Indx=32
                          (KeyStr : 'ALT+I';      KeyCode : kbAltI),          //Indx=33
                          (KeyStr : 'ALT+J';      KeyCode : kbAltJ),          //Indx=34
                          (KeyStr : 'ALT+K';      KeyCode : kbAltK),          //Indx=35
                          (KeyStr : 'ALT+L';      KeyCode : kbAltL),          //Indx=36
                          (KeyStr : 'ALT+M';      KeyCode : kbAltM),          //Indx=37
                          (KeyStr : 'ALT+MINUS';  KeyCode : kbAltMinus),      //Indx=38
                          (KeyStr : 'ALT+N';      KeyCode : kbAltN),          //Indx=39
                          (KeyStr : 'ALT+O';      KeyCode : kbAltO),          //Indx=40
                          (KeyStr : 'ALT+P';      KeyCode : kbAltP),          //Indx=41
                          (KeyStr : 'ALT+Q';      KeyCode : kbAltQ),          //Indx=42
                          (KeyStr : 'ALT+R';      KeyCode : kbAltR),          //Indx=43
                          (KeyStr : 'ALT+S';      KeyCode : kbAltS),          //Indx=44
                          (KeyStr : 'ALT+SPACE';  KeyCode : kbAltSpace),      //Indx=45
                          (KeyStr : 'ALT+T';      KeyCode : kbAltT),          //Indx=46
                          (KeyStr : 'ALT+U';      KeyCode : kbAltU),          //Indx=47
                          (KeyStr : 'ALT+V';      KeyCode : kbAltV),          //Indx=48
                          (KeyStr : 'ALT+W';      KeyCode : kbAltW),          //Indx=49
                          (KeyStr : 'ALT+X';      KeyCode : kbAltX),          //Indx=50
                          (KeyStr : 'ALT+Y';      KeyCode : kbAltY),          //Indx=51
                          (KeyStr : 'ALT+Z';      KeyCode : kbAltZ),          //Indx=52
                          (KeyStr : 'BACK';       KeyCode : kbBack),          //Indx=53
                          (KeyStr : 'CTRL+A';     KeyCode : kbCtrlA),         //Indx=54
                          (KeyStr : 'CTRL+B';     KeyCode : kbCtrlB),         //Indx=55
                          (KeyStr : 'CTRL+BACK';  KeyCode : kbCtrlBack),      //Indx=56
                          (KeyStr : 'CTRL+C';     KeyCode : kbCtrlC),         //Indx=57
                          (KeyStr : 'CTRL+D';     KeyCode : kbCtrlD),         //Indx=58
                          (KeyStr : 'CTRL+DEL';   KeyCode : kbCtrlDel),       //Indx=59
                          (KeyStr : 'CTRL+DOWN';  KeyCode : kbCtrlDown),      //Indx=60
                          (KeyStr : 'CTRL+E';     KeyCode : kbCtrlE),         //Indx=61
                          (KeyStr : 'CTRL+END';   KeyCode : kbCtrlEnd),       //Indx=62
                          (KeyStr : 'CTRL+ENTER'; KeyCode : kbCtrlEnter),     //Indx=63
                          (KeyStr : 'CTRL+F';     KeyCode : kbCtrlF),         //Indx=64
                          (KeyStr : 'CTRL+F1';    KeyCode : kbCtrlF1),        //Indx=65
                          (KeyStr : 'CTRL+F10';   KeyCode : kbCtrlF10),       //Indx=66
                          (KeyStr : 'CTRL+F11';   KeyCode : kbCtrlF11),       //Indx=67
                          (KeyStr : 'CTRL+F12';   KeyCode : kbCtrlF12),       //Indx=68
                          (KeyStr : 'CTRL+F2';    KeyCode : kbCtrlF2),        //Indx=69
                          (KeyStr : 'CTRL+F3';    KeyCode : kbCtrlF3),        //Indx=70
                          (KeyStr : 'CTRL+F4';    KeyCode : kbCtrlF4),        //Indx=71
                          (KeyStr : 'CTRL+F5';    KeyCode : kbCtrlF5),        //Indx=72
                          (KeyStr : 'CTRL+F6';    KeyCode : kbCtrlF6),        //Indx=73
                          (KeyStr : 'CTRL+F7';    KeyCode : kbCtrlF7),        //Indx=74
                          (KeyStr : 'CTRL+F8';    KeyCode : kbCtrlF8),        //Indx=75
                          (KeyStr : 'CTRL+F9';    KeyCode : kbCtrlF9),        //Indx=76
                          (KeyStr : 'CTRL+G';     KeyCode : kbCtrlG),         //Indx=77
                          (KeyStr : 'CTRL+H';     KeyCode : kbCtrlH),         //Indx=78
                          (KeyStr : 'CTRL+HOME';  KeyCode : kbCtrlHome),      //Indx=79
                          (KeyStr : 'CTRL+I';     KeyCode : kbCtrlI),         //Indx=80
                          (KeyStr : 'CTRL+INS';   KeyCode : kbCtrlIns),       //Indx=81
                          (KeyStr : 'CTRL+J';     KeyCode : kbCtrlJ),         //Indx=82
                          (KeyStr : 'CTRL+K';     KeyCode : kbCtrlK),         //Indx=83
                          (KeyStr : 'CTRL+L';     KeyCode : kbCtrlL),         //Indx=84
                          (KeyStr : 'CTRL+LEFT';  KeyCode : kbCtrlLeft),      //Indx=85
                          (KeyStr : 'CTRL+M';     KeyCode : kbCtrlM),         //Indx=86
                          (KeyStr : 'CTRL+N';     KeyCode : kbCtrlN),         //Indx=87
                          (KeyStr : 'CTRL+O';     KeyCode : kbCtrlO),         //Indx=88
                          (KeyStr : 'CTRL+P';     KeyCode : kbCtrlP),         //Indx=89
                          (KeyStr : 'CTRL+PGDN';  KeyCode : kbCtrlPgDn),      //Indx=90
                          (KeyStr : 'CTRL+PGUP';  KeyCode : kbCtrlPgUp),      //Indx=91
                          (KeyStr : 'CTRL+PRTSC'; KeyCode : kbCtrlPrtSc),     //Indx=92
                          (KeyStr : 'CTRL+Q';     KeyCode : kbCtrlQ),         //Indx=93
                          (KeyStr : 'CTRL+R';     KeyCode : kbCtrlR),         //Indx=94
                          (KeyStr : 'CTRL+RIGHT'; KeyCode : kbCtrlRight),     //Indx=95
                          (KeyStr : 'CTRL+S';     KeyCode : kbCtrlS),         //Indx=96
                          (KeyStr : 'CTRL+T';     KeyCode : kbCtrlT),         //Indx=97
                          (KeyStr : 'CTRL+U';     KeyCode : kbCtrlU),         //Indx=98
                          (KeyStr : 'CTRL+UP';    KeyCode : kbCtrlUp),        //Indx=99
                          (KeyStr : 'CTRL+V';     KeyCode : kbCtrlV),         //Indx=100
                          (KeyStr : 'CTRL+W';     KeyCode : kbCtrlW),         //Indx=101
                          (KeyStr : 'CTRL+X';     KeyCode : kbCtrlX),         //Indx=102
                          (KeyStr : 'CTRL+Y';     KeyCode : kbCtrlY),         //Indx=103
                          (KeyStr : 'CTRL+Z';     KeyCode : kbCtrlZ),         //Indx=104
                          (KeyStr : 'DEL';        KeyCode : kbDel),           //Indx=105
                          (KeyStr : 'DOWN';       KeyCode : kbDown),          //Indx=106
                          (KeyStr : 'END';        KeyCode : kbEnd),           //Indx=107
                          (KeyStr : 'ENTER';      KeyCode : kbEnter),         //Indx=108
                          (KeyStr : 'ESC';        KeyCode : kbEsc),           //Indx=109
                          (KeyStr : 'F1';         KeyCode : kbF1),            //Indx=110
                          (KeyStr : 'F10';        KeyCode : kbF10),           //Indx=111
                          (KeyStr : 'F11';        KeyCode : kbF11),           //Indx=112
                          (KeyStr : 'F12';        KeyCode : kbF12),           //Indx=113
                          (KeyStr : 'F2';         KeyCode : kbF2),            //Indx=114
                          (KeyStr : 'F3';         KeyCode : kbF3),            //Indx=115
                          (KeyStr : 'F4';         KeyCode : kbF4),            //Indx=116
                          (KeyStr : 'F5';         KeyCode : kbF5),            //Indx=117
                          (KeyStr : 'F6';         KeyCode : kbF6),            //Indx=118
                          (KeyStr : 'F7';         KeyCode : kbF7),            //Indx=119
                          (KeyStr : 'F8';         KeyCode : kbF8),            //Indx=120
                          (KeyStr : 'F9';         KeyCode : kbF9),            //Indx=121
                          (KeyStr : 'GRAYMINUS';  KeyCode : kbGrayMinus),     //Indx=122
                          (KeyStr : 'GRAYPLUS';   KeyCode : kbGrayPlus),      //Indx=123
                          (KeyStr : 'HOME';       KeyCode : kbHome),          //Indx=124
                          (KeyStr : 'INS';        KeyCode : kbIns),           //Indx=125
                          (KeyStr : 'LEFT';       KeyCode : kbLeft),          //Indx=126
                          (KeyStr : 'PGDN';       KeyCode : kbPgDn),          //Indx=127
                          (KeyStr : 'PGUP';       KeyCode : kbPgUp),          //Indx=128
                          (KeyStr : 'RIGHT';      KeyCode : kbRight),         //Indx=129
                          (KeyStr : 'SHIFT+BACK'; KeyCode : kbShiftBack),     //Indx=130
                          (KeyStr : 'SHIFT+DEL';  KeyCode : kbShiftDel),      //Indx=131
                          (KeyStr : 'SHIFT+DOWN'; KeyCode : kbShiftDown),     //Indx=132
                          (KeyStr : 'SHIFT+END';  KeyCode : kbShiftEnd),      //Indx=133
                          (KeyStr : 'SHIFT+F1';   KeyCode : kbShiftF1),       //Indx=134
                          (KeyStr : 'SHIFT+F10';  KeyCode : kbShiftF10),      //Indx=135
                          (KeyStr : 'SHIFT+F11';  KeyCode : kbShiftF11),      //Indx=136
                          (KeyStr : 'SHIFT+F12';  KeyCode : kbShiftF12),      //Indx=137
                          (KeyStr : 'SHIFT+F2';   KeyCode : kbShiftF2),       //Indx=138
                          (KeyStr : 'SHIFT+F3';   KeyCode : kbShiftF3),       //Indx=139
                          (KeyStr : 'SHIFT+F4';   KeyCode : kbShiftF4),       //Indx=140
                          (KeyStr : 'SHIFT+F5';   KeyCode : kbShiftF5),       //Indx=141
                          (KeyStr : 'SHIFT+F6';   KeyCode : kbShiftF6),       //Indx=142
                          (KeyStr : 'SHIFT+F7';   KeyCode : kbShiftF7),       //Indx=143
                          (KeyStr : 'SHIFT+F8';   KeyCode : kbShiftF8),       //Indx=144
                          (KeyStr : 'SHIFT+F9';   KeyCode : kbShiftF9),       //Indx=145
                          (KeyStr : 'SHIFT+HOME'; KeyCode : kbShiftHome),     //Indx=146
                          (KeyStr : 'SHIFT+INS';  KeyCode : kbShiftIns),      //Indx=147
                          (KeyStr : 'SHIFT+LEFT'; KeyCode : kbShiftLeft),     //Indx=148
                          (KeyStr : 'SHIFT+PGDN'; KeyCode : kbShiftPgDn),     //Indx=149
                          (KeyStr : 'SHIFT+PGUP'; KeyCode : kbShiftPgUp),     //Indx=150
                          (KeyStr : 'SHIFT+RIGHT';KeyCode : kbShiftRight),    //Indx=151
                          (KeyStr : 'SHIFT+TAB';  KeyCode : kbShiftTab),      //Indx=152
                          (KeyStr : 'SHIFT+UP';   KeyCode : kbShiftUp),       //Indx=153
                          (KeyStr : 'TAB';        KeyCode : kbTab),           //Indx=154
                          (KeyStr : 'UP';         KeyCode : kbUp));           //Indx=155


{ Pair KEY }
  CPairKeyCompile : TAPairKey =
                         ((KeyStr : 'kbNoKey';    KeyCode : kbNoKey),
                          (KeyStr : 'kbAlt0';      KeyCode : kbAlt0),          //Indx=1
                          (KeyStr : 'kbAlt1';      KeyCode : kbAlt1),          //Indx=2
                          (KeyStr : 'kbAlt2';      KeyCode : kbAlt2),          //Indx=3
                          (KeyStr : 'kbAlt3';      KeyCode : kbAlt3),          //Indx=4
                          (KeyStr : 'kbAlt4';      KeyCode : kbAlt4),          //Indx=5
                          (KeyStr : 'kbAlt5';      KeyCode : kbAlt5),          //Indx=6
                          (KeyStr : 'kbAlt6';      KeyCode : kbAlt6),          //Indx=7
                          (KeyStr : 'kbAlt7';      KeyCode : kbAlt7),          //Indx=8
                          (KeyStr : 'kbAlt8';      KeyCode : kbAlt8),          //Indx=9
                          (KeyStr : 'kbAlt9';      KeyCode : kbAlt9),          //Indx=10
                          (KeyStr : 'kbAltA';      KeyCode : kbAltA),          //Indx=11
                          (KeyStr : 'kbAltB';      KeyCode : kbAltB),          //Indx=12
                          (KeyStr : 'kbAltBack';   KeyCode : kbAltBack),       //Indx=13
                          (KeyStr : 'kbAltC';      KeyCode : kbAltC),          //Indx=14
                          (KeyStr : 'kbAltD';      KeyCode : kbAltD),          //Indx=15
                          (KeyStr : 'kbAltE';      KeyCode : kbAltE),          //Indx=16
                          (KeyStr : 'kbAltEqual';  KeyCode : kbAltEqual),      //Indx=17
                          (KeyStr : 'kbAltF';      KeyCode : kbAltF),          //Indx=18
                          (KeyStr : 'kbAltF1';     KeyCode : kbAltF1),         //Indx=19
                          (KeyStr : 'kbAltF10';    KeyCode : kbAltF10),        //Indx=20
                          (KeyStr : 'kbAltF11';    KeyCode : kbAltF11),        //Indx=21
                          (KeyStr : 'kbAltF12';    KeyCode : kbAltF12),        //Indx=22
                          (KeyStr : 'kbAltF2';     KeyCode : kbAltF2),         //Indx=23
                          (KeyStr : 'kbAltF3';     KeyCode : kbAltF3),         //Indx=24
                          (KeyStr : 'kbAltF4';     KeyCode : kbAltF4),         //Indx=25
                          (KeyStr : 'kbAltF5';     KeyCode : kbAltF5),         //Indx=26
                          (KeyStr : 'kbAltF6';     KeyCode : kbAltF6),         //Indx=27
                          (KeyStr : 'kbAltF7';     KeyCode : kbAltF7),         //Indx=28
                          (KeyStr : 'kbAltF8';     KeyCode : kbAltF8),         //Indx=29
                          (KeyStr : 'kbAltF9';     KeyCode : kbAltF9),         //Indx=30
                          (KeyStr : 'kbAltG';      KeyCode : kbAltG),          //Indx=31
                          (KeyStr : 'kbAltH';      KeyCode : kbAltH),          //Indx=32
                          (KeyStr : 'kbAltI';      KeyCode : kbAltI),          //Indx=33
                          (KeyStr : 'kbAltJ';      KeyCode : kbAltJ),          //Indx=34
                          (KeyStr : 'kbAltK';      KeyCode : kbAltK),          //Indx=35
                          (KeyStr : 'kbAltL';      KeyCode : kbAltL),          //Indx=36
                          (KeyStr : 'kbAltM';      KeyCode : kbAltM),          //Indx=37
                          (KeyStr : 'kbAltMINUS';  KeyCode : kbAltMinus),      //Indx=38
                          (KeyStr : 'kbAltN';      KeyCode : kbAltN),          //Indx=39
                          (KeyStr : 'kbAltO';      KeyCode : kbAltO),          //Indx=40
                          (KeyStr : 'kbAltP';      KeyCode : kbAltP),          //Indx=41
                          (KeyStr : 'kbAltQ';      KeyCode : kbAltQ),          //Indx=42
                          (KeyStr : 'kbAltR';      KeyCode : kbAltR),          //Indx=43
                          (KeyStr : 'kbAltS';      KeyCode : kbAltS),          //Indx=44
                          (KeyStr : 'kbAltSPACE';  KeyCode : kbAltSpace),      //Indx=45
                          (KeyStr : 'kbAltT';      KeyCode : kbAltT),          //Indx=46
                          (KeyStr : 'kbAltU';      KeyCode : kbAltU),          //Indx=47
                          (KeyStr : 'kbAltV';      KeyCode : kbAltV),          //Indx=48
                          (KeyStr : 'kbAltW';      KeyCode : kbAltW),          //Indx=49
                          (KeyStr : 'kbAltX';      KeyCode : kbAltX),          //Indx=50
                          (KeyStr : 'kbAltY';      KeyCode : kbAltY),          //Indx=51
                          (KeyStr : 'kbAltZ';      KeyCode : kbAltZ),          //Indx=52
                          (KeyStr : 'kbBack';      KeyCode : kbBack),          //Indx=53
                          (KeyStr : 'kbCtrlA';     KeyCode : kbCtrlA),         //Indx=54
                          (KeyStr : 'kbCtrlB';     KeyCode : kbCtrlB),         //Indx=55
                          (KeyStr : 'kbCtrlBACK';  KeyCode : kbCtrlBack),      //Indx=56
                          (KeyStr : 'kbCtrlC';     KeyCode : kbCtrlC),         //Indx=57
                          (KeyStr : 'kbCtrlD';     KeyCode : kbCtrlD),         //Indx=58
                          (KeyStr : 'kbCtrlDEL';   KeyCode : kbCtrlDel),       //Indx=59
                          (KeyStr : 'kbCtrlDOWN';  KeyCode : kbCtrlDown),      //Indx=60
                          (KeyStr : 'kbCtrlE';     KeyCode : kbCtrlE),         //Indx=61
                          (KeyStr : 'kbCtrlEND';   KeyCode : kbCtrlEnd),       //Indx=62
                          (KeyStr : 'kbCtrlENTER'; KeyCode : kbCtrlEnter),     //Indx=63
                          (KeyStr : 'kbCtrlF';     KeyCode : kbCtrlF),         //Indx=64
                          (KeyStr : 'kbCtrlF1';    KeyCode : kbCtrlF1),        //Indx=65
                          (KeyStr : 'kbCtrlF10';   KeyCode : kbCtrlF10),       //Indx=66
                          (KeyStr : 'kbCtrlF11';   KeyCode : kbCtrlF11),       //Indx=67
                          (KeyStr : 'kbCtrlF12';   KeyCode : kbCtrlF12),       //Indx=68
                          (KeyStr : 'kbCtrlF2';    KeyCode : kbCtrlF2),        //Indx=69
                          (KeyStr : 'kbCtrlF3';    KeyCode : kbCtrlF3),        //Indx=70
                          (KeyStr : 'kbCtrlF4';    KeyCode : kbCtrlF4),        //Indx=71
                          (KeyStr : 'kbCtrlF5';    KeyCode : kbCtrlF5),        //Indx=72
                          (KeyStr : 'kbCtrlF6';    KeyCode : kbCtrlF6),        //Indx=73
                          (KeyStr : 'kbCtrlF7';    KeyCode : kbCtrlF7),        //Indx=74
                          (KeyStr : 'kbCtrlF8';    KeyCode : kbCtrlF8),        //Indx=75
                          (KeyStr : 'kbCtrlF9';    KeyCode : kbCtrlF9),        //Indx=76
                          (KeyStr : 'kbCtrlG';     KeyCode : kbCtrlG),         //Indx=77
                          (KeyStr : 'kbCtrlH';     KeyCode : kbCtrlH),         //Indx=78
                          (KeyStr : 'kbCtrlHOME';  KeyCode : kbCtrlHome),      //Indx=79
                          (KeyStr : 'kbCtrlI';     KeyCode : kbCtrlI),         //Indx=80
                          (KeyStr : 'kbCtrlINS';   KeyCode : kbCtrlIns),       //Indx=81
                          (KeyStr : 'kbCtrlJ';     KeyCode : kbCtrlJ),         //Indx=82
                          (KeyStr : 'kbCtrlK';     KeyCode : kbCtrlK),         //Indx=83
                          (KeyStr : 'kbCtrlL';     KeyCode : kbCtrlL),         //Indx=84
                          (KeyStr : 'kbCtrlLEFT';  KeyCode : kbCtrlLeft),      //Indx=85
                          (KeyStr : 'kbCtrlM';     KeyCode : kbCtrlM),         //Indx=86
                          (KeyStr : 'kbCtrlN';     KeyCode : kbCtrlN),         //Indx=87
                          (KeyStr : 'kbCtrlO';     KeyCode : kbCtrlO),         //Indx=88
                          (KeyStr : 'kbCtrlP';     KeyCode : kbCtrlP),         //Indx=89
                          (KeyStr : 'kbCtrlPGDN';  KeyCode : kbCtrlPgDn),      //Indx=90
                          (KeyStr : 'kbCtrlPGUP';  KeyCode : kbCtrlPgUp),      //Indx=91
                          (KeyStr : 'kbCtrlPRTSC'; KeyCode : kbCtrlPrtSc),     //Indx=92
                          (KeyStr : 'kbCtrlQ';     KeyCode : kbCtrlQ),         //Indx=93
                          (KeyStr : 'kbCtrlR';     KeyCode : kbCtrlR),         //Indx=94
                          (KeyStr : 'kbCtrlRIGHT'; KeyCode : kbCtrlRight),     //Indx=95
                          (KeyStr : 'kbCtrlS';     KeyCode : kbCtrlS),         //Indx=96
                          (KeyStr : 'kbCtrlT';     KeyCode : kbCtrlT),         //Indx=97
                          (KeyStr : 'kbCtrlU';     KeyCode : kbCtrlU),         //Indx=98
                          (KeyStr : 'kbCtrlUP';    KeyCode : kbCtrlUp),        //Indx=99
                          (KeyStr : 'kbCtrlV';     KeyCode : kbCtrlV),         //Indx=100
                          (KeyStr : 'kbCtrlW';     KeyCode : kbCtrlW),         //Indx=101
                          (KeyStr : 'kbCtrlX';     KeyCode : kbCtrlX),         //Indx=102
                          (KeyStr : 'kbCtrlY';     KeyCode : kbCtrlY),         //Indx=103
                          (KeyStr : 'kbCtrlZ';     KeyCode : kbCtrlZ),         //Indx=104
                          (KeyStr : 'kbDel';       KeyCode : kbDel),           //Indx=105
                          (KeyStr : 'kbDown';      KeyCode : kbDown),          //Indx=106
                          (KeyStr : 'kbEnd';       KeyCode : kbEnd),           //Indx=107
                          (KeyStr : 'kbEnter';     KeyCode : kbEnter),         //Indx=108
                          (KeyStr : 'kbEsc';       KeyCode : kbEsc),           //Indx=109
                          (KeyStr : 'kbF1';        KeyCode : kbF1),            //Indx=110
                          (KeyStr : 'kbF10';       KeyCode : kbF10),           //Indx=111
                          (KeyStr : 'kbF11';       KeyCode : kbF11),           //Indx=112
                          (KeyStr : 'kbF12';       KeyCode : kbF12),           //Indx=113
                          (KeyStr : 'kbF2';        KeyCode : kbF2),            //Indx=114
                          (KeyStr : 'kbF3';        KeyCode : kbF3),            //Indx=115
                          (KeyStr : 'kbF4';        KeyCode : kbF4),            //Indx=116
                          (KeyStr : 'kbF5';        KeyCode : kbF5),            //Indx=117
                          (KeyStr : 'kbF6';        KeyCode : kbF6),            //Indx=118
                          (KeyStr : 'kbF7';        KeyCode : kbF7),            //Indx=119
                          (KeyStr : 'kbF8';        KeyCode : kbF8),            //Indx=120
                          (KeyStr : 'kbF9';        KeyCode : kbF9),            //Indx=121
                          (KeyStr : 'kbGrayMinus'; KeyCode : kbGrayMinus),     //Indx=122
                          (KeyStr : 'kbGrayPlus';  KeyCode : kbGrayPlus),      //Indx=123
                          (KeyStr : 'kbHome';      KeyCode : kbHome),          //Indx=124
                          (KeyStr : 'kbIns';       KeyCode : kbIns),           //Indx=125
                          (KeyStr : 'kbLeft';      KeyCode : kbLeft),          //Indx=126
                          (KeyStr : 'kbPgDn';      KeyCode : kbPgDn),          //Indx=127
                          (KeyStr : 'kbPgUp';      KeyCode : kbPgUp),          //Indx=128
                          (KeyStr : 'kbRight';     KeyCode : kbRight),         //Indx=129
                          (KeyStr : 'kbShiftBack'; KeyCode : kbShiftBack),     //Indx=130
                          (KeyStr : 'kbShiftDel';  KeyCode : kbShiftDel),      //Indx=131
                          (KeyStr : 'kbShiftDown'; KeyCode : kbShiftDown),     //Indx=132
                          (KeyStr : 'kbShiftEnd';  KeyCode : kbShiftEnd),      //Indx=133
                          (KeyStr : 'kbShiftF1';   KeyCode : kbShiftF1),       //Indx=134
                          (KeyStr : 'kbShiftF10';  KeyCode : kbShiftF10),      //Indx=135
                          (KeyStr : 'kbShiftF11';  KeyCode : kbShiftF11),      //Indx=136
                          (KeyStr : 'kbShiftF12';  KeyCode : kbShiftF12),      //Indx=137
                          (KeyStr : 'kbShiftF2';   KeyCode : kbShiftF2),       //Indx=138
                          (KeyStr : 'kbShiftF3';   KeyCode : kbShiftF3),       //Indx=139
                          (KeyStr : 'kbShiftF4';   KeyCode : kbShiftF4),       //Indx=140
                          (KeyStr : 'kbShiftF5';   KeyCode : kbShiftF5),       //Indx=141
                          (KeyStr : 'kbShiftF6';   KeyCode : kbShiftF6),       //Indx=142
                          (KeyStr : 'kbShiftF7';   KeyCode : kbShiftF7),       //Indx=143
                          (KeyStr : 'kbShiftF8';   KeyCode : kbShiftF8),       //Indx=144
                          (KeyStr : 'kbShiftF9';   KeyCode : kbShiftF9),       //Indx=145
                          (KeyStr : 'kbShiftHome'; KeyCode : kbShiftHome),     //Indx=146
                          (KeyStr : 'kbShiftIns';  KeyCode : kbShiftIns),      //Indx=147
                          (KeyStr : 'kbShiftLeft'; KeyCode : kbShiftLeft),     //Indx=148
                          (KeyStr : 'kbShiftPgDn'; KeyCode : kbShiftPgDn),     //Indx=149
                          (KeyStr : 'kbShiftPgUp'; KeyCode : kbShiftPgUp),     //Indx=150
                          (KeyStr : 'kbShiftRight';KeyCode : kbShiftRight),    //Indx=151
                          (KeyStr : 'kbShiftTab';  KeyCode : kbShiftTab),      //Indx=152
                          (KeyStr : 'kbShiftUp';   KeyCode : kbShiftUp),       //Indx=153
                          (KeyStr : 'kbTab';       KeyCode : kbTab),           //Indx=154
                          (KeyStr : 'kbUp';        KeyCode : kbUp));           //Indx=155

    CPairCmdCode : TAReservedCmdCode = (
                   (KeyStr : 'cmValid';                     KeyCode : 0),            //Indx=0
                   (KeyStr : 'cmQuit';                      KeyCode : 1),            //Indx=1
                   (KeyStr : 'cmError';                     KeyCode : 2),            //Indx=2
                   (KeyStr : 'cmMenu';                      KeyCode : 3),            //Indx=3
                   (KeyStr : 'cmClose';                     KeyCode : 4),            //Indx=4
                   (KeyStr : 'cmZoom';                      KeyCode : 5),            //Indx=5
                   (KeyStr : 'cmResize';                    KeyCode : 6),            //Indx=6
                   (KeyStr : 'cmNext';                      KeyCode : 7),            //Indx=7
                   (KeyStr : 'cmPrev';                      KeyCode : 8),            //Indx=8
                   (KeyStr : 'cmHelp';                      KeyCode : 9),            //Indx=9
                   (KeyStr : 'cmOK';                        KeyCode : 10),           //Indx=10
                   (KeyStr : 'cmCancel';                    KeyCode : 11),           //Indx=11
                   (KeyStr : 'cmYes';                       KeyCode : 12),           //Indx=12
                   (KeyStr : 'cmNo';                        KeyCode : 13),           //Indx=13
                   (KeyStr : 'cmDefault';                   KeyCode : 14),           //Indx=14
                   (KeyStr : 'cmAbout';                     KeyCode : 15),           //Indx=15
                   (KeyStr : 'cmResizeConsole';             KeyCode : 17),           //Indx=16
                   (KeyStr : 'cmCut';                       KeyCode : 20),           //Indx=17
                   (KeyStr : 'cmCopy';                      KeyCode : 21),           //Indx=18
                   (KeyStr : 'cmPaste';                     KeyCode : 22),           //Indx=19
                   (KeyStr : 'cmUndo';                      KeyCode : 23),           //Indx=20
                   (KeyStr : 'cmClear';                     KeyCode : 24),           //Indx=21
                   (KeyStr : 'cmTile';                      KeyCode : 25),           //Indx=22
                   (KeyStr : 'cmCascade';                   KeyCode : 26),           //Indx=23
                   (KeyStr : 'cmRedo';                      KeyCode : 27),           //Indx=24
                   (KeyStr : 'cmNew';                       KeyCode : 30),           //Indx=25
                   (KeyStr : 'cmOpen';                      KeyCode : 31),           //Indx=26
                   (KeyStr : 'cmSave';                      KeyCode : 32),           //Indx=27
                   (KeyStr : 'cmSaveAs';                    KeyCode : 33),           //Indx=28
                   (KeyStr : 'cmSaveAll';                   KeyCode : 34),           //Indx=29
                   (KeyStr : 'cmChangeDir';                 KeyCode : 35),           //Indx=30
                   (KeyStr : 'cmDosShell';                  KeyCode : 36),           //Indx=31
                   (KeyStr : 'cmCloseAll';                  KeyCode : 37),           //Indx=32
                   (KeyStr : 'cmRecordHistory';             KeyCode : 60),           //Indx=33
                   (KeyStr : 'cmGrabDefault';               KeyCode : 61),           //Indx=34
                   (KeyStr : 'cmReleaseDefault';            KeyCode : 62),           //Indx=35
                   (KeyStr : 'cmReceivedFocus';             KeyCode : 50),           //Indx=36
                   (KeyStr : 'cmReleasedFocus';             KeyCode : 51),           //Indx=37
                   (KeyStr : 'cmCommandSetChanged';         KeyCode : 52),           //Indx=38
                   (KeyStr : 'cmScrollBarChanged';          KeyCode : 53),           //Indx=39
                   (KeyStr : 'cmScrollBarClicked';          KeyCode : 54),           //Indx=40
                   (KeyStr : 'cmSelectWindowNum';           KeyCode : 55),           //Indx=41
                   (KeyStr : 'cmListItemSelected';          KeyCode : 56),           //Indx=42
                   (KeyStr : 'cmListItemChange';            KeyCode : 57),           //Indx=43
                   (KeyStr : 'cmColorForegroundChanged';    KeyCode : 71),           //Indx=44
                   (KeyStr : 'cmColorBackgroundChanged';    KeyCode : 72),           //Indx=45
                   (KeyStr : 'cmColorSet';                  KeyCode : 73),           //Indx=46
                   (KeyStr : 'cmNewColorItem';              KeyCode : 74),           //Indx=47
                   (KeyStr : 'cmNewColorIndex';             KeyCode : 75),           //Indx=48
                   (KeyStr : 'cmSaveColorIndex';            KeyCode : 76),           //Indx=49
                   (KeyStr : 'cmFind';                      KeyCode : 82),           //Indx=50
                   (KeyStr : 'cmReplace';                   KeyCode : 83),           //Indx=51
                   (KeyStr : 'cmSearchAgain';               KeyCode : 84),           //Indx=52
                   (KeyStr : 'cmCharLeft';                  KeyCode : 500),           //Indx=53
                   (KeyStr : 'cmCharRight';                 KeyCode : 501),           //Indx=54
                   (KeyStr : 'cmWordLeft';                  KeyCode : 502),           //Indx=55
                   (KeyStr : 'cmWordRight';                 KeyCode : 503),           //Indx=56
                   (KeyStr : 'cmLineStart';                 KeyCode : 504),           //Indx=57
                   (KeyStr : 'cmLineEnd';                   KeyCode : 505),           //Indx=58
                   (KeyStr : 'cmLineUp';                    KeyCode : 506),           //Indx=59
                   (KeyStr : 'cmLineDown';                  KeyCode : 507),           //Indx=60
                   (KeyStr : 'cmPageUp';                    KeyCode : 508),           //Indx=61
                   (KeyStr : 'cmPageDown';                  KeyCode : 509),           //Indx=62
                   (KeyStr : 'cmTextStart';                 KeyCode : 510),           //Indx=63
                   (KeyStr : 'cmTextEnd';                   KeyCode : 511),           //Indx=64
                   (KeyStr : 'cmNewLine';                   KeyCode : 512),           //Indx=65
                   (KeyStr : 'cmBackSpace';                 KeyCode : 513),           //Indx=66
                   (KeyStr : 'cmDelChar';                   KeyCode : 514),           //Indx=67
                   (KeyStr : 'cmDelWord';                   KeyCode : 515),           //Indx=68
                   (KeyStr : 'cmDelStart';                  KeyCode : 516),           //Indx=69
                   (KeyStr : 'cmDelEnd';                    KeyCode : 517),           //Indx=70
                   (KeyStr : 'cmDelLine';                   KeyCode : 518),           //Indx=71
                   (KeyStr : 'cmInsMode';                   KeyCode : 519),           //Indx=72
                   (KeyStr : 'cmStartSelect';               KeyCode : 520),           //Indx=73
                   (KeyStr : 'cmHideSelect';                KeyCode : 521),           //Indx=74
                   (KeyStr : 'cmIndentMode';                KeyCode : 522),           //Indx=75
                   (KeyStr : 'cmUpdateTitle';               KeyCode : 523),           //Indx=76
                   (KeyStr : 'cmCmdTerminate';              KeyCode : 122),           //Indx=77
                   (KeyStr : 'cmOutlineViewerItemSelected'; KeyCode : 301),           //Indx=78
                   (KeyStr : 'cmFileOpen';                  KeyCode : 800),           //Indx=79
                   (KeyStr : 'cmFileReplace';               KeyCode : 801),           //Indx=80
                   (KeyStr : 'cmFileClear';                 KeyCode : 802),           //Indx=81
                   (KeyStr : 'cmFileInit';                  KeyCode : 803),           //Indx=82
                   (KeyStr : 'cmChDir';                     KeyCode : 804),           //Indx=83
                   (KeyStr : 'cmRevert';                    KeyCode : 805),           //Indx=84
                   (KeyStr : 'cmFileFocused';               KeyCode : 806),           //Indx=85
                   (KeyStr : 'cmFileDoubleClicked';         KeyCode : 807),           //Indx=86
                   (KeyStr : 'cmOutLineNodeChange';         KeyCode :  66),           //Indx=87
                   (KeyStr : 'cmOutLineNodeSelected';       KeyCode :  67),           //Indx=88
                   (KeyStr : 'cmOutLineNodeExpanded';       KeyCode :  68),           //Indx=89
                   (KeyStr : 'cmColorChanged';              KeyCode :  70),           //Indx=90
                   (KeyStr : 'cmSelectedHistory';           KeyCode :  59));          //Indx=91

    CPairHCCode : TAReservedHCCode = (
                   (KeyStr : 'hcNoContext'; KeyCode : 0),                //Indx=0
                   (KeyStr : 'hcDragging';  KeyCode : 1),                //Indx=1
                   (KeyStr : 'hcNew';       KeyCode : $FF01),            //Indx=2
                   (KeyStr : 'hcOpen';      KeyCode : $FF02),            //Indx=3
                   (KeyStr : 'hcSave';      KeyCode : $FF03),            //Indx=4
                   (KeyStr : 'hcSaveAs';    KeyCode : $FF04),            //Indx=5
                   (KeyStr : 'hcSaveAll';   KeyCode : $FF05),            //Indx=6
                   (KeyStr : 'hcChangeDir'; KeyCode : $FF06),            //Indx=7
                   (KeyStr : 'hcDosShell';  KeyCode : $FF07),            //Indx=8
                   (KeyStr : 'hcExit';      KeyCode : $FF08),            //Indx=9
                   (KeyStr : 'hcUndo';      KeyCode : $FF10),           //Indx=10
                   (KeyStr : 'hcCut';       KeyCode : $FF11),           //Indx=11
                   (KeyStr : 'hcCopy';      KeyCode : $FF12),           //Indx=12
                   (KeyStr : 'hcPaste';     KeyCode : $FF13),           //Indx=13
                   (KeyStr : 'hcClear';     KeyCode : $FF14),           //Indx=14
                   (KeyStr : 'hcRedo';      KeyCode : $FF15),           //Indx=15
                   (KeyStr : 'hcTile';      KeyCode : $FF20),           //Indx=16
                   (KeyStr : 'hcCascade';   KeyCode : $FF21),           //Indx=17
                   (KeyStr : 'hcCloseAll';  KeyCode : $FF22),           //Indx=18
                   (KeyStr : 'hcResize';    KeyCode : $FF23),           //Indx=19
                   (KeyStr : 'hcZoom';      KeyCode : $FF24),           //Indx=20
                   (KeyStr : 'hcNext';      KeyCode : $FF25),           //Indx=21
                   (KeyStr : 'hcPrev';      KeyCode : $FF26));          //Indx=22

    CADimCntls : TADimCntls = (
                   (Id:chd_BarGauge;        Min:(X:4; Y:1); Max:(X:-1; Y:-1)),
                   (Id:chd_Button;          Min:(X:4; Y:2); Max:(X:-1; Y:-1)),
                   (Id:chd_CheckBoxes;      Min:(X:5; Y:1); Max:(X:-1; Y:-1)),
                   (Id:chd_ColoredText;     Min:(X:2; Y:1); Max:(X:-1; Y:-1)),
                   (Id:chd_History;         Min:(X:3; Y:1); Max:(X:3;  Y:1)),
                   (Id:chd_InputLine;       Min:(X:3; Y:1); Max:(X:-1; Y:1)),
                   (Id:chd_Label;           Min:(X:2; Y:1); Max:(X:-1; Y:1)),
                   (Id:chd_ListBox;         Min:(X:5; Y:3); Max:(X:-1; Y:-1)),
                   (Id:chd_Memo;            Min:(X:6; Y:3); Max:(X:-1; Y:-1)),
                   (Id:chd_MultiCheckBoxes; Min:(X:5; Y:1); Max:(X:-1; Y:-1)),
                   (Id:chd_Outline;         Min:(X:6; Y:3); Max:(X:-1; Y:-1)),
                   (Id:chd_ParamText;       Min:(X:3; Y:1); Max:(X:-1; Y:-1)),
                   (Id:chd_RadioButtons;    Min:(X:5; Y:1); Max:(X:-1; Y:-1)),
                   (Id:chd_StaticText;      Min:(X:2; Y:1); Max:(X:-1; Y:-1)),
                   (Id:chd_Terminal;        Min:(X:10;Y:4); Max:(X:-1; Y:-1)),
                   (Id:chd_reserved;        Min:(X:16;Y:6); Max:(X:-1; Y:-1)),
                   (Id:chd_ColorSelector;   Min:(X:12;Y:2); Max:(X:12; Y:4)));

    CDefCommandEvent : TDefCommandEvent = ('        case Event.Command of',
                                           '          ',
                                           '        end;');
    CDefCommand : TDefCommand = ('          cmValid:',
                                 '            begin',
                                 '              { Enter the code here to process the command }',
                                 '              ClearEvent(Event);',
                                 '            end;');

    CDefCmdBroadcast : TDefCmdBroadcast = ('cmReceivedFocus',
                                           'cmReleasedFocus',
                                           'cmListItemSelected',
                                           'cmListItemChange',
                                           'cmRecordHistory',
                                           'cmGrabDefault',
                                           'cmReleaseDefault',
                                           'cmClick',
                                           'cmGaugeChanged',
                                           'cmOutLineNodeChange',
                                           'cmOutLineNodeSelected',
                                           'cmOutLineNodeExpanded',
                                           'cmColorChanged',
                                           'cmSelectedHistory');



implementation


end.

