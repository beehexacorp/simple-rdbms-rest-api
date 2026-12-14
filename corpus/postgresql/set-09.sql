-- fixture postgresql-02e82e8163aff4ce1a0a
SELECT
  T0.__id as __from_id,
  T0.__id,
  T1.netsuite_location_id as __destination_id,
  T0.location_id,
  T1.netsuite_location_id
FROM "__hss_sales_orders" T0
LEFT JOIN "__hss_schema_location" T1 on T0.location_id = T1.sapoomni_location_id

-- fixture postgresql-038925d01a7c4dbeb020
SELECT 
    t0.__id as __from_id,
    t0.__id,
    t0.__destination_id,
    t1.code,
    t1.note,
    t1.reason_id,
    CASE
    WHEN t1.reason_id = '1' THEN
      'fixture'
    WHEN t1.reason_id = '1' THEN
      'fixture'
    WHEN t1.reason_id = '1' THEN
      'fixture'
    ELSE
      'fixture'
  end as reason_name
  FROM __hss_sales_orders_showroom t0
  LEFT JOIN __hss_sapoomni_order_return t1 on t0.code = t1.order_code
WHERE T1.__id = @__id

-- fixture postgresql-5a0e657db592615e24d7
SELECT
  T0.id  as id,
  T0.sku,
  T0.custitem_cust09_parent_product_code,
  T0.custitem_cust09_product_is_parent,
  T0.name,
  T0.base_price,
  T0.ecom_price,
  T0.barcode,
  T0.display_name,
  T0.description,
  T0.brand,
  T0.weight,
  T0.unit,
  T0.category,
  T0.custitem_scv_taxcode,
  T0.created_at,
  T0.updated_at
FROM __hss_netsuite_items T0
WHERE
  T0.sku IS NOT NULL AND
  T0.custitem_cust09_parent_product_code IS NOT NULL AND
  T0.custitem_cust09_product_is_parent = 'fixture' AND
  T0.is_inactive = 'fixture' AND
  T0.custitem_cust09_b2c = 'fixture' AND
  T0.id > '{{ fixture_value }}'
ORDER BY T0.id
LIMIT {{ fixture_value }}

-- fixture postgresql-0a11c45d8a0dcc297946
SELECT
  so_showroom.__id as __from_id,
  so_showroom.__id,
  CASE
    WHEN POSITION('fixture' IN LOWER(so_showroom.tags)) > 0 and so_showroom.source_id = '1' THEN
      '1'
    WHEN POSITION('fixture' IN LOWER(so_showroom.tags)) > 0 and so_showroom.source_id = '1' THEN
      '1'
    WHEN so_showroom.source_id = '1' or so_showroom.source_id = '1' THEN
      pos_location.netsuite_entity_id
    ELSE
      source_entity.netsuite_entity_id 
  END as __destination_id,
  so_showroom.source_id,
  CASE
    WHEN POSITION('fixture' IN LOWER(so_showroom.tags)) > 0 and so_showroom.source_id = '1' THEN
      '1'
    WHEN POSITION('fixture' IN LOWER(so_showroom.tags)) > 0 and so_showroom.source_id = '1' THEN
      '1'
    WHEN so_showroom.source_id = '1' or so_showroom.source_id = '1' THEN
      pos_location.netsuite_entity_id
    ELSE
      source_entity.netsuite_entity_id 
  END as netsuite_entity_id,
  source_entity.hss_source_name
FROM __hss_sales_orders_showroom so_showroom
LEFT JOIN "__hss_schema_source_entity" source_entity on so_showroom.source_id = source_entity.sapoomni_source_id
left join "__hss_schema_sourcepos_locaiton_entity" as pos_location on pos_location.sapoomni_location_id = so_showroom.location_id  and source_entity.netsuite_entity_id = 'fixture'

