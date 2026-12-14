-- fixture postgresql-006ca2f5acf3efd185e3
select 
  s.__id               as   __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_salespriceagreement" s
join "__hss_msdynamicsfo_retalassortments" t on t.item_id = s.item_number
  and 
      (
        (
          (lower(t.size)  = lower(s.product_size_id) or (t.size is null and s.product_size_id is null))
          and (lower(t.color) = lower(s.product_color_id) or (t.color is null and s.product_color_id is null))
          and (lower(t.style) = lower(s.product_style_id) or (t.style is null and s.product_style_id is null))
        )
        or (t.size is null and t.color is null and t.style is null)
      )
where t.line_type = 'fixture'

-- fixture postgresql-011700ba4d6a723bdb90
select 
  item_id
from "**FixtureVariable1**"
where item_id = @item_number
and line_type = 'fixture' and __status != '1' and __status != '1' and __status != '1'
limit 1;

-- fixture postgresql-01ed5b8171c09a4b8e7f
select 
  s.__id               as   __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.item_id = s.item_number
  and 
      (
        (
          (lower(t.size)  = lower(s.product_size_id) or (t.size is null and s.product_size_id is null))
          and (lower(t.color) = lower(s.product_color_id) or (t.color is null and s.product_color_id is null))
          and (lower(t.style) = lower(s.product_style_id) or (t.style is null and s.product_style_id is null))
        )
        or (t.size is null and t.color is null and t.style is null)
      )
where t.line_type = 'fixture' and t.__status != '1' and t.__status != '1' and t.__status != '1'

-- fixture postgresql-0818991f75c91f0857b4
select to_char(p.order_creation_date_time::timestamptz - interval 'fixture', 'fixture') as created_at
from "**FixtureVariable1**"  p
order by p.order_creation_date_time desc
limit 1;

-- fixture postgresql-0aec6cf641dd82907b22
with 
  product as (select 
  s.item_number,
  s.product_name,
  s.product_sub_type as type,
  t.status as assortment_status
from"__hss_pgdb_spf_assortment_products" s
join "__hss_msdynamicsfo_retalassortments" t on t.item_id = s.item_number
where t.line_type = 'fixture'),
category as (select * from "__hss_msdynamicsfo_productcategoryassignments")
select 
product.item_number             as item_number,
product.product_name            as product_name,
product.type                    as type,
product.assortment_status       as assortment_status
from product 
left join category on product.item_number = category.product_number 
where category.product_number is null

-- fixture postgresql-0da98f8a7f9af831661b
select retail_variant_id as sku
from "**FixtureVariable1**"
where item_number = @item_number
and product_variant_number = @product_number

-- fixture postgresql-0f879e22992089875088
select 
  s.__id          as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.customer_id

-- fixture postgresql-1027938821f560e10741
select 
  id
from "__hss_shopify_productmetafield"
where product_code_value = @item_number
limit 1;

-- fixture postgresql-1109e67dba2b717a8b4a
select 
  s.__id          as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_customeraddress" s
left join "__hss_shopify_customer" t on t.id = s.customer_id

-- fixture postgresql-12e5352607cff92b693e
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_salesordersyncconfirms" s
left join "__hss_shopify_salesorder_shipping" t on t.order_id = s.order_id

-- fixture postgresql-17ec25f748e152b0d841
WITH grouped_attributes AS (
  SELECT 
    v.item_number,
    v.product_color_id,
    v.product_size_id,
    v.product_style_id
  FROM "**FixtureVariable1**" v
  WHERE v.__id = @__id
)
SELECT attribute_name, attribute_value
FROM grouped_attributes,
LATERAL (
  VALUES 
    ('fixture', COALESCE(product_color_id, null)),
    ('fixture', COALESCE(product_size_id, null)),
    ('fixture', COALESCE(product_style_id, null))
) AS attributes(attribute_name, attribute_value)
WHERE attribute_value IS NOT NULL

-- fixture postgresql-18691e814fece8317360
select 
  so.legacy_resource_id          as order_id,
  so.name                        as order_name,
  so.tags                        as tags,
  so.customer_email              as customer_email,
  so.customer_first_name         as customer_first_name,
  so.customer_last_name          as customer_last_name,
  so.customer_phone              as customer_phone,
  case when so.__pushed_notes is not null then 'fixture' else 'fixture' end as status,
  so.__pushed_notes              as notes  
from  "__hss_shopify_salesorder" so
where so.__destination_id is null

-- fixture postgresql-1cd800e033863c346577
select 
  t.order_id as shopify_order_id
from "__hss_msdfo_spf_invoices" s
join "__hss_shopify_salesorder" t on t.__destination_id = s.sales_order_number
where s.__id = @__id

-- fixture postgresql-1dc84a48310672e235a5
select 
  t.__destination_id as erp_customer_number
