-- fixture postgresql-6c20960aae2badb1c0ff
UPDATE __hss_cust49_sku_with_price_must_not_sync  
SET __destination_id = item_number,
    __status = 0

-- fixture postgresql-0ed353846e2cb47b3765
UPDATE __hss_msdynamicsfo_products  
SET __status  = __status | 1
WHERE item_number = @item_number;

-- fixture postgresql-181ebc3bc100b111d991
select updated_at
from __hss_haravan_products_sales_price p
order by p.updated_at desc
limit 1

-- fixture postgresql-29a76cf26f21b33d6f7a
SELECT c.created_at as created_at 
FROM __hss_haravan_customers c
WHERE c.created_at is not null
ORDER BY c.created_at desc
LIMIT 1

-- fixture postgresql-397ad1e4c7376df2124e
SELECT
o.__id,
o.__id AS __from_id,
o.__source_id,
t.haravan_warehouse_id AS __destination_id,
t.dynamics_fo_warehouse_id,
t.operation_site_id
FROM __hss_haravan_sales_orders o
LEFT JOIN warehouses_mappings  t ON o.haravan_warehouse_id = t.haravan_warehouse_id
WHERE o.__id = @__id and t.haravan_warehouse_id IS NOT NULL

-- fixture postgresql-39a22d799167170a4d8d
SELECT to_char(to_timestamp(p.from_date, 'fixture') - INTERVAL 'fixture', 'fixture') as from_date
FROM __hss_msdynamicsfo_product_sales_price p
ORDER BY p.from_date desc
LIMIT 1

-- fixture postgresql-404bb26c0f13e5e65346
SELECT 
  product_stock.__id             AS __from_id,
  product_stock.__id             AS __id,
  product_stock.__destination_id AS __destination_id,
  product_stock.product_available_physical
FROM (
  SELECT
    fo_product.__id,
    fo_product.__destination_id,
    SUM(fo_stock.available_physical :: int) AS product_available_physical
  FROM __hss_msdynamicsfo_products  fo_product
    LEFT JOIN __hss_msdynamicsfo_product_stocks  fo_stock ON fo_product.item_number = fo_stock.item_number
    INNER JOIN warehouses_mappings warehouse ON warehouse.dynamics_fo_warehouse_id = fo_stock.inventory_warehouse_id
  GROUP BY fo_product."__id") AS product_stock
WHERE  product_stock.__id = any(@Ids)
AND product_stock.product_available_physical::numeric > 0

-- fixture postgresql-44805ca649e5eb3f9968
SELECT
o.__id,
o.__id AS __from_id,
t.__source_id,
t.__destination_id
FROM __hss_haravan_sales_orders o
INNER JOIN __hss_haravan_sales_orders  t ON o.__id = t.__id
WHERE o.__id = any(@Ids) AND t.assigned_location_id IS NOT NULL 
  AND t.carrier_status_code IN ('fixture', 'fixture', 'fixture', 'fixture')
  AND t.cancelled_status = 'fixture'

-- fixture postgresql-49645fcbf6bdd14d3e3a
SELECT record_id, item_number  
FROM "__hss_msdynamicsfo_product_sales_price"  
WHERE __destination_id = '{}'

-- fixture postgresql-4c680d22447ee0e8f999
SELECT 
  product_stock.__id             AS __from_id,
  product_stock.__id             AS __id,
  product_stock.__destination_id AS __destination_id,
  product_stock.product_available_physical
FROM (
  SELECT
    fo_product.__id,
    fo_product.__destination_id,
    SUM(fo_stock.available_physical :: int) AS product_available_physical
  FROM __hss_msdynamicsfo_products  fo_product
    LEFT JOIN __hss_msdynamicsfo_product_stocks  fo_stock ON fo_product.item_number = fo_stock.item_number
    INNER JOIN warehouses_mappings warehouse ON warehouse.dynamics_fo_warehouse_id = fo_stock.inventory_warehouse_id
  GROUP BY fo_product."__id") AS product_stock
WHERE  product_stock.__id = @__id
AND product_stock.product_available_physical::numeric > 0

-- fixture postgresql-4d7402b043ab9d6b2b7e
SELECT  
  COALESCE (SKUReport.haravan_sku, SKUReport.d365_sku) AS sku, 
  CASE  
    WHEN  SKUReport.haravan_sku IS NOT NULL THEN 'fixture' ELSE 'fixture' END AS is_exists_on_haravan,
  CASE  
    WHEN  SKUReport.d365_sku IS NOT NULL THEN 'fixture' ELSE 'fixture' END AS is_exists_on_d365
FROM 
((SELECT 
    __hss_haravan_product_variants.sku AS haravan_sku, 
    __hss_msdynamicsfo_products.item_number AS D365_sku
  FROM __hss_msdynamicsfo_products 
  LEFT JOIN __hss_haravan_product_variants ON __hss_haravan_product_variants.sku = __hss_msdynamicsfo_products.item_number 
  WHERE sku IS NULL AND item_number IS NOT NULL)
UNION
(SELECT 
    __hss_haravan_product_variants.sku AS haravan_sku, 
    __hss_msdynamicsfo_products.item_number AS amis_sku
  FROM __hss_haravan_product_variants 
  LEFT JOIN __hss_msdynamicsfo_products  ON __hss_haravan_product_variants.sku = __hss_msdynamicsfo_products.item_number 
  WHERE item_number IS NULL AND sku IS NOT NULL)) AS SKUReport

