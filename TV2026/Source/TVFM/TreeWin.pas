{************************************************}
{                                                }
{   Turbo Vision File Manager Demo               }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit TreeWin;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Drivers, Objects, Views, FileView, DirView;

type
  TTreeWindow = class;

  PTreeWindow = TTreeWindow;

  TTreeWindow = class(TWindow)
    DirView: PDirectoryViewer;
    FileView: PFileView;
    constructor Init(var Bounds: TRect; ATitle: TTitleStr;
                                       ANumber: Integer); reintroduce;
    procedure SizeLimits(var Min, Max: TPoint); override;
    procedure HandleEvent(var Event: TEvent); override;
    function GetTitle(Width: Integer): TTitleStr; override;
  end;

procedure InsertTreeWindow(Drive: ansiChar);

implementation

uses System.SysUtils, Globals, Equ, Tools, Dialogs, App, Assoc, InfoView, FileFind;

{ TTreeWindow }

constructor TTreeWindow.Init(var Bounds: TRect; ATitle: TTitleStr;
  ANumber: Integer);
begin
  DirView := nil;
  FileView:= nil;
  inherited Init(Bounds, ATitle, ANumber);
end;


procedure TTreeWindow.SizeLimits(var Min, Max: TPoint);
begin
  inherited SizeLimits(Min, Max);
  Min.X := 48;
end;

function TTreeWindow.GetTitle(Width: Integer): TTitleStr;
begin
  if FileView <> nil then
    Result := FileView.Dir + '\' + ConfigRec.FileMask
  else
    Result := inherited GetTitle(Width);
end;

procedure TTreeWindow.HandleEvent(var Event: TEvent);
var
  F: PFileRec;
  D: PDirectory;
  CurrentFile: PathStr;
