-- fixture postgresql-02e8ead28e7d19116469
select p.modified_on  as modified_on
from "**FixtureVariable1**" p
order by p.modified_on desc
limit 1;

-- fixture postgresql-046d963c6bbaec770d6f
SELECT 
  o.__id as __from_id,
  c.__destination_id,
  c.__id
FROM "__hss_sapoomni_sales_orders_2" o
LEFT JOIN "__hss_sapoomni_customers_2" c on o.customer_id = c.id

-- fixture postgresql-059c6668d9854cb7935f
select
  pov.option_name,
  pov.option_value
from  "**FixtureVariable1**" pov
where pov.product_id = @product_id

-- fixture postgresql-0787d94c11f620f608ac
SELECT 
  order_id,
  shipment_id,
  shipment_delivery_service_provider_id         as service_provider_id, 
  shipment_service_name                         as service_name,
  shipment_tracking_code                        as tracking_code,
  shipment_note
FROM __hss_sapoomni_order_shipments
WHERE shipment_id > '{{ fixture_value }}'
ORDER BY shipment_id
LIMIT {{ fixture_value }}

-- fixture postgresql-0a7367f705c6dacb9e0a
select 
  so.__id                     as __from_id,
  sv.__id,
  sv.sku                         as __destination_id
from "**FixtureVariable1**" so
join "**FixtureVariable2**" ol on so.order_id = ol.order_id
left join "**FixtureVariable3**" sv on ol.line_item_sku = sv.sku

-- fixture postgresql-0bd6afcc74448664d260
select 
  s.__id      as __from_id,
  t.__id,
  t.id        as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.product_id 
where t.status = 'fixture' and t.__status &(2|4) = 0

-- fixture postgresql-0d800bf7988436aaa8d6
select __id       as id
from "**FixtureVariable1**"
where sku = @sku and __destination_id != @variant_id
and __status & (2|4) = 0

-- fixture postgresql-0da2e174260f2176d12f
select to_char(to_timestamp(p.updated_at,'fixture') at time zone 'fixture', 'fixture') as updated_at
from __hss_shopify_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-0dee9b4df8a1b9884b45
select 
  sv.product_id                    as product_id,
  ol.line_item_price               as line_item_price,
  ol.line_item_quantity            as line_item_quantity,
  sv.id                            as variant_id,
  sv.price                         as initial_price,
  ol.line_item_total_discount      as line_item_total_discount
from "**FixtureVariable1**" so
join "**FixtureVariable2**" ol on so.order_id = ol.order_id
left join "**FixtureVariable3**" sv on ol.line_item_sku = sv.sku and sv.__status & (2|4) = 0
where  so.__id = @__id

-- fixture postgresql-0ff798ce6917b8e252d2
SELECT 
  p.__destination_id                        AS shopify_product_id
FROM __hss_sapoomni_variants v
JOIN __hss_sapoomni_products p ON v.product_id = p.id
where v.__id = @__id

-- fixture postgresql-10ebb8df4f90b42d3f80
select 
  ca.__id as __from_id,
  c.__id as __id,
  c.__source_id as __source_id,
  c.__destination_id as __destination_id
from __hss_transform_sapoomni_customer_addresses ca
join __hss_transform_sapoomni_customers c on ca.customer_id = c.id
where ca.__id = @__id

-- fixture postgresql-1554fd4eac740edd2566
select 
  s.__id                as __from_id,
  t.__id,
  t.shopify_location_id as __destination_id
from "__hss_spf_double_check_inventories" s
left join "__hss_spf_warehouses_mappings" t on (t.sapo_location_id = s.location_id) and (t.__status & (2|4) = 0)

-- fixture postgresql-15d8e17195371abe23b7
SELECT v.__id AS id
FROM  "**FixtureVariable1**" v
WHERE v.product_id = (
    SELECT product_id
    FROM  "**FixtureVariable1**"
    WHERE sku = @sku
      AND (__status & 2) = 0
    LIMIT 1
)

-- fixture postgresql-15e4ce2b7861f1250cc8
SELECT 
  c.id                      as id,
  c.first_name,
  c.last_name,
  c.phone                   as phone_number,
  c.email
FROM "__hss_shopify_customers" c 
WHERE c.__id = @__id

-- fixture postgresql-1744152c9e1337a93e0f
select  distinct 
  p.__id as __from_id, 
  p.__id as __source_id,
  vp.__id, 
  p.__destination_id,
  vp.value,
  vp.price_list_id
from __hss_sapoomni_products p
  join __hss_sapoomni_variant_prices vp on p.id = vp.product_id
where p.__id =@__id and vp.price_list_id ='1'

-- fixture postgresql-17982d1efe9db94274e8
select 
  vp.__id 		as __from_id,
  v.__id,
  v.__destination_id      
from "__hss_sapoomni_variant_prices" vp
left join "__hss_sapoomni_variants" v on vp.variant_id = v.variant_id 
where v.__destination_id != '{}' 
  and v.__destination_id != '{}'
  and v.__destination_id != '{}'
  and v.__destination_id != '{}'

-- fixture postgresql-19f712fcf139e2ec0a06
SELECT 
  c.__destination_id  as shopify_customer_id,
  c.phone_number      as customer_phone,
  c.name              as customer_name,
  c.email             as customer_email
FROM "__hss_sapoomni_sales_orders_2" o
JOIN "__hss_sapoomni_customers_2" c on o.customer_id = c.id
where o.__id = @__id

-- fixture postgresql-1c63216eb5c09f88e6bb
select 
  v.sku,
  v.price,
  v.option1                        as option1_value, 
  v.option2                        as option2_value,
  v.option3                        as option3_value 
from  "**FixtureVariable1**" p 
join "**FixtureVariable2**" v on p.product_id = v.product_id 
where p.__id = @__id 
  and p.status = 'fixture'
  and v.sku not in (select sku from "**FixtureVariable3**" where __status & (2|4) = 0)
order by v.created_on asc

-- fixture postgresql-1d2f0f28e900d189ab4b
select 
  s.__id                     as __from_id,
  t.__id,
  t.sapo_location_id              as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sapo_location_id = s.location_id
where t.__status = 0

-- fixture postgresql-1ef003b19a6a7f4273a2
select 
  i.variant_name,
  i.quantity,
  i.discount_rate,
  i.tax_rate,
  i.tax_amount,
  i.note,
  i.order_modified_on,
  i.modified_on,
  i.sku,
  i.price,
  vp.value          		as initial_price,
  i.discount_amount,
  spv.price             as shopify_price,
  v.__destination_id    as shopify_variant_id
from "**FixtureVariable1**" o
left join __hss_sapoomni_line_items i on o.order_id = i.order_id
left join __hss_sapoomni_variants v on i.sku = v.sku 
left join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id and vp.price_list_id ='1' 
left join __hss_sp_product_variants spv on spv.variant_id = v.__destination_id
where o.__id = @__id

-- fixture postgresql-1ef9688cb5ccaed6fde6
SELECT COALESCE(MIN(
         FLOOR( GREATEST(COALESCE(NULLIF(l.available, '')::numeric, 0), 0)
                / GREATEST(COALESCE(NULLIF(v.variant_components_quantity, '')::numeric, 1), 1) )
       ), 0) AS combo_available
FROM "__hss__variant_combos" v
LEFT JOIN "__hss_spf_double_check_inventories" l
       ON  l.inventory_item_id = v.variant_components_inventory_item_id
       AND l.location_id       = @location_id
       AND l.__status & (2|4)  = 0
WHERE v.inventory_item_id = @combo_inventory_item_id
  AND v.__status & (2|4)  = 0

-- fixture postgresql-20a9fb3d54f678bca16f
select 
  sv.inventory_item_id
from "__hss_sapo_inventories_messages_v2" i 
left join __hss_sapoomni_variants v on i.variant_id = v.variant_id 
left join  "__hss_sp_product_variants" sv on v.__destination_id = sv.variant_id
where i.__id = @__id

-- fixture postgresql-21cb84583c1321c7bccb
select 
 s.__destination_id as sapo_sales_order_id
from "**FixtureVariable1**" s
where s.order_id = @order_id

-- fixture postgresql-223a47268f8b95e9ca60
SELECT 
  v.id as sapo_customer_id
FROM "__hss_sapo_spf_customers" v
WHERE right(v.hss_normalized_phone, 9) = right(@hss_normalized_phone, 9)
  OR right(v.hss_normalized_phone, 9) = right(@hss_normalized_default_address_phone, 9)
  OR v.hss_normalized_email = @hss_normalized_email

-- fixture postgresql-2298923f82965cab588e
select 
  t.shopify_location_id
from "__hss_sapo_inventories_messages_v2" s
left join "__hss__synchronization_locations" t on t.sapo_location_id = s.location_id
where t.__status = 0 and s.__id = @__id

-- fixture postgresql-2699aa6ff5fb5191e0a8
select 
  sv.*,
  ol.line_item_price,
  ol.line_item_quantity,
  ol.line_item_total_discount,
  vp.value                                               as initial_price
from "**FixtureVariable1**" so
join __hss_shopify_sales_order_lines ol on so.order_id = ol.order_id
left join __hss_sapoomni_variants sv on ol.line_item_sku = sv.sku 
join __hss_sapoomni_variant_prices vp on sv.variant_id = vp.variant_id and vp.price_list_id ='1'
where  so.__id = @__id

-- fixture postgresql-26ba70d089951acdc142
select  
  ca.__id as __from_id,
  c.__id as __id,
  c.__source_id as __source_id,
  c.__destination_id as __destination_id
from __hss_transform_shopify_customer_addresses ca
join __hss_transform_shopify_customers c on ca.customer_id = c.id
where ca.__id = @__id

-- fixture postgresql-2868bd5be399bedb8b8a
SELECT 
 case when o.customer_id is null then COALESCE((
      SELECT v.value
      FROM "**FixtureVariable1**" v
      WHERE v.key = 'fixture'
    ), '') else
  c.__destination_id end as shopify_customer_id
FROM "**FixtureVariable2**" o
LEFT JOIN "**FixtureVariable3**" c on o.customer_id = c.id
where o.__id = @__id

-- fixture postgresql-2b5fb0ae45491021c1b3
SELECT DISTINCT
  CASE WHEN c.inventory_item_id is not null then 'fixture' else 'fixture' END AS is_combo_inventory_id       
FROM "__hss__variant_combos" c
WHERE c.inventory_item_id = @inventory_item_id

-- fixture postgresql-2b93211ee8b540370162
select 
  s.shipment_delivery_service_provider_id as service_provider_id,
  s.shipment_service_name                 as service_name,
  s.shipment_tracking_code                as tracking_code,
  o.__destination_id                      as shopify_order_id,
  t.shopify_location_id
from __hss_sapoomni_order_shipments s
left join "**FixtureVariable1**" o on s.order_id = o.order_id
left join "**FixtureVariable2**" t on t.sapo_location_id = o.location_id
where s.__id = @__id

-- fixture postgresql-2bcd3ca2aa25920c2cf1
select 
  s.__id                as __from_id,
  t.__id,
  t.shopify_location_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on (t.sapo_location_id = s.location_id) and (t.__status & (2|4) = 0)

-- fixture postgresql-2bd6a760302af5ee9fe4
select 
  v.sku                            as default_variant_sku,
  v.price                          as default_variant_price,
  v.option1                        as default_variant_option1_value, 
  v.option2                        as default_variant_option2_value,
  v.option3                        as default_variant_option3_value 
from  "__hss_sapo_spf_products" p 
join "__hss_sapo_spf_product_variants" v on p.product_id = v.product_id 
where p.__id = @__id 
  and p.status = 'fixture'
  and v.sku not in (select sku from "__hss_sapo_spf_ignore_variants" where __status & (2|4) = 0)
order by v.created_on asc
limit 1

-- fixture postgresql-2d03f62fb3325a1e8cd4
SELECT 
  v.id as sapo_customer_id
