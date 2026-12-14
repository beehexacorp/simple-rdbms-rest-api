-- fixture postgresql-01cf4839bdec7406e5b7
select 
  p.__id                  as __from_id,
  s.__id,
  s.__id                  as __destination_id
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" s 
on LOWER(p.status) = LOWER(s.shopify_status) 
where s.__status IS NOT NULL
  and s.__status  & (2|4) = 0

-- fixture postgresql-094e31462c0f84c9256f
SELECT 
    t.__destination_id                        AS shopify_product_id
  FROM "**FixtureVariable1**" v
  JOIN "**FixtureVariable2**" t ON t.id = v.master_product_id
  WHERE v.__id = @__id

-- fixture postgresql-0f354f416b1a3643a6da
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_product_variant_stock" s
left join "__hss_kv_spf_product_variants" t on t.code = s.sku

-- fixture postgresql-0f5b87e414b07b92b04c
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from "__hss_spf_sales_orders" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-12bdd64dde89bf148e64
SELECT 
  order_id 
FROM "__hss_spf_sales_orders"
WHERE order_name = @code
LIMIT 1;

-- fixture postgresql-1b5dab297bcb5d6057c0
select 
    p.code,
    p.full_name,
    l.line_item_price,
    l.line_item_quantity,
    l.line_item_sku,
    p.variant_product_code,
    case when r.refund_line_item_line_item_quantity is not null then r.refund_line_item_line_item_quantity else '1' end as line_item_refund_quantity
  from "**FixtureVariable1**" v
  left join "**FixtureVariable2**" l on l.order_id = v.order_id
  left join "**FixtureVariable3**" r on r.order_id = v.order_id and r.refund_line_item_line_item_sku = l.line_item_sku
  left join "**FixtureVariable4**" p 
    on p.variant_product_code = l.line_item_sku 
      and p.__destination_id != '{}' 
  where l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)
  and v.__id = @__id

-- fixture postgresql-201ce47ce8630554b602
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_spf_product_variants p
order by p.updated_at desc
limit 1;

-- fixture postgresql-2357817c107bbb0e6e95
SELECT 
  sp.variant_id,
  sp.sku,
  sp.variant_display_name AS product_name,
  v.price,
  v.discount,
  v.quantity
FROM "__hss_kv_sales_order_line_items" v
LEFT JOIN "__hss_spf_product_variants" sp ON v.product_code = sp.sku
WHERE v.order_id = @id

-- fixture postgresql-25dfe707bd65219f1c44
SELECT 
  o.option_name,
  o.option_value
FROM "**FixtureVariable1**" o
WHERE o.variant_id = @variant_id

-- fixture postgresql-25f78cd0f955bc886d16
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "__hss_kv_spf_product_variants" s
left join "__hss_kv_spf_products" t on t.id = s.master_product_id

-- fixture postgresql-2ae1104089feb96526bf
SELECT 
  pv.id                 as kiotviet_product_id,
  COALESCE(pv.master_product_id, sp.__destination_id)  as kiotviet_master_product_id
FROM "**FixtureVariable1**" sv
LEFT JOIN  "**FixtureVariable2**" pv ON sv.sku = pv.code
LEFT JOIN "**FixtureVariable3**" sp on sp.id = sv.product_id 
WHERE sv.__id = @__id

-- fixture postgresql-2d75e105fddb16d5dc69
select 
  p.__id                  as __from_id,
  s.__id,
  s.__id                  as __destination_id
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" s 
on LOWER(p.is_active) = LOWER(s.kiotviet_is_active) and LOWER(p.allows_sale) = LOWER(s.kiotviet_allows_sale)
where s.__status & (2|4) = 0

-- fixture postgresql-2fc9bc246b995b7e29b4
select 
  s.product_id        as shopify_product_id
from "__hss_spf_product_variants" s
where s.sku = @code and s.__status & (2|4) = 0

-- fixture postgresql-34673cd8f802aff0881d
SELECT 
  v.kiotviet_warehouse_id AS tf_warehouse_id
FROM __hss_spf_warehouse_mappings v
where v.shopify_warehouse_id = @location_id

-- fixture postgresql-374a6f992716d5221c91
select to_char(to_timestamp(p.modified_date,'fixture') + interval '1' day, 'fixture') as modified_date 
from "__hss_kv_sales_orders" p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-386b933facd708cb0897
SELECT 
  o.option_name,
  o.option_value
