-- fixture postgresql-7f659280ab0bbc6a0f3d
SELECT
  QBO_INVENTORY.__id AS __from_id,
  ECW_PRODUCT.__id,
  ECW_PRODUCT. __destination_id
FROM
  "__hss_qbo_inventory" QBO_INVENTORY
  INNER JOIN "__hss_qbo_item" QBO_ITEM ON QBO_ITEM.item_id = QBO_INVENTORY.item_id
  INNER JOIN "__hss_cust06_product" ECW_PRODUCT ON ECW_PRODUCT.sku = QBO_ITEM.sku

-- fixture postgresql-8125ddb51bbf510ee0ed
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "__hss_cust06_product" PRODUCT
  
WHERE
  PRODUCT.unlimited::BOOLEAN IS TRUE
    
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-1571b520201dc7d0eb40
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.display_name,
  CUSTOMER.primary_email_addr_address

  
FROM
  __hss_qbo_customer CUSTOMER

WHERE
  CUSTOMER.primary_phone_free_form_number !~ 'fixture'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-16b6a9b310c3e4048e9b
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type

FROM
  __hss_qbo_item ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM __hss_qbo_exclude_item_type_schema)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.unit_price::NUMERIC = 0

  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-1888ca01141f2f69223d
SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable2**
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable3**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable4**)::TEXT AS value 
  
UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable5**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable6**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable7**
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable8**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable9**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable10**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable11**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable12**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable13**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable14**
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable15**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable16**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable17**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable18**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable19**
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable20**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable21**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable22**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable23**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable24**)::TEXT AS value 
  
UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable25**)::TEXT AS value 
  
UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable26**)::TEXT AS value 
  
UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    (SELECT COUNT(*) FROM **FixtureVariable27**)
    + (SELECT COUNT(*) FROM **FixtureVariable28**)
  )::TEXT AS value

-- fixture postgresql-8859489f46703544167c
SELECT
  CUST36_ITEM.__id AS hss_record_id,

  CUST36_ITEM.sku,
  CUST36_ITEM.name AS cust36_product_name,
  CUST36_ITEM.qty_on_hand AS cust36_inventory,

  CUST06_PRODUCT.name AS cust06_product_name,
  CUST06_PRODUCT.quantity AS cust06_product_inventory,

  ABS(
    COALESCE(CUST36_ITEM.qty_on_hand::NUMERIC, 0) - COALESCE(CUST06_PRODUCT.quantity::NUMERIC, 0)
  )::TEXT AS inventory_difference
  
FROM "**FixtureVariable1**" CUST36_ITEM
INNER JOIN "**FixtureVariable2**" CUST06_PRODUCT ON CUST06_PRODUCT.sku = CUST36_ITEM.sku

WHERE
  CUST36_ITEM.__id > @hss_record_id::UUID 

ORDER BY
  CUST36_ITEM.__id

LIMIT @__limit;

-- fixture postgresql-1f6a7505e575f89ac8b5
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type

FROM
  __hss_qbo_item ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM __hss_qbo_exclude_item_type_schema)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.unit_price IS NULL

  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-2ac7ac1bc462fbe50c7e
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.display_name

FROM
  __hss_qbo_customer CUSTOMER

WHERE
  CUSTOMER.primary_email_addr_address  !~ 'fixture'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-ba6742cd10f41456a3df
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email

  
FROM "__hss_cust06_customer" CUSTOMER

WHERE
  CUSTOMER.email !~ 'fixture'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-b244d7a6e054909b8ad3
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "__hss_cust06_product" PRODUCT

WHERE
  PRODUCT.price IS NULL 

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-3465d76ca73ce60adc59
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email

FROM "__hss_cust06_customer" CUSTOMER

WHERE
  NOT EXISTS (
    SELECT 1
    FROM __hss_cust06_customer_shipaddr CUSTOMER_SHIPPING_ADDRESS
    WHERE CUSTOMER_SHIPPING_ADDRESS.customer_id = CUSTOMER.customer_id
  )
        
  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-3639d7c20e5aadd1af9c
select to_char(metadata_last_updated_time::timestamptz - INTERVAL 'fixture', 'fixture') as metadata_last_updated_time from __hss_qbo_customer _ where _.metadata_last_updated_time is not null and _.metadata_last_updated_time != '' order by _.metadata_last_updated_time desc limit 1;

