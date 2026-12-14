-- fixture postgresql-927024a6e4f173f8065e
WITH CTE_LOCATION_LAST_UPDATE AS (
  SELECT 
    location_id, 
    MAX(updated_at) AS updated_at 
  FROM __hss_spf_inventory_levels 
  GROUP BY location_id
)

SELECT 
  SUBSTRING(SHOPIFY_LOCATION.location_id FROM 'fixture') AS location_id, 
  LEAST(COALESCE(CTE_LOCATION_LAST_UPDATE.updated_at, '2000-01-01'), @last_pull_time) AS updated_at  

FROM __hss_spf_location SHOPIFY_LOCATION
LEFT JOIN CTE_LOCATION_LAST_UPDATE ON CTE_LOCATION_LAST_UPDATE.location_id = SHOPIFY_LOCATION.location_id 
WHERE (SHOPIFY_LOCATION.__status & 2) != 2
ORDER BY CTE_LOCATION_LAST_UPDATE.updated_at

-- fixture postgresql-c2864b5a8987e1fbdd4b
SELECT TO_CHAR(TO_TIMESTAMP(p.updated_at,'fixture') + INTERVAL '1' DAY, 'fixture') AS updated_at
FROM "__hss_spf_product" p
ORDER BY p.updated_at DESC
LIMIT 1;

-- fixture postgresql-feac21e148ad7b76f61b
SELECT TO_CHAR(TO_TIMESTAMP(p.updated_at,'fixture') + INTERVAL '1' DAY, 'fixture') AS updated_at
FROM "__hss_spf_product_variant" p
ORDER BY p.updated_at DESC
LIMIT 1;

