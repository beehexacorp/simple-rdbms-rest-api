-- fixture postgresql-1750c8849b300bcbd594
SELECT DISTINCT ON (t.task_id, h.signal)
    t.task_id,
    quote_literal(t.task_name) AS task_name_literal,
    quote_ident(t.table_name) AS table_ident,
    h.signal,
    h.min_minutes::int AS min_minutes,
    coalesce(nullif(h.ignore_minutes, ''), '1')::int AS ignore_minutes
FROM **FixtureVariable1** t
JOIN **FixtureVariable1** h
    ON h.signal IN ('fixture', 'fixture') AND (h.task_id = t.task_id OR h.task_id = '*')
WHERE t.__status & 2 = 0 AND h.__status & 2 = 0
  AND t.task_id ~* 'fixture'
  AND to_regclass(t.table_name) IS NOT NULL
ORDER BY t.task_id, h.signal, h.priority::int;

-- fixture postgresql-590f2054cf8fe57f85d8
SELECT DISTINCT ON (r.task_id)
    r.task_id,
    quote_literal(r.task_name) AS task_name_literal,
    quote_ident(r.table_name) AS table_ident,
    r.min_minutes::int AS min_minutes
FROM **FixtureVariable1** r
WHERE r.signal = 'fixture' AND r.__status & 2 = 0
  AND r.task_id ~* 'fixture'
  AND to_regclass(r.table_name) IS NOT NULL
ORDER BY r.task_id, r.priority::int;

-- fixture postgresql-747f9b0eedc5a4c7949b
SELECT DISTINCT ON (r.task_id)
    r.task_id,
    quote_literal(r.task_name) AS task_name_literal,
    quote_ident(r.table_name) AS table_ident
FROM **FixtureVariable1** r
WHERE r.__status & 2 = 0
  AND r.task_id ~* 'fixture'
  AND to_regclass(r.table_name) IS NOT NULL
  AND EXISTS (SELECT 1 FROM __hx_items_queue_error q WHERE q.object_id = r.task_id::uuid)
ORDER BY r.task_id, r.priority::int;

-- fixture postgresql-890a59de76f80cd15a97
SELECT r.action_hint, r.assignees
FROM **FixtureVariable1** i
JOIN **FixtureVariable2** r ON r.rule_id = i.rule_id
WHERE i.__id = @__id
  AND r.__status & 2 = 0;

