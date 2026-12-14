-- fixture postgresql-016d54f92a79af67980c
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_purchase_order_confirms" s
left join "__hss_spo_purchase_order_track_for_changes" s2 on s.id = s2.id
left join "__hss_spo_purchase_order_line_items_track_for_changes" t2 on t2.purchase_order_id = s2.id and t2.purchase_order_modified_on = s2.modified_on
left join "__hss_spo_purchase_order_line_items" t on t.item_id = t2.item_id and t.__status = 0

-- fixture postgresql-06b953c78d207e8f1493
select to_char(to_timestamp(c.modified_on, 'fixture') - INTERVAL 'fixture', 'fixture')  as modified_date 
  from "__hss_spo_suppliers" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-06bfdbf480f4e621a050
select 
  s.__id                                         as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.purchase_order_id = s.purchase_order_id

-- fixture postgresql-0700a1769421dc878d46
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
select p.modified_on
from **FixtureVariable1** p
where p.modified_on is not null
  and not exists (
    select 1
    from **FixtureVariable2** s
    where s.key = 'fixture'
      and s.area = 'fixture'
      and upper(trim(s.value)) = 'fixture'
      and s.__status & (2 | 4) = 0
  )
order by p.modified_on desc
limit 1;

-- fixture postgresql-0865fb0acd8140ea1bc1
SELECT 
  s.__id AS __from_id,
  t.__id,
  COALESCE(p2.inventory_item_code, p.inventory_item_code) AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t ON t.order_return_id = s.id
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
LEFT JOIN "**FixtureVariable3**" pv
    ON pv.variant_id = t.variant_id AND COALESCE(pv.status,'') != 'fixture' AND pv.__status & 4 = 0
LEFT JOIN "**FixtureVariable3**" pv2
    ON pv2.variant_id = t.pack_size_root_id AND COALESCE(pv2.status,'') != 'fixture' AND pv2.__status & 4 = 0
-- fixture
-- fixture
-- fixture
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM "**FixtureVariable4**"
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p ON p.inventory_item_code_key = LOWER(TRIM(pv.sku))
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM "**FixtureVariable4**"
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p2 ON p2.inventory_item_code_key = LOWER(TRIM(pv2.sku))

-- fixture postgresql-0d665c991ffa91d08dad
SELECT 
  misa_purchase_order_status            as tf_status
FROM **FixtureVariable1** v
WHERE lower(v.sapo_purchase_order_status) = lower(@status)
AND lower(v.sapo_purchase_order_receive_status) = lower(@receive_status)
AND v.__status & (2|4) = 0

-- fixture postgresql-0edfe990f4493c45ded1
select 
  s.__id                           as __from_id,
  t.__id,
  i.inventory_item_id              as __destination_id
from "__hss_spo_total_quantities" s
left join "__hss_spo_misaa_product_variants" t on t.sku = s.inventory_item_code
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select lower(trim(inventory_item_code)) as inventory_item_code_key,
         min(inventory_item_id)           as inventory_item_id
  from "__hss_misa_products"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  group by 1
) i on i.inventory_item_code_key = lower(trim(t.sku))

-- fixture postgresql-131da1f1a73dcc5d606a
SELECT
  v.key,
  v.value
FROM __hss__profile_settings v
where v.area = 'fixture'

-- fixture postgresql-142f634a722579fc0da4
SELECT
  (SELECT v.account_object_id FROM "__hss_misa_vendor" v
   WHERE LOWER(TRIM(v.account_object_code)) = LOWER(TRIM(suppliers.code))
     AND (v.__status & 2) = 0 -- fixture
   ORDER BY v.account_object_id LIMIT 1) AS misa_account_object_id,
  suppliers.name AS misa_account_object_name,
  suppliers.code AS misa_account_object_code,
  CONCAT_WS(' ',
    NULLIF(TRIM(suppliers.address_address1), ''),
    NULLIF(TRIM(suppliers.address_address2), ''),
    NULLIF(TRIM(suppliers.address_ward), ''),
    NULLIF(TRIM(suppliers.address_district), ''),
    NULLIF(TRIM(suppliers.address_city), ''),
    NULLIF(TRIM(suppliers.address_country), '')
  )                 AS misa_account_object_address
FROM "__hss_spo_suppliers" suppliers
WHERE suppliers.id = @purchase_order_supplier_id

-- fixture postgresql-16005f0c3d7e211478a2
select 
  s.__id              as __from_id,
  t.__id,
  i.inventory_item_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_id = s.variant_id
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select lower(trim(inventory_item_code)) as inventory_item_code_key,
         min(inventory_item_id)           as inventory_item_id
  from "**FixtureVariable3**"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  group by 1
) i on i.inventory_item_code_key = lower(trim(t.sku))

-- fixture postgresql-16f9684cedd4f4bf411d
SELECT 
    uuid_generate_v4() AS ref_detail_id,
    v.line_amount::numeric,
    v.price::numeric,
    v.is_packsize,
    v.pack_size_quantity::numeric,
    v.quantity::numeric,
    p.inventory_item_name,
    p.inventory_item_code,
    p.inventory_item_id,
    p.unit_name,
    p.unit_id,
    p2.inventory_item_name AS root_inventory_item_name,
    p2.inventory_item_code AS root_inventory_item_code,
    p2.inventory_item_id AS root_inventory_item_id,
    p2.unit_name AS root_unit_name,
    p2.unit_id AS root_unit_id,
    l.amis_stock_code AS stock_code,
    l.amis_stock_id   AS stock_id
FROM __hss_spo_sales_orders_lines v
INNER JOIN __hss_spo_pos_sales_orders o
  ON v.order_id = o.id 
  AND o.modified_on = v.order_modified_on
LEFT JOIN __hss_spo_misaa_product_variants s 
  ON s.variant_id = v.pack_size_root_id
LEFT JOIN __hss_misa_products p 
  ON LOWER(v.sku) = LOWER(p.inventory_item_code)
  AND LOWER(COALESCE(p.inactive, 'fixture')) = 'fixture'
LEFT JOIN __hss_misa_products p2
  ON LOWER(s.sku) = LOWER(p2.inventory_item_code)
  AND LOWER(COALESCE(p2.inactive, 'fixture')) = 'fixture'
LEFT JOIN "__hss__locations_mapping_v2" l 
  ON o.location_id = l.sapo_location_id 
AND l.__status & (2|4) = 0
WHERE v.order_id = @id

-- fixture postgresql-171ba0184bebbd02a1a4
SELECT 
  v.__id AS tf_order_item_id
FROM __hss_spo_mia_sales_orders v
where v.id = @order_id

-- fixture postgresql-178149577665e8d2a54a
SELECT 
  v.receipt_processed_on     AS receipt_date
FROM "__hss_spo_purchase_order_receipts" v
WHERE v.purchase_order_id = @id 
ORDER BY v.receipt_processed_on DESC 
LIMIT 1

-- fixture postgresql-194c3c807d9d078d00d3
select 
  s.__id                                     as      __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_purchase_orders_2" s
left join "__hss_spo_purchase_order_track_for_changes" s2 on s.id = s2.id
left join "__hss_spo_purchase_order_line_items_track_for_changes" t2 on t2.purchase_order_id = s2.id and t2.purchase_order_modified_on = s2.modified_on
left join "__hss_spo_purchase_order_line_items" t on t.item_id = t2.item_id and t.__status = 0

-- fixture postgresql-1a76cacf8ca7dd2a05e2
select 
   value                   as tf_tax_rate
 from "**FixtureVariable1**" 
 where key = 'fixture' and __status & (2|4) = 0

-- fixture postgresql-1d8c8f7e0c4382c507b4
SELECT
  t.inventory_item_id      AS inventory_item_id,
  l.amis_stock_code        AS stock_code,
  l.amis_stock_id          AS stock_id,
  t.unit_name              AS unit_name,
  t.unit_id                AS unit_id,
  m.misaamis_ref_detail_id AS misaamis_ref_detail_id
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" t ON v.sku = t.inventory_item_code
LEFT JOIN "**FixtureVariable3**" l ON v.purchase_order_location_id = l.sapo_location_id AND l.__status & (2|4) = 0
LEFT JOIN "**FixtureVariable4**" m  ON v.item_id = m.sapoomni_line_item_id AND m.__status & (2|4) = 0
WHERE v.__id = @__id

