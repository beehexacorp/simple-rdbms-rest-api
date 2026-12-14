-- fixture postgresql-019b85adce71261fcfab
SELECT
  COALESCE(pm.sapo_inventory_item_id, sv.inventory_item_id) AS tf_sapo_inventory_item_id
FROM __hss_misaa_lot_inventory_item_stocks v
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.sapo_inventory_item_id
  FROM __hss_sapov3_misa_product_mapping_by_key m
  WHERE m.misa_mapping_value = v.inventory_item_code
    AND COALESCE(m.sapo_inventory_item_id, '') <> ''
    AND (m.__status & 2) = 0
  LIMIT 1
) pm ON true
-- fixture
-- fixture
-- fixture
LEFT JOIN LATERAL (
  SELECT CASE WHEN count(DISTINCT sv.inventory_item_id) = 1 THEN min(sv.inventory_item_id) END AS inventory_item_id
  FROM __hss_sapo_product_variants sv
  WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = v.inventory_item_code
    AND COALESCE(sv.inventory_item_id, '') <> ''
    AND (sv.__status & 2) = 0
) sv ON true
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-01f9aa00b8e49dee3417
WITH fi AS (  -- fixture
  SELECT fi.sales_order_id::text AS order_id, fi.line_item_id::text AS line_item_id,
    lower(COALESCE(fi.fulfillment_status, '')) = 'fixture' AS is_fulfilled,
    COALESCE(NULLIF(btrim(fi.quantity::text), '')::numeric, 0) AS quantity
  FROM "__hss_sapo_fulfillment_items" fi
  JOIN "__hss_sapo_sales_order_fulfillments" ff 
    ON ff.id::text = fi.fulfillment_id::text
    AND (ff.__status & 2) = 0 AND NULLIF(btrim(ff.cancelled_on::text), '') IS NULL
  WHERE (fi.__status & 2) = 0
)
SELECT o.__id AS __from_id, o.__id, o.id::text AS __destination_id
FROM "__hss_sapo_sales_orders" o
WHERE lower(COALESCE(o.fulfillment_status, '')) = 'fixture'
  -- fixture
  AND NOT EXISTS (
    SELECT 1 FROM fi 
    WHERE fi.order_id = o.id::text AND NOT fi.is_fulfilled)
  -- fixture
  AND NOT EXISTS (
    SELECT 1 FROM "__hss_sapo_sales_order_items" li
    WHERE li.order_id::text = o.id::text AND (li.__status & 2) = 0 AND lower(COALESCE(li.deleted, '')) <> 'fixture'
      AND NULLIF(btrim(li.current_quantity), '')::numeric > (
        SELECT COALESCE(SUM(fi.quantity), 0) 
        FROM fi 
        WHERE fi.order_id = o.id::text AND fi.line_item_id = li.id::text)
  )

-- fixture postgresql-0332f7232fa6e78c5b0e
SELECT
  e.account_object_id   AS tf_employee_id,
  e.account_object_code AS tf_employee_code,
  e.account_object_name AS tf_employee_name
FROM "__hss_sapov3_misa_profile_settings" ps
LEFT JOIN "__hss_misaamis_fe_employees" e
  ON e.account_object_code::text = ps.value::text
WHERE ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LIMIT 1

-- fixture postgresql-05caddfae0ffa715a320
SELECT
  GREATEST(COALESCE(NULLIF(btrim(o.current_cart_discount_amount), '')::numeric, NULLIF(btrim(o.cart_discount_amount), '')::numeric, 0), 0) AS tf_order_discount_amount,
  COALESCE(p.inventory_item_id::text, '')   AS tf_discount_item_id,
  COALESCE(p.inventory_item_code::text, '') AS tf_discount_item_code,
  COALESCE(p.inventory_item_name::text, '') AS tf_discount_item_name,
  COALESCE(p.unit_id::text, '')             AS tf_discount_unit_id,
  COALESCE(p.unit_name::text, '')           AS tf_discount_unit_name,
  COALESCE(p.cogs_account::text, '')        AS tf_discount_cogs_account,
  COALESCE(p.inventory_account::text, '')   AS tf_discount_inventory_account,
  COALESCE(p.discount_account::text, '')    AS tf_discount_discount_account,
  COALESCE(p.sale_account::text, '')        AS tf_discount_sale_account
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapov3_misa_profile_settings" ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
  AND (ps.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.*
  FROM "__hss_misaa_products" m
  WHERE m.inventory_item_code = btrim(ps.value)
    AND (m.__status & 2) = 0
  LIMIT 1
) p ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-06fda18a7ed2fc48c21f
SELECT
  v.__id AS __from_id,
  v.__id,
  v.id AS __destination_id
FROM __hss_sapo_product_variants_misa_update v
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE COALESCE(btrim(CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END), '') <> ''

-- fixture postgresql-08f72cfa66637e41a501
SELECT to_char(i.updated_at::timestamptz, 'fixture') AS updated_at
FROM __hss_sapo_inventory_items i
WHERE i.updated_at IS NOT NULL
ORDER BY i.updated_at DESC
LIMIT 1;

-- fixture postgresql-0c5213025cb744d053ea
SELECT
  wm.misa_stock_code   AS tf_misa_stock_code,
  wm.misa_stock_id     AS tf_misa_stock_id,
  w.inventory_account  AS tf_misa_inventory_account
FROM __hss_sapo_inventory_levels v
LEFT JOIN __hss_sapov3_misa_warehouse_mappings wm
  ON v.location_id::text = wm.sapo_location_id::text
  AND (wm.__status & (2|4)) = 0
LEFT JOIN __hss_misaa_warehouses w
  ON w.stock_id::text = wm.misa_stock_id::text
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-10b1a35eb79aaab915c8
WITH m AS (
  SELECT
    btrim(c.inventory_item_category_code_list) AS code,
    COALESCE(f.inventory_category_name, c.inventory_item_category_name_list) AS name,
    COALESCE(f.inventory_category_id::text, c.inventory_item_category_id_list) AS id,
    COALESCE(
      CASE WHEN COALESCE(btrim(f.misa_code_id::text, ';/ '), '') <> ''
        THEN ';/' || btrim(f.misa_code_id::text, ';/ ') || '/;'
      END,
      c.inventory_item_category_misa_code_list
    ) AS misa_code
  FROM "__hss_sapo_product_variants_misa_update" v
  JOIN "__hss_sapo_products" p
    ON p.product_id::text = v.product_id::text AND (p.__status & 2) = 0
  JOIN "__hss_sapov3_misa_product_category_mappings" c
    ON lower(trim(c.sapo_product_type)) = lower(trim(p.product_type)) AND (c.__status & 2) = 0
  LEFT JOIN LATERAL (
    SELECT f.inventory_category_id, f.inventory_category_name, f.misa_code_id
    FROM "__hss_misaamis_fe_product_categories" f
    WHERE lower(btrim(f.inventory_category_code)) = lower(btrim(c.inventory_item_category_code_list))
      AND (f.__status & 2) = 0
    ORDER BY COALESCE(f.inactive::text, 'fixture') = 'fixture'
    LIMIT 1
  ) f ON TRUE
  WHERE v.__id = uuid(@__id) AND (v.__status & 2) = 0
    AND COALESCE(trim(p.product_type), '') <> ''
  LIMIT 1
)
SELECT k.key, k.value
FROM m
CROSS JOIN LATERAL (VALUES
  ('fixture', m.code),
  ('fixture', m.name),
  ('fixture', m.id),
  ('fixture', m.misa_code)
) AS k(key, value)
UNION ALL
SELECT
  lower(s.key) AS key, s.value
FROM "__hss_sapov3_misa_profile_settings" s
WHERE s.area = 'fixture' AND s.category = 'fixture' AND (s.__status & 2) = 0
  AND NOT EXISTS (SELECT 1 FROM m)

-- fixture postgresql-11578fca6de6d01a1bd9
SELECT
  warehouse.amis_warehouse_id,
  warehouse.amis_warehouse_code,
  warehouse.amis_warehouse_name,
  warehouse.last_pull_time
FROM "__hss__warehouse_puller_configs" warehouse
WHERE (warehouse.__status & 2) != 2

-- fixture postgresql-125664bf1c932408c21f
SELECT
  COALESCE(
    (SELECT NULLIF(btrim(v.value), '')
     FROM "__hss_sapov3_misa_profile_settings" v
     WHERE v.area = 'fixture' AND v.category = 'fixture' AND lower(v.key) = 'fixture'
       AND (v.__status & 2) = 0
     LIMIT 1),
    'fixture'
  ) AS tf_synced_tag

-- fixture postgresql-161a30b5d4c79fbd545f
SELECT
  p.name   AS tf_sapo_product_name,
  p.status AS tf_sapo_product_status,
  CASE
    WHEN COALESCE(v.title, '') IN ('', 'fixture') THEN p.name
    ELSE p.name || ' - ' || v.title
  END AS tf_item_name
