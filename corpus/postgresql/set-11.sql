-- fixture postgresql-0d9afbc4c9dd83562eb5
select 
  s.__id       as __from_id,
  s.__id,
  s.id         as __destination_id 
from "__hss_tl_categories" s
where s.category_type  not in (select category_type from "**FixtureVariable1**" where __status = 1)

-- fixture postgresql-12ee14937f07a3f93a19
SELECT 
  tls.quantity,
  (tls.quantity::numeric - sps.variant_inventory_quantity::numeric)::varchar as delta,
  sps.variant_sku           as sku,
  sps.id                    as product_id,
  sps.variant_id            as variant_id,
  sps.variant_inventory_item_id as inventory_item_id
FROM 
  "**FixtureVariable1**" sps
JOIN "**FixtureVariable2**" tls on tls.sku_number = sps.variant_sku 
AND tls.quantity::numeric != sps.variant_inventory_quantity::numeric
WHERE sps.variant_inventory_item_id = @inventory_item_id

-- fixture postgresql-1dd782a689da5967155d
with shopify as (
  select 
    variant_sku,
    array_agg(distinct id)              as product_ids,
    max(variant_created_at)             as nearly_created_at
  FROM __hss_sp_product_variants
  GROUP BY variant_sku
  HAVING COUNT(variant_sku) > 1 
),
talech as (select 
  sku_number, 
  __destination_id                      as curent_destination_id 
  from __hss_tl_products)
select 
  shopify.variant_sku                   as sku,
  shopify.product_ids::varchar          as shopify_product_ids,
  shopify.nearly_created_at             as shopify_nearly_created_at,
  talech.curent_destination_id          as talech_to_shopify_destination_id
from 
  shopify 
left join talech on shopify.variant_sku = talech.sku_number

-- fixture postgresql-358d9270a86232217464
select 
  s.__id                as __from_id,
  t.__id,
  t.sku_number          as __destination_id
from "__hss_shopify_sales_order_refund_line_items" s
left join "__hss_tl_products" t on t.sku_number = s.refund_line_item_line_item_sku

-- fixture postgresql-383e9f044860d8f1c7ff
select 
  ti.sku_number as sku,
  ti.name as name,
  ti.quantity as talech_quantity,
  ti.is_variable as talech_available,
  si.variant_inventory_quantity as shopify_quantity,
  case when si.variant_sku is null then 'fixture' else 'fixture' end as shopify_available
from 
   "__hss_tl_products_stock" ti 
left join "__hss_sp_product_variants_stock" si on ti.sku_number = si.variant_sku
where 
  ti.quantity != si.variant_inventory_quantity

-- fixture postgresql-4686ec53f0d46977b8bf
select p.id, (
  CASE WHEN 
    pc.product_code_value = v.variant_sku
    THEN v.variant_id 
    ELSE null 
    END) variant_id
from __hss_sp_products p
inner join __hss_sp_product_codes pc on pc.id = p.id
inner join __hss_sp_product_variants v on p.id = v.id 
where pc.product_code_value =  @sku
limit 1;

-- fixture postgresql-55e7dde13353b447e7ab
select 
  s.__id                     as __from_id,
  p.__id,
  p.__destination_id
from "__hss_sp_product_variants_stock" s
left join "__hss_tl_products" p on p.__destination_id = s.id

-- fixture postgresql-5b936c0e8d89efbe02e7
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_sp_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-69a5c909d225577ca78b
select 
  s.__id                     as __from_id,
  p.__id,
  p.__destination_id
from "**FixtureVariable1**" s
left join "__hss_tl_products" p on p.__destination_id = s.id

-- fixture postgresql-6b8c8eed7498acb22952
select 
  s.__id             as __from_id,
  t.__id,
  t.sku_number       as __destination_id
from "__hss_shopify_sales_order_lines" s
left join "__hss_tl_products" t on t.sku_number = s.line_item_sku

-- fixture postgresql-71df80537188906985ae
select 
  s.__id             as __from_id,
  t.__id,
  t.sku_number       as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku_number = s.line_item_sku

