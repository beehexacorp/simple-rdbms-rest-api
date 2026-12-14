-- fixture postgresql-034838f7f61f04499d0f
SELECT TRIM(BOTH 'fixture' FROM TO_JSON(NOW())::VARCHAR)

-- fixture postgresql-1a3fc89b9b9ac33c1d1d
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.display_name,
  PRODUCT_VARIANT.price

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.price::NUMERIC < 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-269c60ce8abe79c3caeb
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.display_name

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  NOT EXISTS (
    SELECT 1
    FROM **FixtureVariable2** INVENTORY
    WHERE INVENTORY.inventory_item_id = PRODUCT_VARIANT.inventory_item_id
  )

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-2918c34d5d2d72e7a7e7
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.display_name

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.sku !~ 'fixture'
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-5613062bac788db999a1
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.display_name,
  INVENTORY.available

FROM 
  **FixtureVariable1** PRODUCT_VARIANT
  LEFT JOIN **FixtureVariable2** INVENTORY ON INVENTORY.inventory_item_id = PRODUCT_VARIANT.inventory_item_id

WHERE
  INVENTORY.available::NUMERIC < 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-794ceee08cf3473498b1
WITH CTE_LOCATION_LAST_UPDATE AS (
  SELECT 
    location_id, 
    MAX(updated_at) AS updated_at 
  FROM **FixtureVariable1** 
  GROUP BY location_id
)

SELECT 
  SUBSTRING(SHOPIFY_LOCATION.location_id FROM 'fixture') AS location_id, 
  LEAST(COALESCE(CTE_LOCATION_LAST_UPDATE.updated_at, '2000-01-01'), @last_pull_time) AS updated_at  

FROM **FixtureVariable2** SHOPIFY_LOCATION
LEFT JOIN CTE_LOCATION_LAST_UPDATE ON CTE_LOCATION_LAST_UPDATE.location_id = SHOPIFY_LOCATION.location_id 
WHERE (SHOPIFY_LOCATION.__status & 2) != 2
ORDER BY CTE_LOCATION_LAST_UPDATE.updated_at

-- fixture postgresql-9d0468714a7dbf9e8ad8
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.display_name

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

-- fixture postgresql-a58199d83cdaf52b2d07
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
  (SELECT COUNT(*) FROM **FixtureVariable7**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable8**
    WHERE (__status & 2) = 0
  )::TEXT AS value 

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
  (SELECT COUNT(*) FROM **FixtureVariable11**)::TEXT AS value

-- fixture postgresql-c66ff2b8a9f05c71f8fa
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.display_name

FROM 
  **FixtureVariable1** PRODUCT_VARIANT
  LEFT JOIN **FixtureVariable2** INVENTORY ON INVENTORY.inventory_item_id = PRODUCT_VARIANT.inventory_item_id

WHERE
  INVENTORY.available::NUMERIC = 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-f7836ed1694882c5482a
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.display_name,
  PRODUCT_VARIANT.sku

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

