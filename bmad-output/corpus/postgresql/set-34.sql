-- fixture postgresql-053fcdad93d0e6393d72
select 
  s.__id                      as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.yvs_household_id = s.household_id
where t.__destination_id != '{}' and t.__destination_id != '{}'

-- fixture postgresql-054a991f0baaaa1868c0
SELECT 
  t.__destination_id                  as magento_customer_id,
  l.magento_website_id          as  magento_website_id
FROM "__hss_msdynamicsfo_customerhouseholdaddress" v
JOIN "__hss_msdynamicsfo_customer_v3" t on (v.customer_account = t.customer_account) and (v.customer_role_view = t.customer_role_view)
JOIN "customer_role_view_schema" l on v.customer_role_view = l.customer_role_view 
where v.__id = @__id

-- fixture postgresql-11abadb222c84ace43e6
select 
  s.__id     as __from_id,
  t.__id,
  t.__destination_id
from "__hss_magento_createcallcenterpayment" s
left join "__hss_magento_sales_order_items" t on t.increment_id = s.order_increment_id

-- fixture postgresql-13079a55967ca195f733
select 
  s.__id    as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_image" s
left join "__hss_msdynamicsfo_products" t on t.item_number = s.item_number

-- fixture postgresql-1538efcedd3f365f1a3c
select 
  s.__id                as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_productcategoryassignments" s
left join "__hss_msdynamicsfo_products" t on t.product_number = s.product_number

-- fixture postgresql-17c465a55c9685fe79a0
-- fixture
-- fixture
SELECT
  s.__id       AS __from_id,
  s.__id       AS __id,
  s.__id::text AS __destination_id
FROM "__hss_msdynamicsfo_sales_price_agreement" s
WHERE
  s.price_applicable_from_date IS NULL
  OR s.price_applicable_from_date <= TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture')

-- fixture postgresql-1866d04431389306506d
SELECT 
  customer.customer_account,
  customer.person_first_name,
  customer.person_last_name,
  customer.person_middle_name,
  customer.organization_name,
  customer.primary_contact_email,
  customer.primary_contact_phone,
  customer.address_street,
  customer.address_state,
  customer.address_city,
  customer.address_country_region_id,
  customer.address_country_region_iso_code,
  customer.sale_current_code,
  customer.customer_group_id,
  customer.full_primary_address,
  customer.yvs_user_name,
  customer.cred_man_customer_since,
  customer.yvs_household_id,
  customer.parent_1,
  customer.parent_2,
  mapping.customer_role_view as customer_role_view
FROM "__hss_msdynamicsfo_customerheader"  customer
JOIN "customer_role_view_schema" mapping
ON customer.customer_group_id = mapping.dynamic_fno_customer_group_id
WHERE customer_account = @customer_account

-- fixture postgresql-1a946bb861a96de7dbb3
select 
  t.__id
from "__hss_magento_sales_orders" s
left join "__hss_magento_sales_order_items" t on t.increment_id = s.increment_id
where s.__id = @__id

-- fixture postgresql-1c73c2d1a4565079ccf6
select 
  s.__id                     as __from_id,
  t.__id,
  t.__destination_id  
from "__hss_magento_sales_orders" s
left join "__hss_msdynamicsfo_customer_v3" t on t.__destination_id = s.customer_id

-- fixture postgresql-1d74e85ea0e0925ed6da
SELECT 
  m.dynamic_fno_payment_method                 as dynamic_fno_payment_method
FROM **FixtureVariable1** v
JOIN "**FixtureVariable2**" m on v.payment_method = m.magento_payment_method
where v.__id = @__id and m.__is_enabled = true

-- fixture postgresql-21424c28c391299544e6
select 
  child.__id                                          as __from_id,
  child.__id,
  case when (child.level::numeric = 1) 
    and (child.parent_category::numeric = 0) 
    and (child.eco_res_category1_name in (select dynamic_fno_root_category_id from "root_category_allow_sync_schema" where allow_sync::numeric = 1)) 
  then child.ac_rec_id 
  else parent.__destination_id 
  end                                                 as __destination_id
from "__hss_msdynamicsfo_category" child
left join "__hss_msdynamicsfo_category" parent on (parent.ac_rec_id = child.parent_category) and (child.code = parent.eco_res_category1_name)

-- fixture postgresql-21f0ffaefe8a9857d78c
SELECT 
  t.__destination_id   as dynamic_jounal_id
FROM **FixtureVariable1** v
left join "**FixtureVariable2**" t on t.increment_id = v.increment_id
where v.__id = @__id

-- fixture postgresql-24c7c5e0d251d7edc336
SELECT 
  customer_account    as customer_account,
  person_first_name   as first_name,
  person_middle_name  as middle_name,
  person_last_name    as last_name,
  customer_group_id   as customer_group_id
FROM "**FixtureVariable1**"
WHERE yvs_user_name is null 
LIMIT @__limit

-- fixture postgresql-2590e0b34871117985e4
SELECT 
  customer_account    as customer_account,
  customer_role_view  as magento_website_allocation,
  person_first_name   as first_name,
  person_middle_name  as middle_name,
  person_last_name    as last_name,
  customer_group_id   as customer_group_id,
  __pushed_notes      as error_message
FROM "__hss_msdynamicsfo_customer_v3"
WHERE ( __destination_id is null OR __destination_id = '{}' )
AND __is_valid = true
LIMIT @__limit

-- fixture postgresql-266391d598a69d3a11ce
SELECT 
  ol.item_sku                        AS item_number,
  ol.item_qty_ordered                AS inventory_quantity
FROM "__hss_magento_stationery_salesorder" o
JOIN "__hss_magento_stationery_orderline" ol ON o.increment_id = ol.increment_id
WHERE o.__id = @__id

-- fixture postgresql-26e85602a6d72ebe1e9b
SELECT 
  cus.__id