FROM "__hss__variant_options" o
WHERE o.variant_id = (SELECT 
    v.variant_id
  FROM "__hss_spf_product_variants" v
  WHERE v.product_id = @id and v.__status & (2|4) = 0
 ORDER BY v.variant_id ASC
  LIMIT 1)

-- fixture postgresql-3a67dcb1589be5b94a19
SELECT 
  v.amount,
  v.method
FROM "__hss_kv_sales_order_payments" v
WHERE v.order_id = @id

-- fixture postgresql-40c036f90464196b0416
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.code = s.sku

-- fixture postgresql-4143a232d3b45d04bd6a
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.master_product_id

-- fixture postgresql-43c2b4c19fedbd31a863
SELECT 
  o.option_name,
  o.option_value
FROM "**FixtureVariable1**" o
WHERE o.variant_id = (SELECT 
    v.variant_id
  FROM "**FixtureVariable2**" v
  WHERE v.product_id = @id and v.__status & (2|4) = 0
 ORDER BY v.variant_id ASC
  LIMIT 1)

-- fixture postgresql-4bd49fe11bb6e16349e6
select 
  p.__id                  as __from_id,
  s.__id,
  s.__id                  as __destination_id
from "__hss_spf_products" p
left join "__hss_kv_product_status_mapping" s 
on LOWER(p.status) = LOWER(s.shopify_status) 
where s.__status IS NOT NULL
  and s.__status  & (2|4) = 0

-- fixture postgresql-5759960be2c6162bfc8f
SELECT TO_CHAR(TO_TIMESTAMP(p.updated_at,'fixture') + INTERVAL '1' DAY, 'fixture') AS updated_at
FROM "__hss_spf_product_metafields" p
ORDER BY p.updated_at DESC
LIMIT 1;

-- fixture postgresql-591e43017ad4bf9450c3
SELECT 
  v.__destination_id AS tf_shopify_customer_id
FROM __hss_kv_spf_customers v
where v.id = @id

-- fixture postgresql-5b1aa9d118ecda42eda4
select to_char(to_timestamp(p.modified_date,'fixture') + interval '1' day, 'fixture') as modified_date 
from **FixtureVariable1** p
order by p.modified_date desc
limit 1;

-- fixture postgresql-5e500c2912b592a1c30b
SELECT 
  v.amount,
  v.method
FROM "**FixtureVariable1**" v
WHERE v.order_id = @id

-- fixture postgresql-62f6aba0c208769cc2a3
select 
  a.attribute_name,
  a.attribute_value
from "**FixtureVariable1**" v 
left join "**FixtureVariable2**" a on a.product_id = v.variant_product_id
where v.__id = @__id

-- fixture postgresql-65cc14cde2aaa7441057
select 
  s.__id AS __from_id,
  t.__id,
  t.kiotviet_warehouse_id AS __destination_id
from "__hss_spf_product_variant_stock" s
left join "__hss_spf_warehouse_mappings" t on t.shopify_warehouse_id = s.location_id
and t.__status & (2|4) = 0

-- fixture postgresql-6938ec91ce0f00197279
SELECT 
  v.address AS tf_address,
  v.receiver AS tf_customer_name,
  v.contact_number AS tf_contact_number,
  v.location_name AS tf_location_name
FROM "**FixtureVariable1**" v
where v.order_id = @id

-- fixture postgresql-702afa0b0c624c9723b4
SELECT 
  v.kiotviet_warehouse_id AS tf_warehouse_id
FROM **FixtureVariable1** v
where v.shopify_warehouse_id = @location_id

-- fixture postgresql-7078f15e91ccd15508c0
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from "__hss_spf_product_variant_stock" p
order by p.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-77fbf569ae7ea57a9d6d
select 
  v.__id as __from_id, 
  p.__id,
  p.__destination_id
from "__hss_spf_sales_orders" v
left join "__hss_spf_sales_order_line_items" l on l.order_id = v.order_id
left join "__hss_spf_sales_order_refund_line_items" r on r.order_id = v.order_id and r.refund_line_item_line_item_sku = l.line_item_sku
left join "__hss_kv_spf_product_variants" p 
on p.variant_product_code = l.line_item_sku
  and p.__destination_id != '{}' 
where  
  l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)

-- fixture postgresql-7c8897558b84f5ed59de
select 
  s.__id            as __from_id,
  t.__id,
  t.sku             as __destination_id
from "__hss_kv_spf_product_variant_stocks" s
left join "__hss_spf_product_variants" t on t.sku = s.code

