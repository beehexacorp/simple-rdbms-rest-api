-- fixture postgresql-00c02b5cad0660a98ab6
select 
  s.__id          as __from_id,
  t.__id,
  t.product_id    as __destination_id
from "__hss_sp_product_codes" s
join "__hsr_duplicateproduct" t on s.id = t.duplicated_product_id
where t.action = 'fixture'

-- fixture postgresql-01deb4b7d693a1ac08eb
select 
  s.__id     as __from_id,
  t.__id,
  case when position('fixture' in lower(t.attribute_name)) = 0 and position('fixture' in lower(t.attribute_value)) = 0
  then t.product_id else null end as __destination_id
from __hss_kv_products_variants s
join __hss_kv_product_attributes t on t.product_id = s.variant_product_id

-- fixture postgresql-0a2c6bb75204b872b6e4
select 
  shopify_sku
from __hss_schema_kiotviet_product_codes
where kiotviet_sku = @variant_sku
limit 1;

-- fixture postgresql-0c6d0b98a920e764a22a
select
  p.variant_product_id                as kiotviet_id,
  p.master_product_id as kiotviet_master_product_id,
  p.code              as kiotivet_sku,
  p.name              as kiotivet_name,
  sp.variant_sku      as shopify_sku,
  sp.id               as shopify_id,
  sp.title            as shopify_name,
  p.is_active as kiotviet_status,
  sp.status as shopify_status,
  c.product_code_value as product_code_mapping,
  p.__destination_id
from __hss_kv_products_variants p
left join __hss_schema_kiotviet_product_codes pc on p.variant_product_code = pc.kiotviet_sku
left join __hss_sp_product_variants sp on pc.shopify_sku = sp.sku
left join __hss_sp_product_codes c on c.product_code_value = p.variant_product_code
where p.is_active = 'fixture' and p.__destination_id  is not null and p.__destination_id != '{}' and 
p.variant_product_id > '{{ fixture_value }}'
order by p.variant_product_id 
limit {{ fixture_value }};

-- fixture postgresql-16d82c332bd115590681
SELECT 
  c.__id                                  AS __customer_id,
  c.customer_first_name                   AS customer_first_name,
  c.customer_last_name                    AS customer_last_name,
  c.customer_phone                        AS customer_phone,
  c.customer_address_phone                AS customer_address_phone,
  c.customer_email                        AS customer_email
FROM __hss_shopify_sales_orders s
JOIN "__hss_shopify_sales_order_customers" c ON s.customer_id = c.customer_id and s.order_id = c.order_id
where s.__id = @__id

-- fixture postgresql-17caa8bca5219b60b6d0
select
  v.__id as __from_id, 
  p.__id,
  p.__destination_id
from __hss_shopify_sales_orders v
join __hss_shopify_sales_order_customers p on v.customer_id = p.customer_id and v.order_id = p.order_id

-- fixture postgresql-1e8927621655e4a79e32
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
  from __hss_sp_products p
  order by p.updated_at desc
  limit 1;

-- fixture postgresql-20b1c3d98d6adf4c9277
select to_char(to_timestamp(p.updated_at,'fixture'), 'fixture') as updated_at
from __hss_sp_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-20c641b3026e2dacc418
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_sp_product_variants p
order by p.updated_at desc
limit 1;

-- fixture postgresql-29c02eed9044cf650d0e
select 
  id
from "__hss_sp_product_codes"
where product_code_value = @sku 
and __destination_id is null
limit 1;

-- fixture postgresql-30696d3e49605e5c693a
select to_char(to_timestamp(p.modified_date,'fixture') + interval '1' day, 'fixture') as modified_date 
from __hss_kv_products p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-364ece22fbdd6f2a8e61
select to_char(to_timestamp(p.updated_at,'fixture'), 'fixture') as updated_at
from __hss_sp_product_codes p
order by p.updated_at desc
limit 1;

-- fixture postgresql-3a5b27fb95d7a1fa2f23
select 
  v.__id as __from_id, 
  p.__id,
  p.__destination_id
from __hss_shopify_sales_orders v
left join __hss_shopify_sales_order_lines l on l.order_id = v.order_id
left join __hss_shopify_sales_order_refund_line_items r on r.order_id = v.order_id and r.refund_line_item_line_item_sku = l.line_item_sku
left join __hss_schema_kiotviet_product_codes kpc on l.line_item_sku = kpc.shopify_sku
left join __hss_kv_products_variants p 
on (p.variant_product_code = l.line_item_sku) 
or (p.variant_product_code = kpc.kiotviet_sku)
where  
l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)

