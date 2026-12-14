-- fixture postgresql-00d5a6b1e7b51c907325
select  distinct v.__id as __from_id, t.__id, t.__destination_id, t.value
from __hss_sapo_variants v
  left join __hss_sapo_variant_prices t on v.id = t.variant_id
where v.__id = any(@Ids) and t.price_list_id ='1'

-- fixture postgresql-229a75b4beac4422e387
select 
  o.__id as __from_id, 
  p.*,
  l.quantity,
  l.price as line_item_price,
  l.tax_rate,
  l.tax_amount,
  l.discount_rate,
  l.discount_amount
from __hss_sapo_sales_orders o
join __hss_sapo_line_items l on o.id = l.order_id
left join __hss_one_office_products p on l.sku = p.code 
where o.__id = @__id

-- fixture postgresql-241336b497d653b3d90c
select 
  one_office_fountain_head
from __hss_schema_source_mapping
where sapo_source_id = @source_id
limit 1;

-- fixture postgresql-269eb5aa96da9ca535a1
select 
  hou.id as one_office_employee_id
from  __hss_1office_user hou
join  __hss_schema_mapping_employee hsme on hsme.oneoffice_user_name = hou.user_name 
join __hss_sapoomni_account hsa on hsme.sapo_phone_number = hsa.mobile
where hsa.id = @assignee_id
limit 1;

-- fixture postgresql-27990c67f84fd80af3d0
select 
  i.__id as  __from_id,
  i.__id,
  i.variant_id as __destination_id
from __hss_sapo_variant_inventories i 
where i.on_hand::numeric > 0

-- fixture postgresql-3b7619660d9213d8655a
select c.modified_on as modified_date 
from __hss_sapo_customers c
where c.modified_on is not null
order by c.modified_on desc
limit 1;

-- fixture postgresql-400fb50075d0076a4a39
select 
  hou.full_name as one_office_employee_name
from  __hss_1office_user hou
join  __hss_schema_mapping_employee hsme on hsme.oneoffice_user_name = hou.user_name 
join __hss_sapoomni_account hsa on hsme.sapo_phone_number = hsa.mobile
where hsa.id = @assignee_id
limit 1;

-- fixture postgresql-404cccf7f2144c799f23
update __hss_sapo_customers
set __status = __status | 1
where  assignee_id = @id

-- fixture postgresql-43084b869dce8a932700
select 
  ac.__id   as __from_id,
  ac.__id,
  se.sapo_user_name  as __destination_id 
from  __hss_sapoomni_account ac 
join  __hss_schema_employee_must_resync se on ac.mobile = se.sapo_user_phone_number

-- fixture postgresql-47b451c6f2851638c809
select 
  vi.available            as sapo_available,
  v.id                    as sapo_variant_id,
  v.product_id            as sapo_product_id, 
  v.name                  as sapo_product_name,
  v.sku                   as sapo_sku 
from 
  __hss_sapo_variant_inventories vi 
join __hss_sapo_variants v on vi.variant_id = v.id
where vi.available::numeric < 1
limit @__limit

-- fixture postgresql-482b28ddd1284d941226
select 
  s.__id    as __from_id,
  s.__id,
  t.oneoffice_personnel_code  as __destination_id
from "__hss_sapoomni_account" s
join __hss_schema_mapping_employee t on t.sapo_phone_number = s.mobile

-- fixture postgresql-5da312a69225de0707db
select 
  to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_sapo_sales_orders
where modified_on is not null and modified_on != '' 
order by modified_on desc limit 1

-- fixture postgresql-6141dfde89803322e104
select 
  so.code                     as sapo_order_code,
  so.modified_on              as order_modified_date,
  so.__pushed_notes           as message,
  c.name                      as customer_name,
  s.sapo_source_name          as sapo_source_name,
  so.phone_number             as phone,
  so.channel                  as sapo_channel
from  __hss_sapo_sales_orders so 
join __hss_schema_source_mapping s on s.sapo_source_id = so.source_id
join __hss_sapo_customers c on so.customer_id = c.id
where so.__pushed_notes is not null 
limit @__limit

-- fixture postgresql-68563750d58d0da17d08
select 
  svi.__id as __from_id, 
  svi.available,
  svi.on_hand,
  sv.*,
  oi.id as inventory_item_id
from __hss_sapo_variant_inventories svi
left join __hss_sapo_variants sv on svi.variant_id = sv.id
left join  __hss_one_office_inventories oi on oi.code = sv.sku
order by oi.__CREATED_AT desc

-- fixture postgresql-6d9e71b7b91bc3b92c1b
select oneoffice_personnel_code from __hss_schema_mapping_employee where sapo_phone_number = @phone_number

-- fixture postgresql-727bf53b2d1b9fbc4bb7
select  distinct v.__id as __from_id, t.__id, t.__destination_id, t.value
from __hss_sapo_variants v
  left join __hss_sapo_variant_prices t on v.id = t.variant_id
where v.__id = @__id and t.price_list_id ='1'

