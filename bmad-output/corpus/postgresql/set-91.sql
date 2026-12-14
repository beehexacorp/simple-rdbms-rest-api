-- fixture postgresql-034e1f4094c97498ae3d
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.email IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-0cb243a493e3ca1cc402
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.phone
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.phone IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-1414fc912c43891b7b4c
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.name,
  PRODUCT_VARIANT.price

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.price IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-5600028fef978feb81c0
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.code,
  PRODUCT_VARIANT.name,
  PRODUCT_VARIANT.price

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.price IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-5d56a78f308abe232334
SELECT * 
FROM **FixtureVariable1**
WHERE __id > UUID(@__id)
ORDER BY __id
LIMIT 1000

-- fixture postgresql-628250b5e88cd113f95a
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.code,
  PRODUCT_VARIANT.name

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.code IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-829dd55ae95c42116445
SELECT
  INVENTORY.__id,
  INVENTORY.inventory_id,
  INVENTORY.code,
  INVENTORY.warehouse_code,
  INVENTORY.quantity

FROM 
  **FixtureVariable1** INVENTORY

WHERE
  INVENTORY.quantity IS NULL

  AND (
    INVENTORY.__id > UUID(@__id)
    AND (INVENTORY.__status & 2) = 0
  )

ORDER BY INVENTORY.__id

LIMIT @__limit

-- fixture postgresql-8a9b66de7a67234cc1e2
SELECT
  INVENTORY.__id,
  INVENTORY.inventory_id,
  INVENTORY.sku,
  INVENTORY.location_code,
  INVENTORY.quantity

FROM 
  **FixtureVariable1** INVENTORY

WHERE
  INVENTORY.quantity IS NULL

  AND (
    INVENTORY.__id > UUID(@__id)
    AND (INVENTORY.__status & 2) = 0
  )

ORDER BY INVENTORY.__id

LIMIT @__limit

-- fixture postgresql-bb62c741944f75e69329
SELECT
  SYSTEM_A.__id AS hss_record_id,

  SYSTEM_A.code,
  SYSTEM_A.warehouse_code,
  SYSTEM_A.quantity
  
FROM "**FixtureVariable1**" SYSTEM_A
INNER JOIN "**FixtureVariable2**" MAPPING ON SYSTEM_A.warehouse_code = MAPPING.system_a_warehouse_code

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "**FixtureVariable3**" SYSTEM_B
    WHERE SYSTEM_B.sku = SYSTEM_A.code AND SYSTEM_B.location_code = MAPPING.system_b_location_code
  )

  AND SYSTEM_A.__id > @hss_record_id::UUID 

ORDER BY SYSTEM_A.__id
LIMIT @__limit;

-- fixture postgresql-cdc4001378b0259b7f92
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.name

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.sku IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-dd0d9b1a4e6446de07da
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
  
FROM "**FixtureVariable1**" SYSTEM_A
INNER JOIN "**FixtureVariable2**" MAPPING ON SYSTEM_A.warehouse_code = MAPPING.system_a_warehouse_code
INNER JOIN "**FixtureVariable3**" SYSTEM_B ON SYSTEM_B.sku = SYSTEM_A.code AND SYSTEM_B.location_code = MAPPING.system_b_location_code

WHERE SYSTEM_A.__id > @hss_record_id::UUID 
ORDER BY SYSTEM_A.__id
LIMIT @__limit;

-- fixture postgresql-ed84c67faa36e552ed40
SELECT
  SYSTEM_B.__id AS hss_record_id,

  SYSTEM_B.sku,
  SYSTEM_B.location_code,
  SYSTEM_B.quantity
  
FROM "**FixtureVariable1**" SYSTEM_B
INNER JOIN "**FixtureVariable2**" MAPPING ON SYSTEM_B.location_code = MAPPING.system_b_location_code

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "**FixtureVariable3**" SYSTEM_A
    WHERE SYSTEM_A.code = SYSTEM_B.sku AND SYSTEM_A.warehouse_code = MAPPING.system_a_warehouse_code
  )

  AND SYSTEM_B.__id > @hss_record_id::UUID 

ORDER BY SYSTEM_B.__id
LIMIT @__limit;

-- fixture postgresql-f325b44b2c2c82751df1
SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable2**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable3**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable4**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable5**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable6**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable7**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable8**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable9**
  )::TEXT AS value 

UNION ALL




SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable10**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable11**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable12**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable13**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable14**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable15**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable16**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable17**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable18**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable19**
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable20**
  )::TEXT AS value

