-- fixture sql-server-02a0f3077ed774652d50
INSERT INTO [Order] (
  CustomerID,
  Total,
  Comment,
  Tax,
  ShippingChargeOnOrder,
  Time
)
VALUES (
  @customer_id,
  @total,
  @comment,
  @tax,
  @shipping_price,
  @time
);
SELECT id FROM [Order] WHERE Comment = @comment

-- fixture sql-server-0b25a29c08997d2371cc
SELECT DISTINCT CONVERT(NVARCHAR(255), d.ID) AS id, d.[Name] AS name, NULL AS parent_id, NULL AS parent_name
FROM Department d
INNER JOIN Item i ON i.DepartmentID = d.ID AND i.Inactive != 1
UNION ALL
SELECT DISTINCT
  [SubDescription2] AS ID,
  [SubDescription2] AS Name,
  NULL              AS ParentID,
  'fixture' AS ParentName
FROM Item
UNION ALL
SELECT DISTINCT CONVERT(NVARCHAR(255), c.ID) AS ID, c.[Name], CONVERT(NVARCHAR(255), d.ID) AS ParentID, d.[Name] AS ParentName
FROM Category c
INNER JOIN Department d ON d.ID = c.DepartmentID
INNER JOIN Item i ON i.CategoryID = c.ID AND i.Inactive != 1

-- fixture sql-server-11103a60131b96a4d90c
SELECT DISTINCT LTRIM(RTRIM(Item.SubDescription1)) AS attribute_id, 
    LTRIM(RTRIM(Item.SubDescription1)) AS attribute_value,
    'fixture' AS attribute_code
FROM Item 
WHERE WebItem > 0
    AND Inactive <> 1
    AND REPLACE(Item.SubDescription1, ' ', '') != ''
UNION ALL 
SELECT DISTINCT LTRIM(RTRIM(Item.SubDescription2)) AS attribute_id, 
    LTRIM(RTRIM(Item.SubDescription2)) AS attribute_value,
    'fixture' AS attribute_code
FROM Item 
WHERE WebItem > 0
    AND Inactive <> 1
    AND REPLACE(Item.SubDescription2, ' ', '') != ''
UNION ALL
SELECT DISTINCT LTRIM(RTRIM(Item.SubDescription3)) AS attribute_id, 
    LTRIM(RTRIM(Item.SubDescription3)) AS attribute_value,
    'fixture' AS attribute_code
FROM Item 
WHERE WebItem > 0
    AND Inactive <> 1
    AND REPLACE(Item.SubDescription3, ' ', '') != ''
UNION ALL
SELECT DISTINCT CONVERT(NVARCHAR(255), Supplier.ID) AS attribute_id,
    Supplier.SupplierName AS attribute_value,
    'fixture' AS attribute_code
FROM Supplier
INNER JOIN Item ON Item.SupplierId = Supplier.ID
WHERE Item.Inactive != 1 AND Item.WebItem > 0

-- fixture sql-server-13dde850d39c739872b2
INSERT Batch(
    RegisterID,
    OpeningTime
)
VALUES(
    3,
    GETDATE()
);
SELECT TOP 1
    BatchNumber
FROM Batch
WHERE RegisterID = 3 AND  CONVERT(DATE, OpeningTime) = CONVERT(DATE, getdate())
ORDER BY BatchNumber DESC

-- fixture sql-server-13edf0fe1527dc4c5b1e
INSERT INTO [Transaction](
    CustomerID,
    CashierID,
    Total,
    SalesTax,
    Comment,
    ReferenceNumber,
    Time,
    BatchNumber
)
VALUES (
    @customer_id,
    1,
    @total,
    @tax,
    @comment,
    @ref,
    @time,
    @batch_number
);
SELECT TransactionNumber AS id FROM [Transaction] WHERE Comment = @comment