-- fixture postgresql-7d2e1577313684a51aaf
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_product_variants" s
left join "__hss_spf_products" t on t.id = s.product_id

-- fixture postgresql-8090bdf629459f2d6fe7
select 
  s.__id                     as __from_id,
  t.__id,
  t.product_id               as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.product_id = s.id

-- fixture postgresql-8563fa087e0d4f4abf71
SELECT 
  v.id as tf_product_id
FROM __hss_kv_spf_product_variants v
where v.code = @sku

-- fixture postgresql-874d7e4b389015b799b7
select
  v.__id as __from_id,
  p.__id,
  p.__destination_id
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" p
  on v.customer_id = p.id
  or replace(v.customer_id, 'fixture', '') = p.id::text

-- fixture postgresql-88431572ce4369ab723d
select 
  s.product_id        as shopify_product_id
from "**FixtureVariable1**" s
where s.sku = @code and s.__status & (2|4) = 0

-- fixture postgresql-88e2457d84d021186a5a
SELECT 
    t.__destination_id                        AS shopify_product_id
  FROM "__hss_kv_spf_product_variants" v
  JOIN "__hss_kv_spf_products" t ON t.id = v.master_product_id
  WHERE v.__id = @__id

-- fixture postgresql-890b9081b98e3c1c5c61
select 
  s.__id            as __from_id,
  t.__id,
  t.sku             as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.code

-- fixture postgresql-8b5d313f8097360b75c0
SELECT 
  order_id 
FROM "**FixtureVariable1**"
WHERE order_name = @code
LIMIT 1;

-- fixture postgresql-8ca56d41ddb8c84ee30c
SELECT 
  s.__id AS __from_id,
  t.__id,
  sp.sku AS __destination_id
FROM "__hss_kv_sales_orders" s
LEFT JOIN "__hss_kv_sales_order_line_items" t ON t.order_id = s.id
LEFT JOIN "__hss_spf_product_variants" sp ON t.product_code = sp.sku

-- fixture postgresql-925aad416cc857027909
SELECT 
  v.shopify_warehouse_id as shopify_warehouse_id
FROM "__hss_spf_warehouse_mappings" v
WHERE v.kiotviet_warehouse_id = @variant_branch_id
AND v.__status & (2|4) = 0
LIMIT 1

-- fixture postgresql-930d82028ed879fabc58
SELECT 
  s.kiotviet_allows_sale,
  s.kiotviet_is_active
FROM "__hss_kv_product_status_mapping" s
WHERE LOWER(s.shopify_status) = LOWER(@status)
  AND (s.__status IS NULL OR s.__status & (2|4) = 0)

-- fixture postgresql-93b630fb1fe2ef743855
select 
  s.__id AS __from_id,
  t.__id,
  t.kiotviet_warehouse_id AS __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.shopify_warehouse_id = s.location_id
and t.__status & (2|4) = 0

-- fixture postgresql-9559953bf57bc374f220
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.product_id

-- fixture postgresql-9c27616c425ee6d48b35
select * from (
  select 
    kvp.__id,
    a.attribute_name,
    aa.attribute_values,
    aa.__rn
  from "__hss_kv_spf_products" kvp
  left join "__hss_kv_product_attributes_2" a on a.product_id = kvp.id 
  left join (
    select  
      atbs.id as product_id, 
      atbs.attribute_name, 
      json_agg(json_build_object('fixture', atbs.attribute_value)) as attribute_values,
      ROW_NUMBER() OVER(
        PARTITION BY atbs.id
        ORDER BY atbs.id, atbs.attribute_name
      ) as __rn
    from (select distinct 
      p.id,
    p.__id,
    a.attribute_value,
    a.attribute_name
  from "__hss_kv_spf_products" p 
    left join "__hss_kv_spf_product_variants" v on v.master_product_id = p.id
    left join "__hss_kv_product_attributes_2" a on a.product_id = v.variant_product_id 
    where a.__id is not null) as atbs
    group by atbs.id, atbs.attribute_name
  ) aa on aa.product_id = kvp.id and aa.attribute_name = a.attribute_name 
  where a.__id is not null 
) s 
where s.__rn <= 3
and s.__id = @__id

-- fixture postgresql-9c8d5e4dbdb450f08b6f
SELECT 
  p.id as kiotviet_product_id
FROM "**FixtureVariable1**" p
WHERE p.code = (SELECT 
    v.sku
  FROM "**FixtureVariable2**" v
  WHERE v.product_id = @id and v.__status & (2|4) = 0
 ORDER BY v.variant_id ASC
  LIMIT 1)

