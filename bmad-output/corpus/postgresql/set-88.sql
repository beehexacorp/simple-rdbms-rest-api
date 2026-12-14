-- fixture postgresql-0339abc5ad065bd5b3db
select 
  s.__id as __from_id,
  s.__id,
  p.code as __destination_id,
  s.order_name,
  s.id,
  l.sku, l.title, l.quantity, l.price, l.product_tax_price,
  cast(l.quantity::numeric * l.price::numeric as varchar) as amount,
  t.sql_accounting_tax_code, t.sql_accounting_tax_rate
from "__hss_shopline_salesorder" s
left join "__hss_shopline_salesorderline" l on s.order_name = l.order_name
left join "__hss_sqlaccounting_stockitems" p on l.sku = p.code
left join "__hss_schema_tax_code_mapping" t on l.product_tax_rate = t.shopline_tax_rate

-- fixture postgresql-1b8723a8e760ed187a13
select to_char(to_timestamp(p.updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_shopline_customer p
order by p.updated_at desc
limit 1;

-- fixture postgresql-212b6fd1f5f2a09ec98a
select to_char(to_timestamp(p.product_updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at_min
from **FixtureVariable1** p
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-4e64f8980c3f2ffe2a27
select 
  s.__id as __from_id,
  s.__id,
  t.__destination_id,
  tt.sql_accounting_tax_code, tt.sql_accounting_tax_rate,
  t.code, t.company_name, t.address1, t.address2, t.agent, t.credit_term, t.currency_code
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.email = s.email
left join "**FixtureVariable3**" on tt on tt.sql_accounting_tax_code = t.tax

-- fixture postgresql-4eb23916be7b895f8c61
select to_char(to_timestamp(p.updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_shopline_salesorder p
order by p.updated_at desc
limit 1;

-- fixture postgresql-76705ed6c6c09f5d861e
select s.item_code, p.variant_inventory_item_id
from __hss_sqlaccounting_stockadjustmentdetails s
left join __hss_shopline_pushtopullinventory p on s.item_code = p.variant_sku
where s.item_code = @item_code and s.doc_no = @doc_no and s.location = @location
limit 1

-- fixture postgresql-82eb27103badc452d4ad
SELECT
  s.code, 
  i.inventory_item_id,
  i.location_id,
  p.variant_sku,
  p.product_id,
  i.available as shopline_qty,
  s.bals_qty as sql_accounting_qty,
  CASE
    WHEN s.__status = 0 and s.__destination_id is not null THEN 'fixture'
    ELSE 'fixture'
  END as sync_status,
  CASE
    	WHEN s.bals_qty::numeric - i.available::numeric = 0 THEN 'fixture'
    ELSE 'fixture'
  END as inventory_compare,
  (s.bals_qty::numeric - i.available::numeric)::varchar as inventory_discrepancy
FROM __hss_sqlaccounting_stockitems s
INNER JOIN __hss_shopline_pushtopullinventory p ON s.code = p.variant_sku
LEFT JOIN __hss_shopline_inventory i ON p.variant_inventory_item_id = i.inventory_item_id
WHERE
    s.__id > UUID(@__id) 
ORDER BY
  s.__id
LIMIT @__limit;

-- fixture postgresql-968b8a244fe6468e65b3
select 
  s.__id as __from_id,
  s.__id,
  p.code as __destination_id,
  s.order_name,
  s.id,
  l.sku, l.title, l.quantity, l.price, l.product_tax_price,
  cast(l.quantity::numeric * l.price::numeric as varchar) as amount,
  t.sql_accounting_tax_code, t.sql_accounting_tax_rate
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" l on s.order_name = l.order_name
left join "**FixtureVariable3**" p on l.sku = p.code
left join "**FixtureVariable4**" t on l.product_tax_rate = t.shopline_tax_rate

-- fixture postgresql-9fb2445e1eee7a2db99e
select to_char(to_timestamp(p.product_updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_shopline_products p
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-c26fe7fbc21e2b2ec99b
select to_char(to_timestamp(p.updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at_min
from **FixtureVariable1** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-edfbb89e631e197f7f42
select 
  s.__id as __from_id,
  s.__id,
  t.__destination_id,
  tt.sql_accounting_tax_code, tt.sql_accounting_tax_rate,
  t.code, t.company_name, t.address1, t.address2, t.agent, t.credit_term, t.currency_code
from "__hss_shopline_salesorder" s
left join "__hss_sqlaccounting_customer" t on t.email = s.email
left join "__hss_schema_tax_code_mapping" on tt on tt.sql_accounting_tax_code = t.tax

-- fixture postgresql-f5c0ddd2c4bee55c00b2
select 
  s.__id as __from_id,
  s.__id,
  t.shopline_location_id as __destination_id
from "__hss_sqlaccounting_stockadjustmentdetails" s
left join "__hss_schema_locations_mapping" t on t.sql_accounting_location_id = s.location