-- fixture postgresql-2b104ffce2887d33b898
SELECT
  ECW_PRODUCT.product_id
FROM
  "__hss_qbo_inventory" QBO_INVENTORY
  INNER JOIN "__hss_qbo_item" QBO_ITEM ON QBO_ITEM.item_id = QBO_INVENTORY.item_id
  INNER JOIN "__hss_cust06_product" ECW_PRODUCT ON ECW_PRODUCT.sku = QBO_ITEM.sku
WHERE
  QBO_INVENTORY.__id = @__id

-- fixture postgresql-0b97167ef152b2e56d85
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "__hss_cust06_product" PRODUCT

WHERE
  PRODUCT.price::NUMERIC = 0

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-4f68be7051c32221fd7b
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type,
  ITEM.unit_price

FROM
  __hss_qbo_item ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM __hss_qbo_exclude_item_type_schema)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.unit_price::NUMERIC < 0

  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-581715843b947242fccd
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.display_name

FROM
  __hss_qbo_customer CUSTOMER

WHERE
  CUSTOMER.primary_email_addr_address IS NULL

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-26e4b096424840db93e1
SELECT
  CUST36_ITEM.__id AS cust36_internal_id,
  CUST36_ITEM.sku AS cust36_sku,
  CUST36_ITEM.name AS cust36_product_name,
  CUST36_ITEM.qty_on_hand AS cust36_inventory,

  CUST06_PRODUCT.__id AS cust06_internal_id,
  CUST06_PRODUCT.sku AS cust06_sku,
  CUST06_PRODUCT.name AS cust06_product_name,
  CUST06_PRODUCT.quantity AS cust06_inventory,

  ABS(
    COALESCE(CUST36_ITEM.qty_on_hand::NUMERIC, 0) - COALESCE(CUST06_PRODUCT.quantity::NUMERIC, 0)
  )::TEXT AS mismatch_inventory

FROM "**FixtureVariable1**" CUST36_ITEM
FULL OUTER JOIN "**FixtureVariable2**" CUST06_PRODUCT ON CUST06_PRODUCT.sku = CUST36_ITEM.sku

WHERE
  (
    CUST36_ITEM.__id > @cust36_internal_id::UUID 
    OR CUST06_PRODUCT.__id > @cust06_internal_id::UUID
  )
  AND (
    COALESCE(CUST36_ITEM.qty_on_hand::NUMERIC, 0) != COALESCE(CUST06_PRODUCT.quantity::NUMERIC, 0)
  )

ORDER BY
  CUST36_ITEM.__id, 
  CUST06_PRODUCT.__id

LIMIT @__limit;

-- fixture postgresql-f9a586f6e6519e38ce85
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name
  
FROM
  "__hss_cust06_product" PRODUCT

WHERE
  PRODUCT.sku IS NULL

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-999b4ee92c4919c08612
SELECT
  CUST36_ITEM.__id AS cust36_internal_id,
  CUST36_ITEM.sku AS cust36_sku,
  CUST36_ITEM.name AS cust36_product_name,

  CUST06_PRODUCT.__id AS cust06_internal_id,
  CUST06_PRODUCT.sku AS cust06_sku,
  CUST06_PRODUCT.name AS cust06_product_name,

  CASE WHEN CUST36_ITEM.sku IS NULL THEN 'fixture' ELSE 'fixture' END AS exist_in_cust36,
  CASE WHEN CUST06_PRODUCT.sku IS NULL THEN 'fixture' ELSE 'fixture' END AS exist_in_cust06

FROM "**FixtureVariable1**" CUST36_ITEM
FULL OUTER JOIN "**FixtureVariable2**" CUST06_PRODUCT ON CUST06_PRODUCT.sku = CUST36_ITEM.sku

WHERE
  (
    CUST36_ITEM.__id > @cust36_internal_id::UUID 
    OR CUST06_PRODUCT.__id > @cust06_internal_id::UUID
  )

ORDER BY
  CUST36_ITEM.__id, 
  CUST06_PRODUCT.__id

LIMIT @__limit;

-- fixture postgresql-d319cd62b1366102683c
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email

FROM "__hss_cust06_customer" CUSTOMER