-- fixture postgresql-1da2ae7820a2830c4587
SELECT 
  v.value           as tf_tax_rate
FROM "**FixtureVariable1**" v
WHERE v.key = 'fixture' AND (v.__status & (2|4)) = 0

-- fixture postgresql-1e7ae24d6635e1187903
SELECT 
  __destination_id as  misa_account_object_id,
  name             as  misa_account_object_name,
  code             as  misa_account_object_code
FROM "**FixtureVariable1**" v
WHERE v.id = @supplier_id

-- fixture postgresql-20ce04a1e0be9f8d944e
select 
  s.__id                as __from_id,
  i.__id,
  i.unit_id             as __destination_id
from "__hss_spo_purchase_order_line_items" s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "__hss_spo_misaa_product_variants" t on t.sku = s.sku and COALESCE(t.status,'') != 'fixture' and t.__status & 4 = 0
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select distinct on (lower(trim(inventory_item_code)))
         lower(trim(inventory_item_code)) as inventory_item_code_key,
         __id,
         unit_id,
         unit_name
  from "__hss_misa_products"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  order by lower(trim(inventory_item_code)), inventory_item_id
) i
       on i.inventory_item_code_key = lower(trim(t.sku))
      and regexp_replace(lower(trim(normalize(t.unit,      NFC))),'{}','','fixture')
        = regexp_replace(lower(trim(normalize(i.unit_name, NFC))),'{}','','fixture')
      -- fixture
      -- fixture
      -- fixture
      and regexp_replace(lower(trim(normalize(t.unit,      NFC))),'{}','','fixture') <> ''

-- fixture postgresql-2480a8d778db814e386f
UPDATE 
  **FixtureVariable1**
SET __status = 0
WHERE order_id = @order_id;
SELECT @order_id AS id

-- fixture postgresql-27226e3d63a219156bef
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
select
  a.unit_id as amis_unit_id
from "__hss_misa_units" a
where lower(trim(a.unit_name)) = @unit_key
  and a.__status & (2|4) = 0
order by a.created_date nulls last, a.unit_id
limit 1

-- fixture postgresql-2b1dfc7a5a9033e8846a
SELECT
  (SELECT v.account_object_id FROM "**FixtureVariable1**" v
   WHERE LOWER(TRIM(v.account_object_code)) = LOWER(TRIM(suppliers.code))
     AND (v.__status & 2) = 0 -- fixture
   ORDER BY v.account_object_id LIMIT 1) AS misa_account_object_id,
  suppliers.name             AS misa_account_object_name,
  suppliers.code             AS misa_account_object_code,
  suppliers.address_address1 AS misa_account_object_address1,
  suppliers.address_address2 AS misa_account_object_address2,
  suppliers.address_ward     AS misa_account_object_address_ward,
  suppliers.address_district AS misa_account_object_address_district,
  suppliers.address_city     AS misa_account_object_address_city,
  suppliers.address_country  AS misa_account_object_address_country
FROM "**FixtureVariable2**" suppliers
WHERE suppliers.id = @supplier_id

-- fixture postgresql-2c82e19eb0c37470de6e
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
select p.modified_on as date_modified
from "**FixtureVariable1**" p
where p.modified_on is not null
  and not exists (
    select 1
    from "**FixtureVariable2**" s
    where s.key = 'fixture'
      and s.area = 'fixture'
      and upper(trim(s.value)) = 'fixture'
      and s.__status & (2 | 4) = 0
  )
order by p.modified_on desc
limit 1;

-- fixture postgresql-2ded0e60c9f371e2250f
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
select p.modified_on
from __hss_spo_customers p
where p.modified_on is not null
  and not exists (
    select 1
    from __hss__profile_settings s
    where s.key = 'fixture'
      and s.area = 'fixture'
      and upper(trim(s.value)) = 'fixture'
      and s.__status & (2 | 4) = 0
  )
order by p.modified_on desc
limit 1;

-- fixture postgresql-34d6fbf0ff6a14aaa5fb
select
  s.__id              as __from_id,
  t.__id,
  v.account_object_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.purchase_order_supplier_id
left join (
  select
    lower(trim(account_object_code)) as account_object_code_key,
    min(account_object_id)           as account_object_id
  from "**FixtureVariable3**"
  -- fixture
  where account_object_code is not null and trim(account_object_code) != ''
    and (__status & 2) = 0
  group by 1
) v on v.account_object_code_key = lower(trim(t.code))

-- fixture postgresql-364ff0356d62ebd0a1c7
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
select p.modified_on as date_modified
from "**FixtureVariable1**" p
where p.modified_on is not null
  and not exists (
    select 1
    from "**FixtureVariable2**" s
    where s.key = 'fixture'
      and s.area = 'fixture'
      and upper(trim(s.value)) = 'fixture'
      and s.__status & (2 | 4) = 0
  )
order by p.modified_on desc
limit 1;

-- fixture postgresql-3d4e63d08e6808e9de4a
SELECT 
  v.created_on                    as purchase_order_created_on,
  v.code                          as purchase_order_code,
  v.total_price                   as purchase_order_total_price,
  v.total_discounts               as purchase_order_total_discounts
FROM "__hss_spo_purchase_orders_2" v
WHERE v.id = @purchase_order_id

-- fixture postgresql-3f271949fa841a201da7
select coalesce(nullif(trim(max(value)), ''), 'fixture') as tf_alt_refno_prefix
from "__hss__profile_settings"
where key = 'fixture' and __status & (2|4) = 0

-- fixture postgresql-41b3c75b5e19cbf1f935
SELECT 
  v.description     AS product_description     
FROM "**FixtureVariable1**" v
where v.id = @product_id

-- fixture postgresql-41ba3eba12242aea9c9c
SELECT 
  uuid_generate_v4() AS ref_detail_id,
  v.is_packsize,
  v.pack_size_quantity::numeric,
  v.price::numeric AS price,
  v.quantity::numeric,
  v.line_amount::numeric,
  p.inventory_item_name,
  p.inventory_item_code,
  p.inventory_item_id,
  p.unit_name,
  p.unit_id,
  p2.inventory_item_name AS root_inventory_item_name,
  p2.inventory_item_code AS root_inventory_item_code,
  p2.inventory_item_id AS root_inventory_item_id,
  p2.unit_name AS root_unit_name,
  p2.unit_id AS root_unit_id,
  l.amis_stock_code   AS stock_code,
  l.amis_stock_id     AS stock_id
FROM __hss_spo_return_order_lines v
LEFT JOIN __hss_misa_products p ON v.sku = p.inventory_item_code
LEFT JOIN __hss_spo_misaa_product_variants s ON s.variant_id = v.pack_size_root_id
LEFT JOIN __hss_misa_products p2 ON s.sku = p2.inventory_item_code
LEFT JOIN "__hss__locations_mapping_v2" l ON l.sapo_location_id = @location_id AND l.__status & (2|4) = 0
WHERE v.order_return_id = @id;

-- fixture postgresql-43a37dc10a3f50c666cf
SELECT
  o.__id AS __from_id,
  v.__id,
  COALESCE(
    p2.inventory_item_code,
    p.inventory_item_code
  ) AS __destination_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** v ON v.order_id = o.id
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
LEFT JOIN **FixtureVariable3** pv
    ON pv.variant_id = v.variant_id AND COALESCE(pv.status,'') != 'fixture' AND pv.__status & 4 = 0
LEFT JOIN **FixtureVariable3** pv2
    ON pv2.variant_id = v.pack_size_root_id AND COALESCE(pv2.status,'') != 'fixture' AND pv2.__status & 4 = 0
-- fixture
-- fixture
-- fixture
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM **FixtureVariable4**
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p ON p.inventory_item_code_key = LOWER(TRIM(pv.sku))
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM **FixtureVariable4**
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p2 ON p2.inventory_item_code_key = LOWER(TRIM(pv2.sku))

