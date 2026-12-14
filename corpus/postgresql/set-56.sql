-- fixture postgresql-05d42c0a02cb90949aee
SELECT
  _.version::BIGINT
FROM
  __hss_lsxs_inventory _
WHERE
  _.version IS NOT NULL AND _.version != ''
ORDER by
  _.version::BIGINT DESC
LIMIT
  1;

-- fixture postgresql-0e23f175719ad4b24321
SELECT
  _.version::BIGINT
FROM
  __hss_lsxs_sales_order _
WHERE
  _.version IS NOT NULL AND _.version != ''
ORDER by
  _.version::BIGINT DESC
LIMIT
  1;

-- fixture postgresql-326bbf8430a3eb839d20
SELECT
  _.version::BIGINT
FROM
  **FixtureVariable1** _
WHERE
  _.version IS NOT NULL AND _.version != ''
ORDER by
  _.version::BIGINT DESC
LIMIT
  1;

-- fixture postgresql-a370cc42932555dfb8a8
SELECT
  _.version::BIGINT
FROM
  __hss_lsxs_product _
WHERE
  _.version IS NOT NULL AND _.version != ''
ORDER by
  _.version::BIGINT DESC
LIMIT
  1;

-- fixture postgresql-a7f0c94d8628015de5ed
SELECT
  _.version::BIGINT
FROM
  __hss_lsxs_outlet _
WHERE
  _.version IS NOT NULL AND _.version != ''
ORDER by
  _.version::BIGINT DESC
LIMIT
  1;

-- fixture postgresql-cfbf0ac75deaff8a8998
SELECT
  _.version::BIGINT
FROM
  __hss_lsxs_customer _
WHERE
  _.version IS NOT NULL AND _.version != ''
ORDER by
  _.version::BIGINT DESC
LIMIT
  1;

