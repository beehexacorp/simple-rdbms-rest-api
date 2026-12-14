-- fixture postgresql-02f0e081ddd396280887
UPDATE "__hss_alert_event_schedule"
SET last_sent_at = @occurrence_at
WHERE __id = @row_id::uuid;

-- fixture postgresql-12d40cc6898d88abcfc5
UPDATE "__hss_alert_stock_alerts"
SET notified_at = to_char(now() AT TIME ZONE 'fixture', 'fixture')
WHERE variant_id  = @variant_id::text
  AND location_id = @location_id::text
  AND COALESCE(btrim(@message_id::text), '') <> '';

-- fixture postgresql-1b32e1f851ebb0b91f77
SELECT
  CASE
    WHEN btrim(COALESCE(il.updated_at, ''))
         ~ 'fixture'
    THEN to_char(btrim(il.updated_at)::timestamptz AT TIME ZONE 'fixture',
                 'fixture')
    ELSE ''
  END                                                                 AS tf_stock_updated_at
FROM (SELECT 1) AS anchor
LEFT JOIN "__hss_sapo_inventory_levels" il
       ON il.id = @inventory_level_id::text
      AND (il.__status & (2|4)) = 0
LIMIT 1

-- fixture postgresql-1dd68c2add9431833855
UPDATE "**FixtureVariable1**"
SET notified_at = to_char(now() AT TIME ZONE 'fixture', 'fixture')
WHERE variant_id  = @variant_id::text
  AND location_id = @location_id::text
  AND COALESCE(btrim(@message_id::text), '') <> '';

-- fixture postgresql-23ed0b04b24de78bcc0b
SELECT
  header.__id   AS __from_id,
  b.__id::text  AS __id,
  NULL::text    AS __destination_id
FROM "**FixtureVariable1**" header
JOIN "**FixtureVariable2**" b
  ON b.id = header.location_id
 AND (b.__status & (2|4)) = 0
 AND nullif(btrim(b.last_pull), '') IS NOT NULL

-- fixture postgresql-2e65a87563ee5db2547b
select l.id        as id,
       b.last_pull as last_pull
from __hss_sapo_locations l
left join __hss_sapo_location_inventory_backfill b
       on b.id = l.id
where (l.__status & (2|4)) = 0

-- fixture postgresql-2ecfc1f9d3cf4dff60df
WITH ev AS (
  SELECT
    CASE
      WHEN btrim(COALESCE(@event_modified_on::text, '')) ~ 'fixture'
      THEN btrim(@event_modified_on::text)::timestamptz
    END                                                        AS modified_on
),
stored AS (
  SELECT
    CASE
      WHEN btrim(COALESCE(p.modified_on, '')) ~ 'fixture'
      THEN btrim(p.modified_on)::timestamptz
    END                                                        AS modified_on,
    (p.__status & 2) <> 0                                      AS row_is_removed
  FROM **FixtureVariable1** p
  WHERE p.product_id = @event_product_id::text
  LIMIT 1
)
SELECT
  CASE
    WHEN nullif(btrim(COALESCE(@event_product_id::text, '')), '') IS NULL THEN 'fixture'
    WHEN COALESCE(s.row_is_removed, false) THEN
      CASE
        WHEN ev.modified_on IS NOT NULL
         AND s.modified_on IS NOT NULL
         AND ev.modified_on > s.modified_on
        THEN 'fixture'
        ELSE 'fixture'
      END
    ELSE
      CASE WHEN COALESCE(s.modified_on >= ev.modified_on, false)
           THEN 'fixture' ELSE 'fixture' END
  END                                                          AS is_stale
FROM ev
LEFT JOIN stored s ON true

-- fixture postgresql-4b860ac3a036a1964067
WITH clock AS (
  SELECT (extract(epoch from now()) * 1000)::bigint AS now_ms
),
setup AS (
  SELECT
    (SELECT NULLIF(st.updated_at, 0)
       FROM __hx_settings st
      WHERE st.key = '**FixtureVariable1**')                AS seeded_ms,
    COALESCE(btrim(hx_setting('**FixtureVariable1**')), '') AS group_id,
    (SELECT count(*)
       FROM "**FixtureVariable2**" t2
      WHERE t2.__status & (2|4) = 0)                                     AS tracked_rows,
    (SELECT count(*)
       FROM "**FixtureVariable2**" t2
      WHERE t2.__status & (2|4) = 0
        AND t2.alert_state IN ('fixture','fixture','fixture'))                   AS below_rows
),
cond AS (
  SELECT
    _.__id                     AS id,
    _.event_name,
    _.strategy,
    COALESCE(_.state, 'fixture') AS state,
    CASE _.event_name
      WHEN 'fixture' THEN
        (s.seeded_ms IS NOT NULL
           AND s.seeded_ms < c.now_ms - 1000000
           AND s.group_id = '')
      ELSE false
    END AS breached,
    s.tracked_rows                                                   AS tracked_variants,
    s.below_rows                                                     AS below_threshold
  FROM "**FixtureVariable3**" _
  CROSS JOIN clock c
  CROSS JOIN setup s
  WHERE _.__status & (2|4) = 0
    AND _.rule_type = 'fixture'
    AND _.strategy IN ('fixture', 'fixture')
),
rearmed AS (
  UPDATE "**FixtureVariable3**" t
     SET state = 'fixture'
    FROM cond r
   WHERE t.__id  = r.id
     AND r.state = 'fixture'
     AND NOT r.breached
     AND r.strategy <> 'fixture'
  RETURNING t.__id
)
UPDATE "**FixtureVariable3**" t
   SET state = 'fixture'
  FROM cond r
 WHERE t.__id  = r.id
   AND r.state <> 'fixture'
   AND r.breached
   AND NOT EXISTS (SELECT 1 FROM rearmed x WHERE x.__id = r.id)
RETURNING
  r.id, r.event_name, r.strategy,
  r.tracked_variants, r.below_threshold,
  to_char(timezone('fixture', now()), 'fixture') AS crossed_at;

-- fixture postgresql-661c16a6c596c5a2b9dc
select coalesce(
         (select nullif(btrim(l.updated_at), '')::timestamptz
                   >= nullif(btrim(@event_updated_at), '')::timestamptz
            from **FixtureVariable1** l
           where l.id = @event_level_id::text
             and (l.__status & 2) = 0
           limit 1),
         false)::varchar as is_stale

