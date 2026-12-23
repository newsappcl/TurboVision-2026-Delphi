{ ******************************************************* }
{ }
{ Turbo Pascal Version 7.0 }
{ Standard Objects Unit }
{ Resurrected for Delphi 32/64 bits }
{ }
{ ******************************************************* }

unit Objects;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses
  System.SysUtils, System.Classes, System.AnsiStrings;

const
  { TStream access modes }
  stCreate = $3C00; { Create new file }
  stOpenRead = $3D00; { Read access only }
  stOpenWrite = $3D01; { Write access only }
  stOpen = $3D02; { Read and write access }

  { TStream error codes }
  stOk = 0; { No error }
  stError = -1; { Access error }
  stInitError = -2; { Cannot initialize stream }
  stReadError = -3; { Read beyond end of stream }
  stWriteError = -4; { Cannot expand stream }
  stGetError = -5; { Get of unregistered object type }
  stPutError = -6; { Put of unregistered object type }

  {new}
  stMemory = -7;  { out of memory }
  stFail = -8;    { operation fail }

  { TCollection error codes }
  coIndexError = -1; { Index out of range }
  coOverflow = -2; { Overflow }

  LenBufTxtFile = 256; //buffer típico DOS File Text

type
  { Type conversion records (Compatibilidad con código antiguo) }
  DWORD = Cardinal;
  PDWORD = ^DWORD;
  Longint = Integer;
  PLongint = ^Longint;
  Pint64 = ^int64;
  QWORD = UINT64;
  PQWORD = ^QWORD;

  WordRec = record
    Lo, Hi: Byte;
  end;

  DWordRec = record
    Lo, Hi: Word;
  end;

  TBits32 = array[0..31] of DWord;
  PBits32 = ^TBits32;

  TBits16 = array[0..15] of Word;
  PBits16 = ^TBits16;

  TBits8 = array[0..7] of Byte;
  PBits8 = ^TBits8;

  TWord = record
    WordLo : Byte;
    WordHi : Byte;
  end;

  TDWORD = record
    DWordLo : TWord;
    DWordHi : TWord;
  end;

  PLong = ^TLong;
  TLong = record
    LongLo : Word;
    LongHi : Word;
  end;

  TLongW = record
    LongLo : Word;
    LongHi : Word;
  end;

  TInt = record
    intLo : smallInt;
    intHi : smallInt;
  end;

  TLong64 = record
    L64Lo : LOngint;
    L64Hi : Longint;
  end;

  TQWORD = record
    qLO : TDWORD;
    qHi : TDWORD;
  end;

  TUINT64 = record
    U64Lo : DWORD;
    U64Hi : DWORD;
  end;

  PtrRec = record
    {$IFDEF WIN64}
      Ofs: uint64;
    {$ELSE}
      Ofs: DWord;
    {$ENDIF}
  end;


  T16_32 = record
    case Integer of
      0: (Data: Word); // Ocupa 2 bytes
      1: (
           DataLo: Byte; // Ocupa el byte 0
           DataHi: Byte  // Ocupa el byte 1
         );
  end;

  T16_64 = packed record
    case Integer of
      0: (Data: DWord); // Los 4 bytes completos
      1: (
           DataLo: Word; // Bytes 0 al 1
           DataHi: Word  // Bytes 2 al 3
         );
      2: (
           DataLoLo: Byte; // Bytes 0 a 0
           DataLoHi: Byte; // Bytes 1 a 1
           DataHiLo: Byte; // Bytes 2 a 2
           DataHiHi: Byte  // Bytes 3 y 3
         );
  end;



  TSegOfs = packed record
    {$IFDEF WIN64}
      case Integer of
        0: (Addr : QWORD);  // 8 bytes
        1: (
            RSeg : T16_64;  // 4 Bytes
            ROfs : T16_64;  // 4 Bytes
           );
      end;
    {$ELSE}
      case Integer of
        0: (Addr : DWORD); // 4 bytes
        1: (
            RSeg : T16_32;  // 4 Bytes
            ROfs : T16_32;  // 4 Bytes
           );
      end;
    {$ENDIF}


  TASMReg = packed record
    {$IFDEF WIN64}
      AReg : T16_64;
    {$ELSE}
      AReg : T16_32;
    {$ENDIF}
  end;

  {$IFDEF WIN64}
    TASMSigned = Integer;  // En Win64, DWORD (32-bit) se evalúa con Integer (32-bit con signo)
  {$ELSE}
    TASMSigned = SmallInt; // En Win32, WORD (16-bit) se evalúa con SmallInt (16-bit con signo)
  {$ENDIF}

  {$IFDEF WIN64}
    TASMRegSigned = Int64;
  {$ELSEIF WIN32}
    TASMRegSigned = Integer;
  {$ELSE}
    TASMRegSigned = smallInt;
  {$ENDIF}

  {$IFDEF WIN64}
    TASMRegUNSigned = QWORD;
  {$ELSEIF WIN32}
    TASMRegUNSigned = DWord;
  {$ELSE}
    TASMRegUNSigned = Word;
  {$ENDIF}


  { PtrRec eliminado: En 32/64 bits los punteros son planos, no segmentados }

  { String pointers y tipos base }
  PString = ^ShortString;
  PCharSet = ^TCharSet;
  TCharSet = set of AnsiChar; { Forzamos AnsiChar por el entorno OEM/DOS de TV }

  { General arrays modernos mediante punteros tipados }
  PByteArray = ^TByteArray;
  TByteArray = array [0 .. MaxInt div SizeOf(Byte) - 1] of Byte;
  PWordArray = ^TWordArray;
  TWordArray = array [0 .. MaxInt div SizeOf(Word) - 1] of Word;

  TTVThead = System.Classes.TThread;

type
  PStreamRec = ^TStreamRec;

  TStreamRec = packed record
    ObjType   : DWORD;
    VmtLink   : NativeInt;
    Load      : Pointer;
    Store     : Pointer;
    Next      : PStreamRec;
    ClassName : shortString;
    UnitName  : shortString;
  end;

  //Se utiliza para hologación la definición de estructura "TextRec"
  //original de BP7.
  PTextBuf = ^TextBuf;
  TextBuf = array[0..LenBufTxtFile-1] of ansiChar;
  TextRec = System.TTextRec;
  //TextRec = packed record
    //Handle: NativeUInt;
    //Mode: Word;
    //BufSize: Cardinal;
    //BufPos: Cardinal;
    //BufEnd: Cardinal;
    //BufPtr: PAnsiChar;
    //OpenFunc: Pointer; { Almacena la dirección @WindowOpen }
    //InOutFunc: Pointer; { Almacena la dirección @WindowRead/@WindowWrite }
    //FlushFunc: Pointer;
    //CloseFunc: Pointer;
    //UserData: array [1 .. 32] of Byte;
    //Name: array [0 .. 259] of AnsiChar;
  //end;

  { Punteros procedimentales nativos para el sistema de archivos de Delphi }
  TFileFunc = function(var F: TextRec): Integer;

  { Adelantamos declaraciones de clases }

  ETVSysException = class(Exception);
  ETVCollException = class(Exception);

  TVObject = class;
  TVObjectClass = class of TVObject;
  TStream = class;
  TDosStream = class;
  TBufStream = class;
  TEmsStream = class;
  TMemoryStream = class;
  TWinResourceStream = class;

  TCollection = class;
  TSortedCollection = class;
  TStringCollection = class;
  TStrCollection = class;
  TResourceCollection = class;
  TResourceFile = class;
  TStringList = class;
  TStrListMaker = class;
  TStringLine = class;
  TStreamRecObj = class;


  PObject = TVObject;
  PVObject = PObject;
  PVObjectClass = TVObjectClass;
  PStream = TStream;
  PDosStream = TDosStream;
  PBufStream = TBufStream;
  PEmsStream = TEmsStream;
  PMemoryStream = TMemoryStream;
  PWinResourceStream = TWinResourceStream;

  PCollection = TCollection;
  PSortedCollection = TSortedCollection;
  PStringCollection = TStringCollection;
  PStrCollection = TStrCollection;
  PResourceCollection = TResourceCollection;
  PResourceFile = TResourceFile;
  PStringList = TStringList;
  PStrListMaker = TStrListMaker;
  PStringLine = TStringLine;
  PStreamRecObj = TStreamRecObj;


  { TObject base object mutado a clase nativa de Delphi }

  TVObject = class
  public
    constructor Init; virtual;
    constructor Load(var S: TStream); virtual;
    // procedure Free;
    destructor Done; virtual;
    procedure Store(var S: TStream); virtual;
  end;

  { TStreamRec adaptado para RTTI y punteros nativos de 32/64 bits }
  // PStreamRec = ^TStreamRec;
  // TStreamRec = record
  // ObjType: Word;
  // VmtLink: Pointer; { Cambiado de Word a Pointer para hospedar direcciones reales }
  // Load: function(var S: TStream): TVObject;
  // Store: procedure(var S: TStream; Obj: TVObject);
  // Next: NativeInt;   { NativeInt se adapta automáticamente a 4 u 8 bytes }
  // end;

  { TStream base class }
  TStream = class(TVObject)
  public
    Status: Integer;
    ErrorInfo: Integer;
    constructor Init; override;
    procedure CopyFrom(var S: TStream; Count: Longint);
    procedure Error(Code, Info: Integer); virtual;
    procedure Flush; virtual;
    function GetPos: Int64; virtual;
    { Migrado a Int64 para soportar archivos modernos }
    function GetSize: Int64; virtual;
    procedure Put(P: TVObject);
    function Get: PVObject;
    procedure Read(var Buf; Count: FixedInt); virtual;
    { FixedInt asegura consistencia }
    function ReadStr(const OEMConvert : Boolean = True) : PString;
    function ReadString: String;
    function ReadShortString: shortString;
    procedure Reset;
    procedure Seek(Pos: Int64); virtual;
    function StrRead: PAnsiChar;
    procedure StrWrite(P: PAnsiChar);
    procedure Truncate; virtual;
    procedure Write(var Buf; Count: FixedInt); virtual;
    procedure WriteStr(P: PString); overload;
    procedure WriteStr(P: String); overload;
    procedure WriteStr(P: shortString); overload;

    function GetStreamRec(PObj: PVObject): PStreamRec;
    function GetStreamRecByType(aType: DWORD): PStreamRec;
  end;
  PPtrStream = ^TStream;

  { DOS file name string: Type preservation for file handling}
  FNameStr     = shortstring;
  ComStr       = string[127];        { Command line string }
  FParams      = ComStr;
  PathStr      = string[255];        { File pathname string }
  DirStr       = string[255];        { Drive and directory string }
  shortNameStr = string[8];          { File name string }
  longNameStr  = string[32];         { Long File name string }
  ExtStr       = string[4];          { File extension string }
  longExtStr   = string[8];          { Long File extension string }
  Name8_3      = string[12];

  { TDosStream }
  TDosStream = class(TStream)
  protected
    FStream: TFileStream; { Delegamos el hardware de archivos a la VCL moderna }
  public
    FN : FNameStr;
    constructor Init(FileName: FNameStr; Mode: Word); reintroduce;
    destructor Done; override;
    function GetPos: Int64; override;
    function GetSize: Int64; override;
    procedure Read(var Buf; Count: FixedInt); override;
    procedure Seek(Pos: Int64); override;
    procedure Truncate; override;
    procedure Write(var Buf; Count: FixedInt); override;
    function getFileHandle : THandle;
  end;

  { TBufStream }
  TBufStream = class(TDosStream)
  public
    { TFileStream de Delphi ya incluye buffer interno, mantenemos la interfaz por compatibilidad }
    Buffer: Pointer;
    BufSize: DWORD;
    BufPtr: DWORD;
    BufEnd: DWORD;
    constructor Init(FileName: FNameStr; Mode, Size: DWORD);
    destructor Done; override;
    procedure Flush; override;
    function GetPos: int64; override;
    function GetSize: int64; override;
    procedure Read(var Buf; Count: FixedInt); override;
    procedure Seek(Pos: int64); override;
    procedure Truncate; override;
    procedure Write(var Buf; Count: FixedInt); override;
  end;

  { TEmsStream (Memoria Expandida DOS descartada, mapeada a memoria virtual) }
  TEmsStream = class(TStream)
  protected
    FMemoryStream: System.Classes.TMemoryStream;
  public
    constructor Init(MinSize, MaxSize: Longint); reintroduce;
    destructor Done; override;
    function GetPos: Int64; override;
    function GetSize: Int64; override;
    procedure Read(var Buf; Count: FixedInt); override;
    procedure Seek(Pos: Int64); override;
    procedure Truncate; override;
    procedure Write(var Buf; Count: FixedInt); override;
  end;

  { TMemoryStream }
  TMemoryStream = class(TStream)
  protected
    FMemoryStream: System.Classes.TMemoryStream;
  public
    constructor Init(ALimit: Longint; ABlockSize: Word); reintroduce;
    destructor Done; override;
    function GetPos: Int64; override;
    function GetSize: Int64; override;
    procedure Read(var Buf; Count: FixedInt); override;
    procedure Seek(Pos: Int64); override;
    procedure Truncate; override;
    procedure Write(var Buf; Count: FixedInt); override;
  end;

  TWinResourceStream = class(TStream)
  private
    FResourceData: PByte; // Puntero directo a los bytes en la RAM del .exe
    FResourceSize: Longint;   // Tamaño total del archivo .TVR incrustado
    FPosition: Longint;       // Cursor de posición de lectura interno
  public
    constructor Init(const ResName : shortString; ResType: PString); reintroduce;
    destructor Done; override;
    procedure Read(var Buf; Count: Longint); override;
    procedure Write(var Buf; Count: Longint); override;
    function GetPos: Int64; override;
    function GetSize: Int64; override;
    procedure Seek(Pos: Int64); override;
    procedure Truncate; override;
  end;


  { TCollection types modernos mediante arreglos dinámicos nativos }
  PItemList = ^TItemList;
  TItemList = array [0 .. MaxInt div SizeOf(Pointer) - 1] of Pointer;

  { TCollection object }
  TCollection = class(TVObject)
  public
    FItems: TArray<Pointer>;
    { El hardware de los datos: arreglo dinámico plano }
    Count: Integer;
    Limit: Integer;
    Delta: Integer;
    constructor Init(ALimit, ADelta: Integer); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function At(Index: Integer): Pointer;
    procedure AtDelete(Index: Integer);
    procedure AtFree(Index: Integer);
    procedure AtInsert(Index: Integer; Item: Pointer);
    procedure AtPut(Index: Integer; Item: Pointer);
    procedure Delete(Item: Pointer);
    procedure DeleteAll;
    procedure Error(Code, Info: Integer); virtual;
    function FirstThat(AFuncFarAddr: Pointer; DataTest: Pointer): Pointer;
    function LastThat(AFuncFarAddr: Pointer; DataTest: Pointer): Pointer;
    procedure ForEach(AProcFarAddr: Pointer; DataTest: Pointer);
    procedure Free(Item: Pointer);
    procedure FreeAll;
    procedure FreeItem(Item: Pointer); virtual;
    function GetItem(var S: TStream): Pointer; virtual;
    function IndexOf(Item: Pointer): Integer; virtual;
    procedure Insert(Item: Pointer); virtual;
    procedure Pack;
    procedure Exchange(Indx1, Indx2 : Integer); virtual;
    procedure PutItem(var S: TStream; Item: Pointer); virtual;
    procedure SetLimit(ALimit: Integer); virtual;
    procedure Store(var S: TStream); override;
  end;

  { TSortedCollection object }
  TSortedCollection = class(TCollection)
  public
    Duplicates: Boolean;
    Sorted: Boolean;
    constructor Init(ALimit, ADelta: Integer); reintroduce;
    constructor Load(var S: TStream); override;
    function Compare(Key1, Key2: Pointer): Integer; virtual;
    function IndexOf(Item: Pointer): Integer; override;
    procedure Insert(Item: Pointer); override;
    function KeyOf(Item: Pointer): Pointer; virtual;
    function Search(Key: Pointer; var Index: Integer): Boolean; virtual;
    procedure Store(var S: TStream); override;
    function InsertWithoutSorting(Item: Pointer) : Integer; virtual;
  end;

  { TStringCollection object }
  TStringCollection = class(TSortedCollection)
  public
    function Compare(Key1, Key2: Pointer): Integer; override;
    procedure FreeItem(Item: Pointer); override;
    function GetItem(var S: TStream): Pointer; override;
    procedure PutItem(var S: TStream; Item: Pointer); override;
  end;

  { TStrCollection object }
  TStrCollection = class(TSortedCollection)
  public
    function Compare(Key1, Key2: Pointer): Integer; override;
    procedure FreeItem(Item: Pointer); override;
    function GetItem(var S: TStream): Pointer; override;
    procedure PutItem(var S: TStream; Item: Pointer); override;
  end;

  { TResourceCollection object }
  TResourceCollection = class(TStringCollection)
  public
    procedure FreeItem(Item: Pointer); override;
    function GetItem(var S: TStream): Pointer; override;
    function KeyOf(Item: Pointer): Pointer; override;
    procedure PutItem(var S: TStream; Item: Pointer); override;
  end;

  { TResourceFile object }
  TResourceFile = class(TVObject)
  public
    Stream: PStream;
    Modified: Boolean;
    constructor Init(AStream: PStream); reintroduce;
    destructor Done; override;
    function Count: Integer;
    procedure Delete(Key: shortString);
    procedure Flush;
    function Get(Key: shortString): TVObject;
    function KeyAt(I: Integer): shortString;
    procedure Put(Item: TVObject; Key: shortString);
    function SwitchTo(AStream: TStream; Pack: Boolean): TStream;
  private
    BasePos: Int64;
    IndexPos: Int64;
    Index: TResourceCollection;
  end;

  { TStringList object }
  TStrIndexRec = record
    Key, Count: Word;
    Offset: Longint; { Ampliado a 4 bytes para consistencia de archivos }
  end;

  PStrIndex = ^TStrIndex;
  TStrIndex = array [0 .. 9999] of TStrIndexRec;

  TStringList = class(TVObject)
  public
    CountKey : Integer;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    function Get(Key: Word): shortString;
  private
    Stream: TStream;
    BasePos: Int64;
    IndexSize: Integer;
    Index: PStrIndex;
    procedure ReadStr(var S: shortString; Offset, Skip: Word);
  end;

  { TStrListMaker object }
  TStrListMaker = class(TVObject)
  public
    constructor Init(AStrSize, AIndexSize: DWord); reintroduce;
    constructor Load(var S: TStream); override;
    destructor Done; override;
    procedure Put(Key: Word; S: shortString);
    procedure Store(var S: TStream); override;
  private
    StrPos: Cardinal;
    StrSize: Cardinal;
    Strings: PByteArray;
    IndexPos: Cardinal;
    IndexSize: Cardinal;
    Index: PStrIndex;
    Cur: TStrIndexRec;
    procedure CloseCurrent;
  end;

  TStringLine = class(TVObject)
    Line      : shortString;
    OwnerData : PVObject;
    IsOwner   : Boolean;
    constructor Init(S : shortString); reintroduce; overload;
    constructor Init(S : shortString; AownerData : PVObject;
                     const AIsOwner : Boolean = False); reintroduce; overload;
    constructor Load(var S : TStream); override;
    destructor Done; override;
    procedure Store(var S : TStream); override;
  end;

  TStreamRecObj = class(TVObject)
    constructor Init(AStrmRec : PStreamRec); reintroduce;
    destructor Done; override;
    function ObjType : DWord;
    function VmtLink : Pointer;
    function AddrLoad : Pointer;
    function AddrStore : Pointer;
    function ClassName : shortString;
    function UnitName : shortString;
  private
    StrmRec : PStreamRec;
  end;

