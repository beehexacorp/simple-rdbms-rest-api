-- fixture postgresql-03f1ccdf9507defb0027
SELECT
  COALESCE(v.value::numeric, 0) AS tf_tax_rate
FROM "**FixtureVariable1**" v
WHERE v.key = 'fixture' AND (v.__status & 2) = 0
LIMIT 1

-- fixture postgresql-06b352358b89cb330d2e
SELECT
  i.__id as __from_id,
  i.__id,
  pm.sapo_inventory_item_id as __destination_id
FROM __hss_misaa_lot_inventory_item_stocks i
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON i.inventory_item_code = pm.misa_mapping_value
WHERE (pm.__status & 2) = 0

-- fixture postgresql-0b27d2557500c039dd5f
SELECT
  e.account_object_id   AS tf_employee_id,
  e.account_object_code AS tf_employee_code,
  e.account_object_name AS tf_employee_name
FROM "**FixtureVariable1**" ps
LEFT JOIN "**FixtureVariable2**" e
  ON e.account_object_code::text = ps.value::text
WHERE ps.key = 'fixture' AND (ps.__status & 2) = 0
LIMIT 1

-- fixture postgresql-11bf5162bd318027ea17
SELECT
  v.key,
  v.value
FROM "**FixtureVariable1**" v
WHERE v.area = 'fixture' AND (v.__status & 2) = 0

-- fixture postgresql-19eeaab47c6ab05c930e
select stock_id, stock_code
from "**FixtureVariable1**"
where stock_code = @sapo_location_code
limit 2

-- fixture postgresql-1da304e7e520b5693086
SELECT
  pm.sapo_mapping_key AS sapo_mapping_key,
  pm.sapo_mapping_value AS sapo_mapping_value,
  pm.misa_mapping_key AS misa_mapping_key,
  pm.misa_mapping_value AS misa_mapping_value,
  pm.sapo_variant_id AS sapo_variant_id,
  pm.sapo_product_id AS sapo_product_id,
  pm.sapo_inventory_item_id AS sapo_inventory_item_id,
  pm.misa_inventory_item_id AS misa_inventory_item_id
FROM "**FixtureVariable1**" pm
WHERE (pm.__status & (2|4)) = 0
  AND pm.sapo_mapping_value IS NOT NULL AND pm.sapo_mapping_value <> ''
ORDER BY pm.sapo_variant_id
LIMIT 3;

-- fixture postgresql-2d5689fb3d38f55e1968
select id, code
from "**FixtureVariable1**"
where code = @misa_stock_code and lower(status) = 'fixture'
limit 2

-- fixture postgresql-4172cb81a3289b28b47a
SELECT
  i.__id as __from_id,
  i.__id,
  CASE
    WHEN COALESCE(ps.value, 'fixture') <> 'fixture' THEN i.inventory_item_id::text
    ELSE ts.sapo_mapping_value
  END as __destination_id
FROM __hss_sapo_inventory_levels i
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.key = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON i.inventory_item_id::text = pm.sapo_inventory_item_id::text AND (pm.__status & 2) = 0
LEFT JOIN __hss_sapov3_misa_trial_mode_mapping_by_key ts
  ON ts.sapo_mapping_key = pm.sapo_mapping_key
  AND ts.sapo_mapping_value = pm.sapo_mapping_value
  AND (ts.__status & (2|4)) = 0

-- fixture postgresql-418f90abae9826264044
select count(*) as sapo_duplicate_count
from "__hss_sapo_locations"
where code = @sapo_location_code and lower(status) = 'fixture'

-- fixture postgresql-424919873ced1c5429e9
{{ fixture_value }}
select count(*) as sapo_duplicate_count
from "**FixtureVariable1**"
where {{ fixture_value }} = @sapo_mapping_value

-- fixture postgresql-4eaa027af0ddcfdd6761
SELECT
    uuid_generate_v4()                  AS ref_detail_id,
    pm.misa_mapping_value               AS inventory_item_code,
    pm.misa_inventory_item_id           AS inventory_item_id,
    p.inventory_item_name               AS inventory_item_name,
    p.unit_id, p.unit_name,
    coalesce(ps.value::numeric, 0) * 100 AS tax_rate,
    i.quantity::numeric                 AS quantity,
    i.price::numeric                    AS original_unit_price,
    i.discounted_unit_price::numeric    AS discounted_unit_price