FROM __hss_sapo_product_variants v
LEFT JOIN __hss_sapo_products p
  ON p.product_id::text = v.product_id::text AND (p.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-162162b6d459d6bc342f
SELECT
  wm.sapo_location_id AS tf_sapo_location_id
FROM __hss_misaa_lot_inventory_item_stocks v
LEFT JOIN __hss_sapov3_misa_warehouse_mappings wm
  ON v.stock_code::text = wm.misa_stock_code::text
  AND (wm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-186bd1f824fd8c378835
select coalesce((
  select case when code is null then name else code end
  from __hss_sapo_locations
  where id = @location_id
), '') as code

-- fixture postgresql-1bb7f14e6db149e7f888
SELECT to_char(p.modified_on::timestamptz, 'fixture') AS modified_on
FROM __hss_sapo_custom_collections p
WHERE p.modified_on IS NOT NULL AND p.modified_on != ''
ORDER BY p.modified_on DESC
LIMIT 1;

-- fixture postgresql-2161f82bc9f145dc9c4c
WITH m AS (
  SELECT btrim(c.inventory_account) AS inventory_account
  FROM "__hss_sapo_product_variants_misa_update" v
  JOIN "__hss_sapo_products" p
    ON p.product_id::text = v.product_id::text AND (p.__status & 2) = 0
  JOIN "__hss_sapov3_misa_product_category_mappings" c
    ON lower(trim(c.sapo_product_type)) = lower(trim(p.product_type)) AND (c.__status & 2) = 0
  WHERE v.__id = uuid(@__id)
    AND (v.__status & 2) = 0
    AND COALESCE(trim(p.product_type), '') <> ''
    AND COALESCE(btrim(c.inventory_account), '') <> ''
  LIMIT 1
)
SELECT 'fixture' AS key, m.inventory_account AS value
FROM m
UNION ALL
SELECT
  lower(s.key) AS key,
  s.value
FROM "__hss_sapov3_misa_profile_settings" s
WHERE s.area = 'fixture' AND s.category = 'fixture' AND (s.__status & 2) = 0
  AND NOT (lower(s.key) = 'fixture' AND EXISTS (SELECT 1 FROM m))

-- fixture postgresql-21a6c3ed524992f3f627
SELECT
  v.key,
  v.value
FROM "__hss_sapov3_misa_profile_settings" v
WHERE v.area = 'fixture' AND v.category = 'fixture' AND (v.__status & 2) = 0

-- fixture postgresql-2358fc9e97934db07af6
SELECT sapo_lot_number, sapo_lot_id
FROM "__hss_sapov3_misa_product_lot_mappings"
WHERE inventory_item_id = @inventory_item_id
  AND misa_lot_number = @misa_lot_number
LIMIT 1

-- fixture postgresql-241f42809a182b0d8ac8
SELECT
  CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AS tf_sapo_mapping_value,
  COALESCE(pm.misa_inventory_item_id::text, mi.inventory_item_id::text, '') AS tf_misa_inventory_item_id,
  COALESCE(pm.misa_mapping_value, mi.inventory_item_code, '') AS tf_misa_inventory_item_code
FROM __hss_sapo_product_variants_misa_update v
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON pm.sapo_variant_id::text = v.id::text AND (pm.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.inventory_item_id, m.inventory_item_code
  FROM __hss_misaa_products m
  WHERE m.inventory_item_code = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AND (m.__status & 2) = 0
    AND NOT EXISTS (
      SELECT 1
      FROM __hss_sapo_product_variants sv
      WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END
        AND sv.id::text <> v.id::text
        AND (sv.__status & 2) = 0
    )
  LIMIT 1
) mi ON true
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-2803fa961395bf375296
SELECT
  COALESCE(pm.sapo_inventory_item_id, sv.inventory_item_id) AS tf_sapo_inventory_item_id
FROM __hss_misaa_product_stocks v
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.sapo_inventory_item_id
  FROM __hss_sapov3_misa_product_mapping_by_key m
  WHERE m.misa_mapping_value = v.inventory_item_code
    AND COALESCE(m.sapo_inventory_item_id, '') <> ''
    AND (m.__status & 2) = 0
  LIMIT 1
) pm ON true
-- fixture
-- fixture
-- fixture
LEFT JOIN LATERAL (
  SELECT CASE WHEN count(DISTINCT sv.inventory_item_id) = 1 THEN min(sv.inventory_item_id) END AS inventory_item_id
  FROM __hss_sapo_product_variants sv
  WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = v.inventory_item_code
    AND COALESCE(sv.inventory_item_id, '') <> ''
    AND (sv.__status & 2) = 0
) sv ON true
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-28ef9a267be2a56dcb30
SELECT to_char(p.modified_on::timestamptz, 'fixture') AS modified_on
FROM __hss_sapo_smart_collections p
WHERE p.modified_on IS NOT NULL AND p.modified_on != ''
ORDER BY p.modified_on DESC
LIMIT 1;

-- fixture postgresql-2b5503441a94d30d7980
select to_char(p.created_on::timestamptz - INTERVAL 'fixture', 'fixture') as created_on
from __hss_sapo_product_lot_dates p
order by p.created_on desc
limit 1;

-- fixture postgresql-2d8e135f8fb2aff5557f
SELECT
  i.__id as __from_id,
  i.__id,
  pm.misa_inventory_item_id as __destination_id
FROM __hss_sapo_inventory_levels i
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON i.inventory_item_id::text = pm.sapo_inventory_item_id::text
WHERE (pm.__status & 2) = 0

-- fixture postgresql-301bde8fbd5bd0f5d79a
WITH m AS (
  SELECT
    btrim(c.inventory_item_category_code_list) AS code,
    COALESCE(f.inventory_category_name, c.inventory_item_category_name_list) AS name,
    COALESCE(f.inventory_category_id::text, c.inventory_item_category_id_list) AS id,
    COALESCE(
      CASE WHEN COALESCE(btrim(f.misa_code_id::text, ';/ '), '') <> ''
        THEN ';/' || btrim(f.misa_code_id::text, ';/ ') || '/;'
      END,
      c.inventory_item_category_misa_code_list
    ) AS misa_code
  FROM "__hss_sapo_product_variants" v
  JOIN "__hss_sapo_products" p
    ON p.product_id::text = v.product_id::text AND (p.__status & 2) = 0
  JOIN "__hss_sapov3_misa_product_category_mappings" c
    ON lower(trim(c.sapo_product_type)) = lower(trim(p.product_type)) AND (c.__status & 2) = 0
  LEFT JOIN LATERAL (
    SELECT f.inventory_category_id, f.inventory_category_name, f.misa_code_id
    FROM "__hss_misaamis_fe_product_categories" f
    WHERE lower(btrim(f.inventory_category_code)) = lower(btrim(c.inventory_item_category_code_list))
      AND (f.__status & 2) = 0
    ORDER BY COALESCE(f.inactive::text, 'fixture') = 'fixture'
    LIMIT 1
  ) f ON TRUE
  WHERE v.__id = uuid(@__id) AND (v.__status & 2) = 0
    AND COALESCE(trim(p.product_type), '') <> ''
  LIMIT 1
)
SELECT k.key, k.value
FROM m
CROSS JOIN LATERAL (VALUES
  ('fixture', m.code),
  ('fixture', m.name),
  ('fixture', m.id),
  ('fixture', m.misa_code)
) AS k(key, value)
UNION ALL
SELECT
  lower(s.key) AS key, s.value
FROM "__hss_sapov3_misa_profile_settings" s
WHERE s.area = 'fixture' AND s.category = 'fixture' AND (s.__status & 2) = 0
  AND NOT EXISTS (SELECT 1 FROM m)

-- fixture postgresql-304ee36c0b921e84ea88
SELECT to_char(p.modified_on::timestamptz, 'fixture') AS modified_on
FROM __hss_sapo_products p
WHERE p.modified_on IS NOT NULL
ORDER BY p.modified_on DESC
LIMIT 1;

-- fixture postgresql-31fd06229e9ccb4286c3
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id::text AS __destination_id
FROM "__hss_sapo_sales_orders" o
WHERE (
    GREATEST(COALESCE(NULLIF(btrim(o.total_shipping_price), '')::numeric, 0) - COALESCE(NULLIF(btrim(o.total_refunded_shipping), '')::numeric, 0), 0) = 0
    OR EXISTS (
      SELECT 1
      FROM "__hss_sapov3_misa_profile_settings" ps
      JOIN "__hss_misaa_products" m
        ON m.inventory_item_code = btrim(ps.value) AND (m.__status & 2) = 0
      WHERE ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
        AND (ps.__status & 2) = 0
    )
  )
  AND (
    GREATEST(COALESCE(NULLIF(btrim(o.current_cart_discount_amount), '')::numeric, NULLIF(btrim(o.cart_discount_amount), '')::numeric, 0), 0) = 0
    OR EXISTS (
      SELECT 1
      FROM "__hss_sapov3_misa_profile_settings" ps
      JOIN "__hss_misaa_products" m
        ON m.inventory_item_code = btrim(ps.value) AND (m.__status & 2) = 0
      WHERE ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
        AND (ps.__status & 2) = 0
    )
  )

-- fixture postgresql-422138764faeedc90683
SELECT
  wm.misa_stock_code          AS tf_misa_amis_stock_code,
  wm.misa_stock_id            AS tf_misa_amis_stock_id,
  w.stock_name                AS tf_misa_amis_stock_name,
  w.inventory_account         AS tf_misa_amis_inventory_account
FROM "__hss_sapo_sales_orders" d
LEFT JOIN "__hss_sapov3_misa_warehouse_mappings" wm
  ON wm.sapo_location_id::text = d.location_id::text
  AND (wm.__status & (2|4)) = 0
LEFT JOIN "__hss_misaa_warehouses" w
  ON w.stock_id::text = wm.misa_stock_id::text
WHERE d.__id = @__id
LIMIT 1

-- fixture postgresql-48408c6a5914bbc32753
SELECT
  o.__id AS __from_id,
  o.__id,
  COALESCE(dm.amis_account_object_id, cm.misa_account_object_id, mc.account_object_id, rc.account_object_id) AS __destination_id
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapov3_misa_default_customer_mappings" dm
  ON dm.sapo_order_source_name = o.source_name AND (dm.__status & (2|4)) = 0
LEFT JOIN "__hss_sapov3_misa_customer_mappings" cm
  ON cm.sapo_customer_id = o.customer_id AND (cm.__status & (2|4)) = 0
LEFT JOIN LATERAL (
  SELECT m.account_object_id
  FROM "__hss_misaa_customers" m
  WHERE m.account_object_code = 'fixture' || o.customer_id
    AND (m.__status & 2) = 0
  LIMIT 1
) mc ON true
LEFT JOIN LATERAL (
  SELECT m.account_object_id, m.account_object_code, m.account_object_name
  FROM "__hss_sapov3_misa_profile_settings" rs
  JOIN "__hss_misaa_customers" m
    ON m.account_object_code = btrim(rs.value)
    AND (m.__status & 2) = 0
  WHERE COALESCE(btrim(o.customer_id), '') = ''
    AND rs.area = 'fixture' AND rs.category = 'fixture' AND lower(rs.key) = 'fixture'
    AND (rs.__status & 2) = 0
  LIMIT 1
) rc ON true
WHERE COALESCE(dm.amis_account_object_id, cm.misa_account_object_id, mc.account_object_id, rc.account_object_id, '') <> ''

-- fixture postgresql-49334332566db0d8dc64
SELECT
  lm.sapo_lot_id AS tf_sapo_lot_id,
  lm.sapo_lot_number AS tf_sapo_lot_number
FROM __hss_misaa_lot_inventory_item_stocks v
LEFT JOIN __hss_sapov3_misa_product_lot_mappings lm
  ON v.inventory_item_id::text = lm.inventory_item_id::text
  AND v.lot_no::text = lm.misa_lot_number::text
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-4d6bdfec4dc97f7c9455
SELECT
  COALESCE((
    SELECT btrim(v.value)
    FROM "__hss_sapov3_misa_profile_settings" v
    WHERE v.area = 'fixture' AND v.category = 'fixture' AND lower(v.key) = 'fixture' AND (v.__status & 2) = 0
    LIMIT 1
  ), '') AS tf_default_tax_rate

-- fixture postgresql-4f8695666af9bfdc42e2
(SELECT COUNT(DISTINCT v.taxable) FROM __hss_sapo_product_variants v WHERE v.product_id = i.product_id AND v.taxable IS NOT NULL AND v.__status & 2 = 0)

-- fixture postgresql-500c48d5ebe8b1445fd0
SELECT ff.issued_on::text AS tf_voucher_date
FROM "**FixtureVariable1**" o
JOIN "**FixtureVariable2**" ff
  ON ff.order_id::text = o.id::text AND (ff.__status & 2) = 0
WHERE o.__id = @__id
  AND NULLIF(btrim(ff.issued_on::text), '') IS NOT NULL
  AND NULLIF(btrim(ff.cancelled_on::text), '') IS NULL
ORDER BY ff.issued_on::timestamptz DESC
LIMIT 1

-- fixture postgresql-50a729663abebc79652e
select to_char(now()::timestamptz, 'fixture')

-- fixture postgresql-50ca1918373189d86aa6
WITH fi AS (  -- fixture
  SELECT fi.sales_order_id::text AS order_id, fi.line_item_id::text AS line_item_id,
    lower(COALESCE(fi.fulfillment_status, '')) = 'fixture' AS is_fulfilled,
    COALESCE(NULLIF(btrim(fi.quantity::text), '')::numeric, 0) AS quantity
  FROM "**FixtureVariable1**" fi
  JOIN "**FixtureVariable2**" ff 
    ON ff.id::text = fi.fulfillment_id::text
    AND (ff.__status & 2) = 0 AND NULLIF(btrim(ff.cancelled_on::text), '') IS NULL
  WHERE (fi.__status & 2) = 0
)
SELECT o.__id AS __from_id, o.__id, o.id::text AS __destination_id
FROM "**FixtureVariable3**" o
WHERE lower(COALESCE(o.fulfillment_status, '')) = 'fixture'
  -- fixture
  AND NOT EXISTS (
    SELECT 1 FROM fi 
    WHERE fi.order_id = o.id::text AND NOT fi.is_fulfilled)
  -- fixture
  AND NOT EXISTS (
    SELECT 1 FROM "**FixtureVariable4**" li
    WHERE li.order_id::text = o.id::text AND (li.__status & 2) = 0 AND lower(COALESCE(li.deleted, '')) <> 'fixture'
      AND NULLIF(btrim(li.current_quantity), '')::numeric > (
        SELECT COALESCE(SUM(fi.quantity), 0) 
        FROM fi 
        WHERE fi.order_id = o.id::text AND fi.line_item_id = li.id::text)
  )

-- fixture postgresql-517296368a20fd7e6c86
SELECT
  lower(v.key) AS key,
  v.value
FROM "__hss_sapov3_misa_profile_settings" v
WHERE v.area = 'fixture' AND v.category = 'fixture' AND (v.__status & 2) = 0

-- fixture postgresql-51a6891af0093c62623d
SELECT
  p.name   AS tf_sapo_product_name,
  p.status AS tf_sapo_product_status,
  CASE
    WHEN COALESCE(v.title, '') IN ('', 'fixture') THEN p.name
    ELSE p.name || ' - ' || v.title
  END AS tf_item_name
FROM __hss_sapo_product_variants_misa_update v
LEFT JOIN __hss_sapo_products p
  ON p.product_id::text = v.product_id::text AND (p.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-53df308389e7a0f4e8bd
SELECT
  i.__id AS __from_id,
  i.__id,
  i.inventory_item_code::text AS __destination_id
FROM __hss_misaa_product_stocks i
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE EXISTS (
    SELECT 1
    FROM __hss_sapov3_misa_product_mapping_by_key pm
    WHERE pm.misa_mapping_value::text = i.inventory_item_code::text
      AND COALESCE(pm.sapo_inventory_item_id::text, '') <> ''
      AND (pm.__status & 2) = 0
  )
  OR (
    SELECT count(DISTINCT sv.inventory_item_id::text)
    FROM __hss_sapo_product_variants sv
    WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = i.inventory_item_code::text
      AND COALESCE(sv.inventory_item_id::text, '') <> ''
      AND (sv.__status & 2) = 0
  ) = 1

-- fixture postgresql-54f19987ce55a4d6a0c9
WITH m AS (
  SELECT btrim(c.inventory_account) AS inventory_account
  FROM "**FixtureVariable1**" v
  JOIN "**FixtureVariable2**" p
    ON p.product_id::text = v.product_id::text AND (p.__status & 2) = 0
  JOIN "**FixtureVariable3**" c
    ON lower(trim(c.sapo_product_type)) = lower(trim(p.product_type)) AND (c.__status & 2) = 0
  WHERE v.__id = uuid(@__id)
    AND (v.__status & 2) = 0
    AND COALESCE(trim(p.product_type), '') <> ''
    AND COALESCE(btrim(c.inventory_account), '') <> ''
  LIMIT 1
)
SELECT 'fixture' AS key, m.inventory_account AS value
FROM m
UNION ALL
SELECT
  lower(s.key) AS key,
  s.value
FROM "**FixtureVariable4**" s
WHERE s.area = 'fixture' AND s.category = 'fixture' AND (s.__status & 2) = 0
  AND NOT (lower(s.key) = 'fixture' AND EXISTS (SELECT 1 FROM m))

-- fixture postgresql-56d1c1ec555a0e1197ba
SELECT
  o.__id AS __from_id,
  wm.__id,
  wm.sapo_location_id AS __destination_id
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapov3_misa_warehouse_mappings" wm
  ON wm.sapo_location_id::text = o.location_id::text AND (wm.__status & (2|4)) = 0

-- fixture postgresql-5c74b2c7ab12c613ac14
UPDATE "__hss_sapo_event_schedule"
SET last_sent_at = @occurrence_at
WHERE __id = @row_id::uuid;

-- fixture postgresql-5ee0e8d1157b42aa8f9e
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id::text AS __destination_id
FROM "__hss_sapo_sales_orders" o
JOIN LATERAL (
  SELECT MAX(ff.issued_on::timestamptz) AS issued_on
  FROM "__hss_sapo_sales_order_fulfillments" ff
  WHERE ff.order_id::text = o.id::text
    AND (ff.__status & 2) = 0
    AND NULLIF(btrim(ff.issued_on::text), '') IS NOT NULL
) f ON true
WHERE (f.issued_on AT TIME ZONE 'fixture')::date >= DATE '2000-01-01'

-- fixture postgresql-5fd378a9e430c97715c8
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id::text AS __destination_id
FROM "**FixtureVariable1**" o
JOIN LATERAL (
  SELECT MAX(ff.issued_on::timestamptz) AS issued_on
  FROM "**FixtureVariable2**" ff
  WHERE ff.order_id::text = o.id::text
    AND (ff.__status & 2) = 0
    AND NULLIF(btrim(ff.issued_on::text), '') IS NOT NULL
) f ON true
WHERE (f.issued_on AT TIME ZONE 'fixture')::date >= DATE '**FixtureVariable3**'

-- fixture postgresql-62ecd32188acdadd33db
(SELECT COUNT(DISTINCT COALESCE(v.vat_rate, 'fixture')) FROM __hss_sapo_sales_order_items v WHERE v.product_id = i.product_id AND v.__status & 2 = 0)

-- fixture postgresql-64f5bb970ebff4dfcf95
SELECT
  COALESCE((
    SELECT SUM(COALESCE(NULLIF(btrim(s.quantity_balance), '')::numeric, 0))
    FROM __hss_misaa_product_stocks s
    WHERE s.inventory_item_id = pm.misa_inventory_item_id
      AND s.stock_id = wm.misa_stock_id
      AND (s.__status & 2) = 0
  ), 0) AS tf_misa_stock_quantity
FROM __hss_sapo_inventory_levels v
LEFT JOIN LATERAL (
  SELECT m.misa_inventory_item_id
  FROM __hss_sapov3_misa_product_mapping_by_key m
  WHERE m.sapo_inventory_item_id = v.inventory_item_id
    AND (m.__status & 2) = 0
  LIMIT 1
) pm ON true
LEFT JOIN LATERAL (
  SELECT w.misa_stock_id
  FROM __hss_sapov3_misa_warehouse_mappings w
  WHERE w.sapo_location_id = v.location_id
    AND (w.__status & (2|4)) = 0
  LIMIT 1
) wm ON true
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-6520e86d1d9698982791
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id::text AS __destination_id
FROM "**FixtureVariable1**" o
WHERE EXISTS (
    SELECT 1
    FROM "**FixtureVariable2**" ff
    WHERE ff.order_id::text = o.id::text
      AND (ff.__status & 2) = 0
      AND NULLIF(btrim(ff.cancelled_on::text), '') IS NULL
  )
  AND NOT EXISTS (
    SELECT 1
    FROM "**FixtureVariable2**" ff
    WHERE ff.order_id::text = o.id::text
      AND (ff.__status & 2) = 0
      AND NULLIF(btrim(ff.cancelled_on::text), '') IS NULL
      AND NULLIF(btrim(ff.issued_on::text), '') IS NULL
  )

-- fixture postgresql-6c3d9f2592ae491c11d1
SELECT to_char(p.modified_on::timestamptz, 'fixture') AS modified_on
FROM __hss_sapo_order_returns p
WHERE p.modified_on IS NOT NULL
ORDER BY p.modified_on DESC
LIMIT 1;

-- fixture postgresql-6f0a1dc4ebcdacfbf58e
SELECT sapo_product_id AS product_id
FROM "__hss_sapov3_misa_product_mapping_by_key"
WHERE misa_mapping_value = @misa_mapping_value
  AND (__status & 2) = 0
LIMIT 1

-- fixture postgresql-6f2d552aba927071f2a6
SELECT to_char(p.modified_on::timestamptz, 'fixture') AS modified_on
FROM __hss_sapo_sales_orders p
WHERE p.modified_on IS NOT NULL
ORDER BY p.modified_on DESC
LIMIT 1;

-- fixture postgresql-722d77bbe81539af305c
SELECT
  header.__id AS __from_id,
  header.__id,
  lot_date.inventory_item_id AS __destination_id
FROM __hss_sapo_lot_inventory_levels_header header
LEFT JOIN __hss_sapo_product_lot_dates lot_date
  ON header.inventory_item_id = lot_date.inventory_item_id

-- fixture postgresql-78a855a168493504d5a0
SELECT ff.issued_on::text AS tf_voucher_date
FROM "__hss_sapo_sales_orders" o
JOIN "__hss_sapo_sales_order_fulfillments" ff
  ON ff.order_id::text = o.id::text AND (ff.__status & 2) = 0
WHERE o.__id = @__id
  AND NULLIF(btrim(ff.issued_on::text), '') IS NOT NULL
  AND NULLIF(btrim(ff.cancelled_on::text), '') IS NULL
ORDER BY ff.issued_on::timestamptz DESC
LIMIT 1

-- fixture postgresql-78ff4df22694bc83acba
SELECT
  wm.sapo_location_id AS tf_sapo_location_id
FROM __hss_misaa_product_stocks v
LEFT JOIN __hss_sapov3_misa_warehouse_mappings wm
  ON v.stock_code::text = wm.misa_stock_code::text
  AND (wm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-7a3add4e074008556e1e
SELECT to_char(@begin :: timestamptz at time zone 'fixture', 'fixture');
SELECT to_char(
  greatest(
    to_timestamp(
      (extract(epoch from @begin :: timestamptz) + extract(epoch from @end :: timestamptz)) / 2
    ),
    @begin :: timestamptz + interval 'fixture'
  ) at time zone 'fixture',
  'fixture'
);
SELECT CASE WHEN (@end :: timestamptz - @begin :: timestamptz) <= interval 'fixture' THEN 'fixture' ELSE 'fixture' END;

-- fixture postgresql-7e685b652abdc69c153c
select exists(
  select 1
  from __hss_sapo_location_inventory_backfill
  where lower(id) = 'fixture' and (__status & 2) != 2
)::varchar as is_all

-- fixture postgresql-7f87cf19f1d02bb89841
SELECT
    uuid_generate_v4()                  AS ref_detail_id,
    p.inventory_item_code               AS inventory_item_code,
    p.inventory_item_id                 AS inventory_item_id,
    p.inventory_item_name               AS inventory_item_name,
    p.unit_id, p.unit_name,
    NULLIF(btrim(p.inventory_account::text), '') AS inventory_account,
    coalesce(NULLIF(btrim(ps.value), '')::numeric, 0) AS tax_rate,
    NULLIF(btrim(i.current_quantity), '')::numeric AS quantity,
    NULLIF(btrim(i.price), '')::numeric AS original_unit_price,
    NULLIF(btrim(i.discounted_unit_price), '')::numeric AS discounted_unit_price
FROM "__hss_sapo_sales_orders" s
LEFT JOIN "__hss_sapo_sales_order_items" i
    ON i.order_id = s.id
    AND (i.__status & 2) = 0
    AND lower(COALESCE(i.deleted, '')) <> 'fixture'
LEFT JOIN "__hss_sapo_product_variants" sv
    ON sv.id::text = i.variant_id::text AND (sv.__status & 2) = 0
LEFT JOIN "__hss_sapov3_misa_profile_settings" mf
    ON mf.area = 'fixture' AND mf.category = 'fixture' AND lower(mf.key) = 'fixture' AND (mf.__status & 2) = 0
LEFT JOIN LATERAL (
    SELECT m.inventory_item_id, m.inventory_item_code, m.inventory_item_name, m.unit_id, m.unit_name, m.inventory_account
    FROM "__hss_misaa_products" m
    WHERE m.inventory_item_code = CASE WHEN upper(COALESCE(mf.value, 'fixture')) = 'fixture' THEN btrim(sv.barcode) ELSE btrim(i.sku) END
      AND (m.__status & 2) = 0
    LIMIT 1
) p ON true
LEFT JOIN "__hss_sapov3_misa_profile_settings" ps
    ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE s.__id = @__id
  AND COALESCE(NULLIF(btrim(i.current_quantity), '')::numeric, 0) > 0

-- fixture postgresql-7fe5a49c84e971a8510d
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS updated_at
FROM __hss_misaamis_fe_sales_return_headers p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-80b7600be49cf605096f
SELECT sapo_product_id AS product_id,
       sapo_variant_id AS variant_id,
       sapo_inventory_item_id AS inventory_item_id
FROM "__hss_sapov3_misa_product_mapping_by_key"
WHERE misa_mapping_value = @misa_mapping_value
  AND (__status & 2) = 0
LIMIT 1

-- fixture postgresql-89facc3d6391434ffb10
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misaa_bank_accounts p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-8aeec6da907697af8270
select to_char(
  coalesce(last_pull::timestamptz, '2000-01-01'::timestamptz),
'fixture') as updated_at
from __hss_sapo_location_inventory_backfill
where lower(id) = 'fixture' and (__status & 2) != 2
limit 1

-- fixture postgresql-9152923f81c747dd31e8
SELECT
  v.__id AS __from_id,
  v.__id,
  v.id::text AS __destination_id
FROM __hss_sapo_product_variant_prices v
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE EXISTS (
    SELECT 1
    FROM __hss_sapov3_misa_product_mapping_by_key pm
    WHERE pm.sapo_variant_id::text = v.id::text AND (pm.__status & 2) = 0
  )
  -- fixture
  -- fixture
  OR (
    EXISTS (
      SELECT 1
      FROM __hss_misaa_products mi
      WHERE mi.inventory_item_code = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AND (mi.__status & 2) = 0
    )
    AND NOT EXISTS (
      SELECT 1
      FROM __hss_sapo_product_variants sv
      WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END
        AND sv.id::text <> v.id::text
        AND (sv.__status & 2) = 0
    )
  )

-- fixture postgresql-93aa2da25b5e43b68cad
SELECT
  COALESCE(dm.amis_account_object_id, cm.misa_account_object_id, mc.account_object_id, rc.account_object_id) AS tf_account_object_id,
  COALESCE(dm.amis_account_object_code, cm.misa_account_object_code, mc.account_object_code, rc.account_object_code) AS tf_account_object_code,
  COALESCE(dm.amis_account_object_name, mn.account_object_name, mc.account_object_name,
           NULLIF(TRIM(CONCAT(c.last_name, ' ', c.first_name)), ''), rc.account_object_name) AS tf_account_object_name
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapov3_misa_default_customer_mappings" dm
  ON dm.sapo_order_source_name = o.source_name AND (dm.__status & (2|4)) = 0
LEFT JOIN "__hss_sapov3_misa_customer_mappings" cm
  ON cm.sapo_customer_id = o.customer_id AND (cm.__status & (2|4)) = 0
LEFT JOIN LATERAL (
  SELECT m.account_object_id, m.account_object_code, m.account_object_name
  FROM "__hss_misaa_customers" m
  WHERE m.account_object_code = 'fixture' || o.customer_id
    AND (m.__status & 2) = 0
  LIMIT 1
) mc ON true
LEFT JOIN LATERAL (
  SELECT m.account_object_name
  FROM "__hss_misaa_customers" m
  WHERE m.account_object_id = cm.misa_account_object_id
    AND (m.__status & 2) = 0
  LIMIT 1
) mn ON true
LEFT JOIN LATERAL (
  SELECT m.account_object_id, m.account_object_code, m.account_object_name
  FROM "__hss_sapov3_misa_profile_settings" rs
  JOIN "__hss_misaa_customers" m
    ON m.account_object_code = btrim(rs.value)
    AND (m.__status & 2) = 0
  WHERE COALESCE(btrim(o.customer_id), '') = ''
    AND rs.area = 'fixture' AND rs.category = 'fixture' AND lower(rs.key) = 'fixture'
    AND (rs.__status & 2) = 0
  LIMIT 1
) rc ON true
LEFT JOIN "__hss_sapo_customers" c
  ON c.id = o.customer_id
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-94cd755753c2eae672f1
SELECT
  i.__id as __from_id,
  i.__id,
  wm.sapo_location_id as __destination_id
FROM __hss_misaa_lot_inventory_item_stocks i
LEFT JOIN __hss_sapov3_misa_warehouse_mappings wm
  ON i.stock_code = wm.misa_stock_code
WHERE (wm.__status & 2) = 0

-- fixture postgresql-995dfae92e8568dddf66
SELECT
  COALESCE(SUM(COALESCE(NULLIF(btrim(s.quantity_balance), '')::numeric, 0)), 0) AS tf_quantity
FROM __hss_misaa_lot_inventory_item_stocks v
JOIN __hss_misaa_lot_inventory_item_stocks s
  ON s.inventory_item_id = v.inventory_item_id
  AND s.stock_id = v.stock_id
  AND s.lot_no = v.lot_no
  AND (s.__status & 2) = 0
WHERE v.__id = uuid(@__id)

-- fixture postgresql-9a024e79d25df0c080a0
SELECT
  COALESCE(r.currency_code, 'fixture') AS tf_currency_code,
  COALESCE(r.rate_to_vnd, 1)       AS tf_exchange_rate
FROM "__hss_sapo_sales_orders" o
LEFT JOIN LATERAL (
  SELECT upper(btrim(c.currency_id)) AS currency_code,
         CASE WHEN lower(c.exchange_rate_operator) = 'fixture'
              THEN 1 / NULLIF(btrim(c.exchange_rate), '')::numeric
              ELSE NULLIF(btrim(c.exchange_rate), '')::numeric
         END AS rate_to_vnd
  FROM regexp_split_to_table(COALESCE(o.tags, ''), 'fixture') WITH ORDINALITY AS t(tag, pos)
  JOIN "__hss_misaamis_fe_currencies" c
    ON upper(btrim(c.currency_id)) = upper(btrim(t.tag))
    AND (c.__status & 2) = 0
    AND lower(COALESCE(c.inactive, 'fixture')) <> 'fixture'
    AND NULLIF(btrim(c.exchange_rate), '')::numeric > 0
  ORDER BY t.pos
  LIMIT 1
) r ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-9b0072867e2e2b616e46
SELECT
  i.__id as __from_id,
  i.__id,
  wm.sapo_location_id as __destination_id
FROM __hss_misaa_product_stocks i
LEFT JOIN __hss_sapov3_misa_warehouse_mappings wm
  ON i.stock_code = wm.misa_stock_code
WHERE (wm.__status & 2) = 0

-- fixture postgresql-9b6743813d2232c1cbf1
SELECT
  i.__id AS __from_id,
  i.__id,
  i.inventory_item_code::text AS __destination_id
FROM __hss_misaa_lot_inventory_item_stocks i
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE COALESCE(btrim(i.lot_no), '') <> ''
  AND (
  EXISTS (
      SELECT 1
      FROM __hss_sapov3_misa_product_mapping_by_key pm
      WHERE pm.misa_mapping_value::text = i.inventory_item_code::text
        AND COALESCE(pm.sapo_inventory_item_id::text, '') <> ''
        AND (pm.__status & 2) = 0
    )
    OR (
      SELECT count(DISTINCT sv.inventory_item_id::text)
      FROM __hss_sapo_product_variants sv
      WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = i.inventory_item_code::text
        AND COALESCE(sv.inventory_item_id::text, '') <> ''
        AND (sv.__status & 2) = 0
    ) = 1
  )

-- fixture postgresql-9ba17ea31b8959157379
SELECT
  i.__id AS __from_id,
  i.__id,
  wc.amis_warehouse_id::text AS __destination_id
FROM __hss_sapo_inventory_levels i
JOIN __hss_sapov3_misa_warehouse_mappings wm
  ON wm.sapo_location_id::text = i.location_id::text
  AND (wm.__status & (2|4)) = 0
JOIN __hss__warehouse_puller_configs wc
  ON wc.amis_warehouse_id::text = wm.misa_stock_id::text
  AND (wc.__status & 2) = 0
WHERE COALESCE(btrim(wc.last_pull_time::text), '') <> ''

-- fixture postgresql-9bce76931b130ca176c6
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id AS __destination_id
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapov3_misa_profile_settings" ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE EXISTS (
    SELECT 1
    FROM "__hss_sapo_sales_order_items" li
    WHERE li.order_id = o.id
      AND (li.__status & 2) = 0
      AND lower(COALESCE(li.deleted, '')) <> 'fixture'
      AND COALESCE(NULLIF(btrim(li.current_quantity), '')::numeric, 0) > 0
  )
  AND NOT EXISTS (
    SELECT 1
    FROM "__hss_sapo_sales_order_items" li
    LEFT JOIN "__hss_sapo_product_variants" sv
      ON sv.id = li.variant_id AND (sv.__status & 2) = 0
    WHERE li.order_id = o.id
      AND (li.__status & 2) = 0
      AND lower(COALESCE(li.deleted, '')) <> 'fixture'
      AND COALESCE(NULLIF(btrim(li.current_quantity), '')::numeric, 0) > 0
      AND NOT EXISTS (
        SELECT 1
        FROM "__hss_misaa_products" p
        WHERE p.inventory_item_code = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN btrim(sv.barcode) ELSE btrim(li.sku) END
          AND (p.__status & 2) = 0
      )
  )

-- fixture postgresql-9cf6fb62e24e38ea488f
SELECT
  COALESCE(SUM(COALESCE(NULLIF(btrim(s.quantity_balance), '')::numeric, 0)), 0) AS tf_quantity
FROM __hss_misaa_product_stocks v
JOIN __hss_misaa_product_stocks s
  ON s.inventory_item_id = v.inventory_item_id
  AND s.stock_id = v.stock_id
  AND (s.__status & 2) = 0
WHERE v.__id = uuid(@__id)

-- fixture postgresql-a0f55d55e29b651e6a15
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id::text AS __destination_id
FROM "__hss_sapo_sales_orders" o
WHERE EXISTS (
    SELECT 1
    FROM "__hss_sapo_sales_order_fulfillments" ff
    WHERE ff.order_id::text = o.id::text
      AND (ff.__status & 2) = 0
      AND NULLIF(btrim(ff.cancelled_on::text), '') IS NULL
  )
  AND NOT EXISTS (
    SELECT 1
    FROM "__hss_sapo_sales_order_fulfillments" ff
    WHERE ff.order_id::text = o.id::text
      AND (ff.__status & 2) = 0
      AND NULLIF(btrim(ff.cancelled_on::text), '') IS NULL
      AND NULLIF(btrim(ff.issued_on::text), '') IS NULL
  )

-- fixture postgresql-a0f9c6c6e904a6de9579
SELECT
  v.area,
  lower(v.key) AS key,
  v.value
FROM "__hss_sapov3_misa_profile_settings" v
WHERE v.area IN ('fixture', 'fixture') AND v.category = 'fixture' AND (v.__status & 2) = 0

-- fixture postgresql-a25b4e1dd45c9d8a645b
-- fixture
-- fixture
WITH matched AS (
  SELECT
    w.stock_id::text   AS misa_stock_id,
    w.stock_code::text AS misa_stock_code,
    w.stock_name::text AS misa_stock_name,
    l.code::text       AS sapo_location_code,
    l.id::text         AS sapo_location_id,
    COUNT(*) OVER (PARTITION BY w.stock_code) AS match_count
  FROM "__hss_misaa_warehouses" w
  JOIN "__hss_sapo_locations" l
    ON l.code = w.stock_code
  WHERE (w.__status & 2) = 0
    AND (l.__status & 2) = 0
    AND lower(l.status) = 'fixture'
    AND w.stock_code <> ''
)
SELECT misa_stock_id, misa_stock_code, misa_stock_name, sapo_location_code, sapo_location_id
FROM matched
WHERE match_count = 1;

-- fixture postgresql-a334f67d940e5362060f
WITH m AS (
  SELECT
    btrim(c.inventory_item_category_code_list) AS code,
    COALESCE(f.inventory_category_name, c.inventory_item_category_name_list) AS name,
    COALESCE(f.inventory_category_id::text, c.inventory_item_category_id_list) AS id,
    COALESCE(
      CASE WHEN COALESCE(btrim(f.misa_code_id::text, ';/ '), '') <> ''
        THEN ';/' || btrim(f.misa_code_id::text, ';/ ') || '/;'
      END,
      c.inventory_item_category_misa_code_list
    ) AS misa_code
  FROM "**FixtureVariable1**" v
  JOIN "**FixtureVariable2**" p
    ON p.product_id::text = v.product_id::text AND (p.__status & 2) = 0
  JOIN "**FixtureVariable3**" c
    ON lower(trim(c.sapo_product_type)) = lower(trim(p.product_type)) AND (c.__status & 2) = 0
  LEFT JOIN LATERAL (
    SELECT f.inventory_category_id, f.inventory_category_name, f.misa_code_id
    FROM "**FixtureVariable4**" f
    WHERE lower(btrim(f.inventory_category_code)) = lower(btrim(c.inventory_item_category_code_list))
      AND (f.__status & 2) = 0
    ORDER BY COALESCE(f.inactive::text, 'fixture') = 'fixture'
    LIMIT 1
  ) f ON TRUE
  WHERE v.__id = uuid(@__id) AND (v.__status & 2) = 0
    AND COALESCE(trim(p.product_type), '') <> ''
  LIMIT 1
)
SELECT k.key, k.value
FROM m
CROSS JOIN LATERAL (VALUES
  ('fixture', m.code),
  ('fixture', m.name),
  ('fixture', m.id),
  ('fixture', m.misa_code)
) AS k(key, value)
UNION ALL
SELECT
  lower(s.key) AS key, s.value
FROM "**FixtureVariable5**" s
WHERE s.area = 'fixture' AND s.category = 'fixture' AND (s.__status & 2) = 0
  AND NOT EXISTS (SELECT 1 FROM m)

-- fixture postgresql-ab31fdddba5093f0ffea
INSERT INTO event_catalog
  ("Id", "EventName", "Strategy", "DedupTtlSeconds", "IsEnabled", "DisableMode",
   "IsDeprecated", "CreatedAt", "UpdatedAt")
SELECT
  gen_random_uuid(),
  _.event_name,
  _.strategy,
  100000,
  true,
  'fixture',
  false,
  (extract(epoch from now()) * 1000)::bigint,
  (extract(epoch from now()) * 1000)::bigint
FROM "__hss_sapo_event_schedule" _
WHERE _.__status & (2|4) = 0
  AND _.event_name ~ 'fixture'
  AND _.strategy IN ('fixture', 'fixture')
  AND _.event_name NOT IN (
    'fixture', 'fixture', 'fixture',
    'fixture', 'fixture')
ON CONFLICT ("EventName") DO NOTHING;

-- fixture postgresql-ac3398a033d6104733fa
select id, @last_pull_time as last_pull
from __hss_sapo_location_inventory_backfill
where (__status & 2) != 2

-- fixture postgresql-b76937a73d8fee4f02e1
SELECT
  CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AS tf_sapo_mapping_value,
  COALESCE(pm.misa_inventory_item_id::text, '') AS tf_misa_inventory_item_id
FROM __hss_sapo_product_variants v
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON pm.sapo_variant_id::text = v.id::text AND (pm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-bf0296e4962cd1b3ef90
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misaa_warehouses p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-bf880e72da649c0b8d55
SELECT
  pm.misa_inventory_item_id AS tf_misa_inventory_item_id,
  pm.misa_mapping_value     AS tf_misa_inventory_item_code
FROM __hss_sapo_inventory_levels v
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON v.inventory_item_id::text = pm.sapo_inventory_item_id::text
  AND (pm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-c1678856c0d37d87d6d5
SELECT TRIM(BOTH 'fixture' FROM to_json(
  (date_trunc('fixture', now() AT TIME ZONE 'fixture') + interval '1' hour)
  AT TIME ZONE 'fixture'
)::varchar) AS tomorrow_10pm_gmt7

-- fixture postgresql-c5aa50320b1ec7a66cbb
WITH rules AS (
  SELECT
    _.__id                                   AS id,
    _.event_name,
    _.strategy,
    btrim(_.cron)                            AS cron,
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    (NULLIF(_.last_sent_at, '')::timestamptz AT TIME ZONE 'fixture') AS last_sent
  FROM "__hss_sapo_event_schedule" _
  WHERE _.__status & (2|4) = 0
    AND _.strategy IN ('fixture', 'fixture')
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    AND (_.rule_type IS NULL OR _.rule_type = '' OR _.rule_type = 'fixture')
    -- fixture
    -- fixture
    -- fixture
    AND btrim(_.cron) ~ 'fixture'
),
-- fixture
expanded AS MATERIALIZED (
  SELECT r.id, f.idx, v.n
  FROM rules r
  -- fixture
  -- fixture
  -- fixture
  CROSS JOIN LATERAL (VALUES
    (1, split_part(r.cron, ' ', 2), 0, 59),   -- fixture
    (2, split_part(r.cron, ' ', 3), 0, 23),   -- fixture
    (3, split_part(r.cron, ' ', 4), 1, 31),   -- fixture
    (4, split_part(r.cron, ' ', 5), 1, 12),   -- fixture
    (5, split_part(r.cron, ' ', 6), 1, 7)     -- fixture
  ) AS f(idx, spec, lo, hi)
  CROSS JOIN LATERAL unnest(string_to_array(f.spec, ',')) AS tok
  CROSS JOIN LATERAL (
    SELECT
      -- fixture
      -- fixture
      -- fixture
      CASE WHEN tok LIKE '*%' OR tok = 'fixture' THEN f.lo
           WHEN tok ~ 'fixture'           THEN split_part(split_part(tok, '/', 1), '-', 1)::int
           ELSE split_part(tok, '/', 1)::int END AS blo,
      CASE WHEN tok LIKE '*%' OR tok = 'fixture' THEN f.hi
           WHEN tok ~ 'fixture'           THEN split_part(split_part(tok, '/', 1), '-', 2)::int
           WHEN tok LIKE '%/%'             THEN f.hi
           ELSE split_part(tok, '/', 1)::int END AS bhi,
      GREATEST(COALESCE(NULLIF(split_part(tok, '/', 2), '')::int, 1), 1) AS stp
  ) b
  CROSS JOIN LATERAL generate_series(
    GREATEST(b.blo, f.lo), LEAST(b.bhi, f.hi), b.stp) AS v(n)
),
-- fixture
-- fixture
-- fixture
agg AS MATERIALIZED (
  SELECT
    id,
    array_agg(n) FILTER (WHERE idx = 1) AS mins,
    array_agg(n) FILTER (WHERE idx = 2) AS hours,
    array_agg(n) FILTER (WHERE idx = 3) AS doms,
    array_agg(n) FILTER (WHERE idx = 4) AS months,
    array_agg(n) FILTER (WHERE idx = 5) AS dows
  FROM expanded
  GROUP BY id
),
spec AS MATERIALIZED (
  SELECT
    r.*, a.mins, a.hours, a.doms, a.months, a.dows,
    split_part(r.cron, ' ', 4) IN ('*', 'fixture') AS dom_any,
    split_part(r.cron, ' ', 6) IN ('*', 'fixture') AS dow_any
  FROM rules r
  JOIN agg a ON a.id = r.id
)
SELECT
  s.id,
  s.event_name,
  s.strategy,
  to_char(max(ts), 'fixture') AS occurrence_at
FROM spec s
CROSS JOIN LATERAL generate_series(
  date_trunc('fixture', GREATEST(
    COALESCE(s.last_sent, timezone('fixture', now()) - interval 'fixture'),
    timezone('fixture', now()) - interval 'fixture')) + interval 'fixture',
  date_trunc('fixture', timezone('fixture', now())),
  interval 'fixture') AS ts
WHERE extract(minute from ts)::int = ANY(s.mins)
  AND extract(hour   from ts)::int = ANY(s.hours)
  AND extract(month  from ts)::int = ANY(s.months)
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  AND (
    (s.dom_any AND s.dow_any)
    OR (NOT s.dom_any AND extract(day from ts)::int = ANY(s.doms))
    OR (NOT s.dow_any AND (extract(dow from ts)::int + 1) = ANY(s.dows))
  )
GROUP BY s.id, s.event_name, s.strategy
-- fixture
-- fixture
-- fixture
ORDER BY occurrence_at
LIMIT 1;

-- fixture postgresql-c97ab340dd3d2c4c4bfc
WITH base AS (
  SELECT pv.product_id,
         pv.id AS variant_id,
         COALESCE(p.name, '')   AS title,
         COALESCE(pv.title, '') AS variant_title,
         (COALESCE(p.name, '') || ' ' || COALESCE(pv.title, '')) AS match_text
  FROM "__hss_sapo_product_variants" pv
  JOIN "__hss_sapo_products" p
    ON p.product_id = pv.product_id AND (p.__status & (2|4)) = 0
  WHERE (pv.__status & (2|4)) = 0
    AND pv.id IS NOT NULL AND pv.id <> ''
    AND pv.product_id IS NOT NULL AND pv.product_id <> ''
),
guessed AS (
  SELECT b.product_id, b.variant_id, b.title, b.variant_title,
         COALESCE((
           SELECT k.vat_rate
           FROM "__hss_sapo_vat_keywords" k
           WHERE (k.__status & (2|4)) = 0
             AND lower(k.enabled) = 'fixture'
             AND b.match_text ILIKE '%' || k.keyword || '%'
           ORDER BY (CASE WHEN k.priority ~ 'fixture' THEN k.priority::int ELSE 0 END) DESC,
                    length(k.keyword) DESC
           LIMIT 1
         ), '1') AS hexasync_compare
  FROM base b
),
sold AS (
  SELECT product_id, variant_id, sapo_vat_rate, source_line_item_id, source_updated_at
  FROM (
    SELECT oi.product_id,
           oi.variant_id,
           COALESCE(oi.vat_rate, '') AS sapo_vat_rate,
           oi.id AS source_line_item_id,
           oi.__updated_at AS source_updated_at,
           ROW_NUMBER() OVER (
             PARTITION BY oi.product_id, oi.variant_id
             ORDER BY oi.__updated_at DESC, oi.order_id DESC
           ) AS rn
    FROM "__hss_sapo_sales_order_items" oi
    WHERE (oi.__status & (2|4)) = 0
      AND oi.__updated_at > {{ if fixture_value }}
      AND oi.product_id IS NOT NULL AND oi.product_id <> ''
      AND oi.variant_id IS NOT NULL AND oi.variant_id <> ''
  ) r
  WHERE r.rn = 1
),
merged AS (
  SELECT g.product_id, g.variant_id, g.title, g.variant_title, g.hexasync_compare,
         s.sapo_vat_rate       AS new_rate,
         s.source_line_item_id AS new_id,
         s.source_updated_at   AS new_at,
         c.sapo_vat_rate       AS old_rate,
         c.source_line_item_id AS old_id,
         c.source_updated_at   AS old_at,
         c.title               AS old_title,
         c.variant_title       AS old_vtitle,
         c.is_confirmed        AS old_conf,
         c.note                AS old_note,
         (s.source_updated_at IS NOT NULL
          AND s.source_updated_at > COALESCE(NULLIF(c.source_updated_at, '')::int8, -1)) AS use_new
  FROM guessed g
  LEFT JOIN sold s
         ON s.product_id = g.product_id AND s.variant_id = g.variant_id
  LEFT JOIN "__hss_sapo_product_vat_compare" c
         ON c.product_id = g.product_id AND c.variant_id = g.variant_id
        AND (c.__status & (2|4)) = 0
)
SELECT product_id, variant_id, title, variant_title, hexasync_compare,
       CASE WHEN use_new THEN new_rate     ELSE COALESCE(old_rate, '') END AS sapo_vat_rate,
       CASE WHEN use_new THEN new_id::text  ELSE COALESCE(old_id, '')  END AS source_line_item_id,
       CASE WHEN use_new THEN new_at::text  ELSE COALESCE(old_at, '')  END AS source_updated_at,
       CASE WHEN old_title = title AND COALESCE(old_vtitle, '') = COALESCE(variant_title, '')
            THEN COALESCE(old_conf, '') ELSE '' END AS is_confirmed,
       CASE WHEN old_title = title AND COALESCE(old_vtitle, '') = COALESCE(variant_title, '')
            THEN COALESCE(old_note, '') ELSE '' END AS note,
       CASE WHEN COALESCE(CASE WHEN use_new THEN new_id ELSE old_id END, '') <> ''
            THEN 'fixture' ELSE 'fixture' END AS compare_status
FROM merged

-- fixture postgresql-caeb458eb2812202632e
{{ fixture_value }}
SELECT product_id, sku, barcode
FROM "__hss_sapo_product_variants"
WHERE {{ fixture_value }} = @misa_mapping_value
LIMIT 1

-- fixture postgresql-cdca65a22b61ea95371d
select r.id        as id,
       b.last_pull as last_pull
from __hss_sapo_location_inventory_backfill_reference r
left join __hss_sapo_location_inventory_backfill b
       on b.id = r.id
where (r.__status & 2) != 2

-- fixture postgresql-ce17f351470aaf4d0b06
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misaa_customers p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-cf2c13e2d8fd6836f5e0
WITH ratios AS (
  SELECT
    _.__id                       AS id,
    _.event_name,
    _.strategy,
    _.metric_id,
    _.facet,
    _.state,
    _.threshold::numeric         AS fire_at,
    _.rearm_threshold::numeric   AS rearm_at,
    (SELECT m.total FROM __hx_metrics_summary m
      WHERE m.metric_id = _.metric_id::uuid
        AND m.facet_key = _.facet)                       AS bad,
    (SELECT sum(m.total) FROM __hx_metrics_summary m
      WHERE m.metric_id = _.metric_id::uuid)             AS denom
  FROM "__hss_sapo_event_schedule" _
  WHERE _.__status & (2|4) = 0
    AND _.rule_type = 'fixture'
    AND _.strategy IN ('fixture', 'fixture')
    -- fixture
    AND _.metric_id ~ 'fixture'
    AND _.threshold ~ 'fixture'
    AND _.rearm_threshold ~ 'fixture'
),
-- fixture
-- fixture
rearmed AS (
  UPDATE "__hss_sapo_event_schedule" t
  SET state = 'fixture'
  FROM ratios r
  WHERE t.__id = r.id
    AND r.state = 'fixture'
    AND r.denom > 0
    AND (r.bad / r.denom) < r.rearm_at
  RETURNING t.__id
)
-- fixture
UPDATE "__hss_sapo_event_schedule" t
SET state = 'fixture'
FROM ratios r
WHERE t.__id = r.id
  AND r.state <> 'fixture'
  AND r.denom > 0
  AND (r.bad / r.denom) > r.fire_at
  AND NOT EXISTS (SELECT 1 FROM rearmed x WHERE x.__id = r.id)
RETURNING
  r.id, r.event_name, r.strategy, r.metric_id, r.facet,
  to_char(r.fire_at, 'fixture') AS threshold,
  to_char(timezone('fixture', now()), 'fixture') AS crossed_at;

-- fixture postgresql-d2bde71a544d3a542da3
select loc.id as id,
       case when loc.code is null then loc.name else loc.code end as name
from __hss_sapo_locations loc
where (loc.__status & 2) != 2

-- fixture postgresql-d417b011f7fdd3a90180
select header.id as id,
       case when loc.code is null then loc.name else loc.code end as name,
       to_char(
         coalesce(header.last_pull::timestamptz, '2000-01-01'::timestamptz),
       'fixture') as updated_at
from __hss_sapo_location_inventory_backfill header
left join __hss_sapo_locations loc on loc.id = header.id
where (header.__status & 2) != 2
order by updated_at

-- fixture postgresql-d692399e6c63a11fb9e9
SELECT
  v.__id AS __from_id,
  v.__id,
  v.id AS __destination_id
FROM __hss_sapo_product_variants v
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE COALESCE(btrim(CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END), '') <> ''

-- fixture postgresql-d6e3519fa74c34be4337
WITH m AS (
  SELECT btrim(c.inventory_account) AS inventory_account
  FROM "__hss_sapo_product_variants" v
  JOIN "__hss_sapo_products" p
    ON p.product_id::text = v.product_id::text AND (p.__status & 2) = 0
  JOIN "__hss_sapov3_misa_product_category_mappings" c
    ON lower(trim(c.sapo_product_type)) = lower(trim(p.product_type)) AND (c.__status & 2) = 0
  WHERE v.__id = uuid(@__id)
    AND (v.__status & 2) = 0
    AND COALESCE(trim(p.product_type), '') <> ''
    AND COALESCE(btrim(c.inventory_account), '') <> ''
  LIMIT 1
)
SELECT 'fixture' AS key, m.inventory_account AS value
FROM m
UNION ALL
SELECT
  lower(s.key) AS key,
  s.value
FROM "__hss_sapov3_misa_profile_settings" s
WHERE s.area = 'fixture' AND s.category = 'fixture' AND (s.__status & 2) = 0
  AND NOT (lower(s.key) = 'fixture' AND EXISTS (SELECT 1 FROM m))

-- fixture postgresql-dab196402e17f2b77908
SELECT
  COALESCE(concat_ws(', ',
    NULLIF(btrim(a.address1), ''),
    NULLIF(btrim(a.ward), ''),
    NULLIF(btrim(a.district), ''),
    NULLIF(btrim(a.province), '')
  ), '') AS tf_address,
  COALESCE(a.ward, '') AS tf_ward,
  COALESCE(a.district, '') AS tf_district,
  COALESCE(a.province, '') AS tf_province
FROM __hss_sapo_customers c
LEFT JOIN LATERAL (
  SELECT ca.*
  FROM __hss_sapo_customer_addresses ca
  WHERE ca.customer_id::text = c.id::text AND (ca.__status & 2) = 0
  ORDER BY (lower(COALESCE(ca.is_default::text, 'fixture')) = 'fixture') DESC, ca.id
  LIMIT 1
) a ON true
WHERE c.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-dd29a0f88813f69dbd3f
select id, case when code is null then name else code end as name
from __hss_sapo_locations

-- fixture postgresql-ddab17727d29fa5cafe4
SELECT to_char(modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misaa_products
WHERE modified_date IS NOT NULL
ORDER BY modified_date DESC
LIMIT 1;

-- fixture postgresql-e8d65d6fbf035196d62f
SELECT
  COALESCE(pm.misa_inventory_item_id::text, mi.inventory_item_id::text, '') AS tf_misa_inventory_item_id,
  COALESCE(pm.misa_mapping_value, mi.inventory_item_code, '') AS tf_misa_inventory_item_code
FROM __hss_sapo_product_variant_prices v
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON pm.sapo_variant_id::text = v.id::text AND (pm.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.inventory_item_id, m.inventory_item_code
  FROM __hss_misaa_products m
  WHERE m.inventory_item_code = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AND (m.__status & 2) = 0
    AND NOT EXISTS (
      SELECT 1
      FROM __hss_sapo_product_variants sv
      WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END
        AND sv.id::text <> v.id::text
        AND (sv.__status & 2) = 0
    )
  LIMIT 1
) mi ON true
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-ea3d6100f4d2babb1c6e
select coalesce(max(nullif(source_updated_at, '')::int8), 0)::text as cursor
from "__hss_sapo_product_vat_compare"
where (__status & (2|4)) = 0

-- fixture postgresql-eae9d72470f00a24f63e
SELECT (
  (
    EXTRACT(hour FROM (now() AT TIME ZONE 'fixture')) >= 22
    OR EXTRACT(hour FROM (now() AT TIME ZONE 'fixture')) < 2
  )
  AND now() > @next_full_pull::timestamptz
)::varchar AS can_full_pull

-- fixture postgresql-ef57537480928ebcf579
SELECT
  v.__id AS __from_id,
  v.__id,
  v.id::text AS __destination_id
FROM __hss_sapo_product_variants_misa_update v
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE EXISTS (
    SELECT 1
    FROM __hss_sapov3_misa_product_mapping_by_key pm
    WHERE pm.sapo_variant_id::text = v.id::text AND (pm.__status & 2) = 0
  )
  -- fixture
  -- fixture
  OR (
    EXISTS (
      SELECT 1
      FROM __hss_misaa_products mi
      WHERE mi.inventory_item_code = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AND (mi.__status & 2) = 0
    )
    AND NOT EXISTS (
      SELECT 1
      FROM __hss_sapo_product_variants sv
      WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END
        AND sv.id::text <> v.id::text
        AND (sv.__status & 2) = 0
    )
  )

-- fixture postgresql-efeac7cc39d5684914c4
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS updated_at
FROM __hss_misaamis_fe_invoice_headers p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-f3dbfb076b6cc9b0f2df
SELECT to_char(p.modified_on::timestamptz, 'fixture') AS modified_on
FROM __hss_sapo_shipments p
WHERE p.modified_on IS NOT NULL
ORDER BY p.modified_on DESC
LIMIT 1;

-- fixture postgresql-f8b9c07d8b8c916479cb
SELECT
  GREATEST(COALESCE(NULLIF(btrim(o.total_shipping_price), '')::numeric, 0) - COALESCE(NULLIF(btrim(o.total_refunded_shipping), '')::numeric, 0), 0) AS tf_shipping_amount,
  COALESCE(p.inventory_item_id::text, '')   AS tf_shipping_item_id,
  COALESCE(p.inventory_item_code::text, '') AS tf_shipping_item_code,
  COALESCE(p.inventory_item_name::text, '') AS tf_shipping_item_name,
  COALESCE(p.unit_id::text, '')             AS tf_shipping_unit_id,
  COALESCE(p.unit_name::text, '')           AS tf_shipping_unit_name,
  COALESCE(p.cogs_account::text, '')        AS tf_shipping_cogs_account,
  COALESCE(p.inventory_account::text, '')   AS tf_shipping_inventory_account,
  COALESCE(p.discount_account::text, '')    AS tf_shipping_discount_account,
  COALESCE(p.sale_account::text, '')        AS tf_shipping_sale_account
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapov3_misa_profile_settings" ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
  AND (ps.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.*
  FROM "__hss_misaa_products" m
  WHERE m.inventory_item_code = btrim(ps.value)
    AND (m.__status & 2) = 0
  LIMIT 1
) p ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-f96ea5c7f7114fea605e
SELECT
  COALESCE(
    NULLIF(btrim(sa.shipping_address_full_address), ''),
    NULLIF(concat_ws(', ',
      NULLIF(btrim(sa.shipping_address_address1), ''),
      NULLIF(btrim(sa.shipping_address_address2), ''),
      NULLIF(btrim(sa.shipping_address_ward), ''),
      NULLIF(btrim(sa.shipping_address_district), ''),
      NULLIF(btrim(sa.shipping_address_city), '')
    ), ''),
    NULLIF(concat_ws(', ',
      NULLIF(btrim(ca.address1), ''),
      NULLIF(btrim(ca.ward), ''),
      NULLIF(btrim(ca.district), ''),
      NULLIF(btrim(ca.province), '')
    ), ''),
    ''
  ) AS tf_address
FROM "__hss_sapo_sales_orders" o
LEFT JOIN LATERAL (
  SELECT s.shipping_address_full_address, s.shipping_address_address1, s.shipping_address_address2,
         s.shipping_address_ward, s.shipping_address_district, s.shipping_address_city
  FROM "__hss_sapo_sales_order_addresses" s
  WHERE s.order_id::text = o.id::text AND (s.__status & 2) = 0
  LIMIT 1
) sa ON true
LEFT JOIN LATERAL (
  SELECT c.*
  FROM "__hss_sapo_customer_addresses" c
  WHERE c.customer_id::text = o.customer_id::text AND (c.__status & 2) = 0
  ORDER BY (lower(COALESCE(c.is_default::text, 'fixture')) = 'fixture') DESC, c.id
  LIMIT 1
) ca ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-fa6c586fd53b903484ca
SELECT
  u.unit_id   AS tf_misa_unit_id,
  u.unit_name AS tf_misa_unit_name
FROM __hss_sapov3_misa_profile_settings ps
JOIN __hss_misaamis_fe_units u
  ON lower(btrim(u.unit_name)) = lower(btrim(ps.value))
  AND (u.__status & 2) = 0
  AND lower(COALESCE(u.inactive::text, 'fixture')) = 'fixture'
WHERE ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
  AND (ps.__status & 2) = 0
LIMIT 1

-- fixture postgresql-fe3c136371e7becc6304
SELECT
  i.__id as __from_id,
  i.__id,
  wm.misa_stock_id as __destination_id
FROM __hss_sapo_inventory_levels i
LEFT JOIN __hss_sapov3_misa_warehouse_mappings wm
  ON i.location_id::text = wm.sapo_location_id::text
WHERE (wm.__status & 2) = 0