{ TSItem: use in classes of the unit DIALOGS.pas}

  PSItem = ^TSItem;
  TSItem = record
    Value: PString;
    Next: PSItem;
  end;

  TFuncFarTest = function(Item: Pointer; DataTest: Pointer): Boolean;
  TProcFarTest = procedure(Item: Pointer; DataTest: Pointer);
  TObjFarTest  = procedure(Sender: TVObject; Item: Pointer; DataTest: Pointer) of object;

  { TPoint object }
  TPoint = record { Mutado a record por eficiencia de paso por valor nativo }
    X, Y: Integer;
    procedure Assign(AX, AY : Integer);
    procedure Copy(P: TPoint);
    procedure Move(ADX, ADY: Integer);
    procedure Grow(ADX, ADY: Integer);
    function Equals(P: TPoint): Boolean;
    function Empty: Boolean;
  end;

  TRect = record
    A, B: TPoint;
    procedure Assign(XA, YA, XB, YB: Integer); overload;
    procedure Assign(PA, PB : TPoint); overload;
    procedure Copy(R: TRect);
    procedure Move(ADX, ADY: Integer);
    procedure Grow(ADX, ADY: Integer);
    procedure ADD(ADX, ADY, BDX, BDY : Integer);
    procedure Intersect(R: TRect);
    procedure Union(R: TRect);
    function Contains(P: TPoint): Boolean;
    function ContainsInclusive(P: TPoint): Boolean;
    function Equals(R: TRect): Boolean;
    function Empty: Boolean;
  end;

  TPoint16 = record
    X, Y : smallInt;   //use Load and Store 16bits resources
    procedure Assign(AX, AY : Integer);
  end;

  TRect16 = record
    A, B: TPoint16;    //use Load and Store 16bits resources
    procedure Assign(XA, YA, XB, YB: Integer);
  end;

  PTMethodPointer = ^TMethodPointer;
  TMethodPointer = record
    Code: Pointer; // Puntero al procedimiento (Store)
    Data: Pointer; // Puntero a la instancia del objeto (P)
  end;
  TStreamStoreProc = procedure(var Stream: TStream) of object;


  { Dynamic string handling routines }

function NewStr(const S: ShortString; const OEMConvert : Boolean = True): PString; overload;
function NewStr(P : PString; const OEMConvert : Boolean = True): PString; overload;
function NewStr(Len : Integer; var Count : Integer): PString; overload;
function NewStr(Len : Integer): PString; overload;

procedure DisposeStr(var P: PString);
function addSItem(Prev : PSItem; strValue : shortString) : PSItem;
procedure DisposeAllSItems(sItems : PSItem; const disposewhithValue : Boolean = False);

procedure Abstract;
procedure RegisterType(var S: TStreamRec);
function GetStreamTypesPtr: PStreamRec;
function GetStreamRecPtr(AObjType: DWORD): PStreamRec;
function GetVMTLinkAndObjType(AObjType: DWORD): NativeInt;
procedure SaveFileStreamRec(PathFile : FNameStr);
function GetFirstObjTypeRegister : DWord;
function GetLastObjTypeRegister : DWord;


procedure WaitTime(const ATime: DWORD);

procedure ExecuteSyncronize;

const
  { Stream error procedure }

  StreamError: Pointer = nil;

  { EMS stream state variables }

  EmsCurHandle: Word = $FFFF;
  EmsCurPage: Word = $FFFF;

  MAX_SIZE_QUEUE = 128 * 1024 * 1024;   //128MB
  MAX_SIZE_FILE_VIEW = $7FFFFFFF;

  NullTWord : TWord = (WordLo : 0; WordHi : 0);
  NullTDWord : TDWORD = (DWordLo : (WordLo : 0; WordHi : 0);
                         DWordHi : (WordLo : 0; WordHi : 0));

  shortSpace   : string[1] = ' ';
  FirstTime : Boolean = True;
  RNullRegister : DWord = 0;


var
  StreamTypes: PStreamRec;
  isWin16: Boolean;
  CONVERT_STRINGS_TO_OEMPAGE: Boolean;
  SAVE_OBJ_REG : Boolean;
  REINIT_OBJ_REG : Boolean;

//*******************************
//*******TOOLS PROC & FUNC*******
//*******************************
procedure MakeDWord32Bits(DDW : DWord; DD32Bits : PBits32);
procedure Make32BitsDWord(var DDW : DWord; DD32Bits : PBits32);
procedure MakeWord16Bits(DW : Word; DW16Bits : PBits16);
procedure Make16BitsWord(var DW : Word; DW16Bits : PBits16);
procedure MakeByte8Bits(DB : Byte; DB8Bits : PBits8);
procedure Make8BitsByte(var DB : Byte; DB8Bits : PBits8);
function BH(B: Byte) : shortstring;
function WH(w: Word) : shortstring;
function LH(L : Longint) : shortstring;
function QH(Q : int64) : shortstring;
function ClearHexdecimal(SHex : shortString) : shortString;
function SwapWord(var W : Word) : Word;
function SwapLong(var L : Longint) : Longint;
function SwapLongAll(var L : Longint) : Longint;
function SwapLong64(var L64 : TLong64) : TLong64;
function SwapLong64All(var L64 : TLong64) : TLong64;
function SwapDouble(var DD : Double) : Double;
procedure XCHG(var Val1, Val2 : Byte); overload;
procedure XCHG(var Val1, Val2 : WORD); overload;
procedure XCHG(var Val1, Val2 : DWORD); overload;
procedure XCHG(var Val1, Val2 : QWORD); overload;
procedure USUB(Val1, Val2 : Byte; var Result : Byte); overload;
procedure USUB(Val1, Val2 : Word; var Result : Word); overload;
procedure USUB(Val1, Val2 : DWORD; var Result : DWORD); overload;
procedure USUB(Val1, Val2 : QWORD; var Result : QWORD); overload;
procedure UNOT(Val : Byte; var Result : Byte); overload;
procedure UNOT(Val : Word; var Result : Word); overload;
procedure UNOT(Val : DWORD; var Result : DWORD); overload;
procedure UNOT(Val : QWORD; var Result : QWORD); overload;

 { Stream & File collection tools }
