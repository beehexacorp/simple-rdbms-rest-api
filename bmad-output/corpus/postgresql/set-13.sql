-- fixture postgresql-0fe11b7517a3356f3b3f
select 
  o.__id as __from_id,
  o.id as order_id,
  p.*,
  l.price as line_item_price,
  l.quantity as line_item_ordered_quantity,
  p.product_name as line_item_name
from __hss_clover_to_bigcommerce_sales_order o
left join (
    select order_id, name, price, count(*) as quantity
    from "__hss_clover_sales_order_lines"
    group by order_id, name, price
) l on l.order_id = o.id
left join "__hss_bigcommerce_product_variants" p on p.variant_sku = l.name
where o.__id = @__id
order by o.__id desc

-- fixture postgresql-5e5ef072d3c9a8b2a207
select 
  o.__id as __from_id,
  o.id as order_id,
  p.*,
  l.price as line_item_price,
  l.quantity as line_item_ordered_quantity,
  p.product_name as line_item_name
from __hss_clover_to_bigcommerce_sales_order o
left join (
    select order_id, name, price, count(*) as quantity
    from "__hss_clover_sales_order_lines"
    group by order_id, name, price
) l on l.order_id = o.id
left join "__hss_bigcommerce_product_variants" p on p.variant_sku = l.name
where o.__id = any(@Ids)
order by o.__id desc

-- fixture postgresql-846c3c032bbcc0f5ba31
SELECT __hss_clover_sales_orders.*,
  __hss_clover_customers.first_name       AS customer_first_name,
  __hss_clover_customers.last_name        AS customer_last_name,
  __hss_clover_customers.address          AS customer_address,
  __hss_clover_customers.address_city     AS customer_address_city,
  __hss_clover_customers.address_country  AS customer_address_country,
  __hss_clover_customers.address_state    AS customer_address_state,
  __hss_clover_customers.address_zip      AS customer_address_zip,
  __hss_clover_customers.email_address    AS customer_email,
  __hss_clover_customers.phone_number     AS customer_phone_number
FROM __hss_clover_sales_orders
  LEFT JOIN __hss_clover_customers ON __hss_clover_customers.id = __hss_clover_sales_orders.customer_id 
WHERE __hss_clover_sales_orders.id > '{{ fixture_value }}'
ORDER BY __hss_clover_sales_orders.id
LIMIT {{ fixture_value }}

-- fixture postgresql-8a4311b8c72fe4cdc5da
select modified_time
from __hss_clover_sales_orders p
order by p.modified_time desc
limit 1;

-- fixture postgresql-b2ada2317315a8fe612d
select date_modified
from __hss_bigcommerce_product_variants p
where p.date_modified is not null
order by p.date_modified desc
limit 1;

-- fixture postgresql-e12765bfacad79687e3c
select customer_since
from __hss_clover_customers c
order by c.customer_since desc
limit 1;