-- fixture sql-server-1aeb423477c6bdb692a5
SELECT Item.ID AS id,
    Item.ItemLookupCode AS sku,
    Item.UnitOfMeasure AS attribute_id,
    'fixture' AS attribute_code
from Item
where WebItem > 0 and Inactive <> 1 and UnitOfMeasure <> 'fixture'

-- fixture sql-server-1ee4ada7647cb2683328
SELECT id FROM [Customer] WHERE EmailAddress = @email

-- fixture sql-server-2388ec3309fae30c4df7
UPDATE Item
SET quantity = @qty
WHERE ItemLookUpCode = @sku;
SELECT ID FROM Item WHERE ItemLookUpCode = @sku

-- fixture sql-server-3992d26315e16bf10f52
select ID AS id, ItemLookupCode AS sku, ROUND(Quantity, 2) as qty
from Item
where inactive != 1

-- fixture sql-server-3dcb2cd9fa32a42096a7
SELECT DISTINCT 
    i.ID                          AS id,
    i.ItemLookupCode              AS sku,
    CONVERT(NVARCHAR(255), d.ID)  AS category_id,
    d.[Name]                      AS category_name,
    'fixture'                  AS value_source
FROM Item i
INNER JOIN Department d ON i.DepartmentID = d.ID
WHERE  i.Inactive != 1 AND i.DepartmentID IS NOT NULL
UNION ALL
SELECT DISTINCT
    i.ID,
    i.ItemLookupCode AS sku,
    CONVERT(NVARCHAR(255), i.CategoryID) as category_id, 
    c.[Name] AS category_name,
  'fixture' AS value_source
FROM Item i
INNER JOIN Category c on c.ID = i.CategoryID AND c.DepartmentID IS NOT NULL
INNER JOIN Department d on d.ID = c.DepartmentID
WHERE  i.Inactive != 1 AND i.CategoryID IS NOT NULL
UNION ALL
SELECT DISTINCT
    Item.Id, 
    Item.ItemLookupCode AS sku, 
    Item.SubDescription2 AS category_id,
    Item.SubDescription2 AS category_name,
  'fixture' AS value_source
FROM Item 
WHERE Item.Inactive <> 1

-- fixture sql-server-3f985e2cb5edb3404782
SELECT i.ID AS id,
    i.ItemLookupCode AS sku,
    i.[Description] AS [name],
    i.Price AS price,
    i.SalePrice AS sale_price,
    i.UnitOfMeasure AS unit,
    i.[Weight] AS [weight],
    ROUND(i.Quantity, 2) AS qty,
    ExtendedDescription AS short_description,
    ExtendedDescription AS [description],
    LastUpdated AS [last_updated],
    SaleType AS sale_type
FROM Item i
WHERE i.Inactive <> 1 and (i.UnitOfMeasure = 'fixture' OR i.ItemLookupCode IN ('fixture','fixture','1','1','1','1','1','1','fixture','fixture'))

-- fixture sql-server-5152feb0ca75d6c9bfc9
SELECT 
    Item.ID AS id,
    Item.ItemLookupCode AS sku, 
    Supplier.ID AS category_id,
    Supplier.SupplierName AS category_name
FROM Item 
INNER JOIN Supplier ON Supplier.ID = Item.SupplierID
WHERE 
    Item.Inactive <> 1
    AND LOWER(Supplier.SupplierName) NOT LIKE 'fixture'
    AND LOWER(Supplier.SupplierName) NOT LIKE 'fixture'

-- fixture sql-server-5da451b48b5d619e8b09
SELECT Item.ID AS id,
    Item.ItemLookupCode AS sku,
    LTRIM(RTRIM(Item.SubDescription1)) AS attribute_id,
    'fixture' AS attribute_code
from Item
where Inactive <> 1 and REPLACE(Item.SubDescription1, ' ', '') != ''

-- fixture sql-server-62c8029d38fcdeb4c4de
INSERT INTO [Customer] (
  EmailAddress,
  FirstName,
  LastName
)
VALUES (
  @email,
  @first_name,
  @last_name
);
SELECT id FROM [Customer] WHERE EmailAddress = @email

