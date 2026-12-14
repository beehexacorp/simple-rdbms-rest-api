-- fixture postgresql-03c04c9712d6c066a734
select 
  s.__id                     as __from_id,
  t.__id,
  t.__destination_id  
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_sku = s.sku
where t.__destination_id != '{}'

-- fixture postgresql-05212543f7bd0894c470
SELECT 
  s.__id AS __from_id,
  COALESCE(t.__id, s.__id) AS __id,
  CASE WHEN s.customer_id IS NULL 
    THEN (SELECT value FROM "**FixtureVariable1**" WHERE key = 'fixture') 
    ELSE t.__destination_id 
    END AS __destination_id
FROM "**FixtureVariable2**" s
LEFT JOIN "**FixtureVariable3**" t ON t.id = s.customer_id

-- fixture postgresql-05982b2a547c366ae250
SELECT 
  value
FROM "**FixtureVariable1**" 
WHERE 
  key = 'fixture'
LIMIT 1

-- fixture postgresql-0674bb22c21356163e1b
select to_char(p.product_updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from "**FixtureVariable1**" p
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-094404734a7db78b3094
SELECT 
  value                         AS config_owner_id
FROM "**FixtureVariable1**" 
WHERE key = 'fixture'
AND __status & (2|4) = 0

-- fixture postgresql-0cfdea72da502759e1c9
SELECT 
  v.__destination_id                      AS zoho_sales_order_id
FROM "**FixtureVariable1**" v
where v.id = @order_id

-- fixture postgresql-0d6a28c965a6797147fe
select to_char(p.product_updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from "__hss_spv_zd_products" p
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-12f82bced18c96ab946a
SELECT 
  id
FROM "**FixtureVariable1**" 
WHERE 
  product_code = @sku 
LIMIT 1

-- fixture postgresql-135130d698208cc8c1e2
SELECT 
  s.sku as tf_sku, 
  p.variant_id as tf_variant_id, 
  p.product_id as tf_product_id,
  p.variant_image_id as tf_variant_image_id
FROM __hss_packhaioms_shopline_products s
LEFT JOIN __hss_shopline_product_variants p ON s.sku = p.variant_sku AND p.__destination_id IS DISTINCT FROM '{}'
WHERE s.__id = @__id
LIMIT 1

-- fixture postgresql-17ec3b78890d2e29be98
SELECT 
  a.subdistrict_short_th AS tf_subdistrict_th,
  a.district_short_th AS tf_district_th,
  a.province_th AS tf_province_th
FROM __hss_packhai_address_mappings a
WHERE
  (
    @shipping_address_district = a.subdistrict_short_en
    AND @shipping_address_city = a.district_short_en
    AND @shipping_address_province = a.province_en
  )
  OR 
  (
    @shipping_address_district = a.subdistrict_short_th
    AND @shipping_address_city = a.district_short_th
    AND @shipping_address_province = a.province_th
  )

-- fixture postgresql-187083727aa56abe2944
select 
  s.__id                     as __from_id,
  COALESCE(t.__id, li.__id)  as __id,
  case when t.__destination_id is null 
    then (select value from "__hss__profile_configs" where key = 'fixture' and __status & (2|4) = 0)
    else t.__destination_id
    end as __destination_id
from "__hss_sl_sales_order" s
left join "__hss__order_line_items" li on li.order_id = s.id
left join "__hss_spa_zd_product_variants" t on t.variant_id = li.variant_id

-- fixture postgresql-1a218d3e03bc2bcd07b6
WITH line_discounts AS (
  SELECT
      app.order_id,
      da.line_item_id,
      SUM(COALESCE(da.discount_amount::decimal, 0)) AS total_line_discount_amount
  FROM **FixtureVariable1** app
  INNER JOIN **FixtureVariable2** da 
      ON da.order_id = app.order_id 
      AND da.discount_application_index = app.index
  WHERE app.order_id = @id
      AND app.target_type = 'fixture'
      AND app.target_selection != 'fixture'
  GROUP BY app.order_id, da.line_item_id
)
SELECT
    li.sku AS tf_sku,
    li.name AS tf_product_name,
    li.quantity AS tf_quantity,
    li.price,
    CASE WHEN d.total_line_discount_amount IS NOT NULL 
        AND d.total_line_discount_amount > 0
        AND li.quantity IS NOT NULL
        AND li.quantity::decimal > 0
      THEN li.price::decimal - (COALESCE(d.total_line_discount_amount, 0) / NULLIF(li.quantity::decimal, 0))
      ELSE li.price::decimal
    END as tf_unit_price,
    li.image_url AS tf_image_url
FROM **FixtureVariable3** li
LEFT JOIN line_discounts d on li.order_id = d.order_id and li.line_item_id = d.line_item_id
WHERE li.order_id = @id;

-- fixture postgresql-1b17fe21c5af1a48e841
select to_char(p.updated_datetime::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from "__hss_pk_sl_sales_order_shipments" p
where p.updated_datetime IS NOT NULL
order by p.updated_datetime desc
limit 1;

-- fixture postgresql-1e4dc72e7d32516f0287
SELECT 
  v.pay_status                         as cf_payment_status,
  v.processed_at                       as cf_payment_date
FROM "**FixtureVariable1**" v
where exists (
  select 1 
  from "**FixtureVariable2**"  c 
  where 
    c.id = v.order_id
    and c.__id = @__id
)

-- fixture postgresql-2363200d3630b88c5e3d
SELECT 
  o.id as tf_shopline_order_id
FROM __hss_packhai_sales_order_payments v
LEFT JOIN __hss_shopline_sales_orders o ON v.reference_number = o.order_name
WHERE v.__id = @__id

-- fixture postgresql-275bd543c10d849363fa
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_name = s.reference_number

-- fixture postgresql-2977252d098bff8563b0
select 
  pm.value                            as shopline_value,
  m.zoho_desk_product_metafield_key   as zoho_desk_key
from "__hss_sl_zhd_product_metafields" pm 
left join "__hss__product_metafiled_mappings" m on pm.key = m.shopline_product_metafield_key
where m.__status & (2|4) = 0 and pm.owner_id = @owner_id

-- fixture postgresql-2a1e2cca97e0bfc299f2
WITH line_discounts AS (
  SELECT
      app.order_id,
      da.line_item_id,
      SUM(COALESCE(da.discount_amount::decimal, 0)) AS total_line_discount_amount
  FROM __hss_shopline_order_discount_applications app
  INNER JOIN __hss_shopline_line_item_discount_allocations da 
      ON da.order_id = app.order_id 
      AND da.discount_application_index = app.index
  WHERE app.order_id = @id
      AND app.target_type = 'fixture'
      AND app.target_selection != 'fixture'
  GROUP BY app.order_id, da.line_item_id
)
SELECT
    li.sku AS tf_sku,
    li.name AS tf_product_name,
    li.quantity AS tf_quantity,
    li.price,
    CASE WHEN d.total_line_discount_amount IS NOT NULL 
        AND d.total_line_discount_amount > 0
        AND li.quantity IS NOT NULL
        AND li.quantity::decimal > 0
      THEN li.price::decimal - (COALESCE(d.total_line_discount_amount, 0) / NULLIF(li.quantity::decimal, 0))
      ELSE li.price::decimal
    END as tf_unit_price,
    li.image_url AS tf_image_url
FROM __hss_shopline_sales_order_lines li
LEFT JOIN line_discounts d on li.order_id = d.order_id and li.line_item_id = d.line_item_id
WHERE li.order_id = @id;

-- fixture postgresql-2abd5cf55bc192ecd7a0
SELECT 
  v.discount_amount::double precision AS tf_shipping_discount_amount
FROM __hss_shopline_order_shipping_lines v
WHERE v.order_id = @id

-- fixture postgresql-2bffa7c627db3888b480
SELECT 
  value
FROM "__hss__profile_configs" 
WHERE 
  key = 'fixture'
LIMIT 1

-- fixture postgresql-2d96fa81cdf5f0cae531
SELECT 
  s.__id AS __from_id,
  t.__id AS __id,
  t.__destination_id AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t ON t.id = s.order_id

-- fixture postgresql-2dc0a1451cc02b865c1f
SELECT value FROM "__hss__profile_configs" WHERE key = 'fixture';

-- fixture postgresql-2eb45adb3bc656493be4
select to_char(p.updated_datetime::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**" p
where p.updated_datetime IS NOT NULL
order by p.updated_datetime desc
limit 1;

-- fixture postgresql-2fc724347e852b303ea6
SELECT 
  v.name                                            AS product_name,
  v.quantity                                        AS product_quantity,
  v.sku                                             AS product_code,
  f.fulfillment_item_fulfillment_quantity           AS fulfillment_quantity,
  f.fulfillment_updated_at                          AS fulfillment_date,
  f.fulfillment_item_fulfillment_status             AS fulfillment_status,
  pv.__destination_id                            AS zoho_desk_variant_id,
  v.price                                      AS price
FROM "__hss__order_line_items" v
LEFT JOIN "__hss_sl_order_fulfillment_line_items" f 
  ON v.line_item_id = f.fulfillment_item_id AND v.order_id = f.order_id
LEFT JOIN "__hss_spa_zd_product_variants" pv ON v.variant_id = pv.variant_id
WHERE v.order_id = @order_id

-- fixture postgresql-314ef2d63c9e37f82cdd
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_sl_zh_customer_contacts p
order by p.updated_at desc
limit 1;

-- fixture postgresql-32d8428b7b3d571fa82e
select 
  s.__id                 as __from_id,
  s.__id,
  s.variant_id                   as __destination_id
from "__hss_spa_zd_product_variants" s
where s.product_status in (select status from "__hss_spa_product_status" where __status != 2)

-- fixture postgresql-33e98205b741987e91f3
SELECT 
  s.__id              AS __from_id,
  t.__id,
  t.__destination_id  AS __destination_id
FROM "__hss__sales_order_customers" s
LEFT JOIN "__hss_sl_zh_customer_contacts" t ON t.id = s.customer_id

-- fixture postgresql-371afee112ab295e26ee
SELECT 
    v.__id                as __from_id,
    t.__id,
    t.__destination_id
  FROM "**FixtureVariable1**" v
  LEFT JOIN "**FixtureVariable2**" t on v.id = t.id

-- fixture postgresql-3c60dffdcaef3ccba559
WITH apps_all AS (
    SELECT order_id, index AS app_idx
    FROM __hss_shopline_order_discount_applications
    WHERE target_selection = 'fixture'
      AND target_type <> 'fixture'
)
SELECT
    o.id,
    o.order_name,
    COALESCE(SUM(lda.discount_amount::double precision), 0) 
      + COALESCE(o.deduct_member_point_amount::double precision, 0) AS tf_discount_amount
FROM "__hss_shopline_sales_orders" o
LEFT JOIN apps_all a ON a.order_id = o.id
LEFT JOIN __hss_shopline_line_item_discount_allocations lda
      ON lda.order_id = o.id
      AND lda.discount_application_index = a.app_idx
WHERE o.id = @id
GROUP BY o.id, o.order_name, o.deduct_member_point_amount
ORDER BY o.id;

-- fixture postgresql-416806a593b77ff6add8
SELECT 
    s.__id as __from_id,
    v.__id,
    v.variant_inventory_item_id as __destination_id
  FROM __hss_packhai_shopline_product_stocks s
  LEFT JOIN __hss_packhaioms_shopline_products p ON s.product_id = p.product_id
  LEFT JOIN __hss_shopline_product_variants v ON p.sku = v.variant_sku AND v.__destination_id IS DISTINCT FROM '{}'

-- fixture postgresql-416be7a2b8fb3f7590c1
SELECT 
  v.discount_amount::double precision AS tf_shipping_discount_amount
FROM **FixtureVariable1** v
WHERE v.order_id = @id

-- fixture postgresql-4358ddfa7a21d422e169
SELECT
  value AS tf_to_language_code
FROM __hss__profile_settings v
WHERE v.area = 'fixture' AND v.from_key = 'fixture'
  AND v.__status & (2|4) = 0

-- fixture postgresql-4468413e6745e1a0b738
SELECT 
  s.__id AS __from_id,
  COALESCE(t.__id, s.__id) AS __id,
  CASE WHEN s.customer_id IS NULL 
    THEN (SELECT value FROM "__hss__profile_configs" WHERE key = 'fixture') 
    ELSE t.__destination_id 
    END AS __destination_id
FROM "__hss_sl_sales_order" s
LEFT JOIN "__hss_sl_zh_customer_contacts" t ON t.id = s.customer_id

-- fixture postgresql-465d045baed9e969d80d
select 
  v.__destination_id as  zoho_desk_contact_id
from  "**FixtureVariable1**" v
where v.id = @customer_id

-- fixture postgresql-47d1ef3dc0d8ec623a2b
SELECT 
  v.id as zoho_desk_contact_id
FROM "**FixtureVariable1**" v
WHERE (right(v.hss_normalized_mobile, 9) = right(@hss_normalized_phone, 9)
  OR right(v.hss_normalized_phone, 9) = right(@hss_normalized_phone, 9)
  OR v.hss_normalized_email = @hss_normalized_email)
AND (v.__status & (2|4)) = 0

-- fixture postgresql-492a60f1199157665fe8
SELECT 
  SUM(v.shop_money_amount::numeric) AS total_tax
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" v ON s.id = v.order_id
WHERE s.__id = @__id

-- fixture postgresql-4b73be98857c24e3472b
select value as channel_id
from "__hss__profile_settings" p
where p.from_key = 'fixture' and area = 'fixture'
limit 1;

-- fixture postgresql-4b961ffca6f40c695027
SELECT
  value AS tf_to_language_code
FROM **FixtureVariable1** v
WHERE v.area = 'fixture' AND v.from_key = 'fixture'
  AND v.__status & (2|4) = 0

-- fixture postgresql-524bd5196b5db2f48773
SELECT 
  o.id as tf_shopline_order_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** o ON v.reference_number = o.order_name
WHERE v.__id = @__id

-- fixture postgresql-52793f6d38e4af794857
SELECT 
  created_at::timestamptz >= (
    SELECT 
      created_at
    FROM "**FixtureVariable1**"
    ORDER BY __created_at ASC
    LIMIT 1)::timestamptz AS is_valid_order_date
FROM "**FixtureVariable1**"
WHERE __id = @__id;

-- fixture postgresql-55776b125bbe521be0f8
select 
  s.__id                     as __from_id,
  t.__id,
  t.__destination_id  
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.product_id = s.owner_id

-- fixture postgresql-55903f4c5a8fa0f337ba
SELECT 
    s.__id as __from_id,
    v.__id,
    v.variant_inventory_item_id as __destination_id
  FROM **FixtureVariable1** s
  LEFT JOIN **FixtureVariable2** p ON s.product_id = p.product_id
  LEFT JOIN **FixtureVariable3** v ON p.sku = v.variant_sku AND v.__destination_id IS DISTINCT FROM '{}'

-- fixture postgresql-5719539bc1b46e41c69b
select 
  s.__id                as __from_id,
  t.__id,
  t.order_name    as __destination_id
from "__hss_packhai_sales_order_payments" s
left join "__hss_shopline_sales_orders" t on s.reference_number = t.order_name

-- fixture postgresql-5c141e9baae9bfeddc3b
DELETE FROM "__hss_packhai_sales_order_webhooks" i
WHERE 
  i.__status & 32 != 0
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @success_interval::interval))* 1000
      AND i.__destination_id is not null
    )
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @failed_interval::interval))* 1000
      AND i.__destination_id is null
    );