from "__hss_shopify_customeraddress" s
left join "__hss_shopify_customer" t on t.id = s.customer_id
where s.__id = @__id

-- fixture postgresql-24a924576f50440829d3
select 
  customer_id
from "**FixtureVariable1**";

-- fixture postgresql-2966dd9b3d49056145f3
select 
  o.__destination_id             as erp_order_id,
  v.retail_variant_id            as retail_variant_id,
  v.product_size_id              as product_size_id,
  v.product_color_id             as product_color_id,
  v.product_style_id             as product_style_id,
  v.product_version_id           as product_version_id,
  case when p.item_number is not null then p.item_number else v.item_number end  as item_number
from "__hss_shopify_salesorderlines" l
join "__hss_shopify_salesorder" o on o.order_id = l.order_id
left join "__hss_pgdb_spf_assortment_products" p on p.item_number = l.line_item_sku
left join "__hss_pgdb_spf_assortment_product_variants" v on  v.retail_variant_id = l.line_item_sku
where l.__id = @__id

-- fixture postgresql-2ab11d17667c2b45ce30
select 
  s.__id             as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id

-- fixture postgresql-2d8f824a3f1403f1abe4
SELECT 
    wm.fno_inventory_warehouse_id                 AS fno_inventory_warehouse_id,
    wm.fno_inventory_site_id                        AS fno_inventory_site_id
  FROM __hss_shopify_salesorder o
  LEFT JOIN  "__hsr_warehouse_mapping"  wm ON o.location_id = wm.shopify_location_id
  where o.__id = @__id

-- fixture postgresql-2f70fd505f1445141938
select 
  v.product_variant_id         as variant_id,
  v.product_id                 as product_id,
  v.display_name               as display_name,
  v.sku                        as sku,
  v.price                      as price,
  v.title                      as title, 
  v.created_at                 as created_at,
  v.updated_at                 as updated_at,
  p.status                     as status
from "__hss_shopify_productvariant" v 
join "__hss_shopify_product" p on v.product_id = p.product_id
where v.sku is null

-- fixture postgresql-3419da0d99f927c83aa3
SELECT 
  t.__destination_id                        AS shopify_product_id
FROM "__hss_msdynamicsfo_productcategoryassignments" v
JOIN "__hss_pgdb_spf_assortment_products" t 
  ON v.product_number = t.product_number
where v.__id = @__id

-- fixture postgresql-35ad3c74333bba3d976c
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_shopify_salesorder p
order by p.updated_at desc
limit 1;

-- fixture postgresql-36d030586cac3af10ecc
select 
  t.__destination_id         as sales_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id
where s.__id = @__id

-- fixture postgresql-392d28e8ef15ef3aadcc
select 
  t.__destination_id as shopify_product_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.item_number = s.item_number
where s.__id = @__id

-- fixture postgresql-3a7499f7444ab7c14f2b
select 
  s.item_number                       as item_number,
  s.product_color_id                  as product_color_id,
  s.product_size_id                   as product_size_id,
  s.product_style_id                  as product_style_id,
  s.item_number                       as unique_id 
from "__hss_msdfo_anoapi_simpleproducts" s
join "__hss_msdynamicsfo_retalassortments" t on t.item_id = s.item_number
where s.product_sub_type = 'fixture'
and t.line_type = 'fixture'
and s.__id = @__id

-- fixture postgresql-3d8be23137844d592a76
select 
  t.__destination_id         as sales_id
from "__hss_shopify_salesorder_shipping" s
left join "__hss_shopify_salesorder" t on t.order_id = s.order_id
where s.__id = @__id

-- fixture postgresql-3d9c8a9682408a89e206
select 
  v.product_variant_id         as variant_id,
  v.product_id                 as product_id,
  v.display_name               as display_name,
  v.sku                        as sku,
  v.price                      as price,
  v.title                      as title, 
  v.created_at                 as created_at,
  v.updated_at                 as updated_at,
  p.status                     as status
from "**FixtureVariable1**" v 
join "**FixtureVariable2**" p on v.product_id = p.product_id
where v.sku is null

-- fixture postgresql-3f49790bd29face4b691
select 
  t.__destination_id as erp_customer_number
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.customer_id
where s.__id = @__id

-- fixture postgresql-44a005fc394ba888389c
select 
  s.__id          as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_productcategoryassignments" s
left join "__hss_pgdb_spf_assortment_products" t on t.product_number = s.product_number

-- fixture postgresql-4c6cbc0257a595506831
select 
  so.legacy_resource_id          as order_id,
  so.name                        as order_name,
  so.tags                        as tags,
  so.customer_email              as customer_email,
  so.customer_first_name         as customer_first_name,
  so.customer_last_name          as customer_last_name,
  so.customer_phone              as customer_phone,
  case when so.__pushed_notes is not null then 'fixture' else 'fixture' end as status,
  so.__pushed_notes              as notes  