-- fixture postgresql-a01776544b2d45f05262
select 
  p.__id                  as __from_id,
  s.__id,
  s.__id                  as __destination_id
from "__hss_kv_spf_products" p
left join "__hss_kv_product_status_mapping" s 
on LOWER(p.is_active) = LOWER(s.kiotviet_is_active) and LOWER(p.allows_sale) = LOWER(s.kiotviet_allows_sale)
where s.__status & (2|4) = 0

-- fixture postgresql-a85876fe4243f2b7544d
select 
  s.__id            as __from_id,
  t.__id,
  t.shopify_warehouse_id as __destination_id
from "__hss_kv_spf_product_variant_stocks" s
left join "__hss_spf_warehouse_mappings" t on t.kiotviet_warehouse_id = s.variant_branch_id
and t.__status & (2|4) = 0

-- fixture postgresql-a89fe03202c7d691eca8
SELECT 
  sp.variant_id,
  sp.sku,
  sp.variant_display_name AS product_name,
  v.price,
  v.discount,
  v.quantity
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" sp ON v.product_code = sp.sku
WHERE v.order_id = @id

-- fixture postgresql-a9a508b8ed44a8990747
select
  v.__id as __from_id,
  p.__id,
  p.__destination_id
from "__hss_spf_sales_orders" v
left join "__hss_shopify_customer" p
  on v.customer_id = p.id
  or replace(v.customer_id, 'fixture', '') = p.id::text

-- fixture postgresql-aab8a3528e62a115942c
select 
  s.__id                     as __from_id,
  t.__id,
  t.product_id               as __destination_id
from "__hss_kv_spf_products" s
left join "__hss_kv_product_attributes_2" t on t.product_id = s.id

-- fixture postgresql-b73c4b83cb056cd048f2
select 
  v.__id as __from_id, 
  p.__id,
  p.__destination_id
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" l on l.order_id = v.order_id
left join "**FixtureVariable3**" r on r.order_id = v.order_id and r.refund_line_item_line_item_sku = l.line_item_sku
left join "**FixtureVariable4**" p 
on p.variant_product_code = l.line_item_sku
  and p.__destination_id != '{}' 
where  
  l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)

-- fixture postgresql-ba0110e4bae822c9fc9d
SELECT 
  o.option_name,
  o.option_value
FROM "__hss__variant_options" o
WHERE o.variant_id = @variant_id

-- fixture postgresql-bda4529a1aa94eb394d3
select 
  id as product_id
from "**FixtureVariable1**"
where product_code_value = @code
limit 1;

-- fixture postgresql-bf2f858fe3f23cf239b6
SELECT 
  v.address AS tf_address,
  v.receiver AS tf_customer_name,
  v.contact_number AS tf_contact_number,
  v.location_name AS tf_location_name
FROM "__hss_kv_sales_order_deliveries" v
where v.order_id = @id

-- fixture postgresql-c059bd2afb85d25d5e62
SELECT 
  pv.id                 as kiotviet_product_id,
  COALESCE(pv.master_product_id, sp.__destination_id)  as kiotviet_master_product_id
FROM "__hss_spf_product_variants" sv
LEFT JOIN  "__hss_kv_spf_product_variants" pv ON sv.sku = pv.code
LEFT JOIN "__hss_spf_products" sp on sp.id = sv.product_id 
WHERE sv.__id = @__id

-- fixture postgresql-c2af2361ed6aeac399bc
SELECT 
  s.kiotviet_allows_sale,
  s.kiotviet_is_active
FROM "__hss_spf_product_variants" sv
LEFT JOIN "__hss_spf_products" sp ON sp.id = sv.product_id 
LEFT JOIN "__hss_kv_product_status_mapping" s  
  ON LOWER(s.shopify_status) = LOWER(sp.status)
WHERE sv.__id = @__id  
  AND (s.__status IS NULL OR s.__status & (2|4) = 0)

-- fixture postgresql-c4e2f355db7852ae7a4c
select 
  p.__id                  as __from_id,
  s.__id,
  s.__id                  as __destination_id
from "__hss_kv_spf_product_variants" p
left join "__hss_kv_product_status_mapping" s 
on LOWER(p.is_active) = LOWER(s.kiotviet_is_active) and LOWER(p.allows_sale) = LOWER(s.kiotviet_allows_sale)
where s.__status & (2|4) = 0

