-- fixture postgresql-021c9727485d9d631f26
SELECT 
  v.price as shipping_fee
FROM **FixtureVariable1** v
WHERE v.order_id = @id

-- fixture postgresql-08f65f69306950efb5cc
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" f on s.__source_id = f.__source_id and f.delivery_method = 'fixture' and f.status != 'fixture'
left join "**FixtureVariable3**" t on t.__source_id = s.__source_id

-- fixture postgresql-095c83db0c1dc0ee41ee
SELECT r.order_id AS id
FROM **FixtureVariable1** r
WHERE r.order_id = @order_id

-- fixture postgresql-0f1122bc487ab6949e34
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.id

-- fixture postgresql-0f9b7e046ec65842a2ab
select 
  s.__id as __from_id,
  t.__id,
  t.anchanto_warehouse_code   as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sapo_location_id = s.location_id
where t.__status & (2|4) = 0

-- fixture postgresql-1846c3ef5a259edf59d1
SELECT
  COALESCE(TRIM(pm.sapo_product_id), '') AS tf_product_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** pm
  ON v.catalog_product_id::text = pm.anchanto_product_id::text
 AND (pm.__status & (2|4)) = 0
WHERE v.__id = @__id
LIMIT 1

-- fixture postgresql-1f4884dedb3d14e158ac
SELECT CASE
  WHEN NOT EXISTS (
    SELECT 1 FROM "**FixtureVariable1**"
    WHERE (__status & 2) = 0
  ) THEN 'fixture'
  WHEN COALESCE(s.n, 0) <= 0 THEN 'fixture'
  WHEN COALESCE(substring(@latest_pull_count FROM 'fixture'), '1')::int
         >= s.n THEN 'fixture'
  ELSE 'fixture'
END
FROM (
  SELECT max(substring(btrim(v.value) FROM 'fixture'))::int AS n
  FROM **FixtureVariable2** v
  WHERE v.key = 'fixture'
    AND v.__status & (2|4) = 0
) s

-- fixture postgresql-2005e26fe7efb7f93171
SELECT
  v.__destination_id AS tf_order_id
FROM **FixtureVariable1** v
WHERE v.id = @id

-- fixture postgresql-253e0f59e0705eec2415
SELECT 
  v.__destination_id AS tf_order_id
FROM **FixtureVariable1** v
where v.id = @id

-- fixture postgresql-2a81fa029a9af52332bd
SELECT 
  v.value AS store_code
FROM **FixtureVariable1** v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-2f18b2c52a9a610bf679
SELECT 
  v.first_name                as tf_customer_first_name,
  v.last_name                 as tf_customer_last_name,
  v.email                     as tf_customer_email,
  v.phone                     as tf_customer_phone,
  v.default_address_address1  as tf_customer_default_address1,
  v.default_address_city      as tf_customer_default_city,
  v.default_address_province  as tf_customer_default_province,
  v.default_address_district  as tf_customer_default_district,
  v.default_address_ward      as tf_customer_default_ward,
  v.default_address_country   as tf_customer_default_country
FROM **FixtureVariable1** v
where v.order_id = @order_id

-- fixture postgresql-30a098b957b8cf35d531
WITH src AS (
  SELECT COALESCE(NULLIF(TRIM(option_names), ''), '{}') AS raw
  FROM **FixtureVariable1**
  WHERE __id = @__id
), docs AS (
  SELECT CASE WHEN raw LIKE 'fixture' OR raw LIKE 'fixture' THEN REPLACE(TRIM(BOTH 'fixture' FROM raw), E'fixture', 'fixture')::jsonb ELSE raw::jsonb END AS doc
  FROM src
  WHERE raw LIKE '{}' OR raw LIKE '{}' OR raw LIKE 'fixture' OR raw LIKE 'fixture'
), rows AS (
  SELECT jsonb_array_elements_text(CASE WHEN jsonb_typeof(doc) = 'fixture' THEN doc ELSE jsonb_build_array(doc) END) AS option_name
  FROM docs
)
SELECT COALESCE(NULLIF(TRIM(option_name), ''), 'fixture') AS name
FROM rows
WHERE COALESCE(NULLIF(TRIM(option_name), ''), '') <> ''
UNION ALL
SELECT 'fixture' AS name
WHERE NOT EXISTS (SELECT 1 FROM rows)

-- fixture postgresql-30f623bd69253e1653eb
SELECT
  a.id,
  a.name,
  b.mapped_id