-- fixture sql-server-694d9e7aa09521702791
SELECT Item.ID AS id,
    Item.ItemLookupCode AS sku,
    LTRIM(RTRIM(Item.SubDescription1)) AS attribute_id,
    'fixture' AS attribute_code
from Item
where Inactive <> 1 and REPLACE(Item.SubDescription1, ' ', '') != ''
UNION ALL
SELECT Item.ID AS id,
    Item.ItemLookupCode AS sku,
    LTRIM(RTRIM(Item.SubDescription2)) AS attribute_id,
    'fixture' AS attribute_code
from Item
where Inactive <> 1 and REPLACE(Item.SubDescription2, ' ', '') != ''
UNION ALL
SELECT Item.ID AS id,
    Item.ItemLookupCode AS sku,
    LTRIM(RTRIM(Item.SubDescription3)) AS attribute_id,
    'fixture' AS attribute_code
from Item
where Inactive <> 1 and REPLACE(Item.SubDescription3, ' ', '') != ''
UNION ALL
select Item.ID AS id, Item.ItemLookupCode AS sku,
    CONVERT(NVARCHAR(255), SupplierId) as attribute_id,
    'fixture' as attribute_code
from Item
where Inactive <> 1
UNION ALL
SELECT Item.ID AS id,
    Item.ItemLookupCode AS sku,
    Item.UnitOfMeasure AS attribute_id,
    'fixture' AS attribute_code
from Item
where Inactive <> 1
UNION ALL
SELECT DISTINCT 
  i.ID AS id,
  i.ItemLookupCode AS sku,
  d.[Name] AS attribute_id,
  'fixture' AS attribute_code
FROM Item i
INNER JOIN Department d ON i.DepartmentID = d.ID
WHERE i.Inactive != 1 AND i.DepartmentID IS NOT NULL
UNION ALL
SELECT Item.ID AS id,
    Item.ItemLookupCode AS sku,
    CASE WHEN Item.WebItem > 0 THEN '1' ELSE '1' END AS attribute_id,
    'fixture' AS attribute_code
from Item
where Inactive <> 1

-- fixture sql-server-79b89640329a2e8b26ec
UPDATE Batch
SET 
    ClosingTime = GETDATE(),
    [Status] = 1 
WHERE RegisterID = 3 AND CONVERT(DATE, OpeningTime) < CONVERT(DATE, getdate()) AND ClosingTime = NULL;
SELECT TOP 1
    BatchNumber
FROM Batch
WHERE RegisterID = 3 AND  CONVERT(DATE, OpeningTime) = CONVERT(DATE, getdate())
ORDER BY BatchNumber DESC

-- fixture sql-server-7a9030a475863c481b17
INSERT INTO [OrderHistory](
    OrderID,
    TransactionNumber,
    CashierID,
    Date,
    BatchNumber
)
VALUES(
    @order_id,
    @transaction_id,
    1,
    @date,
    @batch_number
);
SELECT OrderID AS id FROM [OrderHistory] WHERE OrderID = @order_id

-- fixture sql-server-7b1177be8a66fa6e2e12
select ID AS id, ItemlookupCode AS sku, PictureName AS [filename]
from Item where  inactive != 1 AND LEN(PictureName) > 0

-- fixture sql-server-923a16964c71da748162
SELECT quantity as qty FROM Item WHERE ItemLookUpCode = @sku

-- fixture sql-server-ac76f7e8bd1ea8b7753d
UPDATE Item
SET quantity = @qty
WHERE ID = @item_id;
SELECT ID FROM Item WHERE ID = @item_id

-- fixture sql-server-b0d29eb42b7073582b26
UPDATE Category
SET Name  = @new_name
WHERE ID = @id;
SELECT c.ID FROM Category c WHERE c.ID = @id;

