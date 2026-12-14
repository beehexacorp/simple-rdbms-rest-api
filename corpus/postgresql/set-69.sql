-- fixture postgresql-036dd27eaf84d4f49967
select modified_date
from __hss_misaa_products
order by modified_date desc
limit 1;

-- fixture postgresql-116417e4471bc4e93851
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_misaamis_fe_invoice_headers p
order by p.modified_date desc
limit 1;

-- fixture postgresql-80b9c81770ae8408c064
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_misaamis_fe_sales_return_headers p
order by p.modified_date desc
limit 1;

-- fixture postgresql-93622d1b9499b88b7443
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from __hss_misaamis_fe_sales_voucher_headers p
order by p.modified_date desc
limit 1;

-- fixture postgresql-95e5cad86e2d308e4419
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from __hss_misaa_customers p
order by p.modified_date desc
limit 1;

-- fixture postgresql-a2953fe6aa51934ba40a
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from __hss_misaa_bank_accounts p
order by p.modified_date desc
limit 1;

-- fixture postgresql-a89b33eb70bfe9b5ebb1
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from __hss_misamis_fe_sales_order_headers p
order by p.modified_date desc
limit 1;

-- fixture postgresql-d6e7b89f1c6e34f70bcf
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from __hss_misaa_warehouses p
order by p.modified_date desc
limit 1;