-- fixture postgresql-492136a641f467905baf
select
  coalesce(
    (select u.__destination_id
       from "**FixtureVariable1**" u
      where u.unit_key = lower(trim(@unit))
        and coalesce(u.__destination_id, '') <> ''
      limit 1),
    (select a.unit_id
       from "**FixtureVariable2**" a
      where lower(trim(a.unit_name)) = lower(trim(@unit))
        and a.__status & (2|4) = 0
      order by a.created_date nulls last, a.unit_id
      limit 1)
  ) as amis_unit_id,
  trim(@unit) as amis_unit_name

-- fixture postgresql-50115d5f2d154f6ccf8d
select
  case when @unit_name ~ '{}'       then 'fixture'
       when length(trim(@unit_name)) < 2   then 'fixture'
       else 'fixture' end as unit_name_sane

-- fixture postgresql-53552dfd6463c0127207
SELECT 
  v.created_on                    as purchase_order_created_on,
  v.code                          as purchase_order_code,
  v.total_price                   as purchase_order_total_price,
  v.total_discounts               as purchase_order_total_discounts
FROM "**FixtureVariable1**" v
WHERE v.id = @purchase_order_id

-- fixture postgresql-577add3f52bfa79e645e
select 
  p.__id                    as id 
from "**FixtureVariable1**" p 
where 
  p.sku = @sku

-- fixture postgresql-5a0fdbfe8a9917f12f0e
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on
from "__hss_spo_purchase_orders_2" c
where c.modified_on is not null
order by c.modified_on desc
limit 1;

-- fixture postgresql-63704fef9b9288a75083
select 
  s.__id              as   __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_purchase_orders_2" s
left join "__hss_spo_purchase_order_confirms" t on t.id = s.id and t.__status = 0

-- fixture postgresql-647ecf81bd55886f40c7
SELECT 
  v.value           as tf_tax_rate
FROM "__hss__profile_settings" v
WHERE v.key = 'fixture' AND (v.__status & (2|4)) = 0

-- fixture postgresql-64b6d8e5d9333fdc9520
SELECT 
  o.__id AS __from_id,
  COALESCE(m.__id, c.__id) AS __id,
  COALESCE(m.amis_account_object_id, c.__destination_id) AS __destination_id
FROM __hss_spo_mia_sales_orders o
LEFT JOIN __hss_spo_customers c
  ON o.customer_id = c.id AND c.__destination_id != '{}'
LEFT JOIN __hss_spo_default_customer_mappings m
  ON  m.sapo_order_source_id = o.source_id

-- fixture postgresql-6519523de7aaa4040f48
SELECT 
  v.value AS tf_pos_source_id
FROM **FixtureVariable1** v
WHERE v.key = 'fixture' 
  AND v.area = 'fixture'
  AND v.__status & (2|4) = 0

-- fixture postgresql-695a42b3d1ba67c697c3
select
  s.__id              as __from_id,
  t.__id,
  v.account_object_id as __destination_id
from "__hss_spo_purchase_order_line_items" s
left join "__hss_spo_suppliers" t on t.id = s.purchase_order_supplier_id
left join (
  select
    lower(trim(account_object_code)) as account_object_code_key,
    min(account_object_id)           as account_object_id
  from "__hss_misa_vendor"
  -- fixture
  where account_object_code is not null and trim(account_object_code) != ''
    and (__status & 2) = 0
  group by 1
) v on v.account_object_code_key = lower(trim(t.code))

-- fixture postgresql-6c82b50c99474d42d01a
SELECT 
  r.__id AS __from_id,
  COALESCE(m.__id, c.__id) AS __id,
  COALESCE(m.amis_account_object_id, c.__destination_id) AS __destination_id
FROM __hss_spo_return_orders r
LEFT JOIN __hss_spo_customers c
  ON c.id = r.customer_id
LEFT JOIN __hss_spo_mia_sales_orders o 
  ON o.id = r.order_id
LEFT JOIN __hss_spo_default_customer_mappings m
  ON  m.sapo_order_source_id = o.source_id

-- fixture postgresql-6ee021b8433b14d36a4d
select 
  s.__id                as __from_id,
  i.__id,
  i.unit_id             as __destination_id
from "**FixtureVariable1**" s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "**FixtureVariable2**" t on t.sku = s.sku and COALESCE(t.status,'') != 'fixture' and t.__status & 4 = 0
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select distinct on (lower(trim(inventory_item_code)))
         lower(trim(inventory_item_code)) as inventory_item_code_key,
         __id,
         unit_id,
         unit_name
  from "**FixtureVariable3**"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  order by lower(trim(inventory_item_code)), inventory_item_id
) i
       on i.inventory_item_code_key = lower(trim(t.sku))
      and regexp_replace(lower(trim(normalize(t.unit,      NFC))),'{}','','fixture')
        = regexp_replace(lower(trim(normalize(i.unit_name, NFC))),'{}','','fixture')
      -- fixture
      -- fixture
      -- fixture
      and regexp_replace(lower(trim(normalize(t.unit,      NFC))),'{}','','fixture') <> ''

-- fixture postgresql-733cf432601259807fc9
SELECT 
  v.__id AS tf_order_item_id
FROM **FixtureVariable1** v
where v.id = @order_id

-- fixture postgresql-751c89fa6b0c448f49da
select 
  p.total_on_hand,
  p.status,
  p.sellable
from "__hss_spo_total_inventories" p 
where 
  p.sku = @sku
limit 1

-- fixture postgresql-762df06dff10101aacd2
SELECT 
  r.__id AS __from_id,
  COALESCE(m.__id, c.__id) AS __id,
  COALESCE(m.amis_account_object_id, c.__destination_id) AS __destination_id
FROM **FixtureVariable1** r
LEFT JOIN **FixtureVariable2** c
  ON c.id = r.customer_id
LEFT JOIN **FixtureVariable3** o 
  ON o.id = r.order_id
LEFT JOIN **FixtureVariable4** m
  ON  m.sapo_order_source_id = o.source_id

-- fixture postgresql-76691fb10d797b7567c9
select 
   value                   as tf_purchase_purpose_id
 from "**FixtureVariable1**" 
 where key = 'fixture' and __status & (2|4) = 0

-- fixture postgresql-769fc19206c3d8d60e14
SELECT 
  v.value::numeric        as tf_tax_rate
FROM "__hss__profile_settings" v
WHERE v.key = 'fixture' AND (v.__status & (2|4)) = 0

-- fixture postgresql-7776cc616a9401b33908
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_misaa_product_variants" s
left join "__hss_spo_misaa_units" t
       on t.unit_key = lower(trim(s.unit))
      and coalesce(t.__destination_id, '') <> ''
      and t.__status & (2|4) = 0
-- fixture
-- fixture
-- fixture
where coalesce(s.status, '') <> 'fixture'
  and coalesce(s.sellable, '') <> 'fixture'
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
  and coalesce(s.packsize, '') <> 'fixture'

-- fixture postgresql-79bd55780a5f89ea2c63
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "__hss_spo_return_orders" _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-79ccf22a201cbcb0b60b
SELECT 
  v.value::numeric        as tf_tax_rate
FROM "**FixtureVariable1**" v
WHERE v.key = 'fixture' AND (v.__status & (2|4)) = 0

-- fixture postgresql-79ffe0f33e8d399fcf75
SELECT
  o.__id AS __from_id,
  v.__id,
  COALESCE(
    p2.inventory_item_code,
    p.inventory_item_code
  ) AS __destination_id
FROM __hss_spo_pos_sales_orders o
LEFT JOIN __hss_spo_sales_orders_lines v ON v.order_id = o.id
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
LEFT JOIN __hss_spo_misaa_product_variants pv
    ON pv.variant_id = v.variant_id AND COALESCE(pv.status,'') != 'fixture' AND pv.__status & 4 = 0
LEFT JOIN __hss_spo_misaa_product_variants pv2
    ON pv2.variant_id = v.pack_size_root_id AND COALESCE(pv2.status,'') != 'fixture' AND pv2.__status & 4 = 0
-- fixture
-- fixture
-- fixture
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM __hss_misa_products
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p ON p.inventory_item_code_key = LOWER(TRIM(pv.sku))
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM __hss_misa_products
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p2 ON p2.inventory_item_code_key = LOWER(TRIM(pv2.sku))

