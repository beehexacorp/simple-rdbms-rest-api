-- fixture postgresql-174f713481405f345114
select __updated_at
from __hss_msdynamicsfo_products p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-951d4f877f61580ebf4d
select  
  o.__id as __from_id,
  o.__id,
  o.__source_id,
  o.item_number,
  o.inventory_warehouse_id as __destination_id,
  t.dynamic_fno_warehouse_id,
  t.magento_warehouse_id
from __hss_msdynamicsfo_product_stocks_v2 o
left join warehouse_mapping  t on o.inventory_warehouse_id = t.dynamic_fno_warehouse_id
where o.__id = any(@Ids) and t.dynamic_fno_warehouse_id is not null;

-- fixture postgresql-97ab19195571a467f020
select  
  o.__id as __from_id,
  o.__id,
  o.__source_id,
  o.item_number,
  o.inventory_warehouse_id as __destination_id,
  t.dynamic_fno_warehouse_id,
  t.magento_warehouse_id
from __hss_msdynamicsfo_product_stocks_v2 o
left join warehouse_mapping  t on o.inventory_warehouse_id = t.dynamic_fno_warehouse_id
where o.__id = @__id and t.dynamic_fno_warehouse_id is not null;

