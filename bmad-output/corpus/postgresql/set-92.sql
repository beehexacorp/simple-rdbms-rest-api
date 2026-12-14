-- fixture postgresql-051dc4944d2788901052
SELECT * 
FROM __hss_sys_a_product_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-06609ff5cdf022585968
SELECT
  INVENTORY.__id,
  INVENTORY.inventory_id,
  INVENTORY.code,
  INVENTORY.warehouse_code,
  INVENTORY.quantity

FROM 
  __hss_sys_a_inventory INVENTORY

WHERE
  INVENTORY.quantity IS NULL

  AND (
    INVENTORY.__id > UUID(@__id)
    AND (INVENTORY.__status & 2) = 0
  )

ORDER BY INVENTORY.__id

LIMIT @__limit

-- fixture postgresql-11083babda48d5816edb
SELECT
  SYSTEM_A.__id AS hss_record_id,

  SYSTEM_A.code,
  SYSTEM_A.warehouse_code,
  SYSTEM_A.quantity

  
FROM "__hss_sys_a_inventory" SYSTEM_A
INNER JOIN "__hss_warehouse_location_mapping" MAPPING ON SYSTEM_A.warehouse_code = MAPPING.system_a_warehouse_code

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "__hss_sys_b_inventory" SYSTEM_B
    WHERE SYSTEM_B.sku = SYSTEM_A.code AND SYSTEM_B.location_code = MAPPING.system_b_location_code
  )

  AND SYSTEM_A.__id > @hss_record_id::UUID 

ORDER BY SYSTEM_A.__id
LIMIT @__limit;

-- fixture postgresql-12935c92c27bdc9ddf05
SELECT
  SYSTEM_B.__id AS hss_record_id,

  SYSTEM_B.sku,
  SYSTEM_B.location_code,
  SYSTEM_B.quantity

  
FROM "__hss_sys_b_inventory" SYSTEM_B
INNER JOIN "__hss_warehouse_location_mapping" MAPPING ON SYSTEM_B.location_code = MAPPING.system_b_location_code

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "__hss_sys_a_inventory" SYSTEM_A
    WHERE SYSTEM_A.code = SYSTEM_B.sku AND SYSTEM_A.warehouse_code = MAPPING.system_a_warehouse_code
  )

  AND SYSTEM_B.__id > @hss_record_id::UUID 

ORDER BY SYSTEM_B.__id
LIMIT @__limit;

-- fixture postgresql-1e47ddbff23d285f1763
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.name

FROM 
  __hss_sys_b_product_variant PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.sku IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-22667998d08eb50358bb
SELECT * 
FROM __hss_sys_a_customer_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-3d468ada794577976ca4
SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_sys_a_product_variant
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_a_product_empty_code
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_a_product_empty_price
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_sys_a_inventory
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_a_empty_inventory
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_sys_a_customer
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_a_customer_emptyemail
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_a_customer_emptyphone
  )::TEXT AS value 

UNION ALL




SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_sys_b_product_variant
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_b_product_empty_sku
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_b_product_empty_price
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_sys_b_inventory
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_b_empty_inventory
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_sys_b_customer
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_b_customer_emptyemail
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sys_b_customer_emptyphone
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_inventory_matched
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_systema_inventory_not_matched
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_systemb_inventory_not_matched
  )::TEXT AS value

-- fixture postgresql-6be813fa664eefbc977b
SELECT * 
FROM __hss_sys_b_product_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-7916a4274cb77b2595eb
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.code,
  PRODUCT_VARIANT.name

FROM 
  __hss_sys_a_product_variant PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.code IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-8c0ffff50cf15c439548
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.phone
  
FROM "__hss_sys_a_customer" CUSTOMER

WHERE
  CUSTOMER.phone IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-97b2df82af6f1a7f77eb
SELECT * 
FROM __hss_sys_a_warehouse_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-999f754e46d53a809bbd
SELECT * 
FROM __hss_sys_a_prod_variant_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-9e684c0fe0fe57d7f14d
SELECT * 
FROM __hss_sys_b_customer_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-b1e44ec9632d92b64478
SELECT * 
FROM __hss_sys_b_prod_variant_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-b534db3d36d15e23e2d5
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email
  
FROM "__hss_sys_b_customer" CUSTOMER

WHERE
  CUSTOMER.email IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-b56766394184767624b9
SELECT * 
FROM __hss_sys_a_inventory_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-bade7dfbc6e0469a80fa
SELECT * 
FROM __hss_sys_b_inventory_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-bbf134273fc2ab9eb953
SELECT * 
FROM __hss_sys_b_salord_line_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-c59c1366d4335839cec6
SELECT
  INVENTORY.__id,
  INVENTORY.inventory_id,
  INVENTORY.sku,
  INVENTORY.location_code,
  INVENTORY.quantity

FROM 
  __hss_sys_b_inventory INVENTORY

WHERE
  INVENTORY.quantity IS NULL

  AND (
    INVENTORY.__id > UUID(@__id)
    AND (INVENTORY.__status & 2) = 0
  )

ORDER BY INVENTORY.__id

LIMIT @__limit

-- fixture postgresql-d92f9d07c4d05de65d37
SELECT * 
FROM __hss_sys_b_sales_order_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-db409f331712469a83f4
SELECT * 
FROM __hss_sys_a_sales_order_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-de92eff0ee1d9ae80d25
SELECT
  SYSTEM_A.__id AS hss_record_id,

  SYSTEM_A.quantity AS system_a_quantity,
  SYSTEM_A.warehouse_code AS system_a_warehouse_code,

  SYSTEM_B.sku,
  SYSTEM_B.quantity AS system_b_quantity,
  SYSTEM_B.location_code AS system_b_location_code,

  ABS(
    COALESCE(SYSTEM_A.quantity::NUMERIC, 0) - COALESCE(SYSTEM_B.quantity::NUMERIC, 0)
  )::TEXT AS inventory_difference

  
FROM "__hss_sys_a_inventory" SYSTEM_A
INNER JOIN "__hss_warehouse_location_mapping" MAPPING ON SYSTEM_A.warehouse_code = MAPPING.system_a_warehouse_code
INNER JOIN "__hss_sys_b_inventory" SYSTEM_B ON SYSTEM_B.sku = SYSTEM_A.code AND SYSTEM_B.location_code = MAPPING.system_b_location_code

WHERE SYSTEM_A.__id > @hss_record_id::UUID 
ORDER BY SYSTEM_A.__id
LIMIT @__limit;

-- fixture postgresql-e1309c2ae84366c802d6
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email
  
FROM "__hss_sys_a_customer" CUSTOMER

WHERE
  CUSTOMER.email IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-f380a93ad9e5ec13c64e
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.code,
  PRODUCT_VARIANT.name,
  PRODUCT_VARIANT.price

FROM 
  __hss_sys_a_product_variant PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.price IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-f465f3894367214e5fe1
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.phone
  
FROM "__hss_sys_b_customer" CUSTOMER

WHERE
  CUSTOMER.phone IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-f8cbf5d88cfafcc20c42
SELECT * 
FROM __hss_sys_b_location_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-fce9a6f2f056b081e284
SELECT * 
FROM __hss_sys_a_salord_line_data_schema
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-fd84574bd5171736e8f5
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.name,
  PRODUCT_VARIANT.price

FROM 
  __hss_sys_b_product_variant PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.price IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

