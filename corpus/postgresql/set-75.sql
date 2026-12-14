-- fixture postgresql-1b5327e67d1c739c1319
select to_char(p.updated_date_utc::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_xero_items p
where p.updated_date_utc is not null and p.updated_date_utc <> ''
order by p.updated_date_utc::timestamptz desc
limit 1;

-- fixture postgresql-78d0bf630b8088fd9041
select to_char(p.updated_date_utc::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_xero_accounts p
where p.updated_date_utc is not null and p.updated_date_utc <> ''
order by p.updated_date_utc::timestamptz desc
limit 1;

-- fixture postgresql-9ab95d8ffaf257988b62
select to_char(p.updated_date_utc::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_xero_invoices p
where p.updated_date_utc is not null and p.updated_date_utc <> ''
order by p.updated_date_utc::timestamptz desc
limit 1;

-- fixture postgresql-a9998ac6f02c1c77dafc
select to_char(p.updated_date_utc::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
where p.updated_date_utc is not null and p.updated_date_utc <> ''
order by p.updated_date_utc::timestamptz desc
limit 1;

-- fixture postgresql-b3ce1967c7e831709326
select to_char(p.updated_date_utc::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_xero_contacts p
where p.updated_date_utc is not null and p.updated_date_utc <> ''
order by p.updated_date_utc::timestamptz desc
limit 1;

-- fixture postgresql-e94e9b357ad003d45638
select to_char(p.updated_date_utc::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_xero_payments p
where p.updated_date_utc is not null and p.updated_date_utc <> ''
order by p.updated_date_utc::timestamptz desc
limit 1;