WHERE
  NOT EXISTS (
    SELECT 1
    FROM __hss_cust06_customer_contact CUSTOMER_CONTACT
    WHERE CUSTOMER_CONTACT.customer_id = CUSTOMER.customer_id
      AND CUSTOMER_CONTACT.type = 'fixture'
      AND CUSTOMER_CONTACT.is_default::BOOLEAN IS TRUE
  )
        
  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-6abaaadf9226a0d2d9ac
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id AS customer_id,
  CUSTOMER.fully_qualified_name AS name,
  CUSTOMER.ship_addr_line1,
  CUSTOMER.ship_addr_line2,
  CUSTOMER.ship_addr_city,
  CUSTOMER.ship_addr_country_sub_division_code,
  CUSTOMER.ship_addr_postal_code,
  CUSTOMER.ship_addr_country

FROM
  __hss_qbo_customer CUSTOMER

  
WHERE
  (
    (CUSTOMER.ship_addr_line1 IS NULL AND CUSTOMER.ship_addr_line2 IS NULL)
    OR CUSTOMER.ship_addr_city IS NULL 
    OR CUSTOMER.ship_addr_country_sub_division_code IS NULL 
    OR CUSTOMER.ship_addr_postal_code IS NULL
    OR CUSTOMER.ship_addr_country IS NULL
  )
    
  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit

-- fixture postgresql-9db03cc67ec27dec900a
UPDATE __hss_cust06_customer
SET
  __status = 3,
  updated = TO_CHAR(NOW(), 'fixture')
WHERE customer_id = @customer_id;
UPDATE __hss_cust06_customer_contact
SET
  __status = 3,
  timestamp = TO_CHAR(NOW(), 'fixture')
WHERE customer_id = @customer_id;

-- fixture postgresql-d71ab314c9d3fff5036c
SELECT
  CUST36_ITEM.__id AS hss_record_id,
  
  CUST36_ITEM.item_id,
  CUST36_ITEM.sku,
  CUST36_ITEM.name,
  CUST36_ITEM.qty_on_hand
  
FROM "**FixtureVariable1**" CUST36_ITEM

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "**FixtureVariable2**" CUST06_PRODUCT
    WHERE CUST06_PRODUCT.sku = CUST36_ITEM.sku
  )

  AND (
    CUST36_ITEM.__id > @hss_record_id::UUID 
    AND (CUST36_ITEM.__status & 2) = 0
  )

ORDER BY
  CUST36_ITEM.__id

LIMIT @__limit;

-- fixture postgresql-806b09db850b9d88a9bc
WITH CTE AS (
  SELECT DISTINCT ITEM.sku

  FROM __hss_qbo_item ITEM
  
  WHERE
    ITEM.type NOT IN (SELECT item_type FROM __hss_qbo_exclude_item_type_schema)
    AND ITEM.sku IS NOT NULL
    AND (ITEM.__status & 2) = 0
    AND EXISTS (
      SELECT 1 
      FROM __hss_qbo_item ITEM_2 
      WHERE ITEM_2.sku = ITEM.sku AND ITEM_2.__id != ITEM.__id
    ) 
)

SELECT
  ITEM.__id,
  ITEM.item_id as item_id,
  ITEM.sku as sku,
  ITEM.name as name,
  ITEM.type as type

FROM __hss_qbo_item ITEM
  
WHERE 
  EXISTS (SELECT 1 FROM CTE WHERE CTE.sku = ITEM.sku)
  AND ITEM.__id > UUID(@__id)

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-843ed4b6bc2fec4ca53d
UPDATE __hss_qbo_item
SET
  __status = 3,
  metadata_last_updated_time = TO_CHAR(NOW()::TIMESTAMPTZ, 'fixture')
WHERE item_id = @item_id
;

-- fixture postgresql-8af645476efcc38c6f4d
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.display_name,
  CUSTOMER.primary_email_addr_address
  
FROM
  __hss_qbo_customer CUSTOMER

WHERE
  CUSTOMER.primary_phone_free_form_number IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-939fffbd09a2149dd9a8
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name

FROM
  __hss_qbo_item ITEM

WHERE
  ITEM.type = 'fixture'
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.qty_on_hand IS NULL 
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-50d30bdeb6b344c03ac4
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name
  