-- fixture postgresql-681ded377de7679c2bab
WITH sa AS (
  SELECT
    a.variant_id, a.location_id, a.inventory_level_id,
    a.sku, a.product_name, a.variant_title,
    a.location_name, a.location_code,
    a.on_hand, a.available, a.variant_url
  FROM "**FixtureVariable1**" a
  WHERE a.location_id = @location_id::text
    AND (a.__status & (2|4)) = 0
),
res AS (
  SELECT
    sa.*,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "**FixtureVariable2**" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(sa.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(sa.sku)
        AND btrim(COALESCE(st.location_id, '')) = btrim(sa.location_id)) AS sku_location_threshold,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "**FixtureVariable2**" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(sa.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(sa.sku)
        AND btrim(COALESCE(st.location_id, '')) = '')                    AS sku_any_threshold,
    (SELECT max(NULLIF(btrim(lt.threshold), ''))
       FROM "**FixtureVariable3**" lt
      WHERE (lt.__status & (2|4)) = 0
        AND lt.location_id = sa.location_id)                             AS location_threshold
  FROM sa
),
eff AS (
  SELECT
    res.*,
    COALESCE(sku_location_threshold, sku_any_threshold, location_threshold, '1') AS new_threshold,
    CASE
      WHEN sku_location_threshold IS NOT NULL THEN 'fixture'
      WHEN sku_any_threshold    IS NOT NULL THEN 'fixture'
      ELSE 'fixture'
    END                                                                      AS new_source
  FROM res
),
g AS (
  SELECT
    eff.*,
    COALESCE(btrim(COALESCE(available, ''))     ~ 'fixture', false) AS available_ok,
    COALESCE(btrim(COALESCE(new_threshold, '')) ~ 'fixture', false) AS threshold_ok
  FROM eff
)
SELECT
  variant_id, location_id, inventory_level_id,
  sku, product_name, variant_title,
  location_name, location_code,
  on_hand, available, variant_url,
  new_threshold AS threshold,
  new_source    AS threshold_source,
  CASE
    WHEN NOT available_ok                                      THEN 'fixture'
    WHEN btrim(available)::numeric < 0                         THEN 'fixture'
    WHEN btrim(available)::numeric = 0                         THEN 'fixture'
    WHEN threshold_ok
     AND btrim(available)::numeric <= btrim(new_threshold)::numeric THEN 'fixture'
    ELSE 'fixture'
  END                                                          AS alert_state
FROM g

-- fixture postgresql-7167002594b96d9bc3ce
WITH cfg AS (
  SELECT COALESCE(max(btrim(e.value)), '') AS store_domain
  FROM __hx_environments e
  WHERE e.name = 'fixture'
)
SELECT
  l.id                                                                 AS location_id,
  COALESCE(NULLIF(btrim(l.name), ''), NULLIF(btrim(l.code), ''), l.id)  AS location_name,
  CASE
    WHEN NULLIF(btrim(cfg.store_domain), '') IS NULL THEN ''
    ELSE 'fixture'
         || rtrim(regexp_replace(btrim(cfg.store_domain), 'fixture', ''), '/')
         || 'fixture' || btrim(l.id)
  END                                                                  AS location_url,
  COALESCE(NULLIF(btrim(lt.threshold), ''),
           '1')                        AS threshold
FROM "__hss_sapo_locations" l
CROSS JOIN cfg
LEFT JOIN "__hss_alert_low_stock_threshold_by_location" lt
       ON lt.location_id = l.id
      AND (lt.__status & (2|4)) = 0
WHERE (l.__status & (2|4)) = 0

-- fixture postgresql-72c063b1e2e1c1f9cdf9
WITH clock AS (
  SELECT (extract(epoch from now()) * 1000)::bigint AS now_ms
),
tracked AS (
  SELECT
    t.alert_state,
    t.location_name,
    c.now_ms - t.__updated_at                             AS in_state_ms,
    (e.item_id IS NOT NULL)                              AS never_delivered
  FROM "__hss_alert_stock_alerts" t
  CROSS JOIN clock c
  LEFT JOIN __hx_items_queue_error e
         ON e.object_id = '{}'::uuid
        AND e.item_id   = t.__id
  WHERE t.__status & (2|4) = 0
    AND t.__updated_at IS NOT NULL
    AND t.alert_state IN ('fixture', 'fixture', 'fixture')
    AND EXISTS (
      SELECT 1
      FROM "__hss_sapo_location_inventory_backfill" b
      WHERE b.id = t.location_id
        AND (b.__status & (2|4)) = 0
        AND nullif(btrim(b.last_pull), '') IS NOT NULL
    )
)
SELECT
  count(*)::int                                                    AS total_count,
  count(*) FILTER (WHERE alert_state = 'fixture')::int            AS negative_count,
  count(*) FILTER (WHERE alert_state = 'fixture')::int                 AS out_count,
  count(*) FILTER (WHERE alert_state = 'fixture')::int                 AS low_count,
  count(*) FILTER (WHERE alert_state = 'fixture'
                     AND in_state_ms > 100000000)::int             AS negative_stale_count,
  count(*) FILTER (WHERE alert_state = 'fixture'
                     AND in_state_ms > 100000000)::int             AS out_stale_count,
  count(*) FILTER (WHERE alert_state = 'fixture'
                     AND in_state_ms > 100000000)::int             AS low_stale_count,
  count(*) FILTER (WHERE never_delivered)::int                     AS undelivered_count,
  count(DISTINCT location_name)::int                               AS branch_count
FROM tracked;

-- fixture postgresql-7de4d21d0e7a1482d2f1
select s.key as key,
       case when s.is_valid then 'fixture' else 'fixture' end as is_valid,
       case when coalesce(btrim(s.value), '') <> '' then 'fixture' else 'fixture' end as has_value
from __hx_settings s

-- fixture postgresql-7e4a03e9893b37ddecc8
WITH cfg AS (
  SELECT COALESCE(max(btrim(e.value)), '') AS store_domain
  FROM __hx_environments e
  WHERE e.name = '**FixtureVariable1**'
)
SELECT
  l.id                                                                 AS location_id,
  COALESCE(NULLIF(btrim(l.name), ''), NULLIF(btrim(l.code), ''), l.id)  AS location_name,
  CASE
    WHEN NULLIF(btrim(cfg.store_domain), '') IS NULL THEN ''
    ELSE 'fixture'
         || rtrim(regexp_replace(btrim(cfg.store_domain), 'fixture', ''), '/')
         || 'fixture' || btrim(l.id)
  END                                                                  AS location_url,
  COALESCE(NULLIF(btrim(lt.threshold), ''),
           '**FixtureVariable1**')                        AS threshold
