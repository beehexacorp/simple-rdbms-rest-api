-- fixture postgresql-0c0f11a5a18ddcacc432
SELECT
  i.__id as __from_id,
  i.__id,
  wm.misa_stock_id as __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** wm
  ON i.location_id::text = wm.sapo_location_id::text
WHERE (wm.__status & 2) = 0

-- fixture postgresql-167be04b5ebc516d6cf4
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id::text AS __destination_id
FROM "__hss_sapo_sales_orders" o
WHERE lower(COALESCE(o.fulfillment_status, '')) = 'fixture'

-- fixture postgresql-24de1cfa2b4fadea51ce
SELECT
  u.unit_id   AS tf_misa_unit_id,
  u.unit_name AS tf_misa_unit_name
FROM **FixtureVariable1** ps
JOIN **FixtureVariable2** u
  ON lower(btrim(u.unit_name)) = lower(btrim(ps.value))
  AND (u.__status & 2) = 0
  AND lower(COALESCE(u.inactive::text, 'fixture')) = 'fixture'
WHERE ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
  AND (ps.__status & 2) = 0
LIMIT 1

-- fixture postgresql-2734453e58d8a1df301e
SELECT
  wm.misa_stock_code          AS tf_misa_amis_stock_code,
  wm.misa_stock_id            AS tf_misa_amis_stock_id,
  w.stock_name                AS tf_misa_amis_stock_name,
  w.inventory_account         AS tf_misa_amis_inventory_account
FROM "**FixtureVariable1**" d
LEFT JOIN "**FixtureVariable2**" wm
  ON wm.sapo_location_id::text = d.location_id::text
  AND (wm.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable3**" w
  ON w.stock_id::text = wm.misa_stock_id::text
WHERE d.__id = @__id
LIMIT 1

-- fixture postgresql-2a5b34cc6962609a55c1
SELECT
  COALESCE(SUM(COALESCE(NULLIF(btrim(s.quantity_balance), '')::numeric, 0)), 0) AS tf_quantity
FROM **FixtureVariable1** v
JOIN **FixtureVariable1** s
  ON s.inventory_item_id = v.inventory_item_id
  AND s.stock_id = v.stock_id
  AND (s.__status & 2) = 0
WHERE v.__id = uuid(@__id)

-- fixture postgresql-36a4de6db6ffda4334ce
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
  FROM "**FixtureVariable1**" w
  JOIN "**FixtureVariable2**" l
    ON l.code = w.stock_code
  WHERE (w.__status & 2) = 0
    AND (l.__status & 2) = 0
    AND lower(l.status) = 'fixture'
    AND w.stock_code <> ''
)
SELECT misa_stock_id, misa_stock_code, misa_stock_name, sapo_location_code, sapo_location_id
FROM matched
WHERE match_count = 1;

-- fixture postgresql-3773023f3e7af1429ddf
SELECT sapo_product_id AS product_id
FROM "**FixtureVariable1**"
WHERE misa_mapping_value = @misa_mapping_value
  AND (__status & 2) = 0
LIMIT 1

-- fixture postgresql-3c04bd9ec6507e6422d6
SELECT
  i.__id AS __from_id,
  i.__id,
  i.inventory_item_code::text AS __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE COALESCE(btrim(i.lot_no), '') <> ''
  AND (
  EXISTS (
      SELECT 1
      FROM **FixtureVariable3** pm
      WHERE pm.misa_mapping_value::text = i.inventory_item_code::text
        AND COALESCE(pm.sapo_inventory_item_id::text, '') <> ''
        AND (pm.__status & 2) = 0
    )
    OR (
      SELECT count(DISTINCT sv.inventory_item_id::text)
      FROM **FixtureVariable4** sv
      WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = i.inventory_item_code::text
        AND COALESCE(sv.inventory_item_id::text, '') <> ''
        AND (sv.__status & 2) = 0
    ) = 1
  )

