-- fixture postgresql-6ea69a8c6870d1712e31
select to_char(o.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from **FixtureVariable1** o
where o.updated_at is not null
order by o.updated_at desc
limit 1;

-- fixture postgresql-80c328795e9bf9ae8f45
select to_char(c.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from **FixtureVariable1** c
where c.updated_at is not null
order by c.updated_at desc
limit 1;

-- fixture postgresql-90a033d9a8d3b481d9c3
select to_char(c.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from __hss_magento_customers c
where c.updated_at is not null
order by c.updated_at desc
limit 1;

-- fixture postgresql-9db91fa4467563b3e178
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from __hss_magento_products p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-a59b6e48521bdd563484
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from **FixtureVariable1** p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-e341aba936311bd417fb
select to_char(o.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from __hss_magento_sales_orders o
where o.updated_at is not null
order by o.updated_at desc
limit 1;