FROM table_a a
LEFT JOIN mapping_table b
  ON a.id = b.source_id
WHERE b.is_enabled = 'fixture'

-- fixture postgresql-3b63af4623763b690bab
SELECT 
  v.billing_address_first_name   AS tf_billing_address_first_name,
  v.billing_address_last_name    AS tf_billing_address_last_name,
  v.billing_address_address1     AS tf_billing_address_address1,
  v.billing_address_address2     AS tf_billing_address_address2,
  v.billing_address_country      AS tf_billing_address_country,
  v.billing_address_city         AS tf_billing_address_city,
  v.billing_address_district     AS tf_billing_address_district,
  v.billing_address_ward         AS tf_billing_address_ward,
  v.billing_address_zip_code     AS tf_billing_address_zip_code,
  v.billing_address_phone_number AS tf_billing_address_phone_number,
  v.billing_address_email        AS tf_billing_address_email
FROM **FixtureVariable1** v
WHERE v.order_id = @id

-- fixture postgresql-3ba918c834b5af818444
SELECT 
  v.__destination_id AS tf_order_id
FROM **FixtureVariable1** v
where v.id = @order_id

-- fixture postgresql-3cbaa9303cfc4629214b
SELECT 
  v.billing_address_first_name   AS tf_billing_address_first_name,
  v.billing_address_last_name    AS tf_billing_address_last_name,
  v.billing_address_address1     AS tf_billing_address_address1,
  v.billing_address_address2     AS tf_billing_address_address2,
  v.billing_address_country      AS tf_billing_address_country,
  v.billing_address_city         AS tf_billing_address_city,
  v.billing_address_district     AS tf_billing_address_district,
  v.billing_address_ward         AS tf_billing_address_ward,
  v.billing_address_zip_code     AS tf_billing_address_zip_code,
  v.billing_address_phone_number AS tf_billing_address_phone_number,
  v.billing_address_email        AS tf_billing_address_email
FROM **FixtureVariable1** v
WHERE v.order_id = @order_id

-- fixture postgresql-40a158863a75fcefc96b
select 
  s.__id as __from_id,
  t.__id,
  case
      when d.title is not null
        and d.total_value = nullif(s.total_line_items_price, '')::numeric
      then d.title
      else t.gateway
  end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
    on t.__source_id = s.__source_id
left join ( 
    select 
        __source_id,
        max(title) as title,
        coalesce(sum(nullif(value, '')::numeric), 0) as total_value
    from "**FixtureVariable3**"
    where discount_class = 'fixture'
    group by __source_id
) d on d.__source_id = s.__source_id

-- fixture postgresql-437582e9fac95815de7e
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on  t.id = s.catalog_product_id

-- fixture postgresql-44dff4eb4661d4f4199b
select 
  s.__id as __from_id,
  t.__id,
  t.sapo_location_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.anchanto_warehouse_id = s.anchanto_warehouse_id
where (s.__status & (2|4)) = 0

-- fixture postgresql-4749cdb708b5bd55b221
SELECT
  l.order_item_id      as line_item_id,
  i.sku                as item_code,
  i.quantity           as quantity,
  COALESCE(r.return_reason_title, i.return_reason) as reason
FROM "**FixtureVariable1**" i
LEFT JOIN "**FixtureVariable2**" l ON l.line_item_id = i.line_item_id
LEFT JOIN "**FixtureVariable3**" r ON i.return_reason = r.return_reason and r.__status & (2|4) = 0
WHERE i.order_return_id = @id

-- fixture postgresql-483fa684a385110ca545
SELECT
  v.anchanto_payment_method as tf_payment_method
FROM **FixtureVariable1** v
where v.sapo_v3_payment_method = @gateway

-- fixture postgresql-4d5b41926b5372c2bafa
SELECT 
  v.shipping_address_first_name   AS tf_shipping_address_first_name,
  v.shipping_address_last_name    AS tf_shipping_address_last_name,
  v.shipping_address_address1     AS tf_shipping_address_address1,
  v.shipping_address_address2     AS tf_shipping_address_address2,
  v.shipping_address_country      AS tf_shipping_address_country,
  v.shipping_address_city         AS tf_shipping_address_city,
  v.shipping_address_district     AS tf_shipping_address_district,
  v.shipping_address_ward         AS tf_shipping_address_ward,
  v.shipping_address_zip_code     AS tf_shipping_address_zip_code,
  v.shipping_address_phone_number AS tf_shipping_address_phone_number,
  v.shipping_address_email        AS tf_shipping_address_email
