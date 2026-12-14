-- fixture sql-server-018367fc30a9da5de068
SELECT * FROM Customer WHERE EmailAddress = @email

-- fixture sql-server-0576b72dd734fa1c7f5b
SELECT code FROM Supplier
WHERE code = @code

-- fixture sql-server-0df6a1267347b55a5c72
INSERT INTO Worksheet_ItemUpdate(
  WorksheetID,
  ItemID
)
VALUES
(
  @worksheet_id,
  @item_id
);
SELECT ID FROM Worksheet_ItemUpdate
WHERE WorksheetID = @worksheet_id AND ItemID = @item_id

-- fixture sql-server-1ce20f1e86a5273b2233
INSERT INTO Customer(
  Address,
  Address2,
  FirstName,
  City,
  Zip,
  Country,
  PhoneNumber,
  FaxNumber,
  EmailAddress,
  TaxExempt,
  TaxNumber,
  CustomNumber1,
  CustomNumber2,
  CustomNumber3,
  CustomNumber5
)
VALUES (
  CAST(@address as nvarchar),
  CAST(@address2 as nvarchar),
  CAST(@name as nvarchar),
  CAST(@city as nvarchar),
  CAST(@post_code as nvarchar),
  CAST(@country as nvarchar),
  CAST(@mobile as nvarchar),
  CAST(@fax as nvarchar),
  CAST(@email as nvarchar),
  CAST(@vat_group as nvarchar),
  CAST(@tax_number as nvarchar),
  CAST(@cf_accepted_marketing as integer),
  CAST(@cf_dob as integer),
  CAST(@cf_mob as integer),
  CAST(@cf_config_fiscal as integer)
);
SELECT AccountNumber as number FROM Customer WHERE EmailAddress = @email

-- fixture sql-server-1dfd741d2b98a6489f99
INSERT INTO Alias (
  ItemID,
  Alias
)
VALUES (
  CAST(@id as nvarchar),
  CAST(@alias as nvarchar)
);
SELECT ItemID as id FROM Alias WHERE ItemID = @id

-- fixture sql-server-281f92433897cdfdfa53
SELECT 
    t.TransactionNumber AS transaction_number,
    t.StoreID AS store_id,
    t.BatchNumber AS batch_number,
    t.CashierID AS cashier_id,
    c.AccountNumber AS customer_id,
    t.Total AS total,
    t.SalesTax AS sales_tax,
    t.Time AS time,
    t.Comment AS comment,
    t.ReferenceNumber AS reference_number,
    t.AutoID AS auto_id,
    t.Status AS invoice_status,
    t.ExchangeID AS exchange_id,
    t.ChannelType AS channel_type,
    t.RecallID AS recall_id,
    t.RecallType AS recall_type,
    b.RegisterID AS register_id,
    n.NCFNumber AS ncf_number,
    n.NCFType AS ncf_type,
    e.NCFDueDate AS ncf_due_date
FROM [Transaction] t
LEFT JOIN Batch b ON t.BatchNumber = b.BatchNumber
LEFT JOIN Customer c ON t.CustomerID = c.ID
LEFT JOIN bcNCFHistory n ON t.TransactionNumber = n.TransactionId
LEFT JOIN eCF_History e ON t.TransactionNumber = e.TransactionNumber
ORDER BY t.TransactionNumber DESC

-- fixture sql-server-2f5480a976f004d40f79
UPDATE CustomerAlias
SET AccountAlias = @alias
WHERE AccountNumber = @account_number;
SELECT AccountAlias as alias FROM CustomerAlias WHERE AccountNumber = @account_number

-- fixture sql-server-34c458de7e10f28c017d
SELECT ID FROM WorkSheet
WHERE Notes = @notes

-- fixture sql-server-3e25c0ca33d47edf5867
INSERT INTO WorksheetStore(
  WorksheetID,
  StoreID,
  Status
)
VALUES
(@worksheet_id,@store_id,2)
SELECT ID FROM Worksheet WHERE Notes = @notes;

