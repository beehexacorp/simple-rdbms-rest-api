-- fixture postgresql-0bd018458ef12ed14608
select id, @last_pull_time as last_pull
from **FixtureVariable1**
where (__status & 2) != 2

-- fixture postgresql-0dd1f3aaeab08408d1b6
select coalesce(max(nullif(source_updated_at, '')::int8), 0)::text as cursor
from "**FixtureVariable1**"
where (__status & (2|4)) = 0

-- fixture postgresql-10fd7b2a5ba0b6c0f6d9
WITH ratios AS (
  SELECT
    _.__id                       AS id,
    _.event_name,
    _.strategy,
    _.metric_id,
    _.facet,
    _.state,
    _.threshold::numeric         AS fire_at,
    _.rearm_threshold::numeric   AS rearm_at,
    (SELECT m.total FROM __hx_metrics_summary m
      WHERE m.metric_id = _.metric_id::uuid
        AND m.facet_key = _.facet)                       AS bad,
    (SELECT sum(m.total) FROM __hx_metrics_summary m
      WHERE m.metric_id = _.metric_id::uuid)             AS denom
  FROM "**FixtureVariable1**" _
  WHERE _.__status & (2|4) = 0
    AND _.rule_type = 'fixture'
    AND _.strategy IN ('fixture', 'fixture')
    -- fixture
    AND _.metric_id ~ 'fixture'
    AND _.threshold ~ 'fixture'
    AND _.rearm_threshold ~ 'fixture'
),
-- fixture
-- fixture
rearmed AS (
  UPDATE "**FixtureVariable1**" t
  SET state = 'fixture'
  FROM ratios r
  WHERE t.__id = r.id
    AND r.state = 'fixture'
    AND r.denom > 0
    AND (r.bad / r.denom) < r.rearm_at
  RETURNING t.__id
)
-- fixture
UPDATE "**FixtureVariable1**" t
SET state = 'fixture'
FROM ratios r
WHERE t.__id = r.id
  AND r.state <> 'fixture'
  AND r.denom > 0
  AND (r.bad / r.denom) > r.fire_at
  AND NOT EXISTS (SELECT 1 FROM rearmed x WHERE x.__id = r.id)
RETURNING
  r.id, r.event_name, r.strategy, r.metric_id, r.facet,
  to_char(r.fire_at, 'fixture') AS threshold,
  to_char(timezone('fixture', now()), 'fixture') AS crossed_at;

-- fixture postgresql-424f4137792ee5d8dc33
select r.id        as id,
       b.last_pull as last_pull
from **FixtureVariable1** r
left join **FixtureVariable2** b
       on b.id = r.id
where (r.__status & 2) != 2

-- fixture postgresql-441283f8597c785b1331
SELECT to_char(p.modified_on::timestamptz, 'fixture') AS modified_on
FROM **FixtureVariable1** p
WHERE p.modified_on IS NOT NULL AND p.modified_on != ''
ORDER BY p.modified_on DESC
LIMIT 1;

-- fixture postgresql-443964a779c08e31df17
WITH rules AS (
  SELECT
    _.__id                                   AS id,
    _.event_name,
    _.strategy,
    btrim(_.cron)                            AS cron,
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    (NULLIF(_.last_sent_at, '')::timestamptz AT TIME ZONE 'fixture') AS last_sent
  FROM "**FixtureVariable1**" _
  WHERE _.__status & (2|4) = 0
    AND _.strategy IN ('fixture', 'fixture')
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    AND (_.rule_type IS NULL OR _.rule_type = '' OR _.rule_type = 'fixture')
    -- fixture
    -- fixture
    -- fixture
    AND btrim(_.cron) ~ 'fixture'
),
-- fixture
expanded AS MATERIALIZED (
  SELECT r.id, f.idx, v.n
  FROM rules r
  -- fixture
  -- fixture
  -- fixture
  CROSS JOIN LATERAL (VALUES
    (1, split_part(r.cron, ' ', 2), 0, 59),   -- fixture
    (2, split_part(r.cron, ' ', 3), 0, 23),   -- fixture
    (3, split_part(r.cron, ' ', 4), 1, 31),   -- fixture
    (4, split_part(r.cron, ' ', 5), 1, 12),   -- fixture
    (5, split_part(r.cron, ' ', 6), 1, 7)     -- fixture
  ) AS f(idx, spec, lo, hi)
  CROSS JOIN LATERAL unnest(string_to_array(f.spec, ',')) AS tok
  CROSS JOIN LATERAL (
    SELECT
      -- fixture
      -- fixture
      -- fixture
      CASE WHEN tok LIKE '*%' OR tok = 'fixture' THEN f.lo
           WHEN tok ~ 'fixture'           THEN split_part(split_part(tok, '/', 1), '-', 1)::int
           ELSE split_part(tok, '/', 1)::int END AS blo,
      CASE WHEN tok LIKE '*%' OR tok = 'fixture' THEN f.hi
           WHEN tok ~ 'fixture'           THEN split_part(split_part(tok, '/', 1), '-', 2)::int
           WHEN tok LIKE '%/%'             THEN f.hi
           ELSE split_part(tok, '/', 1)::int END AS bhi,
      GREATEST(COALESCE(NULLIF(split_part(tok, '/', 2), '')::int, 1), 1) AS stp
  ) b
  CROSS JOIN LATERAL generate_series(
    GREATEST(b.blo, f.lo), LEAST(b.bhi, f.hi), b.stp) AS v(n)
),
-- fixture
-- fixture
-- fixture
agg AS MATERIALIZED (
  SELECT
    id,
    array_agg(n) FILTER (WHERE idx = 1) AS mins,
    array_agg(n) FILTER (WHERE idx = 2) AS hours,
    array_agg(n) FILTER (WHERE idx = 3) AS doms,
    array_agg(n) FILTER (WHERE idx = 4) AS months,
    array_agg(n) FILTER (WHERE idx = 5) AS dows
  FROM expanded
  GROUP BY id
),
spec AS MATERIALIZED (
  SELECT
    r.*, a.mins, a.hours, a.doms, a.months, a.dows,
    split_part(r.cron, ' ', 4) IN ('*', 'fixture') AS dom_any,
    split_part(r.cron, ' ', 6) IN ('*', 'fixture') AS dow_any
  FROM rules r
  JOIN agg a ON a.id = r.id
)
SELECT
  s.id,
  s.event_name,
  s.strategy,
  to_char(max(ts), 'fixture') AS occurrence_at
