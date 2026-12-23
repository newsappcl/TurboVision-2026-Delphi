{ Standard Turbo Vision "cm" commands and messages }

const
  { unit views }

  { Standard command codes }
  cmValid             = 0;
  cmQuit              = 1;
  cmError             = 2;
  cmMenu              = 3;
  cmClose             = 4;
  cmZoom              = 5;
  cmResize            = 6;
  cmNext              = 7;
  cmPrev              = 8;
  cmHelp              = 9;

  { Application command codes }
  cmCut               = 20;
  cmCopy              = 21;
  cmPaste             = 22;
  cmUndo              = 23;
  cmClear             = 24;
  cmTile              = 25;
  cmCascade           = 26;
  cmRedo              = 27;

  { TDialog standard commands }
  cmOK                = 10;
  cmCancel            = 11;
  cmYes               = 12;
  cmNo                = 13;
  cmDefault           = 14;
  cmAbout             = 15;

  { Standard messages }
  cmReceivedFocus     = 50;
  cmReleasedFocus     = 51;
  cmCommandSetChanged = 52;

  { TScrollBar messages }
  cmScrollBarChanged  = 53;
  cmScrollBarClicked  = 54;

  { TWindow select messages }
  cmSelectWindowNum   = 55;

  { TListViewer messages }
  cmListItemSelected  = 56;
  cmListItemChange    = 57;

{ app: Standard application commands }
  cmNew               = 30;
  cmOpen              = 31;
  cmSave              = 32;
  cmSaveAs            = 33;
  cmSaveAll           = 34;
  cmChangeDir         = 35;
  cmDosShell          = 36;
  cmCloseAll          = 37;


{ dialogs }
  { Dialog broadcast commands }

  cmSelectedHistory   = 59;
  cmRecordHistory     = 60;

  { TButton messages }

  cmGrabDefault       = 61;
  cmReleaseDefault    = 62;
  cmClick             = 63;   {cluster press}

{ TOutLineViewer messages }
  cmOutLineNodeChange   = 66;
  cmOutLineNodeSelected = 67;
  cmOutLineNodeExpanded = 68;

{ Color Selectors message }

  cmColorChanged           = 70;
  cmColorForegroundChanged = 71;
  cmColorBackgroundChanged = 72;
  cmColorSet               = 73;
  cmNewColorItem           = 74;
  cmNewColorIndex          = 75;
  cmSaveColorIndex         = 76;


  //cmOutlineViewerItemSelected = 301;   {not used}

{ editors }

  { Comandos de Menú y Diálogo }
  cmFind        = 82;
  cmReplace     = 83;
  cmSearchAgain = 84;

  { Comandos de Control Interno del Editor }
  cmCharLeft    = 500;
  cmCharRight   = 501;
  cmWordLeft    = 502;
  cmWordRight   = 503;
  cmLineStart   = 504;
  cmLineEnd     = 505;
  cmLineUp      = 506;
  cmLineDown    = 507;
  cmPageUp      = 508;
  cmPageDown    = 509;
  cmTextStart   = 510;
  cmTextEnd     = 511;
  cmNewLine     = 512;
  cmBackSpace   = 513;
  cmDelChar     = 514;
  cmDelWord     = 515;
  cmDelStart    = 516;
  cmDelEnd      = 517;
  cmDelLine     = 518;
  cmInsMode     = 519;
  cmStartSelect = 520;
  cmHideSelect  = 521;
  cmIndentMode  = 522;
  cmUpdateTitle = 523;

{ stddlg }

  { Commands }

  cmFileOpen          = 800;
  cmFileReplace       = 801;
  cmFileClear         = 802;
  cmFileInit          = 803;
  cmChDir             = 804;
  cmRevert            = 805;

  { Messages }

  cmFileFocused       = 806;
  cmFileDoubleClicked = 807;


{ osshell }

  {commands}

  cmCmdTerminate = 122;