FROM "__hss_sapo_sales_orders" s
LEFT JOIN "__hss_sapo_sales_order_items" i
    ON i.order_id = s.id
LEFT JOIN "__hss_sapov3_misa_product_mapping_by_key" pm
    ON pm.sapo_variant_id = i.variant_id AND (pm.__status & (2|4)) = 0
LEFT JOIN "__hss_misaa_products" p
    ON p.inventory_item_code = pm.misa_mapping_value
LEFT JOIN "__hss_sapov3_misa_profile_settings" ps
    ON ps.key = 'fixture' AND (ps.__status & 2) = 0
WHERE s.__id = @__id

-- fixture postgresql-56581344db0ebfafdbac
{{ fixture_value }}
select inventory_item_id, inventory_item_code
from "**FixtureVariable1**"
where {{ fixture_value }} = @sapo_mapping_value
limit 2

-- fixture postgresql-569a073eba063e5ed6c4
SELECT
  i.__id as __from_id,
  i.__id,
  pm.sapo_inventory_item_id as __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** pm
  ON i.inventory_item_code = pm.misa_mapping_value
WHERE (pm.__status & 2) = 0

-- fixture postgresql-5c6d891cd45e2207d4ce
SELECT
  pm.sapo_mapping_key AS sapo_mapping_key,
  pm.sapo_mapping_value AS sapo_mapping_value,
  pm.misa_mapping_key AS misa_mapping_key,
  pm.misa_mapping_value AS misa_mapping_value,
  pm.sapo_variant_id AS sapo_variant_id,
  pm.sapo_product_id AS sapo_product_id,
  pm.sapo_inventory_item_id AS sapo_inventory_item_id,
  pm.misa_inventory_item_id AS misa_inventory_item_id
FROM "__hss_sapov3_misa_product_mapping_by_key" pm
WHERE (pm.__status & (2|4)) = 0
  AND pm.sapo_mapping_value IS NOT NULL AND pm.sapo_mapping_value <> ''
ORDER BY pm.sapo_variant_id
LIMIT 3;

-- fixture postgresql-5e8aa5a1ff783b325704
SELECT
  o.__id AS __from_id,
  li.__id,
  pm.misa_mapping_value AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" li ON li.order_id = o.id
LEFT JOIN "**FixtureVariable3**" pm
  ON pm.sapo_variant_id::text = li.variant_id::text AND (pm.__status & (2|4)) = 0

-- fixture postgresql-5fc396e4d87efa515376
select count(*) as misa_duplicate_count
from "**FixtureVariable1**"
where stock_code = @misa_stock_code

-- fixture postgresql-65dd1fb3f8f2fbdec8f8
select count(*) as sapo_duplicate_count
from "**FixtureVariable1**"
where code = @sapo_location_code and lower(status) = 'fixture'

-- fixture postgresql-695bbaf554cc17e3097c
SELECT
  v.key,
  v.value
FROM "**FixtureVariable1**" v
WHERE v.area = 'fixture' AND (v.__status & (2|4)) = 0

-- fixture postgresql-7837645ebbfc145a5b1d
SELECT
  v.key,
  v.value
FROM "__hss_sapov3_misa_profile_settings" v
WHERE v.area = 'fixture' AND (v.__status & 2) = 0

-- fixture postgresql-7fd6555551035365f446
{{ fixture_value }}
select id, product_id, inventory_item_id, sku, barcode
from "__hss_sapo_product_variants"
where {{ fixture_value }} = @misa_mapping_value
limit 2