function StringToStream(var S : TStream; Value : String) : Integer; overload;
function StringToStream(var S : TStream; Value : shortString) : Integer; overload;
function StreamToString(var S : TStream; var Value : String) : Integer; overload;
function StreamToString(var S : TStream; var Value : shortString) : Integer; overload;

function FileToCollection(AFileName : FNameStr; var PColl : PCollection) : DWord;
function CollectionToFile(AFileName : FNameStr; PColl : PCollection) : DWord;
function FileToObject(AFileName : FNameStr; var PObj : PVObject) : DWord;
function ObjectToFile(AFileName : FNameStr; PObj : PVObject) : DWord;

function ObjectToEndOfFile(AFileName : FNameStr; PObj : PVObject) : DWord;
function ObjectsToCollectionFromFile(AFileName : FNameStr; var PColl : PCollection) : DWord;

function FileToBuffer(const AFileName : PathStr; var SizeFile : int64; var AMsg : shortString) : Pointer;

function getListWinReg(const WINHKEY : System.UIntPtr; const MaxLenKey : Integer = 10) : TCollection;



const
  { Stream registration records }

  RCollection: TStreamRec = (ObjType: 50; VmtLink: 0;
    // NativeInt(TypeOf(TCollection));
    Load: @TCollection.Load; Store: @TCollection.Store; Next: nil);

  RStringCollection: TStreamRec = (ObjType: 51; VmtLink: 0;
    // NativeInt(TypeOf(TStringCollection));
    Load: @TStringCollection.Load; Store: @TStringCollection.Store; Next: nil);

  RStrCollection: TStreamRec = (ObjType: 69; VmtLink: 0;
    // NativeInt(TypeOf(TStrCollection));
    Load: @TStrCollection.Load; Store: @TStrCollection.Store; Next: nil);

  RStringList: TStreamRec = (ObjType: 52; VmtLink: 0;       //
    // NativeInt(TypeOf(TStringList));
    Load: @TStringList.Load; Store: nil; Next: nil);

  RStrListMaker: TStreamRec = (ObjType: 52; VmtLink: 0;
    // NativeInt(TypeOf(TStrListMaker));
    Load: nil; Store: @TStrListMaker.Store; Next: nil);

  RStringLine: TStreamRec = (ObjType: 54; VmtLink: 0;
    // NativeInt(TypeOf(TStringLine));
    Load: @TStringLine.Load; Store: @TStringLine.Store; Next: nil);

implementation

uses System.Win.Registry, Memory, DRIVERS;

const
  A32Bits : array[0..31] of Dword =    ($00000001, $00000002, $00000004, $00000008, $00000010, $00000020,
                                        $00000040, $00000080, $00000100, $00000200, $00000400, $00000800,
                                        $00001000, $00002000, $00004000, $00008000, $00010000, $00020000,
                                        $00040000, $00080000, $00100000, $00200000, $00400000, $00800000,
                                        $01000000, $02000000, $04000000, $08000000, $10000000, $20000000,
                                        $40000000, $80000000);

  A16Bits : array[0..15] of Word= (1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768);
  A8Bits  : array[0..07] of Byte= (1, 2, 4, 8, 16, 32, 64, 128);

{ Private resource manager types }
  RStreamMagic: DWord = $52504246; { 'FBPR' }
  RStreamBackLink: DWord = $4C424246; { 'FBBL' }

type
  PResourceItem = ^TResourceItem;
  TResourceItem = packed record
    Pos: Longint;
    Size: Longint;
    Key: shortString;
  end;

  TDataToCopyResource = packed record
    Stream, AStream : PSTream;
    BasePos, NewBasePos: int64;
  end;

var
  StrmRecList : PCollection;




{ ******************************************************* }
{ TVObject Base Class Implementation }
{ ******************************************************* }

constructor TVObject.Init;
begin
  inherited Create; { Inicializa la clase base universal de Delphi }
end;

constructor TVObject.Load(var S: TStream);
begin
  //Abstract;
end;

destructor TVObject.Done;
begin
  { El destructor Done actúa como el destructor clásico. }
  { En Delphi las clases se destruyen invocando a Destroy de forma nativa }
  inherited Destroy;
end;

procedure TVObject.Store(var S: TStream);
begin
  Abstract;
end;

{ ******************************************************* }
{ Dynamic String Handling Routines }
{ ******************************************************* }

function NewStr(const S: ShortString; const OEMConvert : Boolean = True): PString; overload;
var
  L : smallInt;
begin
  if S = '' then
    Result := nil
  else
  begin
    L := Length(S);
    Memory.NewBuffer(Pointer(Result), L + 1);
    if Result <> nil then
    begin
      Move(S[0], Result^[0], L+1);
      if (CONVERT_STRINGS_TO_OEMPAGE) and (OEMConvert) then
        Result^ := ConvertAnsiToOEMPAGE(Result^);
    end;
  end;
end;

function NewStr(P : PString; const OEMConvert : Boolean = True): PString;
begin
  if P = nil then
    Result := nil
  else
    Result := NewStr(shortString(P^), OEMConvert);
end;

function NewStr(Len : Integer; var Count : Integer): PString;
begin
  Result := nil;
  if Len > 255 then
    Len := 255;
  if Len > 0 then
  begin
    Memory.NewBuffer(Pointer(Result), Len+1);
    Result^ := '';
  end;
  Count := Len;
end;

function NewStr(Len : Integer): PString;
var
  C : Integer;
begin
  Result := NewStr(Len, C);
end;

procedure DisposeStr(var P: PString);
begin
  if P <> nil then
  begin
    Memory.DisposeBuffer(Pointer(P));
    P := nil;
  end;
end;

{
  PSItem = ^TSItem;
  TSItem = record
    Value: PString;
    Next: PSItem;
  end;

}

function addSItem(Prev : PSItem; strValue : shortString) : PSItem;
var
  P : Pointer;
begin
  Memory.NewBuffer(P, SizeOf(TSItem));
  Result := P;
  Result^.Value := NewStr(strValue);
  Result^.Next := nil;
  if Prev <> nil then
    Prev^.Next := Result;
end;

procedure DisposeAllSItems(sItems : PSItem; const disposewhithValue : Boolean = False);
var
  P : Pointer;
begin
  while sItems <> nil do
  begin
    P := sItems;
    if disposewhithValue then
      DisposeStr(sItems^.Value);
    sItems := sItems^.Next;
    Memory.DisposeBuffer(P);
  end;
end;


{ ******************************************************* }
{ TPoint & TRect Geometric Implementation (Record) }
{ ******************************************************* }

    //X, Y: Integer;
procedure TPoint.Assign(AX, AY : Integer);
begin
  X := AX;
  Y := AY;
end;

procedure TPoint.Copy(P: TPoint);
begin
  Self := P;
end;

procedure TPoint.Move(ADX, ADY: Integer);
begin
  Inc(X, ADX);
  Inc(Y, ADY);
end;

procedure TPoint.Grow(ADX, ADY: Integer);
begin
  Dec(X, ADX);
  Dec(Y, ADY);
end;

function TPoint.Equals(P: TPoint): Boolean;
begin
  Result := (X = P.X) and (Y = P.Y);
end;

function TPoint.Empty: Boolean;
begin
  Result := (X = 0) and (Y = 0);
end;

procedure TRect.Assign(XA, YA, XB, YB: Integer);
begin
  A.X := XA;
  A.Y := YA;
  B.X := XB;
  B.Y := YB;
end;

procedure TRect.Assign(PA, PB : TPoint);
begin
  A := PA;
  B := PB;
end;

procedure TRect.Copy(R: TRect);
begin
  Self := R;
end;

procedure TRect.Move(ADX, ADY: Integer);
begin
  Inc(A.X, ADX);
  Inc(A.Y, ADY);
  Inc(B.X, ADX);
  Inc(B.Y, ADY);
end;

procedure TRect.Grow(ADX, ADY: Integer);
begin
  Dec(A.X, ADX);
  Dec(A.Y, ADY);
  Inc(B.X, ADX);
  Inc(B.Y, ADY);
end;

procedure TRect.ADD(ADX, ADY, BDX, BDY : Integer);
begin
  Inc(A.X, ADX);
  Inc(A.Y, ADY);
  Inc(B.X, BDX);
  Inc(B.Y, BDY);
end;

procedure TRect.Intersect(R: TRect);
begin
  if A.X < R.A.X then
    A.X := R.A.X;
  if A.Y < R.A.Y then
    A.Y := R.A.Y;
  if B.X > R.B.X then
    B.X := R.B.X;
  if B.Y > R.B.Y then
    B.Y := R.B.Y;
  if (A.X > B.X) or (A.Y > B.Y) then
    Assign(0, 0, 0, 0);
end;

procedure TRect.Union(R: TRect);
begin
  if Empty then
    Self := R
  else if not R.Empty then
  begin
    if A.X > R.A.X then
      A.X := R.A.X;
    if A.Y > R.A.Y then
      A.Y := R.A.Y;
    if B.X < R.B.X then
      B.X := R.B.X;
    if B.Y < R.B.Y then
      B.Y := R.B.Y;
  end;
end;

function TRect.Contains(P: TPoint): Boolean;
begin
  Result := (P.X >= A.X) and (P.X < B.X) and (P.Y >= A.Y) and (P.Y < B.Y);
end;

function TRect.ContainsInclusive(P: TPoint): Boolean;
begin
  Result := (P.X >= A.X) and (P.X <= B.X) and (P.Y >= A.Y) and (P.Y <= B.Y);
end;

function TRect.Equals(R: TRect): Boolean;
begin
  Result := (A.X = R.A.X) and (A.Y = R.A.Y) and (B.X = R.B.X) and (B.Y = R.B.Y);
end;

function TRect.Empty: Boolean;
begin
  Result := (A.X >= B.X) or (A.Y >= B.Y);
end;


       //use Load and Store 16bits resources
procedure TPoint16.Assign(AX, AY : Integer);
begin
  X := AX;
  Y := AY;
end;

procedure TRect16.Assign(XA, YA, XB, YB: Integer);
begin
  A.Assign(XA, YA);
  B.Assign(XB, YB);
end;


{ ******************************************************* }
{ TStream Base Class Implementation }
{ ******************************************************* }

constructor TStream.Init;
begin
  inherited Init;
  Status := stOk;
  ErrorInfo := 0;
end;

procedure TStream.CopyFrom(var S: TStream; Count: Longint);
var
  Buffer: PByteArray;
  NumToRead: FixedInt;
  // NumRead: FixedInt;
const
  MaxBufSize = 1 * 1024 * 1024;    //1mb
begin
  if Status <> stOk then
    Exit;
  Memory.NewBuffer(Pointer(Buffer), MaxBufSize);
  try
    while (Count > 0) and (Status = stOk) do
    begin
      if Count > MaxBufSize then
        NumToRead := MaxBufSize
      else
        NumToRead := Count;
      S.Read(Buffer^, NumToRead);
      if S.Status <> stOk then
      begin
        Error(S.Status, S.ErrorInfo);
        Break;
      end;
      Write(Buffer^, NumToRead);
      Dec(Count, NumToRead);
    end;
  finally
    Memory.DisposeBuffer(Pointer(Buffer));
  end;
end;

procedure TStream.Error(Code, Info: Integer);
begin
  Status := Code;
  ErrorInfo := Info;
  if Assigned(StreamError) then
    TProcedure(StreamError); { Dispara el puntero de error global de TV }
end;

procedure TStream.Flush;
begin
  { Clase abstracta, la implementación ocurre en las clases hijas }
end;

procedure TStream.Put(P: PVObject);
var
  PtrStreamRec: PStreamRec;
  SizeWrite: DWORD;
  StoreMethod: TStreamStoreProc;

  procedure PutNil;
  var
    ObjNil : TDWord;
  begin
    ObjNil := nullTDWord;
    Self.Write(ObjNil, SizeWrite);
  end;

begin
  if isWin16 then
    SizeWrite := SizeOf(Word)
  else
    SizeWrite := SizeOf(DWORD);

  if P = nil then
    PtrStreamRec := nil
  else
    PtrStreamRec := Self.GetStreamRec(P);

  if PtrStreamRec = nil then
  begin
    PutNil;
  end
  else begin
    Self.Write(PtrStreamRec^.ObjType, SizeWrite);
    if (Self.Status <> stOk) or (PtrStreamRec^.Store = nil) then
    begin
      Self.Error(stPutError, PtrStreamRec^.ObjType);
      Exit;
    end;
    StoreMethod := TStreamStoreProc(Memory.ProcedureToMethod(P, PtrStreamRec^.Store));
    StoreMethod(Self);
  end;
