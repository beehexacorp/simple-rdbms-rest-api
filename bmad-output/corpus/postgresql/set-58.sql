-- fixture postgresql-03a7161b97c734c569fe
select to_char(to_timestamp(p.last_modified_date_time,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_customer p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-05086b91b88dfcd45028
select to_char(to_timestamp(p.last_modified_date_time,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-181cdf6efed2ba6152b3
select to_char(to_timestamp(p.modified_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.modified_at desc
limit 1;

-- fixture postgresql-6b9f0f86682fcd99a426
SELECT value AS company_id
FROM "**FixtureVariable1**"
WHERE key = 'fixture'
AND area = 'fixture'
AND __status & (2|4) = 0;

-- fixture postgresql-9cf09e14eb5d2b20dcac
SELECT value AS company_id
FROM "__hsr_profile_settings"
WHERE key = 'fixture'
AND area = 'fixture'
AND __status & (2|4) = 0;

-- fixture postgresql-a56f8750465ac99a0426
SELECT value AS company_id
FROM "__hsr_profile_settings"
WHERE key = 'fixture'
AND area = 'fixture'
AND __status & (2|4) = 0

-- fixture postgresql-aa90d6ccbcaa129da9cf
SELECT value AS company_id
FROM "**FixtureVariable1**"
WHERE key = 'fixture'
AND area = 'fixture'
AND __status & (2|4) = 0

-- fixture postgresql-aedc256bc0caabc07ea0
select to_char(to_timestamp(p.modified_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_inventory p
order by p.modified_at desc
limit 1;

-- fixture postgresql-ebc9a3b693336fa12534
select to_char(to_timestamp(p.last_modified_date_time,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_msdbc_regions p
order by p.last_modified_date_time desc
limit 1;

