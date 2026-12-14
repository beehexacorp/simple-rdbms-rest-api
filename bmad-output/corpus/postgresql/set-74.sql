-- fixture postgresql-8e2c937d0451b0c383a3
select to_char(p.product_updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_spl_products p
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-9153cc4791b5afb48593
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_spl_customers p
order by p.updated_at desc
limit 1;