end;

function TStream.Get: PVObject;
var
  ObjCode: DWORD;
  SizeRead: DWORD;
  PtrStreamRec: PStreamRec;
  ClassRef: TVObjectClass;
begin
  Result := nil;
  ObjCode := 0;

  if isWin16 then
    SizeRead := SizeOf(Word)
  else
    SizeRead := SizeOf(DWORD);

  Self.Read(ObjCode, SizeRead);
  if (ObjCode = 0) or (Self.Status <> stOk) then Exit;

  PtrStreamRec := StreamTypes;
  while (PtrStreamRec <> nil) and (PtrStreamRec^.ObjType <> ObjCode) do
    PtrStreamRec := PtrStreamRec^.Next;

  if (PtrStreamRec = nil) or (PtrStreamRec^.Load = nil) then
  begin
    Self.Error(stGetError, ObjCode);
    Exit;
  end;

  ClassRef := TVObjectClass(PtrStreamRec^.VmtLink);
  Result := ClassRef.Load(Self);
end;

function TStream.GetPos: Int64;
begin
  Abstract;
  Result := -1;
end;

function TStream.GetSize: Int64;
begin
  Abstract;
  Result := -1;
end;

procedure TStream.Read(var Buf; Count: FixedInt);
begin
  Abstract;
end;

// PString apunta a un shortstring
function TStream.ReadStr(const OEMConvert : Boolean = True) : PString;
var
  L: Byte;
  S: ShortString;
begin
  Result := nil;
  if Status <> stOk then
    Exit;
  Read(L, 1);
  if Status = stOk then
  begin
    SetLength(S, L);
    if L > 0 then
      Read(S[1], L);
    Result := NewStr(S, OEMConvert);
  end;
end;

function TStream.ReadString: String; //UNICODE String
begin
  StreamToString(Self, Result);
end;

function TStream.ReadShortString: shortString;
begin
  StreamToString(Self, Result);
end;

procedure TStream.Reset;
begin
  Status := stOk;
  ErrorInfo := 0;
end;

procedure TStream.Seek(Pos: Int64);
begin
  Abstract;
end;

function TStream.StrRead: PAnsiChar;
var
  L: Word;
begin
  Result := nil;
  if Status <> stOk then
    Exit;
  Read(L, SizeOf(Word));
  if (Status = stOk) and (L > 0) then
  begin
    Memory.NewBuffer(Pointer(Result), L + 1);
    //GetMem(Result, L + 1);
    Read(Result^, L);
    Result[L] := #0; { Forzamos terminación nula para PAnsiChar moderno }
  end;
end;

procedure TStream.StrWrite(P: PAnsiChar);
var
  L: Word;
begin
  if Status <> stOk then
    Exit;
  if P = nil then
  begin
    L := 0;
    Write(L, SizeOf(Word));
  end
  else
  begin
    L := System.AnsiStrings.StrLen(P);
    Write(L, SizeOf(Word));
    Write(P^, L);
  end;
end;

procedure TStream.Truncate;
begin
  Abstract;
end;

procedure TStream.Write(var Buf; Count: FixedInt);
begin
  Abstract;
end;

procedure TStream.WriteStr(P: PString);
var
  L: Byte;
begin
  if Status <> stOk then
    Exit;
  if (P = nil) or (P^ = '') then
  begin
    L := 0;
    Write(L, 1);
  end
  else
  begin
    L := Length(P^);
    Write(L, 1);
    Write(P^[1], L);
  end;
end;

procedure TStream.WriteStr(P: String);
begin
  StringToStream(Self, P);
end;

procedure TStream.WriteStr(P: shortString);
begin
  StringToStream(Self, P);
end;

// private

function TStream.GetStreamRec(PObj: PVObject): PStreamRec;
var
  P: PStreamRec;
  aVmt: NativeInt;
  ClassRef: System.TClass;
begin
  Result := nil;
  if (PObj = nil) then
    Exit;

  //Recorremos la lista de clases del tipo de PObj
  //Hasta encontrar una clase de refeencia que concuerde con el VMT Link registrado
  ClassRef := PObj.ClassType;

  while (ClassRef <> nil) and (Result = nil) do
  begin
    aVmt := NativeInt(ClassRef);
    // Recorremos la lista enlazada global StreamTypes en búsca de ClassRef
    //que concuerde con el VMT registrado.
    P := StreamTypes;
    while (P <> nil) do
    begin
      if (P^.VmtLink = aVmt) then
      begin
        Result := P;
        Break; // Encontrado, salimos del bucle
      end;
      P := P^.Next;
    end;
    ClassRef := ClassRef.ClassParent;
  end;
end;

function TStream.GetStreamRecByType(aType: DWORD): PStreamRec;
var
  P: PStreamRec;
begin
  Result := nil;
  if (aType <> 0) then
  begin
    P := StreamTypes;
    while (P <> nil) and (Result = nil) do
    begin
      if (P^.ObjType = aType) then
      begin
        Result := P;
        Break;
      end;
      P := P^.Next;
    end;
  end;
end;

{ ******************************************************* }
{ TDosStream Implementation }
{ ******************************************************* }

constructor TDosStream.Init(FileName: FNameStr; Mode: Word);
var
  strName : String;
  shPath  : FNameStr;
begin
  inherited Init;
  shPath := FileName;
  FN     := shPath;

  if IsENabledConvertANSIFileNameToOEMPage then
    ConvertOEMPAGEToAnsi(@shPath[1], Length(shPath));

  strName := String(shPath);
  try
    case Mode of
      stCreate:
        FStream := TFileStream.Create(strName, fmCreate);
      stOpenRead:
        FStream := TFileStream.Create(strName, fmOpenRead or fmShareDenyWrite);
      stOpenWrite:
        FStream := TFileStream.Create(strName, fmOpenWrite or fmShareDenyNone);
      stOpen:
        FStream := TFileStream.Create(strName, fmOpenReadWrite or fmShareDenyNone);
    else
      Error(stInitError, Mode);
      Exit;
    end;
  except
    on E: Exception do
    begin
      // Error(stInitError, intfsFailure);
      Error(stInitError, Mode);
    end;
  end;
end;

destructor TDosStream.Done;
begin
  if Assigned(FStream) then
    FreeAndNil(FStream);
  inherited Done;
end;

function TDosStream.GetPos: Int64;
begin
  if Status <> stOk then
    Result := 0
  else
    Result := FStream.Position;
end;

function TDosStream.GetSize: Int64;
begin
  if Status <> stOk then
    Result := 0
  else
    Result := FStream.Size;
end;

procedure TDosStream.Read(var Buf; Count: FixedInt);
begin
  if Status <> stOk then
    Exit;
  if FStream.Read(Buf, Count) <> Count then
    Error(stReadError, 0);
end;

procedure TDosStream.Seek(Pos: Int64);
begin
  if Status <> stOk then
    Exit;
  FStream.Position := Pos;
end;

procedure TDosStream.Truncate;
begin
  if Status <> stOk then
    Exit;
  FStream.Size := FStream.Position;
end;

procedure TDosStream.Write(var Buf; Count: FixedInt);
begin
  if Status <> stOk then
    Exit;
  if FStream.Write(Buf, Count) <> Count then
    Error(stWriteError, 0);
end;

function TDosStream.getFileHandle : THandle;
begin
  if assigned(FStream) then
    Result := FStream.Handle
  else
    Result := INVALID_HANDLE_VALUE;
end;

{ ******************************************************* }
{ TBufStream & TMemoryStream Implementation }
{ ******************************************************* }

constructor TBufStream.Init(FileName: FNameStr; Mode, Size: DWord);
begin
  { El TFileStream moderno de Windows ya maneja buffers por hardware de disco }
  { Mantenemos la interfaz clásica redirigiéndola a la optimización de Win32 }
  inherited Init(FileName, Mode);
  BufSize := Size;
  BufPtr := 0;
  BufEnd := 0;
  Memory.NewBuffer(Buffer, Size);
end;

procedure TBufStream.Flush;
begin
  inherited Flush;
  BufPtr := 0;
  BufEnd := 0;
end;

destructor TBufStream.Done;
begin
  Memory.DisposeBuffer(Buffer);
  inherited Done;
end;

function TBufStream.GetPos: int64;
begin
  Result := inherited GetPos;
end;

function TBufStream.GetSize: int64;
begin
  Result := inherited GetSize;
end;

procedure TBufStream.Read(var Buf; Count: FixedInt);
begin
  inherited Read(Buf, Count);
end;

procedure TBufStream.Seek(Pos: int64);
begin
  inherited Seek(Pos);
end;

procedure TBufStream.Truncate;
begin
  inherited Truncate;
end;

procedure TBufStream.Write(var Buf; Count: FixedInt);
begin
  inherited Write(Buf, Count);
end;


{ --- TMemoryStream --- }

constructor TMemoryStream.Init(ALimit: Longint; ABlockSize: Word);
begin
  inherited Init;
  FMemoryStream := System.Classes.TMemoryStream.Create;
end;

destructor TMemoryStream.Done;
begin
  if Assigned(FMemoryStream) then
    FreeAndNil(FMemoryStream);
  inherited Done;
end;

function TMemoryStream.GetPos: Int64;
begin
  if Status <> stOk then
    Result := 0
  else
    Result := FMemoryStream.Position;
end;

function TMemoryStream.GetSize: Int64;
begin
  if Status <> stOk then
    Result := 0
  else
    Result := FMemoryStream.Size;
end;

procedure TMemoryStream.Read(var Buf; Count: FixedInt);
begin
  if Status <> stOk then
    Exit;
  if FMemoryStream.Read(Buf, Count) <> Count then
    Error(stReadError, 0);
end;

procedure TMemoryStream.Seek(Pos: Int64);
begin
  if Status <> stOk then
    Exit;
  FMemoryStream.Position := Pos;
end;

procedure TMemoryStream.Truncate;
begin
  if Status <> stOk then
    Exit;
  FMemoryStream.Size := FMemoryStream.Position;
end;

procedure TMemoryStream.Write(var Buf; Count: FixedInt);
begin
  if Status <> stOk then
    Exit;
  if FMemoryStream.Write(Buf, Count) <> Count then
    Error(stWriteError, 0);
end;

{ --- TEmsStream (Redireccionado a Memoria Virtual por desuso de EMS) --- }

constructor TEmsStream.Init(MinSize, MaxSize: Longint);
begin
  inherited Init;
  FMemoryStream := System.Classes.TMemoryStream.Create;
end;

destructor TEmsStream.Done;
begin
  if Assigned(FMemoryStream) then
    FreeAndNil(FMemoryStream);
  inherited Done;
end;

function TEmsStream.GetPos: Int64;
begin
  if Status <> stOk then
    Result := 0
  else
    Result := FMemoryStream.Position;
end;

function TEmsStream.GetSize: Int64;
begin
  if Status <> stOk then
    Result := 0
  else
    Result := FMemoryStream.Size;
end;

procedure TEmsStream.Read(var Buf; Count: FixedInt);
begin
  if Status <> stOk then
    Exit;
  if FMemoryStream.Read(Buf, Count) <> Count then
    Error(stReadError, 0);
end;

procedure TEmsStream.Seek(Pos: Int64);
begin
  if Status <> stOk then
    Exit;
  FMemoryStream.Position := Pos;
end;

procedure TEmsStream.Truncate;
begin
  if Status <> stOk then
    Exit;
  FMemoryStream.Size := FMemoryStream.Position;
end;

procedure TEmsStream.Write(var Buf; Count: FixedInt);
begin
  if Status <> stOk then
    Exit;
  if FMemoryStream.Write(Buf, Count) <> Count then
    Error(stWriteError, 0);
end;

{ --- TWinResourceStream --- }
{ ** LOADS RESOURCES FROM THE EXECUTABLE ** }

{ TWinResourceStream }

constructor TWinResourceStream.Init(const ResName : shortString; ResType: PString);
var
  HResInfo: THRSRC;
  HResData: THGLOBAL;
begin
  inherited Init;
  FPosition := 0;
  FResourceData := nil;
  FResourceSize := 0;
  Status := stOk;
  HResInfo := DRIVERS.FindResourceFromWinAPI(HInstance, ResName, ResType);
  if HResInfo = 0 then
  begin
    Status := stInitError; // No se encontró el recurso incrustado
    Exit;
  end;
  FResourceSize := DRIVERS.SizeOfResourceFromWinAPI(HInstance, HResInfo);

  HResData := LoadResourceFromWinAPI(HInstance, HResInfo);
  if HResData = 0 then
  begin
    Status := stInitError;
    Exit;
  end;
  FResourceData := LockResourceFromWinAPI(HResData);
  if FResourceData = nil then
    Status := stInitError;