-- fixture postgresql-7eaff6b92642a3773d90
select 
  p.total_on_hand,
  p.status,
  p.sellable
from "**FixtureVariable1**" p 
where 
  p.sku = @sku
limit 1

-- fixture postgresql-7edd5c5aa661b1bcaac5
SELECT 
  uuid_generate_v4() AS ref_detail_id,
  v.is_packsize,
  v.pack_size_quantity::numeric,
  v.price::numeric AS price,
  v.quantity::numeric,
  v.line_amount::numeric,
  p.inventory_item_name,
  p.inventory_item_code,
  p.inventory_item_id,
  p.unit_name,
  p.unit_id,
  p2.inventory_item_name AS root_inventory_item_name,
  p2.inventory_item_code AS root_inventory_item_code,
  p2.inventory_item_id AS root_inventory_item_id,
  p2.unit_name AS root_unit_name,
  p2.unit_id AS root_unit_id,
  l.amis_stock_code   AS stock_code,
  l.amis_stock_id     AS stock_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** p ON v.sku = p.inventory_item_code
LEFT JOIN **FixtureVariable3** s ON s.variant_id = v.pack_size_root_id
LEFT JOIN **FixtureVariable2** p2 ON s.sku = p2.inventory_item_code
LEFT JOIN "**FixtureVariable4**" l ON l.sapo_location_id = @location_id AND l.__status & (2|4) = 0
WHERE v.order_return_id = @id;

-- fixture postgresql-7f4ebaa6971c3c70db7d
select 
  s.__id                           as __from_id,
  t.__id,
  i.inventory_item_id              as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.inventory_item_code
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select lower(trim(inventory_item_code)) as inventory_item_code_key,
         min(inventory_item_id)           as inventory_item_id
  from "**FixtureVariable3**"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  group by 1
) i on i.inventory_item_code_key = lower(trim(t.sku))

-- fixture postgresql-81f64d71703a0a01ed90
SELECT 
  v.key,
  v.value
FROM "__hss__profile_settings" v
WHERE v.area = 'fixture' AND (v.__status & (2|4)) = 0

-- fixture postgresql-877c6b2f967da165faec
SELECT
  t.inventory_item_id      AS inventory_item_id,
  l.amis_stock_code        AS stock_code,
  l.amis_stock_id          AS stock_id,
  t.unit_name              AS unit_name,
  t.unit_id                AS unit_id,
  m.misaamis_ref_detail_id AS misaamis_ref_detail_id
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" t ON v.sku = t.inventory_item_code
LEFT JOIN "**FixtureVariable3**" l ON v.purchase_order_location_id = l.sapo_location_id AND l.__status & (2|4) = 0
LEFT JOIN "**FixtureVariable4**" m  ON v.refund_line_item_id = m.sapoomni_line_item_id AND m.__status & (2|4) = 0
WHERE v.__id = @__id

-- fixture postgresql-878a51c06d00e2a622c1
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_return_orders" s
left join "__hss__locations_mapping_v2" t on t.sapo_location_id = s.location_id AND t.__status & (2|4) = 0

-- fixture postgresql-8a932a9d1ace7ee0b505
SELECT
  (SELECT v.account_object_id FROM "**FixtureVariable1**" v
   WHERE LOWER(TRIM(v.account_object_code)) = LOWER(TRIM(suppliers.code))
     AND (v.__status & 2) = 0 -- fixture
   ORDER BY v.account_object_id LIMIT 1) AS misa_account_object_id,
  suppliers.name AS misa_account_object_name,
  suppliers.code AS misa_account_object_code,
  CONCAT_WS(' ',
    NULLIF(TRIM(suppliers.address_address1), ''),
    NULLIF(TRIM(suppliers.address_address2), ''),
    NULLIF(TRIM(suppliers.address_ward), ''),
    NULLIF(TRIM(suppliers.address_district), ''),
    NULLIF(TRIM(suppliers.address_city), ''),
    NULLIF(TRIM(suppliers.address_country), '')
  )                 AS misa_account_object_address
FROM "**FixtureVariable2**" suppliers
WHERE suppliers.id = @purchase_order_supplier_id

-- fixture postgresql-8e908626f26e78eb1dfe
SELECT 
  v.inventory_category_id as amis_inventory_category_id,
  v.inventory_category_code as amis_inventory_category_code,
  v.inventory_category_name as amis_inventory_category_name
FROM __hss_spo_misaa_product_variants pv
LEFT JOIN __hss_spo_misaa_products p ON pv.product_id = p.id
LEFT JOIN __hss__product_categories v ON p.category = v.inventory_category_code
where pv.__id = @__id

-- fixture postgresql-8eb6ce68d953ac29654f
SELECT 
  c.__id as customer_item_id
FROM __hss_spo_suppliers v
LEFT JOIN __hss_spo_customers c ON c.code = v.code
where v.__id = @__id

-- fixture postgresql-911570061df61036c330
select 
  s.__id                          as __from_id,
  i.__id,
  i.unit_id                      as __destination_id
from "**FixtureVariable1**" s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "**FixtureVariable2**" t on t.sku = s.sku and COALESCE(t.status,'') != 'fixture' and t.__status & 4 = 0
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select distinct on (lower(trim(inventory_item_code)))
         lower(trim(inventory_item_code)) as inventory_item_code_key,
         __id,
         unit_id,
         unit_name
  from "**FixtureVariable3**"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  order by lower(trim(inventory_item_code)), inventory_item_id
) i
       on i.inventory_item_code_key = lower(trim(t.sku))
      and regexp_replace(lower(trim(normalize(t.unit,      NFC))),'{}','','fixture')
        = regexp_replace(lower(trim(normalize(i.unit_name, NFC))),'{}','','fixture')
      -- fixture
      -- fixture
      -- fixture
      and regexp_replace(lower(trim(normalize(t.unit,      NFC))),'{}','','fixture') <> ''

-- fixture postgresql-91cc6c9d0b6a413c19e0
SELECT 
    m.amis_account_object_id AS tf_account_object_id,
    m.amis_account_object_code AS tf_account_object_code,
    m.amis_account_object_name AS tf_account_object_name,
    '' AS tf_account_object_address  -- fixture
FROM __hss_spo_default_customer_mappings m
WHERE m.sapo_order_source_id = @source_id
UNION ALL
SELECT 
    c.__destination_id AS tf_account_object_id,
    c.code AS tf_account_object_code,
    c.name AS tf_account_object_name,
    c.address AS tf_account_object_address
FROM __hss_spo_customers c
WHERE c.id = @customer_id
  AND NOT EXISTS (
      SELECT 1 
      FROM __hss_spo_default_customer_mappings m 
      WHERE m.sapo_order_source_id = @source_id
  )

-- fixture postgresql-9209d69b2b5bad2ba54d
select 
  key,
  value
from "__hss__profile_settings" 
where key = 'fixture'
  or key = 'fixture'

-- fixture postgresql-93a86944ee5a8e0fabf0
SELECT
  o.__id AS __from_id,
  v.__id,
  COALESCE(p2.inventory_item_code, p.inventory_item_code) AS __destination_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** v ON v.order_id = o.id
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
LEFT JOIN **FixtureVariable3** pv
    ON pv.variant_id = v.variant_id AND COALESCE(pv.status,'') != 'fixture' AND pv.__status & 4 = 0
LEFT JOIN **FixtureVariable3** pv2
    ON pv2.variant_id = v.pack_size_root_id AND COALESCE(pv2.status,'') != 'fixture' AND pv2.__status & 4 = 0
-- fixture
-- fixture
-- fixture
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM **FixtureVariable4**
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p ON p.inventory_item_code_key = LOWER(TRIM(pv.sku))
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM **FixtureVariable4**
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p2 ON p2.inventory_item_code_key = LOWER(TRIM(pv2.sku))

-- fixture postgresql-9542bd8843d18ba455e2
SELECT
  t.inventory_item_id      AS inventory_item_id,
  l.amis_stock_code        AS stock_code,
  l.amis_stock_id          AS stock_id,
  t.unit_name              AS unit_name,
  t.unit_id                AS unit_id,
  m.misaamis_ref_detail_id AS misaamis_ref_detail_id