FROM **FixtureVariable1** v
WHERE v.order_id = @id

-- fixture postgresql-56d1be0a7ea9d18ab007
SELECT
  wm.sapo_location_id AS tf_sapo_location_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** wm
  ON v.anchanto_warehouse_id::text = wm.anchanto_warehouse_id::text
 AND (wm.__status & (2|4)) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-5c3f54e72cb77c716613
SELECT
  fi.line_item_id        AS line_item_id,
  fi.sku                 AS item_sku,
  fi.price               AS item_price,
  fi.quantity            AS item_quantity,
  fi.original_total      AS item_original_total,
  fi.discounted_total    AS item_discounted_total,
  COUNT(*) OVER ()       AS total_line_items
FROM "**FixtureVariable1**" fi
JOIN (
  SELECT f.id
  FROM "**FixtureVariable2**" f
  WHERE f.order_id = @id
  ORDER BY NULLIF(f.created_on, '')::timestamp, f.id
  LIMIT 1
) ff ON ff.id = fi.fulfillment_id
WHERE fi.sales_order_id = @id

-- fixture postgresql-6a77d8a1ef52b92f3be3
SELECT
  string_agg(DISTINCT v.title, ', ') AS tf_order_level_discount_title,
  coalesce(sum(nullif(v.value, '')::numeric), 0) AS tf_order_level_discount_value
FROM "**FixtureVariable1**" v
WHERE v.__source_id = @__source_id
  AND v.discount_class = 'fixture'

-- fixture postgresql-6d68bb34e50c2a4d4cf0
SELECT 
  l.line_item_id      as line_item_id,
  l.sku               as item_sku,
  l.price             as item_price,
  l.quantity          as item_quantity,
  l.original_total    as item_original_total,
  l.discounted_total  as item_discounted_total
FROM **FixtureVariable1** l
where l.exchange_id = @id and l.line_item_id is not null

-- fixture postgresql-6e7aa61512a915bb1d68
WITH src AS (
  SELECT COALESCE(NULLIF(TRIM(normalized_variants), ''), '{}') AS raw, sku_list, price, selling_price, upc
  FROM **FixtureVariable1**
  WHERE __id = @__id
), docs AS (
  SELECT CASE WHEN raw LIKE 'fixture' OR raw LIKE 'fixture' THEN REPLACE(TRIM(BOTH 'fixture' FROM raw), E'fixture', 'fixture')::jsonb ELSE raw::jsonb END AS doc, sku_list, price, selling_price, upc
  FROM src
  WHERE raw LIKE '{}' OR raw LIKE '{}' OR raw LIKE 'fixture' OR raw LIKE 'fixture'
), rows AS (
  SELECT jsonb_array_elements(CASE WHEN jsonb_typeof(doc) = 'fixture' THEN doc ELSE jsonb_build_array(doc) END) AS v, sku_list, price, selling_price, upc
  FROM docs
)
SELECT COALESCE(v->>'fixture', '') AS sku, COALESCE(NULLIF(v->>'fixture', ''), 'fixture') AS title, COALESCE(NULLIF(v->>'fixture', ''), 'fixture') AS option1, NULLIF(v->>'fixture', '') AS option2, NULLIF(v->>'fixture', '') AS option3, NULLIF(v->>'fixture', '') AS effective_price, NULLIF(v->>'fixture', '') AS compare_at_price, NULLIF(v->>'fixture', '') AS barcode, NULLIF(v->>'fixture', '') AS weight, NULLIF(v->>'fixture', '') AS height, NULLIF(v->>'fixture', '') AS length, NULLIF(v->>'fixture', '') AS width
FROM rows
UNION ALL
SELECT split_part(sku_list, '|', 1) AS sku, 'fixture' AS title, 'fixture' AS option1, NULL AS option2, NULL AS option3, COALESCE(NULLIF(selling_price, ''), NULLIF(price, '')) AS effective_price, CASE WHEN COALESCE(NULLIF(selling_price, ''), '') <> '' THEN NULLIF(price, '') ELSE NULL END AS compare_at_price, NULLIF(upc, '') AS barcode, NULL AS weight, NULL AS height, NULL AS length, NULL AS width
FROM src
WHERE NOT EXISTS (SELECT 1 FROM rows) AND COALESCE(TRIM(sku_list), '') <> ''