FROM "**FixtureVariable2**" l
CROSS JOIN cfg
LEFT JOIN "**FixtureVariable3**" lt
       ON lt.location_id = l.id
      AND (lt.__status & (2|4)) = 0
WHERE (l.__status & (2|4)) = 0

-- fixture postgresql-7e857d8e8256b0a196f9
select header.id as id,
       case when loc.code is null then loc.name else loc.code end as name,
       to_char(
         coalesce(
           nullif(btrim(header.last_pull), '')::timestamptz,
           '2000-01-01'::timestamptz),
       'fixture') as updated_at
from __hss_sapo_location_inventory_backfill header
left join __hss_sapo_locations loc on loc.id = header.id
where (header.__status & (2|4)) = 0
order by updated_at

-- fixture postgresql-84a089d507dfee12dddb
WITH cfg AS (
  SELECT COALESCE(max(btrim(e.value)), '') AS store_domain
  FROM __hx_environments e
  WHERE e.name = '**FixtureVariable1**'
),
ctx AS (
  SELECT
    COALESCE(v.sku, '')                             AS sku,
    COALESCE(v.title, '')                           AS variant_title,
    COALESCE(v.product_id, '')                      AS product_id,
    COALESCE(p.name, '')                            AS product_name,
    COALESCE(NULLIF(btrim(l.name), ''), NULLIF(btrim(l.code), ''), @location_id::text) AS location_name,
    COALESCE(l.code, '')                            AS location_code,
    cfg.store_domain                                AS store_domain
  FROM cfg
  LEFT JOIN "**FixtureVariable2**" v
         ON v.id = @variant_id::text
        AND (v.__status & (2|4)) = 0
  LEFT JOIN "**FixtureVariable3**" p
         ON p.product_id = v.product_id
        AND (p.__status & (2|4)) = 0
  LEFT JOIN "**FixtureVariable4**" l
         ON l.id = @location_id::text
        AND (l.__status & (2|4)) = 0
  LIMIT 1
),
res AS (
  SELECT
    ctx.*,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "**FixtureVariable5**" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(ctx.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(ctx.sku)
        AND btrim(COALESCE(st.location_id, '')) = btrim(@location_id::text)) AS sku_location_threshold,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "**FixtureVariable5**" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(ctx.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(ctx.sku)
        AND btrim(COALESCE(st.location_id, '')) = '')                        AS sku_any_threshold,
    (SELECT max(NULLIF(btrim(lt.threshold), ''))
       FROM "**FixtureVariable6**" lt
      WHERE (lt.__status & (2|4)) = 0
        AND lt.location_id = @location_id::text)                             AS location_threshold,
    (SELECT max(NULLIF(btrim(a.notified_at), ''))
       FROM "**FixtureVariable7**" a
      WHERE (a.__status & (2|4)) = 0
        AND a.variant_id  = @variant_id::text
        AND a.location_id = @location_id::text)                              AS notified_at
  FROM ctx
)
SELECT
  sku                                             AS tf_sku,
  variant_title                                   AS tf_variant_title,
  product_name                                    AS tf_product_name,
  location_name                                   AS tf_location_name,
  location_code                                   AS tf_location_code,
  COALESCE(sku_location_threshold,
           sku_any_threshold,
           location_threshold,
           '1')                                   AS tf_threshold,
  CASE
    WHEN sku_location_threshold IS NOT NULL THEN 'fixture'
    WHEN sku_any_threshold    IS NOT NULL THEN 'fixture'
    ELSE 'fixture'
  END                                             AS tf_threshold_source,
  CASE
    WHEN NULLIF(btrim(store_domain), '') IS NULL THEN ''
    WHEN COALESCE(btrim(product_id), '') = ''    THEN ''
    ELSE 'fixture'
         || rtrim(regexp_replace(btrim(store_domain), 'fixture', ''), '/')
         || 'fixture' || btrim(product_id)
         || 'fixture'       || btrim(@variant_id::text)
  END                                             AS tf_variant_url,
  COALESCE(notified_at, 'fixture')                  AS tf_notified_at
FROM res
LIMIT 1

-- fixture postgresql-8583b5ab02cf5646a44c
SELECT
  header.__id         AS __from_id,
  ws.__id             AS __id,
  ws.__destination_id AS __destination_id
FROM "__hss_alert_stock_alerts" header
JOIN "__hss_alert_worker_settings_status" ws
  ON ws.key = 'fixture'
 AND ws.is_valid = 'fixture'
 AND ws.has_value = 'fixture'

-- fixture postgresql-87f8aedbae2a66742527
WITH v AS (
  SELECT
    COALESCE(btrim(@group_id::text), '')  AS group_id,
    COALESCE(btrim(@available::text), '') AS available,
    COALESCE(btrim(@threshold::text), '') AS threshold
  FROM (SELECT 1) AS anchor
),
g AS (
  SELECT v.*,
    COALESCE(available ~ 'fixture', false) AS available_ok,
    COALESCE(threshold ~ 'fixture', false) AS threshold_ok
  FROM v
),
n AS (
  SELECT g.*,
    CASE WHEN available_ok AND threshold_ok
         THEN threshold::numeric - available::numeric ELSE NULL END AS shortfall,
    CASE
      WHEN NOT available_ok                                        THEN 'fixture'
      WHEN available::numeric < 0                                  THEN 'fixture'
      WHEN available::numeric = 0                                  THEN 'fixture'
      WHEN threshold_ok
       AND available::numeric <= threshold::numeric                THEN 'fixture'
      ELSE 'fixture'
    END AS stock_kind
  FROM g
)
SELECT
  group_id, available, threshold, stock_kind,
  CASE
    WHEN shortfall IS NULL            THEN ''
    WHEN shortfall = trunc(shortfall) THEN trunc(shortfall)::bigint::text
    ELSE shortfall::text
  END AS shortfall_text,
  CASE
    WHEN NOT available_ok                                 THEN ''
    WHEN available::numeric >= 0                          THEN ''
    WHEN -available::numeric = trunc(-available::numeric) THEN trunc(-available::numeric)::bigint::text
    ELSE (-available::numeric)::text
  END AS oversold_text,
  CASE
    WHEN group_id = ''             THEN 'fixture'
    WHEN stock_kind = 'fixture'    THEN 'fixture'
    WHEN stock_kind = 'fixture'         THEN 'fixture'
    ELSE 'fixture'
  END AS should_send,
  CASE
    WHEN group_id = '' AND stock_kind IN ('fixture', 'fixture', 'fixture') THEN 'fixture'
    ELSE 'fixture'
  END AS waiting_for_group,
  CASE
    WHEN group_id = ''             THEN 'fixture'
    WHEN stock_kind = 'fixture'    THEN 'fixture'
    WHEN stock_kind = 'fixture'   THEN 'fixture'
    WHEN stock_kind = 'fixture'        THEN 'fixture'
    WHEN stock_kind = 'fixture'        THEN 'fixture'
    WHEN NOT threshold_ok          THEN 'fixture'
    ELSE 'fixture'
  END AS reason