-- fixture sql-server-489f036cf33183585de1
SELECT ItemID AS id FROM Alias
WHERE ItemID = @id

-- fixture sql-server-4acb953e7077c7022297
SELECT 
    a.AccountAlias AS account_alias,
    c.AccountNumber AS account_number,
    c.FirstName AS first_name,
    c.LastName AS last_name,
    c.Address AS address,
    c.Address2 AS address_2,
    c.City AS city,
    c.Zip AS zip,
    c.Country AS country,
    c.PhoneNumber AS phone_number,
    c.FaxNumber AS fax_number,
    c.EmailAddress AS email,
    c.TaxExempt AS tax_exempt,
    c.TaxNumber AS tax_number,
    c.CustomNumber1 AS accepts_marketing,
    c.CustomNumber2 AS dob,
    c.CustomNumber3 AS mob,
    c.CustomNumber5 AS tipo_e_cf
FROM Customer c
LEFT JOIN CustomerAlias a ON c.AccountNumber = a.AccountNumber

-- fixture sql-server-4c73cda66cc221a5c69d
UPDATE Customer
SET
  Address = CAST(@address as nvarchar),
  Address2 = CAST(@address2 as nvarchar),
  City = CAST(@city as nvarchar),
  Zip = CAST(@post_code as nvarchar),
  Country = CAST(@country as nvarchar),
  PhoneNumber = CAST(@mobile as nvarchar),
  FaxNumber = CAST(@fax as nvarchar),
  EmailAddress = CAST(@email as nvarchar),
  TaxExempt = CAST(@vat_group as nvarchar),
  TaxNumber = CAST(@tax_number as nvarchar),
  CustomNumber1 = CAST(@cf_accepted_marketing as integer),
  CustomNumber2 = CAST(@cf_dob as integer),
  CustomNumber3 = CAST(@cf_mob as integer),
  CustomNumber5 = CAST(@cf_config_fiscal as integer)
WHERE EmailAddress = @email
SELECT AccountNumber as number FROM Customer WHERE EmailAddress = @email

-- fixture sql-server-5258b640e89bbdb05445
UPDATE Item
SET
  ItemLookUpCode = CAST(@sku as nvarchar),
  Description =           CAST(@name as nvarchar),
  ExtendedDescription =           CAST(@description as text),
  CategoryID =           CAST(@category_id as integer),
  DepartmentID =           CAST(@department_id as integer),
  ItemType =           CAST(@type as integer),
  Inactive =           CAST(@inactive as integer),
  Cost =           CAST(@cost as float),
  Price =           CAST(@price as float),
  Quantity =           CAST(@qty as float),
  UnitOfMeasure =           CAST(@unit as nvarchar),
  SupplierID =           CAST(@supplier_id as integer),
  Subdescription1 =           CAST(@sub1 as nvarchar),
  Subdescription2 =           CAST(@sub2 as nvarchar),
  Subdescription3 =           CAST(@sub3 as nvarchar),
  BinLocation =           CAST(@bin_location as nvarchar),
  WebItem =           CAST(@web as integer),
  PictureName = CAST(@picture as nvarchar),
  BarcodeFormat = 6
WHERE ItemLookUpCode = @sku
SELECT id FROM Item WHERE ItemLookUpCode = @sku