FROM "**FixtureVariable1**" v
WHERE right(v.hss_normalized_phone, 9) = right(@hss_normalized_phone, 9)
  OR right(v.hss_normalized_phone, 9) = right(@hss_normalized_default_address_phone, 9)
  OR v.hss_normalized_email = @hss_normalized_email

-- fixture postgresql-2dc6d5ed8965eb403044
select  distinct 
  v.__id as __from_id, 
  v.__id as __source_id,
  vp.__id, 
  v.__destination_id,
  vp.value,
  vp.price_list_id
from __hss_transform_sapoomni_variants v
  join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id
where v.__id = any(@Ids) and vp.price_list_id ='1'

-- fixture postgresql-2f04dbd276617e4fd97e
select 
  v.sku,
  vp.value                      as price,
  v.opt1_name                   as option1_name,
  v.opt2_name                   as option2_name,
  v.opt3_name                   as option3_name,
  v.opt1                        as option1_value, 
  v.opt2                        as option2_value,
  v.opt3                        as option3_value 
from  __hss_sapoomni_products p 
join __hss_sapoomni_variants v on p.id = v.product_id 
join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id and vp.price_list_id ='1'
where p.__id = @__id and v.status = 'fixture' and v.sellable = 'fixture'

-- fixture postgresql-302171c000ad889b6d27
select o.modified_on as last_modified
from "**FixtureVariable1**" o
order by o.modified_on desc
limit 1;

-- fixture postgresql-3027b147dd015c792ae3
SELECT 
  spv.inventory_item_id         as shopify_inventory_item_id
FROM "__hss_sapo_spf_inventory_levels" i
LEFT JOIN "__hss_sapo_spf_product_variants" v on i.variant_id = v.id 
LEFT JOIN "__hss_sp_product_variants" spv on v.sku = spv.sku
LEFT JOIN "__hss_sp_products" sp on sp.id::text = spv.product_id::text
WHERE i.__id = @__id
-- fixture
-- fixture
ORDER BY
  CASE WHEN COALESCE(spv.__status, 0) & (2|4) = 0 THEN 0 ELSE 1 END,
  CASE lower(sp.status)
    WHEN 'fixture'   THEN 0
    WHEN 'fixture'    THEN 1
    WHEN 'fixture' THEN 2
    ELSE 3
  END,
  spv.updated_at DESC NULLS LAST
LIMIT 1

-- fixture postgresql-304419da3295e0d8db24
SELECT 
  v.shopify_customer_id           as default_shopify_customer_id
FROM "__hss_spf_default_customer_mappings" v
WHERE v.sapo_customer_id = @id and v.__status & (2|4) = 0

-- fixture postgresql-31aaff594ac6829a9aa2
select
  s.sku,
  s.variant_id   as sapo_variant_id,
  s.product_id   as sapo_product_id,
  s.name         as sapo_name,
  v.id           as shopify_product_id
from "__hss_sapoomni_variants" s
left join __hss_sapoomni_products t on t.id = s.product_id
left join "__hss_sp_products" v on t.__destination_id = v.id
left join "__hss_sp_product_variants" u on (s.sku = u.sku) and (v.id = u.product_id)
where v.status = 'fixture' 
  and u.sku is null
  and (v.__status & 2) = 0

-- fixture postgresql-32a100ce871489bb7e06
select distinct
    tv.title as sapo_name,
    tv.product_id  as sapo_product_id,
    tv.variant_id as sapo_variant_id,
    v.title as shopify_name,
    v.variant_product_id as shopify_product_id,
    v.variant_id as shopify_variant_id,
    v.variant_sku as sku,
    v.status,
-- fixture
    vs.variant_inventory_quantity as shopify_stock,
    vp.available as sapo_stock
from __hss_transform_sapoomni_variants tv
join __hss_sp_product_variants v on tv.__destination_id = v.variant_id
join __hss_sp_product_variants_stock vs on vs.variant_id = v.variant_id
join __hss_transform_sapoomni_variant_inventories vp on tv.product_id = vp.product_id and tv.variant_id = vp.variant_id
where  vp.__destination_id is not null
  and vp.available::numeric != vs.variant_inventory_quantity::numeric
  and tv.__destination_id is not null
  and v.status != 'fixture'
order by v.variant_sku

select distinct
    tv.product_id  as sapo_product_id,
    tv.product_name as sapo_product_name,
    tv.variant_id as sapo_variant_id,
    v.title as shopify_product_name,
    v.status,
    v.variant_product_id as shopify_product_id,
    v.variant_id as shopify_variant_id,
    v.variant_sku as sku,
    v.variant_price as shopify_price,
    vp.value as sapo_price
from __hss_transform_sapoomni_variants tv
join __hss_sp_product_variants v on tv.__destination_id = v.variant_id
join __hss_sapoomni_variant_prices vp on tv.product_id = vp.product_id and tv.variant_id = vp.variant_id
where  vp.price_list_id::numeric = 1000000
  and v.variant_price::numeric = vp.value::numeric
  and tv.__destination_id is not null
order by v.variant_sku


select
    p.title as sapo_product_name,
    p.id as sapo_product_id,
    v.title as sapo_variant_name,
    v.sku as sku,
    sv.variant_id as sapo_variant_id,
    sv.title as shopify_product_name,
    sv.status
from __hss_transform_sapoomni_variants v
join __hss_transform_sapoomni_products p  on v.product_id =  p.id
join __hss_sp_product_variants sv on  v.sku = sv.variant_sku
where v.__destination_id is not null and
      p.__destination_id is not null
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-32f09a675786fbb61516
select 
  i.__id                       as __from_id,
  v.__id,
  sv.inventory_item_id         as __destination_id
from __hss_sapoomni_variant_inventories i 
left join __hss_sapoomni_variants v on i.variant_id = v.variant_id 
left join  "__hss_sp_product_variants" sv on v.__destination_id = sv.variant_id

-- fixture postgresql-32feefb76146b9ccccc3
SELECT 
  v.shopify_location_id
FROM "**FixtureVariable1**" v
WHERE v.sapo_location_id = @location_id and v.__status & (2|4) = 0

-- fixture postgresql-331b9897847af3dda7b4
SELECT 
  s.name as            tf_source_name
FROM __hss_spo_sources s
WHERE s.id = @source_id

-- fixture postgresql-333ebb4371f47c8492dd
select 
  t.shopify_location_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sapo_location_id = s.location_id
where t.__status = 0 and s.__id = @__id

-- fixture postgresql-336fee2fcbec84ee0720
select 
  s.__id                     as __from_id,
  t.__id,
  t.sapo_location_id              as __destination_id
from "__hss_sapoomni_variant_inventories" s
left join "__hss__synchronization_locations" t on t.sapo_location_id = s.location_id
where t.__status = 0

-- fixture postgresql-3447a65078bf2e7ca860
select 
  s.__id AS __from_id,
  s.__id,
  case when s.customer_id is null then ( SELECT 
    v.value
  FROM "__hss_spf_profile_settings" v
  WHERE v.key = 'fixture') else
  t.__destination_id
  end as __destination_id
from "__hss_sapo_spf_sales_orders" s
left join "__hss_sapo_spf_customers" t on t.id = s.customer_id

-- fixture postgresql-35341ce1f632b8708350
select 
  o.__id as __from_id,
  i.__id, 
  v.__destination_id
from "__hss_sapoomni_sales_orders_2" o
left join __hss_sapoomni_line_items i on o.order_id = i.order_id
left join __hss_sapoomni_variants v on i.sku = v.sku 
  and v.__destination_id != '{}' 
  and v.__destination_id != '{}'
  and v.__destination_id != '{}'
  and v.__destination_id != '{}'
  and (v.__status & 2) = 0

-- fixture postgresql-389720424b91de1ed5f6
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on
from "__hss_spo_sources" _
where _.modified_on is not null and _.modified_on != ''
order by _.modified_on desc
limit 1;

-- fixture postgresql-3a38f1b5bc685e05c356
select c.modified_on as modified_date 
from __hss_sapoomni_customers c
where c.modified_on is not null
order by c.modified_on desc
limit 1;

-- fixture postgresql-3b5e64d2f8188bf1049f
SELECT 
  v.value                  as invalid_info_customer_id
FROM "__hss_spf_profile_settings" v
WHERE v.key = 'fixture'

-- fixture postgresql-3bbdae88dd65f743e68f
select 
  s.__id                          as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.customer_id

-- fixture postgresql-3c5ba2b44a2ce477f374
select 
  i.__id as id  
from  "__hss_spf_double_check_inventories" i
where i.location_id in (select sapo_location_id from "__hss_spf_warehouses_mappings")

-- fixture postgresql-3c84b309d81b6db13a78
select  distinct 
  p.__id as __from_id, 
  p.__id as __source_id,
  vp.__id, 
  p.__destination_id,
  vp.value,
  vp.price_list_id
from __hss_transform_sapoomni_products p
  join __hss_sapoomni_variant_prices vp on p.id = vp.product_id
where p.__id = any(@Ids) and vp.price_list_id ='1'

-- fixture postgresql-3e45c785a7ee7f8f996e
with sapo as (
select 
  hsv."__destination_id" as shopify_variant_id,
  hsvi.variant_id,
  hsvi.product_id,
  hsv.sku,
  sum(hsvi.available::numeric) as available
from "__hss_sapoomni_variants" hsv  
join __hss_sapoomni_variant_inventories hsvi on hsv.variant_id = hsvi.variant_id
where hsvi.location_id::numeric in (100000,100000,100000,100000,100000)
and hsv.sku not in (select sku from __hss_schema_sapoomni_ignored_variants)
and (hsv.__status & 2) = 0
group by hsv."__destination_id", hsvi.variant_id, hsvi.product_id, hsv.sku
),    
shopify as (
  select 
    v.inventory_quantity, 
    v.variant_id
  from __hss_sp_product_variants v
  where (v.__status & 2 ) = 0
)
select
  sapo.variant_id            as sapo_variant_id,
  sapo.product_id            as sapo_product_id,
  sapo.available::varchar             as sapo_available,
  sapo.sku                   as sku,
  sapo.shopify_variant_id    as shopify_variant_id,
  shopify.inventory_quantity::varchar as shopify_available 
from sapo 
join shopify on sapo.shopify_variant_id = shopify.variant_id
where shopify.inventory_quantity::numeric != sapo.available::numeric 
limit @__limit

-- fixture postgresql-3e478175f2ce4061f07b
select p.modified_on as last_modified
from __hss_sapoomni_products p
order by p.modified_on desc
limit 1;

-- fixture postgresql-3e8b6bc2c21fc52a7201
select 
  option_name,
  option_value
from "**FixtureVariable1**" 
where product_id = @product_id

-- fixture postgresql-3f7c0ddffd97a4c0a6fb
select id, code, phone_number, email from __hss_sapoomni_customers where regexp_replace(REPLACE(REPLACE(phone_number, '1', '1'), '1', '1'), '{}', '') = @customer_phone

-- fixture postgresql-407cb92b5676cf9ef622
select 
  s.__id as __from_id,
  t.__id,
  t.shopify_location_id     as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sapo_location_id = s.location_id

-- fixture postgresql-4197ad71f9950186825e
select 'fixture' as key, to_char(now(), 'fixture') as value

-- fixture postgresql-42103f69b7e55db13b80
SELECT 
  v.shopify_location_id
FROM "**FixtureVariable1**" v
WHERE v.sapo_location_id = @location_id

-- fixture postgresql-42c793d552fdd620fad8
SELECT 
  p.__destination_id                        AS shopify_product_id
FROM __hss_sapoomni_variant_inventories m
JOIN __hss_sapoomni_products p ON m.product_id = p.id
where m.__id = @__id

