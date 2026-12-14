-- fixture postgresql-038b927135b4644a3804
SELECT
  s.__id AS __from_id,
  t.__id AS __id,
  t.__destination_id AS __destination_id
FROM "__hss_spo_sales_order_refunds" s
LEFT JOIN "__hss_spo_sales_orders" t ON t.id = s.order_id

-- fixture postgresql-1486a4c76bcbd8e66b8a
SELECT
  v.id AS tf_customer_id,
  v.first_name AS tf_first_name,
  v.last_name AS tf_last_name,
  v.phone AS tf_phone,
  v.default_address_address1 AS tf_address_address1,
  v.default_address_city AS tf_address_city,
  v.default_address_province AS tf_address_province,
  v.default_address_district AS tf_address_district,
  v.default_address_ward AS tf_address_ward,
  v.default_address_country AS tf_address_country
FROM __hss_spo_sales_order_customers v
WHERE v.order_id = @order_id

-- fixture postgresql-152c1027a90ad69568b4
SELECT
  v.value AS tf_discount_item_unit
FROM __hss__profile_settings v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-1531609754bac65dd7c0
SELECT
  v.id AS tf_customer_id,
  v.first_name AS tf_first_name,
  v.last_name AS tf_last_name,
  v.phone AS tf_phone,
  v.default_address_address1 AS tf_address_address1,
  v.default_address_city AS tf_address_city,
  v.default_address_province AS tf_address_province,
  v.default_address_district AS tf_address_district,
  v.default_address_ward AS tf_address_ward,
  v.default_address_country AS tf_address_country
FROM **FixtureVariable1** v
WHERE v.order_id = @order_id

-- fixture postgresql-16130538a98011c8ac6b
SELECT
  value AS tf_inv_series
FROM **FixtureVariable1** v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-1cf6d73b03c4d5361639
SELECT
  __id AS __from_id,
  __id,
  CASE WHEN processed_at >= (
      SELECT value FROM **FixtureVariable1**
      WHERE key = '**FixtureVariable2**'
    )
    THEN 'fixture' ELSE NULL
  END AS __destination_id
FROM **FixtureVariable3**

-- fixture postgresql-131db26be6e0a856fd13
-- fixture
SELECT COALESCE(json_agg(r.ref_id)::text, '{}') AS refs
FROM (
  SELECT ref_id FROM __hss_cust08_invoice_refs
  WHERE source_type = 'fixture' AND source_id = @source_id AND status = 'fixture'
  UNION
  SELECT @saved_ref_id WHERE length(@saved_ref_id) = 36
) r

-- fixture postgresql-1f355c4ad1767db312d6
SELECT
  uuid_generate_v4() AS ref_detail_id,
  ri.line_item_sku AS sku,
  ri.line_item_name AS name,
  ri.quantity::numeric,
  ri.line_item_discounted_unit_price::numeric AS price,
  ri.line_item_unit AS unit
FROM **FixtureVariable1** ri
WHERE ri.refund_id = @id

-- fixture postgresql-203d2180df2f8435a7e9
SELECT
  s.__id AS __from_id,
  s.__id AS __id,
  CASE WHEN h.ref_id IS NOT NULL
    THEN NULL
    ELSE 'fixture'
  END AS __destination_id
FROM __hss_spo_sales_orders s
LEFT JOIN __hss_mei_published_invoice_headers h
  ON h.ref_id = s.__destination_id

-- fixture postgresql-262f8af7bc9f4e2492e5
-- fixture
-- fixture
SELECT
  h.item_key,
  SUM(h.ordered) AS ordered,
  SUM(h.refunded_before) AS refunded_before
FROM (
  SELECT COALESCE(NULLIF(l.sku, ''), l.name) AS item_key, l.quantity::numeric AS ordered, 0 AS refunded_before
  FROM **FixtureVariable1** l
  WHERE l.order_id = @order_id AND l.deleted = 'fixture'
  UNION ALL
  SELECT COALESCE(NULLIF(ri.line_item_sku, ''), ri.line_item_name), 0, ri.quantity::numeric
  FROM **FixtureVariable2** ri
  WHERE ri.order_id = @order_id AND ri.refund_id::bigint < @id::bigint
) h
GROUP BY h.item_key