FROM n

-- fixture postgresql-8b636fd81d65def54b4e
WITH cfg AS (
  SELECT COALESCE(max(btrim(e.value)), '') AS store_domain
  FROM __hx_environments e
  WHERE e.name = 'fixture'
),
ctx AS (
  SELECT
    COALESCE(v.sku, '')                             AS sku,
    COALESCE(v.title, '')                           AS variant_title,
    COALESCE(v.product_id, '')                      AS product_id,
    COALESCE(p.name, '')                            AS product_name,
    COALESCE(NULLIF(btrim(l.name), ''), NULLIF(btrim(l.code), ''), @location_id::text) AS location_name,
    COALESCE(l.code, '')                            AS location_code,
    cfg.store_domain                                AS store_domain
  FROM cfg
  LEFT JOIN "__hss_sapo_product_variants" v
         ON v.id = @variant_id::text
        AND (v.__status & (2|4)) = 0
  LEFT JOIN "__hss_sapo_products" p
         ON p.product_id = v.product_id
        AND (p.__status & (2|4)) = 0
  LEFT JOIN "__hss_sapo_locations" l
         ON l.id = @location_id::text
        AND (l.__status & (2|4)) = 0
  LIMIT 1
),
res AS (
  SELECT
    ctx.*,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "__hss_alert_low_stock_threshold" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(ctx.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(ctx.sku)
        AND btrim(COALESCE(st.location_id, '')) = btrim(@location_id::text)) AS sku_location_threshold,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "__hss_alert_low_stock_threshold" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(ctx.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(ctx.sku)
        AND btrim(COALESCE(st.location_id, '')) = '')                        AS sku_any_threshold,
    (SELECT max(NULLIF(btrim(lt.threshold), ''))
       FROM "__hss_alert_low_stock_threshold_by_location" lt
      WHERE (lt.__status & (2|4)) = 0
        AND lt.location_id = @location_id::text)                             AS location_threshold,
    (SELECT max(NULLIF(btrim(a.notified_at), ''))
       FROM "__hss_alert_stock_alerts" a
      WHERE (a.__status & (2|4)) = 0
        AND a.variant_id  = @variant_id::text
        AND a.location_id = @location_id::text)                              AS notified_at
  FROM ctx
)
SELECT
  sku                                             AS tf_sku,
  variant_title                                   AS tf_variant_title,
  product_name                                    AS tf_product_name,
  location_name                                   AS tf_location_name,
  location_code                                   AS tf_location_code,
  COALESCE(sku_location_threshold,
           sku_any_threshold,
           location_threshold,
           '1')                                   AS tf_threshold,
  CASE
    WHEN sku_location_threshold IS NOT NULL THEN 'fixture'
    WHEN sku_any_threshold    IS NOT NULL THEN 'fixture'
    ELSE 'fixture'
  END                                             AS tf_threshold_source,
  CASE
    WHEN NULLIF(btrim(store_domain), '') IS NULL THEN ''
    WHEN COALESCE(btrim(product_id), '') = ''    THEN ''
    ELSE 'fixture'
         || rtrim(regexp_replace(btrim(store_domain), 'fixture', ''), '/')
         || 'fixture' || btrim(product_id)
         || 'fixture'       || btrim(@variant_id::text)
  END                                             AS tf_variant_url,
  COALESCE(notified_at, 'fixture')                  AS tf_notified_at
FROM res
LIMIT 1

-- fixture postgresql-95b03243fa7a2d970b10
WITH sa AS (
  SELECT
    a.variant_id, a.location_id, a.inventory_level_id,
    a.sku, a.product_name, a.variant_title,
    a.location_name, a.location_code,
    a.on_hand, a.available, a.variant_url
  FROM "__hss_alert_stock_alerts" a
  WHERE a.location_id = @location_id::text
    AND (a.__status & (2|4)) = 0
),
res AS (
  SELECT
    sa.*,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "__hss_alert_low_stock_threshold" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(sa.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(sa.sku)
        AND btrim(COALESCE(st.location_id, '')) = btrim(sa.location_id)) AS sku_location_threshold,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "__hss_alert_low_stock_threshold" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(sa.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(sa.sku)
        AND btrim(COALESCE(st.location_id, '')) = '')                    AS sku_any_threshold,
    (SELECT max(NULLIF(btrim(lt.threshold), ''))
       FROM "__hss_alert_low_stock_threshold_by_location" lt
      WHERE (lt.__status & (2|4)) = 0
        AND lt.location_id = sa.location_id)                             AS location_threshold
  FROM sa
),
eff AS (
  SELECT
    res.*,
    COALESCE(sku_location_threshold, sku_any_threshold, location_threshold, '1') AS new_threshold,
    CASE
      WHEN sku_location_threshold IS NOT NULL THEN 'fixture'
      WHEN sku_any_threshold    IS NOT NULL THEN 'fixture'
      ELSE 'fixture'
    END                                                                      AS new_source
  FROM res
),
g AS (
  SELECT
    eff.*,
    COALESCE(btrim(COALESCE(available, ''))     ~ 'fixture', false) AS available_ok,
    COALESCE(btrim(COALESCE(new_threshold, '')) ~ 'fixture', false) AS threshold_ok
  FROM eff
)
SELECT
  variant_id, location_id, inventory_level_id,
  sku, product_name, variant_title,
  location_name, location_code,
  on_hand, available, variant_url,
  new_threshold AS threshold,
  new_source    AS threshold_source,
  CASE
    WHEN NOT available_ok                                      THEN 'fixture'
    WHEN btrim(available)::numeric < 0                         THEN 'fixture'
    WHEN btrim(available)::numeric = 0                         THEN 'fixture'
    WHEN threshold_ok
     AND btrim(available)::numeric <= btrim(new_threshold)::numeric THEN 'fixture'
    ELSE 'fixture'
  END                                                          AS alert_state