-- fixture postgresql-766ee46a6f440b3441ba
SELECT 
  oc.code                                     as code,
  sc.sex                               as sapo_gender,
  oc.gender                        as _1office_gender,
  sc.id                           as sapo_customer_id,
  oc.id                       as _1office_customer_id, 
  oc.type                            as _1office_type, 
  oc.name                            as _1office_name,
  sc.name                                as sapo_name,
  sc.email                              as sapo_email, 
  oc.emails                         as _1office_email,
  sc.phone_number                       as sapo_phone, 
  oc.phones                         as _1office_phone,
  sc.dob                             as sapo_birthday, 
  oc.birthday                    as _1office_birthday, 
  a.city                                 as sapo_city,
  oc.state_id                        as _1office_city,
  oc.fountain_head_id           as _1office_source_id,
  source.sapo_source_name     as  sapo_mapping_source,
  a.address1                          as sapo_address,
  a.ward                                 as sapo_ward,
  a.district                         as sapo_district,
  oc.address                      as _1office_address,
  e.one_office_employee_name  as sapo_mapping_care_id,
  oc.care_id                      as _1office_care_id,
  oc.date_created            as _1office_created_date,
  sc.created_on                  as sapo_created_date               
FROM __hss_one_office_customers oc
LEFT JOIN __hss_sapo_customers sc ON oc.code = sc.code
LEFT JOIN __hss_schema_employee e on sc.assignee_id = e.sapo_employee_id
RIGHT JOIN  __hss_sapo_customer_address as a on a.customer_id = sc.id
RIGHT JOIN (
  SELECT so.id as order_id, sc.id as customer_id, sm.sapo_source_name 
  FROM __hss_sapo_customers sc
  INNER JOIN __hss_sapo_sales_orders so ON sc.id = so.customer_id
  INNER JOIN __hss_schema_source_mapping sm ON so.source_id = sm.sapo_source_id
  ORDER BY so.id DESC) AS source ON source.customer_id = sc.id
WHERE oc.address IS NOT NULL 
AND oc.id > '{{ fixture_value }}' 
ORDER BY oc.id
LIMIT {{ fixture_value }}

-- fixture postgresql-7f2208721ec47e5afbb6
select 
    o.__id        as __from_id, 
    l.__id,
    i.code        as __destination_id
    from __hss_sapo_sales_orders o
    join __hss_sapo_line_items l on o.id = l.order_id
    left join __hss_one_office_products p on l.sku = p.code 
    join __hss_one_office_inventories i on p.code = i.code
    and replace(i.amount, ',','')::numeric >= l.quantity::numeric and replace(i.amount, ',','')::numeric > 0

-- fixture postgresql-a8587e313a4a1953e266
select 
  s.__id    as __from_id,
  s.__id,
  t.oneoffice_personnel_code  as __destination_id
from "**FixtureVariable1**" s
join __hss_schema_mapping_employee t on t.sapo_phone_number = s.mobile

-- fixture postgresql-ac5edb52eb0cba25b59a
select 
  to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** 
where modified_on is not null and modified_on != '' 
order by modified_on desc limit 1

-- fixture postgresql-ad1ecc188bccb077f0a5
select 
  o.__id as __from_id, 
  p.*,
  l.quantity,
  l.price as line_item_price,
  l.tax_rate,
  l.tax_amount,
  l.discount_rate,
  l.discount_amount
from __hss_sapo_sales_orders o
join __hss_sapo_line_items l on o.id = l.order_id
left join __hss_one_office_products p on l.sku = p.code 
where o.__id = any(@Ids)

-- fixture postgresql-b0154c8599d31f1ceedf
select  distinct v.__id as __from_id, t.__id, t.__destination_id, t.value
from __hss_sapo_variants v
  left join __hss_sapo_variant_prices t on v.id = t.variant_id
where v.__id = any(@Ids) and t.price_list_id ='1'
or v.__id = any(@Ids) and t.price_list_id ='1'

-- fixture postgresql-d4fc8024d040870acf65
select 
  hou.full_name
from  __hss_1office_user hou
join  __hss_schema_mapping_employee hsme on hsme.oneoffice_user_name = hou.user_name 
join __hss_sapoomni_account hsa on hsme.sapo_phone_number = hsa.mobile
where hsa.id = @assignee_id
limit 1;

-- fixture postgresql-d5e7a1c05e6aae0bfeae
select 
  to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_sapoomni_account 
where modified_on is not null and modified_on != '' 
order by modified_on desc limit 1

-- fixture postgresql-dd83f79ae227d5138764
select p.modified_on as last_modified
from __hss_sapo_products p
order by p.modified_on desc
limit 1;

-- fixture postgresql-e7cfe7864e8bd8ae2752
select 
  one_office_inventory
from __hss_schema_channel
where sapo_process_status_id = @process_status_id
limit 1;

-- fixture postgresql-fa56fe9be77c8ca50402
select  distinct v.__id as __from_id, t.__id, t.__destination_id, t.value
from __hss_sapo_variants v
  left join __hss_sapo_variant_prices t on v.id = t.variant_id
where v.__id = @__id and t.price_list_id ='1'
or v.__id = @__id and t.price_list_id ='1'

-- fixture postgresql-fbdb846f5b63bd554f49
update __hss_sapo_sales_orders
set __status = __status | 1
where  assignee_id = @id