-- fixture postgresql-c5041f30250638670742
SELECT 
  s.__id AS __from_id,
  t.__id,
  sp.sku AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t ON t.order_id = s.id
LEFT JOIN "**FixtureVariable3**" sp ON t.product_code = sp.sku

-- fixture postgresql-c7156e478f95c895ff02
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.id

-- fixture postgresql-c84b45b550189f666279
SELECT 
  s.shopify_status
FROM "**FixtureVariable1**" s
WHERE LOWER(s.kiotviet_is_active) = LOWER(@is_active)
  AND LOWER(s.kiotviet_allows_sale) = LOWER(@allows_sale)
  AND s.__status & (2|4) = 0

-- fixture postgresql-cab3116fd4e587ac84cd
select 
  a.attribute_name,
  a.attribute_value
from "__hss_kv_spf_product_variants" v 
left join "__hss_kv_product_attributes_2" a on a.product_id = v.variant_product_id
where v.__id = @__id

-- fixture postgresql-cce950f13ca7002fcced
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from  "__hss_shopify_customer" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-ccf57c7356fdd641aa31
SELECT 
  c.__id                         AS __customer_id,
  c.__destination_id             AS external_customer_id,
  c.first_name                   AS customer_first_name,
  c.last_name                    AS customer_last_name,
  c.phone                        AS customer_phone,
  c.default_address_phone        AS customer_address_phone,
  c.email                        AS customer_email
FROM "__hss_spf_sales_orders" s
LEFT JOIN "__hss_shopify_customer" c ON s.customer_id = c.id
  or replace(s.customer_id, 'fixture', '') = c.id::text           
where s.__id = @__id

-- fixture postgresql-cd6af76c5b1ed53c39d7
select to_char(to_timestamp(p.modified_date,'fixture') + interval '1' day, 'fixture') as modified_date 
from __hss_kv_customers p
order by p.modified_date desc
limit 1;

-- fixture postgresql-d0bcb5a4cb68c9610bb5
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
  from __hss_spf_products p
  order by p.updated_at desc
  limit 1;

-- fixture postgresql-d1b0d3565bd526d1854d
select 
    p.code,
    p.full_name,
    l.line_item_price,
    l.line_item_quantity,
    l.line_item_sku,
    p.variant_product_code,
    case when r.refund_line_item_line_item_quantity is not null then r.refund_line_item_line_item_quantity else '1' end as line_item_refund_quantity
  from "__hss_spf_sales_orders" v
  left join "__hss_spf_sales_order_line_items" l on l.order_id = v.order_id
  left join "__hss_spf_sales_order_refund_line_items" r on r.order_id = v.order_id and r.refund_line_item_line_item_sku = l.line_item_sku
  left join "__hss_kv_spf_product_variants" p 
    on p.variant_product_code = l.line_item_sku 
      and p.__destination_id != '{}' 
  where l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)
  and v.__id = @__id

-- fixture postgresql-d5d7b15014f8c2def602
SELECT 
  p.id as kiotviet_product_id
FROM "__hss_kv_spf_products" p
WHERE p.code = (SELECT 
    v.sku
  FROM "__hss_spf_product_variants" v
  WHERE v.product_id = @id and v.__status & (2|4) = 0
 ORDER BY v.variant_id ASC
  LIMIT 1)

-- fixture postgresql-d756fa5ba8cae20daed5
select * from (
  select 
    kvp.__id,
    a.attribute_name,
    aa.attribute_values,
    aa.__rn
  from "**FixtureVariable1**" kvp
  left join "**FixtureVariable2**" a on a.product_id = kvp.id 
  left join (
    select  
      atbs.id as product_id, 
      atbs.attribute_name, 
      json_agg(json_build_object('fixture', atbs.attribute_value)) as attribute_values,
      ROW_NUMBER() OVER(
        PARTITION BY atbs.id
        ORDER BY atbs.id, atbs.attribute_name
      ) as __rn
    from (select distinct 
      p.id,
    p.__id,
    a.attribute_value,
    a.attribute_name
  from "**FixtureVariable1**" p 
    left join "**FixtureVariable3**" v on v.master_product_id = p.id
    left join "**FixtureVariable2**" a on a.product_id = v.variant_product_id 
    where a.__id is not null) as atbs
    group by atbs.id, atbs.attribute_name
  ) aa on aa.product_id = kvp.id and aa.attribute_name = a.attribute_name 
  where a.__id is not null 
) s 
where s.__rn <= 3
and s.__id = @__id