SELECT 1 AS result

-- fixture postgresql-5ebed3a63a125f3187e1
select department_id from 
  "__hss_zd_department_mappings"
where __status != 2

-- fixture postgresql-5f9282bafcd9863106a2
select 
  s.__id                                   as __from_id,
  t.__id,
  t.shopline_product_metafield_key         as __destination_id  
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.shopline_product_metafield_key = s.key
where t.__status & (2|4) = 0

-- fixture postgresql-662889b40688bf451ce1
select to_char(p.updated_datetime::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from "__hss_packhai_sales_order_payments" p
where p.updated_datetime IS NOT NULL
order by p.updated_datetime desc
limit 1;

-- fixture postgresql-66952894c164343bf4d7
select 
  pv.__destination_id       as zoho_desk_product_id
from "__hss_spa_zd_product_variants" pv
where pv.__destination_id != '{}' and pv.variant_sku = @sku
limit 1

-- fixture postgresql-68902483bec097e57fb8
select 
  v.__id as id  
from  "__hss__product_metafiled_headers" v
where v.__status & 2 = 0

-- fixture postgresql-6c5e82ed339a3c0e7da8
select 
  pv.__destination_id       as zoho_desk_product_id
from "**FixtureVariable1**" pv
where pv.__destination_id != '{}' and pv.variant_sku = @sku
limit 1

-- fixture postgresql-6c84f21a1f99b75ffa15
SELECT 
  v.__destination_id                      AS zoho_sales_order_id
FROM "__hss_sl_sales_order" v
where v.id = @order_id

-- fixture postgresql-6e575034f902b0cd1970
SELECT 
  s.__id              AS __from_id,
  t.__id,
  t.__destination_id  AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t ON t.id = s.customer_id

-- fixture postgresql-6e6abeb67936d0fe9178
SELECT 
    t.__destination_id as packhai_order_id
  FROM "__hss_sl_pk_sales_order_cancelleds" v
  LEFT JOIN "__hss_shopline_sales_orders" t on v.id = t.id
  where v.__id = @__id

-- fixture postgresql-72c688d137309191df64
SELECT 
  s.sku as tf_sku, 
  p.variant_id as tf_variant_id, 
  p.product_id as tf_product_id,
  p.variant_image_id as tf_variant_image_id
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** p ON s.sku = p.variant_sku AND p.__destination_id IS DISTINCT FROM '{}'
WHERE s.__id = @__id
LIMIT 1

-- fixture postgresql-730b766d11c5a1592bfd
SELECT 
  key, 
  value 
FROM "**FixtureVariable1**" 
WHERE (key = 'fixture' OR key = 'fixture') 
AND __status & (2|4) = 0

-- fixture postgresql-76413cc9c854fc082fa8
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_packhai_sales_order_payments" s
left join "__hss_shopline_sales_orders" t on t.order_name = s.reference_number

-- fixture postgresql-76cc638366fba65d3432
SELECT 
  s.__id AS __from_id,
  t.__id AS __id,
  t.__destination_id AS __destination_id
FROM "__hss_sl_order_fulfillment_line_items" s
LEFT JOIN "__hss_sl_sales_order" t ON t.id = s.order_id

-- fixture postgresql-7dd57e98ebcf521c2592
select value as channel_id
from "**FixtureVariable1**" p
where p.from_key = 'fixture' and area = 'fixture'
limit 1;

-- fixture postgresql-7f37971e134093f7609d
SELECT 
  SUM(v.quantity_available::INTEGER)                        AS tf_total
FROM **FixtureVariable1** v
WHERE EXISTS (
  SELECT 1 
  FROM **FixtureVariable1** s 
  WHERE s.__id = @__id AND s.product_id = v.product_id
)
GROUP BY v.product_id

-- fixture postgresql-848f977e8d2acfe1b435
SELECT 
  v.name                                            AS product_name,
  v.quantity                                        AS product_quantity,
  v.sku                                             AS product_code,
  f.fulfillment_item_fulfillment_quantity           AS fulfillment_quantity,
  f.fulfillment_updated_at                          AS fulfillment_date,
  f.fulfillment_item_fulfillment_status             AS fulfillment_status,
  pv.__destination_id                            AS zoho_desk_variant_id,
  v.price                                      AS price
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" f 
  ON v.line_item_id = f.fulfillment_item_id AND v.order_id = f.order_id
LEFT JOIN "**FixtureVariable3**" pv ON v.variant_id = pv.variant_id
WHERE v.order_id = @order_id

-- fixture postgresql-8907795a7715b5c8830a
SELECT 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
FROM "__hss_packhai_sales_order_payments" s
INNER JOIN "__hss__profile_settings" t 
ON t.value = s.package_status_id 
  AND t.area = 'fixture' 
  AND t.__status & (2|4) = 0

-- fixture postgresql-8d18b667fb7d06f501c3
WITH apps_all AS (
    SELECT order_id, index AS app_idx
    FROM **FixtureVariable1**
    WHERE target_selection = 'fixture'
      AND target_type <> 'fixture'
)
SELECT
    o.id,
    o.order_name,
    COALESCE(SUM(lda.discount_amount::double precision), 0) 
      + COALESCE(o.deduct_member_point_amount::double precision, 0) AS tf_discount_amount
FROM "**FixtureVariable2**" o
LEFT JOIN apps_all a ON a.order_id = o.id
LEFT JOIN **FixtureVariable3** lda
      ON lda.order_id = o.id
      AND lda.discount_application_index = a.app_idx
WHERE o.id = @id
GROUP BY o.id, o.order_name, o.deduct_member_point_amount
ORDER BY o.id;

-- fixture postgresql-95282f139a7cea80390a
SELECT 
  s.__id AS __from_id,
  t.__id,
  t.__id AS __destination_id
FROM "__hss_packhai_sales_order_webhooks" s
INNER JOIN "__hss__profile_settings" t 
  ON t.value = s.channel_name 
  AND t.from_key = 'fixture'
  AND t.area = 'fixture'

-- fixture postgresql-9a3648b34587979365ea
SELECT 
  COALESCE(
    c.__destination_id,
    (SELECT value 
      FROM "**FixtureVariable1**"
      WHERE key = 'fixture')
  ) AS zoho_desk_customer_id
FROM "**FixtureVariable2**" o
LEFT JOIN "**FixtureVariable3**" c ON o.customer_id = c.id
WHERE o.__id = @__id

-- fixture postgresql-9abf20dc5303ccf5fafa
SELECT 
  key, 
  value 
FROM "__hss__profile_configs" 
WHERE (key = 'fixture' OR key = 'fixture') 
AND __status & (2|4) = 0

-- fixture postgresql-9bfdd9260595125be183
select 
  s.__id                     as __from_id,
  t.__id,
  t.__destination_id  
from "__hss_sl_zhd_product_metafields" s
left join "__hss_spa_zd_product_variants" t on t.product_id = s.owner_id

-- fixture postgresql-9feb9e49763ac26605dd
SELECT 
  a.subdistrict_short_th AS tf_subdistrict_th,
  a.district_short_th AS tf_district_th,
  a.province_th AS tf_province_th
FROM **FixtureVariable1** a
WHERE
  (
    @shipping_address_district = a.subdistrict_short_en
    AND @shipping_address_city = a.district_short_en
    AND @shipping_address_province = a.province_en
  )
  OR 
  (
    @shipping_address_district = a.subdistrict_short_th
    AND @shipping_address_city = a.district_short_th
    AND @shipping_address_province = a.province_th
  )

-- fixture postgresql-a78a28b3be27f2906ed7
SELECT 
  COALESCE(
    c.__destination_id,
    (SELECT value 
      FROM "__hss__profile_configs"
      WHERE key = 'fixture')
  ) AS zoho_desk_customer_id
FROM "__hss_sl_sales_order" o
LEFT JOIN "__hss_sl_zh_customer_contacts" c ON o.customer_id = c.id
WHERE o.__id = @__id

-- fixture postgresql-a7e363fa989abe55908a
SELECT 
  from_key,
  to_key,
  value    
FROM __hss__profile_settings v
WHERE v.area = 'fixture'
  AND v.__status & (2|4) = 0

-- fixture postgresql-ad766c9bb62682e6801e
select 
  pm.value                            as shopline_value,
  m.zoho_desk_product_metafield_key   as zoho_desk_key
from "**FixtureVariable1**" pm 
left join "**FixtureVariable2**" m on pm.key = m.shopline_product_metafield_key
where m.__status & (2|4) = 0 and pm.owner_id = @owner_id

-- fixture postgresql-ae2c9cdec89b7a9b671d
SELECT 
    v.__id                as __from_id,
    t.__id,
    t.__destination_id
  FROM "__hss_sl_pk_sales_order_cancelleds" v
  LEFT JOIN "__hss_shopline_sales_orders" t on v.id = t.id

-- fixture postgresql-aef374ea91cd59c8318f
SELECT 
  v.name                                            AS product_name,
  v.quantity                                        AS product_quantity,
  v.sku                                             AS product_sku,
  f.fulfillment_item_fulfillment_quantity           AS fulfillment_quantity,
  f.fulfillment_updated_at                          AS fulfillment_date,
  f.fulfillment_item_fulfillment_status             AS fulfillment_status,
  pv.__destination_id                               AS zoho_desk_variant_id,
  v.price                                      AS price
FROM "__hss__order_line_items" v
LEFT JOIN "__hss_sl_order_fulfillment_line_items" f 
  ON v.line_item_id = f.fulfillment_item_id AND v.order_id = f.order_id
LEFT JOIN "__hss_spa_zd_product_variants" pv ON v.variant_id = pv.variant_id
WHERE EXISTS (
  SELECT 1 
  FROM "__hss_sl_sales_order"  c 
  WHERE 
    c.id = v.order_id
    AND c.__id = @__id
)

-- fixture postgresql-af142cd500cb0c384fd4
SELECT 
  id
FROM "**FixtureVariable1**" 
WHERE 
  phone = @phone OR email = @email 
LIMIT 1

-- fixture postgresql-b5539b9554726eada2b1
SELECT 
  p.sku as tf_sku, 
  v.variant_inventory_item_id as tf_variant_inventory_item_id, 
  v.product_id as tf_product_id
FROM __hss_packhai_shopline_product_stocks s
LEFT JOIN __hss_packhaioms_shopline_products p ON s.product_id = p.product_id
LEFT JOIN __hss_shopline_product_variants v ON p.sku = v.variant_sku AND v.__destination_id IS DISTINCT FROM '{}'
WHERE s.__id = @__id
LIMIT 1

-- fixture postgresql-b61fcc2c1945b742abbb
SELECT 
  v.id as zoho_desk_contact_id
FROM "__hss_zd_contacts" v
WHERE (right(v.hss_normalized_mobile, 9) = right(@hss_normalized_phone, 9)
  OR right(v.hss_normalized_phone, 9) = right(@hss_normalized_phone, 9)
  OR v.hss_normalized_email = @hss_normalized_email)
AND (v.__status & (2|4)) = 0

-- fixture postgresql-b648ec33d78bcfbc15f0
select 
  s.__id          as __from_id,
  t.__id,
  t.order_name    as __destination_id
from "__hss_pk_sl_sales_order_cancelleds" s
left join "__hss_shopline_sales_orders" t on s.reference_number = t.order_name

-- fixture postgresql-b651b219446512937500
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_shopline_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-b65d1b8169e9a924f619
select 
  s.__id                 as __from_id,
  s.__id,
  s.variant_id                   as __destination_id
from "**FixtureVariable1**" s
where s.product_status in (select status from "**FixtureVariable2**" where __status != 2)

-- fixture postgresql-ba231fcfd376405b3bf0
SELECT 
  p.sku as tf_sku, 
  v.variant_inventory_item_id as tf_variant_inventory_item_id, 
  v.product_id as tf_product_id
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** p ON s.product_id = p.product_id
LEFT JOIN **FixtureVariable3** v ON p.sku = v.variant_sku AND v.__destination_id IS DISTINCT FROM '{}'
WHERE s.__id = @__id
LIMIT 1

-- fixture postgresql-bc61c2a5f7231d0ed2c5
SELECT 
  s.__id AS __from_id,
  t.__id AS __id,
  t.__destination_id AS __destination_id
FROM "__hss_sl_order_payments" s
LEFT JOIN "__hss_sl_sales_order" t ON t.id = s.order_id

-- fixture postgresql-beec04e14393bac52d0a
SELECT 
    t.__destination_id as packhai_order_id
  FROM "**FixtureVariable1**" v
  LEFT JOIN "**FixtureVariable2**" t on v.id = t.id
  where v.__id = @__id

-- fixture postgresql-c49494c39e064076831e
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_sl_sales_order p
order by p.updated_at desc
limit 1;

-- fixture postgresql-c5367aa45e59e0e5bda9
select 
  s.__id              as __from_id,
  p.__id,
  p.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.id
left join **FixtureVariable3** p on p.sku = t.sku

-- fixture postgresql-c5e3f65c3dc429be2a2d
SELECT 
  v.name                                            AS product_name,
  v.quantity                                        AS product_quantity,
  v.sku                                             AS product_sku,
  f.fulfillment_item_fulfillment_quantity           AS fulfillment_quantity,
  f.fulfillment_updated_at                          AS fulfillment_date,
  f.fulfillment_item_fulfillment_status             AS fulfillment_status,
  pv.__destination_id                               AS zoho_desk_variant_id,
  v.price                                      AS price
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" f 
  ON v.line_item_id = f.fulfillment_item_id AND v.order_id = f.order_id
LEFT JOIN "**FixtureVariable3**" pv ON v.variant_id = pv.variant_id
WHERE EXISTS (
  SELECT 1 
  FROM "**FixtureVariable4**"  c 
  WHERE 
    c.id = v.order_id
    AND c.__id = @__id
)

-- fixture postgresql-c68de2165ae4993ea020
select 
  s.__id                                   as __from_id,
  t.__id,
  t.shopline_product_metafield_key         as __destination_id  
from "__hss_sl_zhd_product_metafields" s
left join "__hss__product_metafiled_mappings" t on t.shopline_product_metafield_key = s.key
where t.__status & (2|4) = 0

-- fixture postgresql-ca0c16077089dce028c1
select 
  s.__id                as __from_id,
  t.__id,
  t.order_name    as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on s.reference_number = t.order_name

-- fixture postgresql-cdd7b260b6088b74a3d5
SELECT 
  value                         AS config_owner_id
FROM "__hss__profile_configs" 
WHERE key = 'fixture'
AND __status & (2|4) = 0

-- fixture postgresql-cdf85195461ab599ea8d
select 
  v.__id as id  
from  "**FixtureVariable1**" v
where v.__status & 2 = 0

-- fixture postgresql-d1ab955fbdf49a94b694
SELECT 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
FROM "**FixtureVariable1**" s
INNER JOIN "**FixtureVariable2**" t 
ON t.value = s.package_status_id 
  AND t.area = 'fixture' 
  AND t.__status & (2|4) = 0

-- fixture postgresql-d252598e3b6220199706
SELECT 
  v.pay_status                         as cf_payment_status,
  v.processed_at                       as cf_payment_date
FROM "__hss_sl_order_payments" v
where exists (
  select 1 
  from "__hss_sl_sales_order"  c 
  where 
    c.id = v.order_id
    and c.__id = @__id
)

-- fixture postgresql-d4df48ac2cfaa8a2a434
select 
  t.id                 as shopline_sales_order_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_name = s.custom_field_order_id
where s.__id = @__id

-- fixture postgresql-d5feba706a711ed4a807
select 
  s.__id          as __from_id,
  t.__id,
  t.order_name    as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on s.reference_number = t.order_name

-- fixture postgresql-d891c5c6ad928f007b6c
SELECT value FROM "**FixtureVariable1**" WHERE key = 'fixture';

-- fixture postgresql-d8e54077f1e2d07e0f28
select 
  s.__id               as __from_id,
  t.__id,
  t.id                 as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_name = s.custom_field_order_id

-- fixture postgresql-dad6814e03bd50648d75
SELECT 
  id
FROM "__hss_zd_products" 
WHERE 
  product_code = @sku 
LIMIT 1

-- fixture postgresql-dcdc145cf2af31903a5e
select 
  v.__destination_id as  zoho_desk_contact_id
from  "__hss_sl_zh_customer_contacts" v
where v.id = @customer_id

-- fixture postgresql-dd3d96bb1eeb302dcc13
SELECT 
  from_key,
  to_key,
  value    
FROM **FixtureVariable1** v
WHERE v.area = 'fixture'
  AND v.__status & (2|4) = 0

-- fixture postgresql-df4691ec3e1fbbb76524
select department_id from 
  "**FixtureVariable1**"
where __status != 2

-- fixture postgresql-e1988429a83bfcce7355
SELECT 
  SUM(v.shop_money_amount::numeric) AS total_tax
FROM "__hss_shopline_sales_orders" s
LEFT JOIN "__hss_sl_sales_order_tax_lines" v ON s.id = v.order_id
WHERE s.__id = @__id

-- fixture postgresql-e77bb28f3e803edd1821
select 
  s.__id                     as __from_id,
  COALESCE(t.__id, li.__id)  as __id,
  case when t.__destination_id is null 
    then (select value from "**FixtureVariable1**" where key = 'fixture' and __status & (2|4) = 0)
    else t.__destination_id
    end as __destination_id
from "**FixtureVariable2**" s
left join "**FixtureVariable3**" li on li.order_id = s.id
left join "**FixtureVariable4**" t on t.variant_id = li.variant_id

-- fixture postgresql-ec930d614920c3051ae5
SELECT 
  created_at::timestamptz >= (
    SELECT 
      created_at
    FROM "__hss_shopline_sales_orders"
    ORDER BY __created_at ASC
    LIMIT 1)::timestamptz AS is_valid_order_date
FROM "__hss_shopline_sales_orders"
WHERE __id = @__id;

-- fixture postgresql-ee6dcad22ae328b360df
select 
  t.__destination_id as zoho_desk_product_id
from "__hss_spa_zd_product_variants" t
where t.product_id = @owner_id

-- fixture postgresql-eeea57f69b2c5af55c5f
select 
  s.__id                     as __from_id,
  t.__id,
  t.__destination_id  
from "__hss_ggsheet_product_categories" s
left join "__hss_spa_zd_product_variants" t on t.variant_sku = s.sku
where t.__destination_id != '{}'

-- fixture postgresql-f044fa8ed075fd227cfb
select 
  s.__id                as __from_id,
  t.__id,
  t.order_name    as __destination_id
from "__hss_pk_sl_sales_order_shipments" s
left join "__hss_shopline_sales_orders" t on s.reference_number = t.order_name

-- fixture postgresql-f5a787bab008691728f6
select 
  s.__id              as __from_id,
  p.__id,
  p.__destination_id
from "__hss_shopline_sales_orders" s
left join "__hss_shopline_sales_order_lines" t on t.order_id = s.id
left join __hss_packhaioms_shopline_products p on p.sku = t.sku

-- fixture postgresql-fa4ed25466b4e543420b
SELECT 
  SUM(v.quantity_available::INTEGER)                        AS tf_total
FROM __hss_packhai_shopline_product_stocks v
WHERE EXISTS (
  SELECT 1 
  FROM __hss_packhai_shopline_product_stocks s 
  WHERE s.__id = @__id AND s.product_id = v.product_id
)
GROUP BY v.product_id

-- fixture postgresql-fe513d644fb55c0ce315
select 
  t.__destination_id as zoho_desk_product_id
from "**FixtureVariable1**" t
where t.product_id = @owner_id

-- fixture postgresql-ff74c11303e16be2201c
SELECT 
  s.__id AS __from_id,
  t.__id,
  t.__id AS __destination_id
FROM "**FixtureVariable1**" s
INNER JOIN "**FixtureVariable2**" t 
  ON t.value = s.channel_name 
  AND t.from_key = 'fixture'
  AND t.area = 'fixture'