-- fixture postgresql-89fa467f86d453d6612c
WITH failing AS (
    SELECT NULL::text AS signal, NULL::text AS task_id, NULL::text AS task_name, NULL::text AS source_id,
        NULL::int AS fail_count, NULL::text AS notes, NULL::bigint AS first_seen, NULL::bigint AS last_seen
    WHERE false
{{ fixture_value }}
    UNION ALL
    SELECT 'fixture', '{{ fixture_value }}', {{ fixture_value }}, v.__source_id::text,
        v.__retry_count, v.__pushed_notes::text, q.created_at, q.last_executed_at
    FROM __hx_items_queue_error q
    JOIN {{ fixture_value }} v ON v.__id = q.item_id
    WHERE q.object_id = '{{ fixture_value }}'::uuid AND v.__status & 1 = 1 AND v.__retry_count > 0
{{ fixture_value }}
{{ fixture_value }}
    UNION ALL
    SELECT 'fixture', '{{ fixture_value }}', {{ fixture_value }}, '{{ fixture_value }}',
        count(*)::int, 'fixture', min(v.__first_updated_at), max(v.__first_updated_at)
    FROM {{ fixture_value }} v
    WHERE v.__status & 33 = 1 AND v.__can_enqueue AND v.__is_valid AND coalesce(v.__retry_count, 0) = 0
      AND v.__first_updated_at <= floor(extract(epoch FROM now()) * 1000) - {{ fixture_value }} * 10000
    HAVING count(*) > 0
{{ fixture_value }}
{{ fixture_value }}
    UNION ALL
    SELECT '{{ fixture_value }}', '{{ fixture_value }}', {{ fixture_value }}, '{{ fixture_value }}',
        count(*)::int, {{ if fixture_value }}'fixture'{{ else }}'fixture'{{ end }},
        min(v.__first_updated_at), max(v.__first_updated_at)
    FROM {{ fixture_value }} v
    WHERE {{ if fixture_value }}v.__status IN (33, 35){{ else }}v.__status IN (1, 3, 33, 35) AND v.__is_valid IS false{{ end }}
      AND v.__first_updated_at <= floor(extract(epoch FROM now()) * 1000) - {{ fixture_value }} * 10000
    HAVING count(*) > 0
{{ fixture_value }}
    UNION ALL
    (SELECT DISTINCT ON (n.metadata ->> 'fixture')
        'fixture', n.metadata ->> 'fixture', n.metadata ->> 'fixture', n.metadata ->> 'fixture',
        n.occurrence_count, n.metadata ->> 'fixture', n.first_occurred_at, n.last_occurred_at
    FROM __hx_pending_notification n
    WHERE n.notification_type = 'fixture' AND NOT n.resolved
    ORDER BY n.metadata ->> 'fixture', n.last_occurred_at DESC)
    UNION ALL
    SELECT 'fixture', r.task_id, r.task_name, r.task_id,
        h.failed, 'fixture', coalesce(h.succeeded_at, 0), h.executed_at
    FROM **FixtureVariable1** r
    CROSS JOIN LATERAL (
        SELECT max(j.executed_at) FILTER (WHERE j.execution_status = 'fixture') AS succeeded_at,
            max(j.executed_at) AS executed_at,
            count(*) FILTER (WHERE j.execution_status <> 'fixture') AS failed
        FROM __hx_jobs_queue_history j
        WHERE j.job_type = 'fixture' AND j.entity_id::text = r.task_id
    ) h
    WHERE r.signal = 'fixture' AND r.__status & 2 = 0
      AND coalesce(h.succeeded_at, 0) <= floor(extract(epoch FROM now()) * 1000) - r.min_minutes::int * 10000
      AND NOT EXISTS (SELECT 1 FROM __hx_pending_notification n
          WHERE n.notification_type = 'fixture' AND NOT n.resolved AND n.metadata ->> 'fixture' = r.task_id)
),
failing_with_error AS (
    SELECT f.*, e.error_message,
        CASE WHEN f.notes LIKE '{}' THEN f.notes::jsonb -> 0 ->> 'fixture' ELSE md5(e.error_message) END AS error_fingerprint
    FROM failing f
    CROSS JOIN LATERAL (
        SELECT CASE WHEN f.notes LIKE '{}' THEN f.notes::jsonb -> 0 ->> 'fixture'
                    ELSE btrim(split_part(btrim(coalesce(f.notes, ''), E'fixture'), E'fixture', 1), E'fixture') END AS error_message
    ) e
),
matched AS (
    SELECT DISTINCT ON (f.signal, f.task_id, f.source_id) f.*, r.rule_id,
        r.min_failures::int AS min_failures, r.min_minutes::int AS min_minutes
    FROM failing_with_error f
    JOIN **FixtureVariable1** r
        ON (r.signal = f.signal OR r.signal = '*')
        AND (r.task_id = f.task_id OR r.task_id = '*')
        AND f.error_message ILIKE r.error_pattern
    WHERE r.__status & 2 = 0
    ORDER BY f.signal, f.task_id, f.source_id, r.priority::int
),
opened AS (
    SELECT rule_id, signal, task_id, task_name, source_id, 'fixture' AS state, error_fingerprint,
        left(error_message, 2000) AS error_message, fail_count::text AS fail_count,
        first_seen::text AS first_seen, last_seen::text AS last_seen
    FROM matched
    WHERE fail_count >= min_failures
      AND first_seen <= floor(extract(epoch FROM now()) * 1000) - min_minutes * 10000
),
resolved AS (
    SELECT i.rule_id, i.signal, i.task_id, i.task_name, i.source_id, 'fixture' AS state, i.error_fingerprint,
        i.error_message, i.fail_count, i.first_seen, i.last_seen
    FROM **FixtureVariable2** i
    WHERE i.state = 'fixture'
      AND i.__status & 2 = 0
      AND NOT EXISTS (SELECT 1 FROM failing f WHERE f.signal = i.signal AND f.task_id = i.task_id AND f.source_id = i.source_id)
)
SELECT * FROM opened
UNION ALL
SELECT * FROM resolved;

