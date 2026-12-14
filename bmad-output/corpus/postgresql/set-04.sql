-- fixture postgresql-09ec3b5ecc6eaa517b44
SELECT 
  distributor_id
FROM __hsm_distributors_mappings  WHERE distributor_name = @supplier LIMIT 1;

-- fixture postgresql-123ada07f7ae4e81ba48
SELECT
  t0.__id as __from_id,
  t1.quantity,
  t1.sold_price,
  case when t2.__id is null then t3.__id else t2.__id end as __id,
  case when t2.__id is null then t3.__id else t2.__id end as __destination_id,
  case when t2.__id is null then 'fixture' else 'fixture' end as type,
  case when t2.id is null then t3.id else t2.id end as skulabs_id

FROM __hss_hikepos_sales_order t0
LEFT JOIN __hss_hikepos_sales_order_line t1 ON t0.id = t1.order_id
LEFT JOIN __hss_skulabs_product t2 ON t1.sku = t2.sku AND t2.__status & 2 = 0
LEFT JOIN __hss_skulabs_kit t3 ON t1.sku = t3.sku AND t3.__status & 2 = 0

WHERE t1.sku IS NOT NULL

-- fixture postgresql-327c294570d13806064d
select DISTINCT ki.item_sku,
    k.__id             as __from_id,
    ki.__id,
    k.__destination_id,
    p.__destination_id as item_destination_id,
    ki.quantity
from __hss_saleslayer_kits_info k
  left join __hss_saleslayer_kits_items ki on k.product_reference = ki.product_reference and
    ki.__status & 6 = 0
  left join __hss_saleslayer_products p on p.product_reference = ki.item_sku
where k.__id = @__id and ki.item_sku is not null

-- fixture postgresql-3524681e7a9bdbfb8f68
SELECT
  p.__id as __from_id,
  qb.__id end as __id,
  qb.__id end as __destination_id
            
FROM __hss_saleslayer_products p
LEFT JOIN "__hso_qb_item_data" qb ON p.product_reference = qb.sku

-- fixture postgresql-4d42a44f038f6f6a9687
SELECT 
  qb.__id,
  qb.__id AS __from_id,
  CASE 
    WHEN p.product_reference IS NOT NULL THEN p.product_reference
    WHEN k.product_reference IS NOT NULL THEN k.product_reference
  END AS product_reference,
  CASE 
    WHEN p.__destination_id IS NOT NULL THEN p.__destination_id
    WHEN k.__destination_id IS NOT NULL THEN k.__destination_id
  END AS __destination_id
FROM 
  __hso_qb_item_data qb
LEFT JOIN 
  __hss_saleslayer_products_info p 
  ON qb.sku = p.product_reference 
  AND (
    p.__destination_id IS NULL 
    OR (
      p.__destination_id != '{}' 
      AND p.__destination_id != 'fixture'
    )
  )
LEFT JOIN 
  __hss_saleslayer_kits_info k 
  ON qb.sku = k.product_reference 
  AND (
    k.__destination_id IS NULL 
    OR (
      k.__destination_id != '{}' 
      AND k.__destination_id != 'fixture'
    )
  )
WHERE 
  p.product_reference IS NOT NULL 
  OR k.product_reference IS NOT NULL

-- fixture postgresql-5180dcccee9e875b456c
select last_modification_time as date_modified
from __hss_hikepos_sales_order p
where p.last_modification_time is not null
order by p.last_modification_time desc
limit 1;

-- fixture postgresql-5cb25b78ba31d1699154
select
  p.product_reference,
  array_to_string(
        ARRAY[
          case when p.barcode is null then 'fixture' end,
          p.__pushed_notes
        ],
      concat(CHR(13), CHR(10))
  ) AS issues,
  p.barcode,
  p.product_name,
  p.wholesale,
  p.current_cost,
  p.msrp,
  p.__created_at as created_at,
  p.__updated_at as updated_at
FROM __hss_saleslayer_products_info p
WHERE
    (p.__destination_id  IS NULL OR p.__destination_id = 'fixture') 
    AND (
       (@created_at::text = '' and @updated_at::text = '') 
       or p.product_reference > @product_reference
    )
    AND (p.barcode is null)