-- fixture postgresql-7044e951540207d48272
SELECT 
  sum(v.discounted_total::numeric) as tf_total_net_line_amount
FROM **FixtureVariable1** v
WHERE v.order_id = @id

-- fixture postgresql-7138af3cf4e16493adbc
SELECT 
  v.value AS tf_allow_create_order_without_address
FROM **FixtureVariable1** v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-73187c5671db54649b44
SELECT 
  v.shipping_address_first_name   AS tf_shipping_address_first_name,
  v.shipping_address_last_name    AS tf_shipping_address_last_name,
  v.shipping_address_address1     AS tf_shipping_address_address1,
  v.shipping_address_address2     AS tf_shipping_address_address2,
  v.shipping_address_country      AS tf_shipping_address_country,
  v.shipping_address_city         AS tf_shipping_address_city,
  v.shipping_address_district     AS tf_shipping_address_district,
  v.shipping_address_ward         AS tf_shipping_address_ward,
  v.shipping_address_zip_code     AS tf_shipping_address_zip_code,
  v.shipping_address_phone_number AS tf_shipping_address_phone_number,
  v.shipping_address_email        AS tf_shipping_address_email
FROM **FixtureVariable1** v
WHERE v.order_id = @order_id

-- fixture postgresql-742d43257fe68685c9c9
select to_char(p.created_on::timestamptz - INTERVAL 'fixture', 'fixture') as created_on
from **FixtureVariable1** p
order by p.created_on desc
limit 1;

-- fixture postgresql-76482ab0d5758bd43d4a
SELECT 
  v.cancel_reason_title
FROM **FixtureVariable1** v
WHERE v.cancel_reason = @cancel_reason and v.__status & (2|4) = 0

-- fixture postgresql-8074f13d6086f2ef40ea
SELECT
  l.id           AS sapo_location_id,
  MIN(w.id)      AS anchanto_warehouse_id,
  MIN(w.code)    AS anchanto_warehouse_code
FROM "**FixtureVariable1**" l
JOIN "**FixtureVariable2**" w
  ON LOWER(TRIM(w.name)) = LOWER(TRIM(l.name))
WHERE l.id::text = @sapo_location_id::text
  AND (l.__status & (2|4)) = 0
  AND (w.__status & (2|4)) = 0
  AND NULLIF(TRIM(l.name), '') IS NOT NULL
  AND NULLIF(TRIM(w.code), '') IS NOT NULL
GROUP BY l.id
HAVING COUNT(*) = 1

-- fixture postgresql-84321b9b5c85d5c38fc3
SELECT
  v.gateway AS tf_payment_gateway
FROM **FixtureVariable1** v
where v.id = @order_id

-- fixture postgresql-8606d69aaf1566baf0d2
SELECT
  i.isku AS tf_anchanto_isku
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** i
  ON v.sku::text = i.sku::text
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-86389ec0324d700ddca5
SELECT 
  v.value AS tf_store_code
FROM **FixtureVariable1** v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-903af24d575fdfaf9caa
SELECT
  CONCAT(COALESCE(@store_code, ''), ':', COALESCE(@catalog_product_id, ''), ':', COALESCE(@sku, ''), ':', COALESCE(@anchanto_warehouse_id, 'fixture')) AS id,
  @store_code AS store_code,
  @catalog_product_id AS catalog_product_id,
  @sku AS sku,
  @anchanto_warehouse_id AS anchanto_warehouse_id,
  COALESCE(@sapo_product_id, '') AS sapo_product_id,
  @sapo_location_id AS sapo_location_id,
  CASE
    WHEN COUNT(NULLIF(TRIM(v.inventory_quantity::text), '')) = 0
      THEN NULL
    ELSE SUM(NULLIF(TRIM(v.inventory_quantity::text), '')::numeric)
  END AS inventory_quantity,
  SUM(
    COALESCE(
      NULLIF(TRIM(v.warehouse_product_buffer_stock::text), ''),
      '1'
    )::numeric
  ) AS warehouse_product_buffer_stock
FROM **FixtureVariable1** v
WHERE COALESCE(v.store_code, '') = COALESCE(@store_code, '')
  AND v.catalog_product_id::text = @catalog_product_id::text
  AND COALESCE(v.sku, '') = COALESCE(@sku, '')
  AND COALESCE(v.anchanto_warehouse_id::text, '') = COALESCE(@anchanto_warehouse_id::text, '')
  AND (v.__status & (2|4)) = 0

