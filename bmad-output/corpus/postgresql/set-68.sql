-- fixture postgresql-1389b63a705ac6606746
select c.modified_on as modified_date
  from "__hss_sapo_v2_stock_transfers" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-13f28143b37b76d0f741
select
  to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from "__hss_sapo_v2_accounts"
where modified_on is not null and modified_on != ''
order by modified_on desc limit 1

-- fixture postgresql-3c493880029c0705a5ab
select c.modified_on as modified_date
  from "**FixtureVariable1**" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-4a558ea843c16cdce39e
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "__hss_sapo_v2_sales_orders" _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-7356e8dcb401e5948be3
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on
from "__hss_sapo_v2_order_sources" _
where _.modified_on is not null and _.modified_on != ''
order by _.modified_on desc
limit 1;

-- fixture postgresql-7f8c383d1a52315adbf7
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "__hss_sapo_v2_return_orders" _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-a6536e6e472a367de31d
select p.modified_on as date_modified
from "__hss_sapo_v2_products" p
where p.modified_on is not null
order by p.modified_on desc
limit 1;

-- fixture postgresql-a9abba09e6b196d5c334
select
  to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**"
where modified_on is not null and modified_on != ''
order by modified_on desc limit 1

-- fixture postgresql-aca615a6e02d146c3890
select to_char(to_timestamp(c.modified_on, 'fixture') - INTERVAL 'fixture', 'fixture')  as modified_date
  from "**FixtureVariable1**" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-adf1c04247ad0b01e29c
select p.modified_on as date_modified
from "**FixtureVariable1**" p
where p.modified_on is not null
order by p.modified_on desc
limit 1;

-- fixture postgresql-c2ee1ecba1d5b89e4470
select c.modified_on as modified_date
from "**FixtureVariable1**" c
where c.modified_on is not null
order by c.modified_on desc
limit 1;

-- fixture postgresql-c850e0e645d6587a1643
select to_char(to_timestamp(c.modified_on, 'fixture') - INTERVAL 'fixture', 'fixture')  as modified_date
  from "__hss_sapo_v2_suppliers" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-d711e4e934a775b5fcb6
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "__hss_sapo_v2_lots_dates" _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-f8aff06fbdcac110bc3f
select to_char(to_timestamp(c.modified_on, 'fixture') - INTERVAL 'fixture', 'fixture')  as modified_date
  from "__hss_sapo_v2_purchase_orders" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-fc30a8d412c52eee5ee1
select c.modified_on as modified_date
from "__hss_sapo_v2_customers" c
where c.modified_on is not null
order by c.modified_on desc
limit 1;