-- fixture postgresql-4277f9f96cef172ea596
SELECT
  o.__id AS __from_id,
  wm.__id,
  wm.sapo_location_id AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" wm
  ON wm.sapo_location_id::text = o.location_id::text AND (wm.__status & (2|4)) = 0

-- fixture postgresql-4396bb19aca711d06243
SELECT
  lm.sapo_lot_id AS tf_sapo_lot_id,
  lm.sapo_lot_number AS tf_sapo_lot_number
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** lm
  ON v.inventory_item_id::text = lm.inventory_item_id::text
  AND v.lot_no::text = lm.misa_lot_number::text
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-45290acd64261f359545
SELECT
  COALESCE(r.currency_code, 'fixture') AS tf_currency_code,
  COALESCE(r.rate_to_vnd, 1)       AS tf_exchange_rate
FROM "**FixtureVariable1**" o
LEFT JOIN LATERAL (
  SELECT upper(btrim(c.currency_id)) AS currency_code,
         CASE WHEN lower(c.exchange_rate_operator) = 'fixture'
              THEN 1 / NULLIF(btrim(c.exchange_rate), '')::numeric
              ELSE NULLIF(btrim(c.exchange_rate), '')::numeric
         END AS rate_to_vnd
  FROM regexp_split_to_table(COALESCE(o.tags, ''), 'fixture') WITH ORDINALITY AS t(tag, pos)
  JOIN "**FixtureVariable2**" c
    ON upper(btrim(c.currency_id)) = upper(btrim(t.tag))
    AND (c.__status & 2) = 0
    AND lower(COALESCE(c.inactive, 'fixture')) <> 'fixture'
    AND NULLIF(btrim(c.exchange_rate), '')::numeric > 0
  ORDER BY t.pos
  LIMIT 1
) r ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-45f286c0ac482afc6ceb
SELECT
  wm.misa_stock_code   AS tf_misa_stock_code,
  wm.misa_stock_id     AS tf_misa_stock_id,
  w.inventory_account  AS tf_misa_inventory_account
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** wm
  ON v.location_id::text = wm.sapo_location_id::text
  AND (wm.__status & (2|4)) = 0
LEFT JOIN **FixtureVariable3** w
  ON w.stock_id::text = wm.misa_stock_id::text
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-493441387bb2f058e38b
SELECT
  CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AS tf_sapo_mapping_value,
  COALESCE(pm.misa_inventory_item_id::text, mi.inventory_item_id::text, '') AS tf_misa_inventory_item_id,
  COALESCE(pm.misa_mapping_value, mi.inventory_item_code, '') AS tf_misa_inventory_item_code
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN **FixtureVariable3** pm
  ON pm.sapo_variant_id::text = v.id::text AND (pm.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.inventory_item_id, m.inventory_item_code
  FROM **FixtureVariable4** m
  WHERE m.inventory_item_code = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AND (m.__status & 2) = 0
    AND NOT EXISTS (
      SELECT 1
      FROM **FixtureVariable5** sv
      WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END
        AND sv.id::text <> v.id::text
        AND (sv.__status & 2) = 0
    )
  LIMIT 1
) mi ON true
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-4fe522b744325c47d664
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
FROM **FixtureVariable1** c
LEFT JOIN LATERAL (
  SELECT ca.*
  FROM **FixtureVariable2** ca
  WHERE ca.customer_id::text = c.id::text AND (ca.__status & 2) = 0
  ORDER BY (lower(COALESCE(ca.is_default::text, 'fixture')) = 'fixture') DESC, ca.id
  LIMIT 1
) a ON true
WHERE c.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-5b34c3665920f598a526
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id::text AS __destination_id
FROM "**FixtureVariable1**" o
WHERE (
    GREATEST(COALESCE(NULLIF(btrim(o.total_shipping_price), '')::numeric, 0) - COALESCE(NULLIF(btrim(o.total_refunded_shipping), '')::numeric, 0), 0) = 0
    OR EXISTS (
      SELECT 1
      FROM "**FixtureVariable2**" ps
      JOIN "**FixtureVariable3**" m
        ON m.inventory_item_code = btrim(ps.value) AND (m.__status & 2) = 0
      WHERE ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
        AND (ps.__status & 2) = 0
    )
  )
  AND (
    GREATEST(COALESCE(NULLIF(btrim(o.current_cart_discount_amount), '')::numeric, NULLIF(btrim(o.cart_discount_amount), '')::numeric, 0), 0) = 0
    OR EXISTS (
      SELECT 1
      FROM "**FixtureVariable2**" ps
      JOIN "**FixtureVariable3**" m
        ON m.inventory_item_code = btrim(ps.value) AND (m.__status & 2) = 0
      WHERE ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
        AND (ps.__status & 2) = 0
    )
  )

