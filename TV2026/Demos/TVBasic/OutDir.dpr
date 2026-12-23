
program OutDir;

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
  OUTLINE;


const
  Directory = faDirectory; //To preserve the reference to the directory

type
  SearchRec = TSearchRec; //To preserve the name of the old DOS SearchRec
  TDirDlg = class;
  TDirApp = class;

  PDirDlg = TDirDlg;

  TDirDlg = class(TWindow)
    constructor Init(ADirTree: PNode);
  end;

  TDirApp = class(TApplication)
    DirTree: PNode;
    constructor Init;
  end;

function GetDirs(const Path: PathStr): PNode;
var
  S: PathStr;
  DosError: Integer;

  function GetChildren(const Path: PathStr; count : Integer): PNode;
  var
    Cur: PNode;
    addNode : PNode;
    S: SearchRec;
  begin
    Cur := nil;
    //addNode := nil;
    DosError := FindFirst(String(Path + '\*.*'), Directory, S);
    if DosError = 0 then
    begin
      while DosError = 0 do
      begin
        Inc(Count);
        if Count < 15 then
        begin
          if (S.Attr and Directory <> 0) and (S.Name[1] <> '.') then
          begin
            if Length(Path) + Length(S.Name) + 1 < 256 then
              addNode := GetChildren(Path + '\' + shortString(S.Name), 0)
            else
              addNode := nil;
            Cur := NewNode(shortString(S.Name), addNode, Cur);
          end;
          DosError := FindNext(S);
        end
        else
          Break;
      end;
      FindClose(S);
    end;

    GetChildren := Cur;
  end;

begin
  S := Path;
  if S[Length(S)] = '\' then Dec(S[0]);
  Result := NewNode(Path, GetChildren(S, 0), nil);
end;

constructor TDirDlg.Init(ADirTree: PNode);
var
  R: TRect;
  HScrollBar, VScrollBar: PScrollBar;
  Outline: POutline;
begin
  R.Assign(0, 0, 50, 20);
  inherited Init(R, 'Directory Tree', wnNoNumber);
  Options := Options or ofCentered;
  VScrollBar := StandardScrollBar(sbVertical or sbHandleKeyboard);
  HScrollBar := StandardScrollBar(sbHorizontal or sbHandleKeyboard);
  Insert(VScrollBar);
  Insert(HScrollBar);
  R.Grow(-1, -1);
  Outline := POutline.Init(R, HScrollBar, VScrollBar, ADirTree);
  Insert(Outline);
end;

constructor TDirApp.Init;
begin
  SetTextAndBGDColor(TCRTCOLOR.crtcl_LightGreen, TCRTCOLOR.crtcl_Black);
  GotoXY(0, 0);
  PrintStr('***** Please Wait...Generating tree. Loading test directory. *****');
  inherited Init;

  DirTree := GetDirs('C:\');
  InsertWindow(PDirDlg.Init(DirTree));
end;

var
  DirApp: TDirApp;


begin
  try
    DirApp := TDirApp.Init;
    try
      DirApp.Run;
    finally
      DirApp.Done;
    end;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