-- fixture postgresql-983940b077a2ebf8dd95
SELECT 
  sum(v.original_total::numeric - v.discounted_total::numeric) as tf_total_line_discount
FROM **FixtureVariable1** v
WHERE v.order_id = @id

-- fixture postgresql-98f951ee6e83db1b613b
SELECT
  COALESCE(SUM(v.original_total::numeric - v.discounted_total::numeric), 0)
    AS tf_origin_total_line_discount
FROM **FixtureVariable1** v
JOIN (
  SELECT f.id
  FROM **FixtureVariable2** f
  WHERE f.order_id = @id
  ORDER BY NULLIF(f.created_on, '')::timestamp, f.id
  LIMIT 1
) ff ON ff.id = v.fulfillment_id
WHERE v.sales_order_id = @id

-- fixture postgresql-9b5342648774065f3f33
SELECT
  f.delivery_method          AS tf_fulfillment_delivery_method,
  f.origin_address_address1  AS tf_fulfillment_location_address,
  f.origin_address_province  AS tf_fulfillment_location_city,
  f.origin_address_country   AS tf_fulfillment_location_country
FROM **FixtureVariable1** f
WHERE f.order_id = @order_id
  AND f.delivery_method = 'fixture'
LIMIT 1

-- fixture postgresql-9dcfe2a69328151b6b98
SELECT 
  l.order_item_id    as id,
  l.quantity         as quantity
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" l ON v.__destination_id = l.order_id
WHERE v.id = @order_id

-- fixture postgresql-a43a2b768e338cfaaa38
SELECT
  m.anchanto_warehouse_id
FROM "**FixtureVariable1**" m
WHERE m.sapo_location_id::text = @sapo_location_id::text
  AND (m.__status & (2|4)) = 0
LIMIT 1

-- fixture postgresql-a45266bd027373ff8010
select 
  s.__id as __from_id,
  t.__id,
  t.anchanto_warehouse_code as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sapo_location_id = s.location_id
where (s.__status & (2|4)) = 0

-- fixture postgresql-a6d5193969cbd0c08a24
SELECT
  wm.anchanto_warehouse_code AS tf_anchanto_warehouse_code
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** wm
  ON v.location_id::text = wm.sapo_location_id::text
 AND (wm.__status & (2|4)) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-a8e96eb888d9f12dafdf
SELECT
  l.id AS id,
  i.sku AS sku,
  l.location_id AS location_id,
  i.product_id AS sapo_product_id,
  l.variant_id AS sapo_variant_id,
  l.inventory_item_id AS sapo_inventory_item_id,
  i.cost_price AS sapo_cost_price,
  l.on_hand AS on_hand,
  l.available AS available,
  l.unavailable AS unavailable
FROM **FixtureVariable1** l
LEFT JOIN **FixtureVariable2** i
  ON l.inventory_item_id::text = i.id::text
 AND (i.__status & (2|4)) = 0
WHERE l.id::text = @inventory_level_id
  AND (l.__status & (2|4)) = 0
LIMIT 1

-- fixture postgresql-a91531a859ec182b4b32
SELECT
  f.delivery_method          AS tf_fulfillment_delivery_method,
  f.origin_address_address1  AS tf_fulfillment_location_address,
  f.origin_address_province  AS tf_fulfillment_location_city,
  f.origin_address_country   AS tf_fulfillment_location_country
FROM **FixtureVariable1** f
WHERE f.order_id = @id
  AND f.delivery_method = 'fixture'
LIMIT 1

-- fixture postgresql-aaefb703ef8d7e481ffc
select
  s.__id as __from_id,
  t.__id,
  t.isku as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
  on t.sku = s.sku
where (s.__status & (2|4)) = 0

-- fixture postgresql-afbf72086460761555fa
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__source_id = s.__source_id

-- fixture postgresql-b3f297c0052560a1bd26
SELECT 
  v.carrier_name AS tf_shipping_line_title
FROM "**FixtureVariable1**" v
WHERE v.order_id = @id 
  AND v.delivery_method != 'fixture'
ORDER BY v.created_on ASC
LIMIT 1

-- fixture postgresql-b67e128b6465418cbe80
SELECT 
  v.value AS tf_branch_code
FROM **FixtureVariable1** v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-b8463d041161158d8e83
select
  e.__id as __from_id,
  o.__id,
  o.__destination_id
