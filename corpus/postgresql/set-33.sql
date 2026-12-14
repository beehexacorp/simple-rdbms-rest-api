-- fixture postgresql-052a07b959be6b106146
select updated_at
from __hss_shopify_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-164d1c45e80b27bfc35a
select updated_at
from __hss_shopify_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-19dfe08d090e453c6d2f
select 
  t.price_book_name,
  t.price_book_price
from "**FixtureVariable1**" s
left join __hss_kv_product_tier_price t on s.id = t.id
where s.__id = @__id and t.price_book_name is not null and t.price_book_price is not null

-- fixture postgresql-1c09ac5c50fa9117ce5e
select to_char(to_timestamp(p.updated_at,'fixture'), 'fixture') as updated_at
from __hss_shopify_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-2516f691afa268201c9b
select s.hss_unique_id, s.ma_hang,
      s.nhom_a,
      s.nhom_b,
      k.price_book_name,
      k.price_book_price
from "__hss_ggsheet_product_tier_price" s
left join "__hss_kv_product_tier_price" k on s.hss_unique_id = k.id
where (k.price_book_name = 'fixture' and s.nhom_a::numeric != k.price_book_price::numeric)
    or (k.price_book_name = 'fixture' and s.nhom_b::numeric != k.price_book_price::numeric)

-- fixture postgresql-351a9177ca9315e8b9e1
select updated_at
from __hss_shopify_sales_order_refund_line_items p
order by p.updated_at desc
limit 1;

-- fixture postgresql-35991d3ef45d9ff5b977
select 
  s.__id as __from_id,
  t.__id,
  t.variant_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_sku = s.sku
where t.variant_inventory_item_id is not null
  and (t.__status & 2) = 0 
  and (s.__status & 2) = 0

-- fixture postgresql-3c37938c3e819607dd26
select 
  v.__id as __from_id, 
  v.__id,
  p.id as "__destination_id",
  p.id as product_id,
  p.sku,
  p."name",
  l.line_item_quantity as quantity,
  l.line_item_price as price,
  l.line_item_title as title,
  l.line_item_variant_id as variant_id,
  l.line_item_variant_title as variant_title,
  l.line_item_vendor as vendor,
  l.order_id,
  l.order_number
from __hss_shopify_sales_orders v
inner join __hss_shopify_sales_order_lines l on l.order_id = v.order_id
left join __hss_shopify_products sp on sp.variant_id = l.line_item_variant_id and sp.id = l.line_item_product_id 
left join "__hss_kiotviet_products" p on p.sku = sp.variant_sku
left join __hss_shopify_sales_order_refund_line_items rl on rl.order_id = v.order_id and rl.refund_line_item_line_item_id = l.line_item_id
where v.__id = @__id and rl.__id is null
order by v.__id

-- fixture postgresql-438894afd4c83c16182f
select 
  t.price_book_name,
  t.price_book_price
from "__hss_kv_product_base_price" s
left join __hss_kv_product_tier_price t on s.id = t.id
where s.__id = @__id and t.price_book_name is not null and t.price_book_price is not null

-- fixture postgresql-4c04153c68ddd9cd1d16
select 
  kc.id as __destination_id, 
  sc.customer_first_name as firstname, 
  sc.customer_last_name as lastname,
  sc.customer_email as email,
  sc.customer_id as id,
  sc.shipping_address_phone as shipping_address_phone,
  sc.shipping_address_address1,
  sc.shipping_address_address2,
  sc.shipping_address_city
from __hss_shopify_sales_order_customers sc
inner join __hss_shopify_sales_orders o on o.customer_id = sc.customer_id
left join __hss_kiotviet_customers kc on lower(kc.email) = lower(sc.customer_email) or regexp_replace(sc.shipping_address_phone, 'fixture', '') = regexp_replace(kc.contactnumber, 'fixture', '')
where o.order_id = '{{ fixture_value }}'
limit 1;

-- fixture postgresql-5114b1257cb9d12bdfac
select 
  v.__id as __from_id, 
  v.__id,
  p.id as "__destination_id",
  p.id as product_id,
  p.sku,
  p."name",
  l.line_item_quantity as quantity,
  l.line_item_price as price,
  l.line_item_title as title,
  l.line_item_variant_id as variant_id,
  l.line_item_variant_title as variant_title,
  l.line_item_vendor as vendor,
  l.order_id,
  l.order_number
from __hss_shopify_sales_orders v
inner join __hss_shopify_sales_order_lines l on l.order_id = v.order_id
left join __hss_shopify_products sp on sp.variant_id = l.line_item_variant_id and sp.id = l.line_item_product_id 
left join "__hss_kiotviet_products" p on p.sku = sp.variant_sku
left join __hss_shopify_sales_order_refund_line_items rl on rl.order_id = v.order_id and rl.refund_line_item_line_item_id = l.line_item_id
where v.__id = any(@Ids) and rl.__id is null
order by v.__id

-- fixture postgresql-51c6ad041030954fa88c
select ggsheet_name as table_name
from location_mapping
where branch_id = @branch_id
limit 1;

-- fixture postgresql-93d28e551f25d596f642
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_shopify_sales_order_refund_line_items p
order by p.updated_at desc
limit 1;

-- fixture postgresql-963b866c90a8b29cb110
SELECT 
  t.id                        AS shopify_product_id
FROM **FixtureVariable1** s
JOIN "**FixtureVariable2**" t on s.sku = t.variant_sku 
where s.__id = @__id and (t.__status & 2) = 0

-- fixture postgresql-b67b84a2e48148f889fd
select 
  v.__id as __from_id,
  q.__id,
  q.__destination_id as __destination_id
from __hss_kv_product_info_all v
left join __hss_kv_2_hss_product_info_all q on v.id = q.id

-- fixture postgresql-b795754669fb312077e2
select 
  p.__id as __from_id,
  t.__id,
  t.__source_id,
  t.__source_id as __destination_id
from __hss_kiotviet_products p
join "__hss_shopify_products" t on p.sku = t.variant_sku

-- fixture postgresql-c35ce8175ed4c3c0c1dd
SELECT 
  t.id                        AS shopify_product_id
FROM __hss_kiotviet_products_stock s
JOIN "__hss_shopify_products" t on s.sku = t.variant_sku 
where s.__id = @__id and (t.__status & 2) = 0

-- fixture postgresql-da026a8284a2a03c37a3
select 
  s.__id as __from_id,
  t.__id,
  t.variant_id as __destination_id
from "__hss_kiotviet_products_stock" s
left join "__hss_shopify_products" t on t.variant_sku = s.sku
where t.variant_inventory_item_id is not null
  and (t.__status & 2) = 0 
  and (s.__status & 2) = 0

-- fixture postgresql-dac0e112a3e73b7b7afe
select 
  k.type, 
  k.is_reward_point, 
  k.product_formulas,
  p.code as master_product_code,
  m.code as master_unit_code
from __hss_kv_product_info_all v
left join __hss_kv_2_hss_product_info_all q on v.id = q.id
left join __hss_kv_product_all_detail_readonly k on q.id = k.id
left join __hss_kv_product_info_all p on k.master_product_id = p.id
left join __hss_kv_product_info_all m on k.master_unit_id = m.id
where v.__id = @__id
group by 
  k.type, 
  k.is_reward_point, 
  k.product_formulas,
  p.code,
  m.code

-- fixture postgresql-fcf844c0fe6ec78a4504
SELECT 'fixture' AS id