FROM "**FixtureVariable1**" cus
WHERE EXISTS (
  SELECT 1
  FROM "**FixtureVariable2**" wdep 
  WHERE 
    wdep.worker_personnel_number = cus.customer_account 
  AND wdep.department_number = @operating_unit_number 
)

-- fixture postgresql-2d50cdc4891ed20aaab6
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
  from __hss_magento_sales_orders p
  order by p.updated_at desc
  limit 1;

-- fixture postgresql-2e40d5856afa0de70691
SELECT 
  t.__destination_id                  as magento_customer_id,
  l.magento_website_id          as  magento_website_id
FROM "**FixtureVariable1**" v
JOIN "**FixtureVariable2**" t on (v.customer_account = t.customer_account) and (v.customer_role_view = t.customer_role_view)
JOIN "**FixtureVariable3**" l on v.customer_role_view = l.customer_role_view 
where v.__id = @__id

-- fixture postgresql-2e73073918d0939d910b
select 
  s.__id                as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.magento_order_id

-- fixture postgresql-2f83c4517e4965baa6fd
select 
  mp.id            as id,
  mp.sku           as sku,
  mp.name          as product_name,
  mp.price         as price,
  mp.status        as status
from "__hss_magento_products" mp
where not exists (select 1 from "__hss_msdynamicsfo_products" fop where mp.sku = fop.item_number)
limit @__limit

-- fixture postgresql-30774aa20a6cda8d3eb4
SELECT 
  customer.customer_account,
  customer.person_first_name,
  customer.person_last_name,
  customer.person_middle_name,
  customer.organization_name,
  customer.primary_contact_email,
  customer.primary_contact_phone,
  customer.address_street,
  customer.address_state,
  customer.address_city,
  customer.address_country_region_id,
  customer.address_country_region_iso_code,
  customer.sale_current_code,
  customer.customer_group_id,
  customer.full_primary_address,
  customer.yvs_user_name,
  customer.cred_man_customer_since,
  customer.yvs_household_id,
  customer.parent_1,
  customer.parent_2,
  mapping.customer_role_view as customer_role_view
FROM "**FixtureVariable1**"  customer
JOIN "**FixtureVariable2**" mapping
ON customer.customer_group_id = mapping.dynamic_fno_customer_group_id
WHERE customer_account = @customer_account

-- fixture postgresql-307eebc13c883e903b70
select 
  s.__id      as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_workerdepartment" s
left join "__hss_msdynamicsfo_customer_v3" t on t.customer_account = s.worker_personnel_number

-- fixture postgresql-310e0e90c791c5f3e6cf
select 
  t.__destination_id           as dynamic_fno_order_id 
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.id = s.order_id
where s.__id = @__id

-- fixture postgresql-31343e8acf2b82262ac2
select 
  t.__destination_id           as dynamic_fno_order_id,
  m.dynamic_fno_payment_method as dynamic_fno_payment_method
from "__hss_magento_createcallcenterpayment" s
join "__hss_magento_sales_orders" t on t.id = s.order_id
join "payment_method_mapping_schema" m on s.method = m.magento_payment_method
where s.__id = @__id and m.__is_enabled = true

-- fixture postgresql-33296a145970d8e64774
SELECT 
  price as price
FROM "**FixtureVariable1**"
WHERE
  item_number = @item_number
ORDER BY
  from_date DESC
LIMIT 1

-- fixture postgresql-35fb4541fc364a61a049
SELECT 
  magento_category_id as id
FROM "root_category_allow_sync_schema"
WHERE dynamic_fno_root_category_id = @customer_group_id

-- fixture postgresql-36527b5f66104d933692
select 
  s.__id      as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.item_number = s.item_number
join "**FixtureVariable3**" p on s.item_number = p.sku

-- fixture postgresql-391a83da577a7aedf321
SELECT 
  c.customer_account       as dynamic_customer_account
FROM **FixtureVariable1** o
JOIN "**FixtureVariable2**" c on o.customer_id = c.__destination_id
WHERE o.__id = @__id

-- fixture postgresql-39b375b8e4071e375e39
select 
  fop.item_number            as item_number,
  fop.product_name           as product_name,
  fop.product_number         as product_number,
  fop.sales_price            as sales_price,
  fop.product_type           as product_type,
  fop.vendor                 as vendor
from __hss_msdynamicsfo_products fop
where not exists (select 1 from __hss_magento_products mp where mp.sku = fop.item_number)
limit @__limit

-- fixture postgresql-3b164e0dad6e994411be
SELECT 
  customer_account    as customer_account,
  person_first_name   as first_name,
  person_middle_name  as middle_name,
  person_last_name    as last_name,
  customer_group_id   as customer_group_id
FROM "__hss_msdynamicsfo_customerheader"
WHERE yvs_user_name is null 
LIMIT @__limit

-- fixture postgresql-3c7529dd042bc704768a
select 
  s.__id            as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.customer_group_id = s.customer_group_id

-- fixture postgresql-446dc98439b1fef3b501
SELECT 
    p.__id               as __from_id,
    p.__id,
    m.magento_website_id as __destination_id
  FROM 
    "__hss_msdynamicsfo_products" p
  LEFT JOIN "__hss__productgroupmappings" m 
    ON p.product_group_id = m.fno_product_group

-- fixture postgresql-45dc4c557c6032b5c9d1
select 
  s.__id                     as __from_id,
  s.__id,
  t.magento_warehouse_id      as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.dynamic_fno_warehouse_id = s.inventory_warehouse_id

-- fixture postgresql-469122856767c2fd97ec
select 
  t.__destination_id      as dynamic_order_id
from "__hss_magento_sales_order_items" s
join "__hss_magento_sales_orders" t on t.increment_id = s.increment_id
where s.__id = @__id

-- fixture postgresql-46ec11413bbbe29e8650
UPDATE "__hss_msdynamicsfo_customer_v3"
SET __status = __status | 1
WHERE __destination_id != '{}' 
AND customer_account = @customer_account_number
RETURNING __id;