FROM g

-- fixture postgresql-a3cba6ff9df15462d49f
select header.id as id,
       case when loc.code is null then loc.name else loc.code end as name,
       to_char(
         coalesce(
           nullif(btrim(header.last_pull), '')::timestamptz,
           '**FixtureVariable1**'::timestamptz),
       'fixture') as updated_at
from **FixtureVariable2** header
left join **FixtureVariable3** loc on loc.id = header.id
where (header.__status & (2|4)) = 0
order by updated_at

-- fixture postgresql-a8f5fa2e7190db27bcf4
SELECT
  CASE
    WHEN btrim(COALESCE(il.updated_at, ''))
         ~ 'fixture'
    THEN to_char(btrim(il.updated_at)::timestamptz AT TIME ZONE 'fixture',
                 'fixture')
    ELSE ''
  END                                                                 AS tf_stock_updated_at
FROM (SELECT 1) AS anchor
LEFT JOIN "**FixtureVariable1**" il
       ON il.id = @inventory_level_id::text
      AND (il.__status & (2|4)) = 0
LIMIT 1

-- fixture postgresql-abe8caf89726843a4690
select exists(
  select 1
  from __hss_sapo_location_inventory_backfill b
  where b.id = @event_location_id::text
    and (b.__status & (2|4)) = 0
    and nullif(btrim(b.last_pull), '') is not null
)::varchar as is_synced

-- fixture postgresql-ac2fe957246354c8dc4d
select l.id,
       case when l.code is null then l.name else l.code end as name
from __hss_sapo_locations l
join __hss_sapo_location_inventory_backfill b
     on b.id = l.id
    and (b.__status & (2|4)) = 0
    and nullif(btrim(b.last_pull), '') is not null
where (l.__status & (2|4)) = 0

-- fixture postgresql-b3ae18c7ed99428932fc
SELECT
  header.__id  AS __from_id,
  kv.id::text  AS __id,
  NULL::text   AS __destination_id
FROM "**FixtureVariable1**" header
CROSS JOIN LATERAL (
  SELECT e.id
  FROM __hx_environments e
  WHERE e.name = '**FixtureVariable2**'
    AND COALESCE(btrim(e.value), '') <> ''
  ORDER BY e.id
  LIMIT 1
) kv

-- fixture postgresql-b77dc098c3108c246afa
WITH clock AS (
  SELECT (extract(epoch from now()) * 1000)::bigint AS now_ms
),
setup AS (
  SELECT
    (SELECT NULLIF(st.updated_at, 0)
       FROM __hx_settings st
      WHERE st.key = 'fixture')                AS seeded_ms,
    COALESCE(btrim(hx_setting('fixture')), '') AS group_id,
    (SELECT count(*)
       FROM "__hss_alert_stock_alerts" t2
      WHERE t2.__status & (2|4) = 0)                                     AS tracked_rows,
    (SELECT count(*)
       FROM "__hss_alert_stock_alerts" t2
      WHERE t2.__status & (2|4) = 0
        AND t2.alert_state IN ('fixture','fixture','fixture'))                   AS below_rows
),
cond AS (
  SELECT
    _.__id                     AS id,
    _.event_name,
    _.strategy,
    COALESCE(_.state, 'fixture') AS state,
    CASE _.event_name
      WHEN 'fixture' THEN
        (s.seeded_ms IS NOT NULL
           AND s.seeded_ms < c.now_ms - 1000000
           AND s.group_id = '')
      ELSE false
    END AS breached,
    s.tracked_rows                                                   AS tracked_variants,
    s.below_rows                                                     AS below_threshold
  FROM "__hss_alert_event_schedule" _
  CROSS JOIN clock c
  CROSS JOIN setup s
  WHERE _.__status & (2|4) = 0
    AND _.rule_type = 'fixture'
    AND _.strategy IN ('fixture', 'fixture')
),
rearmed AS (
  UPDATE "__hss_alert_event_schedule" t
     SET state = 'fixture'
    FROM cond r
   WHERE t.__id  = r.id
     AND r.state = 'fixture'
     AND NOT r.breached
     AND r.strategy <> 'fixture'
  RETURNING t.__id
)
UPDATE "__hss_alert_event_schedule" t
   SET state = 'fixture'
  FROM cond r
 WHERE t.__id  = r.id
   AND r.state <> 'fixture'
   AND r.breached
   AND NOT EXISTS (SELECT 1 FROM rearmed x WHERE x.__id = r.id)
RETURNING
  r.id, r.event_name, r.strategy,
  r.tracked_variants, r.below_threshold,
  to_char(timezone('fixture', now()), 'fixture') AS crossed_at;

-- fixture postgresql-b7e51ecf86dbd8325a33
WITH clock AS (
  SELECT (extract(epoch from now()) * 1000)::bigint AS now_ms
),
zalo AS (
  SELECT
    (SELECT count(*)
       FROM __hx_items_queue_error e
      WHERE e.object_id = '{}'::uuid)  AS failing,
    (SELECT min(e.created_at)
       FROM __hx_items_queue_error e
      WHERE e.object_id = '{}'::uuid)  AS oldest_ms,
    (SELECT count(*)
       FROM __hx_items_queue_history h
      WHERE h.object_id = '{}'::uuid
        AND h.execution_status = 'fixture'
        AND h.executed_at > (SELECT now_ms FROM clock) - 10000000)        AS recent_ok
)
SELECT
  z.failing::int                                                     AS failing_count,
  COALESCE(floor((c.now_ms - z.oldest_ms) / 1000000.0), 0)::int       AS failing_since_hours
FROM zalo z
CROSS JOIN clock c
WHERE z.failing > 0
  AND z.oldest_ms < c.now_ms - 10000000
  AND z.recent_ok = 0;