from  "**FixtureVariable1**" so
where so.__destination_id is null

-- fixture postgresql-4d8a4488d4ad1c291c9e
select 
  s.item_number                       as item_number,
  s.product_color_id                  as product_color_id,
  s.product_size_id                   as product_size_id,
  s.product_style_id                  as product_style_id,
  CONCAT(s.item_number,'-', s.retail_variant_id)         as unique_id
from "__hss_msdfo_anoapi_productvariantreports" s
join "__hss_msdynamicsfo_retalassortments" t on  t.item_id = s.item_number
  and 
    (
      (
        (t.size  = s.product_size_id or (t.size is null and s.product_size_id is null))
        and (t.color = s.product_color_id or (t.color is null and s.product_color_id is null))
        and (t.style = s.product_style_id or (t.style is null and s.product_style_id is null))
      )
      or (t.size is null and t.color is null and t.style is null)
    )
where t.line_type = 'fixture'
and s.__id = @__id

-- fixture postgresql-4eb7f92ed455499ee574
SELECT assortment_id
FROM "**FixtureVariable1**"
WHERE allow_synced::numeric = 1;

-- fixture postgresql-4f4f2feac8577baff437
select 
  s.item_number                       as item_number,
  ''                                  as product_color_id,
  ''                                  as product_size_id,
  ''                                  as product_style_id,
  s.item_number                       as unique_id
from "__hss_msdfo_anoapi_simpleproducts" s
join "__hss_msdynamicsfo_retalassortments" t on t.item_id = s.item_number
where t.line_type = 'fixture' 
and s.__id = @__id

-- fixture postgresql-4f779da05671896af205
select 
  item_id
from "__hss_msdynamicsfo_retalassortments"
where item_id = @item_number
and line_type = 'fixture' and __status != '1' and __status != '1' and __status != '1'
limit 1;

-- fixture postgresql-5638d845c8b4836a65ce
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from  "__hss_spf_color_metaobjects" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-599f9abc73404d56dae1
select 
  s.__id                 as __from_id,
  t.customer_id          as __id,
  t.customer_id          as __destination_id
from "__hss_msdfo_spf_customers" s
join "schema_online_store_customer" t on t.customer_id = s.customer_account

-- fixture postgresql-5aa8ce22acbd5867b187
select 
    s.__id               as __from_id,
    t.__id,
    t.__destination_id
  from "__hss_msdfo_anoapi_productvariantreports" s
  join "__hss_msdynamicsfo_retalassortments" t on  t.item_id = s.item_number
    and 
      (
        (
          (t.size  = s.product_size_id or (t.size is null and s.product_size_id is null))
          and (t.color = s.product_color_id or (t.color is null and s.product_color_id is null))
          and (t.style = s.product_style_id or (t.style is null and s.product_style_id is null))
        )
        or (t.size is null and t.color is null and t.style is null)
      )
  where t.line_type = 'fixture'

-- fixture postgresql-5b6e03a440c652cb5c0f
select 
  count(s.product_category_name)::varchar  as total_products_in_category,
  (count(s.product_category_name) filter (where t.__destination_id is not null ))::varchar as total_products_synced_in_category,
  (count(s.product_category_name) filter (where r.line_type = 'fixture'))::varchar  as total_valid_products_in_category,
  s.product_category_name as product_category_name
from "__hss_msdynamicsfo_productcategoryassignments" s
left join "__hss_pgdb_spf_assortment_products" t on t.product_number = s.product_number
left join (select distinct item_id, line_type  from "__hss_msdynamicsfo_retalassortments" where line_type = 'fixture' ) r on r.item_id = s.product_number
group by s.product_category_name

-- fixture postgresql-615705f5267aee3c7514
select 
  shopify_category_id  
from "schema_category"
where d365_fno_category = @category_id
limit 1;

-- fixture postgresql-62d9808dc9ca037563ba
select 
  s.__id                  as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id

-- fixture postgresql-64f7a2ddea818a4ec918
SELECT
  MIN(price::numeric)       as price    
FROM
  "__hss_msdynamicsfo_salespriceagreement"