-- fixture postgresql-47612ea67f66dcdef1ea
-- fixture
-- fixture
-- fixture
SELECT s.__id AS id
FROM "**FixtureVariable1**" s
-- fixture
WHERE s.__status & 2 = 0
  -- fixture
  AND (
    s.price_applicable_to_date >= @as_of
    OR s.price_applicable_to_date = '2000-01-01'
  )
  -- fixture
  AND EXISTS (
    SELECT 1
    FROM "**FixtureVariable1**" d
    WHERE d.item_number = s.item_number
      AND d.__id <> s.__id
  )

-- fixture postgresql-4c596548654a14262cc4
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "__hss_magento_createcallcenterpayment" s
left join "__hss_magento_sales_orders" t on t.id = s.order_id

-- fixture postgresql-4d56ddf465550967146e
select 
  s.__id                               as __from_id,
  s.__id,
  s.customer_group_id                  as __destination_id
from "**FixtureVariable1**" s
where exists (select 1 from "**FixtureVariable2**" t where s.customer_group_id = t.dynamic_fno_customer_group_id )

-- fixture postgresql-4dac57de393041f6a8c2
select 
  s.__id                  as __from_id,
  COALESCE(t.__id, m.__id) as __id, 
  COALESCE( m.fno_item_number, t.__destination_id) as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.item_number = s.item_sku
left join "**FixtureVariable3**" m on m.magento_item_number = s.item_sku

-- fixture postgresql-4e4a7ef6cd1d275e92b1
SELECT 
  t.magento_warehouse_id            as magento_source_code
from __hss_msdynamicsfo_product_stocks_v2 s
join warehouse_mapping t on t.dynamic_fno_warehouse_id = s.inventory_warehouse_id
where s.__id = @__id

-- fixture postgresql-4f2d57532446dc1a613b
select 
  erp_stock.item_number           as item_number,
  erp_stock.product_name          as product_name,
  erp_stock.on_hand_quantity       as erp_onhand_quantity,
  erp_stock.total_available_quantity    as erp_total_available_quantity,
  erp_stock.on_order_quantity          as erp_on_order_quantity,
  mag_stock.qty                   as magento_quantity,
  (erp_stock.available_on_hand_quantity::numeric - erp_stock.on_order_quantity::numeric)::varchar as erp_available_quantity,
  case when mag_stock.sku is null then 'fixture' else 'fixture' end as sync_status,
  case when (mag_stock.qty::numeric = 0) and (erp_stock.available_on_hand_quantity::numeric - erp_stock.on_order_quantity::numeric) <= 0 then 'fixture' else '' end as sync_message
from 
  "__hss_msdynamicsfo_product_stocks_v2" erp_stock 
left join "__hss_magento_shop_inventory_qty"  mag_stock ON erp_stock.item_number = mag_stock.sku
where erp_stock.inventory_warehouse_id = 'fixture'
and (erp_stock.available_on_hand_quantity::numeric - erp_stock.on_order_quantity::numeric) != mag_stock.qty::numeric

-- fixture postgresql-50b63d26cb78ed5fd111
select 
  s.__id             as __from_id,
  t.__id,
  t.id               as __destination_id
from "__hss_msdynamicsfo_product_stocks_v2" s
join "__hss_magento_products" t on t.sku = s.item_number

-- fixture postgresql-517b1c97f7da728f0171
select 
  cus.person_first_name     as first_name,
  cus.person_last_name      as last_name,
  cus.customer_account      as customer_account,
  cus.yvs_user_name         as user_name,
  wdep.department_number as deparment_number,
  dep.name             as department_name
from 
  "__hss_msdynamicsfo_customerheader" cus
join "__hss_msdynamicsfo_workerdepartment" wdep ON cus.customer_account = wdep.worker_personnel_number 
join "__hss_msdynamicsfo_department" dep on wdep.department_number = dep.operating_unit_number
where cus.customer_group_id = 'fixture'
and cus.yvs_user_name is not null

-- fixture postgresql-5377277b37db3feac8d5
SELECT 
  customer_account    as customer_account,
  person_first_name   as first_name,
  person_middle_name  as middle_name,
  person_last_name    as last_name,
  customer_group_id   as customer_group_id
FROM "**FixtureVariable1**"
WHERE yvs_household_id is null 
LIMIT @__limit

-- fixture postgresql-56d9a3a2951fcb7fcb48
SELECT 
  fno.item_number_id,
  fno.item_number,
  fno.product_name,
  fno.product_configuration_id,
  fno.product_size_id,
  fno.product_style_id,
  fno.product_color_id,
  fno.product_version_id,
  fno.inventory_site_id,
  fno.data_area_id,
  fno.inventory_warehouse_id,
  fno.available_on_hand_quantity,
  fno.total_available_quantity,
  fno.on_hand_quantity,
  fno.ordered_quantity,
  fno.on_order_quantity,
  fno.reserved_ordered_quantity,
  inv_mapping.magento_item_number           as magento_item_number
FROM "**FixtureVariable1**" fno 
LEFT JOIN "**FixtureVariable2**" inv_mapping ON fno.item_number = inv_mapping.fno_item_number
JOIN "**FixtureVariable3**" warehouse_mapping ON  warehouse_mapping.dynamic_fno_warehouse_id = fno.inventory_warehouse_id
WHERE fno.item_number = @item_number

-- fixture postgresql-5902ef560b9e20d6b112
select 
  s.__id              as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_costprices" s
join "__hss_msdynamicsfo_products" t on t.item_number = s.item_number
join "__hss_magento_products" p on s.item_number = p.sku
where t.product_group_id = 'fixture'

-- fixture postgresql-5c48968a827423914cbe
SELECT 
  customer_account    as customer_account,
  customer_role_view  as magento_website_allocation,
  person_first_name   as first_name,
  person_middle_name  as middle_name,
  person_last_name    as last_name,
  customer_group_id   as customer_group_id,
  __pushed_notes      as error_message
