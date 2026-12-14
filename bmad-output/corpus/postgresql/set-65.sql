-- fixture postgresql-7dc854239e6523d84704
SELECT CASE
         WHEN COUNT(*) = 0 THEN '1'
         ELSE LEAST(
                MAX(CASE WHEN btrim(COALESCE(p.updated_at, '')) ~ 'fixture'
                         THEN btrim(p.updated_at)::bigint END),
                NULLIF(btrim(COALESCE(@last_pull_time, '')), '')::bigint
              )::text
       END AS effective_from
FROM "**FixtureVariable1**" p
WHERE (p.__status & 2) = 0

-- fixture postgresql-ded3d5339415438da61e
SELECT CASE
         WHEN COUNT(*) = 0
           THEN NULLIF(btrim(COALESCE(@lookback_floor, '')), '')
         ELSE LEAST(
                GREATEST(
                  MAX(CASE WHEN btrim(COALESCE(p.updated_at, '')) ~ 'fixture'
                           THEN btrim(p.updated_at)::bigint END),
                  NULLIF(btrim(COALESCE(@lookback_floor, '')), '')::bigint
                ),
                NULLIF(btrim(COALESCE(@last_pull_time, '')), '')::bigint
              )::text
       END AS effective_from
FROM "**FixtureVariable1**" p
WHERE (p.__status & 2) = 0