-- fixture postgresql-0a42615ebe1f17427b15
select to_char(to_timestamp(lastmodifieddate, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_at from "__hss_netsuite_sales_order_status_line" _ where _.lastmodifieddate is not null and _.lastmodifieddate != '' order by _.lastmodifieddate desc limit 1;

-- fixture postgresql-11d6e416864e34461b57
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_inventorytransfer _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-14272ef64e1eeb275704
update __hss_sales_orders
set __status = 1
where code = @code
returning code;

-- fixture postgresql-1a0bf6d11457b16c05dc
SELECT
  T0.id as id,
  T0.sku,
  T0.location_id,
  T0.quantity,
  T0.name,
  T0.created_at,
  T0.updated_at
FROM **FixtureVariable1** T0
WHERE 
  T0.is_inactive = 'fixture' AND
  T0.id > '{{ fixture_value }}' AND
  exists (
    select 1
    from __hss_schema_location l
    where l.netsuite_location_id = T0.location_id and l.allowed_sync = '1'
  )
ORDER BY T0.id
LIMIT {{ fixture_value }}

-- fixture postgresql-1dfc785bbc0aace98792
SELECT
  T0.id,
  T0.tenant_id,
  T0.location_id,
  T0.code,
  T0.account_id,
  T0.order_id,
  T0.order_code,
  T0.customer_id,
  T0.note,
  TO_TIMESTAMP(T0.created_on, 'fixture') AT TIME ZONE 'fixture' as hss_created_on,
  TO_TIMESTAMP(T0.modified_on, 'fixture') AT TIME ZONE 'fixture' as hss_modified_on,
  T0.status
FROM **FixtureVariable1** T0
WHERE
  T0.created_on >= @created_on
ORDER BY id

-- fixture postgresql-4e1a9d184e36086034dd
SELECT
  T0.id  as id,
  T0.sku,
  T0.custitem_cust09_parent_product_code,
  T0.custitem_cust09_product_is_parent,
  T0.name,
  T0.base_price,
  T0.ecom_price,
  T0.barcode,
  T0.display_name,
  T0.description,
  T0.brand,
  T0.weight,
  T0.unit,
  T0.category,
  T0.custitem_scv_taxcode,
  T0.created_at,
  T0.updated_at
FROM **FixtureVariable1** T0
WHERE
  T0.sku IS NOT NULL AND
  T0.custitem_cust09_parent_product_code IS NOT NULL AND
  T0.custitem_cust09_product_is_parent = 'fixture' AND
  T0.is_inactive = 'fixture' AND
  T0.custitem_cust09_b2c = 'fixture' AND
  T0.id > '{{ fixture_value }}'
ORDER BY T0.id
LIMIT {{ fixture_value }}

-- fixture postgresql-22f645f8ac52cb4d997b
select to_char(to_timestamp(lastmodifieddate, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_at from __hss_netsuite_sales_order_status _ where _.lastmodifieddate is not null and _.lastmodifieddate != '' order by _.lastmodifieddate desc limit 1;

-- fixture postgresql-2599742e7e9ce6154e4d
SELECT
  T0.__id as __from_id,
  T0.__id,
  T1.netsuite_location_id as __destination_id,
  T1.netsuite_location_id as transferlocation,
  T2.netsuite_location_id as location,
  T0.total_quantity
FROM __hss_inventorytransfer T0
LEFT JOIN "__hss_schema_location" T1 on T0.source_location_id = T1.sapoomni_location_id
LEFT JOIN "__hss_schema_location" T2 on T0.destination_location_id = T2.sapoomni_location_id

-- fixture postgresql-26ec6ced36a27ff40c01
SELECT
  s.__id as __from_id,
  s.__id,
  s.__destination_id,
  s.status
FROM **FixtureVariable1** s
WHERE s.status != 'fixture'

-- fixture postgresql-27e5832c353550048e6a
SELECT
  T0.__id as __from_id,
  CASE
    WHEN POSITION('fixture' IN LOWER(T1.note)) > 0 THEN
      '10000000-0000-0000-0000-100000000000'
    ELSE
      T2.__id
  END,
  T2.__destination_id,
  T1.note,
  T1.line_amount,
  T1.discount_value,
  T1.quantity,
  T1.price,
  T2.id as netsuite_id,
  T2.custitem_scv_taxcode as netsuite_taxcode,
  T2.item_type,
  T4.quantity AS netsuite_quantity
FROM **FixtureVariable1** T0
LEFT JOIN "**FixtureVariable2**" T1 ON T0.id = T1.order_id
LEFT JOIN **FixtureVariable3** T2 ON (T1.sku = T2.sku AND T2.is_inactive = 'fixture' and T2.__destination_id is distinct from '{}' and T1.sku is distinct from null)
LEFT JOIN "**FixtureVariable4**" T3 on T0.location_id = T3.sapoomni_location_id
LEFT JOIN "**FixtureVariable5**" T4 on T2.id = T4.id AND T3.netsuite_location_id = T4.location_id
WHERE T1.sku is distinct from null

-- fixture postgresql-2f2587830ddb3cea441c
SELECT
  T0.__id as __from_id,
  T1.__id,
  T1.__destination_id,
  T0.hss_mo_ta_san_pham,
  T0.hss_thong_so_ky_thuat,
  T0.tags,
  T0.hss_anh_dai_dien,
  T0.hss_danh_sach_anh,
  T1.id,
  T1.item_type,
  T1.is_inactive

FROM __hss_products T0
LEFT JOIN "__hss_netsuite_items" T1 on T0.sku = T1.sku AND T1.is_inactive = 'fixture'
WHERE (T1.item_type = 'fixture' or T1.item_type = 'fixture') and T0.__id = @__id

-- fixture postgresql-2f8e0d2fa26fa31a5810
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.fulfillments_code
FROM **FixtureVariable1** T0
WHERE T0.fulfillments_code IS NOT NULL

-- fixture postgresql-b5a6ec52f201473748d4
SELECT
  T0.id as id,
  T0.sku,
  T0.custitem_cust09_parent_product_code,
  T0.description,
  T0.barcode,
  T0.base_price,
  T0.ecom_price,
  T0.brand,
  T0.weight,
  T0.unit,
  T0.category,
  T0.custitem_scv_taxcode,
  T0.created_at,
  T0.updated_at
FROM **FixtureVariable1** T0
WHERE
  T0.sku IS NOT NULL AND
  T0.custitem_cust09_parent_product_code IS NULL AND
  T0.is_inactive = 'fixture' AND
  T0.custitem_cust09_b2c = 'fixture' AND
  T0.id > '{{ fixture_value }}'
ORDER BY id
LIMIT {{ fixture_value }}

-- fixture postgresql-3369865769c90cae9f03
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from __hss_netsuite_items_quantity _ where _.updated_at is not null and _.updated_at != '' order by _.updated_at desc limit 1;

-- fixture postgresql-34bc7fbe9d1ff07610d0
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sapoomni_accounts _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-37b43c85f297a1e0aeef
SELECT
  T4.id,
  T0.id as order_id,
  T1.netsuite_location_id,
  CASE
    WHEN T4.payment_method_id = '1' THEN
      T3.account_id
    WHEN T4.payment_method_id = '1' THEN
      '1'  
    WHEN T4.payment_method_id = '1' THEN
      '1'
    WHEN T4.payment_method_id = '1' or T4.payment_method_id = '1' THEN
      '1'
    ELSE
      'fixture'
  END as account_id,
  T0.code,
  T0.payment_status,
  T4.amount,
  T0.note,
  T4.payment_method_id,
  T4.reference,
  T2.ns_payment_method_id,
  TO_TIMESTAMP(T0.created_on, 'fixture') AT TIME ZONE 'fixture' as hss_created_on,
  TO_TIMESTAMP(T0.modified_on, 'fixture') AT TIME ZONE 'fixture' as hss_modified_on
FROM __hss_sapoomni_sales_orders as T0
left join (SELECT order_id, COUNT(*) as sp
    FROM __hss_sapoomni_sales_order_payment
    GROUP BY order_id
    HAVING COUNT(*) > 1) as h on h.order_id = T0.id
left join __hss_schema_location as T1 on T1.sapoomni_location_id = T0.location_id  
left join __hss_sapoomni_sales_order_payment as T4 on T4.order_id = T0.id 
left join __hss_schema_payment_method as T2 on T2.sp_payment_method_id = T4.payment_method_id
left join __hss_schema_account as T3 on T3.location_id = T1.netsuite_location_id
WHERE
  T0.created_on >= @created_on AND
  T0.payment_status = 'fixture' AND
  T0.location_id != '1'AND 
  T0.location_id != '1'AND 
  T0.location_id != '1' AND h.sp >= 2
ORDER BY id

-- fixture postgresql-387dad0c980d162121d0
select 
  t0.__id as __from_id,
  t0.__id,
  t3.id as __destination_id,
  t3.id as netsuite_id,
  t2.product_id,
  t1.variant_id,
  t2.sku,	
  t1.quantity,
  t1.stock_transfer_id
from __hss_inventorytransfer t0
left join __hss_sapoomni_inventorytransfer_line_item t1 on t1.stock_transfer_id = t0.id and t1.__destination_id is distinct from '{}'
left join __hss_sapoomni_products_20230407 t2 on t2.product_id = t1.product_id and t2.id = t1.variant_id and t2.__destination_id is distinct from '{}'
left join __hss_netsuite_items t3 on t2.sku = t3.sku and t3.is_inactive = 'fixture' and t3.__destination_id is distinct from '{}' and t3.id is not null
where t0.__id = @__id and t3.id is not null

-- fixture postgresql-39e043a4de819698b87b
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from __hss_netsuite_items _ where _.updated_at is not null and _.updated_at != '' order by _.updated_at desc limit 1;

-- fixture postgresql-3cf2ce704dee85ef0fd7
SELECT
  T0.__id as __from_id,
  T1.__id,
  T1.__destination_id,
  T0.hss_mo_ta_san_pham,
  T0.hss_thong_so_ky_thuat,
  T0.tags,
  T0.hss_anh_dai_dien,
  T0.hss_danh_sach_anh,
  T1.id,
  T1.item_type,
  T1.is_inactive

FROM **FixtureVariable1** T0
LEFT JOIN "**FixtureVariable2**" T1 on T0.sku = T1.sku AND T1.is_inactive = 'fixture'
WHERE (T1.item_type = 'fixture' or T1.item_type = 'fixture') and T0.__id = @__id

-- fixture postgresql-40c2bb24a66f0e8fe14e
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.status
FROM **FixtureVariable1** T0
WHERE T0.status != 'fixture'

-- fixture postgresql-4b3a3322a93f72061d6d
SELECT
  T0.__id as __from_id,
  T1.__id,
  T1.__destination_id,
  T0.hss_mo_ta_san_pham,
  T0.hss_thong_so_ky_thuat,
  T0.tags,
  T0.hss_anh_dai_dien,
  T0.hss_danh_sach_anh,
  T1.id,
  T1.item_type,
  T1.is_inactive

FROM __hss_products T0
LEFT JOIN "__hss_netsuite_items" T1 on T0.sku = T1.sku AND T1.is_inactive = 'fixture'
WHERE (T1.item_type = 'fixture' or T1.item_type = 'fixture') and T0.__id = any(@Ids)

-- fixture postgresql-4fa1ffbdda217ae7c3b6
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.weight

FROM __hss_item_child T0
WHERE T0.__id = any(@Ids)
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-a74149c9879e379c0010
SELECT
  T0.id as id,
  T0.sku,
  T0.custitem_cust09_parent_product_code,
  T0.description,
  T0.barcode,
  T0.base_price,
  T0.ecom_price,
  T0.brand,
  T0.weight,
  T0.unit,
  T0.category,
  T0.custitem_scv_taxcode,
  T0.created_at,
  T0.updated_at
FROM __hss_netsuite_items T0
WHERE
  T0.sku IS NOT NULL AND
  T0.custitem_cust09_parent_product_code IS NULL AND
  T0.is_inactive = 'fixture' AND
  T0.custitem_cust09_b2c = 'fixture' AND
  T0.id > '{{ fixture_value }}'
ORDER BY id
LIMIT {{ fixture_value }}

-- fixture postgresql-54b182282e7e6444f4bd
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sapoomni_products_20230407 _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-5722fddd50b129470725
select 
  t0.__id as __from_id,
  t0.__id,
  t3.id as __destination_id,
  t3.id as netsuite_id,
  t2.product_id,
  t1.variant_id,
  t2.sku,	
  t1.quantity,
  t1.stock_transfer_id
from __hss_inventorytransfer t0
left join __hss_sapoomni_inventorytransfer_line_item t1 on t1.stock_transfer_id = t0.id and t1.__destination_id is distinct from '{}'
left join __hss_sapoomni_products_20230407 t2 on t2.product_id = t1.product_id and t2.id = t1.variant_id and t2.__destination_id is distinct from '{}'
left join __hss_netsuite_items t3 on t2.sku = t3.sku and t3.is_inactive = 'fixture' and t3.__destination_id is distinct from '{}' and t3.id is distinct from null
where t0.__id = any(@Ids) and t3.id is not null

-- fixture postgresql-5bd84202cb5082425fbe
select 
  so.id  as sapo_order_id,
  so.code as sapo_order_code,
  so.source_id, 
  TO_CHAR(so.modified_on :: DATE, 'fixture') as modified_date,
  c.name as customer_name,
  c.phone_number as cutomer_phone,
  case 
    when so.source_id = '1' then
      'fixture'
    else 
      'fixture' 
    end as status,
  case when so."__destination_id" is not null then 'fixture' else 'fixture' end as error_message

from __hss_sales_orders_showroom so
left join __hss_sapoomni_customers c on c.id = so.customer_id 
where so."__destination_id" is null
order by so.id  desc 
LIMIT 1000

-- fixture postgresql-5f2e9bce85230f26c80f
SELECT
  T0.__id as __from_id,
  T0.__id,
  T1.phone_number as __destination_id,
  T1.id,
  T1.code,
  T0.customername
FROM __hss_netsuite_sales_order as T0
LEFT JOIN __hss_sapoomni_customers as T1 on T0.customername = T1.name and T1.__destination_id is distinct from '{}'

-- fixture postgresql-62f5b43cf2e8dcbd3428
SELECT
  T0.__id as __from_id,
  CASE
    WHEN POSITION('fixture' IN LOWER(T1.note)) > 0 THEN
      '10000000-0000-0000-0000-100000000000'
    ELSE
      T2.__id
  END,
  T2.__destination_id,
  T1.note,
  T1.line_amount,
  T1.discount_value,
  T1.quantity,
  T1.price,
  T2.id as netsuite_id,
  T2.custitem_scv_taxcode as netsuite_taxcode,
  T2.item_type,
  T4.quantity AS netsuite_quantity
FROM __hss_sales_orders_showroom T0
LEFT JOIN "__hss_sapoomni_sales_order_line" T1 ON T0.id = T1.order_id
LEFT JOIN __hss_netsuite_items T2 ON (T1.sku = T2.sku AND T2.is_inactive = 'fixture' and T2.__destination_id is distinct from '{}' and T1.sku is distinct from null)
LEFT JOIN "__hss_schema_location" T3 on T0.location_id = T3.sapoomni_location_id
LEFT JOIN "__hss_netsuite_items_quantity" T4 on T2.id = T4.id AND T3.netsuite_location_id = T4.location_id
WHERE T1.sku is distinct from null

-- fixture postgresql-6d0695e15a27d7e430ea
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.weight

FROM __hss_item_parent T0
WHERE T0.__id = @__id
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-6de59db31a3a1431a202
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.status
FROM __hss_sales_orders_showroom T0
WHERE T0.status != 'fixture'

-- fixture postgresql-6e1ec7998292115e4dcd
SELECT
  f.__id as __from_id,
  f.__id,
  so.__destination_id,
  so.item_type
FROM __hss_item_fulfillment as f
left join (SELECT
  T0.__id as __from_id,
  T2.id as __destination_id,
  T2.item_type,
  T0.code
FROM __hss_sales_orders_showroom as T0
LEFT JOIN __hss_sapoomni_sales_order_line as T1 ON T0.id = T1.order_id
LEFT JOIN __hss_netsuite_items as T2 ON (T1.sku = T2.sku AND T2.is_inactive = 'fixture' and T2.__destination_id is distinct from '{}')
) as so on f.code = so.code

-- fixture postgresql-705838c7893354ec7fa1
SELECT
  T0.__id as __from_id,
  T0.__id,
  T1.netsuite_location_id as __destination_id,
  T0.location_id,
  T1.netsuite_location_id
FROM "**FixtureVariable1**" T0
LEFT JOIN "**FixtureVariable2**" T1 on T0.location_id = T1.sapoomni_location_id

-- fixture postgresql-71056f7426da07363972
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.barcode,
  T0.weight

FROM __hss_item_single T0
WHERE T0.__id = @__id
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-72637d03d44c2d96f0bc
SELECT
  p.__id as __from_id,
  p.__id,
  t.sapo_tax_code_id as vat_id
FROM __hss_item_child p
LEFT JOIN __hss_schema_tax_code t on p.custitem_scv_taxcode = t.erp_tax_code

-- fixture postgresql-7321b928d70609602e0f
SELECT
  T0.id as variant_id,
  T0.product_id
FROM **FixtureVariable1** T0 WHERE T0.sku = @sku

-- fixture postgresql-7527b8ad59d4f8d75a35
select sapoomni_location_id
from __hss_schema_location
where 
  netsuite_location_id = @location_id
  and allowed_sync = '1'
limit 1;

-- fixture postgresql-75fcdba53bec67420fd4
SELECT
  so_showroom.__id as __from_id,
  so_showroom.__id,
  CASE
    WHEN POSITION('fixture' IN LOWER(so_showroom.tags)) > 0 and so_showroom.source_id = '1' THEN
      '1'
    WHEN POSITION('fixture' IN LOWER(so_showroom.tags)) > 0 and so_showroom.source_id = '1' THEN
      '1'
    WHEN so_showroom.source_id = '1' or so_showroom.source_id = '1' THEN
      pos_location.netsuite_entity_id
    ELSE
      source_entity.netsuite_entity_id 
  END as __destination_id,
  so_showroom.source_id,
  CASE
    WHEN POSITION('fixture' IN LOWER(so_showroom.tags)) > 0 and so_showroom.source_id = '1' THEN
      '1'
    WHEN POSITION('fixture' IN LOWER(so_showroom.tags)) > 0 and so_showroom.source_id = '1' THEN
      '1'
    WHEN so_showroom.source_id = '1' or so_showroom.source_id = '1' THEN
      pos_location.netsuite_entity_id
    ELSE
      source_entity.netsuite_entity_id 
  END as netsuite_entity_id,
  source_entity.hss_source_name
FROM **FixtureVariable1** so_showroom
LEFT JOIN "**FixtureVariable2**" source_entity on so_showroom.source_id = source_entity.sapoomni_source_id
left join "**FixtureVariable3**" as pos_location on pos_location.sapoomni_location_id = so_showroom.location_id  and source_entity.netsuite_entity_id = 'fixture'

-- fixture postgresql-8110725622902ceac844
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.barcode,
  T0.weight

FROM **FixtureVariable1** T0
WHERE T0.__id = any(@Ids)
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-8a5efb4076accc1a72bc
SELECT
  T0.__id as __from_id,
  T0.__id,
  T1.netsuite_location_id as __destination_id,
  T0.location_id,
  T1.netsuite_location_id, 
  T1.location_code
FROM __hss_sales_orders_showroom T0
LEFT JOIN "__hss_schema_location" T1 on T0.location_id = T1.sapoomni_location_id

-- fixture postgresql-8e535f8f9b11a2e56cb3
SELECT 
  s.__id as __from_id,
  s.__id,
  s.id,
  l.location,
  l.order_id,
  l.item,
  REPLACE(l.quantity, '-', '') as quantity_status,	
  case
    when (q.quantity::double precision >= REPLACE(l.quantity, '-', '')::double precision) and (i.sku is not null and s.status is distinct from 'fixture') then
      i.id
  end as __destination_id,
  i.sku,
  i.name,
  q.quantity
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** l ON s.id = l.order_id 
LEFT JOIN **FixtureVariable3** i ON l.item = i.id AND i.is_inactive = 'fixture' AND i.__destination_id is distinct from '{}'
LEFT JOIN **FixtureVariable4** q ON i.sku = q.sku AND l.location = q.location_id   
WHERE i.sku is not null

-- fixture postgresql-922d76004b2f1770a161
SELECT
  T0.__id as __from_id,
  T0.__id,
  T2.__destination_id,
  T0.id,
  T0.tranid,
  T1.item,
  substring(T1.quantity, 2) as quantity,
  T2.sku,
  T3.product_id,
  T1.rate,
  T1.taxrate,
  T3.id as variant_id,
  CASE
    WHEN T0.order_type = '1' THEN
      'fixture'
    WHEN T0.order_type = '1' THEN
      'fixture'
    WHEN T0.order_type = '1'  THEN
      'fixture'
  END as tags
from __hss_netsuite_sales_order as T0
left join __hss_netsuite_sales_order_line as T1 on T0.tranid = T1.tranid and T1.__destination_id is distinct from '{}'
left join __hss_netsuite_items as T2 on T2.id = T1.item
left join __hss_sapoomni_products_20230407 as T3 on T3.sku = T2.sku
WHERE length(T2.sku) > 0 and length(T3.product_id) > 0

-- fixture postgresql-94abba0dea74c101d4df
SELECT
  p.__id as __from_id,
  p.__id,
  t.sapo_tax_code_id as vat_id
FROM __hss_item_single p
LEFT JOIN __hss_schema_tax_code t on p.custitem_scv_taxcode = t.erp_tax_code

-- fixture postgresql-96452865b7e2881f073b
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.barcode,
  T0.weight

FROM __hss_item_single T0
WHERE T0.__id = any(@Ids)
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-97323476ea5aa4c10d39
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.fulfillments_code
FROM __hss_sales_orders_showroom T0
WHERE T0.fulfillments_code IS NOT NULL

-- fixture postgresql-a07d59abee244848f581
SELECT 
    t0.__id as __from_id,
    t0.__id,
    t0.__destination_id,
    t1.code,
    t1.note,
    t1.reason_id,
    CASE
    WHEN t1.reason_id = '1' THEN
      'fixture'
    WHEN t1.reason_id = '1' THEN
      'fixture'
    WHEN t1.reason_id = '1' THEN
      'fixture'
    ELSE
      'fixture'
  end as reason_name
  FROM __hss_sales_orders_showroom t0
  LEFT JOIN __hss_sapoomni_order_return t1 on t0.code = t1.order_code
WHERE T1.__id = any(@Ids)

-- fixture postgresql-a6c7fd1330d3b2359af0
SELECT
  s.__id as __from_id,
  s.__id,
  s.__destination_id,
  s.status
FROM __hss_sales_orders_showroom s
WHERE s.status != 'fixture'

-- fixture postgresql-a9fb867c041471a34a26
SELECT
  T0.id as id,
  T0.product_id,
  T0.sku,
  T0.hss_mo_ta_san_pham,
  T0.hss_thong_so_ky_thuat,
  T0.tags,
  T0.hss_anh_dai_dien,
  T0.hss_danh_sach_anh,
  T0.created_on,
  T0.modified_on,
  TO_TIMESTAMP(T0.created_on, 'fixture') AT TIME ZONE 'fixture' as hss_created_on,
  TO_TIMESTAMP(T0.modified_on, 'fixture') AT TIME ZONE 'fixture' as hss_modified_on
FROM __hss_sapoomni_products_20230407 T0
WHERE T0.id > '{{ fixture_value }}'
ORDER BY T0.id
LIMIT {{ fixture_value }}

-- fixture postgresql-aa86b22b411664ccc396
SELECT
  T0.__id as __from_id,
  T1.__id,
  T1.__destination_id,
  T0.hss_mo_ta_san_pham,
  T0.hss_thong_so_ky_thuat,
  T0.tags,
  T0.hss_anh_dai_dien,
  T0.hss_danh_sach_anh,
  T1.id,
  T1.item_type,
  T1.is_inactive

FROM **FixtureVariable1** T0
LEFT JOIN "**FixtureVariable2**" T1 on T0.sku = T1.sku AND T1.is_inactive = 'fixture'
WHERE (T1.item_type = 'fixture' or T1.item_type = 'fixture') and T0.__id = any(@Ids)

-- fixture postgresql-ab30e0518a90861335a5
select to_char(modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on from **FixtureVariable1** _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-ad35a4e285e5f1791d45
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_at from **FixtureVariable1** _ where _.updated_at is not null and _.updated_at != '' order by _.updated_at desc nulls last limit 1;

-- fixture postgresql-ade37b6c5a5109d153b6
SELECT
  T4.id,
  T0.id as order_id,
  T1.netsuite_location_id,
  CASE
    WHEN T4.payment_method_id = '1' THEN
      T3.account_id
    WHEN T4.payment_method_id = '1' THEN
      '1'  
    WHEN T4.payment_method_id = '1' THEN
      '1'
    WHEN T4.payment_method_id = '1' or T4.payment_method_id = '1' THEN
      '1'
    ELSE
      'fixture'
  END as account_id,
  T0.code,
  T0.payment_status,
  T4.amount,
  T0.note,
  T4.payment_method_id,
  T4.reference,
  T2.ns_payment_method_id,
  TO_TIMESTAMP(T0.created_on, 'fixture') AT TIME ZONE 'fixture' as hss_created_on,
  TO_TIMESTAMP(T0.modified_on, 'fixture') AT TIME ZONE 'fixture' as hss_modified_on
FROM __hss_sapoomni_sales_orders as T0
left join (SELECT order_id
  FROM __hss_sapoomni_sales_order_payment
  GROUP BY order_id
  HAVING COUNT(*) > 1) as h on h.order_id = T0.id
left join __hss_schema_location as T1 on T1.sapoomni_location_id = T0.location_id  
left join __hss_sapoomni_sales_order_payment as T4 on T4.order_id = T0.id 
left join __hss_schema_payment_method as T2 on T2.sp_payment_method_id = T4.payment_method_id
left join __hss_schema_account as T3 on T3.location_id = T1.netsuite_location_id
WHERE
  T0.created_on >= @created_on AND
  T0.payment_status = 'fixture' AND
  T0.location_id != '1'AND 
  T0.location_id != '1'AND 
  T0.location_id != '1' AND h.order_id is null
ORDER BY id

-- fixture postgresql-b012f07ae7f4b70dd443
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from **FixtureVariable1** _ where _.updated_at is not null and _.updated_at != '' order by _.updated_at desc limit 1;

-- fixture postgresql-b184715d7690509dfed1
SELECT
  T0.__id as __from_id,
  CASE
    WHEN POSITION('fixture' IN LOWER(T1.note)) > 0 THEN
      '10000000-0000-0000-0000-100000000000'
    ELSE
      T2.__id
  END as __id,
  T2.__destination_id,
  T1.note,
  T1.line_amount,
  T1.discount_value,
  T1.quantity,
  T1.price,
  T2.id as netsuite_id,
  T2.custitem_scv_taxcode as netsuite_taxcode,
  T2.item_type,
  T4.quantity AS netsuite_quantity
FROM "**FixtureVariable1**" T0
LEFT JOIN "**FixtureVariable2**" T1 ON T0.id = T1.order_id and T1.__destination_id is distinct from '{}' and T1.sku is distinct from null
LEFT JOIN **FixtureVariable3** T2 ON (T1.sku = T2.sku AND T2.is_inactive = 'fixture' and T2.__destination_id is distinct from '{}')
LEFT JOIN "**FixtureVariable4**" T3 on T0.location_id = T3.sapoomni_location_id
LEFT JOIN "**FixtureVariable5**" T4 on T2.id = T4.id AND T3.netsuite_location_id = T4.location_id
WHERE T1.sku is distinct from null

-- fixture postgresql-b2b2c7aac7788615484f
SELECT
  T0.id as id,
  T0.code,
  T0.customer_id,
  T0.created_on,
  T0.modified_on
FROM __hss_sales_orders_showroom T0
WHERE
  T0.__status = 33 and
  T0.id > '{{ fixture_value }}'
ORDER BY T0.id
LIMIT {{ fixture_value }}

-- fixture postgresql-b309f197373c0a517ffb
SELECT
    code,
    order_id,
    MAX(CASE WHEN rn = 1 THEN id END) AS order_id1,
    MAX(CASE WHEN rn = 1 THEN account_id END) AS account_id1,
    MAX(CASE WHEN rn = 1 THEN amount END) AS amount1,
    MAX(CASE WHEN rn = 1 THEN ns_payment_method_id END) AS ns_payment_method_id1,
    MAX(CASE WHEN rn = 1 THEN reference END) AS reference1,
    MAX(CASE WHEN rn = 1 THEN note END) AS note1,
    MAX(CASE WHEN rn = 2 THEN id END) AS order_id2,
    MAX(CASE WHEN rn = 2 THEN account_id END) AS account_id2,
    MAX(CASE WHEN rn = 2 THEN amount END) AS amount2,
    MAX(CASE WHEN rn = 2 THEN ns_payment_method_id END) AS ns_payment_method_id2,
    MAX(CASE WHEN rn = 2 THEN reference END) AS reference2,
    MAX(CASE WHEN rn = 2 THEN note END) AS note2,
    MAX(CASE WHEN rn = 1 THEN hss_created_on END) AS hss_created_on1,
    MAX(CASE WHEN rn = 1 THEN hss_modified_on END) AS hss_modified_on1
FROM (
    SELECT
        code,
        order_id,
        id,
        account_id,
        amount,
        ns_payment_method_id,
        reference,
        note,
        TO_TIMESTAMP(hss_created_on, 'fixture') AT TIME ZONE 'fixture' as hss_created_on,
        TO_TIMESTAMP(hss_modified_on, 'fixture') AT TIME ZONE 'fixture' as hss_modified_on,
        ROW_NUMBER() OVER (PARTITION BY code ORDER BY id) AS rn
    FROM __hss_payment_not_push
) subquery
GROUP BY code, order_id

-- fixture postgresql-bd5b1cba83c7fb2ba72e
SELECT
  T0.id as id,
  T0.sku,
  T0.location_id,
  T0.quantity,
  T0.name,
  T0.created_at,
  T0.updated_at
FROM __hss_netsuite_items_quantity T0
WHERE 
  T0.is_inactive = 'fixture' AND
  T0.id > '{{ fixture_value }}' AND
  exists (
    select 1
    from __hss_schema_location l
    where l.netsuite_location_id = T0.location_id and l.allowed_sync = '1'
  )
ORDER BY T0.id
LIMIT {{ fixture_value }}

-- fixture postgresql-c75768b783a18ba42a32
select to_char(modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sales_orders _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-cb444d264ce9dd2e7088
update __hss_sales_orders_showroom
set __status = 1
where code = @code
returning code;

-- fixture postgresql-cbe3631da89f0974bfa7
SELECT
  T0.__id as __from_id,
  T0.__id,
  CASE
    WHEN T0.source_id = '1' and T0.created_on >= '2000-01-01' THEN
      T1.netsuite_entity_id 
    WHEN T0.source_id not in ('1') THEN
      T1.netsuite_entity_id   
    ELSE
      null 
  end as __destination_id,
  T0.source_id,
  T1.hss_source_name,
  CASE
    WHEN POSITION('fixture' IN LOWER(T0.tags)) > 0 and T0.source_id = '1' THEN
      '1'
    WHEN POSITION('fixture' IN LOWER(T0.tags)) > 0 and T0.source_id = '1' THEN
      '1'
    ELSE
      T1.netsuite_entity_id 
  end as netsuite_entity_id
FROM __hss_sales_orders T0
LEFT JOIN __hss_schema_source_entity T1 on T0.source_id = T1.sapoomni_source_id 
WHERE T0.__id = any(@Ids)

-- fixture postgresql-ff4d0f537ae8209167b9
SELECT
  T0.id as id,
  T0.sku,
  T0.custitem_cust09_parent_product_code,
  T0.custitem_cust09_product_is_parent,
  T0.name,
  T0.base_price,
  T0.ecom_price,
  T0.display_name,
  T0.description,
  T0.brand,
  T0.weight,
  T0.unit,
  T0.category,
  T0.custitem_scv_taxcode,
  T0.created_at,
  T0.updated_at
FROM **FixtureVariable1** T0
WHERE
  T0.sku IS NOT NULL AND
  T0.custitem_cust09_parent_product_code IS NOT NULL AND
  T0.custitem_cust09_product_is_parent = 'fixture' AND
  T0.is_inactive = 'fixture' AND
  T0.custitem_cust09_b2c = 'fixture' AND
  T0.id > '{{ fixture_value }}'
ORDER BY T0.id
LIMIT {{ fixture_value }}

-- fixture postgresql-ced66db7afa5367ee006
SELECT
    T0.id as id,
    T0.tenant_id,
    T0.code,
    T0.name,
    T0.created_on,
    T0.modified_on,
    TO_TIMESTAMP(T0.created_on, 'fixture') AT TIME ZONE 'fixture' as hss_created_on,
    TO_TIMESTAMP(T0.modified_on, 'fixture') AT TIME ZONE 'fixture' as hss_modified_on,
    T0.sale_order,
    h.sp
from __hss_sapoomni_customers as T0
left join (SELECT name, COUNT(*) as sp
    FROM __hss_sapoomni_customers
    GROUP BY name
    HAVING COUNT(*) > 1) as h on h.name = T0.name
where T0.created_on >= @created_on AND h.sp >= 1000 AND T0.sale_order is null

-- fixture postgresql-cff5c6bf191f78192175
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.weight

FROM __hss_item_child T0
WHERE T0.__id = @__id
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-d0b55b3448879e5349f1
SELECT
  T0.__id as __from_id,
  T0.__id,
  T1.sapoomni_location_id as __destination_id,
  T0.location,
  T1.sapoomni_location_id, 
  T1.location_code
FROM __hss_netsuite_sales_order as T0
LEFT JOIN __hss_schema_location as T1 on T0.location = T1.netsuite_location_id 
WHERE T0.location IN ('1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1') and T0.status is distinct from 'fixture'

-- fixture postgresql-d0f2b5fb9d2f76a9951b
SELECT
  T0.__id as __from_id,
  T0.__id,
  CASE
    WHEN T0.source_id = '1' and T0.created_on >= '2000-01-01' THEN
      T1.netsuite_entity_id 
    WHEN T0.source_id not in ('1') THEN
      T1.netsuite_entity_id   
    ELSE
      null
  end as __destination_id,
  T0.source_id,
  T1.hss_source_name,
  CASE
    WHEN POSITION('fixture' IN LOWER(T0.tags)) > 0 and T0.source_id = '1' THEN
      '1'
    WHEN POSITION('fixture' IN LOWER(T0.tags)) > 0 and T0.source_id = '1' THEN
      '1'
    ELSE
      T1.netsuite_entity_id 
  end as netsuite_entity_id
FROM __hss_sales_orders T0
LEFT JOIN __hss_schema_source_entity T1 on T0.source_id = T1.sapoomni_source_id 
WHERE T0.__id = @__id

-- fixture postgresql-d3f30373698541a0bc62
SELECT
  T0.__id as __from_id,
  CASE
    WHEN POSITION('fixture' IN LOWER(T1.note)) > 0 THEN
      '10000000-0000-0000-0000-100000000000'
    ELSE
      T2.__id
  END as __id,
  T2.__destination_id,
  T1.note,
  T1.line_amount,
  T1.discount_value,
  T1.quantity,
  T1.price,
  T2.id as netsuite_id,
  T2.custitem_scv_taxcode as netsuite_taxcode,
  T2.item_type,
  T4.quantity AS netsuite_quantity
FROM "__hss_sales_orders" T0
LEFT JOIN "__hss_sapoomni_sales_order_line" T1 ON T0.id = T1.order_id and T1.__destination_id is distinct from '{}' and T1.sku is distinct from null
LEFT JOIN __hss_netsuite_items T2 ON (T1.sku = T2.sku AND T2.is_inactive = 'fixture' and T2.__destination_id is distinct from '{}')
LEFT JOIN "__hss_schema_location" T3 on T0.location_id = T3.sapoomni_location_id
LEFT JOIN "__hss_netsuite_items_quantity" T4 on T2.id = T4.id AND T3.netsuite_location_id = T4.location_id
WHERE T1.sku is distinct from null

-- fixture postgresql-d4bdc0bd8f5588edd4b9
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.weight

FROM **FixtureVariable1** T0
WHERE T0.__id = @__id
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-d6c02b622061f5af4d8e
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.weight

FROM __hss_item_parent T0
WHERE T0.__id = any(@Ids)
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-d7b1825d2279d20005d8
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.barcode,
  T0.weight

FROM **FixtureVariable1** T0
WHERE T0.__id = @__id
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-1083c7986d9e6385287c
SELECT
  T0.id as id,
  T0.sku,
  T0.custitem_cust09_parent_product_code,
  T0.custitem_cust09_product_is_parent,
  T0.name,
  T0.base_price,
  T0.ecom_price,
  T0.display_name,
  T0.description,
  T0.brand,
  T0.weight,
  T0.unit,
  T0.category,
  T0.custitem_scv_taxcode,
  T0.created_at,
  T0.updated_at
FROM __hss_netsuite_items T0
WHERE
  T0.sku IS NOT NULL AND
  T0.custitem_cust09_parent_product_code IS NOT NULL AND
  T0.custitem_cust09_product_is_parent = 'fixture' AND
  T0.is_inactive = 'fixture' AND
  T0.custitem_cust09_b2c = 'fixture' AND
  T0.id > '{{ fixture_value }}'
ORDER BY T0.id
LIMIT {{ fixture_value }}

-- fixture postgresql-d90e1756993447e8bd19
SELECT
  T0.__id as __from_id,
  T0.__id,
  T0.__destination_id,
  T0.sku,
  T0.base_price,
  T0.ecom_price,
  T0.description,
  T0.weight

FROM **FixtureVariable1** T0
WHERE T0.__id = any(@Ids)
  AND T0.sku IS NOT NULL
  AND (T0.base_price IS NOT NULL OR T0.ecom_price IS NOT NULL)
  AND T0.description IS NOT NULL

-- fixture postgresql-da85fdf0960c2751b521
SELECT
  T0.id,
  T0.tenant_id,
  T0.location_id,
  T0.code,
  T0.account_id,
  T0.order_id,
  T0.order_code,
  T0.customer_id,
  T0.note,
  TO_TIMESTAMP(T0.created_on, 'fixture') AT TIME ZONE 'fixture' as hss_created_on,
  TO_TIMESTAMP(T0.modified_on, 'fixture') AT TIME ZONE 'fixture' as hss_modified_on,
  T0.status
FROM __hss_sapoomni_order_return T0
WHERE
  T0.created_on >= @created_on
ORDER BY id

-- fixture postgresql-dd47411c9dbb410d0d29
select to_char(to_timestamp(lastmodifieddate, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_at from **FixtureVariable1** _ where _.lastmodifieddate is not null and _.lastmodifieddate != '' order by _.lastmodifieddate desc limit 1;

-- fixture postgresql-e24aa23b61975362a29f
SELECT 
  s.__id as __from_id,
  s.__id,
  s.id,
  l.location,
  l.order_id,
  l.item,
  REPLACE(l.quantity, '-', '') as quantity_status,	
  case
    when (q.quantity::double precision >= REPLACE(l.quantity, '-', '')::double precision) and (i.sku is not null and s.status is distinct from 'fixture') then
      i.id
  end as __destination_id,
  i.sku,
  i.name,
  q.quantity
FROM __hss_netsuite_sales_order_status s
LEFT JOIN __hss_netsuite_sales_order_status_line l ON s.id = l.order_id 
LEFT JOIN __hss_netsuite_items i ON l.item = i.id AND i.is_inactive = 'fixture' AND i.__destination_id is distinct from '{}'
LEFT JOIN __hss_netsuite_items_quantity q ON i.sku = q.sku AND l.location = q.location_id   
WHERE i.sku is not null

-- fixture postgresql-e7bdae2155970365c71a
SELECT
  T0.__id as __from_id,
  T0.__id,
  T1.netsuite_location_id as __destination_id,
  T0.location_id,
  T1.netsuite_location_id, 
  T1.location_code
FROM **FixtureVariable1** T0
LEFT JOIN "**FixtureVariable2**" T1 on T0.location_id = T1.sapoomni_location_id

-- fixture postgresql-eca5fc55eeacce7fc5f0
SELECT
  T0.__id as __from_id,
  T0.__id,
  T1.netsuite_location_id as __destination_id,
  T1.netsuite_location_id as transferlocation,
  T2.netsuite_location_id as location,
  T0.total_quantity
FROM **FixtureVariable1** T0
LEFT JOIN "**FixtureVariable2**" T1 on T0.source_location_id = T1.sapoomni_location_id
LEFT JOIN "**FixtureVariable2**" T2 on T0.destination_location_id = T2.sapoomni_location_id

-- fixture postgresql-ecc6f31595cec31f1df1
select to_char(to_timestamp(lastmodifieddate, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_at from "**FixtureVariable1**" _ where _.lastmodifieddate is not null and _.lastmodifieddate != '' order by _.lastmodifieddate desc limit 1;

-- fixture postgresql-ef02fa3422ebffd0be2d
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sapoomni_customers _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-f0ce47f98e9ebc0225f3
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_at from __hss_netsuite_sales_order _ where _.updated_at is not null and _.updated_at != '' order by _.updated_at desc nulls last limit 1;

-- fixture postgresql-f83054fa0041f5a568ff
SELECT
  T0.id as id,
  T0.product_id,
  T0.sku,
  T0.hss_mo_ta_san_pham,
  T0.hss_thong_so_ky_thuat,
  T0.tags,
  T0.hss_anh_dai_dien,
  T0.hss_danh_sach_anh,
  T0.created_on,
  T0.modified_on,
  TO_TIMESTAMP(T0.created_on, 'fixture') AT TIME ZONE 'fixture' as hss_created_on,
  TO_TIMESTAMP(T0.modified_on, 'fixture') AT TIME ZONE 'fixture' as hss_modified_on
FROM **FixtureVariable1** T0
WHERE T0.id > '{{ fixture_value }}'
ORDER BY T0.id
LIMIT {{ fixture_value }}

-- fixture postgresql-f841d5a2e2f75cdbaed6
SELECT
  T0.id as variant_id,
  T0.product_id
FROM __hss_sapoomni_products_20230407 T0 WHERE T0.sku = @sku