FROM "__hss_cust06_customer" CUSTOMER

WHERE
  CUSTOMER.email IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-781933ad810937870a59
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name,
  PRODUCT.price

FROM
  "__hss_cust06_product" PRODUCT

WHERE
  PRODUCT.price::NUMERIC < 0

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-7e4c87e6c648cbf42c60
SELECT
  CUST36_ITEM.__id AS hss_record_id,
  
  CUST36_ITEM.item_id,
  CUST36_ITEM.sku,
  CUST36_ITEM.name,
  CUST36_ITEM.qty_on_hand
  
FROM "__hss_qbo_item" CUST36_ITEM

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "__hss_cust06_product" CUST06_PRODUCT
    WHERE CUST06_PRODUCT.sku = CUST36_ITEM.sku
  )

  AND (
    CUST36_ITEM.__id > @hss_record_id::UUID 
    AND (CUST36_ITEM.__status & 2) = 0
  )

ORDER BY
  CUST36_ITEM.__id

LIMIT @__limit;

-- fixture postgresql-a0be87c6dde8067c35af
UPDATE __hss_qbo_customer
SET
  __status = 3,
  metadata_last_updated_time = TO_CHAR(NOW()::TIMESTAMPTZ, 'fixture')
WHERE item_id = @item_id
;

-- fixture postgresql-8214bba880ef482cf8aa
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name
  
FROM
  "__hss_cust06_product" PRODUCT

WHERE
  PRODUCT.sku !~ 'fixture'

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-4283675181ddd9e8ac77
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "__hss_cust06_product" PRODUCT
  
WHERE
  PRODUCT.unlimited::BOOLEAN IS FALSE
  AND PRODUCT.quantity IS NULL 
    
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-b3e1b9b8b33c2d2fd49b
SELECT
  ECW_PRODUCT.product_id
FROM
  "**FixtureVariable1**" QBO_INVENTORY
  INNER JOIN "**FixtureVariable2**" QBO_ITEM ON QBO_ITEM.item_id = QBO_INVENTORY.item_id
  INNER JOIN "**FixtureVariable3**" ECW_PRODUCT ON ECW_PRODUCT.sku = QBO_ITEM.sku
WHERE
  QBO_INVENTORY.__id = @__id

-- fixture postgresql-27e64b804e279bd3a290
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email,
  CUSTOMER_CONTACT.contact AS primary_phone

  
FROM "__hss_cust06_customer" CUSTOMER
LEFT JOIN __hss_cust06_customer_contact CUSTOMER_CONTACT ON CUSTOMER_CONTACT.customer_id = CUSTOMER.customer_id

WHERE
  CUSTOMER_CONTACT.type = 'fixture'
  AND CUSTOMER_CONTACT.is_default::BOOLEAN IS TRUE
  AND CUSTOMER_CONTACT.contact !~ 'fixture' 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-c5cd9288b4449e003652
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type

FROM
  __hss_qbo_item ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM __hss_qbo_exclude_item_type_schema)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.sku IS NULL
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-c9feb84fa6662a978cde
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type

FROM
  __hss_qbo_item ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM __hss_qbo_exclude_item_type_schema)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.sku !~ 'fixture'
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-cd54f539533265c475f7
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id AS customer_id,
  CUSTOMER.fully_qualified_name AS name,
  CUSTOMER.bill_addr_line1,
  CUSTOMER.bill_addr_line2,
  CUSTOMER.bill_addr_city,
  CUSTOMER.bill_addr_country_sub_division_code,
  CUSTOMER.bill_addr_postal_code,
  CUSTOMER.bill_addr_country

FROM
  __hss_qbo_customer CUSTOMER

WHERE
  (
    (CUSTOMER.bill_addr_line1 IS NULL AND CUSTOMER.bill_addr_line2 IS NULL)
    OR CUSTOMER.bill_addr_city IS NULL 
    OR CUSTOMER.bill_addr_country_sub_division_code IS NULL 
    OR CUSTOMER.bill_addr_postal_code IS NULL
    OR CUSTOMER.bill_addr_country IS NULL
  )
    
  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-98e7704b5648be5d24e6
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER_SHIPPING_ADDRESS.country_name,
  CUSTOMER_SHIPPING_ADDRESS.state_or_province_name,
  CUSTOMER_SHIPPING_ADDRESS.street,
  CUSTOMER_SHIPPING_ADDRESS.city,
  CUSTOMER_SHIPPING_ADDRESS.postal_code

  