-- fixture postgresql-b8478941d79c4dce2c09
WITH ev AS (
  SELECT
    btrim(COALESCE(@event_topic::text, ''))                          AS topic,
    CASE
      WHEN btrim(COALESCE(@event_modified_on::text, '')) ~ 'fixture'
      THEN btrim(@event_modified_on::text)::timestamptz
    END                                                        AS modified_on
),
stored AS (
  SELECT
    CASE
      WHEN btrim(COALESCE(l.modified_on, '')) ~ 'fixture'
      THEN btrim(l.modified_on)::timestamptz
    END                                                        AS modified_on,
    (l.__status & 2) <> 0                                      AS row_is_removed
  FROM **FixtureVariable1** l
  WHERE l.id = @event_location_id::text
  LIMIT 1
)
SELECT
  CASE WHEN ev.topic LIKE 'fixture' THEN 'fixture' ELSE 'fixture' END AS is_removed,
  CASE
    WHEN nullif(ev.topic, '') IS NULL THEN 'fixture'
    WHEN ev.topic LIKE 'fixture' THEN 'fixture'
    WHEN COALESCE(s.row_is_removed, false) THEN
      CASE
        WHEN ev.modified_on IS NOT NULL
         AND s.modified_on IS NOT NULL
         AND ev.modified_on > s.modified_on
        THEN 'fixture'
        ELSE 'fixture'
      END
    ELSE
      CASE WHEN COALESCE(s.modified_on >= ev.modified_on, false)
           THEN 'fixture' ELSE 'fixture' END
  END                                                          AS is_stale
FROM ev
LEFT JOIN stored s ON true

-- fixture postgresql-c31034b93c0031d56e45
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
  FROM "__hss_alert_event_schedule" _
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

-- fixture postgresql-d0bc0fee0ac7c0d03204
select 'fixture'::varchar as is_all

-- fixture postgresql-d3538f253a6f4f3d0827
WITH ev AS (
  SELECT
    CASE
      WHEN btrim(COALESCE(@event_modified_on::text, '')) ~ 'fixture'
      THEN btrim(@event_modified_on::text)::timestamptz
    END                                                        AS modified_on
),
stored AS (
  SELECT
    CASE
      WHEN btrim(COALESCE(p.modified_on, '')) ~ 'fixture'
      THEN btrim(p.modified_on)::timestamptz
    END                                                        AS modified_on,
    (p.__status & 2) <> 0                                      AS row_is_removed
  FROM __hss_sapo_products p
  WHERE p.product_id = @event_product_id::text
  LIMIT 1
)
SELECT
  CASE
    WHEN nullif(btrim(COALESCE(@event_product_id::text, '')), '') IS NULL THEN 'fixture'
    WHEN COALESCE(s.row_is_removed, false) THEN
      CASE
        WHEN ev.modified_on IS NOT NULL
         AND s.modified_on IS NOT NULL
         AND ev.modified_on > s.modified_on
        THEN 'fixture'
        ELSE 'fixture'
      END
    ELSE
      CASE WHEN COALESCE(s.modified_on >= ev.modified_on, false)
           THEN 'fixture' ELSE 'fixture' END
  END                                                          AS is_stale
FROM ev
LEFT JOIN stored s ON true

-- fixture postgresql-d4b8340f1fa9117a4862
SELECT
  header.__id  AS __from_id,
  kv.id::text  AS __id,
  NULL::text   AS __destination_id
FROM "__hss_alert_stock_alerts" header
CROSS JOIN LATERAL (
  SELECT e.id
  FROM __hx_environments e
  WHERE e.name = 'fixture'
    AND COALESCE(btrim(e.value), '') <> ''
  ORDER BY e.id
  LIMIT 1
) kv

-- fixture postgresql-d7dccadf2b6cec0e4e6c
WITH sa AS (
  SELECT
    a.variant_id, a.location_id, a.inventory_level_id,
    a.sku, a.product_name, a.variant_title,
    a.location_name, a.location_code,
    a.on_hand, a.available, a.variant_url
  FROM "__hss_alert_stock_alerts" a
  WHERE (a.__status & (2|4)) = 0
    AND NULLIF(btrim(@sku::text), '') IS NOT NULL
    AND btrim(a.sku) = btrim(@sku::text)
    AND (btrim(COALESCE(@location_id::text, '')) = ''
         OR a.location_id = btrim(@location_id::text))
),
res AS (
  SELECT
    sa.*,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "__hss_alert_low_stock_threshold" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(sa.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(sa.sku)
        AND btrim(COALESCE(st.location_id, '')) = btrim(sa.location_id)) AS sku_location_threshold,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "__hss_alert_low_stock_threshold" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(sa.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(sa.sku)
        AND btrim(COALESCE(st.location_id, '')) = '')                    AS sku_any_threshold,
    (SELECT max(NULLIF(btrim(lt.threshold), ''))
       FROM "__hss_alert_low_stock_threshold_by_location" lt
      WHERE (lt.__status & (2|4)) = 0
        AND lt.location_id = sa.location_id)                             AS location_threshold
  FROM sa
),
eff AS (
  SELECT
    res.*,
    COALESCE(sku_location_threshold, sku_any_threshold, location_threshold, '1') AS new_threshold,
    CASE
      WHEN sku_location_threshold IS NOT NULL THEN 'fixture'
      WHEN sku_any_threshold    IS NOT NULL THEN 'fixture'
      ELSE 'fixture'
    END                                                                      AS new_source
  FROM res
),
g AS (
  SELECT
    eff.*,
    COALESCE(btrim(COALESCE(available, ''))     ~ 'fixture', false) AS available_ok,
    COALESCE(btrim(COALESCE(new_threshold, '')) ~ 'fixture', false) AS threshold_ok
  FROM eff
)
SELECT
  variant_id, location_id, inventory_level_id,
  sku, product_name, variant_title,
  location_name, location_code,
  on_hand, available, variant_url,
  new_threshold AS threshold,
  new_source    AS threshold_source,
  CASE
    WHEN NOT available_ok                                      THEN 'fixture'
    WHEN btrim(available)::numeric < 0                         THEN 'fixture'
    WHEN btrim(available)::numeric = 0                         THEN 'fixture'
    WHEN threshold_ok
     AND btrim(available)::numeric <= btrim(new_threshold)::numeric THEN 'fixture'
    ELSE 'fixture'
  END                                                          AS alert_state
FROM g

-- fixture postgresql-d7f2d6c12c51b3069852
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
FROM "__hss_alert_event_schedule" _
WHERE _.__status & (2|4) = 0
  AND _.event_name ~ 'fixture'
  AND _.strategy IN ('fixture', 'fixture')
  AND _.event_name NOT IN (
    'fixture', 'fixture', 'fixture',
    'fixture', 'fixture')
ON CONFLICT ("EventName") DO NOTHING;

