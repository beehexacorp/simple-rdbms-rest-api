-- fixture postgresql-29addc4c5c6f4f18dc45
select p.updated_at as updated_at
from __hss_haravan_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-29c33211b0cf1b96f871
select 
  vnpt_invoice_payment_method
from __hss_schema_payment_method
where haravan_payment_method = @payment_method
limit 1;

-- fixture postgresql-85c3cf18d96037a0a057
select o.__id as __from_id, l.*, p.body_plain
from __hss_haravan_sales_order_lines l
left join __hss_haravan_sales_orders o on l.order_id = o.id
left join __hss_haravan_products p on l.product_id = p.id
where o.__id = @__id

-- fixture postgresql-df1d2455b9425066fa7c
select 
o.__id as __from_id, 
l.*, 
p.body_plain
from __hss_haravan_sales_order_lines l
left join __hss_haravan_sales_orders o on l.order_id = o.id
left join __hss_haravan_products p on l.product_id = p.id
where o.__id = any(@Ids)

-- fixture postgresql-e9a629e35a5738a992a7
select p.updated_at as updated_at
from __hss_haravan_sales_orders p
order by p.updated_at desc
limit 1;