FROM "**FixtureVariable1**"
WHERE ( __destination_id is null OR __destination_id = '{}' )
AND __is_valid = true
LIMIT @__limit

-- fixture postgresql-5c5c79a0677989f3661c
SELECT
  'fixture' AS key,
  TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture') AS value

-- fixture postgresql-5dc94f4efc33ec23a53f
-- fixture
-- fixture
-- fixture
SELECT s.__id AS id
FROM "__hss_msdynamicsfo_sales_price_agreement" s
-- fixture
WHERE s.__status & 2 = 0
  -- fixture
  AND (
    s.price_applicable_to_date >= @as_of
    OR s.price_applicable_to_date = '2000-01-01'
  )
  -- fixture
  AND EXISTS (
    SELECT 1
    FROM "__hss_msdynamicsfo_sales_price_agreement" d
    WHERE d.item_number = s.item_number
      AND d.__id <> s.__id
  )

-- fixture postgresql-607b247025bd58c38017
select 
  fop.item_number            as item_number,
  fop.product_name           as product_name,
  fop.product_number         as product_number,
  fop.sales_price            as sales_price,
  fop.product_type           as product_type,
  fop.vendor                 as vendor
from __hss_msdynamicsfo_products fop
where fop.product_group_id = 'fixture'
limit @__limit

-- fixture postgresql-64568f6671b2fc5ecdd4
select 
  s.__id                as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.magento_order_id = s.magento_order_id

-- fixture postgresql-66a08972e0e8c6f6affa
SELECT 
  m.dynamic_fno_payment_method                 as dynamic_fno_payment_method
FROM __hss_magento_sales_orders v
JOIN "payment_method_mapping_schema" m on v.payment_method = m.magento_payment_method
where v.__id = @__id and m.__is_enabled = true

-- fixture postgresql-6b9b01c06ba2848f6f52
SELECT
  s.__id       AS __from_id,
  s.__id       AS __id,
  s.__id::text AS __destination_id
FROM "**FixtureVariable1**" s
WHERE
  s.price_applicable_from_date IS NULL
  OR s.price_applicable_from_date <= TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture')

-- fixture postgresql-6c6fd43cc92927a1ed91
SELECT 
  t.__destination_id            as  magento_customer_group_id,
  l.magento_website_id          as  magento_website_id
FROM **FixtureVariable1** v
LEFT JOIN "**FixtureVariable2**" t  ON v.customer_group_id = t.customer_group_id
LEFT JOIN "**FixtureVariable3**" l on v.customer_role_view = l.customer_role_view and v.customer_group_id = l.dynamic_fno_customer_group_id
where v.__id = @__id

-- fixture postgresql-6ed2997e5045ebea8028
SELECT 
  fnoc.customer_account        as fno_account_number
FROM __hss_magento_sales_orders mso
JOIN "__hss_msdynamicsfo_customer_v3" fnoc ON fnoc.__destination_id = mso.customer_id
where mso.__id = @__id

-- fixture postgresql-6edf41fb61132c630fc9
select 
  s.__id     as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.increment_id = s.order_increment_id

-- fixture postgresql-7379a75a37b55f261c11
select 
  s.__id                    as __from_id,
  t.__id,
  t.__destination_id
from "__hss_magento_postinventorymovement" s
left join "__hss_magento_stationery_salesorder" t on t.increment_id = s.increment_id

-- fixture postgresql-7574f00c7805585c18bc
SELECT 
  fno.item_number_id,
  fno.item_number,
  fno.product_name,
  fno.product_configuration_id,
  fno.product_size_id,
  fno.product_style_id,
  fno.product_color_id,
  fno.product_version_id,
  fno.inventory_site_id,
  fno.data_area_id,
  fno.inventory_warehouse_id,
  fno.available_on_hand_quantity,
  fno.total_available_quantity,
  fno.on_hand_quantity,
  fno.ordered_quantity,
  fno.on_order_quantity,
  fno.reserved_ordered_quantity,
  inv_mapping.magento_item_number           as magento_item_number
FROM "__hss_msdynamicsfo_warehouseonhandheader" fno 
LEFT JOIN "inventory_items_mapping" inv_mapping ON fno.item_number = inv_mapping.fno_item_number
JOIN "warehouse_mapping" warehouse_mapping ON  warehouse_mapping.dynamic_fno_warehouse_id = fno.inventory_warehouse_id
WHERE fno.item_number = @item_number

-- fixture postgresql-75c26f3e1823cf3b7d3a
SELECT 
  ol.item_sku                        AS item_number,
  ol.item_qty_ordered                AS inventory_quantity
FROM "**FixtureVariable1**" o
JOIN "**FixtureVariable2**" ol ON o.increment_id = ol.increment_id
WHERE o.__id = @__id

-- fixture postgresql-7729cd02320b80f33d57
select 
  s.__id           as __from_id,
  t.__id,
  t.__destination_id
from "__hss_magento_submitcallcenterpayment" s
left join "__hss_magento_createcallcenterpayment" t on t.order_id = s.order_id

-- fixture postgresql-7e76eed62dc30cc68095
select 
  s.__id                    as __from_id,
  s.__id,
  s.customer_group_id                 as __destination_id
from "**FixtureVariable1**" s
where exists ( select 1 from  "**FixtureVariable2**" v where s.customer_group_id = v.dynamic_fno_customer_group_id and v.allow_sync::numeric = 1)

-- fixture postgresql-808d93ffe16e63c376e6
SELECT 
  c.customer_account       as dynamic_customer_account
FROM __hss_magento_stationery_salesorder o
JOIN "__hss_msdynamicsfo_customer_v3" c on o.customer_id = c.__destination_id
WHERE o.__id = @__id