UNION
SELECT 
  p.product_reference,
  array_to_string(
      ARRAY['fixture' || p.barcode || 'fixture'],
      concat(CHR(13), CHR(10))
  ) AS issues,
  p.barcode,
  p.product_name,
  p.wholesale,
  p.current_cost,
  p.msrp,
  p.__created_at as created_at,
  p.__updated_at as updated_at
FROM __hss_saleslayer_products_info p WHERE
    p.barcode IN (
        SELECT barcode
        FROM __hss_saleslayer_products_info 
        GROUP BY barcode
        HAVING COUNT(*) > 1
    ) 
    AND (
       (@created_at::text = '' and @updated_at::text = '') 
       or p.product_reference > @product_reference
    )
order by product_reference limit @__limit;

-- fixture postgresql-66ff5cd66facb2f8a8ce
SELECT SUM(CAST(quantity AS numeric) * CAST(sold_price AS numeric)) AS total_discount
FROM __hss_hikepos_sales_order_line
WHERE order_id = @order_id AND  sku IS NULL
GROUP BY order_id;

-- fixture postgresql-6a1d6cdd341d2917e592
select skulabs_store_id
from __hss_schema_outlet_store
where hikepos_outlet_id = @outlet_id
limit 1;

-- fixture postgresql-7108631c5fcf28981178
SELECT  
    s.__id AS __from_id,  
    s.__id as __id,
    s.__destination_id as __destination_id, 
    p.product_reference  
FROM __hss_saleslayer_products p  
LEFT JOIN __hss_skulabs_products_stock s  
    ON s.item_id = p.__destination_id  
WHERE  p.product_reference IS NOT NULL

-- fixture postgresql-7377f0dbd068a467608e
SELECT
  p.__id as __from_id,
  qb.__id end as __id,
  qb.__id end as __destination_id
            
FROM __hss_saleslayer_products p
LEFT JOIN "**FixtureVariable1**" qb ON p.product_reference = qb.sku

-- fixture postgresql-7d3f94ff88410fa4df54
SELECT
  p.__id as __from_id,
  case when sp.__id is null then sk.__id else sp.__id end as __id,
  case when sp.__id is null then sk.__id else sp.__id end as __destination_id,
  case when sp.__id is null then sk.id else sp.id end as id

FROM __hss_saleslayer_products p
LEFT JOIN __hss_skulabs_products sp ON p.product_reference = sp.sku
LEFT JOIN __hss_skulabs_kits sk ON p.product_reference = sk.sku

-- fixture postgresql-7e03d6c76022a4cadc61
select class_ref_id as ref_id 
from __hsm_class_mappings p
where class = @class_name
limit 1;

-- fixture postgresql-86092f650b47b8e13999
select DISTINCT ki.item_sku,
    k.__id             as __from_id,
    ki.__id,
    k.__destination_id,
    p.__destination_id as item_destination_id,
    ki.quantity
from __hss_saleslayer_kits_info k
  left join __hss_saleslayer_kits_items ki on k.product_reference = ki.product_reference and
    ki.__status & 6 = 0
  left join __hss_saleslayer_products p on p.product_reference = ki.item_sku
where k.__id = any(@Ids) and ki.item_sku is not null

-- fixture postgresql-8b7a9e3ae8f7a0adbbae
SELECT 
  tag_id
FROM tags_mappings  WHERE tag_name IN {{ fixture_value }}

-- fixture postgresql-8cf320c943d10a022a60
select skulabs_status_name
from __hss_schema_sales_order_status
where hikepos_status_id = @status_id
limit 1;

-- fixture postgresql-8fd36d52f15cfb8a64ce
WITH latest_products AS (
    SELECT *,
          ROW_NUMBER() OVER (PARTITION BY product_reference ORDER BY __updated_at DESC) AS row_num
    FROM __hss_saleslayer_products
) SELECT
    p.product_reference AS product_ref,
    s.item_id AS skulab_item_id,
    p.units__on_hand AS sales_layer_units_on_hand,
    s.free AS skulabs_units_on_hand,
    p.__created_at AS created_at,
    p.__updated_at AS updated_at