-- fixture postgresql-4094c55ca84e111718bf
select distinct
  p.__destination_id as shopify_product_id
from __hss_kv_products_variants_stock v
left join __hss_kv_products_variants vv on v.variant_product_id = vv.variant_product_id
left join __hss_kv_products p on p.id = vv.master_product_id
where v.__id = @__id

-- fixture postgresql-418a9592c8454b038041
select 
  id
from "**FixtureVariable1**"
where product_code_value = @sku 
and __destination_id is null
limit 1;

-- fixture postgresql-457b74dd9397bb9f2c56
select to_char(to_timestamp(p.updated_at,'fixture') at time zone 'fixture', 'fixture') as updated_at
from __hss_shopify_customers p
order by updated_at desc
limit 1;

-- fixture postgresql-48fa3ce4a6f1250dd9b7
select to_char(to_timestamp(p.modified_date,'fixture') + interval '1' day, 'fixture') as modified_date 
from "**FixtureVariable1**" p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-4ba2653c3182a7e294f7
select 
  pv.__id as __from_id,
  pv.variant_sku,
  po.*,
  case 
    when po.option_position = '1' then pv.variant_option1
    when po.option_position = '1' then pv.variant_option2
    else pv.variant_option3
  end as attribute_value
from __hss_sp_product_options po
inner join __hss_sp_product_variants pv on pv.id = po.id
where pv.__id = @__id and lower(attribute_value) != 'fixture'
order by pv.__id

-- fixture postgresql-54fa4ac01c87a87ae6dc
select 
  s.__id            as __from_id,
  t.__id,
  t.product_id      as __destination_id
from "__hss_sp_products" s
join "__hss_sp_product_variants" t on s.id = t.product_id
where t.sku is null and s.status = 'fixture'

-- fixture postgresql-5a205ae7db844b189b64
select 
  s.__id     as __from_id,
  t.__id,
  t.product_id      as __destination_id
from __hss_kv_products s
join __hss_kv_product_attributes t on t.product_id = s.id
where position('fixture' in lower(t.attribute_name)) = 0
and position('fixture' in lower(t.attribute_value)) = 0

-- fixture postgresql-5e6e9f0fc2a59eb16c2d
SELECT 
  c.__id                                  AS __customer_id,
  c.customer_first_name                   AS customer_first_name,
  c.customer_last_name                    AS customer_last_name,
  c.customer_phone                        AS customer_phone,
  c.customer_address_phone                AS customer_address_phone,
  c.customer_email                        AS customer_email
FROM **FixtureVariable1** s
JOIN "**FixtureVariable2**" c ON s.customer_id = c.customer_id and s.order_id = c.order_id
where s.__id = @__id

-- fixture postgresql-5e77b277f9b1ba842604
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
  from **FixtureVariable1** p
  order by p.updated_at desc
  limit 1;

-- fixture postgresql-5ebb01a6bd234b83829b
SELECT 
  p.__destination_id as shopify_product_id
FROM __hss_kv_products p
where exists (select id from __hss_kv_products_variants v 
where v.master_product_id = p.id and v.__id = @__id)

-- fixture postgresql-5f37461402e83ac6193e
select to_char(to_timestamp(p.modified_date,'fixture') + interval '1' day, 'fixture') as modified_date 
from __hss_kiotviet_customers p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-6331d76b2a4b94153796
select p.__id as __from_id, pv.*
from __hss_sp_products p
inner join __hss_sp_product_variants pv on p.id = pv.id
inner join __hss_sp_product_codes pc on pc.id = pv.id and pc.product_code_value = pv.variant_sku
where p.__id = any(@Ids)
order by p.__id

-- fixture postgresql-6b02ad524dc8db66afd3
select 
  v.__id as __from_id, 
  p.*,
  l.line_item_price,
  l.line_item_quantity,
  l.line_item_sku,
  kpc.kiotviet_sku,
  case when r.refund_line_item_line_item_quantity is not null then r.refund_line_item_line_item_quantity else '1' end as line_item_refund_quantity