-- fixture postgresql-d89fed4e5415bf115906
WITH clock AS (
  SELECT (extract(epoch from now()) * 1000)::bigint AS now_ms
),
zalo AS (
  SELECT
    (SELECT count(*)
       FROM __hx_items_queue_error e
      WHERE e.object_id = '**FixtureVariable1**'::uuid)  AS failing,
    (SELECT min(e.created_at)
       FROM __hx_items_queue_error e
      WHERE e.object_id = '**FixtureVariable1**'::uuid)  AS oldest_ms,
    (SELECT count(*)
       FROM __hx_items_queue_history h
      WHERE h.object_id = '**FixtureVariable1**'::uuid
        AND h.execution_status = 'fixture'
        AND h.executed_at > (SELECT now_ms FROM clock) - 10000000)        AS recent_ok
)
SELECT
  z.failing::int                                                     AS failing_count,
  COALESCE(floor((c.now_ms - z.oldest_ms) / 1000000.0), 0)::int       AS failing_since_hours
FROM zalo z
CROSS JOIN clock c
WHERE z.failing > 0
  AND z.oldest_ms < c.now_ms - 10000000
  AND z.recent_ok = 0;

-- fixture postgresql-d9723d3436af61755816
select exists(
  select 1
  from **FixtureVariable1** b
  where b.id = @event_location_id::text
    and (b.__status & (2|4)) = 0
    and nullif(btrim(b.last_pull), '') is not null
)::varchar as is_synced

-- fixture postgresql-dc43801d26b747493173
WITH ev AS (
  SELECT
    btrim(COALESCE(@event_topic::text, ''))                          AS topic,
    CASE
      WHEN btrim(COALESCE(@event_modified_on::text, '')) ~ 'fixture'
      THEN btrim(@event_modified_on::text)::timestamptz
    END                                                        AS modified_on
),
stored AS (
  SELECT
    CASE
      WHEN btrim(COALESCE(l.modified_on, '')) ~ 'fixture'
      THEN btrim(l.modified_on)::timestamptz
    END                                                        AS modified_on,
    (l.__status & 2) <> 0                                      AS row_is_removed
  FROM __hss_sapo_locations l
  WHERE l.id = @event_location_id::text
  LIMIT 1
)
SELECT
  CASE WHEN ev.topic LIKE 'fixture' THEN 'fixture' ELSE 'fixture' END AS is_removed,
  CASE
    WHEN nullif(ev.topic, '') IS NULL THEN 'fixture'
    WHEN ev.topic LIKE 'fixture' THEN 'fixture'
    WHEN COALESCE(s.row_is_removed, false) THEN
      CASE
        WHEN ev.modified_on IS NOT NULL
         AND s.modified_on IS NOT NULL
         AND ev.modified_on > s.modified_on
        THEN 'fixture'
        ELSE 'fixture'
      END
    ELSE
      CASE WHEN COALESCE(s.modified_on >= ev.modified_on, false)
           THEN 'fixture' ELSE 'fixture' END
  END                                                          AS is_stale
FROM ev
LEFT JOIN stored s ON true

-- fixture postgresql-e59e2d3699279d15373f
select case
         when btrim(COALESCE(@event_topic::text, '')) like 'fixture' then 'fixture'
         else 'fixture'
       end as is_disconnect

-- fixture postgresql-e77b570266e01297fe57
select coalesce(
         (select nullif(btrim(l.updated_at), '')::timestamptz
                   >= nullif(btrim(@event_updated_at), '')::timestamptz
            from __hss_sapo_inventory_levels l
           where l.id = @event_level_id::text
             and (l.__status & 2) = 0
           limit 1),
         false)::varchar as is_stale

-- fixture postgresql-e7a0310bd63fdd3a5ba1
WITH v AS (
  SELECT
    COALESCE(btrim(@available::text), '') AS available,
    COALESCE(btrim(@threshold::text), '') AS threshold
  FROM (SELECT 1) AS anchor
),
g AS (
  SELECT v.*,
    COALESCE(available ~ 'fixture', false) AS available_ok,
    COALESCE(threshold ~ 'fixture', false) AS threshold_ok
  FROM v
)
SELECT
  threshold,
  CASE
    WHEN NOT available_ok                        THEN 'fixture'
    WHEN available::numeric < 0                  THEN 'fixture'
    WHEN available::numeric = 0                  THEN 'fixture'
    WHEN threshold_ok
     AND available::numeric <= threshold::numeric THEN 'fixture'
    ELSE 'fixture'
  END                                            AS alert_state
FROM g

-- fixture postgresql-e8b24bca6f42a9cf5d18
SELECT
  CASE btrim(@stock_kind::text)
    WHEN 'fixture' THEN 'fixture'
    WHEN 'fixture'      THEN 'fixture'
    ELSE                 'fixture'
  END || E'fixture' ||
  CASE WHEN COALESCE(btrim(@product_name::text), '') <> '' THEN btrim(@product_name::text)
       WHEN COALESCE(btrim(@sku::text), '') <> ''          THEN btrim(@sku::text)
       ELSE 'fixture' END ||
  CASE WHEN COALESCE(btrim(@variant_title::text), '') <> ''
        AND btrim(@variant_title::text) <> COALESCE(btrim(@product_name::text), '')
       THEN 'fixture' || btrim(@variant_title::text) ELSE '' END || E'fixture' ||
  CASE WHEN COALESCE(btrim(@sku::text), '') <> ''
       THEN 'fixture' || btrim(@sku::text) || 'fixture' ELSE '' END ||
  CASE WHEN COALESCE(btrim(@location_name::text), '') <> '' THEN btrim(@location_name::text)
       ELSE 'fixture' END || E'fixture' ||
  'fixture' || COALESCE(NULLIF(regexp_replace(regexp_replace(btrim(@available::text),
                       'fixture', 'fixture'), 'fixture', ''), ''), 'fixture') ||
    CASE WHEN btrim(@stock_kind::text) = 'fixture' AND COALESCE(btrim(@oversold_text::text), '') <> ''
         THEN 'fixture' || btrim(@oversold_text::text) || ')'
         ELSE '' END ||
    CASE WHEN COALESCE(btrim(@threshold::text), '') <> ''
         THEN 'fixture' || regexp_replace(regexp_replace(btrim(@threshold::text),
                                  'fixture', 'fixture'), 'fixture', '') ||
              CASE WHEN btrim(COALESCE(@threshold_source::text, '')) = 'fixture'
                   THEN 'fixture' ELSE '' END
         ELSE '' END ||
    CASE WHEN COALESCE(btrim(@shortfall_text::text), '') = '' THEN ''
         WHEN btrim(@shortfall_text::text) = '1'              THEN E'fixture' || 'fixture'
         ELSE E'fixture' || 'fixture' || btrim(@shortfall_text::text) END ||
  CASE WHEN COALESCE(btrim(@variant_url::text), '') <> ''
       THEN E'fixture' || 'fixture' || btrim(@variant_url::text)
       ELSE '' END ||
  E'fixture' ||
  CASE WHEN COALESCE(btrim(@stock_updated_at::text), '') <> ''
       THEN 'fixture' || btrim(@stock_updated_at::text)
       ELSE to_char(now() AT TIME ZONE 'fixture', 'fixture') || 'fixture'
  END
  AS message