-- fixture postgresql-637a73c43da9d0fbebfc
SELECT
  v.__id AS __from_id,
  v.__id,
  v.id AS __destination_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE COALESCE(btrim(CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END), '') <> ''

-- fixture postgresql-6a9731d5cfa4c29bc532
SELECT
  i.__id as __from_id,
  i.__id,
  pm.misa_inventory_item_id as __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** pm
  ON i.inventory_item_id::text = pm.sapo_inventory_item_id::text
WHERE (pm.__status & 2) = 0

-- fixture postgresql-6f71b07e47ba4abc536e
SELECT
  COALESCE(f.modified_on::text, o.created_on::text) AS tf_voucher_date
FROM "__hss_sapo_sales_orders" o
LEFT JOIN LATERAL (
  SELECT ff.modified_on
  FROM "__hss_sapo_sales_order_fulfillments" ff
  WHERE ff.order_id::text = o.id::text
    AND (ff.__status & 2) = 0
    AND NULLIF(btrim(ff.modified_on::text), '') IS NOT NULL
  ORDER BY ff.modified_on::timestamptz DESC
  LIMIT 1
) f ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-6fb31e79ddc06d80998a
SELECT
  e.account_object_id   AS tf_employee_id,
  e.account_object_code AS tf_employee_code,
  e.account_object_name AS tf_employee_name
FROM "**FixtureVariable1**" ps
LEFT JOIN "**FixtureVariable2**" e
  ON e.account_object_code::text = ps.value::text
WHERE ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LIMIT 1

-- fixture postgresql-7254f06b42e7798c37c6
SELECT
  COALESCE((
    SELECT SUM(COALESCE(NULLIF(btrim(s.quantity_balance), '')::numeric, 0))
    FROM **FixtureVariable1** s
    WHERE s.inventory_item_id = pm.misa_inventory_item_id
      AND s.stock_id = wm.misa_stock_id
      AND (s.__status & 2) = 0
  ), 0) AS tf_misa_stock_quantity
FROM **FixtureVariable2** v
LEFT JOIN LATERAL (
  SELECT m.misa_inventory_item_id
  FROM **FixtureVariable3** m
  WHERE m.sapo_inventory_item_id = v.inventory_item_id
    AND (m.__status & 2) = 0
  LIMIT 1
) pm ON true
LEFT JOIN LATERAL (
  SELECT w.misa_stock_id
  FROM **FixtureVariable4** w
  WHERE w.sapo_location_id = v.location_id
    AND (w.__status & (2|4)) = 0
  LIMIT 1
) wm ON true
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-7c44c937040d20854ccb
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE EXISTS (
    SELECT 1
    FROM "**FixtureVariable3**" li
    WHERE li.order_id = o.id
      AND (li.__status & 2) = 0
      AND lower(COALESCE(li.deleted, '')) <> 'fixture'
      AND COALESCE(NULLIF(btrim(li.current_quantity), '')::numeric, 0) > 0
  )
  AND NOT EXISTS (
    SELECT 1
    FROM "**FixtureVariable3**" li
    LEFT JOIN "**FixtureVariable4**" sv
      ON sv.id = li.variant_id AND (sv.__status & 2) = 0
    WHERE li.order_id = o.id
      AND (li.__status & 2) = 0
      AND lower(COALESCE(li.deleted, '')) <> 'fixture'
      AND COALESCE(NULLIF(btrim(li.current_quantity), '')::numeric, 0) > 0
      AND NOT EXISTS (
        SELECT 1
        FROM "**FixtureVariable5**" p
        WHERE p.inventory_item_code = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN btrim(sv.barcode) ELSE btrim(li.sku) END
          AND (p.__status & 2) = 0
      )
  )