-- fixture postgresql-2813af70131585262d35
SELECT 
  uuid_generate_v4() AS tf_ref_id

-- fixture postgresql-2899a933f40ce57ff601
SELECT 
  (value::numeric / 100) AS tf_default_tax_rate
FROM **FixtureVariable1** v
WHERE v.area = 'fixture' 
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-32c94206966d2bda4f6b
-- fixture
SELECT 
  uuid_generate_v4() as ref_detail_id,
  l.sku, 
  l.name, 
  l.quantity::numeric - COALESCE(r.refunded_quantity, 0) AS quantity, 
  l.discounted_unit_price::numeric AS price,
  COALESCE(l.unit,'') AS unit
FROM __hss_spo_sales_order_lines l
LEFT JOIN (
  SELECT ri.line_item_id, SUM(ri.quantity::numeric) AS refunded_quantity
  FROM __hss_spo_sales_order_refund_items ri
  WHERE ri.order_id = @id
  GROUP BY ri.line_item_id
) r ON r.line_item_id = l.id
WHERE l.order_id = @id AND l.deleted = 'fixture'
  AND l.quantity::numeric - COALESCE(r.refunded_quantity, 0) > 0

-- fixture postgresql-342c2c8b5d0ab9601ad1
SELECT
  o.__destination_id AS tf_original_invoice_ref_id,
  o.name AS tf_order_name,
  o.source_name AS tf_order_source,
  COALESCE(o.cancelled_on, '') AS tf_order_cancelled_on,
  o.current_total_price::numeric AS tf_order_current_total,
  o.total_shipping_price::numeric AS tf_order_shipping,
  (
    SELECT value FROM __hss__profile_settings
    WHERE key = 'fixture' AND __status & (2|4) = 0
    LIMIT 1
  ) AS tf_shipping_fee_title
FROM __hss_spo_sales_orders o
WHERE o.id = @order_id

-- fixture postgresql-342ee827340714474d7c
SELECT 
  (value::numeric / 100) AS tf_default_tax_rate
FROM __hss__profile_settings v
WHERE v.area = 'fixture' 
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-3c65d525905fbc165f64
SELECT
  uuid_generate_v4() AS ref_detail_id,
  ri.line_item_sku AS sku,
  ri.line_item_name AS name,
  ri.quantity::numeric,
  ri.line_item_discounted_unit_price::numeric AS price,
  ri.line_item_unit AS unit
FROM __hss_spo_sales_order_refund_items ri
WHERE ri.refund_id = @id

-- fixture postgresql-3d393ab58cd38e8564d1
SELECT
  v.value AS tf_shipping_fee_title
FROM **FixtureVariable1** v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-3fc6bfc4092e0ac55688
SELECT
  v.id AS tf_customer_id,
  v.first_name AS tf_first_name,
  v.last_name AS tf_last_name,
  v.phone AS tf_phone,
  v.default_address_address1 AS tf_address_address1,
  v.default_address_city AS tf_address_city,
  v.default_address_province AS tf_address_province,
  v.default_address_district AS tf_address_district,
  v.default_address_ward AS tf_address_ward,
  v.default_address_country AS tf_address_country
FROM __hss_spo_sales_order_customers v
WHERE v.order_id = @id

-- fixture postgresql-414efc3b7edc7dee5837
SELECT
  v.value AS tf_discount_item_unit
FROM **FixtureVariable1** v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-491686f8b63ab3071f99
select modified_date
from __hss_mei_published_invoice_headers p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-4da64d8f119094c33d90
SELECT
  o.__destination_id AS tf_original_invoice_ref_id,
  o.name AS tf_order_name,
  o.source_name AS tf_order_source,
  COALESCE(o.cancelled_on, '') AS tf_order_cancelled_on,
  o.current_total_price::numeric AS tf_order_current_total,
  o.total_shipping_price::numeric AS tf_order_shipping,
  (
    SELECT value FROM **FixtureVariable1**
    WHERE key = 'fixture' AND __status & (2|4) = 0
    LIMIT 1
  ) AS tf_shipping_fee_title
