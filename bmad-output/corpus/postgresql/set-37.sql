-- fixture postgresql-02a12eb55e1388d6c5da
select p.updated_at 
from __hss_haravan_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-049a379cbccc057fea80
select c.__id as __from_id,
  c.__id as __id,
  c.__id as __source_id,
  p.phone_number as __destination_id,
  c.tel,
  p.phone_number 
from __hss_misa_amis_customers c 
left join invalid_phone_numbers p on c.tel = p.phone_number
where c.__id = any(@Ids)

-- fixture postgresql-0b5d51254b0782ea14a7
select c.__id as __from_id,
  c.__id as __id,
  c.__id as __source_id,
  p.phone_number as __destination_id,
  c.tel,
  p.phone_number 
from __hss_misa_amis_customers c 
left join invalid_phone_numbers p on c.tel = p.phone_number
where c.__id = @__id

-- fixture postgresql-1054e09e2d9e78157004
select s_order.__id as __from_id, 
  s_order.refid as __source_id,
  l.ref_detail_id as __destination_id,
  s_order.refno_finance,
  l.order_code
from __hss_misa_haravan_sa_voucher s_order
left join __hss_misa_haravan_sa_voucher_details l on s_order.refid = l.refid
where s_order.__id = @__id

-- fixture postgresql-149c61d9c8aaff39115a
select v.__id as __from_id,l.*
from __hss_misa_haravan_sa_voucher v
left join __hss_haravan_location l
on position(lower(l.amis_province) in lower(v.shipping_address)) > 0
  and position(lower(l.amis_district) in lower(v.shipping_address)) > 0
  and position(lower(l.amis_ward) in lower(v.shipping_address)) > 0
where v.__id = any(@Ids)

-- fixture postgresql-1d140f7a118854d25a91
select s.__id as __from_id,l.*
from __hss_misa_amis_customers s 
left join __hss_haravan_location l
on position(lower(l.amis_province) in lower(s.address)) > 0
  and position(lower(l.amis_district) in lower(s.address)) > 0
  and position(lower(l.amis_ward) in lower(s.address)) > 0
where s.__id = @__id

-- fixture postgresql-22031b0a0960919f3e87
select voucher.__id as __from_id, voucher.*
from __hss_misa_haravan_sa_voucher voucher 
left join __hss_misa_haravan_sa_voucher v on voucher.__id = v.__id
where voucher.__id = any(@Ids) and  voucher.outward_exported_status = '1'

-- fixture postgresql-28e7bd1e17abfebb26f4
select s.__id as __from_id, s.*
from __hss_sa_voucher_header s 
left join __hss_sa_voucher_header v on s.__id = v.__id
where s.__id = any(@Ids) and  to_date(s.refdate, 'fixture') > '2000-01-01'

-- fixture postgresql-524375e3856811bac687
select s_order.__id as __from_id, 
  s_order.refid as __source_id,
  l.ref_detail_id as __destination_id,
  s_order.refno_finance,
  l.order_code
from __hss_misa_haravan_sa_voucher s_order
left join __hss_misa_haravan_sa_voucher_details l on s_order.refid = l.refid
where s_order.__id = any(@Ids)

-- fixture postgresql-5999721ef50fbf28f692
SELECT 
  id 
FROM __hss_haravan_sales_orders
WHERE order_number = @order_number AND (__destination_id <> '{}' OR __destination_id IS NULL)
LIMIT 1;

-- fixture postgresql-5c16b8ffde7252c7bc86
select sales_order.__id as __from_id, 
       w.*
from __hss_misa_haravan_sa_voucher sales_order
left join __hss_misa_haravan_sa_voucher_details d on sales_order.refid = d.refid and d.__destination_id is distinct from '{}'
left join __hss_warehouse_mapping w on d.stock_code = w.amis_warehouse_code 
where sales_order.__id = @__id
order by w.haravan_warehouse_id

-- fixture postgresql-66384bcc1ce1d781846a
select s.__id as __from_id,l.*
from __hss_misa_amis_customers s 
left join __hss_haravan_location l
on position(lower(l.amis_province) in lower(s.address)) > 0
  and position(lower(l.amis_district) in lower(s.address)) > 0
  and position(lower(l.amis_ward) in lower(s.address)) > 0
where s.__id = any(@Ids)