-- fixture postgresql-d88030836217fbb711e7
SELECT 
  sc.id AS tf_shopify_customer_id
FROM __hss_kv_sales_orders o
LEFT JOIN __hss_kv_customers v ON o.customer_id = v.id
LEFT JOIN __hss_shopify_customer sc ON v.customer_phone = sc.phone
where o.__id = @__id

-- fixture postgresql-d8ea215ba76f35459719
SELECT 
  v.sku                  as default_variant_sku,
  v.price                as default_variant_price,
  v.variant_title        as variant_title
FROM "**FixtureVariable1**" v
WHERE v.product_id = @id and v.__status & (2|4) = 0
ORDER BY v.variant_id ASC
LIMIT 1

-- fixture postgresql-e3eb54bcee2ad7559b20
SELECT 
  v.id as tf_product_id
FROM **FixtureVariable1** v
where v.code = @sku

-- fixture postgresql-e78b7045f44a7f376175
SELECT 
  s.shopify_status
FROM "__hss_kv_product_status_mapping" s
WHERE LOWER(s.kiotviet_is_active) = LOWER(@is_active)
  AND LOWER(s.kiotviet_allows_sale) = LOWER(@allows_sale)
  AND s.__status & (2|4) = 0

-- fixture postgresql-e9909a4a27a334779410
SELECT 
  v.__destination_id AS tf_shopify_customer_id
FROM **FixtureVariable1** v
where v.id = @id

-- fixture postgresql-ec426ffdb96534dc2c9c
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**" p
order by p.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-ed212a294e3dc420c91b
SELECT 
  s.kiotviet_allows_sale,
  s.kiotviet_is_active
FROM "**FixtureVariable1**" s
WHERE LOWER(s.shopify_status) = LOWER(@status)
  AND (s.__status IS NULL OR s.__status & (2|4) = 0)

-- fixture postgresql-edf641f3695ef67db0df
SELECT 
  s.kiotviet_allows_sale,
  s.kiotviet_is_active
FROM "**FixtureVariable1**" sv
LEFT JOIN "**FixtureVariable2**" sp ON sp.id = sv.product_id 
LEFT JOIN "**FixtureVariable3**" s  
  ON LOWER(s.shopify_status) = LOWER(sp.status)
WHERE sv.__id = @__id  
  AND (s.__status IS NULL OR s.__status & (2|4) = 0)

-- fixture postgresql-f30ebddabf24dd850cb8
SELECT 
  v.sku                  as default_variant_sku,
  v.price                as default_variant_price,
  v.variant_title        as variant_title
FROM "__hss_spf_product_variants" v
WHERE v.product_id = @id and v.__status & (2|4) = 0
ORDER BY v.variant_id ASC
LIMIT 1

-- fixture postgresql-f7571c74118d17cc66b4
SELECT 
  sc.id AS tf_shopify_customer_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** v ON o.customer_id = v.id
LEFT JOIN **FixtureVariable3** sc ON v.customer_phone = sc.phone
where o.__id = @__id

-- fixture postgresql-f7903c620a9b5cd0d112
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_kv_spf_customer_addresses" s
left join "__hss_kv_spf_customers" t on t.id = s.id

-- fixture postgresql-f7bc5dda7227e3331d00
select 
  id as product_id
from "__hss_spf_product_metafields"
where product_code_value = @code
limit 1;

-- fixture postgresql-f87da3d421a0e19f1be1
SELECT 
  v.shopify_warehouse_id as shopify_warehouse_id
FROM "**FixtureVariable1**" v
WHERE v.kiotviet_warehouse_id = @variant_branch_id
AND v.__status & (2|4) = 0
LIMIT 1

-- fixture postgresql-fa164f421469a732c55a
SELECT 
  c.__id                         AS __customer_id,
  c.__destination_id             AS external_customer_id,
  c.first_name                   AS customer_first_name,
  c.last_name                    AS customer_last_name,
  c.phone                        AS customer_phone,
  c.default_address_phone        AS customer_address_phone,
  c.email                        AS customer_email
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" c ON s.customer_id = c.id
  or replace(s.customer_id, 'fixture', '') = c.id::text           
where s.__id = @__id

-- fixture postgresql-ff61695b2f754b643f62
select 
  s.__id            as __from_id,
  t.__id,
  t.shopify_warehouse_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.kiotviet_warehouse_id = s.variant_branch_id
and t.__status & (2|4) = 0