end;

destructor TWinResourceStream.Done;
begin
  // El sistema operativo Windows libera automáticamente los recursos del PE al cerrar el proceso,
  // por lo que no es necesario liberar FResourceData manualmente.
  inherited Done;
end;

procedure TWinResourceStream.Read(var Buf; Count: Longint);
begin
  if Status <> stOk then Exit;
  if Count <= 0 then Exit;
  if FPosition + Count > FResourceSize then
  begin
    Count := FResourceSize - FPosition;
    Status := stReadError; // Se intentó leer fuera de los límites
  end;

  if Count > 0 then
  begin
    Move(FResourceData[FPosition], Buf, Count);
    Inc(FPosition, Count);
  end;
end;

procedure TWinResourceStream.Write(var Buf; Count: Longint);
begin
  // Un recurso incrustado en el ejecutable de Windows es de SÓLO LECTURA en tiempo de ejecución.
  // Intentar escribir en él generaría un error de violación de acceso de hardware.
  Status := stWriteError;
end;

function TWinResourceStream.GetPos: Int64;
begin
  Result := FPosition;
end;

function TWinResourceStream.GetSize: Int64;
begin
  Result := FResourceSize;
end;

procedure TWinResourceStream.Seek(Pos: Int64);
begin
  if Status <> stOk then Exit;
  if Pos < 0 then Pos := 0;
  if Pos > FResourceSize then
    Pos := FResourceSize;
  FPosition := Pos;
end;

procedure TWinResourceStream.Truncate;
begin
  Status := stWriteError;
end;


{ ******************************************************* }
{ TCollection Implementation }
{ ******************************************************* }

constructor TCollection.Init(ALimit, ADelta: Integer);
begin
  inherited Init;
  Count := 0;
  Delta := ADelta;
  SetLimit(ALimit);
end;

constructor TCollection.Load(var S: TStream);
var
  ALimit, ACount: Integer;
  I: Integer;
begin
  inherited Init;
  if not OBJECTS.isWin16 then
  begin
    S.Read(ACount, SizeOf(Integer));
    S.Read(ALimit, SizeOf(Integer));
    S.Read(Delta, SizeOf(Integer));
  end
  else begin
    ALimit := 0;
    ACount := 0;
    Delta := 0;
    S.Read(TLong(ACount).LongLo, SizeOf(smallInt));
    S.Read(TLong(ALimit).LongLo, SizeOf(smallInt));
    S.Read(TLong(Delta).LongLo, SizeOf(smallInt));
  end;
  Count := 0;
  SetLimit(ALimit);
  for I := 0 to ACount - 1 do
    Insert(GetItem(S));
end;

destructor TCollection.Done;
begin
  FreeAll;
  SetLimit(0);
  inherited Done;
end;

function TCollection.At(Index: Integer): Pointer;
begin
  if (Index < 0) or (Index >= Count) then
  begin
    Error(coIndexError, Index);
    Result := nil;
  end
  else
    Result := FItems[Index];
end;

procedure TCollection.AtDelete(Index: Integer);
var
  I: Integer;
begin
  if (Index < 0) or (Index >= Count) then
  begin
    Error(coIndexError, Index);
    Exit;
  end;

  { Desplazamiento lineal de punteros en el arreglo dinámico }
  for I := Index to Count - 2 do
    FItems[I] := FItems[I + 1];

  Dec(Count);
  FItems[Count] := nil;
end;

procedure TCollection.AtFree(Index: Integer);
var
  Item: Pointer;
begin
  Item := At(Index);
  if Item <> nil then
  begin
    AtDelete(Index);
    FreeItem(Item);
  end;
end;

procedure TCollection.AtInsert(Index: Integer; Item: Pointer);
var
  I: Integer;
begin
  if (Index < 0) or (Index > Count) then
  begin
    Error(coIndexError, Index);
    Exit;
  end;
  if Count = Limit then
    SetLimit(Count + Delta);
  if Count < Limit then
  begin
    for I := Count downto Index + 1 do
      FItems[I] := FItems[I - 1];
    FItems[Index] := Item;
    Inc(Count);
  end
  else
    Error(coOverflow, 0);
end;

procedure TCollection.AtPut(Index: Integer; Item: Pointer);
begin
  if (Index < 0) or (Index >= Count) then
  begin
    Error(coIndexError, Index);
    Exit;
  end;
  FItems[Index] := Item;
end;

procedure TCollection.Delete(Item: Pointer);
var
  Idx: Integer;
begin
  Idx := IndexOf(Item);
  if Idx >= 0 then
    AtDelete(Idx);
end;

procedure TCollection.DeleteAll;
begin
  Count := 0;
end;

procedure TCollection.Error(Code, Info: Integer);
begin
  { Lógica de manejo de errores de colección heredable }
  raise EListError.CreateFmt('Error de Colección TV: Código %d, Info %d',
    [Code, Info]);
end;

function TCollection.FirstThat(AFuncFarAddr: Pointer;
  DataTest: Pointer): Pointer;
var
  I: Integer;
  FuncFar: TFuncFarTest;
begin
  Result := nil;
  FuncFar := TFuncFarTest(AFuncFarAddr);
  for I := 0 to Count - 1 do
  begin
    if FuncFar(FItems[I], DataTest) then
    begin
      Result := FItems[I];
      Exit;
    end;
  end;
end;

function TCollection.LastThat(AFuncFarAddr: Pointer; DataTest: Pointer)
  : Pointer;
var
  I: Integer;
  FuncFar: TFuncFarTest;
begin
  Result := nil;
  FuncFar := TFuncFarTest(AFuncFarAddr);
  for I := Count - 1 downto 0 do
  begin
    if FuncFar(FItems[I], DataTest) then
    begin
      Result := FItems[I];
      Exit;
    end;
  end;
end;

procedure TCollection.ForEach(AProcFarAddr: Pointer; DataTest: Pointer);
var
  I: Integer;
  ProcFar: TProcFarTest;
begin
  ProcFar := TProcFarTest(AProcFarAddr);
  for I := 0 to Count - 1 do
    ProcFar(FItems[I], DataTest);
end;

procedure TCollection.Free(Item: Pointer);
begin
  Delete(Item);
  if Item <> nil then
    FreeItem(Item);
end;

procedure TCollection.FreeAll;
var
  I: Integer;
begin
  for I:=Count-1 downto 0 do
  begin
    if FItems[I] <> nil then
    begin
      try
        FreeItem(FItems[I]);
      except
        on E:Exception do
        begin

        end;
      end;
      FItems[I] := nil;
    end;
  end;
  Count := 0;
end;

procedure TCollection.FreeItem(Item: Pointer);
begin
  if Item <> nil then
    TVObject(Item).Done; { Asume por defecto objetos TVObject }
end;

function TCollection.GetItem(var S: TStream): Pointer;
begin
  Result := S.Get;
end;