-- fixture sql-server-bb2b40dd498b90f1ba7a
SELECT TransactionNumber AS id FROM [Transaction] WHERE Comment = @comment

-- fixture sql-server-c55cf0e0be67d5124337
SELECT DISTINCT 
    Supplier.ID AS [id],
    Supplier.SupplierName AS [name],
    NULL AS parent_id,
    NULL AS parent_name
FROM Supplier
INNER JOIN Item ON Item.SupplierId = Supplier.ID
WHERE 
    Item.Inactive != 1 
    AND LOWER(Supplier.SupplierName) NOT LIKE 'fixture'
    AND LOWER(Supplier.SupplierName) NOT LIKE 'fixture'

-- fixture sql-server-c824e9aee7b3dbe54504
SELECT quantity as qty FROM Item WHERE ID = @item_id

-- fixture sql-server-e41843a042176199db5f
SELECT i.ID AS id,
    i.ItemLookupCode AS sku,
    i.[Description] AS [name],
    i.Price AS price,
    i.SalePrice AS sale_price,
    i.UnitOfMeasure AS unit,
    i.[Weight] AS [weight],
    ROUND(i.Quantity, 2) AS qty,
    i.WebItem as web_item,
    i.Inactive as inactive,
    ExtendedDescription AS short_description,
    ExtendedDescription AS [description],
    LastUpdated AS [last_updated],
    SaleType AS sale_type
FROM Item i
WHERE i.Inactive <> 1

-- fixture sql-server-f65b94e74fa27c235bf9
INSERT INTO [OrderEntry] (
  OrderID,
  ItemID,
  FullPrice,
  Price,
  QuantityOnOrder,
  [Description],
  TransactionTime
)
VALUES (
  @order_id,
  @item_id,
  @full_price,
  @price,
  @quantity,
  @name,
  @transaction_time
);
INSERT INTO [TransactionEntry] (
    TransactionNumber,
    ItemID,
    FullPrice,
    Price,
    Quantity,
    TransactionTime,
    ItemType,
    PriceSource
)
VALUES (
  @transaction_number,
  @item_id,
  @full_price,
  @price,
  @quantity,
  @transaction_time,
  0,
  1
);
SELECT @__idx as __idx

-- fixture sql-server-fc332240df1806bd5ba7
SELECT DISTINCT CONVERT(NVARCHAR(255), c.ID) AS ID, c.[Name], CONVERT(NVARCHAR(255), d.ID) AS ParentID, d.[Name] AS ParentName
FROM Category c
LEFT JOIN Department d ON d.ID = c.DepartmentID

-- fixture sql-server-fe661cdd2b708319f3ea
SELECT 
    e.Commission AS commission,
    e.Cost AS cost,
    e.FullPrice AS full_price,
    e.StoreID AS store_id,
    e.ID AS id,
    e.TransactionNumber AS transaction_number,
    e.ItemID AS item_id,
    e.Price AS price,
    e.PriceSource AS price_source,
    e.Quantity AS quantity,
    e.SalesRepID AS sales_rep_id,
    e.Taxable AS taxable,
    e.DetailID AS detail_id,
    e.Comment AS comment,
    e.DBTimeStamp AS db_time_stamp,
    e.DiscountReasonCodeID AS discount_reason_code_id,
    e.ReturnReasonCodeID AS return_reason_code_id,
    e.TaxChangeReasonCodeID AS tax_change_reason_code_id,
    e.SalesTax AS sales_tax,
    e.QuantityDiscountID AS quantity_discount_id,
    e.ItemType AS item_type,
    e.ComputedQuantity AS computed_quantity,
    e.TransactionTime AS transaction_time,
    e.IsAddMoney AS is_add_money,
    e.VoucherID AS voucher_id,
    i.ItemLookupCode AS sku
FROM TransactionEntry e
LEFT JOIN Item i ON e.ItemID = i.ID
WHERE e.TransactionNumber > 100000
ORDER BY e.TransactionNumber DESC

