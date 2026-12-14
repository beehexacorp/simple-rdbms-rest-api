-- fixture postgresql-035d52a9bb126048b99e
select to_char(p.updated_at::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_spl_so p
where p.updated_at <> ''
order by p.updated_at desc
limit 1;

-- fixture postgresql-66238e90a74dfbb426f1
SELECT customer_id, id,
  '{}' AS phone, '{}' AS first_name,
  '{}' AS last_name, '{}' AS company,
  '{}' AS address1, '{}' AS address2,
  '{}' AS city, '{}' AS province,
  '{}' AS province_code, '{}' AS zip,
  '{}' AS country, '{}' AS country_code,
  '{}' AS default_address
FROM **FixtureVariable1**
WHERE customer_id = @customer_id;

-- fixture postgresql-6c744b384c685190a020
SELECT customer_id, id,
  '{}' AS phone, '{}' AS first_name,
  '{}' AS last_name, '{}' AS company,
  '{}' AS address1, '{}' AS address2,
  '{}' AS city, '{}' AS province,
  '{}' AS province_code, '{}' AS zip,
  '{}' AS country, '{}' AS country_code,
  '{}' AS default_address
FROM __hss_spl_customer_addresses
WHERE customer_id = @customer_id;

-- fixture postgresql-96947a3bb6e654e93439
select to_char(p.product_updated_at::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spl_products p
where p.product_updated_at <> ''
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-9e4a1620f9419f68209a
select to_char(p.product_updated_at::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
where p.product_updated_at <> ''
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-ae661b4d7c758f989fbf
select to_char(p.updated_at::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at_min
from **FixtureVariable1** p
where p.updated_at <> ''
order by p.updated_at desc
limit 1;

-- fixture postgresql-c65b5bbe62035f78ccf8
select to_char(p.updated_at::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
where p.updated_at <> ''
order by p.updated_at desc
limit 1;

-- fixture postgresql-ce084e0637bbdd2ec4d0
select to_char(p.updated_at::timestamptz AT TIME ZONE 'fixture' - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spl_customers p
where p.updated_at <> ''
order by p.updated_at desc
limit 1;