-- fixture postgresql-7a1bebbbec0dec3e7c8b
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_shopify_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-81a29c80b932abc1ac3f
select 
  t.id       as shopify_product_id
from "__hss_tl_products_stock" s
left join "__hss_sp_product_variants" t on t.variant_sku = s.sku_number
where s.__id = @__id and (t.__status & 2) = 0

-- fixture postgresql-8bf03f3068cb1a99c4c4
select 
  t.id       as talech_product_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku_number = s.line_item_sku
where s.__id = @__id and (t.__status & 2) = 0

-- fixture postgresql-8cf462baa0be6f4f2e2d
select 
  s.__id              as __from_id,
  t.__id,
  t.variant_sku       as __destination_id
from "__hss_tl_products_stock" s
left join "__hss_sp_product_variants" t on t.variant_sku = s.sku_number

-- fixture postgresql-b6814bfa194ed702668a
SELECT 
  tls.quantity,
  (tls.quantity::numeric - sps.variant_inventory_quantity::numeric)::varchar as delta,
  sps.variant_sku           as sku,
  sps.id                    as product_id,
  sps.variant_id            as variant_id,
  sps.variant_inventory_item_id as inventory_item_id
FROM 
  "__hss_sp_product_variants_stock" sps
JOIN "__hss_tl_products_stock" tls on tls.sku_number = sps.variant_sku 
AND tls.quantity::numeric != sps.variant_inventory_quantity::numeric
WHERE sps.variant_inventory_item_id = @inventory_item_id

-- fixture postgresql-b7267c6ea9514b8f343f
select 
  s.__id         as __from_id,
  t.__id,
  t.__destination_id
from "__hss_tl_products" s
left join "__hss_tl_categories" t on t.id = s.category_id
where t.__destination_id != '{}'

-- fixture postgresql-b93ba22856598e9c7789
select 
  s.__id              as __from_id,
  t.__id,
  t.variant_sku       as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_sku = s.sku_number

-- fixture postgresql-bcff6aa1bed8e425da1b
select 
  s.__id                as __from_id,
  t.__id,
  t.sku_number          as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku_number = s.refund_line_item_line_item_sku

-- fixture postgresql-c21013aede84aaf30876
select 
  s.__id       as __from_id,
  s.__id,
  s.id         as __destination_id 
from "__hss_tl_categories" s
where s.category_type  not in (select category_type from "__hss__unexpected_categories" where __status = 1)

-- fixture postgresql-cb1594c0b285448ca188
select 
  t.id       as talech_product_id
from "__hss_shopify_sales_order_lines" s
left join "__hss_tl_products" t on t.sku_number = s.line_item_sku
where s.__id = @__id and (t.__status & 2) = 0

-- fixture postgresql-ef43e2c1ce1c9a2b9fc5
select 
  ti.sku_number as sku,
  ti.name as name,
  ti.quantity as talech_quantity,
  ti.is_variable as talech_available,
  si.variant_inventory_quantity as shopify_quantity,
  case when si.variant_sku is null then 'fixture' else 'fixture' end as shopify_available
from 
   "**FixtureVariable1**" ti 
left join "**FixtureVariable2**" si on ti.sku_number = si.variant_sku
where 
  ti.quantity != si.variant_inventory_quantity

-- fixture postgresql-f48aab6acf543dcded24
select 
  t.id       as shopify_product_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_sku = s.sku_number
where s.__id = @__id and (t.__status & 2) = 0

-- fixture postgresql-f8522515947902bd143c
select 
  v.id           as talech_product_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" v on s.refund_line_item_line_item_sku = v.sku_number
where  (v.__status & 2) = 0
and s.__id = @__id

-- fixture postgresql-fe16c79b2965ddff7a21
select 
  v.id           as talech_product_id
from "__hss_shopify_sales_order_refund_line_items" s
left join "__hss_tl_products" v on s.refund_line_item_line_item_sku = v.sku_number
where  (v.__status & 2) = 0
and s.__id = @__id