-- fixture postgresql-81412b9d2f97847ab42c
select 
  t.__destination_id          as magento_category_id,
  p.item_number               as magento_sku
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.eco_res_category1_name = s.product_category_name
join "**FixtureVariable3**" p on s.product_number = p.product_number
where s.__id = @__id

-- fixture postgresql-814385c4c430ae6f7697
SELECT 
  t.address_street                    as street,
  t.address_country_region_iso_code   as country_id,
  coalesce(t.address_city, '-')       as city,
  coalesce(t.address_zip_code,'-')    as postcode,
  t.is_primary                        as is_primary,
  t.__destination_id                  as address_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable1** t ON v.customer_account_number = t.customer_account_number
WHERE v.__id = @__id

-- fixture postgresql-81a24298ea1032e73159
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.order_id

-- fixture postgresql-825c60cd6fb5a679b8b1
select 
  s.__id           as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_customerhouseholdaddress" s
left join "__hss_msdynamicsfo_customer_v3" t on t.customer_account = s.customer_account 
where t.__destination_id != '{}' and t.__destination_id != '{}'

-- fixture postgresql-83b1e34429b41dd212df
SELECT 
  t.__destination_id   as dynamic_jounal_id
FROM __hss_magento_postinventorymovement v
left join "__hss_magento_stationery_salesorder" t on t.increment_id = v.increment_id
where v.__id = @__id

-- fixture postgresql-8498eab8e0361fe5f16e
SELECT 
  address.first_name             as first_name,
  address.last_name              as last_name,
  address.middle_name            as middle_name,
  address.city                   as city,
  address.address                as address,
  address.iso_country_id         as country,
  address.customer_role_view     as magento_website_allocation,
  address.customer_account       as customer_account,
  address.household_id           as household_id,
  address.address_salutation     as address_salutation,
  concat(address.check_first_name, check_last_name, check_address, check_city, check_country, check_phone) as error_message
FROM (
  SELECT 
    CASE WHEN first_name is null then 'fixture' else '' end as check_first_name,
    CASE WHEN last_name is null then 'fixture' else '' end as check_last_name,
    CASE WHEN address is null then 'fixture' else '' end as check_address,
    CASE WHEN city is null then 'fixture' else '' end as check_city,
    CASE WHEN iso_country_id is null then 'fixture' else '' end as check_country,
    CASE WHEN phone is null then 'fixture' else '' end as check_phone,
    first_name,
    last_name,
    middle_name,
    address,
    city,
    iso_country_id,
    customer_role_view,
    customer_account,
    household_id,
    address_salutation
  FROM "**FixtureVariable1**"
  WHERE (first_name is null) OR (last_name is null) OR (address is null) OR (city is null) OR (iso_country_id is null) OR (phone is null)) AS address
  LIMIT @__limit

-- fixture postgresql-86b40f20f51f47878372
select 
  s.__id           as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.customer_account = s.customer_account 
where t.__destination_id != '{}' and t.__destination_id != '{}'

-- fixture postgresql-8b5516c77f15b7fc5dc3
select 
  COALESCE( m.fno_item_number, t.item_number) as sku
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.item_number = s.item_sku
left join "**FixtureVariable3**" m on m.magento_item_number = s.item_sku
where s.item_sku = @item_sku

-- fixture postgresql-90db84b1ff956d941295
SELECT DISTINCT
  dep.name as department_name
FROM "__hss_msdynamicsfo_department" dep
WHERE EXISTS (
  SELECT 1
  FROM "__hss_msdynamicsfo_workerdepartment" wdep 
  WHERE 
    wdep.worker_personnel_number = @customer_account 
  AND wdep.department_number  = dep.operating_unit_number
)

-- fixture postgresql-9407872df0e0d2bfcfc9
select 
  cus.person_first_name     as first_name,
  cus.person_last_name      as last_name,
  cus.customer_account      as customer_account,
  cus.yvs_user_name         as user_name
from 
  "**FixtureVariable1**" cus
left join "**FixtureVariable2**" wdep ON cus.customer_account = wdep.worker_personnel_number 
where cus.customer_group_id = 'fixture'
and wdep.worker_personnel_number is null

-- fixture postgresql-943cca458ccb14894445
SELECT 
  cus.__id
FROM "__hss_msdynamicsfo_customer_v3" cus
WHERE EXISTS (
  SELECT 1
  FROM "__hss_msdynamicsfo_workerdepartment" wdep 
  WHERE 
    wdep.worker_personnel_number = cus.customer_account 
  AND wdep.department_number = @operating_unit_number 
)

-- fixture postgresql-993fd51aeeac4b716178
UPDATE "**FixtureVariable1**"
SET __status = __status | 1
WHERE __destination_id != '{}' 
AND customer_account = @customer_account_number
RETURNING __id;

-- fixture postgresql-9cef16d44e2e706dbddc
select 
  s.__id                     as __from_id,
  s.__id,
  t.magento_warehouse_id      as __destination_id
from "__hss_msdynamicsfo_warehouseonhandheader" s
left join "warehouse_mapping" t on t.dynamic_fno_warehouse_id = s.inventory_warehouse_id

-- fixture postgresql-9f23b409148b1679b6f0
SELECT 
  operating_unit_number as id
FROM "**FixtureVariable1**"  
WHERE name = @department_name

-- fixture postgresql-a24d489cb7ad7e39c8f3
select 
  case when child.level::numeric = 1 and child.parent_category::numeric = 0 then null else parent.__destination_id end as category_parent_id
from "**FixtureVariable1**" child
join "**FixtureVariable1**" parent on (parent.ac_rec_id = child.parent_category) and (child.code = parent.eco_res_category1_name)
where child.__id = @__id 
limit 1

-- fixture postgresql-a6ea63efd7da821d4bea
SELECT 
  price as price
FROM "__hss_msdynamicsfo_costprices"
WHERE
  item_number = @item_number