-- fixture postgresql-820cad9b86135ba6d7b7
SELECT
  i.__id AS __from_id,
  i.__id,
  wc.amis_warehouse_id::text AS __destination_id
FROM **FixtureVariable1** i
JOIN **FixtureVariable2** wm
  ON wm.sapo_location_id::text = i.location_id::text
  AND (wm.__status & (2|4)) = 0
JOIN **FixtureVariable3** wc
  ON wc.amis_warehouse_id::text = wm.misa_stock_id::text
  AND (wc.__status & 2) = 0
WHERE COALESCE(btrim(wc.last_pull_time::text), '') <> ''

-- fixture postgresql-826103c3b10d29c92db8
SELECT
  COALESCE(f.modified_on::text, o.created_on::text) AS tf_voucher_date
FROM "**FixtureVariable1**" o
LEFT JOIN LATERAL (
  SELECT ff.modified_on
  FROM "**FixtureVariable2**" ff
  WHERE ff.order_id::text = o.id::text
    AND (ff.__status & 2) = 0
    AND NULLIF(btrim(ff.modified_on::text), '') IS NOT NULL
  ORDER BY ff.modified_on::timestamptz DESC
  LIMIT 1
) f ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-86ad60d6bae7c658e03f
SELECT
  CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AS tf_sapo_mapping_value,
  COALESCE(pm.misa_inventory_item_id::text, '') AS tf_misa_inventory_item_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN **FixtureVariable3** pm
  ON pm.sapo_variant_id::text = v.id::text AND (pm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-9402a2cc076e835f0ff2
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
FROM "**FixtureVariable1**" o
LEFT JOIN LATERAL (
  SELECT s.shipping_address_full_address, s.shipping_address_address1, s.shipping_address_address2,
         s.shipping_address_ward, s.shipping_address_district, s.shipping_address_city
  FROM "**FixtureVariable2**" s
  WHERE s.order_id::text = o.id::text AND (s.__status & 2) = 0
  LIMIT 1
) sa ON true
LEFT JOIN LATERAL (
  SELECT c.*
  FROM "**FixtureVariable3**" c
  WHERE c.customer_id::text = o.customer_id::text AND (c.__status & 2) = 0
  ORDER BY (lower(COALESCE(c.is_default::text, 'fixture')) = 'fixture') DESC, c.id
  LIMIT 1
) ca ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-9536c01f76357031e590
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
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
  AND (ps.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.*
  FROM "**FixtureVariable3**" m
  WHERE m.inventory_item_code = btrim(ps.value)
    AND (m.__status & 2) = 0
  LIMIT 1
) p ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-98b582076c43a5f1791d
SELECT
  i.__id AS __from_id,
  i.__id,
  i.inventory_item_code::text AS __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE EXISTS (
    SELECT 1
    FROM **FixtureVariable3** pm
    WHERE pm.misa_mapping_value::text = i.inventory_item_code::text
      AND COALESCE(pm.sapo_inventory_item_id::text, '') <> ''
      AND (pm.__status & 2) = 0
  )
  OR (
    SELECT count(DISTINCT sv.inventory_item_id::text)
    FROM **FixtureVariable4** sv
    WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = i.inventory_item_code::text
      AND COALESCE(sv.inventory_item_id::text, '') <> ''
      AND (sv.__status & 2) = 0
  ) = 1

-- fixture postgresql-9a6365395aacd7e5032c
SELECT
  lower(v.key) AS key,
  v.value
FROM "**FixtureVariable1**" v
WHERE v.area = 'fixture' AND v.category = 'fixture' AND (v.__status & 2) = 0

-- fixture postgresql-a35d2fe47e4b7e416ffc
SELECT
  o.__id AS __from_id,
  o.__id,
  o.id::text AS __destination_id
FROM "**FixtureVariable1**" o
WHERE lower(COALESCE(o.fulfillment_status, '')) = 'fixture'

-- fixture postgresql-ac465e5042d13e3c5862
SELECT
  COALESCE((
    SELECT btrim(v.value)
    FROM "**FixtureVariable1**" v
    WHERE v.area = 'fixture' AND v.category = 'fixture' AND lower(v.key) = 'fixture' AND (v.__status & 2) = 0
    LIMIT 1
  ), '') AS tf_default_tax_rate

-- fixture postgresql-b17d15d8b39e7700c916
SELECT
  COALESCE(pm.misa_inventory_item_id::text, mi.inventory_item_id::text, '') AS tf_misa_inventory_item_id,
  COALESCE(pm.misa_mapping_value, mi.inventory_item_code, '') AS tf_misa_inventory_item_code
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN **FixtureVariable3** pm
  ON pm.sapo_variant_id::text = v.id::text AND (pm.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.inventory_item_id, m.inventory_item_code
  FROM **FixtureVariable4** m
  WHERE m.inventory_item_code = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AND (m.__status & 2) = 0
    AND NOT EXISTS (
      SELECT 1
      FROM **FixtureVariable5** sv
      WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END
        AND sv.id::text <> v.id::text
        AND (sv.__status & 2) = 0
    )
  LIMIT 1
) mi ON true
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-b18ab6c2d811abd65a20
SELECT
  v.__id AS __from_id,
  v.__id,
  v.id::text AS __destination_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE EXISTS (
    SELECT 1
    FROM **FixtureVariable3** pm
    WHERE pm.sapo_variant_id::text = v.id::text AND (pm.__status & 2) = 0
  )
  -- fixture
  -- fixture
  OR (
    EXISTS (
      SELECT 1
      FROM **FixtureVariable4** mi
      WHERE mi.inventory_item_code = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END AND (mi.__status & 2) = 0
    )
    AND NOT EXISTS (
      SELECT 1
      FROM **FixtureVariable5** sv
      WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN v.barcode ELSE v.sku END
        AND sv.id::text <> v.id::text
        AND (sv.__status & 2) = 0
    )
  )

-- fixture postgresql-c44220ae5ecf11728312
SELECT
  pm.misa_inventory_item_id AS tf_misa_inventory_item_id,
  pm.misa_mapping_value     AS tf_misa_inventory_item_code
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** pm
  ON v.inventory_item_id::text = pm.sapo_inventory_item_id::text
  AND (pm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-ca99d45b821ce3324586
SELECT
  i.__id as __from_id,
  i.__id,
  wm.sapo_location_id as __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** wm
  ON i.stock_code = wm.misa_stock_code
WHERE (wm.__status & 2) = 0

-- fixture postgresql-d7e7f05d5e2080aae02a
SELECT
  COALESCE(dm.amis_account_object_id, cm.misa_account_object_id, mc.account_object_id, rc.account_object_id) AS tf_account_object_id,
  COALESCE(dm.amis_account_object_code, cm.misa_account_object_code, mc.account_object_code, rc.account_object_code) AS tf_account_object_code,
  COALESCE(dm.amis_account_object_name, mn.account_object_name, mc.account_object_name,
           NULLIF(TRIM(CONCAT(c.last_name, ' ', c.first_name)), ''), rc.account_object_name) AS tf_account_object_name
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" dm
  ON dm.sapo_order_source_name = o.source_name AND (dm.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable3**" cm
  ON cm.sapo_customer_id = o.customer_id AND (cm.__status & (2|4)) = 0
LEFT JOIN LATERAL (
  SELECT m.account_object_id, m.account_object_code, m.account_object_name
  FROM "**FixtureVariable4**" m
  WHERE m.account_object_code = 'fixture' || o.customer_id
    AND (m.__status & 2) = 0
  LIMIT 1
) mc ON true
LEFT JOIN LATERAL (
  SELECT m.account_object_name
  FROM "**FixtureVariable4**" m
  WHERE m.account_object_id = cm.misa_account_object_id
    AND (m.__status & 2) = 0
  LIMIT 1
) mn ON true
LEFT JOIN LATERAL (
  SELECT m.account_object_id, m.account_object_code, m.account_object_name
  FROM "**FixtureVariable5**" rs
  JOIN "**FixtureVariable4**" m
    ON m.account_object_code = btrim(rs.value)
    AND (m.__status & 2) = 0
  WHERE COALESCE(btrim(o.customer_id), '') = ''
    AND rs.area = 'fixture' AND rs.category = 'fixture' AND lower(rs.key) = 'fixture'
    AND (rs.__status & 2) = 0
  LIMIT 1
) rc ON true
LEFT JOIN "**FixtureVariable6**" c
  ON c.id = o.customer_id
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-d90449ea651ac0226479
SELECT
  v.area,
  lower(v.key) AS key,
  v.value
FROM "**FixtureVariable1**" v
WHERE v.area IN ('fixture', 'fixture') AND v.category = 'fixture' AND (v.__status & 2) = 0

-- fixture postgresql-dae700e55cdf70bb70f3
SELECT sapo_product_id AS product_id,
       sapo_variant_id AS variant_id,
       sapo_inventory_item_id AS inventory_item_id
FROM "**FixtureVariable1**"
WHERE misa_mapping_value = @misa_mapping_value
  AND (__status & 2) = 0
LIMIT 1

-- fixture postgresql-dde096442badb84c8268
{{ fixture_value }}
SELECT product_id, sku, barcode
FROM "**FixtureVariable1**"
WHERE {{ fixture_value }} = @misa_mapping_value
LIMIT 1

-- fixture postgresql-e3161a7fea7ee4ab423f
SELECT
  COALESCE(pm.sapo_inventory_item_id, sv.inventory_item_id) AS tf_sapo_inventory_item_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.sapo_inventory_item_id
  FROM **FixtureVariable3** m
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
  FROM **FixtureVariable4** sv
  WHERE CASE WHEN upper(COALESCE(ps.value, 'fixture')) = 'fixture' THEN sv.barcode ELSE sv.sku END = v.inventory_item_code
    AND COALESCE(sv.inventory_item_id, '') <> ''
    AND (sv.__status & 2) = 0
) sv ON true
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-e34b0f47d885f27bca2e
SELECT
  COALESCE(SUM(COALESCE(NULLIF(btrim(s.quantity_balance), '')::numeric, 0)), 0) AS tf_quantity
FROM **FixtureVariable1** v
JOIN **FixtureVariable1** s
  ON s.inventory_item_id = v.inventory_item_id
  AND s.stock_id = v.stock_id
  AND s.lot_no = v.lot_no
  AND (s.__status & 2) = 0
WHERE v.__id = uuid(@__id)

-- fixture postgresql-e52a958c4d834ed3aeee
SELECT
  COALESCE(
    (SELECT NULLIF(btrim(v.value), '')
     FROM "**FixtureVariable1**" v
     WHERE v.area = 'fixture' AND v.category = 'fixture' AND lower(v.key) = 'fixture'
       AND (v.__status & 2) = 0
     LIMIT 1),
    'fixture'
  ) AS tf_synced_tag

-- fixture postgresql-e6dbf5bae4676797fdbb
SELECT
  wm.sapo_location_id AS tf_sapo_location_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** wm
  ON v.stock_code::text = wm.misa_stock_code::text
  AND (wm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-ee26e27bb9731d6a0807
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
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" ps
  ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture'
  AND (ps.__status & 2) = 0
LEFT JOIN LATERAL (
  SELECT m.*
  FROM "**FixtureVariable3**" m
  WHERE m.inventory_item_code = btrim(ps.value)
    AND (m.__status & 2) = 0
  LIMIT 1
) p ON true
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-f32fc40dedb7d762ae74
SELECT
  o.__id AS __from_id,
  o.__id,
  COALESCE(dm.amis_account_object_id, cm.misa_account_object_id, mc.account_object_id, rc.account_object_id) AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" dm
  ON dm.sapo_order_source_name = o.source_name AND (dm.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable3**" cm
  ON cm.sapo_customer_id = o.customer_id AND (cm.__status & (2|4)) = 0
LEFT JOIN LATERAL (
  SELECT m.account_object_id
  FROM "**FixtureVariable4**" m
  WHERE m.account_object_code = 'fixture' || o.customer_id
    AND (m.__status & 2) = 0
  LIMIT 1
) mc ON true
LEFT JOIN LATERAL (
  SELECT m.account_object_id, m.account_object_code, m.account_object_name
  FROM "**FixtureVariable5**" rs
  JOIN "**FixtureVariable4**" m
    ON m.account_object_code = btrim(rs.value)
    AND (m.__status & 2) = 0
  WHERE COALESCE(btrim(o.customer_id), '') = ''
    AND rs.area = 'fixture' AND rs.category = 'fixture' AND lower(rs.key) = 'fixture'
    AND (rs.__status & 2) = 0
  LIMIT 1
) rc ON true
WHERE COALESCE(dm.amis_account_object_id, cm.misa_account_object_id, mc.account_object_id, rc.account_object_id, '') <> ''

-- fixture postgresql-fbb2f4e24b989c8430c5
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
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" i
    ON i.order_id = s.id
    AND (i.__status & 2) = 0
    AND lower(COALESCE(i.deleted, '')) <> 'fixture'
LEFT JOIN "**FixtureVariable3**" sv
    ON sv.id::text = i.variant_id::text AND (sv.__status & 2) = 0
LEFT JOIN "**FixtureVariable4**" mf
    ON mf.area = 'fixture' AND mf.category = 'fixture' AND lower(mf.key) = 'fixture' AND (mf.__status & 2) = 0
LEFT JOIN LATERAL (
    SELECT m.inventory_item_id, m.inventory_item_code, m.inventory_item_name, m.unit_id, m.unit_name, m.inventory_account
    FROM "**FixtureVariable5**" m
    WHERE m.inventory_item_code = CASE WHEN upper(COALESCE(mf.value, 'fixture')) = 'fixture' THEN btrim(sv.barcode) ELSE btrim(i.sku) END
      AND (m.__status & 2) = 0
    LIMIT 1
) p ON true
LEFT JOIN "**FixtureVariable4**" ps
    ON ps.area = 'fixture' AND ps.category = 'fixture' AND lower(ps.key) = 'fixture' AND (ps.__status & 2) = 0
WHERE s.__id = @__id
  AND COALESCE(NULLIF(btrim(i.current_quantity), '')::numeric, 0) > 0

-- fixture postgresql-fc9b9dd693ef3cfe84e6
SELECT
  v.key,
  v.value
FROM "**FixtureVariable1**" v
WHERE v.area = 'fixture' AND v.category = 'fixture' AND (v.__status & 2) = 0

-- fixture postgresql-fe6222e66148b740db28
SELECT
  p.name   AS tf_sapo_product_name,
  p.status AS tf_sapo_product_status,
  CASE
    WHEN COALESCE(v.title, '') IN ('', 'fixture') THEN p.name
    ELSE p.name || ' - ' || v.title
  END AS tf_item_name
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** p
  ON p.product_id::text = v.product_id::text AND (p.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

