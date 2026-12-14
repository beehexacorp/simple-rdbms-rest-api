-- fixture postgresql-084aa40c6a89a8235894
SELECT l.id                     AS location_id,
       l.admin_graphql_api_id   AS admin_graphql_api_id,
       COALESCE(sweep.last_pull_time, '**FixtureVariable1**') AS last_pull_time
FROM **FixtureVariable2** l
LEFT JOIN **FixtureVariable3** sweep
       ON sweep.location_id = l.id
      AND (sweep.__status & 2) != 2
WHERE (l.__status & 2) != 2

-- fixture postgresql-16cd580adf364ef83f7f
SELECT __id
FROM **FixtureVariable1** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND owner_id = @product_id;
SELECT __id
FROM **FixtureVariable2** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND product_id = @product_id;
SELECT __id
FROM **FixtureVariable3** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND product_id = @product_id;

-- fixture postgresql-1906fe85f998f4006579
SELECT CASE WHEN updated_at::timestamptz >= @__updated_at::timestamptz THEN 1 ELSE 0 END AS message_is_late,
      CASE WHEN __status & 1 != 0 THEN 1 ELSE 0 END                             AS inventory_disconnected
FROM **FixtureVariable1**
WHERE location_id = @__location_id
  AND inventory_item_id = @__inventory_item_id
LIMIT 1;
SELECT 1 AS pulled
FROM **FixtureVariable1**
WHERE location_id = @__location_id
LIMIT 1

-- fixture postgresql-1cd07d940c4d0f776d6a
SELECT __id
FROM **FixtureVariable1** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND owner_id = @customer_id;
SELECT __id
FROM **FixtureVariable2** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND customer_id = @customer_id;

-- fixture postgresql-22520dfa7a1ae8b12fcf
UPDATE **FixtureVariable1**
SET last_pull_time = @last_pull_time
WHERE (__status & 2) != 2;
SELECT 1;

-- fixture postgresql-2b3563917a0e058823c6
SELECT __id
FROM **FixtureVariable1** 
WHERE __status & 2 != 2
  AND id = @product_id;
SELECT __id
FROM **FixtureVariable2** 
WHERE __status & 2 != 2
  AND owner_id = @product_id;
SELECT __id
FROM **FixtureVariable3** 
WHERE __status & 2 != 2
  AND product_id = @product_id;
SELECT __id
FROM **FixtureVariable4** 
WHERE __status & 2 != 2
  AND product_id = @product_id;

-- fixture postgresql-2b8b120b65d94df70ee6
SELECT __id AS customer_id 
FROM **FixtureVariable1** 
WHERE id = @customer_id 
LIMIT 1;

-- fixture postgresql-4924c6ff3eb545faaa27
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
SELECT __id
FROM **FixtureVariable3**
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable4**
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable5**
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-4d114b74b97d137fa9d1
SELECT __id
FROM **FixtureVariable1** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND owner_id = @variant_id;
SELECT __id
FROM **FixtureVariable2** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND variant_id = @variant_id;

-- fixture postgresql-628ea8a98843c5525429
SELECT TRIM(topic)                                                  AS topic,
       COALESCE(NULLIF(TRIM(format), ''), 'fixture')                    AS format,
       COALESCE(NULLIF(TRIM(metafield_namespaces), ''), '')          AS metafield_namespaces,
       CASE
          WHEN (__status & 2) = 0
            THEN 'fixture'
          ELSE 'fixture'
       END                                                          AS is_enable
FROM **FixtureVariable1**
WHERE COALESCE(NULLIF(TRIM(topic), ''), '') <> ''

-- fixture postgresql-6c86562269c720e92920
SELECT __id
FROM **FixtureVariable1** 
WHERE __status & 2 != 2
  AND owner_id = @customer_id;
SELECT __id
FROM **FixtureVariable2** 
WHERE __status & 2 != 2
  AND customer_id = @customer_id;
SELECT __id
FROM **FixtureVariable3** 
WHERE __status & 2 != 2
  AND customer_id = @customer_id;

-- fixture postgresql-729da009ea41c62843c2
SELECT TRIM(BOTH 'fixture' FROM TO_JSON(LEAST(COALESCE(p.updated_at::timestamptz, '**FixtureVariable1**'::timestamptz), @last_pull_time::timestamptz))::varchar) AS last_updated_at
FROM **FixtureVariable2** p
ORDER BY p.updated_at desc
LIMIT 1;

-- fixture postgresql-885a708600d0daf56014
SELECT __id
FROM **FixtureVariable1** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND owner_id = @location_id;

-- fixture postgresql-9109e11edf6e01559a3e
SELECT __id
FROM **FixtureVariable1**
WHERE __status & 2 != 2
  AND id = @order_id;
SELECT __id
FROM **FixtureVariable2**
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable3**
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable4**
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable5**
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable6**
WHERE __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-941afec2d48d8f8a8aa5
SELECT TO_CHAR((LEAST(COALESCE(updated_at::timestamptz, '**FixtureVariable1**'::timestamptz), @last_pull_time::timestamptz)), 'fixture') AS updated_at
from **FixtureVariable2** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-9e006343c65bcbc57f05
WITH location_last_update AS (
  SELECT location_id, MAX(updated_at) AS updated_at 
  FROM **FixtureVariable1**
  WHERE (__status & 2) != 2
  GROUP BY location_id
)
SELECT location_to_pull.location_id AS location_id, 
       TO_CHAR(LEAST(COALESCE(location_last_update.updated_at::timestamptz, '**FixtureVariable2**'::timestamptz), location_to_pull.last_pull_time::timestamptz), 'fixture') AS updated_at,
       location_to_pull.admin_graphql_api_id AS admin_graphql_api_id
FROM **FixtureVariable3** location_to_pull
LEFT JOIN location_last_update
    ON location_last_update.location_id = location_to_pull.location_id 
WHERE (location_to_pull.__status & 2) != 2
ORDER BY location_last_update.updated_at

-- fixture postgresql-9f9a29dae76ba0c51697
SELECT __id AS order_id
FROM **FixtureVariable1**
WHERE id = @order_id
LIMIT 1;

-- fixture postgresql-a9b87d1bd339eef7aac5
SELECT __id
FROM **FixtureVariable1** 
WHERE product_id = @product_id;

-- fixture postgresql-ae40fbdc5a22c93a6111
SELECT __id
FROM **FixtureVariable1** 
WHERE __status & 2 != 2
  AND id = @variant_id;
SELECT __id
FROM **FixtureVariable2** 
WHERE __status & 2 != 2
  AND owner_id = @variant_id;
SELECT __id
FROM **FixtureVariable3** 
WHERE __status & 2 != 2
  AND variant_id = @variant_id;

-- fixture postgresql-c60db49646997dc9ab74
UPDATE **FixtureVariable1**
SET last_pull_time = @last_pull_time
WHERE location_id = @location_id;
SELECT 1;

-- fixture postgresql-c8970ff16c137447ad73
SELECT __id AS product_id 
FROM **FixtureVariable1** 
WHERE id = @product_id 
LIMIT 1;

