-- fixture postgresql-1f7d3c1329045e81cdda
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_mgt_salesorders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-4461a9e4cc96848a2004
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_mgt_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-aa3b71d18943f7ba0297
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_mgt_customers p
order by p.updated_at desc
limit 1;

