-- fixture postgresql-07ffb789820b26f063d0
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_spf_customers p
order by p.updated_at desc
limit 1;

-- fixture postgresql-1e8a4999993c1e8ddb1b
select value as order_history_date
from **FixtureVariable1** p
where area = 'fixture' and key = 'fixture'
limit 1;

-- fixture postgresql-2c2aba9a7f2cff09f978
update __hss_profile_settings p
set value = @current_ts
where
  area = 'fixture'
  and key = 'fixture'
returning value as last_pull_time

-- fixture postgresql-362b054ffcd9d21ab1ae
select modified_date
from __hss_misa_sales_order_headers p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-43e93b6aab11686704b1
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
FROM "__hss_spf_locations" p
ORDER BY p.updated_at DESC
LIMIT 1;

-- fixture postgresql-44ee366cdc67157eff3f
select (
    extract(epoch from (p.updated_at::timestamptz)) * 1000
  )::bigint  as updated_at
from __hss_spf_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-63213ba868418ec4010a
select value as last_pull_time
from __hss_profile_settings p
where area = 'fixture' and key = 'fixture'
limit 1;

-- fixture postgresql-9de4aa1785acf5d01d73
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
FROM "**FixtureVariable1**" p
ORDER BY p.updated_at DESC
LIMIT 1;

-- fixture postgresql-b85539b46ad9fab1a017
select value as api_version
from **FixtureVariable1** p
where area = 'fixture' and key = 'fixture'
limit 1;

-- fixture postgresql-b8bdef9b163f706655dc
select (
    extract(epoch from (p.updated_at::timestamptz)) * 1000
  )::bigint  as updated_at
from **FixtureVariable1** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-bc6a0ad31eec632bc460
select to_char(
    p.updated_at::timestamptz - interval 'fixture',
    'fixture'
  ) as updated_at
from **FixtureVariable1** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-c9f8a16a869c85600713
select value as order_history_date
from __hss_profile_settings p
where area = 'fixture' and key = 'fixture'
limit 1;

-- fixture postgresql-cfc68744670ea0f6b769
update **FixtureVariable1** p
set value = @current_ts
where
  area = 'fixture'
  and key = 'fixture'
returning value as last_pull_time

-- fixture postgresql-d8dcea7a658a890f4416
select value as last_pull_time
from **FixtureVariable1** p
where area = 'fixture' and key = 'fixture'
limit 1;

-- fixture postgresql-e1679223e5c080718639
select modified_date
from __hss_misa_products p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-e4111f1048ae046f89f0
select value as api_version
from __hss_profile_settings p
where area = 'fixture' and key = 'fixture'
limit 1;

-- fixture postgresql-ff986d4582d4e9481ed8
select to_char(
    p.updated_at::timestamptz - interval 'fixture',
    'fixture'
  ) as updated_at
from __hss_spf_so_fulfillment_orders p
order by p.updated_at desc
limit 1;