from "**FixtureVariable1**" e
left join "**FixtureVariable2**" o on e.order_id = o.id

-- fixture postgresql-bfe8c35364a2b30f3ec0
SELECT 
  v.anchanto_warehouse_code as tf_anchanto_warehouse_code
FROM "**FixtureVariable1**" v 
where v.sapo_location_id = @location_id and v.__status & (2|4) = 0

-- fixture postgresql-c01c49fde44ed74e7a2c
select
  s.__id as __from_id,
  t.__id,
  t.sapo_product_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
  on t.anchanto_product_id::text = s.catalog_product_id::text
where (s.__status & (2|4)) = 0

-- fixture postgresql-c23d44ecae23a1b9ff38
SELECT 
  coalesce(sum(nullif(l.original_total, '')::numeric), 0) as tf_line_items_total
FROM **FixtureVariable1** l
WHERE l.exchange_id = @id and l.line_item_id is not null

-- fixture postgresql-c2774448318c3709ea73
SELECT 
  v.__destination_id AS tf_order_id
FROM **FixtureVariable1** v
WHERE v.id = @order_id

-- fixture postgresql-c4b0308276e4aee15cbc
SELECT 
  v.value AS tf_order_prefix
FROM **FixtureVariable1** v
WHERE v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-c63db00103c0dcf32378
WITH select_1 AS (
  SELECT
      so.__id     AS sapo_order_record_id,
      so.id       AS sapo_sales_order_id,
      ao.__id     AS anchanto_order_record_id,
      ao.order_id AS anchanto_sales_order_id
  FROM "**FixtureVariable1**" so
  JOIN "**FixtureVariable2**" ao
      ON so.__destination_id = ao.order_id
),
select_2 AS (
    SELECT
        eo.__id     AS sapo_exchange_record_id,
        eo.order_id AS sapo_sales_order_id,
        ao.__id     AS anchanto_order_record_id,
        ao.order_id AS anchanto_sales_order_id
    FROM "**FixtureVariable3**" eo
    JOIN "**FixtureVariable2**" ao
        ON eo.__destination_id = ao.order_id
)
SELECT
    r.__id AS __from_id,
    CASE
        WHEN s2.anchanto_order_record_id IS NOT NULL
            THEN s2.anchanto_order_record_id
        ELSE s1.anchanto_order_record_id
    END AS __id,
    CASE
        WHEN s2.anchanto_order_record_id IS NOT NULL
            THEN s2.anchanto_sales_order_id
        ELSE s1.anchanto_sales_order_id
    END AS __destination_id
FROM "**FixtureVariable4**" r
LEFT JOIN select_1 s1
    ON r.order_id = s1.sapo_sales_order_id
LEFT JOIN select_2 s2
    ON r.order_id = s2.sapo_sales_order_id

-- fixture postgresql-c8a6afa61d4c0603b8c5
SELECT 
  v.first_name                as tf_customer_first_name,
  v.last_name                 as tf_customer_last_name,
  v.email                     as tf_customer_email,
  v.phone                     as tf_customer_phone,
  v.default_address_address1  as tf_customer_default_address1,
  v.default_address_city      as tf_customer_default_city,
  v.default_address_province  as tf_customer_default_province,
  v.default_address_district  as tf_customer_default_district,
  v.default_address_ward      as tf_customer_default_ward,
  v.default_address_country   as tf_customer_default_country
FROM **FixtureVariable1** v
where v.order_id = @id

-- fixture postgresql-c8dcaf7004c55fb9a060
SELECT COALESCE(
  (
      SELECT
          eo.__destination_id
      FROM "**FixtureVariable1**" rl

      LEFT JOIN "**FixtureVariable2**" el
          ON rl.line_item_id = el.line_item_id

      LEFT JOIN "**FixtureVariable3**" eo
          ON eo.id = el.exchange_id

      WHERE rl.order_return_id = @id
      LIMIT 1
  ),
  v.__destination_id
) AS tf_order_id
FROM "**FixtureVariable4**" v

WHERE v.id = @order_id

-- fixture postgresql-c968b69681f3e7601d46
SELECT
  v.__destination_id AS tf_order_id
FROM **FixtureVariable1** v
WHERE v.id = @order_id

-- fixture postgresql-cad2888619818c11114e
SELECT 
  v.value AS tf_order_prefix
FROM **FixtureVariable1** v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-d0510730523c5aebcfac
SELECT 
  v.anchanto_warehouse_code as tf_anchanto_warehouse_code