FROM spec s
CROSS JOIN LATERAL generate_series(
  date_trunc('fixture', GREATEST(
    COALESCE(s.last_sent, timezone('fixture', now()) - interval 'fixture'),
    timezone('fixture', now()) - interval 'fixture')) + interval 'fixture',
  date_trunc('fixture', timezone('fixture', now())),
  interval 'fixture') AS ts
WHERE extract(minute from ts)::int = ANY(s.mins)
  AND extract(hour   from ts)::int = ANY(s.hours)
  AND extract(month  from ts)::int = ANY(s.months)
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  AND (
    (s.dom_any AND s.dow_any)
    OR (NOT s.dom_any AND extract(day from ts)::int = ANY(s.doms))
    OR (NOT s.dow_any AND (extract(dow from ts)::int + 1) = ANY(s.dows))
  )
GROUP BY s.id, s.event_name, s.strategy
-- fixture
-- fixture
-- fixture
ORDER BY occurrence_at
LIMIT 1;

-- fixture postgresql-6acb6babb7873df64914
WITH base AS (
  SELECT pv.product_id,
         pv.id AS variant_id,
         COALESCE(p.name, '')   AS title,
         COALESCE(pv.title, '') AS variant_title,
         (COALESCE(p.name, '') || ' ' || COALESCE(pv.title, '')) AS match_text
  FROM "**FixtureVariable1**" pv
  JOIN "**FixtureVariable2**" p
    ON p.product_id = pv.product_id AND (p.__status & (2|4)) = 0
  WHERE (pv.__status & (2|4)) = 0
    AND pv.id IS NOT NULL AND pv.id <> ''
    AND pv.product_id IS NOT NULL AND pv.product_id <> ''
),
guessed AS (
  SELECT b.product_id, b.variant_id, b.title, b.variant_title,
         COALESCE((
           SELECT k.vat_rate
           FROM "**FixtureVariable3**" k
           WHERE (k.__status & (2|4)) = 0
             AND lower(k.enabled) = 'fixture'
             AND b.match_text ILIKE '%' || k.keyword || '%'
           ORDER BY (CASE WHEN k.priority ~ 'fixture' THEN k.priority::int ELSE 0 END) DESC,
                    length(k.keyword) DESC
           LIMIT 1
         ), '1') AS hexasync_compare
  FROM base b
),
sold AS (
  SELECT product_id, variant_id, sapo_vat_rate, source_line_item_id, source_updated_at
  FROM (
    SELECT oi.product_id,
           oi.variant_id,
           COALESCE(oi.vat_rate, '') AS sapo_vat_rate,
           oi.id AS source_line_item_id,
           oi.__updated_at AS source_updated_at,
           ROW_NUMBER() OVER (
             PARTITION BY oi.product_id, oi.variant_id
             ORDER BY oi.__updated_at DESC, oi.order_id DESC
           ) AS rn
    FROM "**FixtureVariable4**" oi
    WHERE (oi.__status & (2|4)) = 0
      AND oi.__updated_at > {{ if fixture_value }}
      AND oi.product_id IS NOT NULL AND oi.product_id <> ''
      AND oi.variant_id IS NOT NULL AND oi.variant_id <> ''
  ) r
  WHERE r.rn = 1
),
merged AS (
  SELECT g.product_id, g.variant_id, g.title, g.variant_title, g.hexasync_compare,
         s.sapo_vat_rate       AS new_rate,
         s.source_line_item_id AS new_id,
         s.source_updated_at   AS new_at,
         c.sapo_vat_rate       AS old_rate,
         c.source_line_item_id AS old_id,
         c.source_updated_at   AS old_at,
         c.title               AS old_title,
         c.variant_title       AS old_vtitle,
         c.is_confirmed        AS old_conf,
         c.note                AS old_note,
         (s.source_updated_at IS NOT NULL
          AND s.source_updated_at > COALESCE(NULLIF(c.source_updated_at, '')::int8, -1)) AS use_new
  FROM guessed g
  LEFT JOIN sold s
         ON s.product_id = g.product_id AND s.variant_id = g.variant_id
  LEFT JOIN "**FixtureVariable5**" c
         ON c.product_id = g.product_id AND c.variant_id = g.variant_id
        AND (c.__status & (2|4)) = 0
)
SELECT product_id, variant_id, title, variant_title, hexasync_compare,
       CASE WHEN use_new THEN new_rate     ELSE COALESCE(old_rate, '') END AS sapo_vat_rate,
       CASE WHEN use_new THEN new_id::text  ELSE COALESCE(old_id, '')  END AS source_line_item_id,
       CASE WHEN use_new THEN new_at::text  ELSE COALESCE(old_at, '')  END AS source_updated_at,
       CASE WHEN old_title = title AND COALESCE(old_vtitle, '') = COALESCE(variant_title, '')
            THEN COALESCE(old_conf, '') ELSE '' END AS is_confirmed,
       CASE WHEN old_title = title AND COALESCE(old_vtitle, '') = COALESCE(variant_title, '')
            THEN COALESCE(old_note, '') ELSE '' END AS note,
       CASE WHEN COALESCE(CASE WHEN use_new THEN new_id ELSE old_id END, '') <> ''
            THEN 'fixture' ELSE 'fixture' END AS compare_status