-- fixture postgresql-43214ebf18c0cf3a9a00
select 
  s.shipment_delivery_service_provider_id as service_provider_id,
  s.shipment_service_name                 as service_name,
  s.shipment_tracking_code                as tracking_code,
  o.__destination_id                      as shopify_order_id,
  t.shopify_location_id
from __hss_sapoomni_order_shipments s
left join "__hss_sapoomni_sales_orders_2" o on s.order_id = o.order_id
left join "__hss__synchronization_locations" t on t.sapo_location_id = o.location_id
where s.__id = @__id

-- fixture postgresql-43bd7fb93b98b976939f
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_order_completes" s
left join "__hss_spf_shipments" t on t.order_id = s.id

-- fixture postgresql-44e0834d492b4f675988
SELECT 
  spv.inventory_item_id         as shopify_inventory_item_id
FROM "**FixtureVariable1**" i
LEFT JOIN "**FixtureVariable2**" v on i.variant_id = v.id 
LEFT JOIN "**FixtureVariable3**" spv on v.sku = spv.sku
LEFT JOIN "**FixtureVariable4**" sp on sp.id::text = spv.product_id::text
WHERE i.__id = @__id
-- fixture
-- fixture
ORDER BY
  CASE WHEN COALESCE(spv.__status, 0) & (2|4) = 0 THEN 0 ELSE 1 END,
  CASE lower(sp.status)
    WHEN 'fixture'   THEN 0
    WHEN 'fixture'    THEN 1
    WHEN 'fixture' THEN 2
    ELSE 3
  END,
  spv.updated_at DESC NULLS LAST
LIMIT 1

-- fixture postgresql-4691fac0e21b7d2c3c0d
SELECT 
  order_id,
  total_price as amount,
  total_discounts,
  financial_status,
  payment_gateway_names
FROM __hss_shopify_sales_orders
WHERE order_id > '{{ fixture_value }}'
AND financial_status ='fixture'
ORDER BY order_id
LIMIT {{ fixture_value }}

-- fixture postgresql-482343b270aa98e88715
SELECT 
  spv.inventory_item_id         as shopify_inventory_item_id
FROM "__hss_spf_double_check_inventories" i
LEFT JOIN "__hss_sapo_spf_product_variants" v on i.variant_id = v.id 
LEFT JOIN "__hss_sp_product_variants" spv on v.sku = spv.sku
LEFT JOIN "__hss_sp_products" sp on sp.id::text = spv.product_id::text
WHERE i.__id = @__id
-- fixture
-- fixture
ORDER BY
  CASE WHEN COALESCE(spv.__status, 0) & (2|4) = 0 THEN 0 ELSE 1 END,
  CASE lower(sp.status)
    WHEN 'fixture'   THEN 0
    WHEN 'fixture'    THEN 1
    WHEN 'fixture' THEN 2
    ELSE 3
  END,
  spv.updated_at DESC NULLS LAST
LIMIT 1

-- fixture postgresql-48a3e0b4e42b8c993680
select  
  ca.__id as __from_id,
  c.__id as __id,
  c.__source_id as __source_id,
  c.__destination_id as __destination_id
from __hss_shopify_customer_addresses ca
join "__hss_shopify_customers" c on ca.customer_id = c.id
where ca.__id = any(@Ids) and c.__destination_id != 'fixture'

-- fixture postgresql-4957df860975ecb32823
SELECT 
  o.__id as __from_id,
  c.__source_id,
  c.__id,
  CASE WHEN c.phone is not null THEN c.phone ELSE '' end as phone,
  c.name,
  c.email, 
  CASE WHEN c.code ='fixture' THEN '1' ELSE 
    CASE WHEN c.phone is null THEN '1' ELSE c.__destination_id END END as __destination_id
   FROM __hss_transform_sapoomni_orders o
LEFT JOIN  "__hss_transform_sapoomni_customers" c
ON (o.customer_id = c.id) AND (
  c.__destination_id is null 
  OR (c.__destination_id != '{}' 
    AND c.__destination_id != 'fixture'))
WHERE o.__id =@__id

-- fixture postgresql-49c648f9e13a66e2f516
select 
  sv.inventory_item_id
from "**FixtureVariable1**" i 
left join __hss_sapoomni_variants v on i.variant_id = v.variant_id 
left join  "**FixtureVariable2**" sv on v.__destination_id = sv.variant_id
where i.__id = @__id

-- fixture postgresql-4bc0feab95e66f78baff
SELECT to_char(p.modified_on::timestamptz, 'fixture') AS modified_on
FROM **FixtureVariable1** p
WHERE p.modified_on IS NOT NULL
ORDER BY p.modified_on DESC
LIMIT 1;

-- fixture postgresql-4bd015d2d8f50beef034
select 
  i.location_id,
  i.variant_id,
  i.amount,
  i.product_id,
  m.onhand      as on_hand,
  m.available,
  m.committed,
  m.incomming   as incoming,
  i.onway,
  i.modified_on,
  i.sku
from  "__hss_sapo_inventories_messages_v2" m
join __hss_sapoomni_variant_inventories i on i.variant_id = m.variant_id and i.location_id = m.location_id
where m.variant_id = @variant_id and m.location_id = @location_id

-- fixture postgresql-4c00e777a26374367b7e
SELECT DISTINCT
  a.id              as id,
  a.customer_id,
  a.first_name,
  a.last_name,
  a.address1,
  a.address2,
  a.phone           as phone_number,
  a.customer_email  as email,
  a.city,
  a.country,
  a.province
FROM __hss_shopify_customer_addresses a
JOIN __hss_transform_shopify_customers c ON c.id = a.customer_id
WHERE a.id > '{{ fixture_value }}' and a.customer_id = '1'
ORDER BY a.id
LIMIT {{ fixture_value }}

-- fixture postgresql-4c36a9ca60e19af6f6d0
select 
  i.location_id,
  i.variant_id,
  i.amount,
  i.product_id,
  m.onhand      as on_hand,
  m.available,
  m.committed,
  m.incomming   as incoming,
  i.onway,
  i.modified_on,
  i.sku
from  "**FixtureVariable1**" m
join __hss_sapoomni_variant_inventories i on i.variant_id = m.variant_id and i.location_id = m.location_id
where m.variant_id = @variant_id and m.location_id = @location_id