WHERE
  item_number = @item_number
  AND product_number = @product_number
  AND price_applicable_from_date <= (SELECT TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture'))
  AND (
    price_applicable_to_date = '2000-01-01' 
    OR price_applicable_to_date >= TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture')
  )
LIMIT 1

-- fixture postgresql-6573f14760fe9547af59
select 
  t.__destination_id as     erp_customer_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.customer_id
where s.__id  = @__id

-- fixture postgresql-6c5e8fc0f31c09a47b53
select 
  s.item_number                       as item_number,
  ''                                  as product_color_id,
  ''                                  as product_size_id,
  ''                                  as product_style_id,
  s.item_number                       as unique_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.item_id = s.item_number
where t.line_type = 'fixture' 
and s.__id = @__id

-- fixture postgresql-72eb86cd9419a6dce6cf
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.__destination_id = s.sales_order_number

-- fixture postgresql-77c0305e443a8c13d311
select 
  s.__id               as   __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.item_id = s.item_number
  and 
      (
        (
          (lower(t.size)  = lower(s.product_size_id) or (t.size is null and s.product_size_id is null))
          and (lower(t.color) = lower(s.product_color_id) or (t.color is null and s.product_color_id is null))
          and (lower(t.style) = lower(s.product_style_id) or (t.style is null and s.product_style_id is null))
        )
        or (t.size is null and t.color is null and t.style is null)
      )
where t.line_type = 'fixture'

-- fixture postgresql-787b264cd3fd9e3e6890
SELECT TO_CHAR(TO_TIMESTAMP(p.updated_at,'fixture') + INTERVAL '1' DAY, 'fixture') AS updated_at
FROM "__hss_shopify_productvariant" p
ORDER BY p.updated_at DESC
LIMIT 1;

-- fixture postgresql-7d5aa39051bc09d7b0ea
select 
    s.__id               as __from_id,
    t.__id,
    t.__destination_id
  from "**FixtureVariable1**" s
  join "**FixtureVariable2**" t on  t.item_id = s.item_number
    and 
      (
        (
          (t.size  = s.product_size_id or (t.size is null and s.product_size_id is null))
          and (t.color = s.product_color_id or (t.color is null and s.product_color_id is null))
          and (t.style = s.product_style_id or (t.style is null and s.product_style_id is null))
        )
        or (t.size is null and t.color is null and t.style is null)
      )
  where t.line_type = 'fixture'

-- fixture postgresql-7da18f63176662b437b3
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from "__hss_shopify_customer"  p
order by p.updated_at desc
limit 1;

-- fixture postgresql-80a5426344a3b328c76b
select 
  count(s.product_category_name)::varchar  as total_products_in_category,
  (count(s.product_category_name) filter (where t.__destination_id is not null ))::varchar as total_products_synced_in_category,
  (count(s.product_category_name) filter (where r.line_type = 'fixture'))::varchar  as total_valid_products_in_category,
  s.product_category_name as product_category_name
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.product_number = s.product_number
left join (select distinct item_id, line_type  from "**FixtureVariable3**" where line_type = 'fixture' ) r on r.item_id = s.product_number
group by s.product_category_name

-- fixture postgresql-811df1411cda0d26d07d
with 
  product as (select 
  s.item_number,
  s.product_name,
  s.product_sub_type as type,
  t.status as assortment_status
from"**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.item_id = s.item_number
where t.line_type = 'fixture'),
category as (select * from "**FixtureVariable3**")
select 
product.item_number             as item_number,
product.product_name            as product_name,
product.type                    as type,
product.assortment_status       as assortment_status
from product 
left join category on product.item_number = category.product_number 
where category.product_number is null

-- fixture postgresql-845d2fc8e1d11b31014b
select 
  s.__id                      as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.product_number = s.product_number

-- fixture postgresql-84c9eba968699b4d04f5
select 
  id
from "**FixtureVariable1**"
where product_code_value = @item_number
limit 1;

-- fixture postgresql-89ac9f9459006cfcecfa
select 
  s.__id                 as __from_id,
  t.customer_id          as __id,
  t.customer_id          as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.customer_id = s.customer_account

-- fixture postgresql-8b3c3a82712799418fc7
select 
  s.__id              as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.item_number = s.item_number

-- fixture postgresql-8c957a340081b640ffa0
select 
  s.__id                    as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.customer_id
where t.__destination_id != '{}'

-- fixture postgresql-9009cc63982e59446e5b
select 
  s.__id                    as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_salesorder" s
left join "__hss_shopify_customer" t on t.id = s.customer_id
where t.__destination_id != '{}'

-- fixture postgresql-90995fe9920f65d6a8d6
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**"  p
order by p.updated_at desc
limit 1;

-- fixture postgresql-92dc0b40a205ab4d78f8
SELECT 
  t.__destination_id                        AS shopify_product_id
FROM "**FixtureVariable1**" v
JOIN "**FixtureVariable2**" t 
  ON v.product_number = t.product_number
where v.__id = @__id

-- fixture postgresql-933025dffb1a82be446b
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_spf_invoices" s
join "__hss_shopify_salesorder" t on t.__destination_id = s.sales_order_number

-- fixture postgresql-94a1e48ef4fb1200b420
select 
    t.item_number,
    ''               as product_color_id,
    ''               as product_size_id,
    ''               as product_style_id,
    'fixture' as type
  from  "**FixtureVariable1**" t
  left join "**FixtureVariable2**" s on t.item_number = s.item_number
  left join "**FixtureVariable3**" a on  a.item_id = t.item_number
  where a.line_type = 'fixture' and t.product_sub_type = 'fixture' and s.__source_id is null
  union all
  select 
    t.item_number,
    t.product_color_id,
    t.product_size_id,
    t.product_style_id,
    'fixture' as type
  from  "**FixtureVariable4**" t
  left join "**FixtureVariable2**" s on t.item_number = s.item_number
  left join "**FixtureVariable3**" a on  a.item_id = t.item_number
  and 
      (
        (
          (a.size  = t.product_size_id or (a.size is null and t.product_size_id is null))
          and (a.color = t.product_color_id or (a.color is null and t.product_color_id is null))
          and (a.style = t.product_style_id or (a.style is null and t.product_style_id is null))
        )
        or (a.size is null and a.color is null and a.style is null)
      )
  where a.line_type = 'fixture' and s.__id is null

-- fixture postgresql-974ab92836c0d0919127
select 
  o.__destination_id             as erp_order_id,
  v.retail_variant_id            as retail_variant_id,
  v.product_size_id              as product_size_id,
  v.product_color_id             as product_color_id,
  v.product_style_id             as product_style_id,
  v.product_version_id           as product_version_id,
  case when p.item_number is not null then p.item_number else v.item_number end  as item_number
from "**FixtureVariable1**" l
join "**FixtureVariable2**" o on o.order_id = l.order_id
left join "**FixtureVariable3**" p on p.item_number = l.line_item_sku
left join "**FixtureVariable4**" v on  v.retail_variant_id = l.line_item_sku
where l.__id = @__id

-- fixture postgresql-9991dc09dc6b839da22a
SELECT 
    wm.fno_inventory_warehouse_id                 AS fno_inventory_warehouse_id,
    wm.fno_inventory_site_id                        AS fno_inventory_site_id
  FROM **FixtureVariable1** o
  LEFT JOIN  "**FixtureVariable2**"  wm ON o.location_id = wm.shopify_location_id
  where o.__id = @__id

-- fixture postgresql-9c04da9b960110c94b81
select
  a.item_id      as item_number,
  a.status       as assortment_status,
  a.assortment_id as assortment_id,
  p.product_name as product_name
from
   "**FixtureVariable1**" a
join  "**FixtureVariable2**" p on a.item_id = p.item_number
where a.line_type = 'fixture'
and p.product_sub_type = 'fixture'
and a.color is null
and a.size is null
and a.style is null

-- fixture postgresql-9efaf1f0be93521fc90a
select 
  s.item_number as item_number,
  s.product_name as product_name,
  s.product_sub_type as product_type,
  case when s.__destination_id is null then 'fixture' else 'fixture' end as status,
  t.status as assortment_status
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.item_id = s.item_number
where t.line_type = 'fixture'

-- fixture postgresql-9f22e990b09da55708d1
select 
  s.__id            as     __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_anoapi_simpleproducts" s
join "__hss_msdynamicsfo_retalassortments" t on t.item_id = s.item_number
where s.product_sub_type = 'fixture'
and t.line_type = 'fixture'

-- fixture postgresql-a01a04f05e22b245ec3b
select 
  s.item_number                       as item_number,
  s.product_color_id                  as product_color_id,
  s.product_size_id                   as product_size_id,
  s.product_style_id                  as product_style_id,
  CONCAT(s.item_number,'-', s.retail_variant_id)         as unique_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on  t.item_id = s.item_number
  and 
    (
      (
        (t.size  = s.product_size_id or (t.size is null and s.product_size_id is null))
        and (t.color = s.product_color_id or (t.color is null and s.product_color_id is null))
        and (t.style = s.product_style_id or (t.style is null and s.product_style_id is null))
      )
      or (t.size is null and t.color is null and t.style is null)
    )
where t.line_type = 'fixture'
and s.__id = @__id

-- fixture postgresql-a64604ee183646cca050
select 
  s.item_number                       as item_number,
  s.product_color_id                  as product_color_id,
  s.product_size_id                   as product_size_id,
  s.product_style_id                  as product_style_id,
  s.item_number                       as unique_id 
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.item_id = s.item_number
where s.product_sub_type = 'fixture'
and t.line_type = 'fixture'
and s.__id = @__id

-- fixture postgresql-a86941effa63424766a5
select 
  s.__id                      as __from_id,
  t.__id,
  t.__destination_id          as shopify_product_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.product_number = s.product_number
where s.__id = @__id

-- fixture postgresql-ac35570426dba5ada980
select 
  s.__id            as __from_id,
  t.__id,
  t.__destination_id as dynamic_fno_sales_order_id
from "__hss_spf_msdfo_salesordershippingphones" s
left join "__hss_shopify_salesorder" t on t.order_id = s.order_id
where s.__id = @__id

-- fixture postgresql-af66b4cd600ec3aaa3d8
select 
  s.__id            as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_msdfo_salesordershippingphones" s
left join "__hss_shopify_salesorder" t on t.order_id = s.order_id

-- fixture postgresql-b26a4339e2a1815fc920
select 
  t.__destination_id as shopify_product_id
from "__hss_pgdb_spf_assortment_product_variants" s
left join "__hss_pgdb_spf_assortment_products" t on t.item_number = s.item_number
where s.__id = @__id

-- fixture postgresql-b283270c53535fa03afb
select 
  s.__id          as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.product_number = s.product_number

-- fixture postgresql-b2bf096b65c80b32a2c8
SELECT
  MIN(price::numeric)       as price    
FROM
  "**FixtureVariable1**"
WHERE
  item_number = @item_number
  AND product_number = @product_number
  AND price_applicable_from_date <= (SELECT TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture'))
  AND (
    price_applicable_to_date = '2000-01-01' 
    OR price_applicable_to_date >= TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture')
  )
LIMIT 1

-- fixture postgresql-b63b5e6415f90532846f
WITH grouped_attributes AS (
  SELECT 
    v.item_number,
    v.product_color_id,
    v.product_size_id,
    v.product_style_id
  FROM "__hss_pgdb_spf_assortment_product_variants" v
  WHERE v.__id = @__id
)
SELECT attribute_name, attribute_value
FROM grouped_attributes,
LATERAL (
  VALUES 
    ('fixture', COALESCE(product_color_id, null)),
    ('fixture', COALESCE(product_size_id, null)),
    ('fixture', COALESCE(product_style_id, null))
) AS attributes(attribute_name, attribute_value)
WHERE attribute_value IS NOT NULL

-- fixture postgresql-b66c1e7aff2e23671cdb
select 
  s.__id                      as __from_id,
  t.__id,
  t.__destination_id          as shopify_product_id
from "__hss_msdfo_spf_productcategories" s
left join "__hss_pgdb_spf_assortment_products" t on t.product_number = s.product_number
where s.__id = @__id

-- fixture postgresql-bad7b5db327e86572781
select 
  s.__id            as __from_id,
  t.__id,
  t.__destination_id as dynamic_fno_sales_order_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id
where s.__id = @__id

-- fixture postgresql-bd89130fb8a2d608dcd2
select 
  s.__id             as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_salesorder_shipping" s
left join "__hss_shopify_salesorderlines" t on t.order_id = s.order_id

-- fixture postgresql-c28b5df71daa963d0f56
SELECT TO_CHAR(TO_TIMESTAMP(p.updated_at,'fixture') + INTERVAL '1' DAY, 'fixture') AS updated_at
FROM "__hss_shopify_productmetafield" p
ORDER BY p.updated_at DESC
LIMIT 1;

-- fixture postgresql-c4a1123df124e7a5839b
select 
  t.__destination_id as     erp_customer_id
from "__hss_shopify_salesorder" s
left join "__hss_shopify_customer" t on t.id = s.customer_id
where s.__id  = @__id

-- fixture postgresql-c9efe1366452d7ae1276
select 
  shopify_category_id  
from "**FixtureVariable1**"
where d365_fno_category = @category_id
limit 1;

-- fixture postgresql-ca98797f3d143e577571
SELECT 
  v.retail_variant_id      as sku,
  wm.shopify_location_id   as shopify_location_id
FROM **FixtureVariable1** w
LEFT JOIN "**FixtureVariable2**" v 
  ON w.item_number = v.item_number
    AND (lower(w.product_size_id) = lower(v.product_size_id) OR (w.product_size_id IS NULL AND v.product_size_id IS NULL))
    AND (lower(w.product_color_id) = lower(v.product_color_id) OR (w.product_color_id IS NULL AND v.product_color_id IS NULL))
    AND (lower(w.product_style_id) = lower(v.product_style_id) OR (w.product_style_id IS NULL AND v.product_style_id IS NULL))
LEFT JOIN "**FixtureVariable3**" wm
  ON w.inventory_warehouse_id = wm.fno_inventory_warehouse_id
    AND w.inventory_site_id = wm.fno_inventory_site_id
WHERE w.__id = @__id

-- fixture postgresql-cbd40e8ca41db1c31ec7
select retail_variant_id as sku
from "__hss_pgdb_spf_assortment_product_variants"
where item_number = @item_number
and product_variant_number = @product_number

-- fixture postgresql-ccb6e4a199af0703b617
select 
  s.__id            as     __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.item_id = s.item_number
where s.product_sub_type = 'fixture'
and t.line_type = 'fixture'

-- fixture postgresql-d0f8e0920ebbd7294fad
select 
  s.__id              as __from_id,
  t.__id,
  t.__destination_id
from "__hss_pgdb_spf_assortment_product_variants" s
left join "__hss_pgdb_spf_assortment_products" t on t.item_number = s.item_number

-- fixture postgresql-d1848a7820f4ddddbd54
WITH grouped_attributes AS (
  SELECT 
    v.item_number,
    jsonb_agg(DISTINCT jsonb_build_object('fixture', v.product_color_id)) 
      FILTER (WHERE v.product_color_id IS NOT NULL) AS color_values,
    jsonb_agg(DISTINCT jsonb_build_object('fixture', v.product_size_id)) 
      FILTER (WHERE v.product_size_id IS NOT NULL) AS size_values,
    jsonb_agg(DISTINCT jsonb_build_object('fixture', v.product_style_id)) 
      FILTER (WHERE v.product_style_id IS NOT NULL) AS style_values
  FROM "**FixtureVariable1**" p
  JOIN "**FixtureVariable2**" v on p.item_number = v.item_number
  WHERE p.__id = @__id
  GROUP BY v.item_number
)
SELECT attribute_name, attribute_values
FROM grouped_attributes,
LATERAL (
  VALUES 
    ('fixture', COALESCE(color_values, null)),
    ('fixture', COALESCE(size_values, null)),
    ('fixture', COALESCE(style_values, null))
) AS attributes(attribute_name, attribute_values)
WHERE attribute_values IS NOT NULL;

-- fixture postgresql-d5493858b1bcb00d10b7
select to_char(p.invoice_date::timestamptz - interval 'fixture', 'fixture') as created_at
from "**FixtureVariable1**"  p
order by p.invoice_date desc
limit 1;

-- fixture postgresql-da04c7fcd211b1410abd
SELECT fno_inventory_warehouse_id
FROM "__hsr_warehouse_mapping";

-- fixture postgresql-dcd8a41eaee5bd897ccd
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from  "**FixtureVariable1**" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-dd13821ac4161aa06f5a
SELECT fno_inventory_warehouse_id
FROM "**FixtureVariable1**";

-- fixture postgresql-deba81191b8a5368c848
WITH grouped_attributes AS (
  SELECT 
    v.item_number,
    jsonb_agg(DISTINCT jsonb_build_object('fixture', v.product_color_id)) 
      FILTER (WHERE v.product_color_id IS NOT NULL) AS color_values,
    jsonb_agg(DISTINCT jsonb_build_object('fixture', v.product_size_id)) 
      FILTER (WHERE v.product_size_id IS NOT NULL) AS size_values,
    jsonb_agg(DISTINCT jsonb_build_object('fixture', v.product_style_id)) 
      FILTER (WHERE v.product_style_id IS NOT NULL) AS style_values
  FROM "__hss_pgdb_spf_assortment_products" p
  JOIN "__hss_pgdb_spf_assortment_product_variants" v on p.item_number = v.item_number
  WHERE p.__id = @__id
  GROUP BY v.item_number
)
SELECT attribute_name, attribute_values
FROM grouped_attributes,
LATERAL (
  VALUES 
    ('fixture', COALESCE(color_values, null)),
    ('fixture', COALESCE(size_values, null)),
    ('fixture', COALESCE(style_values, null))
) AS attributes(attribute_name, attribute_values)
WHERE attribute_values IS NOT NULL;

-- fixture postgresql-e0b7838b2f4b2dbb5e67
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from  "__hss_shopify_product" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-e516d1004de56769c3e7
select 
  customer_id
from "schema_online_store_customer";

-- fixture postgresql-e71753591adc7763208d
select to_char(p.invoice_date::timestamptz - interval 'fixture', 'fixture') as created_at
from "__hss_msdfo_spf_invoices"  p
order by p.invoice_date desc
limit 1;

-- fixture postgresql-e81ced0f1f9a47b3a531
SELECT 
  v.retail_variant_id      as sku,
  wm.shopify_location_id   as shopify_location_id
FROM __hss_msdynamicsfo_warehouseonhand w
LEFT JOIN "__hss_pgdb_spf_assortment_product_variants" v 
  ON w.item_number = v.item_number
    AND (lower(w.product_size_id) = lower(v.product_size_id) OR (w.product_size_id IS NULL AND v.product_size_id IS NULL))
    AND (lower(w.product_color_id) = lower(v.product_color_id) OR (w.product_color_id IS NULL AND v.product_color_id IS NULL))
    AND (lower(w.product_style_id) = lower(v.product_style_id) OR (w.product_style_id IS NULL AND v.product_style_id IS NULL))
LEFT JOIN "__hsr_warehouse_mapping" wm
  ON w.inventory_warehouse_id = wm.fno_inventory_warehouse_id
    AND w.inventory_site_id = wm.fno_inventory_site_id
WHERE w.__id = @__id

-- fixture postgresql-e93521359349de9899b9
select 
  s.__id                      as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_spf_productcategories" s
left join "__hss_pgdb_spf_assortment_products" t on t.product_number = s.product_number

-- fixture postgresql-eab2c380cbd987c4c478
select
  a.item_id      as item_number,
  a.status       as assortment_status,
  a.assortment_id as assortment_id,
  p.product_name as product_name
from
   "__hss_msdynamicsfo_retalassortments" a
join  "__hss_pgdb_spf_assortment_products" p on a.item_id = p.item_number
where a.line_type = 'fixture'
and p.product_sub_type = 'fixture'
and a.color is null
and a.size is null
and a.style is null

-- fixture postgresql-f01538490715126fa69d
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id

-- fixture postgresql-f0a74c027f048ad2bb84
select 
  t.order_id as shopify_order_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.__destination_id = s.sales_order_number
where s.__id = @__id

-- fixture postgresql-f0c89f02a1b285ab6cbc
select 
  s.item_number as item_number,
  s.product_name as product_name,
  s.product_sub_type as product_type,
  case when s.__destination_id is null then 'fixture' else 'fixture' end as status,
  t.status as assortment_status
from "__hss_pgdb_spf_assortment_products" s
join "__hss_msdynamicsfo_retalassortments" t on t.item_id = s.item_number
where t.line_type = 'fixture'

-- fixture postgresql-f19c1d871e5a094fccf9
select 
  s.__id               as   __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_warehouseonhand" s
join "__hss_msdynamicsfo_retalassortments" t on t.item_id = s.item_number
  and 
      (
        (
          (lower(t.size)  = lower(s.product_size_id) or (t.size is null and s.product_size_id is null))
          and (lower(t.color) = lower(s.product_color_id) or (t.color is null and s.product_color_id is null))
          and (lower(t.style) = lower(s.product_style_id) or (t.style is null and s.product_style_id is null))
        )
        or (t.size is null and t.color is null and t.style is null)
      )
where t.line_type = 'fixture' and t.__status != '1' and t.__status != '1' and t.__status != '1'

-- fixture postgresql-f4c9460d5938a7339969
select 
  s.__id            as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id

-- fixture postgresql-f88882b3dd669602c55f
SELECT TO_CHAR(TO_TIMESTAMP(p.updated_at,'fixture') + INTERVAL '1' DAY, 'fixture') AS updated_at
FROM "**FixtureVariable1**" p
ORDER BY p.updated_at DESC
LIMIT 1;

-- fixture postgresql-fc01cb669d6ef26a6c33
select 
  s.__id            as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_salesorderlines" s
left join "__hss_shopify_salesorder" t on t.order_id = s.order_id

-- fixture postgresql-fd4faaf7cbfb918f7a18
SELECT assortment_id
FROM "__hsr_msdynamicsfo_assortment"
WHERE allow_synced::numeric = 1;

-- fixture postgresql-fd919c9c5a7f7152b3f2
select 
    t.item_number,
    ''               as product_color_id,
    ''               as product_size_id,
    ''               as product_style_id,
    'fixture' as type
  from  "__hss_pgdb_spf_assortment_products" t
  left join "__hss_msdynamicsfo_salespriceagreement" s on t.item_number = s.item_number
  left join "__hss_msdynamicsfo_retalassortments" a on  a.item_id = t.item_number
  where a.line_type = 'fixture' and t.product_sub_type = 'fixture' and s.__source_id is null
  union all
  select 
    t.item_number,
    t.product_color_id,
    t.product_size_id,
    t.product_style_id,
    'fixture' as type
  from  "__hss_pgdb_spf_assortment_product_variants" t
  left join "__hss_msdynamicsfo_salespriceagreement" s on t.item_number = s.item_number
  left join "__hss_msdynamicsfo_retalassortments" a on  a.item_id = t.item_number
  and 
      (
        (
          (a.size  = t.product_size_id or (a.size is null and t.product_size_id is null))
          and (a.color = t.product_color_id or (a.color is null and t.product_color_id is null))
          and (a.style = t.product_style_id or (a.style is null and t.product_style_id is null))
        )
        or (a.size is null and a.color is null and a.style is null)
      )
  where a.line_type = 'fixture' and s.__id is null

-- fixture postgresql-ff12ea0aa05558410f9f
select 
  s.__id                  as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_salesorder_shipping" s
left join "__hss_spf_msdfo_salesordershippingphones" t on t.order_id = s.order_id

