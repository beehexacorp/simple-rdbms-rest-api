-- fixture postgresql-332bae275c89bb849baf
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name,
  PRODUCT.quantity
FROM
  "__hss_cust06_product" PRODUCT
WHERE
  PRODUCT.unlimited::BOOLEAN IS FALSE
  AND (
    PRODUCT.quantity IS NULL 
    OR PRODUCT.quantity::NUMERIC <= 0
  )
    
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )
ORDER BY PRODUCT.__id
LIMIT @__limit
;

-- fixture postgresql-aa018cba5277c96965a8
SELECT
  _.update_timestamp::BIGINT - 1800
FROM
  __hss_cust06_product _
WHERE
  _.update_timestamp IS NOT NULL AND _.update_timestamp != ''
ORDER by
  _.update_timestamp DESC
LIMIT
  1;

-- fixture postgresql-324eab4d1206c628983f
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name,
  PRODUCT.price
FROM
  "__hss_cust06_product" PRODUCT
WHERE
  (
    PRODUCT.price IS NULL 
    OR PRODUCT.price::NUMERIC <= 0
  )
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )
ORDER BY PRODUCT.__id
LIMIT @__limit
;

-- fixture postgresql-b1f2146b5cbafaed6e27
SELECT
  PRODUCT.__id,

  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name
  
FROM
  "__hss_cust06_product" PRODUCT
WHERE
  (
    PRODUCT.sku IS NULL
    OR LENGTH(PRODUCT.sku) > 32
    OR PRODUCT.sku !~ 'fixture'
  )
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )
ORDER BY PRODUCT.__id
LIMIT @__limit
;

-- fixture postgresql-d55bb0dd36e2fcfc6dd2
UPDATE __hss_cust06_product
SET
  __status = 3,
  __updated_at = FLOOR(EXTRACT(EPOCH FROM NOW()) * 1000)
WHERE product_id = @product_id;

-- fixture postgresql-dc76cdb6ffa8a24c471c
WITH CTE AS (
  SELECT DISTINCT PRODUCT.sku

  FROM __hss_cust06_product PRODUCT

  WHERE
    PRODUCT.sku IS NOT NULL
    AND (PRODUCT.__status & 2) = 0
    AND EXISTS (
      SELECT 1 
      FROM __hss_cust06_product PRODUCT_2 
      WHERE PRODUCT_2.sku = PRODUCT.sku AND PRODUCT_2.__id != PRODUCT.__id
    ) 
)

SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.sku,
  PRODUCT.name

FROM __hss_cust06_product PRODUCT
  
WHERE 
  EXISTS (SELECT 1 FROM CTE WHERE CTE.sku = PRODUCT.sku)
  AND PRODUCT.__id > UUID(@__id)

ORDER BY PRODUCT.__id

LIMIT @__limit