FROM "__hss_spo_purchase_order_refund_line_items" v
LEFT JOIN "__hss_misa_products" t ON v.sku = t.inventory_item_code
LEFT JOIN "__hss__locations_mapping_v2" l ON v.purchase_order_location_id = l.sapo_location_id AND l.__status & (2|4) = 0
LEFT JOIN "__hss_spo_purchase_order_refund_line_items_mappings" m  ON v.refund_line_item_id = m.sapoomni_line_item_id AND m.__status & (2|4) = 0
WHERE v.__id = @__id

-- fixture postgresql-955e2ada41abbd3121b2
SELECT 
  o.__id AS __from_id,
  COALESCE(m.__id, c.__id) AS __id,
  COALESCE(m.amis_account_object_id, c.__destination_id) AS __destination_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** c
  ON o.customer_id = c.id AND c.__destination_id != '{}'
LEFT JOIN **FixtureVariable3** m
  ON  m.sapo_order_source_id = o.source_id

-- fixture postgresql-95a1d509770911773e58
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on
from "**FixtureVariable1**" c
where c.modified_on is not null
order by c.modified_on desc
limit 1;

-- fixture postgresql-96f6a2651b4a146f1bac
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
select
  a.unit_id as amis_unit_id
from "**FixtureVariable1**" a
where lower(trim(a.unit_name)) = @unit_key
  and a.__status & (2|4) = 0
order by a.created_date nulls last, a.unit_id
limit 1

-- fixture postgresql-97bcda494fafb4981c9b
select 
  s.__id              as __from_id,
  t.__id,
  i.inventory_item_id as __destination_id
from "__hss_spo_total_inventories" s
left join "__hss_spo_misaa_product_variants" t on t.variant_id = s.variant_id
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select lower(trim(inventory_item_code)) as inventory_item_code_key,
         min(inventory_item_id)           as inventory_item_id
  from "__hss_misa_products"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  group by 1
) i on i.inventory_item_code_key = lower(trim(t.sku))

-- fixture postgresql-98ecef38031a4eca3b59
SELECT 
  c.__id as customer_item_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** c ON c.code = v.code
where v.__id = @__id

-- fixture postgresql-9acae15836577dc304e2
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
select p.modified_on as date_modified
from "__hss_spo_misaa_product_variants" p
where p.modified_on is not null
  and not exists (
    select 1
    from "__hss__profile_settings" s
    where s.key = 'fixture'
      and s.area = 'fixture'
      and upper(trim(s.value)) = 'fixture'
      and s.__status & (2 | 4) = 0
  )
order by p.modified_on desc
limit 1;

-- fixture postgresql-9c749afe503046a3737f
SELECT 
  v.__id as vendor_item_id
FROM **FixtureVariable1** c
LEFT JOIN **FixtureVariable2** v ON LOWER(TRIM(v.code)) = LOWER(TRIM(c.code))
where c.__id = @__id

-- fixture postgresql-a11e0333cfca7baa2d2d
SELECT
  o.__id AS __from_id,
  v.__id,
  COALESCE(p2.inventory_item_code, p.inventory_item_code) AS __destination_id
FROM __hss_spo_mia_sales_orders o
LEFT JOIN __hss_spo_sales_orders_lines v ON v.order_id = o.id
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
LEFT JOIN __hss_spo_misaa_product_variants pv
    ON pv.variant_id = v.variant_id AND COALESCE(pv.status,'') != 'fixture' AND pv.__status & 4 = 0
LEFT JOIN __hss_spo_misaa_product_variants pv2
    ON pv2.variant_id = v.pack_size_root_id AND COALESCE(pv2.status,'') != 'fixture' AND pv2.__status & 4 = 0
-- fixture
-- fixture
-- fixture
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM __hss_misa_products
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p ON p.inventory_item_code_key = LOWER(TRIM(pv.sku))
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM __hss_misa_products
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p2 ON p2.inventory_item_code_key = LOWER(TRIM(pv2.sku))

-- fixture postgresql-a6556242d2fd429949ad
SELECT
  p.__destination_id     as ref_detail_id,
  i.inventory_item_id    as inventory_item_id,
  i.unit_id              as unit_id,
  p.quantity             as quantity,
  p.price                as price,
  p.title                as title,
  p.sku                  as sku,
  i.unit_name            as unit_name,
  case when v2.modified_on != p2.purchase_order_modified_on then 3 else 2 end as state          -- fixture
FROM "__hss_spo_purchase_order_confirms" v
LEFT JOIN "__hss_spo_purchase_order_track_for_changes" v2 on v.id = v2.id
LEFT JOIN "__hss_spo_purchase_order_line_items" p on v.id = p.purchase_order_id and p.__destination_id is not null and p.__destination_id != '{}'
LEFT JOIN "__hss_spo_purchase_order_line_items_track_for_changes" p2 on p.item_id = p2.item_id
LEFT JOIN "__hss_misa_products" i ON p.sku = i.inventory_item_code
LEFT JOIN "__hss__locations_mapping_v2" l ON p.purchase_order_location_id = l.sapo_location_id AND l.__status & (2|4) = 0
WHERE v.__id = @__id

-- fixture postgresql-a9e3ba3dfe5d83ba2945
SELECT 
  v.amis_stock_id   as tf_stock_id,
  v.amis_stock_code as tf_stock_code
FROM "__hss__locations_mapping_v2" v
where  v.__status & (2|4) = 0 and v.sapo_location_id = @location_id

-- fixture postgresql-aa769874a177e2eb1f3a
select 
  key,
  value
from "**FixtureVariable1**" 
where key = 'fixture'
  or key = 'fixture'

-- fixture postgresql-ae8d709e635699cf2539
-- fixture
-- fixture
-- fixture
SELECT 
  a.inventory_item_id AS inventory_item_id
FROM "**FixtureVariable1**" i
JOIN "**FixtureVariable2**" v ON v.variant_id = i.variant_id
JOIN (
  select lower(trim(inventory_item_code)) as inventory_item_code_key,
         min(inventory_item_id)           as inventory_item_id
  from "**FixtureVariable3**"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  group by 1
) a ON a.inventory_item_code_key = lower(trim(v.sku))
where i.__id = @__id

-- fixture postgresql-ae9fc2448c4d1720bbaa
select 
  s.__id                                         as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_purchase_order_refunds" s
left join "__hss_spo_purchase_order_refund_line_items" t on t.purchase_order_id = s.purchase_order_id

-- fixture postgresql-af08fc12bc7a368208ac
select
  coalesce(
    (select u.__destination_id
       from "**FixtureVariable1**" u
      where u.unit_key = lower(trim(@unit))
        and coalesce(u.__destination_id, '') <> ''
      limit 1),
    (select a.unit_id
       from "**FixtureVariable2**" a
      where lower(trim(a.unit_name)) = lower(trim(@unit))
        and a.__status & (2|4) = 0
      limit 1)
  ) as amis_unit_id,
  trim(@unit) as amis_unit_name

-- fixture postgresql-b068b7a1675a46d91b90
select 
  s.__id            as __from_id,
  t.__id,
  i.inventory_item_id as __destination_id
from "**FixtureVariable1**" s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "**FixtureVariable2**" t on t.sku = s.sku and COALESCE(t.status,'') != 'fixture' and t.__status & 4 = 0
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select lower(trim(inventory_item_code)) as inventory_item_code_key,
         min(inventory_item_id)           as inventory_item_id
  from "**FixtureVariable3**"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  group by 1
) i on i.inventory_item_code_key = lower(trim(t.sku))

-- fixture postgresql-b16101e968032b9385a7
select
  coalesce(
    (select u.__destination_id
       from "__hss_spo_misaa_units" u
      where u.unit_key = lower(trim(@unit))
        and coalesce(u.__destination_id, '') <> ''
      limit 1),
    (select a.unit_id
       from "__hss_misa_units" a
      where lower(trim(a.unit_name)) = lower(trim(@unit))
        and a.__status & (2|4) = 0
      order by a.created_date nulls last, a.unit_id
      limit 1)
  ) as amis_unit_id,
  trim(@unit) as amis_unit_name

-- fixture postgresql-b2da1eddfa48e2b6be35
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
       on t.unit_key = lower(trim(s.unit))
      and coalesce(t.__destination_id, '') <> ''
      and t.__status & (2|4) = 0