from __hss_shopify_sales_orders v
left join __hss_shopify_sales_order_lines l on l.order_id = v.order_id
left join __hss_shopify_sales_order_refund_line_items r on r.order_id = v.order_id and r.refund_line_item_line_item_sku = l.line_item_sku
left join __hss_schema_kiotviet_product_codes kpc on l.line_item_sku = kpc.shopify_sku
left join __hss_kv_products_variants p 
on p.variant_product_code = l.line_item_sku 
and p.__destination_id != '{}' 
or p.variant_product_code = kpc.kiotviet_sku
where v.__id = any(@Ids) and l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)
order by v.__id;

-- fixture postgresql-6b1a23c55a213ce3ceda
select 
  v.__id as __from_id, 
  p.*,
  l.line_item_price,
  l.line_item_quantity,
  l.line_item_sku,
  kpc.kiotviet_sku,
  case when r.refund_line_item_line_item_quantity is not null then r.refund_line_item_line_item_quantity else '1' end as line_item_refund_quantity
from __hss_shopify_sales_orders v
left join __hss_shopify_sales_order_lines l on l.order_id = v.order_id
left join __hss_shopify_sales_order_refund_line_items r on r.order_id = v.order_id and r.refund_line_item_line_item_sku = l.line_item_sku
left join __hss_schema_kiotviet_product_codes kpc on l.line_item_sku = kpc.shopify_sku
left join __hss_kv_products_variants p 
on p.variant_product_code = l.line_item_sku 
and p.__destination_id != '{}' 
or p.variant_product_code = kpc.kiotviet_sku
where v.__id = @__id and l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)
order by v.__id;

-- fixture postgresql-6ce842751adf71c48a1f
select extenal_customer_id from (
  select 
    c.__source_id as extenal_customer_id
  from __hss_shopify_sales_orders v
  left join __hss_shopify_sales_order_customers sc on sc.order_id = v.order_id
  left join __hss_kiotviet_customers c on lower(c.email) = lower(sc.customer_email)
  where v.__id = @__id
  union all 
  select 
    c.__source_id as extenal_customer_id
  from __hss_shopify_sales_orders v
  left join __hss_shopify_sales_order_customers sc on sc.order_id = v.order_id
  left join __hss_kiotviet_customers c on regexp_replace(sc.customer_phone, 'fixture', '') = regexp_replace(c.customer_phone, 'fixture', '')
  where v.__id = @__id
) _
order by length(_.extenal_customer_id), _.extenal_customer_id
limit 1

-- fixture postgresql-782360428d810d2d1626
select v.__id as __from_id, p.__id, p.__destination_id from __hss_kv_products_variants_stock v left join __hss_kv_products_variants vv on v.variant_product_id = vv.variant_product_id left join __hss_kv_products p on p.id = vv.master_product_id where p.__destination_id != '{}' and v.__destination_id is not null and v.__destination_id != '{}'

-- fixture postgresql-7898e6d3091d79c1a515
select 
  case when lower(a.attribute_name) = 'fixture' or lower(a.attribute_name) = 'fixture' then 'fixture' else
      case when lower(a.attribute_name) = 'fixture' then 'fixture' else  a.attribute_name end end as attribute_name,
  a.attribute_value          as attribute_value
from __hss_kv_products_variants v 
left join __hss_kv_product_attributes a on a.product_id = v.variant_product_id
where position('fixture' in lower(a.attribute_name)) = 0
  and position('fixture' in lower(a.attribute_value)) = 0
  and v.__id = @__id

-- fixture postgresql-7a676354ff07ef5a7870
select 
  s.__id          as __from_id,
  t.__id,
  t.product_id    as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on s.id = t.duplicated_product_id
where t.action = 'fixture'

-- fixture postgresql-7e49b93a3c8b13569b61
select 
    p.code,
    p.full_name,
    l.line_item_price,
    l.line_item_quantity,
    l.line_item_sku,
    kpc.kiotviet_sku,
    p.variant_product_code,
    case when r.refund_line_item_line_item_quantity is not null then r.refund_line_item_line_item_quantity else '1' end as line_item_refund_quantity
  from __hss_shopify_sales_orders v
  left join __hss_shopify_sales_order_lines l on l.order_id = v.order_id
  left join __hss_shopify_sales_order_refund_line_items r on r.order_id = v.order_id and r.refund_line_item_line_item_sku = l.line_item_sku
  left join __hss_schema_kiotviet_product_codes kpc on l.line_item_sku = kpc.shopify_sku
  left join __hss_kv_products_variants p 
  on p.variant_product_code = l.line_item_sku 
  and p.__destination_id != '{}' 
  or p.variant_product_code = kpc.kiotviet_sku
  where l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)
  and v.__id = @__id

