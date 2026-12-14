-- fixture postgresql-085929b64cdf1af4742c
SELECT 
  ITEM.item_id, 
  ITEM_VARIANT.item_variant_id,
  @item_number AS item_number,
  @variant_code AS variant_code,
  @location_code AS location_code,
  @qty AS qty,
  @remaining_qty AS remaining_qty,
  @reserved_qty AS reserved_qty,
  @invoiced_qty AS invoiced_qty
FROM **FixtureVariable1** ITEM
LEFT JOIN **FixtureVariable2** ITEM_VARIANT ON ITEM.number = ITEM_VARIANT.item_number AND ITEM_VARIANT.code = @variant_code
WHERE ITEM.number = @item_number

-- fixture postgresql-0f43e7dbc05bac8aa7bc
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.description,
  ITEM_VARIANT.code

FROM 
  **FixtureVariable1** ITEM_VARIANT

WHERE
  NOT EXISTS (
    SELECT 1
    FROM **FixtureVariable2** INVENTORY
    WHERE INVENTORY.variant_code = ITEM_VARIANT.code
  )

  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-0f581282cb1c4fe9ec8f
SELECT 
  item_number, 
  variant_code,
  location_code,
  SUM(qty::NUMERIC) AS qty,
  SUM(remaining_qty::NUMERIC) AS remaining_qty,
  SUM(reserved_qty::NUMERIC) AS reserved_qty,
  SUM(invoiced_qty::NUMERIC) AS invoiced_qty
FROM **FixtureVariable1**
WHERE 
  item_number = @item_number 
  AND (variant_code = @variant_code OR (variant_code IS NULL AND @variant_code = ''))
  AND location_code = @location_code
GROUP BY item_number, variant_code, location_code

-- fixture postgresql-1b0a42ec08b62a99f420
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.description,
  ITEM_VARIANT.code,
  INVENTORY.qty

FROM 
  **FixtureVariable1** ITEM_VARIANT
  LEFT JOIN **FixtureVariable2** INVENTORY ON INVENTORY.variant_code = ITEM_VARIANT.code

WHERE
  INVENTORY.qty::NUMERIC < 0

  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-25370786919da5841ef3
UPDATE **FixtureVariable1**
SET 
  __destination_id = 'fixture',
  __status = 0
WHERE 
  item_number = @item_number 
  AND (variant_code = @variant_code OR (variant_code IS NULL AND @variant_code = ''))
  AND location_code = @location_code;
SELECT 1;

-- fixture postgresql-696a5d0ada8d29b9f1fd
SELECT value
FROM **FixtureVariable1**
WHERE key = 'fixture'

-- fixture postgresql-81de7b6c8301fd544b98
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.code,
  ITEM_VARIANT.description

FROM 
  **FixtureVariable1** ITEM_VARIANT

WHERE
  ITEM_VARIANT.code IS NULL
  
  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-9b1c38b49b004b8b734e
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.description,
  ITEM_VARIANT.code,
  INVENTORY.qty

FROM 
  **FixtureVariable1** ITEM_VARIANT
  LEFT JOIN **FixtureVariable2** INVENTORY ON INVENTORY.variant_code = ITEM_VARIANT.code

WHERE
  INVENTORY.qty::NUMERIC = 0

  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-cf8ce5dd689eb781b564
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.code,
  ITEM_VARIANT.description

FROM 
  **FixtureVariable1** ITEM_VARIANT

WHERE
  ITEM_VARIANT.code !~ 'fixture'
  
  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-da8c6db938d7900dc97e
select to_char(p.modified_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.modified_at desc
limit 1;