FROM "__hss_cust06_customer" CUSTOMER
LEFT JOIN __hss_cust06_customer_shipaddr CUSTOMER_SHIPPING_ADDRESS ON CUSTOMER_SHIPPING_ADDRESS.customer_id = CUSTOMER.customer_id

WHERE
  CUSTOMER_SHIPPING_ADDRESS.default_address::BOOLEAN IS TRUE
  AND (
    CUSTOMER_SHIPPING_ADDRESS.country_name IS NULL
    OR CUSTOMER_SHIPPING_ADDRESS.state_or_province_name IS NULL
    OR CUSTOMER_SHIPPING_ADDRESS.street IS NULL
    OR CUSTOMER_SHIPPING_ADDRESS.city IS NULL
    OR CUSTOMER_SHIPPING_ADDRESS.postal_code IS NULL
  )  

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-fb717e823d67146ab552
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "__hss_cust06_product" PRODUCT
  
WHERE
  PRODUCT.unlimited::BOOLEAN IS FALSE
  AND PRODUCT.quantity::NUMERIC < 0
    
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-6e412dd5e5538c4a96f7
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "__hss_cust06_product" PRODUCT
  
WHERE
  PRODUCT.unlimited::BOOLEAN IS FALSE
  AND PRODUCT.quantity::NUMERIC = 0
    
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-2f2bb53ced10f69066b1
SELECT
  CUST36_ITEM.__id AS hss_record_id,

  CUST36_ITEM.sku,
  CUST36_ITEM.name AS cust36_product_name,
  CUST36_ITEM.qty_on_hand AS cust36_inventory,

  CUST06_PRODUCT.name AS cust06_product_name,
  CUST06_PRODUCT.quantity AS cust06_product_inventory,

  ABS(
    COALESCE(CUST36_ITEM.qty_on_hand::NUMERIC, 0) - COALESCE(CUST06_PRODUCT.quantity::NUMERIC, 0)
  )::TEXT AS inventory_difference

  
FROM "__hss_qbo_item" CUST36_ITEM
INNER JOIN "__hss_cust06_product" CUST06_PRODUCT ON CUST06_PRODUCT.sku = CUST36_ITEM.sku

WHERE
  CUST36_ITEM.__id > @hss_record_id::UUID 

ORDER BY
  CUST36_ITEM.__id

LIMIT @__limit;

-- fixture postgresql-b7cc6611ad976f509736
SELECT
  CUST06_PRODUCT.__id AS hss_record_id,

  CUST06_PRODUCT.product_id,
  CUST06_PRODUCT.sku,
  CUST06_PRODUCT.name,
  CUST06_PRODUCT.quantity
  
FROM "**FixtureVariable1**" CUST06_PRODUCT

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "**FixtureVariable2**" CUST36_ITEM
    WHERE CUST36_ITEM.sku = CUST06_PRODUCT.sku
  )

  AND (
    CUST06_PRODUCT.__id > @hss_record_id::UUID 
    AND (CUST06_PRODUCT.__status & 2) = 0
  )

ORDER BY
  CUST06_PRODUCT.__id

LIMIT @__limit;

-- fixture postgresql-5e7010b7295ba8a642bc
SELECT
  CUST06_PRODUCT.__id AS hss_record_id,

  CUST06_PRODUCT.product_id,
  CUST06_PRODUCT.sku,
  CUST06_PRODUCT.name,
  CUST06_PRODUCT.quantity
  
FROM "__hss_cust06_product" CUST06_PRODUCT

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "__hss_qbo_item" CUST36_ITEM
    WHERE CUST36_ITEM.sku = CUST06_PRODUCT.sku
  )

  AND (
    CUST06_PRODUCT.__id > @hss_record_id::UUID 
    AND (CUST06_PRODUCT.__status & 2) = 0
  )

ORDER BY
  CUST06_PRODUCT.__id

LIMIT @__limit;