FROM latest_products p LEFT JOIN __hss_skulabs_products_stock s  
    ON s.item_id = p.__destination_id
WHERE
    p.units__on_hand != s.free
    AND p.row_num = 1;

-- fixture postgresql-9c51570fe437a3cbbe86
select DISTINCT ki.item_sku,
    k.__id             as __from_id,
    ki.__id,
    k.__destination_id,
    p.id as item_destination_id,
    ki.quantity
from __hss_saleslayer_kit_variants k
  left join __hss_saleslayer_kit_variants_items ki on k.variant_reference = ki.variant_reference and
    (ki.__status & 2) = 0
  left join __hss_skulabs_products p on p.sku = ki.item_sku AND p.__status & 2 = 0
where k.__id = @__id

-- fixture postgresql-9d469a92ca1e89e42ad0
SELECT COUNT(*) AS count
FROM
  (
  SELECT *
  FROM __hss_saleslayer_product_variants
  WHERE product_reference = @product_reference) as v
LEFT JOIN __hss_saleslayer_products_info p
ON p.product_reference = v.product_reference

-- fixture postgresql-a74038cb3e6769263df9
select category_ref_id as ref_id 
from __hsm_categories_mappings p
where category = @category_name
limit 1;

-- fixture postgresql-a94acffbfbce2c2728c4
select __created_at, __updated_at
from stock_not_synced
order by __created_at desc, __updated_at desc
limit 1

-- fixture postgresql-adbba97ece2a21553db4
select DISTINCT ki.item_sku,
    k.__id             as __from_id,
    ki.__id,
    k.__destination_id,
    p.id as item_destination_id,
    ki.quantity
from __hss_saleslayer_kit_variants k
  left join __hss_saleslayer_kit_variants_items ki on k.variant_reference = ki.variant_reference and
    (ki.__status & 2) = 0
  left join __hss_skulabs_products p on p.sku = ki.item_sku AND p.__status & 2 = 0
where k.__id = any(@Ids)

-- fixture postgresql-b5035446aa0bba81f84d
SELECT COUNT(*) AS count
FROM
  (
  SELECT *
  FROM __hss_saleslayer_kit_variants
  WHERE product_reference = @product_reference) as v
LEFT JOIN __hss_saleslayer_products_info p
ON p.product_reference = v.product_reference

-- fixture postgresql-bae1f1186be87d09550f
UPDATE __hsm_last_call_time_mappings 
SET last_call_time = @last_call
WHERE id = '1'

-- fixture postgresql-d001e282c5612964f957
select
  p.product_reference as sku,
  COALESCE(
    NULLIF(
        array_to_string(
            ARRAY[
                case when p.brand_name is null then 'fixture' end,
                case when p.classification is null then 'fixture' end,
                case when p.__pushed_notes is not null then 'fixture' || p.__pushed_notes end
            ],
            concat(CHR(13), CHR(10))
        ), 
        ''
    ), 
    'fixture'
) AS reason FROM __hss_saleslayer_products_info p WHERE
    p.__destination_id  IS NULL 

UNION
select
  p.product_reference as sku,
  COALESCE(
      NULLIF(
          array_to_string(
              ARRAY[
                  case when p.brand_name is null then 'fixture' end,
                  case when p.classification is null then 'fixture' end,
                  case when p.__pushed_notes is not null then 'fixture' || p.__pushed_notes end
              ],
              concat(CHR(13), CHR(10))
          ), 
          'fixture'
      ), 
      ''
  ) AS reason
FROM __hss_saleslayer_kits_info p WHERE
    p.__destination_id  IS NULL

-- fixture postgresql-dd7f6ef5fd4d009420be
select __created_at, __updated_at
from product_not_synced
order by __created_at desc, __updated_at desc
limit 1

-- fixture postgresql-f2f766f5b725fe3f75ce
select to_char(metadata_last_updated_time::timestamptz - INTERVAL 'fixture', 'fixture') as metadata_last_updated_time from __hso_qb_item_data _ where _.metadata_last_updated_time is not null and _.metadata_last_updated_time != '' order by _.metadata_last_updated_time desc limit 1;