-- fixture postgresql-79ea2c957b42896c728b
select voucher.__id as __from_id, voucher.*
from __hss_misa_haravan_sa_voucher voucher 
left join __hss_misa_haravan_sa_voucher v on voucher.__id = v.__id
where voucher.__id = @__id and  voucher.outward_exported_status = '1'

-- fixture postgresql-7e12c61ced396bf7939f
select modified_date
from __hss_sa_voucher_header p
order by p.modified_date desc
limit 1;

-- fixture postgresql-8226af80f590763fd35e
select 
  __destination_id as id
from __hss_misa_haravan_sa_voucher
where refno_finance = @order_number
limit 1;

-- fixture postgresql-897ed0fda59dbee8c9cd
SELECT o.__id as __from_id, l.order_id as __id, l.order_id as __destination_id FROM __hss_haravan_sales_orders o LEFT JOIN duplicate_orders l ON o.order_number = l.order_number

-- fixture postgresql-9b53c155bdc9e2424c9f
select o.__id as __from_id, 
       c.*
from "__hss_misa_haravan_sa_voucher"  o
left join "__hss_misa_amis_customers" c on  o.account_object_id = c.account_object_id
where o.__id = @__id

-- fixture postgresql-a032443ff799a8c708bb
SELECT voucher.__id AS __from_id,
  voucher.__id AS __id,
  voucher.__id AS __source_id,
  channel.amis_sales_channel AS __destination_id,
  voucher.custom_field4 AS amis_sales_channel,
  channel.haravan_sales_channel 
FROM __hss_misa_haravan_sa_voucher voucher 
LEFT JOIN __hss_sales_channel_mapping channel 
  ON LOWER(voucher.custom_field4)= LOWER(channel.amis_sales_channel)
WHERE voucher.__id = @__id

-- fixture postgresql-a494d79602516b3bc20b
select s.__id as __from_id, s.*
from __hss_sa_voucher_header s 
left join __hss_sa_voucher_header v on s.__id = v.__id
where s.__id = @__id and  to_date(s.refdate, 'fixture') > '2000-01-01'

-- fixture postgresql-a64a7a9c60c09ac7f638
select o.__id as __from_id, 
       c.*
from "__hss_misa_haravan_sa_voucher"  o
left join "__hss_misa_amis_customers" c on  o.account_object_id = c.account_object_id
where o.__id = any(@Ids)

-- fixture postgresql-cdd0bfabb7f05e9350e9
select created_date, modified_date
from __hsr_cust50_sales_orders_not_synced
order by created_date desc, modified_date desc
limit 1

-- fixture postgresql-b3597d6296fcc648984c
select  so.__id,
  so.__id as __from_id,
  l.__id as __source_id,
  case when ((mod(l.quantity::numeric, 1) = 0) and ((l.discount_amount::numeric) >= 0)) then v.id::text
    else '' end 
  as __destination_id,
  l.inventory_item_id,
  l.inventory_item_code,
  l.inventory_item_code,
  l.unit_id,
  l.quantity,
  l.stock_code,
  l.amount,
  l.discount_amount,
  l.vat_amount,
  v.id as variant_id,
  v.price as price_after_tax
from __hss_misa_haravan_sa_voucher so
left join __hss_misa_haravan_sa_voucher_details l on so.refid = l.refid and l.__destination_id is distinct from '{}'
left join __hss_haravan_product_variants v on v.sku = l.inventory_item_code and v.__destination_id is distinct from '{}'
where so.__id = any(@Ids)

-- fixture postgresql-bf42895297195e8eb96c
select o.__id as __from_id, 
       w.*
from __hss_sa_voucher_header o
left join __hss_misa_haravan_sa_voucher_details d on o.refid = d.refid
left join __hss_warehouse_mapping w on d.stock_code = w.amis_warehouse_code
where o.__id = @__id

-- fixture postgresql-c0a7035b4ca133b79b9d
select v.__id as __from_id,l.*
from __hss_misa_haravan_sa_voucher v 
left join __hss_haravan_location l
on position(lower(l.amis_province) in lower(v.shipping_address)) > 0
  and position(lower(l.amis_district) in lower(v.shipping_address)) > 0
  and position(lower(l.amis_ward) in lower(v.shipping_address)) > 0
where v.__id = @__id

-- fixture postgresql-c48170c8e67b4c34cf1a
select sales_order.__id as __from_id, 
       w.*