FROM "**FixtureVariable1**" v 
where v.sapo_location_id = @return_location_id and v.__status & (2|4) = 0

-- fixture postgresql-d0f3b14c7024f4d13e54
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.id
where t.__destination_id != '{}'

-- fixture postgresql-d1c8cb9dd552ad409d1e
SELECT v.order_id AS id
  FROM **FixtureVariable1** v
  WHERE v.order_number = @order_number

  UNION ALL

  SELECT s.order_id AS id
  FROM **FixtureVariable2** s
  WHERE s.order_number = @order_number
    AND NOT EXISTS (
      SELECT 1
      FROM **FixtureVariable1** d
      WHERE d.order_number = @order_number
    )

-- fixture postgresql-d6a6e99a95140669715d
select 
  s.__id as __from_id,
  case when f.delivery_method = 'fixture' then f.__id else t.__id end as __id,
  case when f.delivery_method = 'fixture' then f.order_id 
  else t.__destination_id end as __destination_id
from "**FixtureVariable1**" s
left join **FixtureVariable2** f on f.order_id = s.order_id
left join "**FixtureVariable3**" t on t.order_id = s.order_id and t.delivery_method != 'fixture'

-- fixture postgresql-ded79629713f03875ef0
SELECT
  COALESCE(SUM(v.original_total::numeric), 0) AS tf_origin_total_lines
FROM **FixtureVariable1** v
JOIN (
  SELECT f.id
  FROM **FixtureVariable2** f
  WHERE f.order_id = @id
  ORDER BY NULLIF(f.created_on, '')::timestamp, f.id
  LIMIT 1
) ff ON ff.id = v.fulfillment_id
WHERE v.sales_order_id = @id

-- fixture postgresql-e212ceec448f20946eda
SELECT 
  v.__destination_id AS tf_order_id
FROM **FixtureVariable1** v
WHERE v.id = @id

-- fixture postgresql-d8a9f1327e6976fc2b3f
SELECT CASE
  WHEN NOT EXISTS (
    SELECT 1 FROM "__hss_cust15_catalog_products"
    WHERE (__status & 2) = 0
  ) THEN 'fixture'
  WHEN COALESCE(s.n, 0) <= 0 THEN 'fixture'
  WHEN COALESCE(substring(@latest_pull_count FROM 'fixture'), '1')::int
         >= s.n THEN 'fixture'
  ELSE 'fixture'
END
FROM (
  SELECT max(substring(btrim(v.value) FROM 'fixture'))::int AS n
  FROM __hss__profile_settings v
  WHERE v.key = 'fixture'
    AND v.__status & (2|4) = 0
) s

-- fixture postgresql-e5e63d0c0cbf2fdda6ac
SELECT 
  v.value AS tf_marketplace_code
FROM **FixtureVariable1** v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-e79630abb6634383d9c9
SELECT
  COUNT(*) as total,
  SUM(amount) as total_amount,
  AVG(price) as avg_price
FROM table_name
WHERE status = 'fixture'

-- fixture postgresql-e973a7a62805e1b8810c
SELECT 
  v.value AS tf_currency_code
FROM **FixtureVariable1** v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-ea68c0c8851f98f8cf52
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id          as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.order_id

-- fixture postgresql-efe65695efa342867f1f
SELECT
  COALESCE(SUM(v.discounted_total::numeric), 0) AS tf_origin_total_net_line_amount
FROM **FixtureVariable1** v
JOIN (
  SELECT f.id
  FROM **FixtureVariable2** f
  WHERE f.order_id = @id
  ORDER BY NULLIF(f.created_on, '')::timestamp, f.id
  LIMIT 1
) ff ON ff.id = v.fulfillment_id
WHERE v.sales_order_id = @id

-- fixture postgresql-f56b273713fca7c02b75
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id

-- fixture postgresql-f81452e2848281d8acb7
SELECT 
  l.id                as line_item_id,
  l.sku               as item_sku,
  l.price             as item_price,
  l.quantity          as item_quantity,
  l.original_total    as item_original_total,
  l.discounted_total  as item_discounted_total,
  COUNT(*) OVER ()    as total_line_items
FROM "**FixtureVariable1**" l
WHERE l.order_id = @id
and l.deleted::boolean = false

-- fixture postgresql-fc9e8d46bf2d3249bb9f
select to_char(i.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** i
order by i.updated_at desc
limit 1;