-- fixture postgresql-4c48a5547256866586d4
select to_char(to_timestamp(p.updated_at,'fixture') at time zone 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-4e6e24dbdafa467051a1
select to_char(p.modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on
from __hss_spf_shipments p
order by p.modified_on desc
limit 1;

-- fixture postgresql-4ecd3520cf2567bc07ef
select 
  v.sku                            as default_variant_sku,
  v.price                          as default_variant_price,
  v.option1                        as default_variant_option1_value, 
  v.option2                        as default_variant_option2_value,
  v.option3                        as default_variant_option3_value 
from  "**FixtureVariable1**" p 
join "**FixtureVariable2**" v on p.product_id = v.product_id 
where p.__id = @__id 
  and p.status = 'fixture'
  and v.sku not in (select sku from "**FixtureVariable3**" where __status & (2|4) = 0)
order by v.created_on asc
limit 1

-- fixture postgresql-532b9e3276e1f04c5db7
SELECT 
  order_id,
  code,
  customer_id,
  billing_address_first_name,
  billing_address_last_name,
  billing_address_phone_number            as billing_address_phone,
  billing_address_city,
  billing_address_country,
  billing_address_province,
  billing_address_address1,
  billing_address_address2,
  shipping_address_first_name,
  shipping_address_last_name,
  shipping_address_phone_number           as shipping_address_phone,
  shipping_address_city,
  shipping_address_country,
  shipping_address_province,
  shipping_address_address1,
  shipping_address_address2,
  phone_number,
  total,
  total_discount,
  total_tax,
  note,
  tags,
  email,
  location_id,
  payment_status,
  fulfillment_status,
  return_status,
  status,
  delivery_cost_name                     as shipping_lines_title,
  delivery_fee                          as shipping_lines_price,
  order_discount_value,
  order_discount_amount,
  created_on,
  modified_on
FROM __hss_sapoomni_sales_orders
WHERE order_id > '{{ fixture_value }}'
ORDER BY order_id
LIMIT {{ fixture_value }}

-- fixture postgresql-534ac9196195c35b148c
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from __hss_transform_shopify_order_payments s
left join "__hss_shopify_sales_orders_2" t on t.order_id = s.order_id
where t.__destination_id != '{}'

-- fixture postgresql-55dbd4ff51b0f93048d6
select 
  s.__id as __from_id,
  t.__id,
  t.shopify_location_id     as __destination_id
from "__hss_spf_shipments" s
left join "__hss_spf_warehouses_mappings" t on t.sapo_location_id = s.location_id

-- fixture postgresql-572ca893b591d271d8f8
select  
  ca.__id as __from_id,
  c.__id as __id,
  c.__source_id as __source_id,
  c.__destination_id as __destination_id
from __hss_shopify_customer_addresses ca
join "**FixtureVariable1**" c on ca.customer_id = c.id
where ca.__id = @__id and c.__destination_id != 'fixture'

-- fixture postgresql-576bcbff761d07c30ad0
SELECT 
 case when o.customer_id is null then COALESCE((
      SELECT v.value
      FROM "__hss_spf_profile_settings" v
      WHERE v.key = 'fixture'
    ), '') else
  c.__destination_id end as shopify_customer_id
FROM "__hss_sapo_spf_sales_orders" o
LEFT JOIN "__hss_sapo_spf_customers" c on o.customer_id = c.id
where o.__id = @__id

-- fixture postgresql-579afad535b439e8fa88
select
  s.__id             as __from_id,
  s.__id,
  case when v.status = 'fixture' and u.sku is null then null else 
    s.product_id end  as __destination_id
from "__hss_sapoomni_variants" s
left join __hss_sapoomni_products t on t.id = s.product_id
left join "__hss_sp_products" v on t.__destination_id = v.id
left join "__hss_sp_product_variants" u on (s.sku = u.sku) and (v.id = u.product_id)
where (v.__status & 2) = 0
 and (s.__status & 2) = 0
 and t.__destination_id != '{}'

-- fixture postgresql-594057a540de159e5c4c
select 
  i.variant_name,
  i.quantity,
  i.discount_rate,
  i.tax_rate,
  i.tax_amount,
  i.note,
  i.order_modified_on,
  i.modified_on,
  i.sku,
  i.price,
  vp.value          		as initial_price,
  i.discount_amount,
  spv.price             as shopify_price,
  v.__destination_id    as shopify_variant_id
from "__hss_sapoomni_sales_orders_2" o
left join __hss_sapoomni_line_items i on o.order_id = i.order_id
left join __hss_sapoomni_variants v on i.sku = v.sku 
left join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id and vp.price_list_id ='1' 
left join __hss_sp_product_variants spv on spv.variant_id = v.__destination_id
where o.__id = @__id

-- fixture postgresql-5ac2a51d8727e2637752
select  
  ca.__id as __from_id,
  c.__id as __id,
  c.__source_id as __source_id,
  c.__destination_id as __destination_id
from __hss_shopify_customer_addresses ca
join "__hss_shopify_customers" c on ca.customer_id = c.id
where ca.__id = @__id and c.__destination_id != 'fixture'

-- fixture postgresql-5d22f36cdd4d57dd9e5a
SELECT 
  v.shopify_customer_id           as default_shopify_customer_id
FROM "**FixtureVariable1**" v
WHERE v.sapo_customer_id = @id and v.__status & (2|4) = 0

-- fixture postgresql-5dd4ab6b643b294c4170
SELECT 
  c.__destination_id  as sapo_customer_id
FROM "__hss_shopify_sales_orders_2" o
JOIN "__hss_shopify_customers" c on o.customer_id = c.id
where o.__id = @__id

-- fixture postgresql-5e89963460f395910d7f
select c.modified_on as modified_date 
from "__hss_sapoomni_customers_2" c
order by c.modified_on desc
limit 1;

-- fixture postgresql-600f9ca31eabe5f48cb2
select 
  sv.id,
  ol.line_item_price,
  ol.line_item_quantity,
  ol.line_item_total_discount,
  sv.variant_components_product_id,
  sv.variant_components_id,
  sv.variant_components_price,
  sv.variant_components_quantity
from "**FixtureVariable1**" so
join "**FixtureVariable2**" ol on so.order_id = ol.order_id
join "**FixtureVariable3**" sv on ol.line_item_sku = sv.sku and sv.__status & (2|4) = 0
where  so.__id = @__id

-- fixture postgresql-6385b9e76ce7b704a8de
select 
  i.__id as id  
from  "**FixtureVariable1**" i
where i.id = @id and i.location_id = @location_id

-- fixture postgresql-63861c37a953a6f27f44
SELECT 
  v.value                  as sapo_default_order_source
FROM "**FixtureVariable1**" v
WHERE v.key = 'fixture'

-- fixture postgresql-64e888713c3d3902465c
SELECT 
  a.id              as id,
  a.customer_id,
  a.first_name,
  a.last_name,
  a.address1,
  a.address2,
  a.phone           as phone_number,
  a.customer_email  as email,
  a.city,
  a.country,
  a.province
FROM __hss_shopify_customer_addresses a
WHERE a.__id = @__id

-- fixture postgresql-6510626881ec92528ffa
SELECT 
  v.__destination_id as tf_order_id
FROM "**FixtureVariable1**" v
where v.id = @id

-- fixture postgresql-65326425839cbffde9a3
select 
  v."__destination_id" as shopify_variant_id,
  p."__destination_id" as shopify_product_id
from "__hss_sapoomni_variant_prices" vp
left join "__hss_sapoomni_variants" v on vp.variant_id = v.variant_id 
left join "__hss_sapoomni_products" p on vp.product_id = p.id
where vp.__id = @__id

-- fixture postgresql-65bcd5869492ffa072e3
select 
  shopify_payment_method
from  __hss_schema_payment_method
where sapoomni_payment_method_id = @payment_method
limit 1;

-- fixture postgresql-66b51e28c7eea4732908
select c.modified_on as modified_date 
from "**FixtureVariable1**" c
order by c.modified_on desc
limit 1;

-- fixture postgresql-67cc5a8eab10526efb15
select 
  vp.value                      as price
from __hss_sapoomni_variants v 
join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id and vp.price_list_id ='1'
where v.__id = @__id

-- fixture postgresql-680cc10f1f2761970c83
SELECT 
  v.__destination_id as tf_order_id
FROM "__hss_sapo_spf_sales_orders" v
where v.id = @id

-- fixture postgresql-69c258de8202946f15f3
select 
  so.__id as __from_id,
  sv.*,
  ol.line_item_price,
  ol.line_item_quantity,
  ol.line_item_total_discount
from __hss_transform_shopify_orders so
join __hss_shopify_sales_order_lines ol on so.order_id = ol.order_id
join __hss_transform_sapoomni_variants sv on ol.line_item_sku = sv.sku
where so.__id = @__id and (sv.__status & 2) = 0

-- fixture postgresql-6a23209292e8c7db7483
select p.modified_on as last_modified
from __hss_sapoomni_product_combo p
order by p.modified_on desc
limit 1;

-- fixture postgresql-6b4b58dc0d9192228570
SELECT 
  v.value                  as product_sync_mode
FROM "__hss_spf_profile_settings" v
WHERE v.key = 'fixture'

-- fixture postgresql-6bf821d1506e43657e95
select 
  vp.__id 		as __from_id,
  p.__id,
  p.__destination_id     
from "__hss_sapoomni_variant_prices" vp
left join "__hss_sapoomni_products" p on vp.product_id = p.id

-- fixture postgresql-6e0cd1417d85b760d27c
select 
  s.__id                     as __from_id,
  t.__id,
  t.sapo_location_id              as __destination_id
from "__hss_sapoomni_variant_inventories" s
left join "**FixtureVariable1**" t on t.sapo_location_id = s.location_id
where t.__status = 0

-- fixture postgresql-706c8f1494fc825d37c2
SELECT 
  c.__destination_id  as shopify_customer_id,
  c.phone_number      as customer_phone,
  c.name              as customer_name,
  c.email             as customer_email
FROM "**FixtureVariable1**" o
JOIN "**FixtureVariable2**" c on o.customer_id = c.id
where o.__id = @__id

-- fixture postgresql-70941c7ff5911d29547b
select 
	o.order_id as shopify_order_id,
	o."name"   as shopify_order_code,
	o.order_id as sapo_order_id,
  TO_CHAR(o.updated_at :: DATE, 'fixture') as modified_date,
	o.name as sapo_order_code,
	c.id   as shopify_customer_id,
	c.phone_number as cutomer_phone,
	c.last_name as customer_name,
  l.line_item_sku as sku,
	case when v."__destination_id" is  null then 'fixture' || l.line_item_sku || 'fixture' else 
  	case when o."__destination_id" is  null and c."__destination_id" is null then 'fixture' else 
  	case when o."__destination_id" is  null and c."__destination_id" is not null and v."__destination_id" is not null then 'fixture' else ''
  end end end as error_message        
 	from __hss_transform_shopify_orders o
left join __hss_shopify_sales_order_lines l on o.order_id = l.order_id 
left join __hss_transform_shopify_customers c on c.id = o.customer_id 
left join __hss_transform_sapoomni_orders so on so.order_id = o."__destination_id" 
left join __hss_transform_sapoomni_variants v on v.sku = l.line_item_sku
where o."__destination_id" is null
order by o.order_id  desc 
LIMIT 1000

-- fixture postgresql-717507979ec60abb5310
select 
  s.__id          as       __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.order_id

-- fixture postgresql-71c8b6d290bac3b5db29
select 
  so.order_id  as sapo_order_id,
  so.code as sapo_order_code,
  TO_CHAR(so.modified_on :: DATE, 'fixture') as modified_date,
  c.name as customer_name,
  c.phone as cutomer_phone,
  v.sku,
  case when so."__destination_id" is not null then 'fixture' else 'fixture' end as status,
  case when v."__destination_id" is null or v."__destination_id" = '{}' then 'fixture' || v.sku || 'fixture' else 
  	case when so."__destination_id" is  null and c."__destination_id" is null then 'fixture' else 
  	case when so."shipping_address_city" is  null then 'fixture' else 
  	case when so."shipping_address_country" is  null then 'fixture' else 
  	case when so."__destination_id" is  null and c."__destination_id" is not null and v."__destination_id" is not null then 'fixture' else ''
  end end end end end as error_message        
from __hss_transform_sapoomni_orders so
left join __hss_sapoomni_line_items ol on so.order_id  = ol.order_id 
left join __hss_transform_sapoomni_customers c on c.id = so.customer_id 
left join "__hss_transform_shopify_orders" o on o.order_id = so."__destination_id" 
join __hss_transform_sapoomni_variants v on v.sku = ol.sku 
where so."__destination_id" is null
order by so.order_id  desc 
LIMIT 1000

-- fixture postgresql-72b969c731f0c71f7908
select to_char(to_timestamp(p.updated_at,'fixture') at time zone 'fixture', 'fixture') as updated_at
from "__hss_shopify_customers" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-740d59fbad647fe054b0
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from "__hss_shopify_sales_orders_2" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-75de8fa83c7a5f68bcb7
select 
  s.__id                          as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_sales_orders_2" s
left join "__hss_shopify_customers" t on t.id = s.customer_id

-- fixture postgresql-76b1c35a70564597c4d3
select il.__id as id
from "__hss_sapo_spf_product_variants" v
join "__hss_sapo_spf_inventory_levels" il
     on il.variant_id = v.id
where v.sku = @sku
  and v.__status  & (2|4) = 0
  and il.__status & (2|4) = 0;

select count(*) as missing
from "__hss_spf_warehouses_mappings" m
where m.__status & (2|4) = 0
  and not exists (
        select 1
        from "__hss_sapo_spf_product_variants" v
        join "__hss_sapo_spf_inventory_levels" il
             on il.variant_id = v.id
        where v.sku = @sku
          and il.location_id = m.sapo_location_id
          and v.__status  & (2|4) = 0
          and il.__status & (2|4) = 0
      )

-- fixture postgresql-76b9a07b7b38426abb33
SELECT 
  t.sapo_location_id
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" t on v.location_id = t.shopify_location_id
where v.__id = @__id

-- fixture postgresql-774e297842586414500f
select 
  s.__id as __from_id,
  t.__id,
  t.id   as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.sku
where t.__status &(2|4) = 0

-- fixture postgresql-79089cae719ec27f440e
select 
  ca.__id as __from_id,
  c.__id as __id,
  c.__source_id as __source_id,
  c.__destination_id as __destination_id
from __hss_transform_sapoomni_customer_addresses ca
join __hss_transform_sapoomni_customers c on ca.customer_id = c.id
where ca.__id = any(@Ids)

-- fixture postgresql-79676a169ce00422d55b
SELECT string_agg(id, ',') AS location_group
FROM (SELECT ceil((row_number() over ()) / 50.0) AS group_id, id FROM __hss_shopify_locations ORDER BY id) a
GROUP BY group_id

-- fixture postgresql-797aa2b4dead51e640f7
SELECT 
  o.__id as __from_id,
  c.__destination_id,
  c.__id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" c on o.customer_id = c.id

-- fixture postgresql-7bda9dbfb7d5a6a04e1a
select 
  sku
from  __hss_schema_sapoomni_ignored_variants
where sku = @sku
limit 1;

-- fixture postgresql-7c637744678047a8103a
select __id as id
from "__hss_sapo_product_option_values"
where product_id::text = @product_id
  and __status & 2 = 0

-- fixture postgresql-7d3307ac41f5eee3c0f1
SELECT 
  v.sapo_location_id
FROM "__hss_spf_warehouses_mappings" v
WHERE v.shopify_location_id = @location_id

-- fixture postgresql-80180594847f694a65f5
select 
  o.__id as __from_id,
  i.__id, 
  v.__destination_id
from "**FixtureVariable1**" o
left join __hss_sapoomni_line_items i on o.order_id = i.order_id
left join __hss_sapoomni_variants v on i.sku = v.sku 
  and v.__destination_id != '{}' 
  and v.__destination_id != '{}'
  and v.__destination_id != '{}'
  and v.__destination_id != '{}'
  and (v.__status & 2) = 0

-- fixture postgresql-80a0db0f2daac54c8a4f
select 
  s.__id           as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id

-- fixture postgresql-814ab5454033f6ee678f
select __id as id
from "**FixtureVariable1**"
where product_id::text = @product_id
  and __status & 2 = 0

-- fixture postgresql-819a4cbd3bc423b4f80b
select 
 s.__destination_id as sapo_sales_order_id
from "__hss_shopify_sales_orders_2" s
where s.order_id = @order_id

-- fixture postgresql-81b65421c1ed8504f5b0
SELECT 
  c.id                      as id,
  c.first_name,
  c.last_name,
  c.phone                   as phone_number,
  c.email
FROM "**FixtureVariable1**" c 
WHERE c.__id = @__id

-- fixture postgresql-829d5446c33069ab7385
SELECT 
  product_id,
  variant_id,
  opt1        as option1,
  opt2        as option2,
  opt3        as option3,
  name        as title,
  sku,
  product_name,
  modified_on
FROM __hss_sapoomni_variants
WHERE variant_id > '{{ fixture_value }}'
ORDER BY variant_id
LIMIT {{ fixture_value }}

-- fixture postgresql-82a59ebec7d87e86ead3
select 
  p.__id                        as __from_id, 
  p.id                          as __source_id,
  v.__id,
  v.__destination_id,
  v.sku,
  v.opt1,
  v.opt1_name,
  v.opt2,
  v.opt2_name,
  v.opt3,
  v.opt3_name,
  vp.value                      as price
from  __hss_sapoomni_products p 
join __hss_sapoomni_variants v on p.id = v.product_id 
join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id and vp.price_list_id ='1'
where p.__id = any(@Ids)

-- fixture postgresql-83d3be60b21037c40bdd
select 
  v.opt1_name                 as option1_name,
  v.opt2_name                 as option2_name,
  v.opt3_name                 as option3_name,
  case when v.opt1_name is not null then json_agg(DISTINCT jsonb_build_object('fixture',v.opt1)) else null end as option1_values, 
  case when v.opt2_name is not null then json_agg(DISTINCT jsonb_build_object('fixture',v.opt2)) else null end as option2_values,
  case when v.opt3_name is not null then json_agg(DISTINCT jsonb_build_object('fixture',v.opt3)) else null end as option3_values 
from  __hss_sapoomni_products p 
join __hss_sapoomni_variants v on p.id = v.product_id 
where p.__id = @__id
group by v.opt1_name, v.opt2_name,v.opt3_name

-- fixture postgresql-840e01525ba0be07786e
select 
  s.__id           as __from_id,
  t.__id,
  t.__destination_id
from __hss_sapoomni_order_shipments s
left join "__hss_sapoomni_sales_orders_2" t on t.order_id = s.order_id
where t.__destination_id != '{}' and t.__destination_id != '{}'

-- fixture postgresql-845e4898b9defe4268bc
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from __hss_transform_shopify_order_payments s
left join "**FixtureVariable1**" t on t.order_id = s.order_id
where t.__destination_id != '{}'

-- fixture postgresql-84b47ad38b7924976170
select 
  so.__id as __from_id,
  ol.__id,
  sv.__destination_id
from "**FixtureVariable1**" so
join __hss_shopify_sales_order_lines ol on so.order_id = ol.order_id
left join __hss_sapoomni_variants sv on ol.line_item_sku = sv.sku 
  and sv.__destination_id != '{}'
  and sv.__destination_id != '{}'
  and sv.__destination_id != '{}'
  and sv.__destination_id != '{}'
  and sv.__destination_id != '{}'
  and (sv.__status & 2) = 0

-- fixture postgresql-86f03b175738d653d26e
SELECT 
  c.id            as id, 
  c.code,
  c.email, 
  c.phone_number  as phone,
  c.name
FROM "__hss_sapoomni_customers_2" c
WHERE c.__id = @__id

-- fixture postgresql-875cb652eef9b2347880
SELECT 
id, 
name        as title, 
description as body_html, 
opt1        as option1_name, 
opt2        as option2_name, 
opt3        as option3_name,
status,
tags
FROM __hss_sapoomni_products
WHERE id > '{{ fixture_value }}'
ORDER BY id
LIMIT {{ fixture_value }}

-- fixture postgresql-8812871d5044d22c48ae
select 
  p.__id as __from_id,
  v.__id, 
  v.__destination_id
from __hss_sapo_inventories_messages p
left join __hss_transform_sapoomni_products v on p.product_id = v.id
where p.__id = any(@Ids)

-- fixture postgresql-88a3c89fd10d38f68a98
select
  pov.option_name,
  pov.option_value
from  "__hss_sapo_product_option_values" pov
where pov.product_id = @product_id

-- fixture postgresql-8b197f0f908d7696b632
SELECT 
  v.product_id                                                                   as sapo_product_id, 
  v.variant_id                                                                   as sapo_variant_id, 
  v.product_name                                                                 as sapo_product_name, 
  p.tags                                                                         as sapo_tags, 
  sv.variant_product_id                                                          as shopify_product_id, 
  sv.variant_id                                                                  as shopify_variant_id, 
  sv.variant_sku                                                                 as sku, 
  sv.title                                                                       as shopify_variant_name,
  vp.value::numeric                                                                      as sapo_price,
  sv.variant_price::numeric                                                               as shopify_price,
  case when v."__destination_id" is not null then 'fixture' else 'fixture' end as variant_synced,
  case when p."__destination_id" is not null then 'fixture' else 'fixture' end as product_synced
  from "__hss_transform_sapoomni_variants" v 
  join "__hss_transform_sapoomni_products" p on v.product_id  = p.id 
  join "__hss_sp_product_variants" sv on sv.variant_sku = v.sku 
  join "__hss_sapoomni_variant_prices" vp on vp.variant_id  = v.variant_id  
  left join "__hss_schema_sapoomni_ignored_variants" xv on xv.sku = v.sku 
  where vp.price_list_id = '1' and (v.variant_id > '{{ fixture_value }}') and xv.sku is null
  and vp.value::numeric != sv.variant_price::numeric and sv.status = 'fixture'
ORDER BY v.variant_id 
LIMIT {{ fixture_value }}

-- fixture postgresql-8ce9d312dfcf2e55b918
select 
  sv.inventory_item_id
from __hss_sapoomni_variant_inventories i 
left join __hss_sapoomni_variants v on i.variant_id = v.variant_id 
left join  "**FixtureVariable1**" sv on v.__destination_id = sv.variant_id
where i.__id = @__id

-- fixture postgresql-8d0392d99ae856837339
select 
  c.__id as __from_id,
  o.__id,
  o.customer_id as __destination_id
  from 
  "__hss_sapoomni_customers_2" c 
left join "__hss_sapoomni_sales_orders_2" o on c.id = o.customer_id

-- fixture postgresql-8d28d3abc912ab112f83
SELECT 
  o.__id as __from_id,
  c.__destination_id,
  c.__id
FROM "__hss_shopify_sales_orders_2" o
LEFT JOIN "__hss_shopify_customers" c on o.customer_id = c.id
WHERE c.__destination_id != '{}'

-- fixture postgresql-8d688db5da94aa688907
select 
  v.sku,
  v.price,
  v.option1                        as option1_value, 
  v.option2                        as option2_value,
  v.option3                        as option3_value 
from  "__hss_sapo_spf_products" p 
join "__hss_sapo_spf_product_variants" v on p.product_id = v.product_id 
where p.__id = @__id 
  and p.status = 'fixture'
  and v.sku not in (select sku from "__hss_sapo_spf_ignore_variants" where __status & (2|4) = 0)
order by v.created_on asc

-- fixture postgresql-8ede6f39082b5286b162
select __id       as id
from "**FixtureVariable1**"
where inventory_item_id = @id

-- fixture postgresql-8edf087816e07385dde8
select  
  ca.__id as __from_id,
  c.__id as __id,
  c.__source_id as __source_id,
  c.__destination_id as __destination_id
from __hss_shopify_customer_addresses ca
join "**FixtureVariable1**" c on ca.customer_id = c.id
where ca.__id = any(@Ids) and c.__destination_id != 'fixture'

-- fixture postgresql-8eeeb9bdb180c37cdf93
SELECT 
  order_id,
  id,
  amount,
  paid_on,
  payment_method_id
FROM __hss_sapoomni_order_payments
WHERE id > '{{ fixture_value }}'
AND  paid_on IS NOT NULL
ORDER BY id
LIMIT {{ fixture_value }}

-- fixture postgresql-9058202147839e7a2f27
SELECT 
  c.id            as id, 
  c.code,
  c.email, 
  c.phone_number  as phone,
  c.name
FROM "**FixtureVariable1**" c
WHERE c.__id = @__id

-- fixture postgresql-90e1dd1195179f4fca7b
SELECT 
  order_id,
  customer_id,
  billing_address_first_name,
  billing_address_last_name,
  billing_address_phone,
  billing_address_city,
  billing_address_country,
  billing_address_province,
  billing_address_address1,
  billing_address_address2,
  shipping_address_first_name,
  shipping_address_last_name,
  shipping_address_phone,
  shipping_address_city,
  shipping_address_country,
  shipping_address_province,
  shipping_address_address1,
  shipping_address_address2,
  customer_phone,
  total_price,
  total_discounts,
  total_tax,
  total_shipping,
  note,
  tags,
  payment_gateway_names,
  email,
  location_id,
  financial_status,
  name,
  cancelled_at,
  order_number,
  created_at,
  updated_at
FROM __hss_shopify_sales_orders
WHERE order_id > '{{ fixture_value }}'
ORDER BY order_id
LIMIT {{ fixture_value }}

-- fixture postgresql-911e201b3ff9c4a50ba2
SELECT 
  v.__destination_id as shopify_product_id
FROM **FixtureVariable1** v
WHERE v.product_id = @product_id

-- fixture postgresql-91edc387bcc4d0196ae2
select 
  s.__id            as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.id

-- fixture postgresql-93a6960dcbbd2949c6df
SELECT 
  SUM(line_item_total_discount::numeric) AS tf_total_line_item_discount
FROM "__hss_spf_line_items"
WHERE order_id = @order_id

-- fixture postgresql-94c4b974d272c93b9fd7
select 
  sv.inventory_item_id
from __hss_sapoomni_variant_inventories i 
left join __hss_sapoomni_variants v on i.variant_id = v.variant_id 
left join  "__hss_sp_product_variants" sv on v.__destination_id = sv.variant_id
where i.__id = @__id

-- fixture postgresql-9698746ff5df0f8f4cb0
SELECT cl.__id AS id
FROM "**FixtureVariable1**" v
JOIN "**FixtureVariable2**" cl
     ON  cl.inventory_item_id = v.inventory_item_id
     AND cl.location_id       = @location_id
     AND cl.__status & (2|4)  = 0
WHERE v.variant_components_inventory_item_id = @inventory_item_id
  AND v.__status & (2|4) = 0

-- fixture postgresql-97048edd9c358ca232b0
select 
  s.__id AS __from_id,
  s.__id,
  case when s.customer_id is null then ( SELECT 
    v.value
  FROM "**FixtureVariable1**" v
  WHERE v.key = 'fixture') else
  t.__destination_id
  end as __destination_id
from "**FixtureVariable2**" s
left join "**FixtureVariable3**" t on t.id = s.customer_id

-- fixture postgresql-97303047de28c1d773a9
SELECT 
  v.sapo_customer_id           as default_sapo_customer_id
FROM "__hss_spf_default_customer_mappings" v
WHERE v.shopify_customer_id = @id and v.__status & (2|4) = 0

-- fixture postgresql-98de44516e8ea73e4336
select 
  s.__id                     as __from_id,
  t.__id,
  t.sapo_location_id              as __destination_id
from "__hss_sapo_inventories_messages_v2" s
left join "__hss__synchronization_locations" t on t.sapo_location_id = s.location_id
where t.__status = 0

-- fixture postgresql-99b7e58a265a9d03f0ca
select 
  i.__id                       as __from_id,
  v.__id,
  sv.inventory_item_id         as __destination_id
from __hss_sapoomni_variant_inventories i 
left join __hss_sapoomni_variants v on i.variant_id = v.variant_id 
left join  "**FixtureVariable1**" sv on v.__destination_id = sv.variant_id

-- fixture postgresql-9a0efa969cc4c0a36df6
SELECT 
  v.shopify_location_id
FROM "__hss_spf_warehouses_mappings" v
WHERE v.sapo_location_id = @location_id

-- fixture postgresql-9a5840a4ab87f56cf882
select 
  s.__id as __from_id,
  t.__id,
  t.id   as __destination_id
from "__hss_sp_product_variants" s
left join "__hss_sapo_spf_product_variants" t on t.sku = s.sku
where t.__status &(2|4) = 0

-- fixture postgresql-9aa27ce54f79c6217742
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.id

-- fixture postgresql-9aacc1dcd5749a323f1a
select 
  __destination_id as shopify_product_id
from __hss_transform_sapoomni_products 
where id = @product_id
limit 1;

-- fixture postgresql-9b6ed404834ee1dce1e4
select 
  i.name,
  i.quantity,
  i.note,
  i.sku,
  i.price,
  i.discounted_total,
  i.discounted_unit_price,
  v.price             as shopify_price,
  v.variant_id    as shopify_variant_id
from "**FixtureVariable1**" o
left join "**FixtureVariable2**" i on o.id = i.order_id
left join lateral (
  select sv.price, sv.variant_id
  from "**FixtureVariable3**" sv
  where sv.sku = i.sku
  order by case sv.product_status
             when 'fixture' then 1
             when 'fixture' then 2
             when 'fixture' then 3
             else 4
           end,
           sv.variant_id
  limit 1
) v on true
where o.__id = @__id

-- fixture postgresql-9b96e831dc733256a5e3
SELECT 
  SUM(line_item_total_discount::numeric) AS tf_total_line_item_discount
FROM "**FixtureVariable1**"
WHERE order_id = @order_id

-- fixture postgresql-9d44a0b54c74138def14
SELECT 
  i.__id                        as __from_id,
  spv.__id,
  spv.inventory_item_id         as __destination_id
FROM "__hss_sapo_spf_inventory_levels" i
LEFT JOIN "__hss_sapo_spf_product_variants" v on i.variant_id = v.id
LEFT JOIN "__hss_sp_product_variants" spv on v.sku = spv.sku

-- fixture postgresql-9e1277d730ed92f27697
select o.modified_on as last_modified
from __hss_sapoomni_sales_orders o
order by o.modified_on desc
limit 1;

-- fixture postgresql-9e38ea1d221ceb1ab490
select
  s.sku,
  s.variant_id   as sapo_variant_id,
  s.product_id   as sapo_product_id,
  s.name         as sapo_name,
  v.id           as shopify_product_id
from "__hss_sapoomni_variants" s
left join __hss_sapoomni_products t on t.id = s.product_id
left join "**FixtureVariable1**" v on t.__destination_id = v.id
left join "**FixtureVariable2**" u on (s.sku = u.sku) and (v.id = u.product_id)
where v.status = 'fixture' 
  and u.sku is null
  and (v.__status & 2) = 0

-- fixture postgresql-9fa7cc66418672c7694c
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.id

-- fixture postgresql-9fb69d9994d7126da3d2
select  distinct 
  v.__id as __from_id, 
  v.__id as __source_id,
  vp.__id, 
  v.__destination_id,
  vp.value,
  vp.price_list_id
from __hss_sapoomni_variants v
  join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id
where v.__id = @__id and vp.price_list_id ='1'

-- fixture postgresql-9fcc172b9cbd512ff8ce
SELECT v.__id AS id
FROM  "__hss_sapoomni_variants" v
WHERE v.product_id = (
    SELECT product_id
    FROM  "__hss_sapoomni_variants"
    WHERE sku = @sku
      AND (__status & 2) = 0
    LIMIT 1
)

-- fixture postgresql-a25d2ce83f88dffdfa4e
SELECT 
  v.value                  as invalid_info_customer_id
FROM "**FixtureVariable1**" v
WHERE v.key = 'fixture'

-- fixture postgresql-a28f859a369f307df9b7
select 
  p.__id as id  
from  "**FixtureVariable1**" v
join "**FixtureVariable2**" p on p.id = v.product_id
where v.sku = @sku and v.__status & 2 = 0

-- fixture postgresql-a3a082611b576382b439
select to_char(p.modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on
from __hss__variant_combos p
order by p.modified_on desc
limit 1;

-- fixture postgresql-a442f7ca86eb928da250
select 
  sapoomni_payment_method_name
from  __hss_schema_payment_method
where shopify_payment_method = @payment_method
limit 1;

-- fixture postgresql-a605c7a0f03df7285a76
select 
  option_name,
  option_value
from "__hss_sapo_product_option_values" 
where product_id = @product_id

-- fixture postgresql-a887f91307c07ef8eae9
select 
  i.__id as id  
from  "__hss_sapo_spf_inventory_levels" i
where i.id = @id and i.location_id = @location_id

-- fixture postgresql-aae0caed727950928e65
SELECT 
  v.value                  as sapo_default_order_source
FROM "__hss_spf_profile_settings" v
WHERE v.key = 'fixture'

-- fixture postgresql-ad120e9791a7d8603de7
SELECT 
  i.__id                        as __from_id,
  spv.__id,
  spv.inventory_item_id         as __destination_id
FROM "**FixtureVariable1**" i
LEFT JOIN "**FixtureVariable2**" v on i.variant_id = v.id
LEFT JOIN "**FixtureVariable3**" spv on v.sku = spv.sku

-- fixture postgresql-ae7b0cf0ee2034c9854c
SELECT 
  v.shopify_location_id
FROM "__hss_spf_warehouses_mappings" v
WHERE v.sapo_location_id = @location_id and v.__status & (2|4) = 0

-- fixture postgresql-b18c8beaabe924315364
select __id as id
from "__hss_sapo_spf_products"
where product_id::text = @product_id
  and __status & 2 = 0

-- fixture postgresql-b6d78a03409d10b6e558
SELECT cl.__id AS id
FROM "__hss__variant_combos" v
JOIN "__hss_sapo_spf_inventory_levels" cl
     ON  cl.inventory_item_id = v.inventory_item_id
     AND cl.location_id       = @location_id
     AND cl.__status & (2|4)  = 0
WHERE v.variant_components_inventory_item_id = @inventory_item_id
  AND v.__status & (2|4) = 0

-- fixture postgresql-b74db8d2366b59bea752
SELECT 
  v.id as shopify_customer_id
FROM "__hss_shopify_customers" v
WHERE right(v.hss_normalized_phone, 9) = right(@hss_normalized_phone, 9)
  OR right(v.hss_normalized_default_address_phone, 9) = right(@hss_normalized_phone, 9)
  OR v.hss_normalized_email = @hss_normalized_email

-- fixture postgresql-b7a59c55d5e92038ad57
select il.id, il.variant_id, il.store_id, il.inventory_item_id, il.location_id,
       il.on_hand, il.available, il.committed, il.incoming, il.packed,
       il.created_at, il.updated_at
from "__hss_sapo_spf_product_variants" v
join "__hss_sapo_inventory_levels" il
     on il.variant_id = v.id
join "__hss_spf_warehouses_mappings" m
     on m.sapo_location_id = il.location_id
    and m.__status & (2|4) = 0
where v.sku = @sku
  and v.__status  & (2|4) = 0
  and il.__status & (2|4) = 0

-- fixture postgresql-b7d257e39a7236bd0741
select __id       as id
from "__hss_sapo_spf_product_variants"
where inventory_item_id = @id

-- fixture postgresql-b95e1fe344d39ff8a5fb
SELECT Distinct
  i.variant_id                as variant_id,
  i.product_id                as product_id,
  i.sku                       as sku,
  sum(i.on_hand::numeric )    as on_hand,
  sum(i.available::numeric )  as available
FROM __hss_sapoomni_variant_inventories i
JOIN  __hss_schema_sapoomni_location l on i.location_id = l.sapoomni_location_id
WHERE (i.variant_id > '{{ fixture_value }}')
GROUP BY i.variant_id, i.product_id, i.sku
ORDER BY i.variant_id
LIMIT {{ fixture_value }}

-- fixture postgresql-ba33e2351f7804415d74
select 
  i.__id                       as __from_id,
  v.__id,
  sv.inventory_item_id         as __destination_id
from "**FixtureVariable1**" i 
left join __hss_sapoomni_variants v on i.variant_id = v.variant_id 
left join  "**FixtureVariable2**" sv on v.__destination_id = sv.variant_id

-- fixture postgresql-ba6c5d0c46db4ee9099a
SELECT 
  product_id,
  variant_id,
  opt1        as option1,
  opt2        as option2,
  opt3        as option3,
  name        as title,
  sku,
  product_name,
  modified_on
FROM __hss_sapoomni_variants
WHERE __id = @__id

-- fixture postgresql-bc27d74b7f3b4cce84dc
select
  s.__id             as __from_id,
  s.__id,
  case when v.status = 'fixture' and u.sku is null then null else 
    s.product_id end  as __destination_id
from "__hss_sapoomni_variants" s
left join __hss_sapoomni_products t on t.id = s.product_id
left join "**FixtureVariable1**" v on t.__destination_id = v.id
left join "**FixtureVariable2**" u on (s.sku = u.sku) and (v.id = u.product_id)
where (v.__status & 2) = 0
 and (s.__status & 2) = 0
 and t.__destination_id != '{}'

-- fixture postgresql-bc5221f5d77c5060c23a
select 
  s.__id          as       __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_shipments" s
left join "__hss_sapo_spf_sales_orders" t on t.id = s.order_id

-- fixture postgresql-bc97d2df43df013fdb51
select  
  ca.__id as __from_id,
  c.__id as __id,
  c.__source_id as __source_id,
  c.__destination_id as __destination_id
from __hss_transform_shopify_customer_addresses ca
join __hss_transform_shopify_customers c on ca.customer_id = c.id
where ca.__id = any(@Ids)

-- fixture postgresql-bd5478d4b11da0d145ca
SELECT 
  v.sapo_location_id
FROM "**FixtureVariable1**" v
WHERE v.shopify_location_id = @location_id

-- fixture postgresql-be0d4babfb186eeb7f58
SELECT 
  s.name as            tf_source_name
FROM **FixtureVariable1** s
WHERE s.id = @source_id

-- fixture postgresql-be8962ccc1720ed7aac4
select 
  p.__id as id  
from  "__hss_sapoomni_variants" v
join "__hss_sapoomni_products" p on p.id = v.product_id
where v.sku = @sku and v.__status & 2 = 0

-- fixture postgresql-bee9c84ac250b2828c79
select 
  s.__id           as __from_id,
  t.__id,
  t.__destination_id
from __hss_sapoomni_order_shipments s
left join "**FixtureVariable1**" t on t.order_id = s.order_id
where t.__destination_id != '{}' and t.__destination_id != '{}'

-- fixture postgresql-bf27fa51671f3b5dbed3
SELECT 
  id, 
  name        as title, 
  description as body_html, 
  opt1        as option1_name, 
  opt2        as option2_name, 
  opt3        as option3_name,
  status,
  tags
  FROM __hss_sapoomni_products
where __id = @__id

-- fixture postgresql-c02764e691c5dd25579a
select distinct
  so.__id as __from_id,
  sv.__id as __id,
  sv.__source_id as __source__id,
  sv.__destination_id as __destination_id,
  ol.quantity,
  ol.discount_rate,
  ol.tax_rate,
  ol.tax_amount,
  ol.note,
  ol.order_modified_on,
  so.modified_on,
CASE WHEN i.shopify_variant_id is null THEN  sv.__destination_id ELSE i.shopify_variant_id END AS shopify_variant_id,
CASE WHEN i.sup_item_price is null THEN  ol.price ELSE i.sup_item_price END AS init_price,
CASE WHEN i.sup_item_price is null THEN ol.price::numeric  ElSE ((ol.price::numeric )/(i.count_item::numeric )) END AS price,
CASE WHEN i.sup_item_price is null THEN ol.discount_amount::numeric  ElSE ((ol.discount_amount::numeric )/(i.count_item::numeric )) END AS discount_amount,
CASE WHEN i.sku is not null THEN i.sku ElSE sv.sku END AS sku,
CASE WHEN i.product_id is not null THEN i.product_id ElSE sv.product_id END AS product_id,
CASE WHEN i.variant_id is not null THEN i.variant_id ElSE sv.variant_id END AS variant_id
from __hss_transform_sapoomni_orders so
left join __hss_sapoomni_line_items ol on so.order_id = ol.order_id
left join __hss_transform_sapoomni_variants sv on ol.sku = sv.sku
left join (select ci.*, vp.value as sup_item_price, sv.__destination_id as shopify_variant_id from __hss_sapoomni_combo_items ci
  left join __hss_transform_sapoomni_variants sv on sv.variant_id =ci.variant_id
  left join __hss_sapoomni_variant_prices vp on vp.variant_id = ci.variant_id where vp.price_list_id ='1') i
    on i.combo_variant_id = sv.variant_id
where so.__id = @__id and ol.order_modified_on = so.modified_on

-- fixture postgresql-c17e40aec8fb26a328b0
select 
  s.__id              as __from_id,
  p.__id,
  case when s.sku not in (select sku from "**FixtureVariable1**" where __status & (2|4) = 0)
  then p.__destination_id
  else null end         as __destination_id              
from "**FixtureVariable2**" s
left join "**FixtureVariable3**" p on p.product_id = s.product_id

-- fixture postgresql-c21a74e262ec8042fb44
select 
  sv.product_id                    as product_id,
  ol.line_item_price               as line_item_price,
  ol.line_item_quantity            as line_item_quantity,
  sv.id                            as variant_id,
  sv.price                         as initial_price,
  ol.line_item_total_discount      as line_item_total_discount
from "__hss_shopify_sales_orders_2" so
join "__hss_spf_line_items" ol on so.order_id = ol.order_id
left join "__hss_sapo_spf_product_variants" sv on ol.line_item_sku = sv.sku and sv.__status & (2|4) = 0
where  so.__id = @__id

-- fixture postgresql-c30b46281164e6693a42
select to_char(to_timestamp(p.updated_at,'fixture') at time zone 'fixture', 'fixture') as updated_at
from "__hss_spf_customers" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-c434cf2a18c91b02ede4
select 
  t.__destination_id            as shopify_sales_order_id
from "__hss_sapo_spf_sales_orders" t 
where t.id = @order_id

-- fixture postgresql-c564f523be72a3acde2f
select __id as id
from "__hss_sapo_spf_product_variants"
where product_id::text = @product_id
  and __status & 2 = 0

-- fixture postgresql-c8cf37abdcbe262e7262
select __id       as id
from "__hss_sapo_spf_product_variants"
where sku = @sku and __destination_id != @variant_id
and __status & (2|4) = 0

-- fixture postgresql-ca4077e0c2afdfefe7b0
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_order_cancels" s
left join "__hss_sapo_spf_sales_orders" t on t.id = s.id

-- fixture postgresql-cad8ad54a348f3b7af36
select 
  so.__id                     as __from_id,
  sv.__id,
  sv.sku                         as __destination_id
from "__hss_shopify_sales_orders_2" so
join "__hss_spf_line_items" ol on so.order_id = ol.order_id
left join "__hss_sapo_spf_product_variants" sv on ol.line_item_sku = sv.sku

-- fixture postgresql-cc1315b27828237af7ab
SELECT 
  c.__destination_id      as sapo_customer_id
FROM "**FixtureVariable1**" o
JOIN "**FixtureVariable2**" c on o.customer_id = c.id
where o.__id = @__id

-- fixture postgresql-ccb14f99b51bf4248e15
SELECT DISTINCT
  c.id            as id, 
  c.code,
  c.email, 
  c.phone_number  as phone,
  c.name
FROM __hss_sapoomni_customers c
JOIN __hss_sapoomni_sales_orders o ON c.id = o.customer_id OR c.code = 'fixture'
WHERE c.id > '{{ fixture_value }}'
ORDER BY c.id
LIMIT {{ fixture_value }}

-- fixture postgresql-cd0f58b57cd7f0e8a706
select 
  c.__id as __from_id,
  o.__id,
  o.customer_id as __destination_id
  from 
  "**FixtureVariable1**" c 
left join "**FixtureVariable2**" o on c.id = o.customer_id

-- fixture postgresql-cd3a6bcbb523256abee8
select 
  p.__id as __from_id, 
  v.__id, 
  v.__destination_id
from __hss_sapo_inventories_messages p
left join __hss_transform_sapoomni_products v on p.product_id = v.id
where p.__id = @__id

-- fixture postgresql-cfc00bf33075c29dfcff
select 
  i.__id                       as __from_id,
  v.__id,
  sv.inventory_item_id         as __destination_id
from "__hss_sapo_inventories_messages_v2" i 
left join __hss_sapoomni_variants v on i.variant_id = v.variant_id 
left join  "__hss_sp_product_variants" sv on v.__destination_id = sv.variant_id

-- fixture postgresql-d06d20756d1289f82044
SELECT 
  i.variant_id                  as sapo_variant_id,
  i.product_id                  as sapo_product_id,
  i.sku                         as sku,
  i.available                   as sapo_available,
  i.__destination_id            as shopify_product_id,
  s.variant_inventory_quantity  as shopify_available,
case when i.available::numeric = s.variant_inventory_quantity::numeric then 'fixture' else 'fixture' end as status
FROM __hss_transform_sapoomni_variant_inventories i
LEFT JOIN __hss_sp_product_variants_stock s ON s.variant_sku = i.sku
WHERE (i.variant_id > '{{ fixture_value }}')
AND i.__destination_id IS NOT NULL
ORDER BY i.variant_id

-- fixture postgresql-d217aabbaf97012d8d0f
select 
  t.__destination_id            as shopify_sales_order_id
from "**FixtureVariable1**" t 
where t.id = @order_id

-- fixture postgresql-d2640eec5619b700a794
SELECT 
  c.__destination_id      as sapo_customer_id
FROM "__hss_shopify_sales_orders_2" o
JOIN "__hss_shopify_customers" c on o.customer_id = c.id
where o.__id = @__id

-- fixture postgresql-d3104d92a997f0c61b80
select il.__id as id
from "**FixtureVariable1**" v
join "**FixtureVariable2**" il
     on il.variant_id = v.id
where v.sku = @sku
  and v.__status  & (2|4) = 0
  and il.__status & (2|4) = 0;

select count(*) as missing
from "**FixtureVariable3**" m
where m.__status & (2|4) = 0
  and not exists (
        select 1
        from "**FixtureVariable1**" v
        join "**FixtureVariable2**" il
             on il.variant_id = v.id
        where v.sku = @sku
          and il.location_id = m.sapo_location_id
          and v.__status  & (2|4) = 0
          and il.__status & (2|4) = 0
      )

-- fixture postgresql-d3ce6290b63237e01b61
SELECT 
  t.sapo_location_id
FROM "__hss_shopify_sales_orders_2" v
LEFT JOIN "__hss__synchronization_locations" t on v.location_id = t.shopify_location_id
where v.__id = @__id

-- fixture postgresql-d47f15e42f609071b5ba
SELECT DISTINCT
  CASE WHEN c.inventory_item_id is not null then 'fixture' else 'fixture' END AS is_combo_inventory_id       
FROM "**FixtureVariable1**" c
WHERE c.inventory_item_id = @inventory_item_id

-- fixture postgresql-d4875f604b9a66138911
select 
  s.__id              as __from_id,
  p.__id,
  case when s.sku not in (select sku from "__hss_sapo_spf_ignore_variants" where __status & (2|4) = 0)
  then p.__destination_id
  else null end         as __destination_id              
from "__hss_sapo_spf_product_variants" s
left join "__hss_sapo_spf_products" p on p.product_id = s.product_id

-- fixture postgresql-d5e941f5e44618f42276
select 
  __destination_id as shopify_variant_id
from __hss_transform_sapoomni_variants 
where variant_id = @variant_id
limit 1;

-- fixture postgresql-d882d86650354fe4c2a3
SELECT 
  o.__id as __from_id,
  c.__source_id,
  c.__id,
  CASE WHEN c.phone is not null THEN c.phone ELSE '' end as phone,
  c.name,
  c.email, 
  CASE WHEN c.code ='fixture' THEN '1' ELSE 
    CASE WHEN c.phone is null THEN '1' ELSE c.__destination_id END END as __destination_id
   FROM __hss_transform_sapoomni_orders o
LEFT JOIN  "__hss_transform_sapoomni_customers" c
ON (o.customer_id = c.id) AND (
  c.__destination_id is null 
  OR (c.__destination_id != '{}' 
    AND c.__destination_id != 'fixture'))
WHERE o.__id = any(@Ids)

-- fixture postgresql-d88fdd0602b3ee02b16b
select 
  sku
from  __hss_schema_sapoomni_ignored_variants
where replace(sku, ' ', '') like @sku
and __is_enabled = true    -- fixture
limit 1;

-- fixture postgresql-d99ff0d0b1248351f45f
SELECT 
  o.__id as __from_id,
  c.__destination_id,
  c.__id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" c on o.customer_id = c.id
WHERE c.__destination_id != '{}'

-- fixture postgresql-db08b55986e3b521f6c9
select distinct
  so.__id as __from_id,
  sv.__id as __id,
  sv.__source_id as __source__id,
  sv.__destination_id as __destination_id,
  ol.quantity,
  ol.discount_rate,
  ol.tax_rate,
  ol.tax_amount,
  ol.note,
  ol.order_modified_on,
  so.modified_on,
CASE WHEN i.shopify_variant_id is null THEN  sv.__destination_id ELSE i.shopify_variant_id END AS shopify_variant_id,
CASE WHEN i.sup_item_price is null THEN  ol.price ELSE i.sup_item_price END AS init_price,
CASE WHEN i.sup_item_price is null THEN ol.price::numeric  ElSE ((ol.price::numeric )/(i.count_item::numeric )) END AS price,
CASE WHEN i.sup_item_price is null THEN ol.discount_amount::numeric  ElSE ((ol.discount_amount::numeric )/(i.count_item::numeric )) END AS discount_amount,
CASE WHEN i.sku is not null THEN i.sku ElSE sv.sku END AS sku,
CASE WHEN i.product_id is not null THEN i.product_id ElSE sv.product_id END AS product_id,
CASE WHEN i.variant_id is not null THEN i.variant_id ElSE sv.variant_id END AS variant_id
from __hss_transform_sapoomni_orders so
left join __hss_sapoomni_line_items ol on so.order_id = ol.order_id
left join __hss_transform_sapoomni_variants sv on ol.sku = sv.sku
left join (select ci.*, vp.value as sup_item_price, sv.__destination_id as shopify_variant_id from __hss_sapoomni_combo_items ci
  left join __hss_transform_sapoomni_variants sv on sv.variant_id =ci.variant_id
  left join __hss_sapoomni_variant_prices vp on vp.variant_id = ci.variant_id where vp.price_list_id ='1') i
    on i.combo_variant_id = sv.variant_id
where so.__id = any(@Ids) and ol.order_modified_on = so.modified_on

-- fixture postgresql-db6828802bedeec5fe25
SELECT 
  v.sapoomni_payment_method    
FROM "__hss__payment_method_mappings" v
WHERE v.shopify_payment_method = @payment_gateway_names

-- fixture postgresql-db6f51541aed56717ef7
select 
  sv.*,
  ol.line_item_price,
  ol.line_item_quantity,
  ol.line_item_total_discount,
  vp.value                                               as initial_price
from "__hss_shopify_sales_orders_2" so
join __hss_shopify_sales_order_lines ol on so.order_id = ol.order_id
left join __hss_sapoomni_variants sv on ol.line_item_sku = sv.sku 
join __hss_sapoomni_variant_prices vp on sv.variant_id = vp.variant_id and vp.price_list_id ='1'
where  so.__id = @__id

-- fixture postgresql-dbc5b08a90bd8f5a5cd6
select 
  so.__id as __from_id,
  sv.*,
  ol.line_item_price,
  ol.line_item_quantity,
  ol.line_item_total_discount
from __hss_transform_shopify_orders so
join __hss_shopify_sales_order_lines ol on so.order_id = ol.order_id
join __hss_transform_sapoomni_variants sv on ol.line_item_sku = sv.sku
where so.__id = any(@Ids) and (sv.__status & 2) = 0

-- fixture postgresql-dc70b2e199dbbe2f0dba
SELECT 
  v.sapo_customer_id           as default_sapo_customer_id
FROM "**FixtureVariable1**" v
WHERE v.shopify_customer_id = @id and v.__status & (2|4) = 0

-- fixture postgresql-e0834cb6d5c601e5f9b6
select 
  t.shopify_location_id
from "__hss_sapoomni_variant_inventories" s
left join "**FixtureVariable1**" t on t.sapo_location_id = s.location_id
where t.__status = 0 and s.__id = @__id

-- fixture postgresql-e1eb8b45ea1f66b0a62d
SELECT 
  v.sapoomni_payment_method    
FROM "**FixtureVariable1**" v
WHERE v.shopify_payment_method = @payment_gateway_names

-- fixture postgresql-e2ee51ebd2a73ead0445
select il.id, il.variant_id, il.store_id, il.inventory_item_id, il.location_id,
       il.on_hand, il.available, il.committed, il.incoming, il.packed,
       il.created_at, il.updated_at
from "**FixtureVariable1**" v
join "**FixtureVariable2**" il
     on il.variant_id = v.id
join "**FixtureVariable3**" m
     on m.sapo_location_id = il.location_id
    and m.__status & (2|4) = 0
where v.sku = @sku
  and v.__status  & (2|4) = 0
  and il.__status & (2|4) = 0

-- fixture postgresql-e5419cfd3fc2c9e2c193
select 
  so.__id as __from_id,
  ol.__id,
  sv.__destination_id
from "__hss_shopify_sales_orders_2" so
join __hss_shopify_sales_order_lines ol on so.order_id = ol.order_id
left join __hss_sapoomni_variants sv on ol.line_item_sku = sv.sku 
  and sv.__destination_id != '{}'
  and sv.__destination_id != '{}'
  and sv.__destination_id != '{}'
  and sv.__destination_id != '{}'
  and sv.__destination_id != '{}'
  and (sv.__status & 2) = 0

-- fixture postgresql-e5b4376517a9d3523e90
select 
  s.__id           as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_sales_order_payments" s
left join "__hss_shopify_sales_orders_2" t on t.order_id = s.order_id

-- fixture postgresql-e8578bc5122acce459cc
SELECT 
  v.value                  as product_sync_mode
FROM "**FixtureVariable1**" v
WHERE v.key = 'fixture'

-- fixture postgresql-e87232c2f9829c475b90
SELECT COALESCE(MIN(
         FLOOR( GREATEST(COALESCE(NULLIF(l.available, '')::numeric, 0), 0)
                / GREATEST(COALESCE(NULLIF(v.variant_components_quantity, '')::numeric, 1), 1) )
       ), 0) AS combo_available
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" l
       ON  l.inventory_item_id = v.variant_components_inventory_item_id
       AND l.location_id       = @location_id
       AND l.__status & (2|4)  = 0
WHERE v.inventory_item_id = @combo_inventory_item_id
  AND v.__status & (2|4)  = 0

-- fixture postgresql-e8f1a648b73544931b2b
select 
  sv.id,
  ol.line_item_price,
  ol.line_item_quantity,
  ol.line_item_total_discount,
  sv.variant_components_product_id,
  sv.variant_components_id,
  sv.variant_components_price,
  sv.variant_components_quantity
from "__hss_shopify_sales_orders_2" so
join "__hss_spf_line_items" ol on so.order_id = ol.order_id
join "__hss__variant_combos" sv on ol.line_item_sku = sv.sku and sv.__status & (2|4) = 0
where  so.__id = @__id

-- fixture postgresql-e9f34c42bf120a978073
SELECT COALESCE(MIN(
         FLOOR( GREATEST(COALESCE(NULLIF(l.available, '')::numeric, 0), 0)
                / GREATEST(COALESCE(NULLIF(v.variant_components_quantity, '')::numeric, 1), 1) )
       ), 0) AS combo_available
FROM "__hss__variant_combos" v
LEFT JOIN "__hss_sapo_spf_inventory_levels" l
       ON  l.inventory_item_id = v.variant_components_inventory_item_id
       AND l.location_id       = @location_id
       AND l.__status & (2|4)  = 0
WHERE v.inventory_item_id = @combo_inventory_item_id
  AND v.__status & (2|4)  = 0

-- fixture postgresql-eae730d555df430f5041
select  distinct 
  v.__id as __from_id, 
  v.__id as __source_id,
  vp.__id, 
  v.__destination_id,
  vp.value,
  vp.price_list_id
from __hss_sapoomni_variants v
  join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id
where v.__id = any(@Ids) and vp.price_list_id ='1'

-- fixture postgresql-ed1aab54f6b7b62724ce
select o.modified_on as last_modified
from "__hss_sapoomni_sales_orders_2" o
order by o.modified_on desc
limit 1;

-- fixture postgresql-ee2bf72f51561efb1c51
SELECT 
  c.__destination_id  as sapo_customer_id
FROM "**FixtureVariable1**" o
JOIN "**FixtureVariable2**" c on o.customer_id = c.id
where o.__id = @__id

-- fixture postgresql-eedbb9fdf91bf80405a4
select  distinct 
  v.__id as __from_id, 
  v.__id as __source_id,
  vp.__id, 
  v.__destination_id,
  vp.value,
  vp.price_list_id
from __hss_transform_sapoomni_variants v
  join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id
where v.__id = @__id and vp.price_list_id ='1'

-- fixture postgresql-eef547faa9f272f29430
select to_char(to_timestamp(p.updated_at,'fixture') at time zone 'fixture', 'fixture') as updated_at
from __hss_shopify_customers p
order by p.updated_at desc
limit 1;

-- fixture postgresql-efbac4da2dd8c87fefc6
SELECT DISTINCT
  a.id           as id,
  a.customer_id,
  a.country,
  a.city,
  a.province,
  a.address1,
  a.address2,
  a.first_name,
  a.last_name,
  a.phone_number as phone,
  a.lable
FROM __hss_sapoomni_customer_address a
JOIN __hss_transform_sapoomni_customers c
ON c.id = a.customer_id
WHERE a.id > '{{ fixture_value }}'
ORDER BY a.id
LIMIT {{ fixture_value }}

-- fixture postgresql-f071ed39e9fcd3dca070
select  distinct 
  p.__id as __from_id, 
  p.__id as __source_id,
  vp.__id, 
  p.__destination_id,
  vp.value,
  vp.price_list_id
from __hss_transform_sapoomni_products p
  join __hss_sapoomni_variant_prices vp on p.id = vp.product_id
where p.__id =@__id and vp.price_list_id ='1'

-- fixture postgresql-f0a2ca8ea46b5c875788
select 
  t.shopify_location_id
from "__hss_sapoomni_variant_inventories" s
left join "__hss__synchronization_locations" t on t.sapo_location_id = s.location_id
where t.__status = 0 and s.__id = @__id

-- fixture postgresql-f20caf30942e8f32842d
select 
  i.name,
  i.quantity,
  i.note,
  i.sku,
  i.price,
  i.discounted_total,
  i.discounted_unit_price,
  v.price             as shopify_price,
  v.variant_id    as shopify_variant_id
from "__hss_sapo_spf_sales_orders" o
left join "__hss_sapo_sales_order_items" i on o.id = i.order_id
left join lateral (
  select sv.price, sv.variant_id
  from "__hss_sp_product_variants" sv
  where sv.sku = i.sku
  order by case sv.product_status
             when 'fixture' then 1
             when 'fixture' then 2
             when 'fixture' then 3
             else 4
           end,
           sv.variant_id
  limit 1
) v on true
where o.__id = @__id

-- fixture postgresql-f37c1d4312988fdcdd5c
select  distinct 
  p.__id as __from_id, 
  p.__id as __source_id,
  vp.__id, 
  p.__destination_id,
  vp.value,
  vp.price_list_id
from __hss_sapoomni_products p
  join __hss_sapoomni_variant_prices vp on p.id = vp.product_id
where p.__id = any(@Ids) and vp.price_list_id ='1'

-- fixture postgresql-f4864b2770fe0b239c50
select 
  i.__id as id  
from  "**FixtureVariable1**" i
where i.location_id in (select sapo_location_id from "**FixtureVariable2**")

-- fixture postgresql-f4e8de5c0ef1bc8dfbfe
select 
  s.__id                as __from_id,
  t.__id,
  t.shopify_location_id as __destination_id
from "__hss_sapo_spf_inventory_levels" s
left join "__hss_spf_warehouses_mappings" t on (t.sapo_location_id = s.location_id) and (t.__status & (2|4) = 0)

-- fixture postgresql-f625f6045deb564a6e35
select 
  s.__id            as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_double_check_inventories" s
left join "__hss_sapo_spf_inventory_levels" t on t.id = s.id

-- fixture postgresql-f944712cf2467ecc8121
SELECT 
  v.id as shopify_customer_id
FROM "**FixtureVariable1**" v
WHERE right(v.hss_normalized_phone, 9) = right(@hss_normalized_phone, 9)
  OR right(v.hss_normalized_default_address_phone, 9) = right(@hss_normalized_phone, 9)
  OR v.hss_normalized_email = @hss_normalized_email

-- fixture postgresql-f955ae6cc5bdc66164f3
SELECT DISTINCT
  a.id              as id,
  a.customer_id,
  a.first_name,
  a.last_name,
  a.address1,
  a.address2,
  a.phone           as phone_number,
  a.customer_email  as email,
  a.city,
  a.country,
  a.province
FROM __hss_shopify_customer_addresses a
JOIN __hss_transform_shopify_customers c ON c.id = a.customer_id
WHERE a.id > '{{ fixture_value }}'
ORDER BY a.id
LIMIT {{ fixture_value }}

-- fixture postgresql-fc947f74844631d4d94d
select 
  c.__id as __from_id,
  o.__id,
  o.customer_id as __destination_id
  from 
  "__hss_shopify_customers" c 
left join "__hss_shopify_sales_orders_2" o on c.id = o.customer_id

-- fixture postgresql-fd2d2baee94d02c57c88
select p.updated_at
from __hss_shopify_inventory_levels p
order by p.updated_at desc
limit 1;

-- fixture postgresql-fd67b327275576f8b9c7
select 
  p.__id                        as __from_id, 
  p.id                          as __source_id,
  v.__id,
  v.__destination_id,
  v.sku,
  v.opt1,
  v.opt1_name,
  v.opt2,
  v.opt2_name,
  v.opt3,
  v.opt3_name,
  vp.value                      as price
from  __hss_sapoomni_products p 
join __hss_sapoomni_variants v on p.id = v.product_id 
join __hss_sapoomni_variant_prices vp on v.variant_id = vp.variant_id and vp.price_list_id ='1'
where p.__id = @__id

-- fixture postgresql-fdaa83fbf40439185b4d
select p.modified_on  as modified_on
from "__hss_spo_spf_order_cancelleds" p
order by p.modified_on desc
limit 1;

-- fixture postgresql-feb340df757580241cb2
select 
  s.__id      as __from_id,
  t.__id,
  t.id        as __destination_id
from "__hss_sp_product_variants" s
left join "__hss_sp_products" t on t.id = s.product_id 
where t.status = 'fixture' and t.__status &(2|4) = 0

-- fixture postgresql-fedd4f1888176df37498
SELECT DISTINCT
  c.id                      as id,
  c.first_name,
  c.last_name,
  c.phone                   as phone_number,
  c.email,
  o.shipping_address_phone  as shipping_phone_number,
  o.billing_address_phone   as billing_phone_number
FROM __hss_shopify_customers c 
JOIN __hss_shopify_sales_orders o 
ON c.id = o.customer_id
WHERE c.id > '{{ fixture_value }}'
ORDER BY c.id
LIMIT {{ fixture_value }}

-- fixture postgresql-ff097bf3ed856f6af2e6
select 
  sapoomni_payment_method_id
from  __hss_schema_payment_method
where shopify_payment_method = @payment_method
limit 1;

-- fixture postgresql-ffa20a778192905f68fa
SELECT 
  v.__destination_id as shopify_product_id
FROM __hss_sapo_spf_products v
WHERE v.product_id = @product_id

