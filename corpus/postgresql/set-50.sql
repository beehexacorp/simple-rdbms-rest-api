-- fixture postgresql-06383a6c8fd087e6b331
select to_char(p.product_updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spl_products p
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-0ff6fd94edc3c096bec2
select to_char(p.product_updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-26d25f6fbb84129df5e8
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_spl_so p
order by p.updated_at desc
limit 1;

-- fixture postgresql-8ef627521dbc99328302
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spl_customers p
order by p.updated_at desc
limit 1;