-- fixture sql-server-5716fed5e899fa64e2b8
SELECT 
  [BatchNumber] AS batch_number,
  [CreditCardExpiration] AS credit_card_expiration,
  [OrderHistoryID] AS order_history_id,
  [DropPayoutID] AS drop_payout_id,
  [StoreID] AS store_id,
  [ID] AS id,
  [TransactionNumber] AS transaction_number,
  [TenderID] AS tender_id,
  [PaymentID] AS payment_id,
  [Description] AS description,
  [CreditCardNumber] AS credit_card_number,
  [CreditCardApprovalCode] AS credit_card_approval_code,
  [Amount] AS amount,
  [AccountHolder] AS account_holder,
  [DBTimeStamp] AS db_time_stamp,
  [RoundingError] AS rounding_error,
  [AmountForeign] AS amount_foreign,
  [AutoID] AS auto_id,
  [BankNumber] AS bank_number,
  [SerialNumber] AS serial_number,
  [State] AS state,
  [License] AS license,
  [BirthDate] AS birth_date,
  [TransitNumber] AS transit_number,
  [VisaNetAuthorizationID] AS visa_net_authorization_id,
  [DebitSurcharge] AS debit_surcharge,
  [CashBackSurcharge] AS cash_back_surcharge,
  [IsCreateNew] AS is_create_new
FROM [CENTRAL].[dbo].[TenderEntry]

-- fixture sql-server-7bad425ac9dd13dc1f95
INSERT INTO Category (
  code,
  name,
  DepartmentID
)
VALUES (
  @code,
  @name,
  @department_id
);
SELECT id FROM Category WHERE code = @code

-- fixture sql-server-829f903b7b9df1813794
INSERT INTO CustomerAlias (
  AccountNumber,
  AccountAlias
)
VALUES (
  @account_number,
  @alias
);
SELECT AccountAlias as alias FROM CustomerAlias WHERE AccountNumber = @account_number

-- fixture sql-server-8b1b59dfb84da6102cca
INSERT INTO Item (
  ItemLookUpCode,
  Description,
  ExtendedDescription,
  CategoryID,
  DepartmentID,
  ItemType,
  Inactive,
  Cost,
  Price,
  Quantity,
  UnitOfMeasure,
  SupplierID,
  Subdescription1,
  Subdescription2,
  Subdescription3,
  BinLocation,
  WebItem,
  PictureName,
  BarcodeFormat
)
VALUES (
  CAST(@sku as nvarchar),
  CAST(@name as nvarchar),
  CAST(@description as nvarchar),
  CAST(@category_id as integer),
  CAST(@department_id as integer),
  CAST(@type as integer),
  CAST(@inactive as integer),
  CAST(@cost as float),
  CAST(@price as float),
  CAST(@qty as float),
  CAST(@unit as nvarchar),
  CAST(@supplier_id as integer),
  CAST(@sub1 as nvarchar),
  CAST(@sub2 as nvarchar),
  CAST(@sub3 as nvarchar),
  CAST(@bin_location as nvarchar),
  CAST(@web as integer),
  CAST(@picture as nvarchar),
  6
);
SELECT id FROM Item WHERE ItemLookUpCode = @sku

-- fixture sql-server-8c834a710b7fd4b017fe
SELECT 
    e.[Commission] AS commission,
    e.[Cost] AS cost,
    e.[FullPrice] AS full_price,
    e.[StoreID] AS store_id,
    e.[ID] AS id,
    e.[TransactionNumber] AS transaction_number,
    i.ItemLookupCode AS item_id,
    e.[Price] AS price,
    e.[PriceSource] AS price_source,
    e.[Quantity] AS quantity,
    r.[Name] AS sales_rep_id,
    e.[Taxable] AS taxable,
    e.[DetailID] AS detail_id,
    e.[Comment] AS comment,
    e.[DBTimeStamp] AS db_time_stamp,
    e.[AutoID] AS auto_id,
    e.[DiscountReasonCodeID] AS discount_reason_code_id,
    e.[ReturnReasonCodeID] AS return_reason_code_id,
    e.[TaxChangeReasonCodeID] AS tax_change_reason_code_id,
    e.[SalesTax] AS sales_tax,
    e.[QuantityDiscountID] AS quantity_discount_id,
    e.[ItemType] AS item_type,
    e.[ComputedQuantity] AS computed_quantity,
    e.[TransactionTime] AS transaction_time,
    e.[IsAddMoney] AS is_add_money,
    e.[VoucherID] AS voucher_id