begin
  inherited HandleEvent(Event);

  if Event.What = evBroadcast then
  begin
    case Event.Command of
      cmInvalidDir :
        begin
          D := DirView.GetNode(DirView.Foc);
          if PString(Event.InfoPtr)^ = D.Dir^ then
          begin
            Message(FileView, evBroadcast, cmRescan, nil);
          end;
        end;
      cmTopWindow:
        begin
          ClearEvent(Event);
        end;
      cmFileListFocused :
        begin
          if (Current = PView(FileView)) and (FileView.List.Count > 0) then
          begin
            ClearEvent(Event);
          end;
        end;
      cmCanPaste:
        begin
          if Current = PView(FileView) then
          begin
            D := DirView.GetNode(DirView.Foc);
            if D <> nil then
            begin
              if Tools.CanPasteFile(D.Dir^) then
                ClearEvent(Event);
            end;
          end;
        end;
      cmExecSearch:
        begin
          if (Current = PView(DirView)) or (Current = PView(FileView)) then
          begin
            D := DirView.GetNode(DirView.Foc);
            BeginSearch(D.Dir^ + '\', PVObject(Self));
            ClearEvent(Event);
          end;
        end;
      cmCloseAll :
        begin
          Close;
        end;
    end;
  end;

  if Event.What = evCommand then
  begin
    { Get the full filename of the current file }
    if (Current = PView(FileView)) and (FileView.List.Count > 0) then
    begin
      D := DirView.GetNode(DirView.Foc);
      F := FileView.List.At(FileView.Focused);
      //CurrentFile := D.Dir^ + '\' + F.longName + F.Ext;
      CurrentFile := D.Dir^ + '\' + F.LoadName;

      case Event.Command of
        cmViewAsHex : ViewAsHex(CurrentFile);
        cmViewAsText : ViewAsText(CurrentFile);
        cmViewCustom:
          begin
            ViewCustom(CurrentFile);
          end;
        cmExecute : ExecuteFile(CurrentFile);
        cmAssociate: Associate(F.Ext);
        cmCopy :
          begin
            HandleFileCopyToPaste(D.Dir^, FileView.List, FileView.Focused);
          end;
        cmPaste:
          begin
            HandleFilePaste(D.Dir^);
          end;
        cmDelete : HandleFileDelete(D.Dir^, FileView.List, FileView.Focused);
        cmRename : RenameFile(D.Dir^, F);
        cmChangeAttr : ChangeAttr(D.Dir^, F);
        cmOpenFile:
          begin
            if Assoc.GetAssociatedPathFile(CurrentFile) = nil then Exit;
            ExecuteFile(CurrentFile);
          end
        else
          Exit;
      end; { case }
      ClearEvent(Event);
    end
    else if (Current = PView(FileView)) and (FileView.List.Count = 0) then
    begin
      D := DirView.GetNode(DirView.Foc);
      case Event.Command of
        cmPaste:
          begin
            HandleFilePaste(D.Dir^);
            ClearEvent(Event);
          end;
      end;
    end;
  end;
end;


procedure InsertTreeWindow(Drive: ansiChar);
const
  Extra = 10;
var
  Bounds, R: TRect;
  W, TopWin: PTreeWindow;
  vSB, hSB: PScrollBar;
  Params : array[0..0] of NativeInt;
  PRoot: PString;
  Root: String[2];
  S: shortString;
  D: PDialog;
  Width: Integer;
begin
  Root := Drive + shortString(':');
  PRoot := @Root;

  Params[0] := NativeInt(@Root);

  FormatStr(S, RezStrings.Get(sScanning), Params);
  D := WaitDialog(S);
  Desktop.Insert(D);

  App.Application.Redraw; //force redraw

  Bounds.Assign(0,0,75,16);
  W := TTreeWindow.Init(Bounds, Root, wnNoNumber);
  with W do
  begin
    Options := Options or ofTileable;
    GetExtent(Bounds);

    Width := Bounds.B.X - Bounds.A.X;
    Bounds.B.X := (Width div 3) + Extra;

    R.Assign(Bounds.B.X-1, Bounds.A.Y+1, Bounds.B.X, Bounds.B.Y-1);
    vSB := TScrollBar.Init(R);
    vSB.Options := vSB.Options or ofPostProcess;
    vSB.GrowMode :=  gfGrowHiY;
    Insert(vSB);

    R.Assign(Bounds.A.X+2, Bounds.B.Y-1, Bounds.B.X-2, Bounds.B.Y);
    hSB := TScrollBar.Init(R);
    hSB.Options := hSB.Options or ofPostProcess;
    hSB.GrowMode := gfGrowHiY + gfGrowLoY;
    Insert(hSB);

    Bounds.Grow(-1,-1);
    DirView := TDirectoryViewer.Init(Bounds, hSB, vSB, TDirectory.Init(Root));

    with DirView do
    begin
      Options := Options or (ofFramed or ofFirstClick);
      Adjust(GetRoot, True);
      GrowMode := gfGrowHiY;
      Update;
    end;
    Insert(DirView);

    { Create the file viewer }
    GetExtent(Bounds);

    Bounds.A.X := Bounds.A.X + ((Width div 3) + Extra) - 1;
    Dec(Bounds.B.Y,3);

    R.Assign(Bounds.B.X-1, Bounds.A.Y+1, Bounds.B.X, Bounds.B.Y-1);
    vSB := TScrollBar.Init(R);
    vSB.Options := vSB.Options or ofPostProcess;
    vSB.GrowMode :=  gfGrowHiY + gfGrowLoX + gfGrowHiX;
    Insert(vSB);

    R.Assign(Bounds.A.X+2, Bounds.B.Y-1, Bounds.B.X-2, Bounds.B.Y);
    hSB := TScrollBar.Init(R);
    hSB.Options := hSB.Options or ofPostProcess;
    hSB.GrowMode := gfGrowHiY + gfGrowLoY + gfGrowHiX;
    hSB.SetRange(0, 40);
    Insert(hSB);

    Bounds.Grow(-1,-1);
    FileView := TFileView.Init(Bounds, hSB, vSB);
    FileView.GrowMode := gfGrowHiY + gfGrowHiX;
    FileView.Options := FileView.Options or ofFramed;
    Insert(FileView);

    Inc(Bounds.A.X, 2);
    Bounds.A.Y := Bounds.B.Y + 1;
    Bounds.B.Y := Bounds.A.Y + 1;
    Insert(TCntView.Init(Bounds));

    Bounds.Move(0,1);
    Insert(TTagView.Init(Bounds));

    SelectNext(False);
  end;

  { decide where to place this window }
  TopWin := Message(Desktop, evBroadcast, cmTopWindow, nil);
  if TopWin <> nil then
  begin
    W.MoveTo(TopWin.Origin.X + 1, TopWin.Origin.Y + 1);
    W.GrowTo(TopWin.Size.X, TopWin.Size.Y);
  end
  else
    W.MoveTo(2,1);

  if Application.ValidView(W) <> nil then
  begin
    Desktop.Insert(W);
    Message(Desktop, evBroadcast, cmNewDir, PRoot);
  end;

  D.Done;
end;


end.