-- fixture postgresql-8a9049cf64d319fcbe6f
select p.__id as __from_id, pv.*
from __hss_sp_products p
inner join __hss_sp_product_variants pv on p.id = pv.id
inner join __hss_sp_product_codes pc on pc.id = pv.id and pc.product_code_value = pv.variant_sku
where p.__id = @__id
order by p.__id

-- fixture postgresql-95cd093e7254dbb37c5a
select * from (
  select 
    v.__id as __from_id, 
    c.__id,
    c.__source_id as __destination_id
  from __hss_shopify_sales_orders v
  left join __hss_shopify_sales_order_customers sc on sc.order_id = v.order_id
  left join __hss_kiotviet_customers c on lower(c.email) = lower(sc.customer_email)
  where v.__id = @__id
  union all 
  select 
    v.__id as __from_id, 
    c.__id,
    c.__source_id as __destination_id
  from __hss_shopify_sales_orders v
  left join __hss_shopify_sales_order_customers sc on sc.order_id = v.order_id
  left join __hss_kiotviet_customers c on regexp_replace(sc.customer_phone, 'fixture', '') = regexp_replace(customer_phone, 'fixture', '')
  where v.__id = @__id
) _
order by length(_.__destination_id), _.__destination_id
limit 1

-- fixture postgresql-a22c966f5cff7ebd14fd
select 
  p.__id as __from_id,
  pv.variant_sku,
  po.*,
  case 
    when po.option_position = '1' then pv.variant_option1
    when po.option_position = '1' then pv.variant_option2
    else pv.variant_option3
  end as attribute_value
from __hss_sp_product_options po
inner join __hss_sp_product_variants pv on pv.id = po.id
inner join __hss_sp_products p on p.id = po.id
inner join __hss_sp_product_codes pc on pc.id = p.id and pc.product_code_value = pv.variant_sku
where p.__id = @__id
order by p.__id

-- fixture postgresql-a2d148fa40796b89f385
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-a7d610238f1242aaf4dd
select 
  p.__id as __from_id,
  pv.variant_sku,
  po.*,
  case 
    when po.option_position = '1' then pv.variant_option1
    when po.option_position = '1' then pv.variant_option2
    else pv.variant_option3
  end as attribute_value
from __hss_sp_product_options po
inner join __hss_sp_product_variants pv on pv.id = po.id
inner join __hss_sp_products p on p.id = po.id
inner join __hss_sp_product_codes pc on pc.id = p.id and pc.product_code_value = pv.variant_sku
where p.__id = any(@Ids)
order by p.__id

-- fixture postgresql-b78904eefe32b4291f19
select * from (
  select 
    v.__id as __from_id, 
    c.__id,
    c.__source_id as __destination_id
  from __hss_shopify_sales_orders v
  left join __hss_shopify_sales_order_customers sc on sc.order_id = v.order_id
  left join __hss_kiotviet_customers c on lower(c.email) = lower(sc.customer_email)
  where v.__id = any(@Ids)
  union all 
  select 
    v.__id as __from_id, 
    c.__id,
    c.__source_id as __destination_id
  from __hss_shopify_sales_orders v
  left join __hss_shopify_sales_order_customers sc on sc.order_id = v.order_id
  left join __hss_kiotviet_customers c on regexp_replace(sc.customer_phone, 'fixture', '') = regexp_replace(customer_phone, 'fixture', '')
  where v.__id = any(@Ids)
) _
order by length(_.__destination_id), _.__destination_id
limit 1

-- fixture postgresql-c3ec4e53040da36d4d70
select 
  pv.__id as __from_id,
  pv.variant_sku,
  po.*,
  case 
    when po.option_position = '1' then pv.variant_option1
    when po.option_position = '1' then pv.variant_option2
    else pv.variant_option3
  end as attribute_value