-- fixture postgresql-5dfc818065e465a347fd
SELECT
  CUST36_ITEM.__id AS cust36_internal_id,
  CUST36_ITEM.sku AS cust36_sku,
  CUST36_ITEM.name AS cust36_product_name,
  CUST36_ITEM.unit_price AS cust36_product_price,

  CUST06_PRODUCT.__id AS cust06_internal_id,
  CUST06_PRODUCT.sku AS cust06_sku,
  CUST06_PRODUCT.name AS cust06_product_name,
  CUST06_PRODUCT.price AS cust06_product_price,

  ABS(
    COALESCE(CUST36_ITEM.unit_price::NUMERIC, 0) - COALESCE(CUST06_PRODUCT.price::NUMERIC, 0)
  )::TEXT AS mismatch_price

FROM "**FixtureVariable1**" CUST36_ITEM
FULL OUTER JOIN "**FixtureVariable2**" CUST06_PRODUCT ON CUST06_PRODUCT.sku = CUST36_ITEM.sku

WHERE
  (
    CUST36_ITEM.__id > @cust36_internal_id::UUID 
    OR CUST06_PRODUCT.__id > @cust06_internal_id::UUID
  )
  AND (
    COALESCE(CUST36_ITEM.unit_price::NUMERIC, 0) != COALESCE(CUST06_PRODUCT.price::NUMERIC, 0)
  )

ORDER BY
  CUST36_ITEM.__id, 
  CUST06_PRODUCT.__id

LIMIT @__limit;

-- fixture postgresql-e578c3ee59585f9ad1a3
SELECT
  QBO_INVENTORY.__id AS __from_id,
  ECW_PRODUCT.__id,
  ECW_PRODUCT. __destination_id
FROM
  "**FixtureVariable1**" QBO_INVENTORY
  INNER JOIN "**FixtureVariable2**" QBO_ITEM ON QBO_ITEM.item_id = QBO_INVENTORY.item_id
  INNER JOIN "**FixtureVariable3**" ECW_PRODUCT ON ECW_PRODUCT.sku = QBO_ITEM.sku

-- fixture postgresql-ef7a41ef12c8d52fe6fc
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name

FROM
  __hss_qbo_item ITEM

WHERE
  ITEM.type = 'fixture'
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.qty_on_hand::NUMERIC = 0 
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-f370ac84b37707c79730
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name

FROM
  __hss_qbo_item ITEM

WHERE
  ITEM.type = 'fixture'
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.qty_on_hand::NUMERIC < 0 
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-fc03d1e3dbc5bf8e3252
select to_char(metadata_last_updated_time::timestamptz - INTERVAL 'fixture', 'fixture') as metadata_last_updated_time
from __hss_qbo_item _
where _.metadata_last_updated_time is not null and _.metadata_last_updated_time != ''
order by _.metadata_last_updated_time desc
limit 1;

-- fixture postgresql-49815a9dab8d22f137cf
SELECT
  TO_CHAR(_.updated::TIMESTAMPTZ - INTERVAL 'fixture', 'fixture')
FROM
  __hss_cust06_customer _
WHERE
  _.updated IS NOT NULL AND _.updated != ''
ORDER by
  _.updated DESC
LIMIT
  1;

-- fixture postgresql-65ed1288f59b84713948
SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_qbo_item
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_product_empty_sku)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_product_duplicate_sku)::TEXT AS value 

  
UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_product_empty_price)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_empty_inventory)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_qbo_customer
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_customer_empty_email)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_customer_incor_email_format)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_customer_empty_phone)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_customer_incor_phone_format)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_customer_incompl_billaddr)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_qbo_customer_incompl_shipaddr)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_cust06_product
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_product_incor_sku_format)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_product_duplicate_sku)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_product_empty_price)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_empty_inventory)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_cust06_customer
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_customer_empty_email)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_cust_incor_email_format)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_customer_empty_phone)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_cust_incor_phone_format)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_customer_empty_shipaddr)::TEXT AS value 

  
UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_cust06_cust_incomlete_shipaddr)::TEXT AS value 

  
UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_inventory_exist_qbo_ecw)::TEXT AS value 

  
UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    (SELECT COUNT(*) FROM __hsr_ecw_inventory_not_exist_qbo)
    + (SELECT COUNT(*) FROM __hsr_qbo_inventory_not_exist_ecw)
  )::TEXT AS value