-- fixture postgresql-8730e7b15f68ae990aae
SELECT
  pm.sapo_inventory_item_id AS tf_sapo_inventory_item_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** pm
  ON v.inventory_item_code::text = pm.misa_mapping_value::text
  AND (pm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-884cf8c667a82cba08c4
{{ fixture_value }}
select inventory_item_id, inventory_item_code
from "__hss_misaa_products"
where {{ fixture_value }} = @sapo_mapping_value
limit 2

-- fixture postgresql-8a3f422fec295d9033f8
SELECT
  e.account_object_id   AS tf_employee_id,
  e.account_object_code AS tf_employee_code,
  e.account_object_name AS tf_employee_name
FROM "__hss_sapov3_misa_profile_settings" ps
LEFT JOIN "__hss_misaamis_fe_employees" e
  ON e.account_object_code::text = ps.value::text
WHERE ps.key = 'fixture' AND (ps.__status & 2) = 0
LIMIT 1

-- fixture postgresql-8fd64847a94eb6bf9b2e
SELECT
  i.__id as __from_id,
  i.__id,
  CASE
    WHEN COALESCE(ps.value, 'fixture') <> 'fixture' THEN i.inventory_item_code
    ELSE ts.misa_mapping_value
  END as __destination_id
FROM __hss_misaa_product_stocks i
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.key = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN __hss_sapov3_misa_trial_mode_mapping_by_key ts
  ON ts.misa_mapping_value = i.inventory_item_code AND (ts.__status & (2|4)) = 0

-- fixture postgresql-97cc31523113932f65b9
SELECT
    uuid_generate_v4()                  AS ref_detail_id,
    pm.misa_mapping_value               AS inventory_item_code,
    pm.misa_inventory_item_id           AS inventory_item_id,
    p.inventory_item_name               AS inventory_item_name,
    p.unit_id, p.unit_name,
    coalesce(ps.value::numeric, 0) * 100 AS tax_rate,
    i.quantity::numeric                 AS quantity,
    i.price::numeric                    AS original_unit_price,
    i.discounted_unit_price::numeric    AS discounted_unit_price
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" i
    ON i.order_id = s.id
LEFT JOIN "**FixtureVariable3**" pm
    ON pm.sapo_variant_id = i.variant_id AND (pm.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable4**" p
    ON p.inventory_item_code = pm.misa_mapping_value
LEFT JOIN "**FixtureVariable5**" ps
    ON ps.key = 'fixture' AND (ps.__status & 2) = 0
WHERE s.__id = @__id

-- fixture postgresql-9b9eb0697b39a26eb01c
SELECT
  COALESCE(v.value::numeric, 0) AS tf_tax_rate
FROM "__hss_sapov3_misa_profile_settings" v
WHERE v.key = 'fixture' AND (v.__status & 2) = 0
LIMIT 1

-- fixture postgresql-a25727df80f8a06f797b
SELECT
  pm.sapo_inventory_item_id AS tf_sapo_inventory_item_id
FROM __hss_misaa_product_stocks v
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON v.inventory_item_code::text = pm.misa_mapping_value::text
  AND (pm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-a3d51066574b007005fc
{{ fixture_value }}
select count(*) as sapo_duplicate_count
from "__hss_sapo_product_variants"
where {{ fixture_value }} = @sapo_mapping_value

-- fixture postgresql-b0de7964a6b982c81598
SELECT
  o.__id AS __from_id,
  li.__id,
  CASE
    WHEN COALESCE(ps.value, 'fixture') <> 'fixture' THEN li.variant_id::text
    ELSE ts.sapo_mapping_value
  END AS __destination_id
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapo_sales_order_items" li ON li.order_id = o.id
LEFT JOIN "__hss_sapov3_misa_profile_settings" ps
  ON ps.key = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN "__hss_sapov3_misa_product_mapping_by_key" pm
  ON pm.sapo_variant_id::text = li.variant_id::text AND (pm.__status & (2|4)) = 0
LEFT JOIN "__hss_sapov3_misa_trial_mode_mapping_by_key" ts
  ON ts.sapo_mapping_key = pm.sapo_mapping_key
  AND ts.sapo_mapping_value = pm.sapo_mapping_value
  AND (ts.__status & (2|4)) = 0

-- fixture postgresql-b9fc73e0f939286a7cdf
{{ fixture_value }}
select count(*) as misa_duplicate_count
from "**FixtureVariable1**"
where {{ fixture_value }} = @misa_mapping_value

-- fixture postgresql-bcd98ecee476ef5e6a1a
SELECT COUNT(*)::text AS count
FROM "**FixtureVariable1**"
WHERE (__status & (2|4)) = 0

-- fixture postgresql-bd05542d007abf575be3
SELECT
  i.__id as __from_id,
  i.__id,
  CASE
    WHEN COALESCE(ps.value, 'fixture') <> 'fixture' THEN i.inventory_item_code
    ELSE ts.misa_mapping_value
  END as __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** ps
  ON ps.key = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN **FixtureVariable3** ts
  ON ts.misa_mapping_value = i.inventory_item_code AND (ts.__status & (2|4)) = 0

-- fixture postgresql-bdfeeaf6df6eaa55245f
SELECT
  COALESCE(dm.amis_account_object_id, cm.misa_account_object_id) AS tf_account_object_id,
  COALESCE(dm.amis_account_object_code, cm.misa_account_object_code) AS tf_account_object_code,
  COALESCE(dm.amis_account_object_name, NULLIF(TRIM(CONCAT(c.last_name, ' ', c.first_name)), '')) AS tf_account_object_name
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapov3_misa_default_customer_mappings" dm
  ON dm.sapo_order_source_name = o.source_name AND (dm.__status & (2|4)) = 0
LEFT JOIN "__hss_sapov3_misa_customer_mappings" cm
  ON cm.sapo_customer_id::text = o.customer_id::text AND (cm.__status & (2|4)) = 0
LEFT JOIN "__hss_sapo_customers" c
  ON c.id::text = o.customer_id::text
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-c2bb778704b20e62c629
{{ fixture_value }}
select id, product_id, inventory_item_id, sku, barcode
from "**FixtureVariable1**"
where {{ fixture_value }} = @misa_mapping_value
limit 2

-- fixture postgresql-c2e7c479362dfd82d6ed
SELECT
  pm.sapo_inventory_item_id AS tf_sapo_inventory_item_id
FROM __hss_misaa_lot_inventory_item_stocks v
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON v.inventory_item_code::text = pm.misa_mapping_value::text
  AND (pm.__status & 2) = 0
WHERE v.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-c5f3df29dde5e7875b6b
SELECT
  i.__id as __from_id,
  i.__id,
  CASE
    WHEN COALESCE(ps.value, 'fixture') <> 'fixture' THEN i.inventory_item_id::text
    ELSE ts.sapo_mapping_value
  END as __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** ps
  ON ps.key = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN **FixtureVariable3** pm
  ON i.inventory_item_id::text = pm.sapo_inventory_item_id::text AND (pm.__status & 2) = 0
LEFT JOIN **FixtureVariable4** ts
  ON ts.sapo_mapping_key = pm.sapo_mapping_key
  AND ts.sapo_mapping_value = pm.sapo_mapping_value
  AND (ts.__status & (2|4)) = 0

-- fixture postgresql-c74da223b3294e577ac1
SELECT
  o.__id AS __from_id,
  li.__id,
  CASE
    WHEN COALESCE(ps.value, 'fixture') <> 'fixture' THEN li.variant_id::text
    ELSE ts.sapo_mapping_value
  END AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" li ON li.order_id = o.id
LEFT JOIN "**FixtureVariable3**" ps
  ON ps.key = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN "**FixtureVariable4**" pm
  ON pm.sapo_variant_id::text = li.variant_id::text AND (pm.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable5**" ts
  ON ts.sapo_mapping_key = pm.sapo_mapping_key
  AND ts.sapo_mapping_value = pm.sapo_mapping_value
  AND (ts.__status & (2|4)) = 0

-- fixture postgresql-c9aeadc58cbadc79e416
select stock_id, stock_code
from "__hss_misaa_warehouses"
where stock_code = @sapo_location_code
limit 2

-- fixture postgresql-d24373dab5845d5feb7f
select id, code
from "__hss_sapo_locations"
where code = @misa_stock_code and lower(status) = 'fixture'
limit 2

-- fixture postgresql-d9532885b25bb5e161e9
SELECT
  COALESCE(dm.amis_account_object_id, cm.misa_account_object_id) AS tf_account_object_id,
  COALESCE(dm.amis_account_object_code, cm.misa_account_object_code) AS tf_account_object_code,
  COALESCE(dm.amis_account_object_name, NULLIF(TRIM(CONCAT(c.last_name, ' ', c.first_name)), '')) AS tf_account_object_name
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" dm
  ON dm.sapo_order_source_name = o.source_name AND (dm.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable3**" cm
  ON cm.sapo_customer_id::text = o.customer_id::text AND (cm.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable4**" c
  ON c.id::text = o.customer_id::text
WHERE o.__id = @__id
LIMIT 1

-- fixture postgresql-daaa9b6eab1a549e4f20
select count(*) as misa_duplicate_count
from "__hss_misaa_warehouses"
where stock_code = @misa_stock_code

-- fixture postgresql-e990e87fd74d41dace5e
SELECT
  o.__id AS __from_id,
  li.__id,
  pm.misa_mapping_value AS __destination_id
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapo_sales_order_items" li ON li.order_id = o.id
LEFT JOIN "__hss_sapov3_misa_product_mapping_by_key" pm
  ON pm.sapo_variant_id::text = li.variant_id::text AND (pm.__status & (2|4)) = 0

-- fixture postgresql-eed4de8bddb2fc2403f7
SELECT
  o.__id AS __from_id,
  COALESCE(dm.__id, cm.__id) AS __id,
  COALESCE(dm.amis_account_object_id, cm.misa_account_object_id) AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" dm
  ON dm.sapo_order_source_name = o.source_name AND (dm.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable3**" cm
  ON cm.sapo_customer_id::text = o.customer_id::text AND (cm.__status & (2|4)) = 0

-- fixture postgresql-f02d447042fb9526f1ed
SELECT COUNT(*)::text AS count
FROM "__hss_sapov3_misa_trial_mode_mapping_by_key"
WHERE (__status & (2|4)) = 0

-- fixture postgresql-f35cbf363200bf7db281
{{ fixture_value }}
select count(*) as misa_duplicate_count
from "__hss_misaa_products"
where {{ fixture_value }} = @misa_mapping_value

-- fixture postgresql-f8350655462fc03140bc
SELECT
  i.__id as __from_id,
  i.__id,
  CASE
    WHEN COALESCE(ps.value, 'fixture') <> 'fixture' THEN i.inventory_item_code
    ELSE ts.misa_mapping_value
  END as __destination_id
FROM __hss_misaa_lot_inventory_item_stocks i
LEFT JOIN __hss_sapov3_misa_profile_settings ps
  ON ps.key = 'fixture' AND (ps.__status & 2) = 0
LEFT JOIN __hss_sapov3_misa_trial_mode_mapping_by_key ts
  ON ts.misa_mapping_value = i.inventory_item_code AND (ts.__status & (2|4)) = 0

-- fixture postgresql-f9a8181811316a19b88f
SELECT
  o.__id AS __from_id,
  COALESCE(dm.__id, cm.__id) AS __id,
  COALESCE(dm.amis_account_object_id, cm.misa_account_object_id) AS __destination_id
FROM "__hss_sapo_sales_orders" o
LEFT JOIN "__hss_sapov3_misa_default_customer_mappings" dm
  ON dm.sapo_order_source_name = o.source_name AND (dm.__status & (2|4)) = 0
LEFT JOIN "__hss_sapov3_misa_customer_mappings" cm
  ON cm.sapo_customer_id::text = o.customer_id::text AND (cm.__status & (2|4)) = 0

-- fixture postgresql-f9b8baaf1d61103c1d92
SELECT
  i.__id as __from_id,
  i.__id,
  pm.sapo_inventory_item_id as __destination_id
FROM __hss_misaa_product_stocks i
LEFT JOIN __hss_sapov3_misa_product_mapping_by_key pm
  ON i.inventory_item_code = pm.misa_mapping_value
WHERE (pm.__status & 2) = 0

