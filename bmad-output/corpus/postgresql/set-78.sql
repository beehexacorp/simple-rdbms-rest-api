-- fixture postgresql-23dff71ec4f559090c62
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_md365bc_locations p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-432aba7277143c367e25
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.description,
  ITEM_VARIANT.code,
  INVENTORY.qty

FROM 
  __hss_md365bc_item_variants ITEM_VARIANT
  LEFT JOIN __hss_md365bc_inventories INVENTORY ON INVENTORY.variant_code = ITEM_VARIANT.code

WHERE
  INVENTORY.qty::NUMERIC < 0

  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-74c759d7f08af9d97756
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_md365bc_item_variants p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-762a4d21e7ad5cd53c7d
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.code,
  ITEM_VARIANT.description

FROM 
  __hss_md365bc_item_variants ITEM_VARIANT

WHERE
  ITEM_VARIANT.code IS NULL
  
  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-7685300267b08def4f0f
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.description,
  ITEM_VARIANT.code,
  INVENTORY.qty

FROM 
  __hss_md365bc_item_variants ITEM_VARIANT
  LEFT JOIN __hss_md365bc_inventories INVENTORY ON INVENTORY.variant_code = ITEM_VARIANT.code

WHERE
  INVENTORY.qty::NUMERIC = 0

  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-89d0ec418acfcc1cdc16
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.description,
  ITEM_VARIANT.code

FROM 
  __hss_md365bc_item_variants ITEM_VARIANT

WHERE
  NOT EXISTS (
    SELECT 1
    FROM __hss_md365bc_inventories INVENTORY
    WHERE INVENTORY.variant_code = ITEM_VARIANT.code
  )

  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-988c08e8bb48486176dc
select to_char(p.modified_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_md365bc_inventories p
order by p.modified_at desc
limit 1;

-- fixture postgresql-cb1acb5adb166293f803
SELECT
  ITEM_VARIANT.__id,
  ITEM_VARIANT.item_variant_id,
  ITEM_VARIANT.item_id,
  ITEM_VARIANT.code,
  ITEM_VARIANT.description

FROM 
  __hss_md365bc_item_variants ITEM_VARIANT

WHERE
  ITEM_VARIANT.code !~ 'fixture'
  
  AND (
    ITEM_VARIANT.__id > UUID(@__id)
    AND (ITEM_VARIANT.__status & 2) = 0
  )

ORDER BY ITEM_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-d326b1140f7a6f73858e
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_md365bc_items p
order by p.last_modified_date_time desc
limit 1;

