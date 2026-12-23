{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit EQU;

interface

uses Views;

const

  evIdle              = $0400;     { Idle event type }

  { File menu commands }
  cmNewWindow         = 100; { Sent when a new window is created }
  cmDosShell          = cmNewWindow + 1;
  cmRun               = cmDosShell + 1;

  { commands depending on the file list being focused }
  cmExecute           = 103;
  cmViewAsHex         = cmExecute + 1;
  cmViewAsText        = cmViewAsHex + 1;
  cmViewCustom        = cmViewAsText + 1;
  cmAssociate         = cmViewCustom + 1;
  cmCopy              = cmAssociate + 1;
  cmPaste             = cmCopy + 1;
  cmDelete            = cmPaste + 1;
  cmRename            = cmDelete + 1;
  cmChangeAttr        = cmRename + 1;
  cmReverseTags       = cmChangeAttr + 1;
  cmClearTags         = cmReverseTags + 1;
  cmTagPerCard        = cmClearTags + 1;

  cmExitHere          = cmTagPerCard + 1;  { exit to current directory }
  cmGetCurrentDir     = cmExitHere + 1;  { broadcast looking for current directory }
  cmBeginSearch       = cmGetCurrentDir + 1;
  cmExecSearch        = cmBeginSearch + 1;


  { Options menu commands }
  cmVideoMode         = cmExecSearch + 1;
  cmInstallViewer     = cmVideoMode + 1;
  cmDisplayOptions    = cmInstallViewer + 1;
  cmSaveConfig        = cmDisplayOptions + 1;
  cmColorChange       = cmSaveConfig + 1;

  { options search file }
  cmCopyFile          = cmColorChange + 1;
  cmCopyAllFiles      = cmCopyFile + 1;
  cmDeleteFile        = cmCopyAllFiles + 1;
  cmDeleteAllFiles    = cmDeleteFile + 1;
  cmDeleteFoundFile   = cmDeleteAllFiles + 1;
  cmSaveListFileFound = cmDeleteFoundFile + 1;

  { options over write protection file }
  cmSkip              = cmSaveListFileFound + 1;
  cmSkipAll           = cmSkip + 1;
  cmOverWrite         = cmSkipAll + 1;
  cmOverWriteAll      = cmOverWrite + 1;

  cmStatusUpdate      = 3000; { sent to update the status window }

  { broadcasts used to update the file list display }
  cmRefreshDisplay    = 3100; { used when sorting/display options change }
  cmRescan            = 3101; { used to rescan the current directory }
  cmScanComplete      = 3102; { sent when a directory scan if finished }
  cmNewDir            = 3103; { used to begin scanning a new directory }
  cmTagChanged        = 3104; { sent when a file's tag status changes }
  cmScanning          = 3105; { it is sent while the directory scan is being performed }
  cmFindFile          = 3106; { Attempts to open the folder containing the found file}
  cmOpenFile          = 3107; { Try opening a file with an associated application or command }

  cmInvalidDir        = 3200; { invalidate a dir, causing it to be rescanned }

  cmTopWindow         = 3300; { get the address of the top window }
  cmFileListFocused   = 3301; { is the File list focused in the top window? }
  cmCanPaste          = 3302; { Determines whether files can be pasted into the active folder }

  cmItemDropped       = 4000; { an item has been dropped }

  cmFileFound         = 4100; { a file was found by file search }
  cmStopSearch        = 4101; { interrupt the file search }


  { help contexts }

  hcFileMenu          = 6000;
  hcViewSubMenu       = hcFileMenu + 1;
  hcTagSubMenu        = hcViewSubMenu + 1;
  hcOptionsMenu       = hcTagSubMenu + 1;
  hcWindowMenu        = hcOptionsMenu + 1;

  hcDisplayFields     = hcWindowMenu + 1;
  hcQuit              = hcDisplayFields + 1;


  hcNewWindow         = cmNewWindow;
  hcExecute           = cmExecute;
  hcViewAsText        = cmViewAsText;
  hcViewAsHex         = cmViewAsHex;
  hcViewCustom        = cmViewCustom;
  hcAssociate         = cmAssociate;
  hcCopy              = cmCopy;
  hcPaste             = cmPaste;
  hcDelete            = cmDelete;
  hcRename            = cmRename;
  hcChangeAttr        = cmChangeAttr;
  hcBeginSearch       = cmBeginSearch;
  hcExecSearch        = hcBeginSearch;
  hcReverseTags       = cmReverseTags;
  hcClearTags         = cmClearTags;
  hcTagPerCard        = cmTagPerCard;
  hcRun               = cmRun;
  hcDosShell          = cmDosShell;
  hcExitHere          = cmExitHere;

  hcVideoMode         = cmVideoMode;
  hcInstallViewer     = cmInstallViewer;
  hcDisplayOptions    = cmDisplayOptions;
  hcSaveConfig        = cmSaveConfig;
  hcColorChange       = cmColorChange;

  hcCopyFile          = cmCopyFile;
  hcCopyAllFiles      = cmCopyAllFiles;
  hcDeleteFile        = cmDeleteFile;
  hcDeleteAllFiles    = cmDeleteAllFiles;
  hcDeleteFoundFile   = cmDeleteFoundFile;
  hcSaveListFileFound = cmSaveListFileFound;

  hcSkip              = cmSkip;
  hcSkipAll           = cmSkipAll;
  hcOverWrite         = cmOverWrite;
  hcOverWriteAll      = cmOverWriteAll;

  { other assorted program strings }
  sNoFiles            = 10000;
  sPleaseWait         = sNoFiles + 1;
  sSameNameErr        = sPleaseWait + 1;
  sRenameErr          = sSameNameErr + 1;
  sSetAttrErr         = sRenameErr + 1;
  sNoAssociation      = sSetAttrErr + 1;
  sPressAnyKey        = sNoAssociation + 1;
  sExecErr            = sPressAnyKey + 1;
  sExecRetCode        = sExecErr + 1;
  sNoViewerErr        = sExecRetCode + 1;
  sInvokeErr          = sNoViewerErr + 1;
  sNoDrivesErr        = sInvokeErr + 1;
  sAccessErr          = sNoDrivesErr + 1;
  sFileIsReadOnly     = sAccessErr + 1;
  sDeleteErr          = sFileIsReadOnly + 1;
  sDeleting           = sDeleteErr + 1;
  sReadAttrErr        = sDeleting + 1;
  sCustomViewer       = sReadAttrErr + 1;
  sPathAndName        = sCustomViewer + 1;
  sCantLocateOnPath   = sPathAndName + 1;
  sFileNotAnExe       = sCantLocateOnPath + 1;
  sWriteCfgErr        = sFileNotAnExe + 1;
  sInvalidCfgErr      = sWriteCfgErr + 1;
  sReading            = sInvalidCfgErr + 1;
  sWriting            = sReading + 1;
  sScanning           = sWriting + 1;
  sDelSingle          = sScanning + 1;
  sDelMult            = sDelSingle + 1;
  sInvalidPath        = sDelMult + 1;
  sWarnPaste          = sInvalidPath + 1;
  sAssocValid         = sWarnPaste + 1;
  sAssocNotBlanc      = sAssocValid + 1;
  sAssocDelAssoc      = sAssocNotBlanc + 1;
  sAssocAutoAdd       = sAssocDelAssoc + 1;
  sFailOSCmd          = sAssocAutoAdd + 1;
  sCopySearch         = sFailOSCmd + 1;
  sAutDelSearch       = sCopySearch + 1;
  sCopyPasteFault     = sAutDelSearch + 1;
  sDupliFiles         = sCopyPasteFault + 1;
  sDragFault          = sDupliFiles + 1;
  sDragConfirm        = sDragFault + 1;
  sStatusWait         = sDragConfirm + 1;
  sOverWriteProt      = sStatusWait + 1;
  sInvalidPathFile    = sOverWriteProt + 1;
  sFileExists         = sInvalidPathFile + 1;
  sCanNotWriteFile    = sFileExists + 1;

implementation

end.