-- fixture
-- fixture
-- fixture
where coalesce(s.status, '') <> 'fixture'
  and coalesce(s.sellable, '') <> 'fixture'
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
  and coalesce(s.packsize, '') <> 'fixture'

-- fixture postgresql-b308aa68b552a3090273
select 
  s.__id                          as __from_id,
  i.__id,
  i.unit_id                      as __destination_id
from "__hss_spo_purchase_order_refund_line_items" s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "__hss_spo_misaa_product_variants" t on t.sku = s.sku and COALESCE(t.status,'') != 'fixture' and t.__status & 4 = 0
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select distinct on (lower(trim(inventory_item_code)))
         lower(trim(inventory_item_code)) as inventory_item_code_key,
         __id,
         unit_id,
         unit_name
  from "__hss_misa_products"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  order by lower(trim(inventory_item_code)), inventory_item_id
) i
       on i.inventory_item_code_key = lower(trim(t.sku))
      and regexp_replace(lower(trim(normalize(t.unit,      NFC))),'{}','','fixture')
        = regexp_replace(lower(trim(normalize(i.unit_name, NFC))),'{}','','fixture')
      -- fixture
      -- fixture
      -- fixture
      and regexp_replace(lower(trim(normalize(t.unit,      NFC))),'{}','','fixture') <> ''

-- fixture postgresql-b583a2b89d8402b33082
SELECT 
  o.__id AS __from_id,
  COALESCE(m.__id, c.__id) AS __id,
  COALESCE(m.amis_account_object_id, c.__destination_id) AS __destination_id
FROM __hss_spo_pos_sales_orders o
LEFT JOIN __hss_spo_customers c
  ON o.customer_id = c.id AND c.__destination_id != '{}'
LEFT JOIN __hss_spo_default_customer_mappings m
  ON  m.sapo_order_source_id = o.source_id

-- fixture postgresql-b5ea56aa23260c32e305
select 
  p.__id                    as id 
from "__hss_spo_total_inventories" p 
where 
  p.sku = @sku

-- fixture postgresql-b96c09c4482d4b4eff0b
select coalesce(nullif(trim(max(value)), ''), 'fixture') as tf_alt_refno_prefix
from "**FixtureVariable1**"
where key = 'fixture' and __status & (2|4) = 0

-- fixture postgresql-bd9f3939a5e86205c7e3
SELECT 
  v.amis_stock_id   as tf_stock_id,
  v.amis_stock_code as tf_stock_code
FROM "**FixtureVariable1**" v
where  v.__status & (2|4) = 0 and v.sapo_location_id = @location_id

-- fixture postgresql-c01f0abf84f1ec7c8d6a
select
  s.__id              as __from_id,
  t.__id,
  v.account_object_id as __destination_id
from "__hss_spo_purchase_orders_2" s
left join "__hss_spo_suppliers" t on t.id = s.supplier_id and t.__destination_id != '{}'
left join (
  select
    lower(trim(account_object_code)) as account_object_code_key,
    min(account_object_id)           as account_object_id
  from "__hss_misa_vendor"
  -- fixture
  where account_object_code is not null and trim(account_object_code) != ''
    and (__status & 2) = 0
  group by 1
) v on v.account_object_code_key = lower(trim(t.code))

-- fixture postgresql-c0e01428c4472b3493b1
SELECT
  v.key,
  v.value
FROM **FixtureVariable1** v
where v.area = 'fixture'

-- fixture postgresql-c3958b2cedaef7dad187
select 
  s.__id            as __from_id,
  t.__id,
  i.inventory_item_id as __destination_id
from "__hss_spo_purchase_order_refund_line_items" s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "__hss_spo_misaa_product_variants" t on t.sku = s.sku and COALESCE(t.status,'') != 'fixture' and t.__status & 4 = 0
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select lower(trim(inventory_item_code)) as inventory_item_code_key,
         min(inventory_item_id)           as inventory_item_id
  from "__hss_misa_products"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  group by 1
) i on i.inventory_item_code_key = lower(trim(t.sku))

-- fixture postgresql-c3e46f96a0353410be06
select 
  s.__id                                     as      __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" s2 on s.id = s2.id
left join "**FixtureVariable3**" t2 on t2.purchase_order_id = s2.id and t2.purchase_order_modified_on = s2.modified_on
left join "**FixtureVariable4**" t on t.item_id = t2.item_id and t.__status = 0

-- fixture postgresql-c42d75cc2bd513a55aed
select 
  s.__id              as   __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.id and t.__status = 0

-- fixture postgresql-c76c154d2e8770a565b8
select
  s.__id              as __from_id,
  t.__id,
  v.account_object_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.supplier_id and t.__destination_id != '{}'
left join (
  select
    lower(trim(account_object_code)) as account_object_code_key,
    min(account_object_id)           as account_object_id
  from "**FixtureVariable3**"
  -- fixture
  where account_object_code is not null and trim(account_object_code) != ''
    and (__status & 2) = 0
  group by 1
) v on v.account_object_code_key = lower(trim(t.code))

-- fixture postgresql-cc0a0f9c4161d95242ab
SELECT
  t.inventory_item_id      AS inventory_item_id,
  l.amis_stock_code        AS stock_code,
  l.amis_stock_id          AS stock_id,
  t.unit_name              AS unit_name,
  t.unit_id                AS unit_id,
  m.misaamis_ref_detail_id AS misaamis_ref_detail_id
FROM "__hss_spo_purchase_order_line_items" v
LEFT JOIN "__hss_misa_products" t ON v.sku = t.inventory_item_code
LEFT JOIN "__hss__locations_mapping_v2" l ON v.purchase_order_location_id = l.sapo_location_id AND l.__status & (2|4) = 0
LEFT JOIN "__hss_spo_purchase_order_line_items_mappings" m  ON v.item_id = m.sapoomni_line_item_id AND m.__status & (2|4) = 0
WHERE v.__id = @__id

-- fixture postgresql-cd9db713c4dcd416d80f
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_mia_sales_orders" s
left join "__hss__locations_mapping_v2" t on t.sapo_location_id = s.location_id AND t.__status & (2|4) = 0

-- fixture postgresql-ce714253b6b845979dd3
SELECT 
  v.__id as vendor_item_id
FROM __hss_spo_customers c
LEFT JOIN __hss_spo_suppliers v ON LOWER(TRIM(v.code)) = LOWER(TRIM(c.code))
where c.__id = @__id

-- fixture postgresql-d395a3d97a1c5abfdf20
-- fixture
-- fixture
-- fixture
SELECT 
  a.inventory_item_id AS inventory_item_id
FROM "__hss_spo_total_inventories" i
JOIN "__hss_spo_misaa_product_variants" v ON v.variant_id = i.variant_id
JOIN (
  select lower(trim(inventory_item_code)) as inventory_item_code_key,
         min(inventory_item_id)           as inventory_item_id
  from "__hss_misa_products"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  group by 1
) a ON a.inventory_item_code_key = lower(trim(v.sku))
where i.__id = @__id

-- fixture postgresql-d3a9c7e05f1a2191b784
UPDATE 
  __hss_spo_sales_orders_lines
SET __status = 0
WHERE order_id = @order_id;
SELECT @order_id AS id

-- fixture postgresql-d5b72bf7eea5858400b6
SELECT 
  v.key,
  v.value
FROM "**FixtureVariable1**" v
WHERE v.area = 'fixture' AND (v.__status & (2|4)) = 0

-- fixture postgresql-d6de7b44d1d427b07023
with u as (
  select lower(trim(v.unit)) as unit_key,
         min(trim(v.unit))   as unit_name,
         count(*)::text      as variant_count,
         regexp_replace(lower(trim(normalize(v.unit,NFC))),'{}','','fixture') as nk
  from "__hss_spo_misaa_product_variants" v
  where coalesce(trim(v.unit), '') <> ''
    and coalesce(v.status, '') <> 'fixture'
    and coalesce(v.sellable, '') <> 'fixture'
    and v.__status & 4 = 0
  group by 1, 4
)
select u.unit_key, u.unit_name, u.variant_count,
       u.nk as unit_key_normalized,
       case when exists (select 1 from "__hss_misa_units" a
    where regexp_replace(lower(trim(normalize(a.unit_name,NFC))),'{}','','fixture')=u.nk
      and lower(trim(a.unit_name)) <> u.unit_key
      and a.__status & (2|4) = 0)
       then 'fixture' else 'fixture' end as has_amis_near_duplicate
