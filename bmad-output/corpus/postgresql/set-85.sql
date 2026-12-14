-- fixture postgresql-65d54e45553a5fe30b7b
SELECT
  ITEM.__id,
  ITEM.item_id as item_id,
  ITEM.sku as sku,
  ITEM.name as name,
  ITEM.qty_on_hand as qty_on_hand,
  ITEM.type as type
FROM
  __hss_qbo_item ITEM
WHERE
  ITEM.type NOT IN (SELECT item_type FROM __hss_qbo_exclude_item_type_schema)
  AND ITEM.active::BOOLEAN IS TRUE
  AND (
    ITEM.qty_on_hand IS NULL 
    OR ITEM.qty_on_hand::NUMERIC <= 0
  )
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )
ORDER BY ITEM.__id
LIMIT @__limit

-- fixture postgresql-bc19312dde00f0ac8f38
select to_char(metadata_last_updated_time::timestamptz - INTERVAL 'fixture', 'fixture') as metadata_last_updated_time from __hss_qbo_purchase_order _ where _.metadata_last_updated_time is not null and _.metadata_last_updated_time != '' order by _.metadata_last_updated_time desc limit 1;

-- fixture postgresql-d53ae9e5a6266ee819d4
SELECT
  ITEM.__id,
  ITEM.item_id as item_id,
  ITEM.sku as sku,
  ITEM.name as name,
  ITEM.unit_price as unit_price,
  ITEM.type as type
FROM
  __hss_qbo_item ITEM
WHERE
  ITEM.type NOT IN (SELECT item_type FROM __hss_qbo_exclude_item_type_schema)
  AND ITEM.active::BOOLEAN IS TRUE
  AND (
    ITEM.unit_price IS NULL 
    OR ITEM.unit_price::NUMERIC <= 0
  )

  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )
ORDER BY ITEM.__id
LIMIT @__limit

-- fixture postgresql-e1a4b9eb2ae50c97cb39
SELECT
  ITEM.__id,
  ITEM.item_id as item_id,
  ITEM.sku as sku,
  ITEM.name as name,
  ITEM.type as type
FROM
  __hss_qbo_item ITEM
WHERE
  ITEM.type NOT IN (SELECT item_type FROM __hss_qbo_exclude_item_type_schema)
  AND (
    ITEM.sku IS NULL
    OR length(ITEM.sku) > 32
    OR ITEM.sku !~ 'fixture'
  )
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )
ORDER BY ITEM.__id
LIMIT @__limit

