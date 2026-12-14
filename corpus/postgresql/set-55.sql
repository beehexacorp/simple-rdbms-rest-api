-- fixture postgresql-090590dd9bcbb8763990
SELECT
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(key) = 'fixture'
    THEN NULLIF(value, '') END),
    'fixture') AS namespace,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    THEN NULLIF(key, '') END),
    'fixture') AS metaobject_type,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(note) = 'fixture'
    THEN key END),
    'fixture') AS tracking_number_field,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(note) = 'fixture'
    THEN key END),
    'fixture') AS delivery_status_field,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(note) = 'fixture'
    THEN key END),
    'fixture') AS delivery_updated_at_field,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(note) = 'fixture'
    THEN key END),
    'fixture') AS delivery_carrier_field
FROM "**FixtureVariable1**"
WHERE (__status & 2) = 0;

-- fixture postgresql-0d4777e51e41fc71fff6
select
  s.__id as __from_id,
  m.__id,
  m.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" m
  on (m.__status & 2) = 0

-- fixture postgresql-2a9418b30f9dbaf75770
SELECT __id
FROM **FixtureVariable1**
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable2**
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-2b435a78a97af03f2025
SELECT
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    THEN NULLIF(key, '') END),
    'fixture') AS metaobject_key,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    THEN NULLIF(value, '') END),
    'fixture') AS metaobject_name
FROM "**FixtureVariable1**"
WHERE (__status & 2) = 0;
SELECT 'fixture' AS has_next_page;

-- fixture postgresql-4afeb3c54574fb4b2ec8
select
  s.__id as __from_id,
  h.__id,
  h.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
  on t.tracking_number = s.label_id
 and t.__status & 2 = 0
left join "**FixtureVariable3**" h
  on h.id = t.order_id
 and h.__status & 2 = 0

-- fixture postgresql-750457ea366344109083
select
  t.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "**FixtureVariable1**" t
left join "**FixtureVariable2**" s
  on UPPER(s.area) = 'fixture'
 and UPPER(TRIM(s.value)) = UPPER(TRIM(t.tracking_company))
 and (s.__status & 2) = 0

-- fixture postgresql-761d74d9de9585a75f2d
SELECT __id
FROM **FixtureVariable1**
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable2**
WHERE __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-96bb06de508a176dc408
SELECT
  m.key AS metafield_key,
  m.value AS metafield_name
FROM "**FixtureVariable1**" m
WHERE (m.__status & 2) = 0
  AND UPPER(m.area) = 'fixture'

-- fixture postgresql-b42278176dee19f81e67
SELECT
  h.id AS order_id,
  h.admin_graphql_api_id AS order_admin_graphql_api_id,
  h.name AS order_name
FROM "**FixtureVariable1**" d
LEFT JOIN "**FixtureVariable2**" t
  ON t.tracking_number = d.label_id 
  and t.__status & 2 = 0
LEFT JOIN "**FixtureVariable3**" h
  on t.order_id = h.id
WHERE (h.__status & 2) = 0
  AND d.__id = @__id
LIMIT 1

-- fixture postgresql-d361cf098e8e312a4b3f
SELECT TO_CHAR((LEAST(COALESCE(updated_at::timestamptz, '**FixtureVariable1**'::timestamptz), @last_pull_time::timestamptz)), 'fixture') AS updated_at
from **FixtureVariable2** o
order by o.updated_at desc
limit 1;

-- fixture postgresql-fbb7a0e1d59696bc85bf
SELECT
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(key) = 'fixture'
    THEN NULLIF(value, '') END),
    'fixture') AS namespace
FROM "**FixtureVariable1**"
WHERE (__status & 2) = 0;
SELECT
  lower(key) AS field_key,
  COALESCE(NULLIF(value, ''), key) AS field_name
FROM "**FixtureVariable1**"
WHERE (__status & 2) = 0
  AND UPPER(area) = 'fixture'
  AND UPPER(key) <> 'fixture'
  AND NULLIF(key, '') IS NOT NULL
ORDER BY key;