function TCollection.IndexOf(Item: Pointer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to Count - 1 do
  begin
    if FItems[I] = Item then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

procedure TCollection.Insert(Item: Pointer);
begin
  AtInsert(Count, Item);
end;

procedure TCollection.Pack;
var
  I, J: Integer;
begin
  J := 0;
  for I := 0 to Count - 1 do
  begin
    if FItems[I] <> nil then
    begin
      if I <> J then
        FItems[J] := FItems[I];
      Inc(J);
    end;
  end;
  Count := J;
end;

procedure TCollection.Exchange(Indx1, Indx2 : Integer);
var
  P : Pointer;
begin
  if (Indx1 < 0) or (Indx1 > Count-1) then Exit;
  if (Indx2 < 0) or (Indx2 > Count-1) then Exit;
  if (Indx1 = Indx2) then Exit;

  P := FItems[Indx1];
  FItems[Indx1] := FItems[Indx2];
  FItems[Indx2] := P;
end;

procedure TCollection.PutItem(var S: TStream; Item: Pointer);
begin
  S.Put(TVObject(Item));
end;

procedure TCollection.SetLimit(ALimit: Integer);
begin
  if ALimit < Count then
    ALimit := Count;
  if ALimit <> Limit then
  begin
    SetLength(FItems, ALimit);
    Limit := ALimit;
  end;
end;

procedure TCollection.Store(var S: TStream);
var
  I: Integer;
begin
  if not OBJECTS.isWin16 then
  begin
    S.Write(Count, SizeOf(Integer));
    S.Write(Limit, SizeOf(Integer));
    S.Write(Delta, SizeOf(Integer));
  end
  else begin
    S.Write(TLong(Count).LongLo, SizeOf(smallInt));
    S.Write(TLong(Limit).LongLo, SizeOf(smallInt));
    S.Write(TLong(Delta).LongLo, SizeOf(smallInt));
  end;
  for I := 0 to Count - 1 do
    PutItem(S, FItems[I]);
end;

{ ******************************************************* }
{ TSortedCollection Implementation }
{ ******************************************************* }

constructor TSortedCollection.Init(ALimit, ADelta: Integer);
begin
  inherited Init(ALimit, ADelta);
  Duplicates := False;
  Sorted := True;
end;

constructor TSortedCollection.Load(var S: TStream);
begin
  inherited Load(S);
  S.Read(Duplicates, SizeOf(Boolean));
  S.Read(Sorted, SizeOf(Boolean));
end;

function TSortedCollection.Compare(Key1, Key2: Pointer): Integer;
begin
  Result := 0;
  { Método abstracto en el diseño de Borland, implementado en hijas }
end;

function TSortedCollection.IndexOf(Item: Pointer): Integer;
var
  I: Integer;
begin
  Result := -1;
  if Sorted then
  begin
    if Search(KeyOf(Item), I) then
    begin
      if Duplicates then
      begin
        while (I < Count) and (FItems[I] <> Item) do
          Inc(I);
        if I >= Count then
          Exit;
      end;
      Result := I;
    end;
  end
  else if Item <> nil then
  begin
    for I:=0 to Count-1 do
    begin
      if At(I) = Item then
      begin
        Result := I;
        Break;
      end;
    end;
  end;
end;

procedure TSortedCollection.Insert(Item: Pointer);
var
  I: Integer;
begin
  if Sorted then
  begin
    if not Search(KeyOf(Item), I) or Duplicates then
      AtInsert(I, Item);
  end
  else
    AtInsert(Self.Count, Item);
end;

function TSortedCollection.KeyOf(Item: Pointer): Pointer;
begin
  Result := Item;
end;

function TSortedCollection.Search(Key: Pointer; var Index: Integer): Boolean;
var
  L, H, I, C: Integer;
begin
  Result := False;
  L := 0;
  H := Count - 1;
  while L <= H do
  begin
    I := (L + H) div 2;
    C := Compare(KeyOf(FItems[I]), Key);
    if C < 0 then
      L := I + 1
    else
    begin
      H := I - 1;
      if C = 0 then
      begin
        Result := True;
        if not Duplicates then
          L := I;
      end;
    end;
  end;
  Index := L;
end;

procedure TSortedCollection.Store(var S: TStream);
begin
  inherited Store(S);
  S.Write(Duplicates, SizeOf(Boolean));
  S.Write(Sorted, SizeOf(Boolean));
end;

function TSortedCollection.InsertWithoutSorting(Item: Pointer) : Integer;
begin
  AtInsert(Count, Item);
  Result := Count - 1;
end;

{ ******************************************************* }
{ TStringCollection & TStrCollection }
{ ******************************************************* }


function TStringCollection.Compare(Key1, Key2: Pointer): Integer;
begin
  Result := CompareStr(PString(Key1)^, PString(Key2)^)
end;

procedure TStringCollection.FreeItem(Item: Pointer);
begin
  if Item <> nil then
    DisposeStr(PString(Item));
end;

function TStringCollection.GetItem(var S: TStream): Pointer;
begin
  Result := S.ReadStr;
end;

procedure TStringCollection.PutItem(var S: TStream; Item: Pointer);
begin
  S.WriteStr(PString(Item));
end;

{ --- TStrCollection (Manejo de cadenas PAnsiChar nulas terminadas) --- }

function TStrCollection.Compare(Key1, Key2: Pointer): Integer;
begin
  Result := AnsiCompareStr(String(AnsiString(PAnsiChar(Key1))),
    String(AnsiString(PAnsiChar(Key2))));
end;

procedure TStrCollection.FreeItem(Item: Pointer);
begin
  if Item <> nil then
    Memory.DisposeBuffer(Item);
    //FreeMem(Item);
end;

function TStrCollection.GetItem(var S: TStream): Pointer;
begin
  Result := S.StrRead;
end;

procedure TStrCollection.PutItem(var S: TStream; Item: Pointer);
begin
  S.StrWrite(PAnsiChar(Item));
end;

{ ******************************************************* }
{ TResourceCollection Implementation }
{ ******************************************************* }


procedure TResourceCollection.FreeItem(Item: Pointer);
begin
  if Item <> nil then
  begin
    Memory.DisposeBuffer(Item);
  end;
end;

function TResourceCollection.GetItem(var S: TStream): Pointer;
var
  Pos: Longint;
  Size: Longint;
  L: Byte;
  P: PResourceItem;
begin
  S.Read(Pos, SizeOf(Longint));
  S.Read(Size, SizeOf(Longint));
  S.Read(L, 1);
  Memory.NewBuffer(Pointer(P), L + (SizeOf(TResourceItem) - SizeOf(shortString) + 1));
  P^.Pos := Pos;
  P^.Size := Size;
  P^.Key[0] := ansiChar(L);
  S.Read(P^.Key[1], L);
  Result := P;
end;

function TResourceCollection.KeyOf(Item: Pointer): Pointer;
var
  P : PByte;
begin
  P := PByte(Item);
  if P <> nil then
    Inc(P, SizeOf(PResourceItem(Item)^.Pos)*2);
  Result := Pointer(P);
end;

procedure TResourceCollection.PutItem(var S: TStream; Item: Pointer);
begin
  S.Write(PResourceItem(Item)^, Length(PResourceItem(Item)^.Key) +
                                (SizeOf(TResourceItem) -
                                SizeOf(shortString) + 1));
end;

{ ******************************************************* }
{ TResourceFile Implementation }
{ ******************************************************* }

function LongMul(A : Word; B : Word) : DWord;
begin
  Result := A * B;
end;

constructor TResourceFile.Init(AStream: PStream);
type
  THeader = packed record
    Signature: Word;
    case Integer of
      0: (
        LastCount: Word;
        PageCount: Word;
        ReloCount: Word);
      1: (
        InfoType: Word;
        InfoSize: DWord);
  end;
var
  Found, Stop: Boolean;
  Header: THeader;
  dTemp : DWord;
  sInt : smallInt;
  //Sign: Word;
begin
  inherited Init;
  Stream := AStream;
  Modified := False;

  if Stream = nil then Exit;

  BasePos := Stream.GetPos;
  Found := False;

  repeat
    Stop := True;
    if BasePos <= Stream.GetSize - SizeOf(THeader) then
    begin
      Stream.Seek(BasePos);
      Stream.Read(Header, SizeOf(THeader));
      case Header.Signature of
        $5A4D:
          begin
            dTemp := LongMul(Header.PageCount, 512);
            sInt := -1*Header.LastCount and Word(511);
            Inc(BasePos, Integer(dTemp) - sInt);
            Stop := False;
          end;
        $4246:
          begin
            Stop := False;
            case Header.Infotype of
              $5250:                                    {Found Resource}
                begin
                  Found := True;
                  Stop := True;
                end;
              $4C42:
                begin
                  Dec(BasePos, Header.InfoSize - 8); {Found BackLink}
                end;
              $4648:
                begin
                  Dec(BasePos, SizeOf(THeader) * 2); {Found HelpFile}
                end;
              else begin
                Stop := True;
              end;
            end;
            {if Header.InfoType = $5250 then Found := True else
            begin
              Inc(BasePos, Header.InfoSize + 8);
              Stop := False;
            end;}
          end;
        $424E:
          begin
            if Header.InfoType = $3230 then               {Found Debug Info}
            begin
              Dec(BasePos, Header.InfoSize);
              Stop := False;
            end;
          end;
      end;
    end;
  until Stop;

  if Found then
  begin
    Stream.Seek(BasePos + SizeOf(DWord) * 2);
    Stream.Read(IndexPos, SizeOf(DWord));
    Stream.Seek(BasePos + IndexPos);
    Index := TResourceCollection.Load(Stream);
  end else
  begin
    IndexPos := SizeOf(DWord) * 3;
    Index := TResourceCollection.Init(0, 8);
  end;
end;

destructor TResourceFile.Done;
begin
  Flush;
  Index.Done;
  inherited Done;
end;

function TResourceFile.Count: Integer;
begin
  Result := Index.Count;
end;

procedure TResourceFile.Delete(Key: shortString);
var
  Idx: Integer;
  Item: Pointer;
begin
  if Index.Search(@Key[1], Idx) then
  begin
    Item := Index.At(Idx);
    Index.AtDelete(Idx);
    FreeMem(Item);
    Modified := True;
  end;
end;

procedure TResourceFile.Flush;
var
  ResSize: DWord;
  LinkSize: DWord;
begin
  if Modified then
  begin
    Stream.Seek(BasePos + IndexPos);
    Index.Store(Stream);
    ResSize := Stream.GetPos - BasePos;
    LinkSize := ResSize + SizeOf(DWord) * 2;
    Stream.Write(RStreamBackLink, SizeOf(DWord));
    Stream.Write(LinkSize, SizeOf(DWord));
    Stream.Seek(BasePos);
    Stream.Write(RStreamMagic, SizeOf(DWord));
    Stream.Write(ResSize, SizeOf(DWord));
    Stream.Write(IndexPos, SizeOf(DWord));
    Stream.Flush;
    Modified := False;
  end;
end;

function TResourceFile.Get(Key: shortString): TVObject;
var
  I: Integer;
begin
  Result := nil;
  if Index.Search(@Key, I) then
  begin
    Stream.Seek(BasePos + PResourceItem(Index.At(I))^.Pos);
    Result := Stream.Get;
  end;
end;

function TResourceFile.KeyAt(I: Integer): shortString;
var
  P : Pointer;
begin
  P := Index.At(I);
  if P <> nil then
    Result := PResourceItem(P)^.Key
  else
    Result := '';
end;

{
type
  PResourceItem = ^TResourceItem;
  TResourceItem = record
    Pos: Longint;
    Size: Longint;
    Key: shortString;
  end;

}

procedure TResourceFile.Put(Item: TVObject; Key: shortString);
var
  I: Integer;
  P: PResourceItem;
  L: Integer;
begin
  if Index.Search(@Key, I) then
    P := Index.At(I)
  else begin
    L := Length(Key) + (SizeOf(TResourceItem) - SizeOf(shortString) + 1);
    Memory.NewBuffer(Pointer(P), L);
    P^.Key := Key;
    Index.AtInsert(I, P);
  end;
  P^.Pos := IndexPos;
  Stream.Seek(BasePos + IndexPos);
  Stream.Put(Item);
  IndexPos := Stream.GetPos - BasePos;
  P^.Size := IndexPos - P^.Pos;
  Modified := True;
end;

  procedure DoCopyResource(Item: PResourceItem; DataTest: Pointer);
  var
    R : TDataToCopyResource;
  begin
    R := TDataToCopyResource(DataTest^);
    R.Stream.Seek(R.BasePos + Item^.Pos);
    Item.Pos := R.AStream.GetPos - R.NewBasePos;
    R.AStream.CopyFrom(R.Stream, Item^.Size);
  end;

function TResourceFile.SwitchTo(AStream: PStream; Pack: Boolean): PStream;
var
  NewBasePos: Int64;
  R : TDataToCopyResource;
begin
  SwitchTo := Stream;
  NewBasePos := AStream.GetPos;
  if Pack then
  begin
    AStream.Seek(NewBasePos + SizeOf(Longint) * 3);
    R.Stream := Self.Stream;
    R.AStream:= AStream;
    R.BasePos:= Self.BasePos;
    R.NewBasePos := NewBasePos;

    Index.ForEach(@DoCopyResource, @R);
    IndexPos := AStream.GetPos - NewBasePos;
  end
  else begin
    Stream.Seek(BasePos);
    AStream.CopyFrom(Stream, IndexPos);
  end;
  Stream := AStream;
  Modified := True;
  BasePos := NewBasePos;
end;

{ ******************************************************* }
{ TStringList Implementation }
{ ******************************************************* }

constructor TStringList.Load(var S: TStream);
var
  Size: DWord;
  I : Integer;
begin
  inherited Init;
  Stream := S;
  if NOT OBJECTS.isWin16 then
  begin
    S.Read(Size, SizeOf(DWORD));                        //EQU. FROM PUT: S.Write(StrPos, SizeOf(DWord));

    BasePos := S.GetPos;                                //EQU. FROM PUT: **JUMP S.Write(Strings^, StrPos);
    S.Seek(BasePos + Size);

    S.Read(IndexSize, SizeOf(DWORD));                   //EQU. FROM PUT: S.Write(IndexPos, SizeOf(DWORD));

    Memory.NewBuffer(Pointer(Index), IndexSize * SizeOf(TStrIndexRec));

    for I:=0 to IndexSize-1 do                          //EQU. FROM PUT:
    begin
      S.Read(Index^[I].Key, SizeOf(Word));
      S.Read(Index^[I].Count, SizeOf(Word));
      S.Read(Index^[I].Offset, SizeOf(DWord));
    end;
  end
  else begin
    TLong(Size).LongHi := 0;
    S.Read(TLong(Size).LongLo, SizeOf(Word));           //EQU. FROM PUT: S.Write(TLong(StrPos).LongLo, SizeOf(Word));

    BasePos := S.GetPos;
    S.Seek(BasePos + Size);                             //EQU. FROM PUT: **JUMP S.Write(Strings^, StrPos);

    TLong(IndexSize).LongHi := 0;
    S.Read(TLong(IndexSize).LongLo, SizeOf(Word));      //EQU. FROM PUT: S.Write(TLong(IndexPos).LongLo, SizeOf(Word));

    Memory.NewBuffer(Pointer(Index), IndexSize * SizeOf(TStrIndexRec));

    for I:=0 to IndexSize-1 do                          //EQU. FROM PUT:
    begin
      S.Read(Index^[I].Key, SizeOf(Word));
      S.Read(Index^[I].Count, SizeOf(Word));
      TLong(Index^[I].Offset).LongHi := 0;
      S.Read(Index^[I].Offset, SizeOf(Word));
    end;
  end;
  CountKey := IndexSize;
end;

destructor TStringList.Done;
begin
  if Index <> nil then
    Memory.DisposeBuffer(Pointer(Index));
  inherited Done;
end;

function TStringList.Get(Key: Word): shortString;
var
  L, H, I: Integer;
begin
  Result := '';
  L := 0;
  H := IndexSize - 1;
  for I:=L to H do
  begin
    if Key = Index^[I].Key then
    begin
      ReadStr(Result, Index^[I].Offset, Index^[I].Count);
      Break;
    end;
  end;


  {while L <= H do
  begin
    I := (L + H) div 2;
    if Key < Index^[I].Key then
      H := I - 1
    else if Key > Index^[I].Key then
      L := I + 1
    else
    begin
      ReadStr(Result, Index^[I].Offset, Index^[I].Count);
      Exit;
    end;
  end;}
end;

procedure TStringList.ReadStr(var S: shortString; Offset, Skip: Word);
var
  L: Byte;
begin
  Stream.Seek(BasePos + Offset);
  Stream.Read(L, 1);
  SetLength(S, L);
  if L > 0 then
    Stream.Read(S[1], L);
end;

{ ******************************************************* }
{ TStrListMaker Implementation }
{ ******************************************************* }

constructor TStrListMaker.Init(AStrSize, AIndexSize: DWord);
begin
  inherited Init;
  StrSize := AStrSize;
  StrPos := 0;
  Memory.NewBuffer(Pointer(Strings), StrSize);
  IndexSize := AIndexSize;
  IndexPos := 0;
  Memory.NewBuffer(Pointer(Index), IndexSize * SizeOf(TStrIndexRec));
end;

constructor TStrListMaker.Load(var S: TStream);
begin
  TStringList.Load(S);
end;

destructor TStrListMaker.Done;
begin
  if Index <> nil then
    Memory.DisposeBuffer(Pointer(Index));
  if Strings <> nil then
    Memory.DisposeBuffer(Pointer(Strings));
  inherited Done;
end;

procedure TStrListMaker.CloseCurrent;
begin
  if Cur.Count > 0 then
  begin
    if IndexPos >= IndexSize then
      raise ETVCollException.Create('Error: Desbordamiento de índice en TStrListMaker')
    else begin
      Index^[IndexPos] := Cur;
      Inc(IndexPos);
      Cur.Count := 0;
    end;
  end;
end;

procedure TStrListMaker.Put(Key: Word; S: shortString);
var
  L: Byte;
begin
  L := Length(S);
  if (StrPos + L + 1 > StrSize) or (IndexPos >= IndexSize) then
    raise ETVCollException.Create('Error: Buffer lleno en TStrListMaker');

  CloseCurrent;
  Cur.Key := Key;
  Cur.Offset := StrPos;
  Cur.Count := L;

  Strings^[StrPos] := L;
  Inc(StrPos);
  if L > 0 then
  begin
    Move(S[1], Strings^[StrPos], L);
    Inc(StrPos, L);
  end;
end;

procedure TStrListMaker.Store(var S: TStream);
var
  I : Integer;
begin
  CloseCurrent;
  if NOT OBJECTS.isWin16 then
  begin
    S.Write(StrPos, SizeOf(DWord));
    S.Write(Strings^, StrPos);
    S.Write(IndexPos, SizeOf(DWORD));
    for I:=0 to IndexPos-1 do
    begin
      S.Write(Index^[I].Key, SizeOf(Word));
      S.Write(Index^[I].Count, SizeOf(Word));
      S.Write(Index^[I].Offset, SizeOf(DWORD));
    end;
    //S.Write(Index^, IndexPos * (SizeOf(TStrIndexRec)));
  end
  else begin
    S.Write(TLong(StrPos).LongLo, SizeOf(Word));
    S.Write(Strings^, StrPos);
    S.Write(TLong(IndexPos).LongLo, SizeOf(Word));

    for I:=0 to IndexPos-1 do
    begin
      S.Write(Index^[I].Key, SizeOf(Word));
      S.Write(Index^[I].Count, SizeOf(Word));
      TLong(Index^[I].Offset).LongHi := 0;
      S.Write(TLong(Index^[I].Offset).LongLo, SizeOf(Word));
    end;
    //S.Write(Index^, IndexPos * (SizeOf(TStrIndexRec) - SizeOf(Word)));
  end;
end;

{ ******************************************************* }
{ TStringLine Implementation }
{ ******************************************************* }


constructor TStringLine.Init(S : shortString);
begin
  inherited Init;
  Line := S;
  OwnerData := nil;
  IsOwner := False;
end;

constructor TStringLine.Init(S : shortString; AownerData : PVObject;
                             const AIsOwner : Boolean = False);
begin
  inherited Init;
  Line := S;
  OwnerData := AownerData;
  IsOwner := AIsOwner;
end;

constructor TStringLine.Load(var S : TStream);
begin
  inherited Load(S);
  OwnerData := nil;
  StreamToString(S, Line);
  S.Read(IsOwner, SizeOf(Boolean));
  if IsOwner then
    OwnerData := PVObject(S.Get);
end;

destructor TStringLine.Done;
begin
  Line := '';
  if IsOwner then
  begin
    if OwnerData <> nil then
      OwnerData.Done;
  end;
  inherited Done;
end;

procedure TStringLine.Store(var S : TStream);
begin
  StringToStream(S, Line);
  S.Write(IsOwner, SizeOf(Boolean));
  if IsOwner then
    S.Put(OwnerData);
end;

{ TStreamRecObj }

constructor TStreamRecObj.Init(AStrmRec : PStreamRec);
begin
  inherited Init;
  StrmRec := AStrmRec;
end;

destructor TStreamRecObj.Done;
begin
  inherited Done;
end;

function TStreamRecObj.ObjType : DWord;
begin
  Result := StrmRec^.ObjType;
end;

function TStreamRecObj.VmtLink : Pointer;
begin
  Result := Pointer(StrmRec^.VmtLink);
end;

function TStreamRecObj.AddrLoad : Pointer;
begin
  Result := Pointer(StrmRec^.Load);
end;

function TStreamRecObj.AddrStore : Pointer;
begin
  Result := Pointer(StrmRec^.Store);
end;

function TStreamRecObj.ClassName : shortString;
begin
  Result := StrmRec^.ClassName;
end;

function TStreamRecObj.UnitName : shortString;
begin
  Result := StrmRec^.UnitName;
end;



procedure Abstract;
begin
  raise ETVSysException.Create
    ('Error del Sistema: Llamada a método abstracto en Turbo Vision resucitado.');
end;

procedure RegisterError;
begin
  RunError(212);
end;

function GetStreamRec: PStreamRec;
begin
  Result := StreamTypes;
end;

function PutStreamRec(StreamRec: PStreamRec): PStreamRec;
begin
  Result := StreamTypes;
  StreamTypes := StreamRec;
end;

procedure AddStrmRecToList(S : PStreamRec);
var
  I : Integer;
  P : PStreamRecObj;
begin
  I := 0;
  while I < StrmRecList.Count do
  begin
    P := StrmRecList.At(I);
    if P.ObjType > S^.ObjType then
      Break;
    Inc(I);
  end;
  P := TStreamRecObj.Init(S);
  StrmRecList.AtInsert(I, P);
end;

procedure RegisterType(var S: TStreamRec);
var
  P       : PStreamRec;
  F       : Text;
  ClassRef: TVObjectClass;
  Sstr    : String;
begin
  if FirstTime then
  begin
    FirstTime := False;
    StrmRecList := TCollection.Init(10, 5);
  end;

  ClassRef    := TVObjectClass(S.VmtLink);

  Sstr := ClassRef.ClassName;
  S.ClassName := shortString(Sstr);
  Sstr := ClassRef.UnitName;
  S.UnitName  := shortString(Sstr);

  if objects.SAVE_OBJ_REG then
  begin
    Assign(F, 'OBJREGS.TXT'); //DEBUG ONLY
  {$I-} Reset(F); {$I+}
    if (IOResult <> 0) or (REINIT_OBJ_REG) then
    begin
      ReWrite(F);
      REINIT_OBJ_REG := False;
    end
    else
      Append(F);
    Writeln(F, S.ObjType:6, #9, ClearHexdecimal(QH(int64(S.VmtLink))), #9,
               S.UnitName+'.'+S.ClassName);
    Close(F);
  end;

  if S.ObjType = 0 then
    RegisterError;   //runtime error

  P := StreamTypes;
  while (P <> nil) and (P^.ObjType <> S.ObjType) do
    P := P^.Next;

  if P <> nil then
  begin
    //si hay duplicidad de ObjType, mantiene el último entrado a la lista
    P^.ObjType   := S.ObjType;
    P^.VmtLink   := S.VmtLink;
    P^.Load      := S.Load;
    P^.Store     := S.Store;
    P^.ClassName := S.ClassName;
    P^.UnitName  := S.UnitName;
  end
  else begin
    S.Next := StreamTypes; //inserta nuevo registro a la lista
    StreamTypes := @S;
    AddStrmRecToList(StreamTypes);
  end;
end;

function GetStreamTypesPtr: PStreamRec;
begin
  Result := StreamTypes;
end;

function GetStreamRecPtr(AObjType: DWORD): PStreamRec;
var
  P: PStreamRec;
begin
  Result := nil;
  P := GetStreamTypesPtr;
  while (P <> nil) do
  begin
    if (P^.ObjType = AObjType) then
    begin
      Result := P;
      Exit;
    end;
    P := P^.Next;
  end;
end;

function GetVMTLinkAndObjType(AObjType: DWORD): NativeInt;
var
  P: PStreamRec;
begin
  Result := 0;
  P := GetStreamTypesPtr;
  while (P <> nil) do
  begin
    if (P^.ObjType = AObjType) then
    begin
      Result := P^.VmtLink;
      Exit;
    end;
    P := P^.Next;
  end;
end;

procedure SaveFileStreamRec(PathFile : FNameStr);
var
  I : Integer;
  P : PStreamRecObj;
  F : TextFile;
begin
  AssignFile(F, String(PathFile));
  ReWrite(F);
  Writeln(F, 'ObjType_____','  ',
             'VMTLink_________','  ',
             'Load____________','  ',
             'Store___________','  ',
             'Unit.Class_____________');
  I := 0;
  while I < StrmRecList.Count do
  begin
    P := StrmRecList.At(I);
    Write(F, P.ObjType:12,'  ');
    Write(F, ClearHexdecimal(QH(int64(P.VmtLink))):16, '  ');
    Write(F, ClearHexdecimal(QH(int64(P.AddrLoad))):16, '  ');
    Write(F, ClearHexdecimal(QH(int64(P.AddrStore))):16, '  ');
    Writeln(F, P.UnitName + '.' + P.ClassName);
    Inc(I);
  end;
  CloseFile(F);
end;

function GetFirstObjTypeRegister : DWord;
var
  P : PStreamRecObj;
begin
  Result := 0;
  if StrmRecList = nil then Exit;
  if StrmRecList.Count = 0 then Exit;
  P := StrmRecList.At(0);
  Result := P.ObjType;
end;

function GetLastObjTypeRegister : DWord;
var
  P : PStreamRecObj;
begin
  Result := 0;
  if StrmRecList = nil then Exit;
  if StrmRecList.Count = 0 then Exit;
  P := StrmRecList.At(StrmRecList.Count-1);
  Result := P.ObjType;
end;

procedure WaitTime(const ATime: DWORD);
begin
  Sleep(ATime);
end;

procedure ExecuteSyncronize;
begin
  System.Classes.CheckSynchronize;
end;

//*******************************
//*******TOOLS PROC & FUNC*******
//*******************************
procedure MakeDWord32Bits(DDW : DWord; DD32Bits : PBits32);
var
  I : DWord;
begin
  for I:=0 to 31 do
  begin
    if (DDW and A32Bits[I] > 0) then
      DD32Bits^[I] := 1
    else
      DD32Bits^[I] := 0;
  end;
end;

procedure Make32BitsDWord(var DDW : DWord; DD32Bits : PBits32);
var
  I : DWord;
begin
  DDW := 0;
  for I:=0 to 31 do
  begin
    if (DD32Bits^[I] = 1) then
      DDW := DDW or A32Bits[I];
  end;
end;

procedure MakeWord16Bits(DW : Word; DW16Bits : PBits16);
var
  I : Word;
begin
  for I:=0 to 15 do
  begin
    if (DW and A16Bits[I] > 0) then
      DW16Bits^[I] := 1
    else
      DW16Bits^[I] := 0;
  end;
end;

procedure Make16BitsWord(var DW : Word; DW16Bits : PBits16);
var
  I : Word;
begin
  DW := 0;
  for I:=0 to 15 do
  begin
    if (DW16Bits^[I] = 1) then
      DW := DW or A16Bits[I];
  end;
end;


procedure MakeByte8Bits(DB : Byte; DB8Bits : PBits8);
var
  I : Word;
begin
  for I:=0 to 7 do
  begin
    if (DB and A8Bits[I] > 0) then
      DB8Bits^[I] := 1
    else
      DB8Bits^[I] := 0;
  end;
end;

procedure Make8BitsByte(var DB : Byte; DB8Bits : PBits8);
var
  I : Word;
begin
  DB := 0;
  for I:=0 to 7 do
  begin
    if (DB8Bits^[I] = 1) then
      DB := DB or A8Bits[I];
  end;
end;

function BH(B: Byte) : shortString;
const
 hC: array [0..$F] of ansiChar = '0123456789ABCDEF';
begin
  Result := hC[B shr 4] + hC[B and $F];
end;

function WH(w: Word) : shortstring;
const
 hC: array [0..$F] of ansiChar = '0123456789ABCDEF';
begin
  Result := hC[Hi(w) shr 4] + hC[Hi(w) and $F] +
            hC[Lo(w) shr 4] + hC[Lo(w) and $F];
end;

function LH(L : Longint) : shortstring;
var
  R : TLong;
begin
  R  := TLong(L);
  Result := WH(R.LongHi) + WH(R.LongLo);
end;

function QH(Q : int64) : shortstring;
var
  R : TQWORD;
begin
  R := TQWORD(Q);
  Result := LH(Longint(R.qHi)) + LH(Longint(R.qLO));
end;

function ClearHexdecimal(SHex : shortString) : shortString;
var
  I, J : Integer;
  S    : shortString;
  Val  : QWord;
begin
  Result := '00';
  if SHex = '' then Exit;
  S := SHex;
  if S[1] <> '$' then
    S := '$' + S;
  if DRIVERS.shortToVal(S, Val) then
  begin
    I := 1;
    J := 0;
    while I <= Length(SHex) do
    begin
      if SHex[I] = '0' then
        Inc(J)
      else
        Break;
      Inc(I);
    end;
    if (J = I-1) and (J <> Length(SHex)) then
    begin
      Result := copy(SHex, J+1, Length(SHex)-J+1);
      if (Length(Result) mod 2) <> 0 then
        Result := '0' + Result;
    end;
  end;
end;

function SwapWord(var W : Word) : Word;
var
  RWord : TWord;
  B     : Byte;
begin
  Result := W;
  RWord.WordLo := Lo(W);
  RWord.WordHi := Hi(W);
  B := RWord.WordLo;
  RWord.WordLo := RWord.WordHi;
  RWord.WordHi := B;
  W := Word(RWord);
end;

function SwapLong(var L : Longint) : Longint;
var
  RLong : TLong;
  W     : Word;
begin
  Result := L;
  RLong := TLong(L);
  W := RLong.LongLo;
  RLong.LongLo := RLong.LongHi;
  RLong.LongHi := W;
  L := Longint(RLong);
end;

function SwapLongAll(var L : Longint) : Longint;
var
  RLong : TLong;
begin
  Result := L;
  SwapLong(L);
  RLong := TLong(L);
  SwapWord(RLong.LongLo);
  SwapWord(RLong.LongHi);
  L := Longint(RLong);
end;

function SwapLong64(var L64 : TLong64) : TLong64;
var
  LAux : LOngint;
begin
  Result := L64;
  LAux := L64.L64Lo;
  L64.L64Lo := L64.L64Hi;
  L64.L64Hi := LAux;
end;

function SwapLong64All(var L64 : TLong64) : TLong64;
begin
  Result := L64;
  SwapLong64(L64);
  SwapLongAll(L64.L64Lo);
  SwapLongAll(L64.L64Hi);
end;

function SwapDouble(var DD : Double) : Double;
type
  TBDouble = array[0..SizeOf(Double)-1] of Byte;
var
  I : Integer;
  DB1, DB2 : TBDouble;
begin
  Result := DD;
  Move(DD, DB1[0], SizeOf(Double));
  for I:=SizeOf(Double)-1 downto 0 do
    DB2[I] := DB1[7 - I];
  Move(DB2[0], DD, SizeOf(Double));
end;

procedure XCHG(var Val1, Val2 : Byte);
var
  Aux: Byte;
begin
  Aux := Val1;
  Val1 := Val2;
  Val2 := Aux;
end;

procedure XCHG(var Val1, Val2 : WORD);
var
  Aux: Word;
begin
  Aux := Val1;
  Val1 := Val2;
  Val2 := Aux;
end;

procedure XCHG(var Val1, Val2 : DWORD);
var
  Aux: DWORD;
begin
  Aux := Val1;
  Val1 := Val2;
  Val2 := Aux;
end;

procedure XCHG(var Val1, Val2 : QWORD);
var
  Aux: QWORD;
begin
  Aux := Val1;
  Val1 := Val2;
  Val2 := Aux;
end;

procedure USUB(Val1, Val2 : Byte; var Result : Byte);
var
  Temp : shortInt;
begin
  Temp := shortInt(Val1) - shortInt(Val2);
  Result := Byte(Temp);
end;

procedure USUB(Val1, Val2 : Word; var Result : Word);
var
  Temp : smallInt;
begin
  Temp := smallInt(Val1) - smallInt(Val2);
  Result := Word(Temp);
end;

procedure USUB(Val1, Val2 : DWORD; var Result : DWORD);
var
  Temp : Integer;
begin
  Temp := Integer(Val1) - Integer(Val2);
  Result := DWORD(Temp);
end;

procedure USUB(Val1, Val2 : QWORD; var Result : QWORD);
var
  Temp : Int64;
begin
  Temp := int64(Val1) - int64(Val2);
  Result := QWORD(Temp);
end;

procedure UNOT(Val : Byte; var Result : Byte);
var
  Temp : shortInt;
begin
  Temp := shortint(NOT Val);
  Result := Byte(Temp);
end;

procedure UNOT(Val : Word; var Result : Word);
var
  Temp : smallInt;
begin
  Temp := smallInt(NOT Val);
  Result := Word(Temp);
end;

procedure UNOT(Val : DWORD; var Result : DWORD);
var
  Temp : Integer;
begin
  Temp := Integer(NOT Val);
  Result := DWORD(Temp);
end;

procedure UNOT(Val : QWORD; var Result : QWORD);
var
  Temp : int64;
begin
  Temp := int64(NOT Val);
  Result := QWORD(Temp);
end;


{ Stream & File collection tools }

function StringToStream(var S : TStream; Value : String) : Integer;
var
  iLen: Integer;
  sBuf: TBytes;
begin
  Result := SizeOf(Integer);
  sBuf := TEncoding.Default.GetBytes(Value);
  iLen := Length(sBuf);
  S.Write(iLen, Result); //guarda el largo del string

  Inc(Result, iLen);
  if iLen > 0 then
    S.Write(sBuf[0], iLen);
  setLength(sBuf, 0);
end;

function StringToStream(var S : TStream; Value : shortString) : Integer;
begin
  Result := Ord(Value[0]) + 1;
  S.Write(Value[0], Result);
end;


function StreamToString(var S : TStream; var Value : String) : Integer;
var
  iLen: Integer;
  sBuf: TBytes;
begin
  Value := '';
  Result := SizeOf(Integer);
  S.Read(iLen, Result);
  if iLen > 0 then
  begin
    if not TEncoding.Default.IsSingleByte then
      iLen := iLen * SizeOf(System.Char);
    setLength(sBuf, iLen);
    S.Read(sBuf[0], iLen);
    Value := TEncoding.Default.GetString(sBuf);
    setLength(sBuf, 0);
    Inc(Result, iLen);
  end;
end;

function StreamToString(var S : TStream; var Value : shortString) : Integer;
var
  iLen : Byte;
begin
  S.Read(iLen, SizeOf(Byte));
  Value[0] := ansichar(iLen);
  if iLen > 0 then
    S.Read(Value[1], iLen);
  Result := iLen;
end;

function FileToCollection(AFileName : FNameStr; var PColl : PCollection) : DWord;
var
  P : PCollection;
  TB: TBufStream;
begin
  P := nil;
  TB := TBufStream.Init(AFileName, stOpen, 1024);
  try
    if TB.Status = 0 then
      P := PCollection(TB.Get);
    if (TB.Status <> 0) then
      PColl := nil
    else
      PColl := P;
    Result := TB.Status;
  finally
    TB.Done;
  end;
end;

function CollectionToFile(AFileName : FNameStr; PColl : PCollection) : DWord;
var
  TB: TBufStream;
begin
  TB := TBufStream.Init(AFileName, stCreate, 1024);
  try
    if (TB.Status = 0) then
      TB.Put(PColl);
    Result := TB.Status;
  finally
    TB.Done;
  end;
end;

function FileToObject(AFileName : FNameStr; var PObj : PVObject) : DWord;
var
  P : PVObject;
  TB: TBufStream;
begin
  P := nil;
  TB := TBufStream.Init(AFileName, stOpen, 1024);
  try
    if TB.Status = 0 then
      P := PVObject(TB.Get);
    if (TB.Status <> 0) then
      PObj := nil
    else
      PObj := P;
    Result := TB.Status;
  finally
    TB.Done;
  end;
end;

function ObjectToFile(AFileName : FNameStr; PObj : PVObject) : DWord;
var
  TB: TBufStream;
begin
  TB := TBufStream.Init(AFileName, stCreate, 1024);
  try
    if (TB.Status = 0) then
      TB.Put(PObj);
    Result := TB.Status;
  finally
    TB.Done;
  end;
end;

function ObjectToEndOfFile(AFileName : FNameStr; PObj : PVObject) : DWord;
var
  TB    : TBufStream;
  L     : Longint;
begin
  if (PObj = nil) then
  begin
    Result := DWord(stError);
    Exit;
  end;
  TB := TBufStream.Init(AFileName, stOpen, 1024);
  if (TB.Status <> stOK) then
  begin
    TB.Done;
    TB := TBufStream.Init(AFileName, stCreate, 1024);
    if (TB.Status <> stOK) then
    begin
      Result := TB.Status;
      TB.Done;
      Exit;
    end;
  end;
  L := TB.GetSize;
  TB.Seek(L);
  TB.Put(PObj);
  Result := TB.Status;
  TB.Done;
end;

function ObjectsToCollectionFromFile(AFileName : FNameStr; var PColl : PCollection) : DWord;
var
  TB    : TBufStream;
  L     : Longint;
  P     : PVObject;
begin
  PColl := nil;
  TB    := TBufStream.Init(AFileName, stOpenRead, 1024);
  if (TB.Status = stOK) then
  begin
    if (PColl = nil) then
      PColl := PCollection.Init(10, 10);

    TB.Seek(0);
    L := TB.GetSize;
    while (TB.GetPos < L) and (TB.Status = stOK) do
    begin
      P := PVObject(TB.Get);
      if (P <> nil) then
        PColl.Insert(P)
    end;
    Result := TB.Status;
    if (Result <> stOK) then
    begin
      PColl.Done;
      PColl := nil;
    end;
  end
  else
    Result := TB.Status;
  TB.Done;
end;

function FileToBuffer(const AFileName : PathStr; var SizeFile : int64; var AMsg : shortString) : Pointer;
var
  SizeRead : Integer;
  strmF : PDOSStream;
  TotRead: int64;
  P: PByte;
  Dir, FName, FExt : shortString;

   function CanOpenFile : Boolean;
   begin
     SizeFile := 0;
     Result := DRIVERS.FExist(AFileName);
     if Result then
     begin
       SizeFile := DRIVERS.FSize(AFileName);
       Result := SizeFile > 0;
     end;
   end;

begin
  AMsg := '';
  Result := nil;

  if CanOpenFile then
  begin
    if SizeFile > MAX_SIZE_FILE_VIEW then
    begin
      SizeFile := MAX_SIZE_FILE_VIEW;
      AMsg := 'File is larger than 2GB.  FILE will be truncated';
    end;
    if SizeFile > MEMORY.MemAvail div 2 then
    begin
      SizeFile := MEMORY.MemAvail div 2;
      AMsg := 'File too large for available memory.  FILE will be truncated.';
    end;
    Memory.NewBuffer(Result, SizeFile);

    SizeRead := 8 * 1024 * 1024; //8MB
    if SizeRead > SizeFile then
      SizeRead := SizeFile;

    strmF := TDOSStream.Init(AFileName, stOpenRead);
    try
      TotRead := 0;
      P := PByte(Result);
      while TotRead < SizeFile do
      begin
        strmF.Read(P^, SizeRead);
        Inc(P, SizeRead);
        TotRead := TotRead + SizeRead;
        if SizeFile - strmF.GetPos > SizeRead then
          SizeRead := SizeFile - strmF.GetPos;
      end;
    except
      on E:Exception do
      begin
        Memory.DisposeBuffer(Result);
        Result := nil;
        SizeFile := 0;
        DRIVERS.FSplit(AFileName, Dir, FName, FExt);
        AMsg := 'Fatal error. Could not read file "' + FName + '.' + FExt + '".'
      end;
    end;
    strmF.Done;
  end
  else begin
    DRIVERS.FSplit(AFileName, Dir, FName, FExt);
    AMsg := 'Cannot open file "' + FName + FExt + '".'
  end;
end;

function getListWinReg(const WINHKEY : System.UIntPtr; const MaxLenKey : Integer = 10) : TCollection;
var
  Reg : TRegistry;
  KeyList : System.Classes.TStringList;
  P : PStringLine;
  I : Integer;
begin
  Result := TCollection.Init(10, 5);
  Reg := TRegistry.Create(WIN_KEY_READ);
  KeyList := System.Classes.TStringList.Create;
  try
    Reg.RootKey := WINHKEY;
    if Reg.OpenKeyReadOnly('') then
    begin
      Reg.GetKeyNames(KeyList);
      Reg.CloseKey;
    end;
    for I:=0 to KeyList.Count-1 do
    begin
      if (Length(KeyList.Strings[I]) <= MaxLenKey) or (MaxLenKey = 0) then
      begin
        P := TStringLine.Init(shortString(KeyList.Strings[I]));
        Result.Insert(P);
      end;
    end;
  finally
    KeyList.Free;
    Reg.Free;
  end;
end;


procedure RegisterObjects;
begin
  { Inicializador de compatibilidad vacío }
  RCollection.VmtLink := NativeInt(TCollection);
  RStringCollection.VmtLink := NativeInt(TStringCollection);
  RStrCollection.VmtLink := NativeInt(TStrCollection);
  RStringList.VmtLink := NativeInt(TStringList);
  RStrListMaker.VmtLink := NativeInt(TStrListMaker);
  RStringLine.VmtLink := NativeInt(TStringLine);

  RegisterType(RCollection);
  RegisterType(RStringCollection);
  RegisterType(RStrCollection);
  //RegisterType(RStringList);
  RegisterType(RStrListMaker);
  RegisterType(RStringLine);
end;

initialization
{ Inicialización de variables globales del sistema de almacenamiento de ser necesario }
  isWin16 := FALSE;
  CONVERT_STRINGS_TO_OEMPAGE:= TRUE;
  SAVE_OBJ_REG:= FALSE;
  REINIT_OBJ_REG:= TRUE;
  StreamError := nil;
  StreamTypes := nil;
  EmsCurHandle := $FFFF;
  EmsCurPage := $FFFF;

  RegisterObjects;

finalization
  if not FirstTime then
    StrmRecList.Done;

end.