-- fixture postgresql-4ee6397988f9b4b8d5a6
UPDATE __hss_haravan_dynamics_warehouses  
SET __destination_id = dynamics_fo_warehouse_id,
    __status=0

-- fixture postgresql-5452c32d0faede2d9742
SELECT
o.__id,
o.__id AS __from_id,
t.__source_id,
t.__destination_id
FROM __hss_haravan_sales_orders o
INNER JOIN __hss_haravan_sales_orders  t ON o.__id = t.__id
WHERE o.__id = @__id AND t.assigned_location_id IS NOT NULL 
  AND t.carrier_status_code IN ('fixture', 'fixture', 'fixture', 'fixture')
  AND t.cancelled_status = 'fixture'

-- fixture postgresql-5e06bd63e83305131beb
SELECT
t.__id,
o.__id AS __from_id,
t.__destination_id
FROM __hss_haravan_customers o
INNER JOIN __hss_haravan_sales_orders  t ON o.id = t.customer_id
WHERE o.__id = any(@Ids)

-- fixture postgresql-6fbfcb71521e2a683e30
select
  __destination_id as id
from  __hss_msdynamicsfo_products 
where item_number = @item_number
and __status != 33 and  __destination_id is not null

-- fixture postgresql-84591dc00a264c5ef7bc
SELECT
o.__id,
o.__id AS __from_id,
o.__source_id,
t.haravan_warehouse_id AS __destination_id,
t.haravan_warehouse_id
FROM __hss_msdynamicsfo_product_stocks o
LEFT JOIN warehouses_mappings  t ON o.inventory_warehouse_id = t.dynamics_fo_warehouse_id
WHERE o.__id = @__id AND t.dynamics_fo_warehouse_id IS NOT NULL

-- fixture postgresql-a09bba6ad40cdeeffba2
SELECT
t.__id,
o.__id AS __from_id,
t.__destination_id
FROM __hss_haravan_customers o
INNER JOIN __hss_haravan_sales_orders  t ON o.id = t.customer_id
WHERE o.__id = @__id

-- fixture postgresql-a72852e1dfbf3b9d1fcb
SELECT i.sku
FROM __hss_msdynamicsfo_product_sales_price s
LEFT JOIN ignored_products i ON s.item_number = i.sku
WHERE s.item_number = @item_number

-- fixture postgresql-add34d670219e74bf2fc
SELECT  haravan_warehouse_id, 
        name, 
        address, 
        dynamics_fo_warehouse_id, 
        operation_site_id
FROM warehouses_mappings

-- fixture postgresql-b53f0c6700b289a80ad3
SELECT
  v.item_number,
  v.product_name ,
  v.product_number ,
  v.sales_price ,
  v.product_description ,
  v.product_type ,
  v.vendor ,
  v.category_code,
  sum(t.available_physical::int) as total_available_physical
FROM 
  __hss_msdynamicsfo_products v
  right join __hss_msdynamicsfo_product_stocks t on v.item_number = t.item_number
  right join warehouses_mappings o on o.dynamics_fo_warehouse_id = t.inventory_warehouse_id
GROUP BY
  v."__id",
  t.available_physical
HAVING
  sum(t.available_physical :: int) > 0

-- fixture postgresql-b563dc6b96877c013720
select updated_at
from __hss_haravan_products p
order by p.updated_at desc
limit 1

-- fixture postgresql-b58070418955774d9288
SELECT __updated_at
FROM __hss_msdynamicsfo_products p
ORDER BY p.__updated_at desc
LIMIT 1

-- fixture postgresql-b6f5d8d0e919ea332731
select updated_at
from __hss_haravan_sales_orders p
order by p.updated_at desc
limit 1

-- fixture postgresql-c9e8d97020367c4b29f8
SELECT i.sku
FROM __hss_haravan_products_sales_price s
LEFT JOIN ignored_products i ON s.sku = i.sku
WHERE s.sku = @sku

-- fixture postgresql-d059226af4b4a0df7c26
SELECT
o.__id,
o.__id AS __from_id,
o.__source_id,
t.haravan_warehouse_id AS __destination_id,
t.haravan_warehouse_id
FROM __hss_msdynamicsfo_product_stocks o
LEFT JOIN warehouses_mappings  t ON o.inventory_warehouse_id = t.dynamics_fo_warehouse_id
WHERE o.__id = any(@Ids) AND t.dynamics_fo_warehouse_id IS NOT NULL

-- fixture postgresql-d721affc578bda804373
SELECT to_char(to_timestamp(__updated_at / 1000), 'fixture')
FROM __hss_msdynamicsfo_product_stocks p
ORDER BY p.__updated_at desc
LIMIT 1

-- fixture postgresql-bb4865de938544d233b4
UPDATE __hss_cust49_sku_mismatch  
SET __destination_id = sku,
    __status = 0

-- fixture postgresql-dea06113472d6825bc72
select
  item_number AS sku,
  price
from  __hss_msdynamicsfo_product_sales_price 
where item_number = @sku
order by from_date desc

-- fixture postgresql-f538c08a005d42704f0e
SELECT
o.__id,
o.__id AS __from_id,
o.__source_id,
t.haravan_warehouse_id AS __destination_id,
t.dynamics_fo_warehouse_id,
t.operation_site_id
FROM __hss_haravan_sales_orders o
LEFT JOIN warehouses_mappings  t ON o.haravan_warehouse_id = t.haravan_warehouse_id
WHERE o.__id = any(@Ids) AND t.haravan_warehouse_id IS NOT NULL