ORDER BY
  from_date DESC
LIMIT 1

-- fixture postgresql-a74e49d9a26a56427f1e
select 
  s.__id            as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_customer_v3" s
left join "__hss_msdynamicsfo_customergroup" t on t.customer_group_id = s.customer_group_id

-- fixture postgresql-a82a73759fcf09f28d08
SELECT 
  m.magento_website_id
FROM 
  "**FixtureVariable1**" p
LEFT JOIN "**FixtureVariable2**" m 
ON p.product_group_id = m.fno_product_group
WHERE p.__id = @__id

-- fixture postgresql-a8c92229c5c5c5d07def
SELECT 
  household.household_id,
  household.address,
  household.household_name,
  household.last_modified_date,
  household.address_line1,
  household.address_line2,
  household.address_line3,
  household.address_salutation,
  household.country,
  household.city,
  household.phone,
  household.state,
  customer.customer_account,
  customer.customer_role_view,
  customer.person_first_name                 as first_name,
  customer.person_last_name                  as last_name,
  customer.person_middle_name                as middle_name,
  customer.address_country_region_iso_code   as iso_country_id
FROM "__hss_msdynamicfno_household" household
JOIN "__hss_msdynamicsfo_customer_v3" customer ON household.household_id = customer.yvs_household_id
WHERE household.household_id = @household_id

-- fixture postgresql-aac218a350cc22f1b829
select 
  t.__destination_id          as magento_category_id,
  p.item_number               as magento_sku
from "__hss_msdynamicsfo_productcategoryassignments" s
join "__hss_msdynamicsfo_category" t on t.eco_res_category1_name = s.product_category_name
join "__hss_msdynamicsfo_products" p on s.product_number = p.product_number
where s.__id = @__id

-- fixture postgresql-ac57b40fb8b77a7642b8
select 
  s.__id                    as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.increment_id = s.increment_id

-- fixture postgresql-acc5e975ffb3e5d75f22
SELECT 
    p.__id               as __from_id,
    p.__id,
    m.magento_website_id as __destination_id
  FROM 
    "**FixtureVariable1**" p
  LEFT JOIN "**FixtureVariable2**" m 
    ON p.product_group_id = m.fno_product_group

-- fixture postgresql-afcdf72e037632bf7ed2
SELECT 
  t.__destination_id            as  magento_customer_group_id,
  l.magento_website_id          as  magento_website_id
FROM __hss_msdynamicsfo_customer_v3 v
LEFT JOIN "__hss_msdynamicsfo_customergroup" t  ON v.customer_group_id = t.customer_group_id
LEFT JOIN "customer_role_view_schema" l on v.customer_role_view = l.customer_role_view and v.customer_group_id = l.dynamic_fno_customer_group_id
where v.__id = @__id

-- fixture postgresql-afd554461ea8e04f271d
SELECT 
  address.first_name             as first_name,
  address.last_name              as last_name,
  address.middle_name            as middle_name,
  address.city                   as city,
  address.address                as address,
  address.iso_country_id         as country,
  address.customer_role_view     as magento_website_allocation,
  address.customer_account       as customer_account,
  address.household_id           as household_id,
  address.address_salutation     as address_salutation,
  concat(address.check_first_name, check_last_name, check_address, check_city, check_country, check_phone) as error_message
FROM (
  SELECT 
    CASE WHEN first_name is null then 'fixture' else '' end as check_first_name,
    CASE WHEN last_name is null then 'fixture' else '' end as check_last_name,
    CASE WHEN address is null then 'fixture' else '' end as check_address,
    CASE WHEN city is null then 'fixture' else '' end as check_city,
    CASE WHEN iso_country_id is null then 'fixture' else '' end as check_country,
    CASE WHEN phone is null then 'fixture' else '' end as check_phone,
    first_name,
    last_name,
    middle_name,
    address,
    city,
    iso_country_id,
    customer_role_view,
    customer_account,
    household_id,
    address_salutation
  FROM "__hss_msdynamicsfo_customerhouseholdaddress"
  WHERE (first_name is null) OR (last_name is null) OR (address is null) OR (city is null) OR (iso_country_id is null) OR (phone is null)) AS address
  LIMIT @__limit

-- fixture postgresql-b06b9d6b001a518238b0
SELECT s.__id AS id
FROM "**FixtureVariable1**" s
WHERE s.__status & 2 = 0
  AND (
    s.price_applicable_to_date >= @as_of
    OR s.price_applicable_to_date = '2000-01-01'
  )
  AND EXISTS (
    SELECT 1
    FROM "**FixtureVariable1**" d
    WHERE d.item_number = s.item_number
      AND d.__id <> s.__id
  )

-- fixture postgresql-b5431df61047b3ddb415
SELECT 
  sales_price as price
FROM __hss_msdynamicsfo_products
WHERE
  item_number = @item_number

-- fixture postgresql-b7a6bccb4fdc1614ef45
select 
  s.__id              as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.item_number = s.item_number
join "**FixtureVariable3**" p on s.item_number = p.sku
where t.product_group_id = 'fixture'

-- fixture postgresql-b899077eb86297bef8f3
select 
  t.__id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.increment_id = s.increment_id
where s.__id = @__id

-- fixture postgresql-bce66eaf4c347b10b8d9
SELECT
  price
FROM
  __hss_msdynamicsfo_sales_price_agreement
