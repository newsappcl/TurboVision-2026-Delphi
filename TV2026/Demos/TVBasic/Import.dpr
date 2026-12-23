program Import;

{$APPTYPE CONSOLE}

{$R 'Import.res' 'resources\Import.rc'}

uses
  System.SysUtils,
  objects,
  MEMORY,
  DRIVERS,
  tuttypes in 'source\tuttypes.pas';

var
  InFile   : Text;
  OutFile  : PBufStream;
  C        : PCollection;
  S        : shortString;
  Supplier : PSupplierObj;
  StockItem: PStockItemObj;
  Order    : POrderObj;
  w        : Word;

procedure SUPPLIER_TXT_TO_DAT;
begin
  C := TCollection.Init(10, 1);
  OutFile := TBufStream.Init('SUPPLIER.DAT', stCreate, 1024);
  AssignFile(InFile, 'Supplier.txt');
  {$I-} Reset(InFile); {$I+}
  if IOResult = 0 then
  begin
    Reset(InFile);
    while not eof(InFile) do
    begin
      Supplier := TSupplierObj.Init;
      with Supplier.TransferRecord do
      begin
        Readln(InFile, S); AccountNo := S;
        ReadLn(InFile, S); CompanyName := S;
        Readln(infile, s); Address1 := S;
        Readln(infile, s); Address2 := S;
        Readln(infile, s); Address3 := S;
        Readln(infile, s); Phone := S;
      end;
      C.Insert(Supplier);
    end;
    CloseFile(InFile);
    OutFile.Put(C);
  end;
  OutFile.Done;
  C.Done;
end;

procedure ITEMS_TXT_TO_DAT;
begin
  C := TCollection.Init(10, 1);
  OutFile := TBufStream.Init('ITEMS.DAT', stCreate, 1024);
  AssignFile(InFile, 'Items.txt');
  {$I-} Reset(InFile); {$I+}
  if IOResult = 0 then
  begin
    Reset(InFile);
    while not eof(InFile) do
    begin
      StockItem:= PStockItemObj.Init;
      with StockItem.TransferRecord do
      begin
        Readln(InFile, S); StockNo := S;
        Readln(InFile, S); Description := S;
        Readln(InFile, S); QtyOnHand := S;
        Readln(InFile, S); UnitCost := S;
        Readln(InFile, S); Supplier := S;
      end;
      C.Insert(StockItem);
    end;
    CloseFile(InFile);
    OutFile.Put(C);
  end;
  OutFile.Done;
  C.Done;
end;

procedure ORDERS_TXT_TO_DAT;
begin
  C := TCollection.Init(10, 1);
  OutFile := TBufStream.Init('ORDERS.DAT', stCreate, 1024);
  AssignFile(InFile, 'Orders.txt');
  {$I-} Reset(InFile); {$I+}
  if IOResult = 0 then
  begin
    Reset(InFile);
    while not eof(InFile) do
    begin
      Order:= POrderObj.Init;
      with Order.TransferRecord do
      begin
        Readln(InFile, S); OrderNum := S;
        Readln(InFile, S); StockNum := S;
        Readln(InFile, S); OrderDate := S;
        Readln(InFile, S); Quantity := S;
        Readln(InFile, w); Payment := W;
        Readln(InFile, w); Received := W;
        Readln(InFile, w); MemoLen := W;
      end;
      C.Insert(Order);
    end;
    CloseFile(InFile);
    OutFile.Put(C);
  end;
  OutFile.Done;
  C.Done;
end;

begin
  try
    SaveEmbeddedFileFromResource('SU', 'Supplier.txt');
    SaveEmbeddedFileFromResource('IT', 'Items.txt');
    SaveEmbeddedFileFromResource('OR', 'Orders.txt');
    tuttypes.RegisterGlobals;
    SUPPLIER_TXT_TO_DAT;
    ITEMS_TXT_TO_DAT;
    ORDERS_TXT_TO_DAT;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