FROM [CENTRAL].[dbo].[TransactionEntry] e
LEFT JOIN [Item] i ON e.ItemID = i.ID
LEFT JOIN [SalesRep] r ON e.SalesRepID = r.ID
ORDER BY TransactionNumber DESC

-- fixture sql-server-a5f746226a6744d14fa4
UPDATE Department
SET name = @name
WHERE code = @code;
SELECT id FROM Department WHERE code = @code

-- fixture sql-server-ac01d1d0c20c20a69fbb
SELECT SyncGuid FROM Item
WHERE ItemLookUpCode = @sku

-- fixture sql-server-ac816b28e1dd22f2fe34
INSERT INTO Worksheet(
  Style,
  EffectiveDate,
  Status,
  Title,
  Notes
)
VALUES(
  261,
  GETDATE(),
  2,
  @title,
  @notes
);
SELECT ID FROM Worksheet WHERE Notes = @notes;

-- fixture sql-server-b29962b95ac0a5603467
INSERT INTO Supplier (
  Code,
  SupplierName
)
VALUES (
  @code,
  @name
);
SELECT id FROM Supplier WHERE code = @code

-- fixture sql-server-bdeb3cf5ed4c825b549d
UPDATE Supplier
SET SupplierName = @name
WHERE Code = @code;
SELECT id FROM Supplier WHERE code = @code

-- fixture sql-server-c0117c5980d632afc711
SELECT 
  [HQID] AS hqid,
  [LastUpdated] AS last_updated,
  [Number] AS number,
  [StoreID] AS store_id,
  [ID] AS id,
  [Name] AS name,
  [FloorLimit] AS floor_limit,
  [ReturnLimit] AS return_limit,
  [CashDrawerNumber] AS cash_drawer_number,
  [SecurityLevel] AS security_level,
  [Privileges] AS privileges,
  [EmailAddress] AS email_address,
  [FailedLogonAttempts] AS failed_logon_attempts,
  [DBTimeStamp] AS db_time_stamp,
  [MaxOverShortAmount] AS max_over_short_amount,
  [MaxOverShortPercent] AS max_over_short_percent,
  [OverShortLimitType] AS over_short_limit_type,
  [AutoID] AS auto_id,
  [Telephone] AS telephone,
  [PasswordChangedDate] AS password_changed_date,
  [PasswordResetFlag] AS password_reset_flag,
  [Inactive] AS inactive,
  [POSTaskpad] AS pos_taskpad,
  [SyncGuid] AS sync_guid
FROM [CENTRAL].[dbo].[Cashier]

-- fixture sql-server-cfebc2856c07ffc9ad12
SELECT code FROM Category
WHERE code = @code

-- fixture sql-server-d64e9f9ccc3780e2f9ef
SELECT code FROM Department
WHERE code = @code

-- fixture sql-server-d954bcbb7460adf8bd24
SELECT ID FROM [Worksheet_ItemUpdate]
WHERE WorksheetID = @worksheet_id AND ItemID = @item_id

-- fixture sql-server-da10d4b06ebf7f887b57
SELECT ItemLookUpCode FROM Item
WHERE ItemLookUpCode = @sku

-- fixture sql-server-e315252102fddaaf879e
INSERT INTO Department (
  code,
  name
)
VALUES (
  @code,
  @name
);
SELECT id FROM Department WHERE code = @code

-- fixture sql-server-e73d1656f8da0a592a5e
SELECT AccountNumber AS account_number FROM CustomerAlias
WHERE AccountNumber = @account_number

-- fixture sql-server-ee258a1a71903102a01a
UPDATE Alias
SET
  Alias = CAST(@alias as nvarchar)
WHERE ItemID = @id
SELECT ItemID AS id FROM Alias WHERE ItemID = @id

-- fixture sql-server-f85e1bd300378c4c36f0
UPDATE Category
SET name = @name, DepartmentID = @department_id
WHERE code = @code;
SELECT id FROM Category WHERE code = @code