WHERE
  item_number = @item_number
  AND price_applicable_from_date <= (SELECT TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture'))
  AND (
    price_applicable_to_date = '2000-01-01' 
    OR price_applicable_to_date >= TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture')
  )
ORDER BY
  price_applicable_from_date DESC
LIMIT 1

-- fixture postgresql-be4797e2b2954f2e6c13
SELECT 
  magento_category_id as id
FROM "**FixtureVariable1**"
WHERE dynamic_fno_root_category_id = @customer_group_id

-- fixture postgresql-be8256091b47d76a1dc4
SELECT 
  operating_unit_number as id
FROM "__hss_msdynamicsfo_department"  
WHERE name = @department_name

-- fixture postgresql-bfb1d50ff9753a6979a2
select 
  s.__id                     as __from_id,
  t.__id,
  t.__destination_id  
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__destination_id = s.customer_id

-- fixture postgresql-c3711ea924869af5483a
select 
  s.__id           as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.eco_res_category1_name = s.product_category_name

-- fixture postgresql-c405e4955870f51440d3
select 
  s.__id      as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_sales_price_agreement" s
join "__hss_msdynamicsfo_products" t on t.item_number = s.item_number
join "__hss_magento_products" p on s.item_number = p.sku

-- fixture postgresql-c5398291558ab86b3644
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.increment_id = s.increment_id

-- fixture postgresql-c88067ac0acf9530dfd0
-- fixture
-- fixture
SELECT
  s.__id       AS __from_id,
  s.__id       AS __id,
  s.__id::text AS __destination_id
FROM "**FixtureVariable1**" s
WHERE
  s.price_applicable_from_date IS NULL
  OR s.price_applicable_from_date <= TO_CHAR(NOW() AT TIME ZONE 'fixture', 'fixture')

-- fixture postgresql-c9d2ca248640038fb050
select 
  s.__id    as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.item_number = s.item_number

-- fixture postgresql-ca7037f7dbbae2695833
SELECT 
  m.magento_website_id
FROM 
  "__hss_msdynamicsfo_products" p
LEFT JOIN "__hss__productgroupmappings" m 
ON p.product_group_id = m.fno_product_group
WHERE p.__id = @__id

-- fixture postgresql-cbea9e3b489763204111
select 
  cus.person_first_name     as first_name,
  cus.person_last_name      as last_name,
  cus.customer_account      as customer_account,
  cus.yvs_user_name         as user_name,
  wdep.department_number as deparment_number,
  dep.name             as department_name
from 
  "**FixtureVariable1**" cus
join "**FixtureVariable2**" wdep ON cus.customer_account = wdep.worker_personnel_number 
join "**FixtureVariable3**" dep on wdep.department_number = dep.operating_unit_number
where cus.customer_group_id = 'fixture'
and cus.yvs_user_name is not null

-- fixture postgresql-d01ae90535dbae8e7c4c
SELECT 
  household.household_id,
  household.address,
  household.household_name,
  household.last_modified_date,
  household.address_line1,
  household.address_line2,
  household.address_line3,
  household.address_salutation,
  household.country,
  household.city,
  household.phone,
  household.state,
  customer.customer_account,
  customer.customer_role_view,
  customer.person_first_name                 as first_name,
  customer.person_last_name                  as last_name,
  customer.person_middle_name                as middle_name,
  customer.address_country_region_iso_code   as iso_country_id
FROM "**FixtureVariable1**" household
JOIN "**FixtureVariable2**" customer ON household.household_id = customer.yvs_household_id
WHERE household.household_id = @household_id

-- fixture postgresql-d21022a5cf8c971b24ce
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
  from __hss_magento_stationery_salesorder p
  order by p.updated_at desc
  limit 1;

-- fixture postgresql-d4bc69e95641596ccf3b
select 
  s.__id                  as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.increment_id = s.increment_id

-- fixture postgresql-d68cd3850c7ca85a5540
select 
  s.__id                  as __from_id,
  COALESCE(t.__id, m.__id) as __id, 
  COALESCE( m.fno_item_number, t.__destination_id) as __destination_id
from "__hss_magento_sales_order_items" s
left join "__hss_msdynamicsfo_products" t on t.item_number = s.item_sku
left join "inventory_items_mapping" m on m.magento_item_number = s.item_sku

-- fixture postgresql-d8d468ef54c1b8503fcd
SELECT 
  customer_account    as customer_account,
  person_first_name   as first_name,
  person_middle_name  as middle_name,
  person_last_name    as last_name,
  customer_group_id   as customer_group_id
FROM "__hss_msdynamicsfo_customerheader"
WHERE yvs_household_id is null 
LIMIT @__limit

-- fixture postgresql-dbd5dc332017819fa0eb
select 
  t.__destination_id      as dynamic_order_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.increment_id = s.increment_id
where s.__id = @__id

-- fixture postgresql-dce2aa9fc1574c6d46d6
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "__hss_magento_sales_order_items" s
left join "__hss_magento_sales_orders" t on t.increment_id = s.increment_id

-- fixture postgresql-de801f2670deca24e546
SELECT DISTINCT
  dep.name as department_name
FROM "**FixtureVariable1**" dep
WHERE EXISTS (
  SELECT 1
  FROM "**FixtureVariable2**" wdep 
  WHERE 
    wdep.worker_personnel_number = @customer_account 
  AND wdep.department_number  = dep.operating_unit_number
)

-- fixture postgresql-df85bb4578d875787ee0
select 
  case when child.level::numeric = 1 and child.parent_category::numeric = 0 then null else parent.__destination_id end as category_parent_id
from "__hss_msdynamicsfo_category" child
join "__hss_msdynamicsfo_category" parent on (parent.ac_rec_id = child.parent_category) and (child.code = parent.eco_res_category1_name)
where child.__id = @__id 
limit 1

-- fixture postgresql-e1b7819029dd9f52c6a6
select 
  w.personnel_number as personnel_number,
  w.last_name as last_name,
  w.middle_name as middle_name,
  w.first_name as first_name,
  w.w_user  as w_user,
  w.identity_email as email
from "**FixtureVariable1**" w
left join "**FixtureVariable2**" c on w.personnel_number = c.customer_account
where c.customer_account is null

-- fixture postgresql-e4cc14a97f25c33b7fa7
select 
  w.personnel_number as personnel_number,
  w.last_name as last_name,
  w.middle_name as middle_name,
  w.first_name as first_name,
  w.w_user  as w_user,
  w.identity_email as email
from "__hss_msdynamicsfo_worker" w
left join "__hss_msdynamicsfo_customerheader" c on w.personnel_number = c.customer_account
where c.customer_account is null

-- fixture postgresql-e76126571157e0e7af20
SELECT 
  fnoc.customer_account        as fno_account_number
FROM **FixtureVariable1** mso
JOIN "**FixtureVariable2**" fnoc ON fnoc.__destination_id = mso.customer_id
where mso.__id = @__id

-- fixture postgresql-e95998a499b3039deee8
select 
  cus.person_first_name     as first_name,
  cus.person_last_name      as last_name,
  cus.customer_account      as customer_account,
  cus.yvs_user_name         as user_name
from 
  "__hss_msdynamicsfo_customerheader" cus
left join "__hss_msdynamicsfo_workerdepartment" wdep ON cus.customer_account = wdep.worker_personnel_number 
where cus.customer_group_id = 'fixture'
and wdep.worker_personnel_number is null

-- fixture postgresql-e9858fb1cc7ded81e561
select 
  s.__id             as __from_id,
  t.__id,
  t.id               as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.sku = s.item_number

-- fixture postgresql-ec8752d31ffaa20d36ef
select 
  s.__id                    as __from_id,
  s.__id,
  s.customer_group_id                 as __destination_id
from "__hss_msdynamicsfo_customergroup" s
where exists ( select 1 from  "customer_group_allow_sync_schema" v where s.customer_group_id = v.dynamic_fno_customer_group_id and v.allow_sync::numeric = 1)

-- fixture postgresql-eff8e61dc090b3bb2863
select 
  child.__id                                          as __from_id,
  child.__id,
  case when (child.level::numeric = 1) 
    and (child.parent_category::numeric = 0) 
    and (child.eco_res_category1_name in (select dynamic_fno_root_category_id from "**FixtureVariable1**" where allow_sync::numeric = 1)) 
  then child.ac_rec_id 
  else parent.__destination_id 
  end                                                 as __destination_id
from "**FixtureVariable2**" child
left join "**FixtureVariable2**" parent on (parent.ac_rec_id = child.parent_category) and (child.code = parent.eco_res_category1_name)

-- fixture postgresql-f183abefc7079545f31a
select 
  COALESCE( m.fno_item_number, t.item_number) as sku
from "__hss_magento_sales_order_items" s
left join "__hss_msdynamicsfo_products" t on t.item_number = s.item_sku
left join "inventory_items_mapping" m on m.magento_item_number = s.item_sku
where s.item_sku = @item_sku

-- fixture postgresql-f223c44ce42967b8d901
select 
  s.__id                      as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicfno_household" s
left join "__hss_msdynamicsfo_customer_v3" t on t.yvs_household_id = s.household_id
where t.__destination_id != '{}' and t.__destination_id != '{}'

-- fixture postgresql-f424a5d78116a164e121
select 
  erp_stock.item_number           as item_number,
  erp_stock.product_name          as product_name,
  erp_stock.on_hand_quantity       as erp_onhand_quantity,
  erp_stock.total_available_quantity    as erp_total_available_quantity,
  erp_stock.on_order_quantity          as erp_on_order_quantity,
  mag_stock.qty                   as magento_quantity,
  (erp_stock.available_on_hand_quantity::numeric - erp_stock.on_order_quantity::numeric)::varchar as erp_available_quantity,
  case when mag_stock.sku is null then 'fixture' else 'fixture' end as sync_status,
  case when (mag_stock.qty::numeric = 0) and (erp_stock.available_on_hand_quantity::numeric - erp_stock.on_order_quantity::numeric) <= 0 then 'fixture' else '' end as sync_message
from 
  "**FixtureVariable1**" erp_stock 
left join "**FixtureVariable2**"  mag_stock ON erp_stock.item_number = mag_stock.sku
where erp_stock.inventory_warehouse_id = 'fixture'
and (erp_stock.available_on_hand_quantity::numeric - erp_stock.on_order_quantity::numeric) != mag_stock.qty::numeric

-- fixture postgresql-f8b6bf1f9fedcdb9493b
select 
  t.__destination_id           as dynamic_fno_order_id,
  m.dynamic_fno_payment_method as dynamic_fno_payment_method
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.id = s.order_id
join "**FixtureVariable3**" m on s.method = m.magento_payment_method
where s.__id = @__id and m.__is_enabled = true

-- fixture postgresql-f8e05d163b47d9c81275
select 
  mp.id            as id,
  mp.sku           as sku,
  mp.name          as product_name,
  mp.price         as price,
  mp.status        as status
from "**FixtureVariable1**" mp
where not exists (select 1 from "**FixtureVariable2**" fop where mp.sku = fop.item_number)
limit @__limit

-- fixture postgresql-f93225168a2a5b7511e3
select 
  t.__destination_id           as dynamic_fno_order_id 
from "__hss_magento_submitcallcenterpayment" s
join "__hss_magento_sales_orders" t on t.id = s.order_id
where s.__id = @__id

-- fixture postgresql-fab1f374a140fbf26e75
select 
  s.__id           as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_productcategoryassignments" s
left join "__hss_msdynamicsfo_category" t on t.eco_res_category1_name = s.product_category_name

-- fixture postgresql-fd28b05484c584e56443
select 
  s.__id      as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.customer_account = s.worker_personnel_number

-- fixture postgresql-fda5acbc4c78d5572e96
select 
  s.__id                as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.product_number = s.product_number

-- fixture postgresql-fe561b79f365b4e3f45b
select 
  s.__id                               as __from_id,
  s.__id,
  s.customer_group_id                  as __destination_id
from "__hss_msdynamicsfo_customerheader" s
where exists (select 1 from "customer_role_view_schema" t where s.customer_group_id = t.dynamic_fno_customer_group_id )