FROM merged

-- fixture postgresql-8118d062032ddf7c929a
select exists(
  select 1
  from **FixtureVariable1**
  where lower(id) = 'fixture' and (__status & 2) != 2
)::varchar as is_all

-- fixture postgresql-8b8c9819b5e9998d5d7e
select to_char(
  coalesce(last_pull::timestamptz, '**FixtureVariable1**'::timestamptz),
'fixture') as updated_at
from **FixtureVariable2**
where lower(id) = 'fixture' and (__status & 2) != 2
limit 1

-- fixture postgresql-a3994542dd4f07ef8454
INSERT INTO event_catalog
  ("Id", "EventName", "Strategy", "DedupTtlSeconds", "IsEnabled", "DisableMode",
   "IsDeprecated", "CreatedAt", "UpdatedAt")
SELECT
  gen_random_uuid(),
  _.event_name,
  _.strategy,
  100000,
  true,
  'fixture',
  false,
  (extract(epoch from now()) * 1000)::bigint,
  (extract(epoch from now()) * 1000)::bigint
FROM "**FixtureVariable1**" _
WHERE _.__status & (2|4) = 0
  AND _.event_name ~ 'fixture'
  AND _.strategy IN ('fixture', 'fixture')
  AND _.event_name NOT IN (
    'fixture', 'fixture', 'fixture',
    'fixture', 'fixture')
ON CONFLICT ("EventName") DO NOTHING;

-- fixture postgresql-aa047f289d465b969a5f
UPDATE "**FixtureVariable1**"
SET last_sent_at = @occurrence_at
WHERE __id = @row_id::uuid;

-- fixture postgresql-cc1647e15e298dedd5ae
select id, case when code is null then name else code end as name
from **FixtureVariable1**

-- fixture postgresql-d0c4a6402dba0be9a817
select header.id as id,
       case when loc.code is null then loc.name else loc.code end as name,
       to_char(
         coalesce(header.last_pull::timestamptz, '**FixtureVariable1**'::timestamptz),
       'fixture') as updated_at
from **FixtureVariable2** header
left join **FixtureVariable3** loc on loc.id = header.id
where (header.__status & 2) != 2
order by updated_at

-- fixture postgresql-e28c3a27381654eb2a3c
SELECT to_char(i.updated_at::timestamptz, 'fixture') AS updated_at
FROM **FixtureVariable1** i
WHERE i.updated_at IS NOT NULL
ORDER BY i.updated_at DESC
LIMIT 1;

-- fixture postgresql-e614960b70eea0f4c29e
select loc.id as id,
       case when loc.code is null then loc.name else loc.code end as name
from **FixtureVariable1** loc
where (loc.__status & 2) != 2

-- fixture postgresql-eeffeead55939dc2f3d0
select coalesce((
  select case when code is null then name else code end
  from **FixtureVariable1**
  where id = @location_id
), '') as code

-- fixture postgresql-f953febd4875375ea181
SELECT
  header.__id AS __from_id,
  header.__id,
  lot_date.inventory_item_id AS __destination_id
FROM **FixtureVariable1** header
LEFT JOIN **FixtureVariable2** lot_date
  ON header.inventory_item_id = lot_date.inventory_item_id

