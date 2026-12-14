-- fixture postgresql-010eb5e4bbdc15aa78d1
SELECT 
  v.value AS tf_marketplace_code
FROM __hss__profile_settings v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-0015a7eb1bcd07ea6450
select 
  s.__id as __from_id,
  t.__id,
  t.sapo_location_id as __destination_id
from "__hss_cust15_catalog_variants" s
left join "__hss__warehouse_mappings" t on t.anchanto_warehouse_id = s.anchanto_warehouse_id
where (s.__status & (2|4)) = 0

-- fixture postgresql-05351bf15522b7e0e264
SELECT
  v.gateway AS tf_payment_gateway
FROM __hss__sales_order_payments v
where v.id = @order_id

-- fixture postgresql-4066055347f19a5ae676
SELECT
  i.isku AS tf_anchanto_isku
FROM __hss_sapo_anchanto_inventory_product_stocks v
LEFT JOIN __hss_cust15_catalog_variants i
  ON v.sku::text = i.sku::text
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-0e943543e818048b1724
SELECT 
  v.cancel_reason_title
FROM __hss_sapo_cancel_reasons v
WHERE v.cancel_reason = @cancel_reason and v.__status & (2|4) = 0

-- fixture postgresql-0fc4e71751710e414881
select to_char(p.modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on
from __hss_sapo_anchanto_exchange_orders p
order by p.modified_on desc
limit 1;

-- fixture postgresql-1899adbc630f283eb4af
SELECT 
  v.carrier_name AS tf_shipping_line_title
FROM "__hss_sapo_anchanto_shipment_shippeds" v
WHERE v.order_id = @id 
  AND v.delivery_method != 'fixture'
ORDER BY v.created_on ASC
LIMIT 1

-- fixture postgresql-19887c9bfd2c0e88266d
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
FROM __hss__sales_order_shipping_addresses v
WHERE v.order_id = @id

-- fixture postgresql-27ffb4d204e868fa535f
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
FROM __hss__sales_order_billing_addresses v
WHERE v.order_id = @order_id

-- fixture postgresql-28c304aa7a0351c9fbc8
select 
  s.__id as __from_id,
  t.__id,
  case
      when d.title is not null
        and d.total_value = nullif(s.total_line_items_price, '')::numeric
      then d.title
      else t.gateway
  end as __destination_id
from "__hss_sapo_anchanto_sales_orders" s
left join "__hss__sales_order_payments" t 
    on t.__source_id = s.__source_id
left join ( 
    select 
        __source_id,
        max(title) as title,
        coalesce(sum(nullif(value, '')::numeric), 0) as total_value
    from "__hss_sapo_sales_order_discount_applications"
    where discount_class = 'fixture'
    group by __source_id
) d on d.__source_id = s.__source_id

-- fixture postgresql-2bdcc8bfa827e61b19a9
SELECT
  m.anchanto_warehouse_id
FROM "__hss__warehouse_mappings" m
WHERE m.sapo_location_id::text = @sapo_location_id::text
  AND (m.__status & (2|4)) = 0
LIMIT 1

-- fixture postgresql-2cc2e00d552779aa7226
SELECT COALESCE(TRIM(sapo_product_id), '') AS product_id
FROM __hss_anchanto_sapoomniv3_product_mapping
WHERE anchanto_product_id = @anchanto_product_id
AND (__status & (2|4)) = 0 
LIMIT 1

-- fixture postgresql-30f55587042a49c4f268
select 
  s.__id as __from_id,
  case when f.delivery_method = 'fixture' then f.__id else t.__id end as __id,
  case when f.delivery_method = 'fixture' then f.order_id 
  else t.__destination_id end as __destination_id
from "__hss_sapo_anchanto_order_returns" s
left join __hss__sales_order_fulfillments f on f.order_id = s.order_id
left join "__hss_sapo_anchanto_shipments" t on t.order_id = s.order_id and t.delivery_method != 'fixture'

-- fixture postgresql-31087567e7aaf9969f30
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sapo_anchanto_shipment_shippeds" s
left join "__hss_sapo_anchanto_shipment_ready_to_ships" t on t.id = s.id

-- fixture postgresql-328242c3d073c2d3810d
SELECT 
  v.value AS tf_allow_create_order_without_address
FROM __hss__profile_settings v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-c4509db5dd924cd8bc7c
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_cust15_catalog_variants" s
left join "__hss_cust15_catalog_products" t on  t.id = s.catalog_product_id

-- fixture postgresql-415d54d27c7d4e19c7c5
WITH src AS (
  SELECT COALESCE(NULLIF(TRIM(normalized_variants), ''), '{}') AS raw, sku_list, price, selling_price, upc
  FROM __hss_cust15_catalog_products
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

-- fixture postgresql-3999c22f919d16ce4114
SELECT
  wm.anchanto_warehouse_code AS tf_anchanto_warehouse_code
FROM __hss_sapo_anchanto_inventory_product_stocks v
LEFT JOIN __hss__warehouse_mappings wm
  ON v.location_id::text = wm.sapo_location_id::text
 AND (wm.__status & (2|4)) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-3adaf28876ff7997f08f
SELECT
  v.__destination_id AS tf_order_id
FROM __hss_sapo_anchanto_sales_orders v
WHERE v.id = @order_id

-- fixture postgresql-0fc6a79989f2e6e72f49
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
FROM __hss_cust15_catalog_variants v
WHERE COALESCE(v.store_code, '') = COALESCE(@store_code, '')
  AND v.catalog_product_id::text = @catalog_product_id::text
  AND COALESCE(v.sku, '') = COALESCE(@sku, '')
  AND COALESCE(v.anchanto_warehouse_id::text, '') = COALESCE(@anchanto_warehouse_id::text, '')
  AND (v.__status & (2|4)) = 0

-- fixture postgresql-41a3e42dec34fc90a286
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sapo_anchanto_shipments" s
left join "__hss_sapo_anchanto_shipment_shippeds" t on t.id = s.id

-- fixture postgresql-44c4ffe21c827c1f1fb3
SELECT
  @id AS id,
  @store_code AS store_code,
  @catalog_product_id AS catalog_product_id,
  @sku AS sku,
  @anchanto_warehouse_id AS anchanto_warehouse_id,
  @sapo_product_id AS sapo_product_id,
  @sapo_location_id AS sapo_location_id,
  @inventory_quantity AS inventory_quantity,
  @warehouse_product_buffer_stock AS warehouse_product_buffer_stock,
  @inventory_item_id AS inventory_item_id

-- fixture postgresql-483f40da83d264684da2
SELECT
  f.delivery_method          AS tf_fulfillment_delivery_method,
  f.origin_address_address1  AS tf_fulfillment_location_address,
  f.origin_address_province  AS tf_fulfillment_location_city,
  f.origin_address_country   AS tf_fulfillment_location_country
FROM __hss__sales_order_fulfillments f
WHERE f.order_id = @id
  AND f.delivery_method = 'fixture'
LIMIT 1

-- fixture postgresql-4a9a2dd964af1a111e4e
select to_char(p.modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on
from __hss_sapo_anchanto_sales_orders p
order by p.modified_on desc
limit 1;

-- fixture postgresql-4b5a93d9c63e6bd3cec2
SELECT 
  l.line_item_id      as line_item_id,
  l.sku               as item_sku,
  l.price             as item_price,
  l.quantity          as item_quantity,
  l.original_total    as item_original_total,
  l.discounted_total  as item_discounted_total
FROM __hss_sapo_exchange_oder_line_items l
where l.exchange_id = @id and l.line_item_id is not null

-- fixture postgresql-4bf7c014821afdabc8c0
SELECT 
  v.value AS tf_store_code
FROM __hss__profile_settings v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-4d5b965b27ddc3292ad1
SELECT
  v.__destination_id AS tf_order_id
FROM __hss_sapo_anchanto_exchange_orders v
WHERE v.id = @id

-- fixture postgresql-5318f4f5e4e1174ca73b
select to_char(i.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_sapo_inventory_items i
order by i.updated_at desc
limit 1;

-- fixture postgresql-5a0f1205a6c9240b5822
SELECT 
  v.value AS tf_order_prefix
FROM __hss__profile_settings v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-5cb1158db10e8590e86a
SELECT 
  v.__destination_id AS tf_order_id
FROM __hss_sapo_anchanto_sales_orders v
where v.id = @order_id

-- fixture postgresql-5ce20333922516a23251
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_anchanto_draft_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-5fe31032aae5d92ecf1f
SELECT
  v.anchanto_payment_method as tf_payment_method
FROM __hss__payment_method_mappings v
where v.sapo_v3_payment_method = @gateway

-- fixture postgresql-659d6d32fc6c06819b81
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
FROM __hss__sales_order_customers v
where v.order_id = @order_id

-- fixture postgresql-6ef3a92e053923ae651e
SELECT 
  v.__destination_id AS tf_order_id
FROM __hss_sapo_anchanto_order_returns v
WHERE v.id = @id

-- fixture postgresql-71a8fc6a4a126ebeb8dd
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id          as __destination_id
from "__hss_sapo_anchanto_shipment_tracking_infos" s
left join "__hss_sapo_anchanto_sales_orders" t on t.id = s.order_id

-- fixture postgresql-74b832b8ea45f4a93f06
SELECT 
  v.anchanto_warehouse_code as tf_anchanto_warehouse_code
FROM "__hss__warehouse_mappings" v 
where v.sapo_location_id = @return_location_id and v.__status & (2|4) = 0

-- fixture postgresql-78706e1be742a22b7f9d
SELECT 
  v.__destination_id AS tf_order_id
FROM __hss_sapo_anchanto_sales_orders v
where v.id = @id

-- fixture postgresql-79eb13e7b8fd33e77966
SELECT
  fi.line_item_id        AS line_item_id,
  fi.sku                 AS item_sku,
  fi.price               AS item_price,
  fi.quantity            AS item_quantity,
  fi.original_total      AS item_original_total,
  fi.discounted_total    AS item_discounted_total,
  COUNT(*) OVER ()       AS total_line_items
FROM "__hss_sapo_fulfillment_items" fi
JOIN (
  SELECT f.id
  FROM "__hss__sales_order_fulfillments" f
  WHERE f.order_id = @id
  ORDER BY NULLIF(f.created_on, '')::timestamp, f.id
  LIMIT 1
) ff ON ff.id = fi.fulfillment_id
WHERE fi.sales_order_id = @id

-- fixture postgresql-7abd1325bf3ca9583c11
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sapo_anchanto_exchange_order_statuses" s
left join "__hss_sapo_anchanto_exchange_orders" t on t.id = s.id
where t.__destination_id != '{}'

-- fixture postgresql-80ffd66b571f066d28bf
SELECT 
  v.value AS store_code
FROM __hss__profile_settings v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-81813cde9ac293b3d272
SELECT 
  v.__destination_id AS tf_order_id
FROM __hss_sapo_anchanto_sales_orders v
WHERE v.id = @order_id

-- fixture postgresql-828592cb7e17fdba0fec
SELECT
  l.id           AS sapo_location_id,
  MIN(w.id)      AS anchanto_warehouse_id,
  MIN(w.code)    AS anchanto_warehouse_code
FROM "__hss_sapo_locations" l
JOIN "__hss_anchanto_warehouses" w
  ON LOWER(TRIM(w.name)) = LOWER(TRIM(l.name))
WHERE l.id::text = @sapo_location_id::text
  AND (l.__status & (2|4)) = 0
  AND (w.__status & (2|4)) = 0
  AND NULLIF(TRIM(l.name), '') IS NOT NULL
  AND NULLIF(TRIM(w.code), '') IS NOT NULL
GROUP BY l.id
HAVING COUNT(*) = 1

-- fixture postgresql-83390390a83c5e4ee7c1
SELECT 
  v.anchanto_warehouse_code as tf_anchanto_warehouse_code
FROM "__hss__warehouse_mappings" v 
where v.sapo_location_id = @location_id and v.__status & (2|4) = 0

-- fixture postgresql-83c91716bf4587555a59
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
FROM __hss__sales_order_shipping_addresses v
WHERE v.order_id = @order_id

-- fixture postgresql-83d8a7640875984a6ef8
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sapo_anchanto_order_cancelleds" s
left join "__hss_sapo_anchanto_sales_orders" t on t.__source_id = s.__source_id

-- fixture postgresql-844bc35d14a844845c79
SELECT 
  v.value AS tf_currency_code
FROM __hss__profile_settings v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-89537f22ef18ddd0f65f
SELECT r.order_id AS id
FROM __hss_sapo_non_exchange_orders r
WHERE r.order_id = @order_id

-- fixture postgresql-93791e0ce6341441c302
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
FROM __hss__sales_order_customers v
where v.order_id = @id

-- fixture postgresql-8fea529921a22f72cb43
WITH src AS (
  SELECT COALESCE(NULLIF(TRIM(option_names), ''), '{}') AS raw
  FROM __hss_cust15_catalog_products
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

-- fixture postgresql-9bdfbdcc5fca625a5d73
SELECT 
  v.price as shipping_fee
FROM __hss__sales_order_shipping_lines v
WHERE v.order_id = @id

-- fixture postgresql-9c82d114b6c368cab43b
SELECT
  f.delivery_method          AS tf_fulfillment_delivery_method,
  f.origin_address_address1  AS tf_fulfillment_location_address,
  f.origin_address_province  AS tf_fulfillment_location_city,
  f.origin_address_country   AS tf_fulfillment_location_country
FROM __hss__sales_order_fulfillments f
WHERE f.order_id = @order_id
  AND f.delivery_method = 'fixture'
LIMIT 1

-- fixture postgresql-9f853ac2b5cd8cb47826
select 
  s.__id as __from_id,
  t.__id,
  t.anchanto_warehouse_code as __destination_id
from "__hss_sapo_anchanto_inventory_product_stocks" s
left join "__hss__warehouse_mappings" t on t.sapo_location_id = s.location_id
where (s.__status & (2|4)) = 0

-- fixture postgresql-a26fe4f89e590f0fd154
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
FROM __hss__sales_order_billing_addresses v
WHERE v.order_id = @id

-- fixture postgresql-a29069939172f899689e
SELECT
  @anchanto_product_id AS anchanto_product_id,
  @sapo_product_id AS sapo_product_id

-- fixture postgresql-a6942eb644a3a2095969
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sapo_anchanto_order_return_statuses" s
left join "__hss_sapo_anchanto_order_returns" t on t.__source_id = s.__source_id

-- fixture postgresql-ad9371e96781e71db9e3
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sapo_anchanto_pos_order_processings" s
left join "__hss__sales_order_payments" t on t.__source_id = s.__source_id

-- fixture postgresql-0f7be01af10b82f5b181
SELECT
  COALESCE(TRIM(pm.sapo_product_id), '') AS tf_product_id
FROM __hss_cust15_catalog_variants v
LEFT JOIN __hss_anchanto_sapoomniv3_product_mapping pm
  ON v.catalog_product_id::text = pm.anchanto_product_id::text
 AND (pm.__status & (2|4)) = 0
WHERE v.__id = @__id
LIMIT 1

-- fixture postgresql-b6ce52089d65bc9f9fc8
select 
  s.__id as __from_id,
  t.__id,
  t.anchanto_warehouse_code   as __destination_id
from "__hss_sapo_anchanto_sales_orders" s
left join "__hss__warehouse_mappings" t on t.sapo_location_id = s.location_id
where t.__status & (2|4) = 0

-- fixture postgresql-b7f0ad6f82a2d10c8fca
select
  s.__id as __from_id,
  t.__id,
  t.sapo_product_id as __destination_id
from "__hss_anchanto_sapoomniv3_location_stocks" s
left join "__hss_anchanto_sapoomniv3_product_mapping" t
  on t.anchanto_product_id::text = s.catalog_product_id::text
where (s.__status & (2|4)) = 0

-- fixture postgresql-b7f31fd6aa4a4a93038f
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sapo_anchanto_shipment_ready_to_ships" s
left join "__hss_sapo_anchanto_shipment_tracking_infos" t on t.order_id = s.order_id

-- fixture postgresql-bc97869857c893efea73
select to_char(i.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_sapo_inventory_levels i
order by i.updated_at desc
limit 1;

-- fixture postgresql-c04ef0654bc8b7aaec8a
SELECT 
  v.value AS tf_branch_code
FROM __hss__profile_settings v
where v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-c33c348b29a36d238b6f
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_anchanto_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-cf529045f6630c83f6ee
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
FROM __hss_sapo_inventory_levels l
LEFT JOIN __hss_sapo_inventory_items i
  ON l.inventory_item_id::text = i.id::text
 AND (i.__status & (2|4)) = 0
WHERE l.id::text = @inventory_level_id
  AND (l.__status & (2|4)) = 0
LIMIT 1

-- fixture postgresql-d2dca9004994ef20a6d8
SELECT COALESCE(
  (
      SELECT
          eo.__destination_id
      FROM "__hss_sapo_order_return_items" rl

      LEFT JOIN "__hss_sapo_exchange_oder_line_items" el
          ON rl.line_item_id = el.line_item_id

      LEFT JOIN "__hss_sapo_anchanto_exchange_orders" eo
          ON eo.id = el.exchange_id

      WHERE rl.order_return_id = @id
      LIMIT 1
  ),
  v.__destination_id
) AS tf_order_id
FROM "__hss_sapo_anchanto_sales_orders" v

WHERE v.id = @order_id

-- fixture postgresql-d6bc1f6baab5895edd89
SELECT COALESCE(TRIM(sapo_product_id), '') AS product_id
FROM **FixtureVariable1**
WHERE anchanto_product_id = @anchanto_product_id
AND (__status & (2|4)) = 0 
LIMIT 1

-- fixture postgresql-dadd4faab7abb7e17578
SELECT
  COALESCE(SUM(v.discounted_total::numeric), 0) AS tf_origin_total_net_line_amount
FROM __hss_sapo_fulfillment_items v
JOIN (
  SELECT f.id
  FROM __hss__sales_order_fulfillments f
  WHERE f.order_id = @id
  ORDER BY NULLIF(f.created_on, '')::timestamp, f.id
  LIMIT 1
) ff ON ff.id = v.fulfillment_id
WHERE v.sales_order_id = @id

-- fixture postgresql-dd0cd5a7f7b220322013
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sapo_anchanto_pos_order_processings" s
join "__hss__sales_order_fulfillments" f on s.__source_id = f.__source_id and f.delivery_method = 'fixture' and f.status != 'fixture'
left join "__hss_sapo_anchanto_sales_orders" t on t.__source_id = s.__source_id

-- fixture postgresql-dd8760a7457a0c002bad
select
  e.__id as __from_id,
  o.__id,
  o.__destination_id
from "__hss_sapo_anchanto_exchange_orders" e
left join "__hss_sapo_anchanto_sales_orders" o on e.order_id = o.id

-- fixture postgresql-df520de678396cdfc5bf
SELECT
  COALESCE(SUM(v.original_total::numeric), 0) AS tf_origin_total_lines
FROM __hss_sapo_fulfillment_items v
JOIN (
  SELECT f.id
  FROM __hss__sales_order_fulfillments f
  WHERE f.order_id = @id
  ORDER BY NULLIF(f.created_on, '')::timestamp, f.id
  LIMIT 1
) ff ON ff.id = v.fulfillment_id
WHERE v.sales_order_id = @id

-- fixture postgresql-e20845773c94e4bce3b3
SELECT v.order_id AS id
  FROM __hss_anchanto_draft_orders v
  WHERE v.order_number = @order_number

  UNION ALL

  SELECT s.order_id AS id
  FROM __hss_anchanto_sales_orders s
  WHERE s.order_number = @order_number
    AND NOT EXISTS (
      SELECT 1
      FROM __hss_anchanto_draft_orders d
      WHERE d.order_number = @order_number
    )

-- fixture postgresql-e22f2ba19ffc117ac533
SELECT
  l.order_item_id      as line_item_id,
  i.sku                as item_code,
  i.quantity           as quantity,
  COALESCE(r.return_reason_title, i.return_reason) as reason
FROM "__hss_sapo_order_return_items" i
LEFT JOIN "__hss_anchanto_sales_order_line_items" l ON l.line_item_id = i.line_item_id
LEFT JOIN "__hss_sapo_return_reasons" r ON i.return_reason = r.return_reason and r.__status & (2|4) = 0
WHERE i.order_return_id = @id

-- fixture postgresql-e35b1fd15bb64d107120
SELECT
  string_agg(DISTINCT v.title, ', ') AS tf_order_level_discount_title,
  coalesce(sum(nullif(v.value, '')::numeric), 0) AS tf_order_level_discount_value
FROM "__hss_sapo_sales_order_discount_applications" v
WHERE v.__source_id = @__source_id
  AND v.discount_class = 'fixture'

-- fixture postgresql-e61d0506d4872b7ee8ec
SELECT 
  v.value AS tf_order_prefix
FROM __hss__profile_settings v
WHERE v.key = 'fixture' and v.__status & (2|4) = 0

-- fixture postgresql-e8245172ee591db04096
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss__sales_order_payments" s
left join "__hss_sapo_anchanto_sales_orders" t on t.__source_id = s.__source_id

-- fixture postgresql-e91f59e685a0d3f44116
WITH select_1 AS (
  SELECT
      so.__id     AS sapo_order_record_id,
      so.id       AS sapo_sales_order_id,
      ao.__id     AS anchanto_order_record_id,
      ao.order_id AS anchanto_sales_order_id
  FROM "__hss_sapo_anchanto_sales_orders" so
  JOIN "__hss_anchanto_sales_orders" ao
      ON so.__destination_id = ao.order_id
),
select_2 AS (
    SELECT
        eo.__id     AS sapo_exchange_record_id,
        eo.order_id AS sapo_sales_order_id,
        ao.__id     AS anchanto_order_record_id,
        ao.order_id AS anchanto_sales_order_id
    FROM "__hss_sapo_anchanto_exchange_orders" eo
    JOIN "__hss_anchanto_sales_orders" ao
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
FROM "__hss_sapo_anchanto_order_returns" r
LEFT JOIN select_1 s1
    ON r.order_id = s1.sapo_sales_order_id
LEFT JOIN select_2 s2
    ON r.order_id = s2.sapo_sales_order_id

-- fixture postgresql-ef282c95f6f64842a14d
SELECT 
  coalesce(sum(nullif(l.original_total, '')::numeric), 0) as tf_line_items_total
FROM __hss_sapo_exchange_oder_line_items l
WHERE l.exchange_id = @id and l.line_item_id is not null

-- fixture postgresql-0dd20f6def09c99ca7f1
select
  s.__id as __from_id,
  t.__id,
  t.isku as __destination_id
from "__hss_sapo_anchanto_inventory_product_stocks" s
left join "__hss_cust15_catalog_variants" t
  on t.sku = s.sku
where (s.__status & (2|4)) = 0

-- fixture postgresql-45d44a86529d96bda29e
SELECT
  wm.sapo_location_id AS tf_sapo_location_id
FROM __hss_cust15_catalog_variants v
LEFT JOIN __hss__warehouse_mappings wm
  ON v.anchanto_warehouse_id::text = wm.anchanto_warehouse_id::text
 AND (wm.__status & (2|4)) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-fedbe4aba56d035d9214
SELECT
  COALESCE(SUM(v.original_total::numeric - v.discounted_total::numeric), 0)
    AS tf_origin_total_line_discount
FROM __hss_sapo_fulfillment_items v
JOIN (
  SELECT f.id
  FROM __hss__sales_order_fulfillments f
  WHERE f.order_id = @id
  ORDER BY NULLIF(f.created_on, '')::timestamp, f.id
  LIMIT 1
) ff ON ff.id = v.fulfillment_id
WHERE v.sales_order_id = @id

-- fixture postgresql-fee152cbe7358ab16bdf
select to_char(p.created_on::timestamptz - INTERVAL 'fixture', 'fixture') as created_on
from __hss_sapo_anchanto_shipment_tracking_infos p
order by p.created_on desc
limit 1;

