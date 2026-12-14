-- fixture postgresql-0069f1b83a9d26c4a356
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name
  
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

-- fixture postgresql-05e7e73e582197622fb2
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email

FROM "**FixtureVariable1**" CUSTOMER

WHERE
  NOT EXISTS (
    SELECT 1
    FROM **FixtureVariable2** CUSTOMER_SHIPPING_ADDRESS
    WHERE CUSTOMER_SHIPPING_ADDRESS.customer_id = CUSTOMER.customer_id
  )
        
  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-0c3e7712d97d9ff61839
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "**FixtureVariable1**" PRODUCT
  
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

-- fixture postgresql-26bbab2d79889078beff
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER_SHIPPING_ADDRESS.country_name,
  CUSTOMER_SHIPPING_ADDRESS.state_or_province_name,
  CUSTOMER_SHIPPING_ADDRESS.street,
  CUSTOMER_SHIPPING_ADDRESS.city,
  CUSTOMER_SHIPPING_ADDRESS.postal_code
  
FROM "**FixtureVariable1**" CUSTOMER
LEFT JOIN **FixtureVariable2** CUSTOMER_SHIPPING_ADDRESS ON CUSTOMER_SHIPPING_ADDRESS.customer_id = CUSTOMER.customer_id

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

-- fixture postgresql-30232dde034b25e192f7
WITH CTE AS (
  SELECT DISTINCT PRODUCT.sku

  FROM **FixtureVariable1** PRODUCT

  WHERE
    PRODUCT.sku IS NOT NULL
    AND (PRODUCT.__status & 2) = 0
    AND EXISTS (
      SELECT 1 
      FROM **FixtureVariable1** PRODUCT_2 
      WHERE PRODUCT_2.sku = PRODUCT.sku AND PRODUCT_2.__id != PRODUCT.__id
    ) 
)

SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM **FixtureVariable1** PRODUCT
  
WHERE 
  EXISTS (SELECT 1 FROM CTE WHERE CTE.sku = PRODUCT.sku)
  AND PRODUCT.__id > UUID(@__id)

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-3d54dd3df14b80127c02
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name
  
FROM
  "**FixtureVariable1**" PRODUCT

WHERE
  PRODUCT.sku IS NULL

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-58c7d98dc53d82543d0e
UPDATE **FixtureVariable1**
SET
  __status = 3,
  updated = TO_CHAR(NOW(), '**FixtureVariable2**')
WHERE customer_id = @customer_id;
UPDATE **FixtureVariable3**
SET
  __status = 3,
  timestamp = TO_CHAR(NOW(), '**FixtureVariable2**')
WHERE customer_id = @customer_id;

-- fixture postgresql-5b210c865e21a09ccb0c
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name
  
FROM
  "**FixtureVariable1**" PRODUCT

WHERE
  PRODUCT.sku !~ 'fixture'

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-6b02f716049a2c921fcd
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.email !~ 'fixture'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-772c265b9042baec7b68
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "**FixtureVariable1**" PRODUCT
  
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

-- fixture postgresql-843f9fc061b439aa805a
SELECT
  TO_CHAR(_.updated::TIMESTAMPTZ - INTERVAL '**FixtureVariable1**', '**FixtureVariable1**')
FROM
  **FixtureVariable2** _
WHERE
  _.updated IS NOT NULL AND _.updated != ''
ORDER by
  _.updated DESC
LIMIT
  1;

-- fixture postgresql-882d04074e45521da283
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "**FixtureVariable1**" PRODUCT

WHERE
  PRODUCT.price IS NULL 

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-8dc8e5d0a117d30a2b48
SELECT
  CUSTOMER.__id,

  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email,
  CUSTOMER_CONTACT.contact AS primary_phone
  
FROM "**FixtureVariable1**" CUSTOMER
LEFT JOIN **FixtureVariable2** CUSTOMER_CONTACT ON CUSTOMER_CONTACT.customer_id = CUSTOMER.customer_id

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

-- fixture postgresql-90087a7ff2d21e92a997
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "**FixtureVariable1**" PRODUCT
  
WHERE
  PRODUCT.unlimited::BOOLEAN IS TRUE
    
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-b00ecdbaf75311ea9500
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.name,
  CUSTOMER.email

FROM "**FixtureVariable1**" CUSTOMER

WHERE
  NOT EXISTS (
    SELECT 1
    FROM **FixtureVariable2** CUSTOMER_CONTACT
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

-- fixture postgresql-b98e6aae84fea0aa889b
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name,
  PRODUCT.price

FROM
  "**FixtureVariable1**" PRODUCT

WHERE
  PRODUCT.price::NUMERIC < 0

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-b9b2d4003d5a4f773137
UPDATE **FixtureVariable1**
SET
  __status = 3,
  __updated_at = FLOOR(EXTRACT(EPOCH FROM NOW()) * 1000)
WHERE product_id = @product_id;

-- fixture postgresql-cacb375af5c2bf947ba5
SELECT
  _.update_timestamp::BIGINT - **FixtureVariable1**
FROM
  **FixtureVariable2** _
WHERE
  _.update_timestamp IS NOT NULL AND _.update_timestamp != ''
ORDER by
  _.update_timestamp DESC
LIMIT
  1;

-- fixture postgresql-eb225fcece66e7a717de
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "**FixtureVariable1**" PRODUCT

WHERE
  PRODUCT.price::NUMERIC = 0

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit
;

-- fixture postgresql-eb788c0a02a27d57dd6f
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM
  "**FixtureVariable1**" PRODUCT
  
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

