-- fixture postgresql-0bf51ccc1e810a92874c
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.title
FROM
  __hss_spf_product_variant PRODUCT_VARIANT
WHERE
  (
    PRODUCT_VARIANT.sku IS NULL
    OR length(PRODUCT_VARIANT.sku) > 32
    OR PRODUCT_VARIANT.sku !~ 'fixture'
  )
  AND PRODUCT_VARIANT.__id > UUID(@__id)
ORDER BY PRODUCT_VARIANT.__id
LIMIT @__limit

-- fixture postgresql-24eeeb0e1d7faeb4bc3c
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.title,
  PRODUCT_VARIANT.inventory_quantity
FROM
  __hss_spf_product_variant PRODUCT_VARIANT
WHERE
  (
    PRODUCT_VARIANT.inventory_quantity IS NULL 
    OR PRODUCT_VARIANT.inventory_quantity::NUMERIC <= 0
  )
  AND PRODUCT_VARIANT.__id > UUID(@__id)
ORDER BY PRODUCT_VARIANT.__id
LIMIT @__limit

-- fixture postgresql-3d1fbcdda6f84365c348
select to_char(metadata_last_updated_time::timestamptz - INTERVAL 'fixture', 'fixture') as metadata_last_updated_time from __hss_qbo_item_image _ where _.metadata_last_updated_time is not null and _.metadata_last_updated_time != '' order by _.metadata_last_updated_time desc limit 1;

-- fixture postgresql-608b08a648e5edbdfb4a
SELECT
  ITEM.__id,
  ITEM.item_id as item_id,
  ITEM.sku as sku,
  ITEM.name as name,
  ITEM.type as type
FROM
  __hss_qbo_item ITEM
WHERE
  (
    ITEM.sku IS NULL
    OR length(ITEM.sku) > 32
    OR ITEM.sku !~ 'fixture')
  AND ITEM.__id > UUID(@__id)
ORDER BY ITEM.__id
LIMIT @__limit

-- fixture postgresql-bd120ca0ebc49333195e
select to_char(to_timestamp(p.updated_at,'fixture') + interval '1' day, 'fixture') as updated_at
from "__hss_spf_product" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-c16090977c4d57b169de
select to_char(metadata_last_updated_time::timestamptz - INTERVAL 'fixture', 'fixture') as metadata_last_updated_time from __hss_qbo_purchaseorder _ where _.metadata_last_updated_time is not null and _.metadata_last_updated_time != '' order by _.metadata_last_updated_time desc limit 1;

-- fixture postgresql-c334ddcc86b76e39a2ba
select to_char(metadata_last_updated_time::timestamptz - INTERVAL 'fixture', 'fixture') as metadata_last_updated_time from __hss_qbo_account _ where _.metadata_last_updated_time is not null and _.metadata_last_updated_time != '' order by _.metadata_last_updated_time desc limit 1;

-- fixture postgresql-e004375297662379332d
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_variant_id,
  PRODUCT_VARIANT.sku,
  PRODUCT_VARIANT.title,
  PRODUCT_VARIANT.price
FROM
  __hss_spf_product_variant PRODUCT_VARIANT
WHERE
  (
    PRODUCT_VARIANT.price IS NULL 
    OR PRODUCT_VARIANT.price::NUMERIC <= 0
  )
  AND PRODUCT_VARIANT.__id > UUID(@__id)
ORDER BY PRODUCT_VARIANT.__id
LIMIT @__limit

-- fixture postgresql-e985dac4df2a7fbb3621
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
  (
    ITEM.unit_price IS NULL 
    OR ITEM.unit_price::NUMERIC <= 0)
  AND ITEM.__id > UUID(@__id)
  AND ITEM.active::BOOLEAN IS TRUE
ORDER BY ITEM.__id
LIMIT @__limit

-- fixture postgresql-fa29a0f0917675751c55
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
  (
    ITEM.qty_on_hand IS NULL 
    OR ITEM.qty_on_hand::NUMERIC <= 0)
  AND ITEM.__id > UUID(@__id)
  AND ITEM.active::BOOLEAN IS TRUE
ORDER BY ITEM.__id
LIMIT @__limit