from u

-- fixture postgresql-d96e079ffe0ef7a1c240
SELECT 
  v.value AS tf_wholesale_source_id
FROM "**FixtureVariable1**" v
WHERE v.area = 'fixture' 
  AND (v.__status & (2|4)) = 0
  AND v.key = 'fixture'

-- fixture postgresql-da8e26551188b2db8241
select 
   value                   as tf_purchase_purpose_id
 from "__hss__profile_settings" 
 where key = 'fixture' and __status & (2|4) = 0

-- fixture postgresql-da91b6ff5362012c6c41
WITH refund_per_item AS (
  SELECT
    rl.id              AS item_id, SUM(rl.refund_line_item_quantity::numeric)   AS refunded_quantity
  FROM "**FixtureVariable1**" rl
  GROUP BY rl.id )
SELECT 
  v.sku               AS inventory_item_code,
  t.inventory_item_id AS inventory_item_id,
  v.title             AS description,
  l.amis_stock_code   AS stock_code,
  l.amis_stock_id     AS stock_id,
  t.unit_name         AS unit_name,
  (v.quantity::numeric - COALESCE(r.refunded_quantity::numeric, 0)) AS quantity,
  v.price             AS price,
  t.unit_id           AS unit_id
FROM "**FixtureVariable2**" v
LEFT JOIN refund_per_item r ON r.item_id = v.item_id
LEFT JOIN "**FixtureVariable3**" t ON v.sku = t.inventory_item_code
LEFT JOIN "**FixtureVariable4**" l ON v.purchase_location_id = l.sapo_location_id AND l.__status & (2|4) = 0
WHERE v.purchase_order_id = @id AND (v.quantity::numeric - COALESCE(r.refunded_quantity::numeric, 0)) > 0

-- fixture postgresql-db7c6b67070bf7f9f70e
SELECT 
    uuid_generate_v4() AS ref_detail_id,
    v.line_amount::numeric,
    v.price::numeric,
    v.is_packsize,
    v.pack_size_quantity::numeric,
    v.quantity::numeric,
    p.inventory_item_name,
    p.inventory_item_code,
    p.inventory_item_id,
    p.unit_name,
    p.unit_id,
    p2.inventory_item_name AS root_inventory_item_name,
    p2.inventory_item_code AS root_inventory_item_code,
    p2.inventory_item_id AS root_inventory_item_id,
    p2.unit_name AS root_unit_name,
    p2.unit_id AS root_unit_id,
    l.amis_stock_code AS stock_code,
    l.amis_stock_id   AS stock_id
FROM __hss_spo_sales_orders_lines v
INNER JOIN __hss_spo_mia_sales_orders o
  ON v.order_id = o.id 
  AND o.modified_on = v.order_modified_on
LEFT JOIN __hss_spo_misaa_product_variants s 
  ON s.variant_id = v.pack_size_root_id
LEFT JOIN __hss_misa_products p 
  ON LOWER(v.sku) = LOWER(p.inventory_item_code)
  AND LOWER(COALESCE(p.inactive, 'fixture')) = 'fixture'
LEFT JOIN __hss_misa_products p2
  ON LOWER(s.sku) = LOWER(p2.inventory_item_code)
  AND LOWER(COALESCE(p2.inactive, 'fixture')) = 'fixture'
LEFT JOIN "__hss__locations_mapping_v2" l 
  ON o.location_id = l.sapo_location_id 
AND l.__status & (2|4) = 0
WHERE v.order_id = @id

-- fixture postgresql-dbe0ec85b48abf5aa6d4
select 
  s.__id            as __from_id,
  t.__id,
  i.inventory_item_id as __destination_id
from "__hss_spo_purchase_order_line_items" s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "__hss_spo_misaa_product_variants" t on t.sku = s.sku and COALESCE(t.status,'') != 'fixture' and t.__status & 4 = 0
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join (
  select lower(trim(inventory_item_code)) as inventory_item_code_key,
         min(inventory_item_id)           as inventory_item_id
  from "__hss_misa_products"
  where inventory_item_code is not null and trim(inventory_item_code) != ''
    and __status & (2|4) = 0
  group by 1
) i on i.inventory_item_code_key = lower(trim(t.sku))

-- fixture postgresql-dc5b1425921839efb1a5
SELECT 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
FROM "__hss_spo_sales_orders_lines" s
LEFT JOIN "__hss_spo_mia_sales_orders" t on t.id = s.order_id

-- fixture postgresql-de86f1139b1132ccf1c8
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "__hss_spo_mia_sales_orders" _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-df666b5cdd0850141471
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
select p.modified_on as date_modified
from "__hss_spo_misaa_products" p
where p.modified_on is not null
  and not exists (
    select 1
    from "__hss__profile_settings" s
    where s.key = 'fixture'
      and s.area = 'fixture'
      and upper(trim(s.value)) = 'fixture'
      and s.__status & (2 | 4) = 0
  )
order by p.modified_on desc
limit 1;

-- fixture postgresql-e0c0512aca3d5c8811c1
SELECT 
  v.inventory_category_id as amis_inventory_category_id,
  v.inventory_category_code as amis_inventory_category_code,
  v.inventory_category_name as amis_inventory_category_name
FROM **FixtureVariable1** pv
LEFT JOIN **FixtureVariable2** p ON pv.product_id = p.id
LEFT JOIN **FixtureVariable3** v ON p.category = v.inventory_category_code
where pv.__id = @__id

-- fixture postgresql-e179f459ff57b080898b
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" s2 on s.id = s2.id
left join "**FixtureVariable3**" t2 on t2.purchase_order_id = s2.id and t2.purchase_order_modified_on = s2.modified_on
left join "**FixtureVariable4**" t on t.item_id = t2.item_id and t.__status = 0

-- fixture postgresql-e351f86eaa51c37809dc
with u as (
  select lower(trim(v.unit)) as unit_key,
         min(trim(v.unit))   as unit_name,
         count(*)::text      as variant_count,
         regexp_replace(lower(trim(normalize(v.unit,NFC))),'{}','','fixture') as nk
  from "**FixtureVariable1**" v
  where coalesce(trim(v.unit), '') <> ''
    and coalesce(v.status, '') <> 'fixture'
    and coalesce(v.sellable, '') <> 'fixture'
    and v.__status & 4 = 0
  group by 1, 4
)
select u.unit_key, u.unit_name, u.variant_count,
       u.nk as unit_key_normalized,
       case when exists (select 1 from "**FixtureVariable2**" a
    where regexp_replace(lower(trim(normalize(a.unit_name,NFC))),'{}','','fixture')=u.nk
      and lower(trim(a.unit_name)) <> u.unit_key
      and a.__status & (2|4) = 0)
       then 'fixture' else 'fixture' end as has_amis_near_duplicate
from u

-- fixture postgresql-e5fcd2a982ba4ab3f50e
SELECT
  (SELECT v.account_object_id FROM "__hss_misa_vendor" v
   WHERE LOWER(TRIM(v.account_object_code)) = LOWER(TRIM(suppliers.code))
     AND (v.__status & 2) = 0 -- fixture
   ORDER BY v.account_object_id LIMIT 1) AS misa_account_object_id,
  suppliers.name             AS misa_account_object_name,
  suppliers.code             AS misa_account_object_code,
  suppliers.address_address1 AS misa_account_object_address1,
  suppliers.address_address2 AS misa_account_object_address2,
  suppliers.address_ward     AS misa_account_object_address_ward,
  suppliers.address_district AS misa_account_object_address_district,
  suppliers.address_city     AS misa_account_object_address_city,
  suppliers.address_country  AS misa_account_object_address_country
FROM "__hss_spo_suppliers" suppliers
WHERE suppliers.id = @supplier_id

