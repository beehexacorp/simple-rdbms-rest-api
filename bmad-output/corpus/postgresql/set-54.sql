-- fixture postgresql-935dfc1d2aca7c2b789f
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_anchanto_inventory_products p
order by p.updated_at desc
limit 1;