from __hss_sp_product_options po
inner join __hss_sp_product_variants pv on pv.id = po.id
where pv.__id = any(@Ids) and lower(attribute_value) != 'fixture'
order by pv.__id

-- fixture postgresql-cd4ae989164e539c585a
select * from (
  select 
    kvp.__id,
    case when lower(a.attribute_name) = 'fixture' or lower(a.attribute_name) = 'fixture' then 'fixture' else
      case when lower(a.attribute_name) = 'fixture' then 'fixture' else  a.attribute_name end end as attribute_name,
    aa.attribute_values,
    aa.__rn
  from __hss_kv_products kvp
  left join __hss_kv_product_attributes a on a.product_id = kvp.id 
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
  from __hss_kv_products p 
    left join __hss_kv_products_variants v on v.master_product_id = p.id
    left join __hss_kv_product_attributes a on a.product_id = v.variant_product_id 
    where a.__id is not null and lower(a.attribute_value)  != 'fixture') as atbs
    group by atbs.id, atbs.attribute_name
  ) aa on aa.product_id = kvp.id and aa.attribute_name = a.attribute_name 
  where a.__id is not null 
) s 
where s.__rn <= 3
and s.__id = @__id

-- fixture postgresql-ced1bb9bc6a6ee322389
select to_char(to_timestamp(p.updated_at,'fixture'), 'fixture') as updated_at
from __hss_shopify_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-ceee1a969587b5a81c7e
select 
  v.sku                as shopify_sku, 
  c.shopify_sku        as shopifiy_old_sku, 
  v.product_title      as shopify_product_title,
  v.product_id         as shopify_product_id,
  v.variant_id         as shopify_variant_id,
  p.status             as shopify_product_status,
  coalesce(kv.variant_product_code,c.kiotviet_sku) as kiotviet_mapping_sku 
from __hss_sp_product_variants v
join __hss_sp_products p on v.product_id = p.id 
left join __hss_schema_kiotviet_product_codes c on c.shopify_sku = v.sku 
left join __hss_kv_products_variants kv on v.sku = kv.variant_product_code
where p.status != 'fixture'
and v.sku is not null and (kv.variant_product_code is null and c.kiotviet_sku is null )
and p.status = 'fixture'
limit @__limit

-- fixture postgresql-d56f7390e07bc557275b
select 
  code                      as master_sku,
  full_name                 as full_name,
  is_active                 as product_is_active,
  category_name             as category_name,
  allows_sale               as allows_sale,
  variant_product_code      as sku,
  variant_branch_name       as branch_name,
  variant_product_is_active as variant_is_active,
  modified_date             as modified_date
from
__hss_kv_products where __destination_id = '{}'
limit @__limit

-- fixture postgresql-d7e31d8eb98bd92e708a
select shopify_sku
from __hss_schema_kiotviet_product_codes
where kiotviet_sku = @variant_sku
limit 1;

-- fixture postgresql-e0f21e97109281f93dcd
select 
  s.__id            as __from_id,
  t.__id,
  t.product_id      as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on s.id = t.product_id
where t.sku is null and s.status = 'fixture'

-- fixture postgresql-e195fc4b916f1f78886b
select to_char(to_timestamp(p.modified_date,'fixture') + interval '1' day, 'fixture') as modified_date 
from "__hss_kv_sales_order" p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-eaff3318271a263251c4
select 
  c.shopify_sku
from __hss_schema_kiotviet_product_codes c
join __hss_sp_product_variants v on c.shopify_sku = v.sku
where c.kiotviet_sku = @sku 
limit 1;

-- fixture postgresql-ecf818e5fe64c5f3217b
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_shopify_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-edfd703bcce64dffa242
with product 
  as (
  select 
  pc.id                        as duplicated_product_id,
  pc.product_code_value        as product_code,
  p.__destination_id           as product_id,
  case when pc.id = p.__destination_id then 'fixture' else 'fixture' end as action
 from __hss_sp_product_codes pc
 join __hss_kv_products p on pc.product_code_value = p.code),
product_count as (
  select 
    product_code_value         as product_code,
    count(*)                   as duplicates
  from __hss_sp_product_codes
  group by product_code_value )
select 
  product.duplicated_product_id,
  product.product_code,
  product.product_id,
  product.action,
  product_count.duplicates::varchar as duplicates
from product 
join product_count on product.product_code = product_count.product_code
where product_count.duplicates > 1