from __hss_misa_haravan_sa_voucher sales_order
left join __hss_misa_haravan_sa_voucher_details d on sales_order.refid = d.refid and d.__destination_id is distinct from '{}'
left join __hss_warehouse_mapping w on d.stock_code = w.amis_warehouse_code 
where sales_order.__id = any(@Ids)
order by w.haravan_warehouse_id

-- fixture postgresql-c4f32d1bd3cd45fae66c
select updated_at
from __hss_haravan_product_variants p
order by p.updated_at desc
limit 1;

-- fixture postgresql-c55f27dc72a3372d2734
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from __hss_misa_amis_customers p
order by p.modified_date desc
limit 1;

-- fixture postgresql-d45f66c6770cf370cc83
select o.__id as __from_id, 
       w.*
from __hss_sa_voucher_header o
left join __hss_misa_haravan_sa_voucher_details d on o.refid = d.refid
left join __hss_warehouse_mapping w on d.stock_code = w.amis_warehouse_code
where o.__id = any(@Ids)

-- fixture postgresql-d60326bbae0ab23be359
select
  voucher.refid,
  voucher.refno_finance,
  array_to_string(
    ARRAY[
      case when customer.__destination_id is null then concat('fixture', customer.account_object_code ,'fixture') end,
      case  when warehouse.voucher_warehouse is null then concat('fixture') end,
      case when MOD(vdetails.quantity::numeric, 1) > 0 and vdetails.inventory_item_code is not null then concat('fixture', vdetails.inventory_item_code, 'fixture') end,
      case when MOD(vdetails.quantity::numeric, 1) = 0 and (vdetails.quantity::numeric < 1) then concat('fixture', vdetails.inventory_item_code, 'fixture') end
    ],
    concat(CHR(13), CHR(10))
  ) as issues,
  voucher.account_object_code,
  voucher.account_object_name,
  warehouse.voucher_warehouse as warehouse,
  vdetails.ref_detail_id,
  vdetails.inventory_item_code,
  vdetails.quantity,
  voucher.created_date,
  voucher.modified_date
from __hss_misa_haravan_sa_voucher voucher
left join __hss_misa_amis_customers customer on voucher.account_object_id = customer.account_object_id
left join __hss_misa_haravan_sa_voucher_details vdetails on vdetails.refid = voucher.refid
left join (
    select d.refid, d.stock_code as voucher_warehouse, w.amis_warehouse_code
    from __hss_misa_haravan_sa_voucher_details d
    left join __hss_warehouse_mapping w on d.stock_code = w.amis_warehouse_code
) warehouse on warehouse.refid = voucher.refid
where
    voucher.__destination_id is null
  and warehouse.voucher_warehouse is not null and warehouse.amis_warehouse_code is not null
  and to_char(to_timestamp(voucher.modified_date,'fixture') at time zone 'fixture', 'fixture') > @modified_date 
  and to_char(to_timestamp(voucher.modified_date,'fixture') at time zone 'fixture', 'fixture') < @max_modified_date
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
order by voucher.created_date, voucher.modified_date, vdetails.quantity
limit @__limit;

-- fixture postgresql-e86af8ae9d6929f315e9
select  so.__id,
  so.__id as __from_id,
  l.__id as __source_id,
  case when ((mod(l.quantity::numeric, 1) = 0) and ((l.discount_amount::numeric) >= 0)) then v.id::text
    else '' end 
  as __destination_id,
  l.inventory_item_id,
  l.inventory_item_code,
  l.inventory_item_code,
  l.unit_id,
  l.quantity,
  l.stock_code,
  l.amount,
  l.discount_amount,
  l.vat_amount,
  v.id as variant_id,
  v.price as price_after_tax
from __hss_misa_haravan_sa_voucher so
left join __hss_misa_haravan_sa_voucher_details l on so.refid = l.refid and l.__destination_id is distinct from '{}'
left join __hss_haravan_product_variants v on v.sku = l.inventory_item_code and v.__destination_id is distinct from '{}'
where so.__id = @__id

-- fixture postgresql-e8c1e319e2efd5dbbda4
SELECT voucher.__id AS __from_id,
  voucher.__id AS __id,
  voucher.__id AS __source_id,
  channel.amis_sales_channel AS __destination_id,
  voucher.custom_field4 AS amis_sales_channel,
  channel.haravan_sales_channel 
FROM __hss_misa_haravan_sa_voucher voucher 
LEFT JOIN __hss_sales_channel_mapping channel 
  ON LOWER(voucher.custom_field4)= LOWER(channel.amis_sales_channel)
WHERE voucher.__id = any(@Ids)

