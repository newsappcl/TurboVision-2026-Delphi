{************************************************}
{                                                }
{   Turbo Vision 2.0 Demo                        }
{   Copyright (c) 1992 by Borland International  }
{                                                }
{************************************************}

unit tuttypes;

{$LONGSTRINGS ON}
{$WRITEABLECONST ON}
{$POINTERMATH ON}

interface

uses Memory, Objects;

type
  TSupplierID = String[6];

  PSupplier = ^TSupplier;
  TSupplier = record
    AccountNo: TSupplierID;
    CompanyName: String[45];
    Address1: String[60];
    Address2: String[60];
    Address3: String[60];
    Phone: String[20];
  end;

  PStockItem = ^TStockItem;
  TStockItem = record
    StockNo: String[8];
    Description: String[80];
    QtyOnHand: String[12];
    UnitCost: String[12];
    Supplier: TSupplierID;
  end;

  POrder = ^TOrder;
  TOrder = record
    OrderNum: String[8];
    OrderDate: String[8];
    StockNum: String[8];
    Quantity: string[5];
    Payment, Received, MemoLen: Word;
    MemoText: array[0..255] of ansiChar;
  end;

  TOrderObj = class;
  TSupplierObj = class;
  TStockItemObj = class;

  POrderObj = TOrderObj;
  PSupplierObj = TSupplierObj;
  PStockItemObj = TStockItemObj;


  TOrderObj = class(TVObject)
    TransferRecord: TOrder;
    constructor Load(var S: TStream);  override;
    procedure Store(var S: TStream); override;
  end;

  TSupplierObj = class(TVObject)
    TransferRecord: TSupplier;
    constructor Load(var S: TStream); override;
    procedure Store(var S: TStream); override;
  end;

  TStockItemObj = class(TVObject)
    TransferRecord: TStockItem;
    constructor Load(var S: TStream); override;
    procedure Store(var S: TStream); override;
  end;

procedure RegisterGlobals;


implementation

{ TDataCollection }
constructor TOrderObj.Load(var S: TStream);
begin
  inherited Init;
  S.Read(TransferRecord, SizeOf(TransferRecord));
end;

procedure TOrderObj.Store(var S: TStream);
begin
  S.Write(TransferRecord, SizeOf(TransferRecord));
end;

constructor TSupplierObj.Load(var S: TStream);
begin
  inherited Init;
  S.Read(TransferRecord, SizeOf(TransferRecord));
end;

procedure TSupplierObj.Store(var S: TStream);
begin
  S.Write(TransferRecord, SizeOf(TransferRecord));
end;

constructor TStockItemObj.Load(var S: TStream);
begin
  inherited Init;
  S.Read(TransferRecord, SizeOf(TransferRecord));
end;

procedure TStockItemObj.Store(var S: TStream);
begin
  S.Write(TransferRecord, SizeOf(TransferRecord));
end;


const
  ROrderObj: TStreamRec = (
     ObjType: 15000;
     VmtLink: 0;
     Load:    @TOrderObj.Load;
     Store:   @TOrderObj.Store;
     Next:    nil
  );

  RSupplierObj: TStreamRec = (
     ObjType: 15001;
     VmtLink: 0;
     Load:    @TSupplierObj.Load;
     Store:   @TSupplierObj.Store;
     Next:    nil
  );

  RStockItemObj: TStreamRec = (
     ObjType: 15002;
     VmtLink: 0;
     Load:    @TStockItemObj.Load;
     Store:   @TStockItemObj.Store;
     Next:    nil
  );


procedure RegisterGlobals;
begin
  ROrderObj.VmtLink := NativeInt(TOrderObj);
  RSupplierObj.VmtLink := NativeInt(TSupplierObj);
  RStockItemObj.VmtLink := NativeInt(TStockItemObj);

  RegisterType(ROrderObj);
  RegisterType(RSupplierObj);
  RegisterType(RStockItemObj);
  isWin16 := True;
end;

end.