-- fixture postgresql-e68d604a76fab628e12e
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_pos_sales_orders" s
left join "__hss__locations_mapping_v2" t on t.sapo_location_id = s.location_id AND t.__status & (2|4) = 0

-- fixture postgresql-e8593951da4ceda64bff
SELECT 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t on t.id = s.order_id

-- fixture postgresql-e9a60b0d7d21a74ffe0a
SELECT 
  s.__id AS __from_id,
  t.__id,
  COALESCE(p2.inventory_item_code, p.inventory_item_code) AS __destination_id
FROM "__hss_spo_return_orders" s
LEFT JOIN "__hss_spo_return_order_lines" t ON t.order_return_id = s.id
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
LEFT JOIN "__hss_spo_misaa_product_variants" pv
    ON pv.variant_id = t.variant_id AND COALESCE(pv.status,'') != 'fixture' AND pv.__status & 4 = 0
LEFT JOIN "__hss_spo_misaa_product_variants" pv2
    ON pv2.variant_id = t.pack_size_root_id AND COALESCE(pv2.status,'') != 'fixture' AND pv2.__status & 4 = 0
-- fixture
-- fixture
-- fixture
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM "__hss_misa_products"
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p ON p.inventory_item_code_key = LOWER(TRIM(pv.sku))
LEFT JOIN (
  SELECT LOWER(TRIM(inventory_item_code)) AS inventory_item_code_key,
         MIN(inventory_item_code)         AS inventory_item_code
  FROM "__hss_misa_products"
  WHERE inventory_item_code IS NOT NULL AND TRIM(inventory_item_code) != ''
    AND __status & (2|4) = 0
  GROUP BY 1
) p2 ON p2.inventory_item_code_key = LOWER(TRIM(pv2.sku))

-- fixture postgresql-ea0e689e4fbda148ee8a
SELECT 
    uuid_generate_v4() AS ref_detail_id,
    v.line_amount::numeric,
    v.price::numeric,
    v.is_packsize,
    v.pack_size_quantity::numeric,
    v.quantity::numeric,
    p.inventory_item_name,
    p.inventory_item_code,
    p.inventory_item_id,
    p.unit_name,
    p.unit_id,
    p2.inventory_item_name AS root_inventory_item_name,
    p2.inventory_item_code AS root_inventory_item_code,
    p2.inventory_item_id AS root_inventory_item_id,
    p2.unit_name AS root_unit_name,
    p2.unit_id AS root_unit_id,
    l.amis_stock_code AS stock_code,
    l.amis_stock_id   AS stock_id
FROM **FixtureVariable1** v
INNER JOIN **FixtureVariable2** o
  ON v.order_id = o.id 
  AND o.modified_on = v.order_modified_on
LEFT JOIN **FixtureVariable3** s 
  ON s.variant_id = v.pack_size_root_id
LEFT JOIN **FixtureVariable4** p 
  ON LOWER(v.sku) = LOWER(p.inventory_item_code)
  AND LOWER(COALESCE(p.inactive, 'fixture')) = 'fixture'
LEFT JOIN **FixtureVariable4** p2
  ON LOWER(s.sku) = LOWER(p2.inventory_item_code)
  AND LOWER(COALESCE(p2.inactive, 'fixture')) = 'fixture'
LEFT JOIN "**FixtureVariable5**" l 
  ON o.location_id = l.sapo_location_id 
AND l.__status & (2|4) = 0
WHERE v.order_id = @id

-- fixture postgresql-eac094953735437757b3
select
  lower(trim(v.unit)) as unit_key,
  min(trim(v.unit))   as unit_name,
  count(*)::text      as variant_count
from "**FixtureVariable1**" v
where coalesce(trim(v.unit), '') <> ''
  and coalesce(v.status, '') <> 'fixture'
  and coalesce(v.sellable, '') <> 'fixture'
  and v.__status & 4 = 0
group by lower(trim(v.unit))

-- fixture postgresql-ecc808fab2ac46e81308
SELECT 
  COALESCE(m.amis_account_object_id, c.__destination_id) AS tf_account_object_id,
  COALESCE(m.amis_account_object_code, c.code) AS tf_account_object_code,
  COALESCE(m.amis_account_object_name, c.name) AS tf_account_object_name,
  CASE WHEN m.amis_account_object_id IS NOT NULL THEN '' ELSE c.address END AS tf_account_object_address
FROM **FixtureVariable1** c
LEFT JOIN **FixtureVariable2** o 
  ON o.id = @order_id
LEFT JOIN **FixtureVariable3** m
  ON  m.sapo_order_source_id = o.source_id
where c.id = @customer_id;

-- fixture postgresql-efcdf1ce1b2a55867351
SELECT 
  v.description     AS product_description     
FROM "__hss_spo_misaa_products" v
where v.id = @product_id

-- fixture postgresql-f33c8004ec68f71adfc7
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sapo_location_id = s.location_id AND t.__status & (2|4) = 0

-- fixture postgresql-f3626400f1c681d3dc68
SELECT 
  v.receipt_processed_on     AS receipt_date
FROM "**FixtureVariable1**" v
WHERE v.purchase_order_id = @id 
ORDER BY v.receipt_processed_on DESC 
LIMIT 1

-- fixture postgresql-f56a9995bc456ce15f66
SELECT 
  v.value AS tf_pos_source_id
FROM __hss__profile_settings v
WHERE v.key = 'fixture' 
  AND v.area = 'fixture'
  AND v.__status & (2|4) = 0

-- fixture postgresql-f57b896f79f6279807ae
SELECT
  p.__destination_id     as ref_detail_id,
  i.inventory_item_id    as inventory_item_id,
  i.unit_id              as unit_id,
  p.quantity             as quantity,
  p.price                as price,
  p.title                as title,
  p.sku                  as sku,
  i.unit_name            as unit_name,
  case when v2.modified_on != p2.purchase_order_modified_on then 3 else 2 end as state          -- fixture
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" v2 on v.id = v2.id
LEFT JOIN "**FixtureVariable3**" p on v.id = p.purchase_order_id and p.__destination_id is not null and p.__destination_id != '{}'
LEFT JOIN "**FixtureVariable4**" p2 on p.item_id = p2.item_id
LEFT JOIN "**FixtureVariable5**" i ON p.sku = i.inventory_item_code
LEFT JOIN "**FixtureVariable6**" l ON p.purchase_order_location_id = l.sapo_location_id AND l.__status & (2|4) = 0
WHERE v.__id = @__id

-- fixture postgresql-f5d64bc1377af78a78f2
SELECT 
    m.amis_account_object_id AS tf_account_object_id,
    m.amis_account_object_code AS tf_account_object_code,
    m.amis_account_object_name AS tf_account_object_name,
    '' AS tf_account_object_address  -- fixture
FROM **FixtureVariable1** m
WHERE m.sapo_order_source_id = @source_id
UNION ALL
SELECT 
    c.__destination_id AS tf_account_object_id,
    c.code AS tf_account_object_code,
    c.name AS tf_account_object_name,
    c.address AS tf_account_object_address
FROM **FixtureVariable2** c
WHERE c.id = @customer_id
  AND NOT EXISTS (
      SELECT 1 
      FROM **FixtureVariable1** m 
      WHERE m.sapo_order_source_id = @source_id
  )

-- fixture postgresql-f72e7bfddf45a9d44708
SELECT 
  COALESCE(m.amis_account_object_id, c.__destination_id) AS tf_account_object_id,
  COALESCE(m.amis_account_object_code, c.code) AS tf_account_object_code,
  COALESCE(m.amis_account_object_name, c.name) AS tf_account_object_name,
  CASE WHEN m.amis_account_object_id IS NOT NULL THEN '' ELSE c.address END AS tf_account_object_address
FROM __hss_spo_customers c
LEFT JOIN __hss_spo_mia_sales_orders o 
  ON o.id = @order_id
LEFT JOIN __hss_spo_default_customer_mappings m
  ON  m.sapo_order_source_id = o.source_id
where c.id = @customer_id;

-- fixture postgresql-fa1f181c502e26c77223
SELECT 
  v.value AS tf_wholesale_source_id
FROM "__hss__profile_settings" v
WHERE v.area = 'fixture' 
  AND (v.__status & (2|4)) = 0
  AND v.key = 'fixture'