-- fixture postgresql-ebee4c5412f7afc95a48
SELECT CASE
         WHEN btrim(COALESCE(@event_topic::text, '')) LIKE 'fixture' THEN 'fixture'
         WHEN nullif(btrim(COALESCE(@event_topic::text, '')), '') IS NULL THEN 'fixture'
         ELSE 'fixture'
       END AS route

-- fixture postgresql-ec64051153617d0685a9
SELECT
  header.__id         AS __from_id,
  ws.__id             AS __id,
  ws.__destination_id AS __destination_id
FROM "**FixtureVariable1**" header
JOIN "**FixtureVariable2**" ws
  ON ws.key = '**FixtureVariable3**'
 AND ws.is_valid = 'fixture'
 AND ws.has_value = 'fixture'

-- fixture postgresql-f1f51a1d262347d053ed
SELECT
  header.__id   AS __from_id,
  b.__id::text  AS __id,
  NULL::text    AS __destination_id
FROM "__hss_alert_stock_alerts" header
JOIN "__hss_sapo_location_inventory_backfill" b
  ON b.id = header.location_id
 AND (b.__status & (2|4)) = 0
 AND nullif(btrim(b.last_pull), '') IS NOT NULL

-- fixture postgresql-fb8ac3283dcaf225f738
WITH clock AS (
  SELECT (extract(epoch from now()) * 1000)::bigint AS now_ms
),
tracked AS (
  SELECT
    t.alert_state,
    t.location_name,
    c.now_ms - t.__updated_at                             AS in_state_ms,
    (e.item_id IS NOT NULL)                              AS never_delivered
  FROM "**FixtureVariable1**" t
  CROSS JOIN clock c
  LEFT JOIN __hx_items_queue_error e
         ON e.object_id = '**FixtureVariable2**'::uuid
        AND e.item_id   = t.__id
  WHERE t.__status & (2|4) = 0
    AND t.__updated_at IS NOT NULL
    AND t.alert_state IN ('fixture', 'fixture', 'fixture')
    AND EXISTS (
      SELECT 1
      FROM "**FixtureVariable3**" b
      WHERE b.id = t.location_id
        AND (b.__status & (2|4)) = 0
        AND nullif(btrim(b.last_pull), '') IS NOT NULL
    )
)
SELECT
  count(*)::int                                                    AS total_count,
  count(*) FILTER (WHERE alert_state = 'fixture')::int            AS negative_count,
  count(*) FILTER (WHERE alert_state = 'fixture')::int                 AS out_count,
  count(*) FILTER (WHERE alert_state = 'fixture')::int                 AS low_count,
  count(*) FILTER (WHERE alert_state = 'fixture'
                     AND in_state_ms > 100000000)::int             AS negative_stale_count,
  count(*) FILTER (WHERE alert_state = 'fixture'
                     AND in_state_ms > 100000000)::int             AS out_stale_count,
  count(*) FILTER (WHERE alert_state = 'fixture'
                     AND in_state_ms > 100000000)::int             AS low_stale_count,
  count(*) FILTER (WHERE never_delivered)::int                     AS undelivered_count,
  count(DISTINCT location_name)::int                               AS branch_count
FROM tracked;

-- fixture postgresql-fc9768127d2eb8aeb548
WITH sa AS (
  SELECT
    a.variant_id, a.location_id, a.inventory_level_id,
    a.sku, a.product_name, a.variant_title,
    a.location_name, a.location_code,
    a.on_hand, a.available, a.variant_url
  FROM "**FixtureVariable1**" a
  WHERE (a.__status & (2|4)) = 0
    AND NULLIF(btrim(@sku::text), '') IS NOT NULL
    AND btrim(a.sku) = btrim(@sku::text)
    AND (btrim(COALESCE(@location_id::text, '')) = ''
         OR a.location_id = btrim(@location_id::text))
),
res AS (
  SELECT
    sa.*,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "**FixtureVariable2**" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(sa.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(sa.sku)
        AND btrim(COALESCE(st.location_id, '')) = btrim(sa.location_id)) AS sku_location_threshold,
    (SELECT max(NULLIF(btrim(st.threshold), ''))
       FROM "**FixtureVariable2**" st
      WHERE (st.__status & (2|4)) = 0
        AND NULLIF(btrim(sa.sku), '') IS NOT NULL
        AND btrim(st.sku) = btrim(sa.sku)
        AND btrim(COALESCE(st.location_id, '')) = '')                    AS sku_any_threshold,
    (SELECT max(NULLIF(btrim(lt.threshold), ''))
       FROM "**FixtureVariable3**" lt
      WHERE (lt.__status & (2|4)) = 0
        AND lt.location_id = sa.location_id)                             AS location_threshold
  FROM sa
),
eff AS (
  SELECT
    res.*,
    COALESCE(sku_location_threshold, sku_any_threshold, location_threshold, '1') AS new_threshold,
    CASE
      WHEN sku_location_threshold IS NOT NULL THEN 'fixture'
      WHEN sku_any_threshold    IS NOT NULL THEN 'fixture'
      ELSE 'fixture'
    END                                                                      AS new_source
  FROM res
),
g AS (
  SELECT
    eff.*,
    COALESCE(btrim(COALESCE(available, ''))     ~ 'fixture', false) AS available_ok,
    COALESCE(btrim(COALESCE(new_threshold, '')) ~ 'fixture', false) AS threshold_ok
  FROM eff
)
SELECT
  variant_id, location_id, inventory_level_id,
  sku, product_name, variant_title,
  location_name, location_code,
  on_hand, available, variant_url,
  new_threshold AS threshold,
  new_source    AS threshold_source,
  CASE
    WHEN NOT available_ok                                      THEN 'fixture'
    WHEN btrim(available)::numeric < 0                         THEN 'fixture'
    WHEN btrim(available)::numeric = 0                         THEN 'fixture'
    WHEN threshold_ok
     AND btrim(available)::numeric <= btrim(new_threshold)::numeric THEN 'fixture'
    ELSE 'fixture'
  END                                                          AS alert_state
FROM g