FROM **FixtureVariable2** o
WHERE o.id = @order_id

-- fixture postgresql-557aa280ff99e6dbacb4
SELECT
  value AS tf_invoice_template_id
FROM __hss__profile_settings v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-6075551baa1836e6ddb0
SELECT 
  value AS tf_default_unit
FROM __hss__profile_settings v
WHERE v.area = 'fixture' 
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-61108a9ac0965c583958
select to_char(p.modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on
from __hss_spo_sales_orders p
order by p.modified_on desc
limit 1;

-- fixture postgresql-639fe8d948561a294bac
SELECT
  __id AS __from_id,
  __id,
  CASE WHEN processed_at >= (
      SELECT value FROM __hss__profile_settings
      WHERE key = 'fixture'
    )
    THEN 'fixture' ELSE NULL
  END AS __destination_id
FROM __hss_spo_sales_order_refunds

-- fixture postgresql-66091a7b32c027018b61
SELECT 
  __id AS __from_id,
  __id,
  CASE WHEN source_name IN (
        SELECT unnest(string_to_array(value, ', ')) 
        FROM __hss__profile_settings 
        WHERE key = 'fixture'
      )
    THEN 'fixture' ELSE NULL 
  END AS __destination_id
FROM __hss_spo_sales_orders

-- fixture postgresql-68483d710de956e9cf95
SELECT
  value AS tf_inv_series
FROM __hss__profile_settings v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-6cf3bb83cb159e210052
SELECT
  v.value AS tf_shipping_fee_unit
FROM **FixtureVariable1** v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-7014651ca7a374dba7b8
SELECT
  __id AS __from_id,
  __id,
  CASE WHEN delivered_on >= (
      SELECT value FROM **FixtureVariable1**
      WHERE key = '**FixtureVariable2**'
    )
    THEN 'fixture' ELSE NULL
  END AS __destination_id
FROM **FixtureVariable3**

-- fixture postgresql-8175f9d6d3f544109a8a
SELECT 
  value::boolean AS tf_is_vat_invoice
FROM **FixtureVariable1** v
WHERE v.area = 'fixture' 
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-820ba9e20711b26361cc
SELECT 
  uuid_generate_v4() AS tf_ref_id,
  -- fixture
  to_char(now() AT TIME ZONE 'fixture', 'fixture') AS tf_inv_date

-- fixture postgresql-83cf280434070b2a0503
SELECT
  v.value AS tf_discount_item_title
FROM __hss__profile_settings v
where v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-8444e7507cb5819a5e0d
SELECT
  v.value AS tf_discount_item_title
FROM **FixtureVariable1** v
where v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-8512196ccd099bb7f31d
-- fixture
SELECT
  uuid_generate_v4() as ref_detail_id,
  l.sku,
  l.name,
  l.quantity::numeric - COALESCE(r.refunded_quantity, 0) AS quantity,
  l.discounted_unit_price::numeric AS price,
  COALESCE(l.unit,'') AS unit
FROM **FixtureVariable1** l
LEFT JOIN (
  SELECT ri.line_item_id, SUM(ri.quantity::numeric) AS refunded_quantity
  FROM **FixtureVariable2** ri
  WHERE ri.order_id = @id
  GROUP BY ri.line_item_id
) r ON r.line_item_id = l.id
WHERE l.order_id = @id AND l.deleted = 'fixture'
  AND l.quantity::numeric - COALESCE(r.refunded_quantity, 0) > 0

-- fixture postgresql-8c7291b65d65ce14aed1
SELECT 
  v.ref_id AS tf_published_invoice_id
FROM **FixtureVariable1** v
where v.ref_id = @__destination_id

-- fixture postgresql-5e6e0200fc1845cdd6bf
UPDATE __hss_cust08_invoice_refs
SET status = 'fixture', updated_at = now()::text
WHERE source_type = 'fixture' AND source_id = @source_id AND status = 'fixture';
INSERT INTO __hss_cust08_invoice_refs (ref_id, source_type, source_id, status, created_at, updated_at)
VALUES (@ref_id, 'fixture', @source_id, 'fixture', now()::text, now()::text)
ON CONFLICT (ref_id) DO NOTHING;
SELECT @ref_id AS ref_id;

-- fixture postgresql-99ff54922a9bfb013f76
select modified_date
from **FixtureVariable1** p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-9d905479cb1a5ee9a54a
SELECT
  v.value AS tf_shipping_fee_unit
FROM __hss__profile_settings v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-a04b5cddf88d2614d15f
SELECT
  v.value AS tf_shipping_fee_title
FROM __hss__profile_settings v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-ac304b8180dbd7fe46e6
SELECT 
  __id AS __from_id,
  __id,
  CASE WHEN source_name IN (
        SELECT unnest(string_to_array(value, ', ')) 
        FROM **FixtureVariable1** 
        WHERE key = 'fixture'
      )
    THEN 'fixture' ELSE NULL 
  END AS __destination_id
FROM **FixtureVariable2**

-- fixture postgresql-ad0b2f4e7074dc2fad42
SELECT 
  value::boolean AS tf_is_vat_invoice
FROM __hss__profile_settings v
WHERE v.area = 'fixture' 
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-af11a04953423803d5cf
-- fixture
SELECT COALESCE(json_agg(r.ref_id)::text, '{}') AS refs
FROM (
  SELECT ref_id FROM **FixtureVariable1**
  WHERE source_type = 'fixture' AND source_id = @source_id AND status = 'fixture'
  UNION
  SELECT @saved_ref_id WHERE length(@saved_ref_id) = 36
) r

-- fixture postgresql-af52db911baf9abc104a
SELECT
  s.__id AS __from_id,
  t.__id AS __id,
  t.__destination_id AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t ON t.id = s.order_id

-- fixture postgresql-b960ce653b46add468e0
SELECT
  __id AS __from_id,
  __id,
  CASE WHEN delivered_on >= (
      SELECT value FROM __hss__profile_settings
      WHERE key = 'fixture'
    )
    THEN 'fixture' ELSE NULL
  END AS __destination_id
FROM __hss_spo_sales_orders

-- fixture postgresql-ba59e928a7b6007a9cb4
SELECT
  v.id AS tf_customer_id,
  v.first_name AS tf_first_name,
  v.last_name AS tf_last_name,
  v.phone AS tf_phone,
  v.default_address_address1 AS tf_address_address1,
  v.default_address_city AS tf_address_city,
  v.default_address_province AS tf_address_province,
  v.default_address_district AS tf_address_district,
  v.default_address_ward AS tf_address_ward,
  v.default_address_country AS tf_address_country
FROM **FixtureVariable1** v
WHERE v.order_id = @id

-- fixture postgresql-c07208231c3d1b1596dc
SELECT
  value AS tf_invoice_template_id
FROM **FixtureVariable1** v
WHERE v.area = 'fixture'
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-5fe29422aa20bed8f100
INSERT INTO __hss_cust08_invoice_refs (ref_id, source_type, source_id, status, created_at, updated_at)
VALUES (@ref_id, 'fixture', @source_id, 'fixture', now()::text, now()::text)
ON CONFLICT (ref_id) DO UPDATE SET status = 'fixture', updated_at = now()::text;
SELECT @ref_id AS ref_id;

-- fixture postgresql-ccde7d08ca324253c6e9
UPDATE **FixtureVariable1**
SET status = 'fixture', updated_at = now()::text
WHERE source_type = 'fixture' AND source_id = @source_id AND status = 'fixture';
INSERT INTO **FixtureVariable1** (ref_id, source_type, source_id, status, created_at, updated_at)
VALUES (@ref_id, 'fixture', @source_id, 'fixture', now()::text, now()::text)
ON CONFLICT (ref_id) DO NOTHING;
SELECT @ref_id AS ref_id;

-- fixture postgresql-cddffb2e39753af57335
-- fixture
-- fixture
SELECT
  h.item_key,
  SUM(h.ordered) AS ordered,
  SUM(h.refunded_before) AS refunded_before
FROM (
  SELECT COALESCE(NULLIF(l.sku, ''), l.name) AS item_key, l.quantity::numeric AS ordered, 0 AS refunded_before
  FROM __hss_spo_sales_order_lines l
  WHERE l.order_id = @order_id AND l.deleted = 'fixture'
  UNION ALL
  SELECT COALESCE(NULLIF(ri.line_item_sku, ''), ri.line_item_name), 0, ri.quantity::numeric
  FROM __hss_spo_sales_order_refund_items ri
  WHERE ri.order_id = @order_id AND ri.refund_id::bigint < @id::bigint
) h
GROUP BY h.item_key

-- fixture postgresql-d8c56105e07c6e7b7c81
SELECT
  s.__id AS __from_id,
  s.__id AS __id,
  CASE WHEN h.ref_id IS NOT NULL
    THEN NULL
    ELSE 'fixture'
  END AS __destination_id
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** h
  ON h.ref_id = s.__destination_id

-- fixture postgresql-ee3ca8407786ba209e15
-- fixture
-- fixture
-- fixture
WITH prior AS (
  SELECT r.__destination_id AS ref, r.id AS refund_id
  FROM __hss_spo_sales_order_refunds r
  WHERE r.order_id = @order_id AND r.id <> @id AND r.__destination_id ~ 'fixture'
  UNION
  SELECT f.ref_id, f.source_id
  FROM __hss_cust08_invoice_refs f
  JOIN __hss_spo_sales_order_refunds r ON r.id = f.source_id
  WHERE f.source_type = 'fixture' AND f.status IN ('fixture', 'fixture')
    AND r.order_id = @order_id AND r.id <> @id
)
SELECT
  COALESCE((SELECT json_agg(json_build_object('fixture', p.ref, 'fixture', p.refund_id))::text FROM prior p), '{}') AS tf_prior_adjustments,
  (SELECT json_agg(x.ref)::text FROM (
     SELECT @tf_original_invoice_ref_id AS ref, 0 AS ord
     UNION ALL
     SELECT p.ref, 1 FROM prior p
   ) x WHERE x.ref IS NOT NULL) AS tf_lookup_refs

-- fixture postgresql-e76089215df1aafa35e0
SELECT 
  value AS tf_default_unit
FROM **FixtureVariable1** v
WHERE v.area = 'fixture' 
  AND v.key = 'fixture'
  AND v.__status & (2|4) = 0;

-- fixture postgresql-ea328d2679972f8c8313
SELECT value AS default_pull_start_interval
FROM __hss__profile_settings
WHERE lower(key) = 'fixture'
LIMIT 1;

-- fixture postgresql-eb3d7a33d99f42133dc9
INSERT INTO **FixtureVariable1** (ref_id, source_type, source_id, status, created_at, updated_at)
VALUES (@ref_id, 'fixture', @source_id, 'fixture', now()::text, now()::text)
ON CONFLICT (ref_id) DO UPDATE SET status = 'fixture', updated_at = now()::text;
SELECT @ref_id AS ref_id;

-- fixture postgresql-f11e66431b85ee970bda
-- fixture
-- fixture
-- fixture
WITH prior AS (
  SELECT r.__destination_id AS ref, r.id AS refund_id
  FROM **FixtureVariable1** r
  WHERE r.order_id = @order_id AND r.id <> @id AND r.__destination_id ~ 'fixture'
  UNION
  SELECT f.ref_id, f.source_id
  FROM **FixtureVariable2** f
  JOIN **FixtureVariable1** r ON r.id = f.source_id
  WHERE f.source_type = 'fixture' AND f.status IN ('fixture', 'fixture')
    AND r.order_id = @order_id AND r.id <> @id
)
SELECT
  COALESCE((SELECT json_agg(json_build_object('fixture', p.ref, 'fixture', p.refund_id))::text FROM prior p), '{}') AS tf_prior_adjustments,
  (SELECT json_agg(x.ref)::text FROM (
     SELECT @tf_original_invoice_ref_id AS ref, 0 AS ord
     UNION ALL
     SELECT p.ref, 1 FROM prior p
   ) x WHERE x.ref IS NOT NULL) AS tf_lookup_refs

-- fixture postgresql-fa7f7949739ca9fb431a
SELECT 
  v.ref_id AS tf_published_invoice_id
FROM __hss_mei_published_invoices v
where v.ref_id = @__destination_id

