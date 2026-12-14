-- fixture postgresql-0015d30879be994fd806
select
  case
      when c_user.company_id is not null 
          then com.__destination_id
        else c.__destination_id
      end as netsuite_customer_id
from "__hss_magento_sales_order_payment" p
left join "__hss_magento_salesorder" o on p.order_id = o.id
left join "__hss_magento_customer" c on o.customer_id = c.id
LEFT JOIN __hss_magento_customer_company c_user on c.id = c_user.id
left join __hss_magento_company com on c_user.company_id = com.id
where p.__id = @__id

-- fixture postgresql-00325f857e01ce87a3e8
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.inventory_id = s.inventory_id

-- fixture postgresql-0080f612ee59b02ec541
SELECT o.order_name                                   AS order_document_name,
       o.currency                                     AS order_currency,
       o.presentment_currency                         AS order_presentment_currency,
       NULLIF(o.total_price, '')::numeric             AS order_document_total,
       NULLIF(o.total_price, '')::numeric             AS order_rate_shop,
       NULLIF(o.total_price_presentment, '')::numeric AS order_rate_presentment,
       p.paid                                         AS order_paid,
       p.paid_presentment                             AS order_paid_presentment,
       p.transactions                                 AS order_paid_transactions
FROM **FixtureVariable1** t
      JOIN **FixtureVariable2** o ON o.order_id = t.order_id
      LEFT JOIN LATERAL (
        SELECT SUM(NULLIF(x.amount, '')::numeric)             AS paid,
               SUM(NULLIF(x.presentment_amount, '')::numeric) AS paid_presentment,
               string_agg('fixture' || COALESCE(x.gateway, '') || 'fixture' || COALESCE(x.amount, '') || 'fixture'
                            || COALESCE(x.presentment_amount, '') || 'fixture', E'fixture' ORDER BY x.processed_at) AS transactions
        FROM **FixtureVariable1** x
        WHERE x.order_id = t.order_id AND lower(x.kind) = 'fixture' AND (x.status IS NULL OR x.status = '' OR lower(x.status) = 'fixture')
      ) p ON true
WHERE t.__id = @__id

-- fixture postgresql-00b3a2ddc77e0c084400
SELECT p.item_no,
      v.product_id,
      'fixture'    AS key,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN p.height != '1'
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.height, '.', ''), ',', '.') AS numeric), 1),
                            'fixture') END,
            CASE
              WHEN p.width != '1'
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.width, '.', ''), ',', '.') AS numeric), 1),
                            'fixture') END,
            CASE
              WHEN p.depth != '1'
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.depth, '.', ''), ',', '.') AS numeric), 1),
                            'fixture') END,
            CASE
              WHEN p.net_weight != '1'
                THEN CONCAT('fixture',
                            ROUND(CAST(p.net_weight AS numeric), 1),
                            'fixture') END
            ],
          ', '
      )                        AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'        AS key,
      CONCAT(
          CASE
            WHEN p.measure_height != '1' AND p.measure_height IS NOT NULL
              THEN CONCAT('fixture', p.measure_height, 'fixture')
            ELSE '' END,
          CASE
            WHEN p.measure_width != '1' AND p.measure_width IS NOT NULL
              THEN CONCAT('fixture', p.measure_width, 'fixture')
            ELSE '' END,
          CASE
            WHEN p.measure_length != '1' AND p.measure_length IS NOT NULL
              THEN CONCAT('fixture', p.measure_length, 'fixture')
            ELSE '' END,
          CASE
            WHEN p.measure_cubage != '1' AND p.measure_cubage IS NOT NULL
              THEN CONCAT('fixture', p.measure_cubage, 'fixture')
            ELSE '' END,
          CASE
            WHEN p.measure_weight != '1' AND p.measure_weight IS NOT NULL
              THEN CONCAT('fixture', p.measure_weight, 'fixture')
            ELSE '' END
      )                        AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'              AS key,
      COALESCE(p.size, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                    AS key,
      COALESCE(p.recommended_agegroup, '') AS value,
      'fixture'             AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'      AS key,
      CASE
        WHEN p.age IS NOT NULL THEN
          CONCAT(REGEXP_REPLACE(TRIM(REGEXP_REPLACE(COALESCE(p.age, ''), '{}', ' ','fixture')), 'fixture', '_', 'fixture'), 'fixture')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'          AS key,
      COALESCE(p.age_description, '') AS value,
      'fixture'        AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                  AS key,
      COALESCE(p.quality_description, '') AS value,
      'fixture'            AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                          AS key,
      COALESCE(p.filling_description, '') AS value,
      'fixture'            AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                AS key,
      COALESCE(p.item_no, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'          AS key,
      CASE
        WHEN p.wash IS NOT NULL THEN
          CONCAT(REGEXP_REPLACE(TRIM(REGEXP_REPLACE(COALESCE(p.wash, ''), '{}', ' ','fixture')), 'fixture', '_', 'fixture'), 'fixture')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'               AS key,
      COALESCE(p.wash_description, '') AS value,
      'fixture'         AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'    AS key,
      CASE
        WHEN p.conformity IS NOT NULL THEN
          ARRAY_TO_STRING(
              ARRAY(
                  SELECT CONCAT(element, 'fixture')
                  FROM UNNEST(STRING_TO_ARRAY(p.conformity, ',')) AS element
              ), ','
          )
        ELSE ''
        END                    AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'               AS key,
      COALESCE(p.conformity_description, '') AS value,
      'fixture'               AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'           AS key,
      COALESCE(p.related_item, '') AS value,
      'fixture'     AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'     AS key,
      CASE
        WHEN p.fsc_claim IS NOT NULL THEN
          CONCAT(REGEXP_REPLACE(TRIM(REGEXP_REPLACE(COALESCE(p.fsc_claim, ''), '{}', ' ','fixture')), 'fixture', '_', 'fixture'), 'fixture')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                                                   AS key,
      CASE WHEN p.b2c_saleable = 'fixture' THEN 'fixture' ELSE 'fixture' END AS value,
      'fixture'                                     AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'              AS key,
      COALESCE(p.hs_code, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no

-- fixture postgresql-00dc076a15ea0988fc49
WITH cte AS (SELECT hsc.display_name                        as shopify_customer_name,
                    ARRAY_TO_STRING(
                        ARRAY [
                          
                          ],
                        CONCAT(CHR(13), CHR(10))
                    )                                       as issues,
                    hsc.id                                  as shopify_customer_id,
                    hsc.email                               as shopify_customer_email,
                    hmbc.customer_no                        as bc_customer_number,
                    hmbc.bill_to_customer_no                as bc_bill_to_customer_number,
                    hmbc.email                              as bc_customer_email,
                    hmbc.active                             as bc_customer_is_active
            FROM __hss_spf_customers hsc
                    JOIN __hss_ms_bc_customers hmbc
                        ON COALESCE(hmbc.bill_to_customer_no, hmbc.customer_no) = hsc.company_ext_id
                    JOIN __hss_spf_company_locations hscl
                        ON hscl.company_external_id = hsc.company_ext_id)
SELECT *
FROM cte
WHERE LENGTH(issues) > 0

-- fixture postgresql-00fc8c94707e4ed0f1e9
SELECT wodate
FROM __hss_tiremaster_invoices i
ORDER BY i.wodate::timestamptz DESC
LIMIT 1;

-- fixture postgresql-0106b0a703a3c8f5efb9
SELECT v.tracking_nbr AS nbrs
FROM **FixtureVariable1** v
WHERE EXISTS (
  SELECT 1 
  FROM **FixtureVariable2** c 
  WHERE  c.order_nbr = v.order_nbr AND c.__id = @__id
)

-- fixture postgresql-0115da2fa652882243fd
SELECT
    s.customer_no,
    s.email,
    s.first_name,
    s.last_name,
    s.active,
    s.tags
FROM __hss_hexasync_shopify_customers s
JOIN __hss_spf_customers p
    ON lower(s.email) = lower(p.email)
WHERE s.email IS NOT NULL
    AND s.active = '1'
    AND p.company_id IS NULL
    AND (p.tags NOT ILIKE 'fixture' OR p.tags IS NULL)
    AND (s.__status & (2|4)) = 0
    AND (p.__status & (2|4)) = 0

-- fixture postgresql-0164f20f7f23a62b5cb0
SELECT p.__source_id                       AS bc_product_id,
      v.id                                AS shopify_product_id,
      COALESCE(p.item_no, '')             AS sku,
      MAX(COALESCE(p.rrp_eur_price, '1')) AS price,
      MAX(COALESCE(p.unit_price, '1'))    AS dkk_price
FROM __hss_bc_product p
      LEFT JOIN __hss_shopify_product_variants v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
  GROUP BY p.__source_id, p.item_no, v.id, v.updated_at
ORDER BY v.updated_at DESC
limit 1

-- fixture postgresql-016f51cd428e7c15ee6b
SELECT
  (
    SELECT TRIM(e.email)
    FROM "__hss_dataforma_emails" e
    WHERE TRIM(e.contact_id) = TRIM(@id)
      AND COALESCE(TRIM(e.email), '') <> ''
    ORDER BY NULLIF(TRIM(e.id), '')::bigint
    LIMIT 1
  ) AS acu_email,
  (
    SELECT TRIM(p.formatted_phone_number)
    FROM "__hss_dataforma_phones" p
    WHERE LOWER(TRIM(p.root_root)) = 'fixture'
      AND TRIM(p.root_id) = TRIM(@id)
      AND COALESCE(TRIM(p.formatted_phone_number), '') <> ''
      AND LOWER(COALESCE(TRIM(p.private), 'fixture')) <> 'fixture'
    ORDER BY NULLIF(TRIM(p.id), '')::bigint
    LIMIT 1
  ) AS acu_phone1;

-- fixture postgresql-0174284e0bd6538d3e4e
select p.record_date
from __hss_syteline_category_types p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-017813a04469934b4b9d
select 
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "__hss_hs_spf_shopify_products" s
where not exists (
  select 1
  from "schema_excluded_product_syncing" m
  where m.inventory_id = s.sku
    and m.__is_enabled is true
)

-- fixture postgresql-01ce52654324a5c6ede9
SELECT COALESCE(psp.unit_price, '1') AS price
FROM __hss_ms_bc_sales_prices psp
      LEFT JOIN schema_sales_code_catalog_mapping m
                ON psp.sales_code = m.bc_sales_code
                  AND LOWER(m.bc_is_default_price) = 'fixture'
WHERE psp.item_no = @item_no
  AND m.bc_sales_code IS NOT NULL

-- fixture postgresql-021a4341e190dd117ef3
SELECT COALESCE(UPPER(p.inventory_id), 'fixture')                    AS item_sku,
      COALESCE(UPPER(p.description), l.line_item_sku, l.line_item_name)   AS line_description,
      l.line_item_quantity                                                AS item_qty_ordered,
      l.line_item_price::numeric                                          AS item_price
FROM __hss_shopify_sales_order_line_items l
      LEFT JOIN __hss_acu_stock_items p ON lower(l.line_item_sku) = lower(p.inventory_id)
WHERE EXISTS (SELECT 1
              FROM __hss_shopify_sales_order o
              WHERE o.order_id = l.order_id
                AND o.__id = @__id)
      AND l.line_item_id IS NOT NULL

-- fixture postgresql-02441b0db46ac78b02b7
SELECT TRIM(BOTH 'fixture' FROM to_json(NOW())::varchar) AS start_time;

-- fixture postgresql-02481a4ae134b66fafe4
SELECT c.alt_number AS business_account
FROM __hss_dataforma_companies c
WHERE c.id = @company_id;

-- fixture postgresql-0248383d7ca8990d93c2
SELECT NULLIF(value, '') AS invoices_from_date
FROM **FixtureVariable1**
WHERE UPPER(area) = 'fixture'
  AND UPPER(key) = 'fixture'
LIMIT 1

-- fixture postgresql-02705e5df07aa6960694
select 
  s.__id as __from_id,
  c.__id as __id,
  c.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" c on c.__destination_id = s.customer_contact_company_id
where s.customer_contact_company_id <> ''

-- fixture postgresql-027a9f316d2214e6bcac
select 
  i.__id as __from_id,
  p.__id,
  p.id        as __destination_id
from "**FixtureVariable1**" i
left join "**FixtureVariable2**" p on i.itemid = p.sku

-- fixture postgresql-02e65694bc17e4c0a094
select 
  s.__id as __from_id,
  case when wc.customer_number is not null or nullif(trim(coalesce(s.shipping_address_country_code, '')), '') is null then s.__id end as __id,
  case when wc.customer_number is not null or nullif(trim(coalesce(s.shipping_address_country_code, '')), '') is null then s.__id end as __destination_id
from "__hss_shopify_sales_order" s
left join "schema_webshop_customers" wc on wc.country_code = COALESCE(s.shipping_address_country_code, s.billing_address_country_code) and wc.__is_enabled = true
left join "__hss_ms_bc_customers" t on lower(t.email) = lower(s.email)

-- fixture postgresql-0312641ac0061e307432
select value as look_back_period
from __hss__profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-0327cabda4b0ccf72532
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_magento_company p
order by p.updated_at desc
limit 1;

-- fixture postgresql-034695226a7e37931426
SELECT v.country_code_2 AS shipping_address_country_code
FROM __hss_reference_country_code_mappings v
WHERE UPPER(v.country_code_3) = UPPER(@address_country_code)

-- fixture postgresql-03475af7bfbaef6784ed
SELECT
  v.sku,
  v.quantity::numeric             AS quantity,
  v.original_unit_price::numeric  AS unit_price,
  i.description,
  CASE WHEN i.__source_id IS NOT NULL
       THEN 'fixture' ELSE 'fixture' END AS __has_bc_item,
  CASE WHEN COALESCE(v.original_unit_price::numeric, 0) <= 0
       THEN 'fixture' ELSE 'fixture' END AS __has_zero_price
FROM "__hss_shopify_sales_order_line_items" v
LEFT JOIN "__hss_ms_bc_items" i
  ON v.sku = i.item_no
WHERE v.order_id = @order_id
  AND (v.__status & 2) = 0

-- fixture postgresql-03566d9a7a45d0717a8d
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_spf_refunded_sales_order_line_items
  ADD COLUMN IF NOT EXISTS line_item_restock_type varchar(10000);

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-037122dede6b5052506c
SELECT p.item_no,
      v.product_id,
      'fixture'                  AS key,
      CONCAT(
          CASE WHEN p.height != '1' THEN CONCAT('fixture', p.height, 'fixture') ELSE '' END,
          CASE WHEN p.width != '1' THEN CONCAT('fixture', p.width, 'fixture') ELSE '' END,
          CASE WHEN p.depth != '1' THEN CONCAT('fixture', p.depth, 'fixture') ELSE '' END,
          CASE WHEN p.net_weight != '1' THEN CONCAT('fixture', p.net_weight, 'fixture') ELSE '' END
      )                        AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'        AS key,
      CONCAT(
          CASE
            WHEN p.measure_height != '1' AND p.measure_height IS NOT NULL
              THEN CONCAT('fixture', p.measure_height, 'fixture')
            ELSE '' END,
          CASE
            WHEN p.measure_width != '1' AND p.measure_width IS NOT NULL 
              THEN CONCAT('fixture', p.measure_width, 'fixture')
            ELSE '' END,
          CASE
            WHEN p.measure_length != '1' AND p.measure_length IS NOT NULL
              THEN CONCAT('fixture', p.measure_length, 'fixture')
            ELSE '' END,
          CASE
            WHEN p.measure_cubage != '1' AND p.measure_cubage IS NOT NULL
              THEN CONCAT('fixture', p.measure_cubage, 'fixture')
            ELSE '' END,
          CASE
            WHEN p.measure_weight != '1' AND p.measure_weight IS NOT NULL
              THEN CONCAT('fixture', p.measure_weight, 'fixture')
            ELSE '' END
      )                        AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'              AS key,
      COALESCE(p.size, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                    AS key,
      COALESCE(p.recommended_agegroup, '') AS value,
      'fixture'             AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'               AS key,
      CASE
        WHEN p.age IS NOT NULL AND p.age NOT IN (SELECT value FROM schema_excluded_metafield_values WHERE metafield_key = 'fixture') THEN
          CONCAT(REGEXP_REPLACE(TRIM(REGEXP_REPLACE(COALESCE(p.age, ''), '{}', ' ','fixture')), 'fixture', '_', 'fixture'), 'fixture')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'          AS key,
      CASE
        WHEN p.age IS NOT NULL AND p.age NOT IN (SELECT value FROM schema_excluded_metafield_values WHERE metafield_key = 'fixture') THEN
          p.age_description
        ELSE '' END            AS value,
      'fixture'        AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                  AS key,
      COALESCE(p.quality_description, '') AS value,
      'fixture'            AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                          AS key,
      COALESCE(p.filling_description, '') AS value,
      'fixture'            AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                AS key,
      COALESCE(p.item_no, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'          AS key,
      CASE
        WHEN p.wash IS NOT NULL THEN
          CONCAT(REGEXP_REPLACE(TRIM(REGEXP_REPLACE(COALESCE(p.wash, ''), '{}', ' ','fixture')), 'fixture', '_', 'fixture'), 'fixture')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'               AS key,
      COALESCE(p.wash_description, '') AS value,
      'fixture'         AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'    AS key,
      CASE
        WHEN p.conformity IS NOT NULL THEN
          ARRAY_TO_STRING(
              ARRAY(
                  SELECT CONCAT(element, 'fixture')
                  FROM UNNEST(STRING_TO_ARRAY(p.conformity, ', ')) AS element
                  WHERE element IN (SELECT conformity_value FROM bc_conformity_values)
              ), ', '
          )
        ELSE ''
        END                    AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'               AS key,
      COALESCE(p.conformity_description, '') AS value,
      'fixture'               AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture' AS key,
      ARRAY_TO_STRING(
          ARRAY(
              SELECT CONCAT(replace(element, ' ', '_'), 'fixture')
              FROM UNNEST(STRING_TO_ARRAY(p.conformity, ', ')) AS element
              WHERE element LIKE 'fixture'
          ), ', '
      )                        AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'               AS key,
      COALESCE(p.conformity_description, '') AS value,
      'fixture'               AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                              AS key,
      COALESCE(p.country_of_origin_name, '') AS value,
      'fixture'               AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'           AS key,
      COALESCE(p.related_item, '') AS value,
      'fixture'     AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'     AS key,
      CASE
        WHEN p.fsc_claim IS NOT NULL THEN
          CONCAT(REGEXP_REPLACE(TRIM(REGEXP_REPLACE(COALESCE(p.fsc_claim, ''), '{}', ' ','fixture')), 'fixture', '_', 'fixture'), 'fixture')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                                                   AS key,
      CASE WHEN p.b2c_saleable = 'fixture' THEN 'fixture' ELSE 'fixture' END AS value,
      'fixture'                                     AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'              AS key,
      COALESCE(p.hs_code, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT product_id, sku
                  FROM __hss_shopify_product_variants spv
                  WHERE sku = @item_no
                  ORDER BY updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no

-- fixture postgresql-0375b033cb51cda54b21
select o.id 	as magento_order_id
from "__hss_netsuite_itemfulfillment" f
left join "__hss_magento_salesorder" o on f.previousdoc = o."__destination_id" 
where f.__id = @__id

-- fixture postgresql-0379d95e6f61edb74d16
select
  s.__id as __from_id,
  case when upper(s.status) = 'fixture'
         and exists (select 1
                     from "__hss_shopify_product_variants" sv
                     join "__hss_shopify_product" p on p.id = sv.product_id
                     where upper(sv.sku) = upper(s.main_sku) and p.__status & 2 = 0)
       then v.__id end as __id,
  v.__destination_id
from "__hss_hs_spf_shopify_product_statuses" s
left join "__hss_hs_spf_product_variants" v on v.sku = s.main_sku

-- fixture postgresql-038223596a242d94c591
SELECT 
ti.invno              as tiremaster_invno,
case when ti.__destination_id is not null then 'fixture' else '' end as sync_status,
ti.cat                as tiremaster_cat,
ti.active             as tiremaster_status,
ti.name               as tiremaster_name,
case when ics.cat is not null then 'fixture' else '' end as cat_status, 
case when ti.cat = ics.cat then 'fixture' else 
  case when sp.sku is not null then sp.sku else 'fixture' end end as sku
FROM "__hss_tiremaster_inventories" ti
LEFT JOIN "__schema_ignore_categories" ics on ti.cat = ics.cat
LEFT JOIN "__hss_skulabs_products" sp on sp.sku = ti.invno
ORDER BY ti.invno
LIMIT @__limit

-- fixture postgresql-04034b5fa29ad4dd4e14
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS contact_default_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-044fe713c4600cd32b72
select to_char(to_timestamp(p.updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_netsuite_itemprice p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-047dbc096d7c47bd51af
-- fixture
SELECT
  s.__id                                                         AS __from_id,
  t.__id,
  r.acumatica_order_type,
  CASE WHEN r.auto_invoiced = 'fixture' THEN t.__destination_id END AS __destination_id
FROM **FixtureVariable1** s

-- fixture
LEFT JOIN **FixtureVariable2** t
  ON t.order_id = s.order_id

-- fixture
LEFT JOIN (
  SELECT DISTINCT ON (order_id)
    order_id,
    source,
    shipping_code
  FROM **FixtureVariable3**
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
) sl
  ON sl.order_id = t.order_id

-- fixture
LEFT JOIN LATERAL (
  SELECT r.sales_order_type, r.acumatica_order_type, r.auto_invoiced
  FROM **FixtureVariable4** r
  WHERE
    (SPLIT_PART(r.rule, '||', 1) = t.source_name OR SPLIT_PART(r.rule, '||', 1) = '*')
    AND (
      (SPLIT_PART(r.rule, '||', 2) = 'fixture' AND COALESCE(t.shipping_lines_source, sl.source) IS NULL) OR
      (SPLIT_PART(r.rule, '||', 2) = COALESCE(t.shipping_lines_source, sl.source)) OR
      (SPLIT_PART(r.rule, '||', 2) = '*')
    )
    AND (
      (SPLIT_PART(r.rule, '||', 3) = 'fixture' AND t.fulfillments_service IS NULL) OR
      (SPLIT_PART(r.rule, '||', 3) = t.fulfillments_service) OR
      (SPLIT_PART(r.rule, '||', 3) = '*')
    )
    AND (
      (SPLIT_PART(r.rule, '||', 4) = 'fixture' AND COALESCE(t.shipping_lines_code, sl.shipping_code) IS NULL) OR
      (SPLIT_PART(r.rule, '||', 4) = COALESCE(t.shipping_lines_code, sl.shipping_code)) OR
      (SPLIT_PART(r.rule, '||', 4) = '*')
    )
  ORDER BY r.priority
  LIMIT 1
) r ON TRUE

-- fixture postgresql-04a2b5df59215d3d3088
SELECT
    format(
        'fixture',
        COALESCE(v.shipping_address_address1, ''),
        COALESCE(v.shipping_address_address2, ''),
        COALESCE(v.shipping_address_city, ''),
        COALESCE(v.shipping_address_postcode, ''),
        COALESCE(v.shipping_address_region, ''),
        COALESCE(v.shipping_address_country, ''),
        COALESCE(v.shipping_address_company, ''),
        COALESCE(v.shipping_address_telephone, '')
    ) AS order_shipping_address_details
FROM __hss_magento_salesorder v
WHERE v.__id = @hss_id::uuid;

-- fixture postgresql-04a3ef00d44b46a1a05a
SELECT o.__id AS __from_id,
      o.__id,
      p.__id AS __destination_id
FROM __hss_shopify_sales_order o
LEFT JOIN __hss_shopify_sales_order_line_items l ON o.order_id = l.order_id
LEFT JOIN __hss_acu_stock_items p ON lower(l.line_item_sku) = lower(p.inventory_id) and p.item_status = 'fixture'
WHERE l.line_item_id IS NOT NULL

-- fixture postgresql-04ea1e9a2aa34d2a04b5
SELECT (NOT EXISTS(SELECT 1 FROM __hss_syteline_fsconfigs))::varchar AS is_full_pull

-- fixture postgresql-0546c3fad3781db84bd3
-- fixture
WITH normalized_payment_gateways AS (
  SELECT
    o.__id,
    o.order_name,
    o.source_name,

    -- fixture
    CASE
      WHEN ARRAY_LENGTH(STRING_TO_ARRAY(o.payment_gateway_names, ','), 1) = 1 THEN
        COALESCE(NULLIF(ARRAY [TRIM(o.payment_gateway_names)], ARRAY ['']), ARRAY ['fixture'])
      ELSE
        COALESCE(
          NULLIF(
            ARRAY(
              SELECT DISTINCT TRIM(pg)
              FROM UNNEST(STRING_TO_ARRAY(o.payment_gateway_names, ',')) AS pg
              WHERE TRIM(pg) <> 'fixture'  -- fixture
            ),
            ARRAY []::text[]
          ),
          ARRAY ['fixture']
        )
    END AS normalized_pg_array
  FROM __hss_shopify_sales_order o
  WHERE o.__id = @__id
)

-- fixture
SELECT
  -- fixture
  CASE
    WHEN pg.source_name = 'fixture' THEN
      'fixture' || REPLACE(pg.order_name, 'fixture', 'fixture')
    ELSE
      REPLACE(pg.order_name, 'fixture', 'fixture')
  END AS order_nbr,

  -- fixture
  spm.acumatica_payment_method AS payment_method,
  spm.acumatica_cash_account   AS cash_account

FROM normalized_payment_gateways pg

-- fixture
LEFT JOIN schema_order_payment_mapping spm
  ON spm.shopify_payment_method = ANY (pg.normalized_pg_array);

-- fixture postgresql-0583ed242ee02d4671c8
SELECT __destination_id AS order_nbr
FROM __hss_spf_acu_sales_order_details
WHERE order_name = @order_name

-- fixture postgresql-059ebdafc121e216704d
SELECT TRIM(BOTH 'fixture' FROM TO_JSON((DATE_TRUNC('fixture', NOW() AT TIME ZONE 'fixture') + MAKE_INTERVAL(hours => @full_pull_interval_hours::int)) AT TIME ZONE 'fixture')::varchar) AS next_pull_time

-- fixture postgresql-05c07ab9befef0ebb369
SELECT (COUNT(*) > 1) AS is_duplicated
FROM (
    -- fixture
    SELECT v.__id
    FROM __hss_netsuite_company v
    WHERE v.__status & (2|4) = 0
      AND LOWER(v.email) = LOWER(@email)

    UNION ALL

    -- fixture
    SELECT c.__id
    FROM __hss_netsuite_customer c
    WHERE UPPER(c.isperson) = 'fixture'
      AND c.__status & (2|4) = 0
      AND LOWER(c.email) = LOWER(@email)
) x;

-- fixture postgresql-05d075dacf98b2fcabc8
SELECT c.terms as payment_term
FROM **FixtureVariable1** c
WHERE c.customer_id = @customer_id

-- fixture postgresql-4018f8670102edc5a6cf
select v.__id as __from_id,
  p.__id AS __id,
  p.__source_id AS __source_id,
  p.__destination_id AS __destination_id
from hss_cust12_product_single_attribute v
left join "hss_cust12_full_product" p on p.sku = v.sku

-- fixture postgresql-061bce5d0f80359b7dd5
SELECT COALESCE(v.media_id,v.filename) AS alt_text
FROM __hss_skyfish_image v
where v.__id = @__id

-- fixture postgresql-0641a1d02cb78690f01e
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_customer_data_discrepancies"
order by __updated_at desc
limit 1;

-- fixture postgresql-064cac145825eb0255ad
SELECT (gi.created_by_id = (SELECT value FROM **FixtureVariable1**
          WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture' LIMIT 1)
        AND EXISTS (SELECT 1
          FROM **FixtureVariable2** soc
          LEFT JOIN **FixtureVariable3** sc ON sc.id = soc.customer_id
          WHERE COALESCE(soc.__destination_id, '') NOT IN ('', '{}')
            AND soc.__destination_id <> gi.customer_id AND soc.__status & 2 = 0
            AND CASE WHEN COALESCE(gi.magento_customer_id, '1') NOT IN ('', '1')
                     THEN CASE WHEN sc.magento_customer_id NOT LIKE 'fixture'
                               THEN sc.magento_customer_id ELSE '' END = gi.magento_customer_id
                     ELSE COALESCE(sc.magento_customer_id, '') = ''
                          AND LOWER(soc.email) = LOWER(gi.email) END))::text AS resync_required
FROM **FixtureVariable4** gi
WHERE gi.__id = @__id

-- fixture postgresql-0650cf1a69af40d0f91d
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_df_ar_invoices" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-06ba5696d569b0c6d3fd
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "__hss_hs_spf_product_default_price" s
left join "__hss_hs_spf_products" t on t.sku = s.sku

-- fixture postgresql-06caed48822a21bd3093
SELECT CASE
        WHEN email IN (SELECT email
                        FROM __hss_ms_bc_customers
                        WHERE active = '1'
                        GROUP BY email
                        HAVING COUNT(email) > 1)
          THEN '1'
        ELSE '1'
        END AS is_duplicated_entity,
      email,
      customer_no
FROM __hss_hexasync_shopify_customer_company_assignment
WHERE __id = @__id

-- fixture postgresql-06ecb75b63eb2baf23d3
SELECT @gateway || '/' || @payment_id AS last_trans_id,
      pm.acumatica_payment_method     AS payment_method,
      pm.acumatica_cash_account       AS cash_account,
      pm.acumatica_payment_type       AS payment_type
FROM __hss__order_payment_method_mappings pm
WHERE lower(@gateway) = lower(pm.shopify_payment_method)
  AND lower(@kind) = lower(pm.shopify_payment_kind)

-- fixture postgresql-070070ad1c86dcf615f2
WITH cte AS (SELECT COALESCE(bcp.item_no, spv.sku)      as sku,
                    ARRAY_TO_STRING(
                        ARRAY [
                          CASE
                            WHEN bcpt_title.maileg_description != sp.title
                              THEN 'fixture'
                            END,
                          CASE
                            WHEN bcpt_description.maileg_description != sp.description
                              THEN 'fixture'
                            END
                          ],
                        CONCAT(CHR(13), CHR(10))
                    )                                   as issues,
                    COALESCE(spv.product_id, '')        as shopify_product_id,
                    bcpt_title.maileg_description       as bc_product_title,
                    sp.title                            as shopify_product_title,
                    bcpt_description.maileg_description as bc_product_description,
                    sp.description                      as shopify_product_description
            FROM __hss_ms_bc_items bcp
                    LEFT JOIN __hss_ms_bc_item_translation bcpt_title
                              ON bcpt_title.item_no = bcp.item_no
                                AND bcpt_title.language_code = 'fixture'
                                AND bcpt_title.variant = 'fixture'
                    LEFT JOIN __hss_ms_bc_item_translation bcpt_description
                              ON bcpt_description.item_no = bcp.item_no
                                AND bcpt_description.language_code = 'fixture'
                                AND bcpt_description.variant = 'fixture'
                    LEFT JOIN __hss_shopify_product_variants spv
                              ON bcp.item_no = spv.sku
                    LEFT JOIN __hss_shopify_products sp
                              ON spv.product_id = sp.id)
SELECT *
FROM cte
WHERE LENGTH(issues) > 0

-- fixture postgresql-2027f4d902e9e07dedc1
SELECT 
  c.id,
  c.name,
  c.parent_id,
  c.parent_name,
  m.new_name     AS new_name,
  'fixture'          AS name_status
FROM hss_all_cust12_category c
INNER JOIN hss_new_category_mapping m on c.name = m.old_name and c.parent_name = m.parent
WHERE c.name <> m.new_name
UNION ALL
SELECT 
  c.id,
  c.name,
  c.parent_id,
  c.parent_name,
  m.new_name     AS new_name,
  'fixture'          AS name_status
FROM hss_all_cust12_category c
INNER JOIN hss_new_category_mapping m on c.name = m.new_name and c.parent_name = m.parent

-- fixture postgresql-07b10e5485d11568c284
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id like 'fixture' then t.__destination_id end as __destination_id
from "__hss_skyfish_image_position" s
left join "__hss_skyfish_image" t on t.media_id = s.media_id

-- fixture postgresql-07ef761878925fbf8d33
SELECT p.item_no                                AS bc_product_id,
      sp.shopify_product_id                     AS shopify_product_id,
      COALESCE(p.item_no, '')                   AS sku,
      COALESCE(p.net_weight, '1')               AS weight,
      'fixture'                                      AS weight_unit,
      COALESCE(p.country_of_origin, '')         AS country_code_origin,
      REGEXP_REPLACE(
          TRIM(
              REGEXP_REPLACE(
                  COALESCE(p.hs_code, ''),
                  '{}',
                  ' ',
                  'fixture'
              )
          ),
          'fixture', '_', 'fixture')                      AS harmonized_system_code
FROM __hss_bc_product p
      LEFT JOIN (SELECT p.id  AS shopify_product_id,
                        v.sku AS sku,
                        v.id  AS shopify_variant_id
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v
                                  ON p.id = v.product_id) sp
                ON sp.sku = p.item_no
WHERE p.item_no = @item_no
GROUP BY p.type, p.category_code, p.item_no, p.net_weight, p.country_of_origin, p.hs_code, sp.shopify_product_id

-- fixture postgresql-087adf6c54d6f6e25229
SELECT COALESCE(v.sku, i.inventory_id) as sku,
      p.vendor                        as spf_vendor,
      i.brand                         as acu_brand,
      p.id                            as spf_product_id,
      p.title                         as spf_product_title,
      i.magento_name                  as acu_product_name
FROM __hss_shopify_product_variants v
      LEFT JOIN __hss_shopify_product p
                ON v.product_id = p.id
      FULL OUTER JOIN __hss_acu_stock_items i
                      ON i.inventory_id = v.sku
WHERE p.vendor IS NOT NULL
  AND i.brand IS NOT NULL
  AND p.vendor != i.brand
  AND COALESCE(v.sku, i.inventory_id) IS NOT NULL
ORDER BY COALESCE(v.sku, i.inventory_id)

-- fixture postgresql-0890067c0e405f2aa307
select 
  e.fee_id as extra_fee_id,
  e.total_amount	as extra_fee_total_amount,
  e.option_admin_label	as extra_fee_option_admin_label,
  i.id	as netsuite_extra_fee_id
from "__hss_magento_salesorder" o
left join "__hss_magento_sales_order_extra_fee_item" e on o.id = e.order_id 
left join "__hss_netsuite_noninventoryitem" i on lower(e.option_admin_label) = lower(i.itemid)
where o.__id = @__id and i.itemid is not null

-- fixture postgresql-098d3413051d48297197
SELECT
  t.tax_sku       AS tax_line_item_no,
  i.description   AS tax_line_description,
  @total_tax::numeric AS tax_line_unit_price
FROM "schema_tax_sku" t
LEFT JOIN "__hss_ms_bc_items" i
  ON t.tax_sku = i.item_no
WHERE t.tax_sku IS NOT NULL
  AND t.country_code = COALESCE(@shipping_address_country_code, @billing_address_country_code)
  AND t.state_code   = COALESCE(@shipping_address_province_code, @billing_address_province_code)
  AND @total_tax::numeric > 0
  AND NULLIF(TRIM(@retailer_customer_no), '') IS NULL

-- fixture postgresql-09f46ca763655073701a
SELECT 
    COALESCE(@shipping_lines_source, source) AS shipping_source,
    COALESCE(@shipping_lines_code, shipping_code) AS shipping_code
FROM __hss_spf_sales_order_shipping_lines
WHERE source IS NOT NULL 
    AND shipping_code IS NOT NULL 
    AND order_id = @order_id
ORDER BY shipping_line_id DESC NULLS LAST
LIMIT 1

-- fixture postgresql-0a0088506a1791636a0e
SELECT (NOW() > @next_full_pull::timestamptz)::varchar AS can_full_pull

-- fixture postgresql-0a083703010de5e2034f
SELECT
  (SELECT t.acumatica_terms_id
     FROM "**FixtureVariable1**" t
    WHERE UPPER(TRIM(t.df_terms)) = UPPER(TRIM(@default_invoice_terms))
    ORDER BY t.acumatica_terms_id
    LIMIT 1) AS acu_terms_id;

-- fixture postgresql-0a09fac8396ae55fb571
select 
    v.id,
    v.increment_id,
    v.customer_id,
    v.customer_email,
    v.status,
    v.updated_at,
    v.shipping_address_id,
    v.shipping_address_method   as magento_shipping_method,
    a.syteline_shipping_method as syteline_shipping_method,
    COALESCE(a1.cust_num, a2.cust_num, a3.cust_num) AS cust_num,
    COALESCE(a1.cust_seq, a2.cust_seq, a3.cust_seq) AS cust_seq,
    array_to_string(array[
      CASE WHEN a.syteline_shipping_method IS NULL
          THEN concat ('fixture')   end,
      CASE WHEN COALESCE(a1.cust_num, a2.cust_num, a3.cust_num) IS null
          THEN concat ('fixture')  end,
      CASE WHEN COALESCE(a1.cust_seq, a2.cust_seq, a3.cust_seq) IS NULL
          THEN concat ('fixture')  end,
      CASE WHEN p.__destination_id  is null
        THEN concat ('fixture') end,
      CASE WHEN v.__pushed_notes is not null
        then concat('fixture') end
    ], E'fixture', null) as error_code,
    v.__pushed_notes      as pushed_note
  from "__hss_magento_sales_orders" v
  left join "shipping_method_mapping" a 					on a.magento_shipping_method = v.shipping_address_method
  LEFT JOIN "__hss_magento_addresses" a1 					ON a1.id = v.shipping_address_id
  LEFT JOIN "__hss_magento_order_shipping_addresses" a2 	ON a2.customer_address_id = v.shipping_address_id
  LEFT JOIN "__hss_cached_addresses" a3 					ON a3.address_id = v.shipping_address_id
  LEFT JOIN "__hss_companies" c 							ON c."__destination_id" = v.company_id
  left join "__hss_magento_sales_order_items" i 			on i.increment_id = v.increment_id
  left join "__hss_products" p 							on (p."__destination_id" = i.item_product_id or p.item = i.item_sku) 
        and (i.item_product_type = 'fixture' or i.item_product_type = 'fixture')
  where ( v.__destination_id is null or (v.__status & 1 > 0 and v.__destination_id != '{}'))
    and v.__created_at < ((extract(epoch from now()) * 1000) - (5400*1000))
    and v.__updated_at < ((extract(epoch from now()) * 1000) - (5400*1000))
    and v.created_at::date >= (now() - interval 'fixture')::date
    and v.updated_at::date >= @updated_at::date
  group by v.id, v.increment_id, v.customer_id, v.customer_email, v.status, a.syteline_shipping_method, p.__destination_id ,i.item_qty_ordered,v.__pushed_notes,v.updated_at,v.shipping_address_method, v.shipping_address_id,
    COALESCE(a1.cust_num, a2.cust_num, a3.cust_num),
    COALESCE(a1.cust_seq, a2.cust_seq, a3.cust_seq)

-- fixture postgresql-0a2f4557d087d021801b
(SELECT 1
 FROM "**FixtureVariable1**" i
 WHERE i.customer_order = s.__destination_id
   AND i.status = 'fixture'
   AND COALESCE(NULLIF(i.balance, '')::numeric, 0) <> 0
 LIMIT 1)

-- fixture postgresql-0a5ad703bb27e5c70299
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
    FROM __hss_incidents_rules r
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
    JOIN __hss_incidents_rules r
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
    FROM __hss_incidents i
    WHERE i.state = 'fixture'
      AND i.__status & 2 = 0
      AND NOT EXISTS (SELECT 1 FROM failing f WHERE f.signal = i.signal AND f.task_id = i.task_id AND f.source_id = i.source_id)
)
SELECT * FROM opened
UNION ALL
SELECT * FROM resolved;

-- fixture postgresql-0a62c7478706ba1c5968
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_googlesheets_staff_account_import" s
left join "__hss_spf_company_locations" t 
  on t.id = ('fixture' || s.location_id)

-- fixture postgresql-0a96cdec635b32c1b74e
select
  s.__id as __from_id,
  case
    when s.total_refund::numeric > 0
      and t.__id is null
      and m.__destination_id is not null
    then s.__id
  else t.__id end as __id,
  case
    when s.total_refund::numeric > 0
      and t.__id is null
      and m.__destination_id is not null
    then s.__id
  else t.__id end as __destination_id
from "__hss_spf_refunded_sales_orders" s
left join "__hss_spf_refunded_sales_order_line_items" t on t.refund_id = s.refund_id
left join "__hss_acu_stock_items" p on lower(t.line_item_sku) = lower(p.inventory_id)
left join "__hss_spf_sales_order_refund_line_items_mappings" m on m.order_id = s.order_id

-- fixture postgresql-0ac207dfb6db763c621e
SELECT wodate
FROM **FixtureVariable1** i
ORDER BY i.wodate::timestamptz DESC
LIMIT 1;

-- fixture postgresql-0ae0cb73d812bc522d5f
select t.order_nbr,
       t.order_type,
       o.order_name,
       o.order_id
from **FixtureVariable1** s
join **FixtureVariable2** o
    on o.order_id = s.order_id
join **FixtureVariable3** t
    on t.order_nbr = o.__destination_id
where (s.__status & 2) = 0
  and (t.__status & 2) = 0
  and lower(t.status) = 'fixture'
  and t.order_nbr > '{{ fixture_value }}'
order by t.order_nbr
limit {{ fixture_value }};

-- fixture postgresql-0b1a7223df527e82de00
select to_char(to_timestamp(p.updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_spf_customers p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-0b4ac2b3a304538e1ce0
select 
  s.__id as __from_id,
  t.__id,
  c.external_id as __destination_id
from "__hss_hexasync_shopify_company_metafields" s
left join "__hss_hexasync_shopify_companies" t 
      on t.company_ext_id = s.company_ext_id
left join "__hss_spf_companies" c
      on c.external_id = s.company_ext_id
where t.__destination_id != '{}'
      and t.__destination_id != '{}'

-- fixture postgresql-0b4e98dafeeabef16ece
SELECT v.inventory_item_id as id
FROM "__hss_shopify_productvariant" v
WHERE (v.sku = @sku OR v.sku = @upc) 
  AND (v.__status & 2) = 0
  AND COALESCE(@active_twin_skus::text, '') = ''

-- fixture postgresql-0ba940b15664690aa254
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
    on t.sku = s.sku
left join "**FixtureVariable3**" w
    on w.shopify_warehouse_id = t.location_id
where upper(w.warehouse_code) = 'fixture' and (t.__status & 2) = 0

-- fixture postgresql-0be24c293b567c23df78
SELECT item_no
FROM **FixtureVariable1**
WHERE (__status & 2) = 0
  AND __last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                      FROM **FixtureVariable2**)
ORDER BY item_no;

-- fixture postgresql-0c01d0d83ba8e94d6f14
select s.inventory_id                 as sku,
      i.quantity                      as spf_avail_qty,
      s.qty_available                 as acu_avail_qty,
      p.description                   as title
from __hss_acu_spf_stock_item_inventory_quantities s
left join schema_warehouse_mapping m
    on s.warehouse = m.acumatica_warehouse_code
left join __hss_spf_inventory_items i
    on s.inventory_id = i.sku
    and m.shopify_warehouse_id = i.location_id
    and i.quantity_name = 'fixture'
left join __hss_acu_stock_items p
    on p.inventory_id = s.inventory_id
where coalesce(nullif(i.quantity, ''), '1')::numeric
    != coalesce(nullif(s.qty_available, ''), '1')::numeric
  and (s.__status & 2) = 0
  and (i.__status & 2) = 0
  and s.inventory_id > '{{ fixture_value }}'
order by s.inventory_id
limit {{ fixture_value }};

-- fixture postgresql-0c0c14a8c2e86f3452c0
SELECT shipmentid
FROM __hss_syteline_shipments
WHERE shipmentid = @shipment_Id

-- fixture postgresql-0c13ac48d310847823dc
select
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id
left join "**FixtureVariable3**" p
  on lower(t.line_item_sku) = lower(p.inventory_id)
where t.line_item_id is not null
  and lower(p.item_status) = 'fixture'

-- fixture postgresql-0c6f6be37c23fcfca488
SELECT SUM(NULLIF(t.amount, '')::numeric)                                          AS refund_payment_amount,
       SUM(NULLIF(t.presentment_amount, '')::numeric)                              AS refund_payment_presentment_amount,
       ROUND(SUM(NULLIF(t.amount, '')::numeric)
               / NULLIF(SUM(NULLIF(t.presentment_amount, '')::numeric), 0), 10)    AS refund_payment_exchange_rate
FROM __hss_spf_refunded_sales_order_transactions t
WHERE EXISTS (SELECT 1
              FROM __hss_spf_refunded_sales_orders o
              WHERE o.refund_id = t.refund_id
                AND o.__id = @__id)
      AND lower(t.kind) = 'fixture'
      AND (t.status IS NULL OR t.status = '' OR lower(t.status) = 'fixture')

-- fixture postgresql-0cee5d8e388869b0cd50
SELECT
  c.name                AS bc_customer_name,
  c.phone_no            AS bc_customer_phone_no,
  c.email               AS bc_customer_email,
  c.payment_terms_code  AS bc_customer_payment_terms_code
FROM "**FixtureVariable1**" f
LEFT JOIN "**FixtureVariable2**" c
  ON LOWER(f.formatted_email) = LOWER(c.email)
  AND @shipping_lines_source = 'fixture'
WHERE f.order_id = @order_id

-- fixture postgresql-0d09d57d10a53af6ca2b
SELECT
    i.inventory_id,
    i.description,
    i.source_data
FROM __hss_reference_sales_order_non_stock_items i

-- fixture postgresql-0d43ec84e09808367363
select to_char(to_timestamp(p.updated_at, 'fixture') - interval 'fixture', 'fixture') as updated_at
from __hss_shopify_sales_order_header p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-0d6c71a1fb303008e851
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN p.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_shipping_info_mapping s
      LEFT JOIN __hss_bc_product b ON b.item_no = s.sku
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-0d9e84068b4f3e351e81
select hscol.name, hscol.sku, hssli.quantity, hscol.unitprice
from "__hss_syteline_shipment_line_items" hssli left join "__hss_syteline_customer_order_lines" hscol 
on hssli.order_id  = hscol.customerorderid and hssli .sku = hscol .sku
where hssli .shipmentid = '{{ fixture_value }}' and hssli.quantity::DOUBLE PRECISION > 0

-- fixture postgresql-a2078aa9e16639e30603
select v.__id as __from_id,
  l.*
from hss_cust12_product_brand_category v
left join "hss_cust12_brand_category" l on l.id = v.category_id

-- fixture postgresql-0e23c59a76e8ae6eb8f9
WITH target_shipment AS (
  -- fixture
  SELECT s.shipment_nbr
  FROM __hss_acumatica_shipment s
  WHERE s.__id = @__id
),
ship_contents AS (
  -- fixture
  SELECT c.*
  FROM __hss_acumatica_shipment_content c
  JOIN target_shipment ts ON ts.shipment_nbr = c.shipment_nbr
),
orders AS (
  -- fixture
  SELECT sc.*, o.order_id
  FROM ship_contents sc
  JOIN __hss_shopify_sales_order o
    ON o.order_name = sc.order_nbr
),
open_fulfillments AS (
  -- fixture
  SELECT
    i.order_id,
    i.variant_id,
    i.fulfillment_order_line_item_id,
    i.fulfillable_quantity
  FROM __hss_shopify_sales_order_fulfillment_line_items i
  WHERE LOWER(i.status) = 'fixture'
)

SELECT i.fulfillment_order_line_item_id                                   AS fulfillment_order_line_items_id,
  LEAST(o_c.quantity::numeric, i.fulfillable_quantity::numeric)::integer  AS item_quantity
FROM orders o_c
JOIN open_fulfillments i
  ON i.order_id = o_c.order_id
WHERE EXISTS (
  -- fixture
  SELECT 1
  FROM __hss_shopify_product_variants v
  WHERE v.id  = i.variant_id
    AND v.sku = o_c.inventory_id
);

-- fixture postgresql-0ebbc5be4f0b5899ff40
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
    on s.sku = t.sku
where (t.__status & 2) = 0

-- fixture postgresql-0ec1a3103cae306189e3
SELECT DISTINCT
  CASE 
    WHEN v.inventory_item_id LIKE 'fixture' THEN v.inventory_item_id
    ELSE 'fixture' || v.inventory_item_id
  END as id
FROM __hss_spf_inventory_items v
WHERE UPPER(v.sku) = UPPER(@sku) and v.__status & 2 = 0

-- fixture postgresql-0edc2f064477606123cf
SELECT v.__id                                          AS __from_id,
      v.__id,
      CASE
        WHEN COALESCE(a1.cust_num, a2.cust_num, a3.cust_num) IS NOT NULL AND
              COALESCE(a1.cust_seq, a2.cust_seq, a3.cust_seq) IS NOT NULL
          THEN v.__id END                             AS __destination_id,
      COALESCE(a1.cust_num, a2.cust_num, a3.cust_num) AS cust_num,
      COALESCE(a1.cust_seq, a2.cust_seq, a3.cust_seq) AS cust_seq,
      c.terms_code
FROM "__hss_magento_sales_orders" v
      LEFT JOIN "__hss_magento_addresses" a1 ON a1.id = v.shipping_address_id
      LEFT JOIN "__hss_magento_order_shipping_addresses" a2 ON a2.customer_address_id = v.shipping_address_id
      LEFT JOIN "__hss_cached_addresses" a3 ON a3.address_id = v.shipping_address_id
      LEFT JOIN "__hss_companies" c ON c."__destination_id" = v.company_id

-- fixture postgresql-0f111494da2b251ee9d0
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS ar_invoice_page_size
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_from_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-0f4c39da1cd6adf6bfcc
WITH regions AS (
  SELECT upper(trim(r.code)) AS code
  FROM __hss_ms_bc_country_regions r
  WHERE r.__status & (2|4) = 0
)
SELECT
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN EXISTS (SELECT 1 FROM regions)
        AND nullif(upper(trim(s.shipping_address_country_code)), '') IS NOT NULL
        AND upper(trim(s.shipping_address_country_code)) NOT IN (SELECT code FROM regions)
      THEN 'fixture' || s.shipping_address_country_code || 'fixture'
    END
  ], NULL), E'fixture') AS error_message_unknown_country_region
FROM __hss_shopify_sales_order s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-0f64c778d616bdc835e1
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_acu_spf_stock_item_warehouse_details" s
left join "__hss_acu_spf_stock_items" t on t.inventory_id = s.inventory_id

-- fixture postgresql-0fb98214b60dcc324348
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_dataforma_contacts" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-10479d126cec33218196
select to_char(to_timestamp(p.created_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as created_at
from __hss_spf_company_without_catalog_notification p
order by to_timestamp(p.created_at, 'fixture') desc
limit 1;

-- fixture postgresql-105f2323e08c9dfdcb13
select p.record_date
from __hss_syteline_rma p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-1075c16b547fd5e9df59
SELECT (COUNT(*) > 1) AS is_duplicated
FROM (
    -- fixture
    SELECT v.__id
    FROM **FixtureVariable1** v
    WHERE v.__status & (2|4) = 0
      AND LOWER(v.email) = LOWER(@email)

    UNION ALL

    -- fixture
    SELECT c.__id
    FROM **FixtureVariable2** c
    WHERE UPPER(c.isperson) = 'fixture'
      AND c.__status & (2|4) = 0
      AND LOWER(c.email) = LOWER(@email)
) x;

-- fixture postgresql-10dc0724d8ff18a82298
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "__hss_hs_spf_product_publications" s
left join "__hss_hs_spf_products" t on t.sku = s.sku

-- fixture postgresql-10fb251262c03b4b9399
WITH regions AS (
  SELECT upper(trim(r.code)) AS code
  FROM "**FixtureVariable1**" r
  WHERE r.__status & (2|4) = 0
)
SELECT coalesce(
         nullif(upper(trim(v.billing_address_country_code)), '') NOT IN (SELECT code FROM regions)
         AND upper(trim(v.shipping_address_country_code)) IN (SELECT code FROM regions),
         false)::text AS sell_to_uses_ship_to,
       coalesce(
         nullif(upper(trim(v.billing_address_country_code)), '') NOT IN (SELECT code FROM regions)
         AND nullif(trim(v.shipping_address_country_code), '') IS NULL
         AND EXISTS (SELECT 1 FROM regions),
         false)::text AS ignore_unknown_sell_to
FROM "**FixtureVariable2**" v
WHERE v.__id = @__id

-- fixture postgresql-1112eea8937ecc774244
SELECT TRIM(BOTH 'fixture' FROM to_json(NOW())::varchar) AS start_time;
SELECT TRIM(BOTH 'fixture' FROM to_json(
  (date_trunc('fixture', now() at time zone 'fixture')
    + (COALESCE(NULLIF(MAX(value), ''), '1') || 'fixture')::interval)
  at time zone 'fixture'
)::varchar) AS tomorrow_0am_utc
FROM **FixtureVariable1**
WHERE UPPER(area) = 'fixture'
AND UPPER(key) = 'fixture';
SELECT (
  EXTRACT(hour FROM (now() at time zone 'fixture')) >= s.window_start_hour_utc
  AND EXTRACT(hour FROM (now() at time zone 'fixture')) < s.window_start_hour_utc + s.window_length_hours
  AND NOW() > COALESCE(NULLIF(@next_full_pull::text, ''), s.epoch, '2000-01-01')::timestamptz
)::varchar AS can_full_pull
FROM (
  SELECT
    COALESCE(NULLIF(MAX(value) FILTER (WHERE UPPER(key) = 'fixture'), ''), '1')::numeric AS window_start_hour_utc,
    COALESCE(NULLIF(MAX(value) FILTER (WHERE UPPER(key) = 'fixture'), ''), '1')::numeric AS window_length_hours,
    NULLIF(MAX(value) FILTER (WHERE UPPER(key) = 'fixture'), '') AS epoch
  FROM **FixtureVariable1**
  WHERE UPPER(area) = 'fixture'
) s;

-- fixture postgresql-115fc9416a8592f996ed
SELECT value AS group_id
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS record_path
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS worksheet_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS data_range
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-1184ebb07175d89fee5f
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_acu_spf_stock_item_inventory_quantities" s
left join "__hss_shopify_product_variants" t on t.sku = s.inventory_id
where exists (
  select 1
  from "__hss_shopify_product" r
  where r.id = t.product_id and r.__status & 2 = 0
)

-- fixture postgresql-1196a4dbc7cd0c5a6b6d
SELECT comment AS last_comment
FROM __hss_audit_new_invoice_summaries
ORDER BY collected_timestamp DESC
LIMIT 1;

-- fixture postgresql-11a7bf014da4e6736d62
select o."__destination_id" as netsuite_oredr_id, o.created_at
from "__hss_magento_sales_order_payment" p
left join "__hss_magento_salesorder" o on p.order_id = o.id
where p.__id = @__id

-- fixture postgresql-11ecea260c16838539e7
SELECT a.address      AS address1,
       a.address2     AS address2,
       a.city         AS city,
       a.county_code  AS province,
       a.zip_code     AS zip,
       a.country_code AS country
FROM __hss_ms_bc_customer_addresses a
WHERE a.customer_no = @customer_no
  AND a.code = 'fixture'

-- fixture postgresql-11f30cf054713c618b17
SELECT 
  s.__id AS __from_id,
  s.__id,
  CASE 
    WHEN t.excluded_substring IS NOT NULL THEN null 
    ELSE s.itemid END AS __destination_id
FROM "__hss_netsuite_item" s
LEFT JOIN "__hss__product_sku_exclusions" t 
  ON replace(t.excluded_substring, ' ', '') <> ''
  AND (t.__status & 2) = 0
  AND (
        (LOWER(t.condition) LIKE 'fixture' AND lower(s.itemid) LIKE '%' || lower(t.excluded_substring) || '%')
        OR (LOWER(t.condition) LIKE 'fixture' AND lower(s.itemid) LIKE lower(t.excluded_substring) || '%')
        OR (LOWER(t.condition) LIKE 'fixture' AND lower(s.itemid) LIKE '%' || lower(t.excluded_substring))
      )

-- fixture postgresql-120f39b13689b1e96644
SELECT COALESCE(UPPER(p.inventory_id), 'fixture')                    AS item_sku,
      COALESCE(UPPER(p.description), l.line_item_sku, l.line_item_name)   AS line_description,
      l.line_item_quantity                                                AS item_qty_ordered,
      l.line_item_price::numeric                                          AS item_price
FROM __hss_spf_sales_order_line_items l
      LEFT JOIN __hss_acu_spf_stock_items p ON lower(l.line_item_sku) = lower(p.inventory_id)
WHERE EXISTS (SELECT 1
              FROM __hss_spf_acu_sales_order_details o
              WHERE o.order_id = l.order_id
                AND o.__id = @__id)
      AND l.line_item_id IS NOT NULL

-- fixture postgresql-1236503274ddb3fa5771
SELECT
  a.address_line_1 AS address_street1,
  a.address_line_2 AS address_street2,
  a.city           AS address_city,
  UPPER(TRIM(a.state))   AS address_state,
  a.postal_code    AS address_zip,
  COALESCE(cc.country_code_3, UPPER(TRIM(a.country))) AS address_country,
  a.latitude       AS address_latitude,
  a.longitude      AS address_longitude
FROM **FixtureVariable1** a
LEFT JOIN **FixtureVariable2** cc
  ON UPPER(TRIM(a.country)) IN (
       UPPER(TRIM(cc.country_code_2)),
       UPPER(TRIM(cc.country_code_3)),
       UPPER(TRIM(cc.country))
     )
WHERE a.address_id = @address_id;

-- fixture postgresql-12c14a81a27ccc8aef81
SELECT value AS company_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-12df613661c3aa2d3c93
select __created_at, __updated_at
from __hsr_orphan_products
order by created_at desc, updated_at desc
limit 1

-- fixture postgresql-1315ba25d5999fb943f0
select i.sku                                as sku,
      i.quantity                            as shopify_available_quantity,
      s.ats                                 as available_to_sell,
      p.product_title                       as title
from **FixtureVariable1** s
left join **FixtureVariable2** i
    on (s.upc = i.sku or s.sku = i.sku)
    and i.quantity_name = 'fixture'
left join **FixtureVariable3** p
    on i.inventory_item_id = split_part(p.inventory_item_id, '/', 5)
where (i.quantity::numeric - s.ats::numeric) > 0
  AND s.sku > '{{ fixture_value }}'
  AND (s.__status & 2) = 0
  AND (i.__status & 2) = 0
ORDER BY s.sku, s.upc
LIMIT {{ fixture_value }}

-- fixture postgresql-1352634acddd1d2eecba
SELECT TRIM(BOTH 'fixture' FROM to_json(NOW())::varchar) AS start_time;
  >           responseFilters:
                - key: start_time

-- fixture postgresql-13be125b79d47abf9ad1
WITH regions AS (
  SELECT upper(trim(r.code)) AS code
  FROM **FixtureVariable1** r
  WHERE r.__status & (2|4) = 0
)
SELECT
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN EXISTS (SELECT 1 FROM regions)
        AND nullif(upper(trim(s.billing_address_country_code)), '') IS NOT NULL
        AND upper(trim(s.billing_address_country_code)) NOT IN (SELECT code FROM regions)
      THEN 'fixture' || s.billing_address_country_code || 'fixture'
    END,
    CASE
      WHEN EXISTS (SELECT 1 FROM regions)
        AND nullif(upper(trim(s.shipping_address_country_code)), '') IS NOT NULL
        AND upper(trim(s.shipping_address_country_code)) NOT IN (SELECT code FROM regions)
      THEN 'fixture' || s.shipping_address_country_code || 'fixture'
    END
  ], NULL), E'fixture') AS error_message_unknown_country_region
FROM **FixtureVariable2** s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-13ff9c089290fbc718c4
SELECT CASE
        WHEN o.source_name = 'fixture'
          THEN 'fixture'
        ELSE c.__destination_id END    AS customer_nbr,
      o.__destination_id               AS order_nbr,
      t.gateway || '/' || t.payment_id AS last_trans_id,
      spm.acumatica_payment_method     AS payment_method,
      spm.acumatica_cash_account       AS cash_account,
      spm.acumatica_payment_type       AS payment_type
FROM __hss_spf_refunded_sales_order_transactions t
      LEFT JOIN __hss_spf_refunded_sales_orders o
                ON o.refund_id = t.refund_id
      LEFT JOIN __hss_shopify_sales_order_customers c
                ON c.customer_id = o.customer_id
      LEFT JOIN schema_order_payment_mapping spm
                ON t.gateway = spm.shopify_payment_method
                AND lower(t.kind) = lower(spm.shopify_payment_kind)
WHERE t.__id = @__id

-- fixture postgresql-1471311d7ffb1f48b243
SELECT 
      p.item as item,
      p.description as description,
      p.code_description as code_description,
      p.active as active,
      p.weight as weight,
      p.um as um,
      p.record_date as record_date,
      p.width as width,
      p.height as height,
      p.length as length,
      p.overview as overview,
      p.product_code as product_code,
      dp.price as price 
FROM __hss_syteline_products p
LEFT JOIN __hss_syteline_product_prices dp
      ON dp.__source_id = p.__source_id
      AND to_timestamp(dp.effect_date, 'fixture') < now()
      AND (dp.__status & 2) = 0
LEFT JOIN __hss_syteline_product_prices dp2
      ON dp2.__source_id = dp.__source_id
      AND to_timestamp(dp2.effect_date, 'fixture') < now()
      AND (dp2.__status & 2) = 0
      AND to_timestamp(dp2.effect_date, 'fixture') > to_timestamp(dp.effect_date, 'fixture')
WHERE p.active = '1'
      AND dp2.__source_id IS NULL
      AND (dp.price::numeric = 0 OR dp.price IS NULL)
      AND p.__id > UUID(@__id)
LIMIT @__limit

-- fixture postgresql-1482674f35d7b7bed6a4
SELECT s.product_admin_gid    AS product_id,
       s.admin_graphql_api_id AS variant_id,
       s.sku                  AS sku
FROM (SELECT DISTINCT v.product_id
      FROM __hss_shopify_product_variants v
      WHERE v.sku = @inventory_id::text
        AND v.__status & 2 = 0) p
JOIN __hss_shopify_product_variants s ON s.product_id = p.product_id AND s.__status & 2 = 0
WHERE s.sku <> ''
ORDER BY s.product_id::bigint DESC, s.id::bigint

-- fixture postgresql-149f553646d9b8f80ce6
SELECT
  netsuite_product_availability_id,
  magento_product_availability_id
FROM "__hss__product_availability_mapping" m
WHERE (m.__status & 2) = 0

-- fixture postgresql-14a7cf945fca0dc1f751
SELECT (SELECT s.value
        FROM __hss_profile_settings s
        WHERE UPPER(s.area) = 'fixture'
          AND UPPER(s.key) = 'fixture'
        LIMIT 1) AS colli_measurement_code,
       (SELECT s.value
        FROM __hss_profile_settings s
        WHERE UPPER(s.area) = 'fixture'
          AND UPPER(s.key) = 'fixture'
        LIMIT 1) AS uk_sales_code

-- fixture postgresql-14bf48f44369c9c45f19
SELECT c.customer_no AS supplier_customer_no
FROM "__hss_spf_sales_order_formatted_emails" v
INNER JOIN "__hss_spf_sales_orders_apps" a
  ON v.order_id = a.order_id
  AND a.app_id = COALESCE(NULLIF((SELECT s.value
                                  FROM __hss_profile_settings s
                                  WHERE UPPER(s.area) = 'fixture'
                                    AND UPPER(s.key) = 'fixture'
                                  LIMIT 1), ''), '1')
INNER JOIN "__hss_ms_bc_customers" c
  ON LOWER(c.email) = LOWER(v.formatted_email)
WHERE v.order_id = @order_id

-- fixture postgresql-14c4c58c9fb67af1ad9d
select p.updated_at
from **FixtureVariable1** p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-14d62d2400cae89aced2
SELECT COUNT(*) > 1 AS is_duplicated
FROM **FixtureVariable1** v
WHERE v.__status & 2 = 0
AND NULLIF(TRIM(@email::text), '') IS NOT NULL
AND LOWER(TRIM(v.email)) = LOWER(TRIM(@email))

-- fixture postgresql-150e2403bef41d7130fd
SELECT value AS credit_memo_doc_types
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-1517b3ff125e62fbe876
select to_char(p.record_date::timestamptz - INTERVAL 'fixture', 'fixture') as record_date
from __hss_indmar_shipment_not_synced_notification p
order by p.record_date desc
limit 1;

-- fixture postgresql-151c74f3321755b96b78
select now() as last_updated_at
from "__hsr_product_channel_report"

-- fixture postgresql-156067f794f50ede489d
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acu_canceled_sales_orders p
order by p.last_modified desc
limit 1;

-- fixture postgresql-1572b04c5d06a84aa322
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.refund_id = s.refund_id

-- fixture postgresql-15997327781833ebf97a
SELECT 
  i.option_value                   AS ar_document_number
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** i
  ON v.order_item_id = i.item_id
where v.__id = @__id

-- fixture postgresql-15a9cad34694cfdb946b
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
inner join "**FixtureVariable2**" t on t.order_id = s.order_id

-- fixture postgresql-16288ae19e4c29a6e6a9
SELECT order_admin_gid
FROM **FixtureVariable1**
WHERE __destination_id = @order_no::text
  AND coalesce(order_admin_gid, '') <> ''
LIMIT 1

-- fixture postgresql-165874e003d597cb0cf2
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_number, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(s.shipping_address_address1, '') || 'fixture' || COALESCE(s.shipping_address_address2, '') || 'fixture' || COALESCE(s.shipping_address_city, '') || 'fixture' || COALESCE(s.shipping_address_zip, '') || 'fixture' || COALESCE(s.shipping_address_province, '') || 'fixture' || COALESCE(s.shipping_address_country, '') || 'fixture' || COALESCE(s.shipping_address_company, '') || 'fixture' || COALESCE(s.shipping_address_phone, '') || 'fixture' || COALESCE(s.shipping_address_country_code, '') || 'fixture' || COALESCE(s.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.financial_status, '') || 'fixture' || COALESCE(s.fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.cancel_reason, '') || 'fixture' || COALESCE(s.cancelled_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture',
    'fixture' || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.line_item_sku, '') || 'fixture' || COALESCE(li.line_item_price, '') || 'fixture' || COALESCE(li.line_item_quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** li ON s.order_id = li.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND COALESCE(s.__updated_at, s.__created_at) < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    AND s.cancelled_at IS NULL
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at, s.__updated_at
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-16787a33d450664fec7c
select
    s.__id as __from_id,
    s.__id,
    s.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" ps
    on upper(ps.key) = 'fixture'
    and upper(ps.area) = 'fixture'
where (
    trim(ps.value) ~ 'fixture'
    and s.created_at::timestamptz >= now() - trim(ps.value)::int * interval 'fixture'
) or (
    (ps.value is null or trim(ps.value) !~ 'fixture')
    and s.created_at::timestamptz <= now()
)

-- fixture postgresql-169ca7afaa196cc8250a
select to_char(t.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from "__hss_magento_companies" t
where t.updated_at is not null
order by t.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-16dd9f4bb0e3043dee8a
SELECT customer_no
FROM **FixtureVariable1**
WHERE (__status & 2) = 0
ORDER BY customer_no;

-- fixture postgresql-170047f81b86b54edc79
SELECT
  soi.order_type,
  soi.order_nbr,
  CAST(COUNT(CASE WHEN inv.type NOT IN ({{ fixture_value }}) THEN inv.reference_nbr END) AS VARCHAR) AS non_crm_invoice_count,
  CAST(COALESCE(SUM(
    CASE WHEN inv.type IN ({{ fixture_value }})
      THEN -CAST(inv.tax_total AS NUMERIC)
      ELSE CAST(inv.tax_total AS NUMERIC)
    END
  ), 0) AS VARCHAR) AS net_invoice_tax
FROM "**FixtureVariable1**" soi
LEFT JOIN "**FixtureVariable2**" inv
  ON soi.doc_type = inv.type
  AND soi.ref_nbr = inv.reference_nbr
GROUP BY soi.order_type, soi.order_nbr

-- fixture postgresql-1727809a5a88c2cd8c7c
SELECT 
  v.item,
  v.line_price,
  v.line_discount,
  v.line_number,
  v.po_type,
  v.mark_for_po,
  v.total_open_quantity
FROM **FixtureVariable1** v
where exists (
  select 1 
  from **FixtureVariable2** c 
  where 
    c.order_number = v.order_number
    and c.__id = @__id
)

-- fixture postgresql-17a888c74cfeba15dd49
SELECT p.inventory_id                         AS item_sku,
      p.description                           AS line_description,
      l.quantity                              AS item_qty_ordered,
      l.price_cents::numeric * 0.01           AS item_price,
      d.discount_amount_cents::numeric * 0.01 AS item_discount_amount,
      d.discount_percentage::numeric          AS item_discount_percent,
      d.discount_code                         AS item_discount_code
FROM **FixtureVariable1** l
LEFT JOIN **FixtureVariable2** p
  ON upper(l.sku) = upper(p.inventory_id)
LEFT JOIN **FixtureVariable3** d
  ON l.item_id = d.item_id
WHERE EXISTS (SELECT 1
              FROM **FixtureVariable4** o
              WHERE o.id = l.order_id
                AND o.__id = @__id)
      AND l.item_id IS NOT NULL

-- fixture postgresql-17c9e1b7fbb7d56f388e
WITH sl AS (
  SELECT DISTINCT ON (order_id) order_id, source, shipping_code
  FROM __hss_spf_sales_order_shipping_lines
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
)
SELECT COALESCE(o.shipping_lines_source, sl.source)      AS resolved_shipping_source,
      COALESCE(o.shipping_lines_code, sl.shipping_code)  AS resolved_shipping_code
FROM __hss_spf_refunded_sales_orders o
LEFT JOIN sl ON sl.order_id = o.order_id
WHERE o.__id = @__id

-- fixture postgresql-181eb8e7506a66f7915e
SELECT COALESCE(NULLIF(c.bill_to_customer_no, c.customer_no), c.customer_no) AS company_ext_id,
       CASE WHEN b.customer_no IS NOT NULL THEN b.name ELSE c.name END       AS company_name,
       CASE WHEN b.customer_no IS NOT NULL THEN b.active ELSE c.active END   AS company_active,
       CASE WHEN b.customer_no IS NOT NULL THEN b.blocked ELSE c.blocked END AS company_blocked,
       CASE WHEN b.customer_no IS NOT NULL
              THEN b.customer_price_group ELSE c.customer_price_group END    AS company_price_group,
       CASE WHEN b.customer_no IS NOT NULL THEN 'fixture' ELSE 'fixture' END      AS is_bill_to,
       c.bill_to_customer_no                                                 AS bill_to_customer_no
FROM __hss_ms_bc_customers c
      LEFT JOIN __hss_ms_bc_customers b
                ON b.customer_no = c.bill_to_customer_no
                  AND c.bill_to_customer_no IS NOT NULL
                  AND c.bill_to_customer_no != c.customer_no
WHERE c.__id = @__id::uuid

-- fixture postgresql-18390e5e7ab51e6b3874
select 
    g.magento_customer_group_code 	as customer_group_name,
    g.netsuite_price_level_id			as netsuite_price_level_id,
    g.netsuite_price_level_name 		as netsuite_price_level_name,
    c.dealer_email,
    s.id                          as netsuite_salesrep_id
from "__hss_magento_salesorder" o
left join "__hss_magento_customer" c on o.customer_id = c.id
left join "__hss_schema_customer_group_price_level" g on o.customer_group_id = g.magento_customer_group_id
left join "__hss_netsuite_salesrep" s on c.dealer_email = s.email 
where o.__id = @__id

-- fixture postgresql-1872d3bc36049a1ca933
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_nbr = s.order_nbr

-- fixture postgresql-188d71181fbcca8e636f
SELECT invoice
FROM __hss_tiremaster_invoices i
ORDER BY i.invoice::numeric DESC
LIMIT 1;

-- fixture postgresql-18f75857675c5ff7a93d
select to_char(p.date::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.date desc
limit 1;

-- fixture postgresql-19031e676fc550c3af06
SELECT 
  c.customer_id                    AS customer_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** v
  ON o.order_id = v.entity_id
LEFT JOIN **FixtureVariable3** i
  ON v.customer_id = i.customer_id
LEFT JOIN **FixtureVariable4** c
  ON i.company_id = c.__destination_id
WHERE o.__id = @__id

-- fixture postgresql-1982b227f11478f054fb
SELECT c.__id AS id
FROM "__hss_dataforma_contacts" c
WHERE c.__status & 2 = 0
  AND TRIM(c.id) = CASE
        WHEN COALESCE(TRIM(@contact_id), '') <> '' THEN TRIM(@contact_id)
        WHEN LOWER(COALESCE(TRIM(@root), '')) = 'fixture' THEN TRIM(@root_id)
      END;

-- fixture postgresql-198336efb90be6e2762b
select to_char(to_timestamp(p.updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-19bf341bc401636155a2
SELECT o.__id                                                               AS __id,
      CASE
        WHEN COALESCE(o.shipping_address_country_code, 'fixture') = 'fixture' THEN 'fixture'
        ELSE 'fixture'
        END                                                                AS customer_tax_zone,
      CASE
        WHEN o.source_name = 'fixture' THEN 'fixture'
        WHEN c.__destination_id != '{}' THEN c.__destination_id END AS customer_id,
      COALESCE(c.note, '')                                                 AS customer_note
FROM __hss_spf_refunded_sales_orders o
      LEFT JOIN __hss_shopify_sales_order_customers c
                ON o.customer_id = c.customer_id
WHERE o.__id = @__id

-- fixture postgresql-19bf8a6c3870899f6402
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_refunded_sales_order_transactions" s
left join "__hss_spf_refunded_sales_orders" t on t.refund_id = s.refund_id

-- fixture postgresql-1a1f7e6058d80610bfa9
SELECT c.id AS df_company_id
FROM **FixtureVariable1** c
WHERE c.alt_number = @customer_id;

-- fixture postgresql-1a2836e8af3c79ea4c0c
SELECT v.__id AS id
FROM __hss_acu_ship_vias v
WHERE v.__status & (2|4) = 0

-- fixture postgresql-1aa831cbfe59264699a0
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.name = s.contact_owner

-- fixture postgresql-1ab455820a0a7063264a
SELECT DISTINCT i.increment_id AS order_no,
                i.item_sku     AS sku,
                i.item_name    AS name
FROM __hss_magento_sales_order_items i
      INNER JOIN __hss_syteline_pick_workbench w
                  ON i.increment_id = w.order_no -- fixture
WHERE NOT EXISTS (SELECT 1
                  FROM __hss_syteline_pick_workbench w2
                  WHERE w2.order_no = i.increment_id
                    AND w2.item_sku = i.item_sku -- fixture
)
ORDER BY i.increment_id DESC, i.item_sku;

-- fixture postgresql-1b098bfeea14e7f28847
SELECT '1' AS has_company
FROM __hss_hexasync_shopify_companies
WHERE company_ext_id = @bill_to_customer_no::text
  AND coalesce(__destination_id, '') <> '{}'
LIMIT 1

-- fixture postgresql-1b16769d3fb5e4818eff
SELECT 
  c.customer_id                    AS customer_id
FROM __hss_magento_creditmemoitem o
LEFT JOIN __hss_magento_order v
  ON o.order_id = v.entity_id
LEFT JOIN __hss_magento_customer i
  ON v.customer_id = i.customer_id
LEFT JOIN __hss_acumatica_customer c
  ON i.company_id = c.__destination_id
WHERE o.__id = @__id

-- fixture postgresql-1b25fa9af94e237e9564
SELECT COUNT(*)::int AS total,
       string_agg(line, E'fixture' ORDER BY rn) FILTER (WHERE rn <= '{{ fixture_value }}'::int) AS lines
FROM (
  SELECT '- ' || a.order_name AS line,
         row_number() OVER (ORDER BY a.order_name) AS rn
  FROM __hss_audit_orders_not_syncing a
  WHERE (a.__status & 2) = 0
    AND a.__last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                          FROM __hss_audit_orders_not_syncing_daily_summaries)
    AND NOT EXISTS (SELECT 1
                    FROM __hss_shopify_sales_order s
                    WHERE s.order_name = a.order_name
                      AND s.__destination_id IS NULL
                      AND (s.__status & (2|4)) = 0
                      AND s.created_at::timestamptz >= now() - make_interval(days => '{{ fixture_value }}'::int))
) t

-- fixture postgresql-1b7be725d26fc1eb9299
update __hss_syteline_units
set __status = __status | 1
where ser_num = @ser_num
returning ser_num;

-- fixture postgresql-1bbb7edc1a91e2d380f3
SELECT SUM(NULLIF(t.amount, '')::numeric)                                          AS payment_amount,
       SUM(NULLIF(t.presentment_amount, '')::numeric)                              AS payment_presentment_amount,
       ROUND(SUM(NULLIF(t.amount, '')::numeric)
               / NULLIF(SUM(NULLIF(t.presentment_amount, '')::numeric), 0), 10)    AS payment_exchange_rate
FROM __hss_shopify_sales_order_transactions t
WHERE EXISTS (SELECT 1
              FROM __hss_shopify_sales_order o
              WHERE o.order_id = t.order_id
                AND o.__id = @__id)
      AND lower(t.kind) = 'fixture'
      AND (t.status IS NULL OR t.status = '' OR lower(t.status) = 'fixture')

-- fixture postgresql-1bf20ef14f4311f9fa84
SELECT
  a.id,
  a.attribute_name,
  a.attribute_value
FROM "__hss_netsuite_item_attributes" a
WHERE a.id = @id

-- fixture postgresql-1bf8fc1851c90aa29680
select  t3.__id as __from_id, 
        t3.__id, 
        t1.customer_group as __source_id, 
        t1.customer_group as __destination_id, 
        t1.customer_group, 
        t2.description as customer_group_name, 
        t1.price_type as field_type, 
        t1.rate
      from magento_mappings_tierprices t1
        left join	__hss_customer_groups t2
          on t1.customer_group = t2.__source_id
            join __hss_syteline_product_prices t3 
              on cast(t3.itm_unit_cost as float) > 0

-- fixture postgresql-1c073d1da39d604689d4
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-1c1bec68950f96161e4a
SELECT TO_CHAR(TO_TIMESTAMP(MAX(p.record_date), 'fixture') - MAKE_INTERVAL(days => @look_back_days::int), 'fixture') AS record_date
FROM __hss_syteline_unit_warranties p;

-- fixture postgresql-1c50a36d7cc6c0ec28e6
SELECT o.order_id,
      o.order_name,
      o.created_at,
      o.processed_at,
      o.cancelled_at,
      o.cancel_reason,
      o.fulfillment_status,
      o.financial_status,
      o.fulfillments_shipment_status,
      STRING_AGG(
          CASE
            WHEN p.__id IS NULL THEN
              'fixture' || l.line_item_sku || 'fixture'
            WHEN p.item_status = 'fixture' THEN
              'fixture' || l.line_item_sku || 'fixture'
            WHEN (o.__pushed_notes IS NOT NULL AND
                  SUBSTRING(o.__pushed_notes FROM 'fixture') LIKE
                  'fixture')
              OR (s.qty_available::NUMERIC < l.line_item_quantity::NUMERIC) THEN
              'fixture' || l.line_item_sku || 'fixture'
            WHEN o.__pushed_notes IS NOT NULL AND
                  NOT SUBSTRING(o.__pushed_notes FROM 'fixture') LIKE
                      'fixture' THEN
              'fixture' ||
              SUBSTRING(o.__pushed_notes FROM 'fixture')
            END,
          CONCAT(CHR(13), CHR(10))
      ) AS issues
FROM __hss_shopify_sales_order o
      LEFT JOIN __hss_shopify_sales_order_line_items l ON o.order_id = l.order_id
      LEFT JOIN __hss_shopify_product_variants v ON v.sku = l.line_item_sku AND v.product_id = l.line_item_product_id
      LEFT JOIN __hss_acu_stock_items p ON l.line_item_sku = p.inventory_id
      LEFT JOIN __hss_acumatica_product_stock s ON s.inventory_id = l.line_item_sku
WHERE o.__status & 1 > 0
  AND (o.__destination_id IS NULL OR o.__destination_id != '{}')
  AND o.cancelled_at IS NULL
  AND (p.__id IS NULL
  OR o.__pushed_notes IS NOT NULL
  OR s.qty_available::NUMERIC < l.line_item_quantity::NUMERIC)
  AND o.financial_status != 'fixture'
GROUP BY o.order_id, o.order_name, o.created_at, o.processed_at, o.cancelled_at,
        o.cancel_reason, o.fulfillment_status, o.financial_status, o.fulfillments_shipment_status
ORDER BY o.order_name DESC
LIMIT @__limit

-- fixture postgresql-1c6db130f2a2247c5c69
SELECT o.__id	as __from_id,
      cus.__id,
      case
        when c_user.company_id is not null 
          then c_user.__destination_id
        else cus.__destination_id
      end as __destination_id
FROM "__hss_magento_salesorder" o
LEFT JOIN "__hss_magento_customer" cus on o.customer_id = cus.id
LEFT JOIN __hss_magento_customer_company c_user on cus.id = c_user.id

-- fixture postgresql-1c7af130c1ab338eeb45
select
  max(case when upper(key) = 'fixture' then value end) as delay_period,
  max(case when upper(key) = 'fixture' then value end) as starting_point,
  max(case when upper(key) = 'fixture' then value end) as limit
from __hss_profile_settings
where upper(area) = 'fixture';

-- fixture postgresql-1cc778721f4d33478c68
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_ms365_csv_dropships" s
left join "__hss_shopify_productvariant" t
    on s.sku = t.sku
where (t.__status & 2) = 0

-- fixture postgresql-1d0a228025fb1d56fde3
SELECT c.customer_id as customer_id, c.note as customer_note
FROM __hss_acu_customer_primary_contacts c
WHERE LOWER(c.email) = LOWER(@email)

-- fixture postgresql-1d99d191cffd622359ca
UPDATE "__hss_ms_bc_customers"
SET __status = __status | 1
WHERE customer_no = @customer_no
RETURNING __id;
UPDATE "__hss_hexasync_shopify_customer_company_assignment"
SET __status = __status | 1
WHERE email = @email
RETURNING __id;

-- fixture postgresql-1d9d58f1b8fc6c02bc49
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "__hss_hs_spf_product_quantity_rules" s
left join "__hss_hs_spf_products" t on t.sku = s.sku

-- fixture postgresql-1ddf2687640300d4f00c
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
    on (t.sku = s.sku or t.sku = s.upc)
left join "**FixtureVariable3**" w
    on w.shopify_warehouse_id = t.location_id
where upper(w.warehouse_code) = 'fixture' and (t.__status & 2) = 0

-- fixture postgresql-1e1f1efa36109bceefd0
select to_char(to_timestamp(p.last_datetime_modified, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.last_datetime_modified, 'fixture') desc
limit 1;

-- fixture postgresql-1eaef4ed9b1f443af436
SELECT COUNT(*)::int AS total,
       string_agg(line, E'fixture' ORDER BY rn) FILTER (WHERE rn <= '{{ fixture_value }}'::int) AS lines
FROM (
  SELECT '- ' || s.order_name || 'fixture' || COALESCE(NULLIF(split_part(s.__pushed_notes, E'fixture', 1), ''),
                             CASE WHEN (s.__status & 32) > 0 THEN 'fixture' ELSE 'fixture' END) AS line,
         row_number() OVER (ORDER BY s.order_name) AS rn
  FROM **FixtureVariable1** s
  WHERE s.__destination_id IS NULL
    AND (s.__status & (2|4)) = 0
    AND s.created_at::timestamptz >= now() - make_interval(days => '{{ fixture_value }}'::int)
    AND NOT EXISTS (SELECT 1
                    FROM **FixtureVariable2** a
                    WHERE a.order_name = s.order_name
                      AND (a.__status & 2) = 0
                      AND a.__last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                                            FROM **FixtureVariable3**))
) t

-- fixture postgresql-1edcec8ae440b81cbafe
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN s.email IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.email !~* 'fixture' THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM **FixtureVariable1** s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-1f044ef525d54608897c
select to_char(to_timestamp(p.updated_at,'fixture') + interval '1' day, 'fixture') as updated_at
from hss_shopify_sales_order p
order by updated_at desc
limit 1;

-- fixture postgresql-1f0f8c091ad0314cbca5
SELECT
  v.df_warranty_type_id                        AS df_warranty_type_id,
  v.df_warranty_status_id                      AS df_warranty_status_id
FROM **FixtureVariable1** v
where v.acumatica_warranty_type = @df_warranty_type

-- fixture postgresql-1f1585d03fca80f68095
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 7) AS window_start_hour_utc;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 4) AS window_length_hours;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 1) AS look_back_days;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 10000) AS page_size;

-- fixture postgresql-1f1aa160d3b0f43095fe
SELECT CASE
        WHEN o.source_name = 'fixture'
          THEN 'fixture'
        ELSE c.__destination_id END    AS customer_nbr,
      o.__destination_id               AS order_nbr,
      t.gateway || '/' || t.payment_id AS last_trans_id,
      spm.acumatica_payment_method     AS payment_method,
      spm.acumatica_cash_account       AS cash_account,
      spm.acumatica_payment_type       AS payment_type
FROM **FixtureVariable1** t
      LEFT JOIN **FixtureVariable2** o
                ON o.refund_id = t.refund_id
      LEFT JOIN **FixtureVariable3** c
                ON c.customer_id = o.customer_id
      LEFT JOIN **FixtureVariable4** spm
                ON t.gateway = spm.shopify_payment_method
                AND lower(t.kind) = lower(spm.shopify_payment_kind)
WHERE t.__id = @__id

-- fixture postgresql-1f21fc55f7aae7f538f5
SELECT
  n.item_no,
  COALESCE(i.description, n.description) AS description
FROM "schema_non_item_skus" n
LEFT JOIN "__hss_ms_bc_items" i
  ON n.item_no = i.item_no
WHERE n.title = 'fixture'
LIMIT 1

-- fixture postgresql-1f2b4a56e94333bebaf9
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN l.line_item_sku IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN v.sku IS NULL THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.inventory_id IS NULL THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.item_status != 'fixture' THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_line_items
FROM __hss_shopify_sales_order s
LEFT JOIN __hss_shopify_sales_order_line_items l ON s.order_id = l.order_id
LEFT JOIN __hss_shopify_product_variants v ON v.sku = l.line_item_sku AND v.product_id = l.line_item_product_id
LEFT JOIN __hss_acu_stock_items p ON l.line_item_sku = p.inventory_id AND p.item_status = 'fixture'
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-1f699cf8b1dd03ea023d
SELECT *
FROM __hss_reference_product_metafield_mappings v
where (v.__status & (2|4)) = 0
  and __destination_id is null
  and v.mapping_type = 'fixture'

-- fixture postgresql-1f6b059bf5bffa22a9b3
SELECT COUNT(*)::text AS shared_count
FROM "__hss_ms_bc_customer_addresses"
WHERE __destination_id = @location_id
  AND __id::text <> @item_id
  AND (__status & 2) = 0;

-- fixture postgresql-1f7f6497b1eeaccd5cdd
SELECT s.id                                    AS publication_id,
       s.name                                  AS name,
       (SELECT STRING_AGG(m.acumatica_attribute_value, ',')
        FROM schema_sales_channel_mapping m
        WHERE m.__is_enabled = TRUE
          AND m.shopify_publication_id = s.id) AS attribute_values
FROM __hss_spf_sales_channels s

-- fixture postgresql-1fb99ec31dbe639a36c4
select coalesce(r."code", c.state) as magento_region, r.id as magento_region_id
from "**FixtureVariable1**" c
left join "**FixtureVariable2**" r on c.state = r.code or c.state = r.name
where c.__id = @__id

-- fixture postgresql-1fc0449d93778aa9271a
SELECT 
          s.id,
          s.increment_id,
          p.payment_id ,
          p.cc_last4,
          p.cc_trans_id
        FROM "__hss_magento_salesorder" s
        left join "__hss_magento_sales_order_payment" p on s.id = p.order_id 
        where s.__id = @__id

-- fixture postgresql-1fdf81a4a0fe978edb5f
SELECT __hss_syteline_units.item,
      __hss_syteline_units.ser_num,
      __hss_syteline_units.usr_num,
      __hss_syteline_units.usr_seq,
      __hss_syteline_units.cust_num,
      __hss_companies.name                              AS cust_name,
      __hss_syteline_units.co_num,
      __hss_syteline_units.comp_id,
      __hss_syteline_units.description,
      __hss_syteline_units.ship_date,
      __hss_syteline_units.install_date,
      __hss_syteline_units.ind_hull_id,
      __hss_syteline_units.ind_engine_hours,
      __hss_syteline_units.record_date,
      __hss_syteline_active_unit_consumers.cons_name,
      @start_date as start_date,
      @end_date as end_date,
      @record_date as warranty_record_date
FROM __hss_syteline_units
INNER JOIN (
  SELECT ser_num, MAX(record_date) AS record_date
  FROM __hss_syteline_units
  GROUP BY ser_num
) a ON a.ser_num = __hss_syteline_units.ser_num AND a.record_date = __hss_syteline_units.record_date
LEFT JOIN __hss_syteline_active_unit_consumers ON __hss_syteline_units.ser_num = __hss_syteline_active_unit_consumers.ser_num
LEFT JOIN __hss_companies ON __hss_companies.cust_num = __hss_syteline_units.cust_num
WHERE __hss_syteline_units.comp_id = @comp_id

-- fixture postgresql-1fe303487a4fdedeafeb
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_product_brand_vendor_mismatch"
order by __updated_at desc
limit 1;

-- fixture postgresql-2002e3baf1e71faa8949
SELECT v.inventory_item_id as id
FROM "__hss_shopify_productvariant" v
WHERE v.sku = @sku 
  AND (v.__status & 2) = 0

-- fixture postgresql-20585f3413c9a399e8a8
SELECT c.__id AS id
FROM "**FixtureVariable1**" c
WHERE c.__status & 2 = 0
  AND TRIM(c.id) = CASE
        WHEN COALESCE(TRIM(@contact_id), '') <> '' THEN TRIM(@contact_id)
        WHEN LOWER(COALESCE(TRIM(@root), '')) = 'fixture' THEN TRIM(@root_id)
      END;

-- fixture postgresql-206081b5626996c063e0
SELECT k.cache_value AS file_id, i.posting_date, i.invoice_no
FROM **FixtureVariable1** i
JOIN __hx_item_cached k
      ON k.object_id = '**FixtureVariable2**'::uuid
      AND k.cache_key = 'fixture'
      AND k.source_hashed_keys = '{}' || array_to_string(ARRAY(
            SELECT get_byte(i.__hashed_keys, n)
            FROM generate_series(0, length(i.__hashed_keys) - 1) n), ', ') || ']'
WHERE i.bill_to_customer_no = @company_ext_id::text
  AND k.cache_value LIKE 'fixture'

-- fixture postgresql-208f7a437cfd391ee2a1
SELECT i.__id                                               AS __from_id,
      i.__id                                               AS __id,
      CASE WHEN sp.product_id IS NOT NULL THEN sp.__id END AS __destination_id,
      sp.sku,
      sp.product_id,
      sp.variant_id
FROM __hss_skyfish_images i
      LEFT JOIN __hss_bc_product b ON b.item_no = i.sku
      LEFT JOIN (SELECT p.id AS product_id, v.id AS variant_id, v.sku, p.created_at, p.__id
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v
                                  ON p.id = v.product_id) sp ON i.sku = sp.sku

-- fixture postgresql-20b8c129651a926bd096
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**" p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-20cbf373c2889ea9bdd7
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
SELECT
  MD5(CONCAT_WS('|',
    p.customer, p.payment_ref, COALESCE(p.cury_id, ''), p.payment_amount,
    COALESCE(p.payment_date, ''), COALESCE(p.adj_fin_period_id, ''),
    COALESCE(p.doc_desc, '')
  )) AS group_key,
  p.customer,
  p.payment_ref,
  COALESCE(p.cury_id, '') AS cury_id,
  p.payment_amount,
  COALESCE(p.payment_date, '') AS payment_date,
  COALESCE(p.adj_fin_period_id, '') AS adj_fin_period_id,
  COALESCE(p.doc_desc, '') AS doc_desc,
  CAST(COUNT(*) AS VARCHAR) AS duplicate_count,
  STRING_AGG(p.reference_nbr, ', ' ORDER BY p.reference_nbr) AS ref_nbr_list,
  CAST(MIN(NULLIF(p.created_date_time, '')::TIMESTAMP) AS VARCHAR) AS first_created_time,
  CAST(MAX(NULLIF(p.created_date_time, '')::TIMESTAMP) AS VARCHAR) AS last_created_time
FROM "**FixtureVariable1**" p
WHERE UPPER(COALESCE(p.type, '')) IN ('fixture', 'fixture')
  AND UPPER(COALESCE(p.status, '')) <> 'fixture'
  AND NULLIF(p.payment_ref, '') IS NOT NULL
  AND NULLIF(p.created_date_time, '') IS NOT NULL
GROUP BY
  p.customer,
  p.payment_ref,
  COALESCE(p.cury_id, ''),
  p.payment_amount,
  COALESCE(p.payment_date, ''),
  COALESCE(p.adj_fin_period_id, ''),
  COALESCE(p.doc_desc, '')
HAVING COUNT(*) > 1
   AND EXTRACT(EPOCH FROM (
         MAX(NULLIF(p.created_date_time, '')::TIMESTAMP)
       - MIN(NULLIF(p.created_date_time, '')::TIMESTAMP)
       )) <= 300

-- fixture postgresql-20db0b1405feef3434eb
WITH cte AS (SELECT p.item_no      AS sku,
                    sp.shopify_product_id,
                    sc.currency,
                    psp.sales_code,
                    sc.publication_id,
                    CASE
                      WHEN p.b2b = '1'
                        AND p.active = '1'
                        AND (CAST(REPLACE(REPLACE(psp.unit_price, '.', ''), ',', '.') AS numeric) > 0)
                        THEN '1'
                      ELSE '1' END AS b2b
            FROM schema_sales_code_mapping m
                    LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
                    LEFT JOIN __hss_bc_product_sales_prices psp ON m.bc_sales_code = psp.sales_code
                    LEFT JOIN __hss_bc_product p ON p.item_no = psp.item_no
                    LEFT JOIN (SELECT p.id  AS shopify_product_id,
                                      v.sku AS sku,
                                      v.id  AS shopify_variant_id
                              FROM __hss_shopify_products p
                                      LEFT JOIN __hss_shopify_product_variants v
                                                ON p.id = v.product_id) sp
                              ON sp.sku = p.item_no
            WHERE p.item_no = @item_no
              AND m.bc_sales_code = @sales_code)
SELECT *
FROM cte
UNION ALL
SELECT DISTINCT cte.sku                                       AS sku,
                cte.shopify_product_id                        AS shopify_product_id,
                sc.currency                                   AS currency,
                m.bc_sales_code                               AS sales_code,
                sc.publication_id                             AS publication_id,
                CASE WHEN cte.b2b = '1' THEN '1' ELSE '1' END AS b2b
FROM cte
      LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = 'fixture'
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
WHERE cte.sku = @item_no
and cte.sales_code = @sales_code

-- fixture postgresql-20f1721957b5c55e6661
SELECT 
  so.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN tm.maileg_tax_state_code IS NULL THEN 'fixture' || COALESCE(so.shipping_address_province_code, so.billing_address_province_code) || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_tax_mapping
FROM __hss_shopify_maileg_sales_orders so
LEFT JOIN taxes_mapping tm
  ON tm.maileg_tax_state_code = COALESCE(so.shipping_address_province_code, so.billing_address_province_code)
WHERE so.__id = @hss_id::uuid

-- fixture postgresql-21001bcbb7b902e0fa8e
SELECT v.id, v.email, v.first_name, v.last_name, v.state, v.tax_exempt, v.phone, v.company
FROM hss_shopify_customer v
LEFT JOIN hss_shopify_sales_order s ON v.id = s.customer_id
WHERE 
  s.__id = @hss_id::uuid

-- fixture postgresql-212c139d74fecd48b014
SELECT
  netsuite_product_availability_id,
  magento_product_availability_id
FROM "**FixtureVariable1**" m
WHERE (m.__status & 2) = 0

-- fixture postgresql-21d3d6e138c2a98a6431
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.sku and (t.__status & 2) = 0

-- fixture postgresql-21df3ca5648b1b1adec8
select p.record_date
from __hss_syteline_customer_groups p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-22144991397aef35c378
select p.record_date
from __hss_syteline_consumers p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-228c4c1a3e6a73c7a603
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_acu_pm_buildings
  ADD COLUMN IF NOT EXISTS building_type_id varchar(10000);

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-22c86d34bb5d5de607e3
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_magento_creditmemoitem" s
left join "__hss_magento_order" t on s.order_id = t.entity_id

-- fixture postgresql-231e803c3396fec14401
select p.updated_at
from __hss_mag_inv_pdf p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-233161684db0946c6398
SELECT COALESCE(p.item_no, '') AS sku,
      t.title                 AS title,
      t.description           AS description,
      (CASE
          WHEN p.active = '1' OR p.usa_active = '1' THEN 'fixture'
          ELSE 'fixture'
        END)                  AS status
FROM __hss_bc_product p
      LEFT JOIN (SELECT item_no,
                        MAX(CASE WHEN variant = 'fixture' THEN maileg_description END)  AS description,
                        MAX(CASE WHEN variant = 'fixture' THEN maileg_description END) AS title
                  FROM __hss_bc_product_translations
                  WHERE languagecode = 'fixture'
                    AND item_no = @item_no
                  GROUP BY item_no) AS t ON t.item_no = p.item_no
WHERE p.item_no = @item_no
GROUP BY p.item_no, p.b2b, p.active, p.usa_active, t.title, t.description

-- fixture postgresql-234ba668c2a3a7003cb9
select p.updated_at
from __hss_magento_shipments p
order by p.updated_at desc
limit 1;

-- fixture postgresql-23675cead58f4d4d3c3c
SELECT value AS group_id
FROM "__hss_reference_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS record_path
FROM "__hss_reference_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS worksheet_name
FROM "__hss_reference_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS data_range
FROM "__hss_reference_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-23776e115cc94ffeea30
select 'fixture' as error_message_missing_customer_order_line
from "__hss_indmar_shipment_not_synced_notification" s
join "__hss_syteline_shipment_line_items" l on s.shipmentid = l.shipmentid
where s.__id = @__id and
  not exists (
        select 1
        from __hss_syteline_customer_order_lines c
        where c.customerorderid = l.order_id
      )

-- fixture postgresql-239904e5c72102773833
SELECT s.order_name,
       s.created_at,
       CASE WHEN (s.__status & 32) > 0 THEN '1' END AS held,
       split_part(s.__pushed_notes, E'fixture', 1) AS push_note
FROM **FixtureVariable1** s
WHERE s.__destination_id IS NULL
  AND (s.__status & (2|4)) = 0
  AND s.created_at::timestamptz >= now() - make_interval(days => '{{ fixture_value }}'::int)
ORDER BY s.order_name

-- fixture postgresql-23a9578302e2c62685b8
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.last_modified::timestamptz desc
limit 1;

-- fixture postgresql-243e624870e1e62da084
WITH limits AS (
  SELECT COALESCE(NULLIF((SELECT p.value
                          FROM **FixtureVariable1** p
                          WHERE UPPER(p.area) = 'fixture'
                            AND UPPER(p.key) = 'fixture'
                          LIMIT 1), ''), '1')::int AS po_number_length_limit
)
SELECT
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN length(s.po_number) > l.po_number_length_limit THEN 'fixture' || s.po_number || 'fixture' || l.po_number_length_limit || 'fixture' || length(s.po_number) || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_po_number_too_long
FROM **FixtureVariable2** s
CROSS JOIN limits l
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-248eee8eb7a649311928
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_spf_acu_refunded_sales_order_details" s
left join "__hss_spf_refunded_sales_order_line_items" t on t.order_id = s.order_id

-- fixture postgresql-24b6d92dc57c6d6aaf5e
SELECT v.inventory_item_id as id
FROM "**FixtureVariable1**" v
WHERE (v.sku = @sku OR v.sku = @upc) 
  AND (v.__status & 2) = 0
  AND COALESCE(@active_twin_skus::text, '') = ''

-- fixture postgresql-24c52fd8360656206dad
select to_char(to_timestamp(p.system_modified_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.system_modified_at, 'fixture') desc
limit 1;

-- fixture postgresql-24f5502628819cd7b724
SELECT order_prefix from shopify_order_prefix
ORDER BY TO_TIMESTAMP(last_updated, 'fixture') DESC
LIMIT 1;

-- fixture postgresql-2530d75fb0b61e9e073f
WITH translatable AS (
    SELECT
        t.__id,
        t.variant,
        t.item_no,
        t.language_code,
        t.maileg_description,
        r.shopify_resource,
        r.shopify_key,
        r.shopify_resource_key,
        l.language_code_2 AS translation_locale,
        CASE
            WHEN r.shopify_resource = 'fixture' THEN s.admin_gid
            WHEN r.shopify_resource = 'fixture' THEN m.__destination_id
        END AS translation_resource_id,
        CASE
            WHEN r.shopify_resource = 'fixture' AND r.shopify_key = 'fixture' THEN s.title
            WHEN r.shopify_resource = 'fixture' AND r.shopify_key = 'fixture' THEN s.description_html
            WHEN r.shopify_resource = 'fixture' THEN m.value
        END AS translatable_content
    FROM **FixtureVariable1** t
    LEFT JOIN **FixtureVariable2** r 
        ON r.bc_variant_code = t.variant
    LEFT JOIN "**FixtureVariable3**" l 
        ON l.language_code_3 = t.language_code
    LEFT JOIN (
        SELECT DISTINCT
            v.sku,
            p.admin_gid,
            p.title,
            p.description,
            p.description_html
        FROM **FixtureVariable4** v
        LEFT JOIN **FixtureVariable5** p
            ON v.product_id = p.id
        WHERE (v.__status & 2) = 0
    ) s ON s.sku = t.item_no
    LEFT JOIN **FixtureVariable6** m 
        ON m.sku = t.item_no AND m.key = r.shopify_key
    WHERE t.maileg_description IS NOT NULL
)

SELECT
    translation_resource_id,
    translation_locale,
    shopify_resource_key AS translation_key,
    maileg_description AS translation_value,
    translatable_content,
    SUBSTR(
        CAST(
            SHA256(
                convert_to(
                    BTRIM(translatable_content),
                    'fixture'
                )
            ) AS varchar
        ),
        3, 64
    ) AS translatable_content_digest
FROM translatable
WHERE translation_resource_id IS NOT NULL
  AND shopify_resource_key IS NOT NULL
  AND translatable_content IS NOT NULL
  AND __id = @__id

-- fixture postgresql-253828752c9946fb0d32
select
    v.id,
    v.increment_id,
    i.item_product_id, 
    i.item_sku, 
    i.item_qty_ordered, 
    i.item_price, 
    i.item_product_type,
    p.__destination_id
  from __hss_indmar_sales_order_not_synced_notification o
  left join __hss_magento_sales_orders v on o.id = v.id
  left join "__hss_magento_sales_order_items" i on i.increment_id = v.increment_id
  left join "__hss_products" p on (p."__destination_id" = i.item_product_id or p.item = i.item_sku) 
    and (i.item_product_type = 'fixture' or i.item_product_type = 'fixture')
where o.__id = @__id

-- fixture postgresql-254de48a033d5198866a
-- fixture
SELECT
  s.__id                                                         AS __from_id,
  t.__id,
  r.acumatica_order_type,
  CASE WHEN r.auto_invoiced = 'fixture' THEN t.__destination_id END AS __destination_id
FROM __hss_spf_fulfilled_sales_orders s

-- fixture
LEFT JOIN __hss_shopify_sales_order t
  ON t.order_id = s.order_id

-- fixture
LEFT JOIN (
  SELECT DISTINCT ON (order_id)
    order_id,
    source,
    shipping_code
  FROM __hss_spf_sales_order_shipping_lines
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
) sl
  ON sl.order_id = t.order_id

-- fixture
LEFT JOIN LATERAL (
  SELECT r.sales_order_type, r.acumatica_order_type, r.auto_invoiced
  FROM schema_sales_order_type_mapping r
  WHERE
    (SPLIT_PART(r.rule, '||', 1) = t.source_name OR SPLIT_PART(r.rule, '||', 1) = '*')
    AND (
      (SPLIT_PART(r.rule, '||', 2) = 'fixture' AND COALESCE(t.shipping_lines_source, sl.source) IS NULL) OR
      (SPLIT_PART(r.rule, '||', 2) = COALESCE(t.shipping_lines_source, sl.source)) OR
      (SPLIT_PART(r.rule, '||', 2) = '*')
    )
    AND (
      (SPLIT_PART(r.rule, '||', 3) = 'fixture' AND t.fulfillments_service IS NULL) OR
      (SPLIT_PART(r.rule, '||', 3) = t.fulfillments_service) OR
      (SPLIT_PART(r.rule, '||', 3) = '*')
    )
    AND (
      (SPLIT_PART(r.rule, '||', 4) = 'fixture' AND COALESCE(t.shipping_lines_code, sl.shipping_code) IS NULL) OR
      (SPLIT_PART(r.rule, '||', 4) = COALESCE(t.shipping_lines_code, sl.shipping_code)) OR
      (SPLIT_PART(r.rule, '||', 4) = '*')
    )
  ORDER BY r.priority
  LIMIT 1
) r ON TRUE

-- fixture postgresql-2578af426893cfd2855d
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_sales_orders p
order by p.last_modified desc
limit 1;

-- fixture postgresql-25882f42a94d47a5e1ed
SELECT COALESCE(
          (COALESCE(o.shipping_address_zip, '1') ~ v1.postal_code_validation_regexp AND
            COALESCE(o.billing_address_zip, '1') ~ v2.postal_code_validation_regexp)::text,
          'fixture'
      ) AS is_valid_postcode
FROM **FixtureVariable1** o
      LEFT JOIN **FixtureVariable2** v1
                ON COALESCE(o.shipping_address_country_code, 'fixture') = v1.country_id
      LEFT JOIN **FixtureVariable2** v2
                ON COALESCE(o.billing_address_country_code, 'fixture') = v2.country_id
WHERE o.__id = @__id

-- fixture postgresql-25a95f98a5a23f9505b3
SELECT SUM(NULLIF(t.amount, '')::numeric)                                          AS refund_payment_amount,
       SUM(NULLIF(t.presentment_amount, '')::numeric)                              AS refund_payment_presentment_amount,
       ROUND(SUM(NULLIF(t.amount, '')::numeric)
               / NULLIF(SUM(NULLIF(t.presentment_amount, '')::numeric), 0), 10)    AS refund_payment_exchange_rate
FROM **FixtureVariable1** t
WHERE EXISTS (SELECT 1
              FROM **FixtureVariable2** o
              WHERE o.refund_id = t.refund_id
                AND o.__id = @__id)
      AND lower(t.kind) = 'fixture'
      AND (t.status IS NULL OR t.status = '' OR lower(t.status) = 'fixture')

-- fixture postgresql-2639ab9e2d05836c2384
select to_char(p.updated_at::timestamptz - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-266f0e9a35b79f4aa3b2
SELECT i.__id                                          AS __from_id,
      i.__id,
      v.__destination_id                              AS __destination_id,
      COALESCE(a1.cust_num, a2.cust_num, a3.cust_num) AS cust_num,
      COALESCE(a1.cust_seq, a2.cust_seq, a3.cust_seq) AS cust_seq,
      c.terms_code,
      v.order_comment,
      v.payment_po_number,
      a.magento_shipping_method,
      a.syteline_shipping_method
FROM "__hss_magento_sales_order_items" i
      LEFT JOIN "__hss_magento_sales_orders" v on v.increment_id = i.increment_id
      LEFT JOIN "__hss_magento_addresses" a1 ON a1.id = v.shipping_address_id
      LEFT JOIN "__hss_magento_order_shipping_addresses" a2 ON a2.customer_address_id = v.shipping_address_id
      LEFT JOIN "__hss_cached_addresses" a3 ON a3.address_id = v.shipping_address_id
      LEFT JOIN "__hss_companies" c ON c."__destination_id" = v.company_id
      LEFT JOIN "shipping_method_mapping" a on a.magento_shipping_method = v.shipping_address_method

-- fixture postgresql-26b1077ac238d2d3d257
select to_char(to_timestamp(p.posting_date, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_ms_bc_sales_invoice_header p
order by to_timestamp(p.posting_date, 'fixture') desc
limit 1;

-- fixture postgresql-26cc945111f2e2556df3
SELECT c.name               AS bc_customer_name,
       c.contact            AS bc_customer_contact,
       c.phone_no           AS bc_customer_phone_no,
       c.email              AS bc_customer_email,
       c.payment_terms_code AS bc_customer_payment_terms_code
FROM "**FixtureVariable1**" v
      LEFT JOIN "**FixtureVariable2**" c
                ON LOWER(c.email) = LOWER(v.email)
WHERE v.__id = @__id

-- fixture postgresql-27588e0a0393da3f4abe
SELECT t.pre_tax_amount::numeric                                                            AS taxable_amount,
      t.amount::numeric                                                                    AS tax_amount,
      CASE
        WHEN COALESCE(o.shipping_address_country_code, o.billing_address_country_code) = 'fixture'
          THEN t.title
        ELSE 'fixture' END                                                               AS tax_id,
      t.rate::numeric * 100                                                                AS tax_rate
FROM **FixtureVariable1** t
      LEFT JOIN **FixtureVariable2** o ON t.order_id = o.order_id
WHERE EXISTS (SELECT 1
              FROM **FixtureVariable2** c
              WHERE c.order_id = t.order_id
                AND c.__id = @__id)

-- fixture postgresql-275a939cf0015ad3214f
SELECT COUNT(*)::int AS total,
       string_agg(line, E'fixture' ORDER BY rn) FILTER (WHERE rn <= '{{ fixture_value }}'::int) AS lines
FROM (
  SELECT '- ' || s.order_name || 'fixture' || COALESCE(NULLIF(split_part(s.__pushed_notes, E'fixture', 1), ''),
                             CASE WHEN (s.__status & 32) > 0 THEN 'fixture' ELSE 'fixture' END) AS line,
         row_number() OVER (ORDER BY s.order_name) AS rn
  FROM __hss_shopify_sales_order s
  WHERE s.__destination_id IS NULL
    AND (s.__status & (2|4)) = 0
    AND s.created_at::timestamptz >= now() - make_interval(days => '{{ fixture_value }}'::int)
    AND NOT EXISTS (SELECT 1
                    FROM __hss_audit_orders_not_syncing a
                    WHERE a.order_name = s.order_name
                      AND (a.__status & 2) = 0
                      AND a.__last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                                            FROM __hss_audit_orders_not_syncing_daily_summaries))
) t

-- fixture postgresql-276114b541cd1639887b
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN length(s.po_number) > 25 THEN 'fixture' || s.po_number || 'fixture' || length(s.po_number) || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_po_number_too_long
FROM __hss_shopify_maileg_sales_orders s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-2763b2fea232a3118905
select to_char(to_timestamp(p.created_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as created_at
from **FixtureVariable1** p
order by to_timestamp(p.created_at, 'fixture') desc
limit 1;

-- fixture postgresql-27a74e3ec14ef7148a68
SELECT s.__id AS __from_id,
      s.__id,
      p.__destination_id
FROM __hss_ms_bc_item_translation s
      LEFT JOIN __hss_hs_spf_products p
                ON s.item_no = p.sku

-- fixture postgresql-27cfe7db97191d0ce59f
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_shopify_maileg_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-281d76e83357c0fcb2cb
SELECT 
  msd.sku,
  msd.upc,
  msd.description,
  msd.ats
FROM
  "**FixtureVariable1**" msd 
LEFT JOIN "**FixtureVariable2**" mp ON msd.sku = mp.sku OR msd.upc = mp.sku
WHERE mp.sku is null
LIMIT @__limit

-- fixture postgresql-282729672e1a2f0c52a0
SELECT 
          i.itemid as netsuite_sku,
          p.sku	as magento_sku,
          p.id 	as magento_id
        FROM __hss_netsuite_itemprice i
        left join __hss_magento_product p on i.itemid = p.sku
        where i.__id = @__id

-- fixture postgresql-2874cc5a8ef635aa8b0b
(SELECT 1
 FROM "__hss_spf_inventory_items" i
 JOIN "__hss_reference_warehouse_mappings" w
   ON w.shopify_warehouse_id = i.location_id
  AND UPPER(w.warehouse_code) = 'fixture'
  AND (w.__status & 6) = 0
 WHERE ARRAY[_.sku, _.upc] && ARRAY(
         SELECT unnest(ARRAY[twin.sku, twin.upc])
         FROM "__hss_ms_365_dropship" twin
         WHERE (twin.__status & 2) <> 0)
   AND i.sku IN (_.sku, _.upc)
   AND i.sku IN (
         SELECT unnest(ARRAY[twin.sku, twin.upc])
         FROM "__hss_ms_365_dropship" twin
         WHERE (twin.__status & 2) <> 0)
   AND i.sku IN (SELECT v.sku FROM "__hss_shopify_productvariant" v WHERE (v.__status & 2) = 0)
   AND i.quantity_name = 'fixture'
   AND (i.__status & 2) = 0
   AND i.quantity::numeric <> CASE WHEN COALESCE(NULLIF(regexp_replace(_.ats, '{}', '', 'fixture'), ''), '1')::numeric <= 2
                                   THEN 0
                                   ELSE regexp_replace(_.ats, '{}', '', 'fixture')::numeric END
 LIMIT 1)

-- fixture postgresql-287c4e753c78c4cb3a25
SELECT COALESCE(v.media_id,v.filename) AS alt_text
FROM **FixtureVariable1** v
where v.__id = @__id

-- fixture postgresql-28b71d15cecceab5ff80
select to_char(to_timestamp(p.updated_at, 'fixture') - interval 'fixture', 'fixture') as updated_at
from __hss_shopify_product p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-28bd148398548867db31
SELECT psp.sales_code                 AS bc_sales_code,
       COALESCE(psp.unit_price, '1')  AS price_amount
FROM "__hss_ms_bc_sales_prices" psp
WHERE psp.item_no = @item_no

-- fixture postgresql-621e716069580e2c519d
select v.__id as __from_id,
  l.*
from hss_cust12_product_category v
left join "hss_cust12_category" l on l.id = v.category_id

-- fixture postgresql-28fc9c83a11c32095f81
SELECT 
  so.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN cctm.customer_number IS NULL THEN 'fixture' || so.shipping_address_country_code || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_country_mapping
FROM __hss_shopify_maileg_sales_orders so
LEFT JOIN country_customer_taxes_mapping cctm ON so.shipping_address_country_code = cctm.country_code
WHERE so.__id = @hss_id::uuid

-- fixture postgresql-290782b7e9099040c7f7
select 
  s.__id as __from_id,
  s.__id,
  t.magento_customer_category_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.netsuite_customer_category_id = s.category

-- fixture postgresql-290e818bbb20beb47715
select value as look_back_period
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';
select coalesce(nullif(max(value), ''), '1') as page_size
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-2931b528492cc9e5391e
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acu_customers p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-29450174593ce80bbd59
SELECT CASE WHEN v.code LIKE 'fixture' THEN '1' ELSE '1' END AS is_default_address
FROM **FixtureVariable1** v
where v.__id = @__id

-- fixture postgresql-2981e90634d8d80f077d
SELECT
  REPLACE(c.order_name, 'fixture', '') AS so_header_external_document_no,
  c.order_admin_gid,
  c.note
FROM **FixtureVariable1** c
WHERE c.order_id = @order_id

-- fixture postgresql-29854193915ad1d26e1b
select
  s.__id as __from_id,
  case
    when c.code is null or r.__id is not null
      or not exists (select 1 from "**FixtureVariable1**" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)
  end as __id,
  case
    when c.code is null or r.__id is not null
      or not exists (select 1 from "**FixtureVariable1**" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)::text
  end as __destination_id
from "**FixtureVariable2**" s
cross join lateral (values
  (nullif(upper(trim(s.shipping_address_country_code)), ''))
) c(code)
left join "**FixtureVariable1**" r
  on upper(trim(r.code)) = c.code and r.__status & (2|4) = 0

-- fixture postgresql-29965989b5b2d957bf3a
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
      on t.company_ext_id = s.company_ext_id
        and t.__destination_id is not null 
        and t.__destination_id != '{}' 
        and t.__destination_id != '{}'

-- fixture postgresql-2997216968b2e5d18436
SELECT DISTINCT
  CASE 
    WHEN v.inventory_item_id LIKE 'fixture' THEN v.inventory_item_id
    ELSE 'fixture' || v.inventory_item_id
  END as id
FROM **FixtureVariable1** v
WHERE UPPER(v.sku) = UPPER(@sku) and v.__status & 2 = 0

-- fixture postgresql-2998b785bd6fd620f406
SELECT p.item_no,
      v.product_id,
      'fixture'                  AS key,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN p.height != '1'
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.height, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.width != '1'
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.width, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.depth != '1'
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.depth, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.net_weight != '1'
                THEN CONCAT('fixture',
                            ROUND(CAST(p.net_weight AS numeric), 2),
                            'fixture') END
            ],
          ', '
      )                        AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'        AS key,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN p.measure_height != '1' AND p.measure_height IS NOT NULL
                THEN CONCAT('fixture',
                            ROUND(CAST(REPLACE(REPLACE(p.measure_height, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.measure_width != '1' AND p.measure_width IS NOT NULL
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.measure_width, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.measure_length != '1' AND p.measure_length IS NOT NULL
                THEN CONCAT('fixture',
                            ROUND(CAST(REPLACE(REPLACE(p.measure_length, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.measure_cubage != '1' AND p.measure_cubage IS NOT NULL
                THEN CONCAT('fixture',
                            ROUND(CAST(REPLACE(REPLACE(p.measure_cubage, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.measure_weight != '1' AND p.measure_weight IS NOT NULL
                THEN CONCAT('fixture',
                            ROUND(CAST(REPLACE(REPLACE(p.measure_weight, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END
            ],
          ', '
      )                        AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'              AS key,
      COALESCE(p.size, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                    AS key,
      COALESCE(p.recommended_agegroup, '') AS value,
      'fixture'             AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'      AS key,
      CASE
        WHEN p.age IS NOT NULL THEN
          CONCAT(REGEXP_REPLACE(TRIM(REGEXP_REPLACE(COALESCE(p.age, ''), '{}', ' ','fixture')), 'fixture', '_', 'fixture'), 'fixture')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'          AS key,
      COALESCE(p.age_description, '') AS value,
      'fixture'        AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                  AS key,
      COALESCE(p.quality_description, '') AS value,
      'fixture'            AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                          AS key,
      COALESCE(p.filling_description, '') AS value,
      'fixture'            AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                AS key,
      COALESCE(p.item_no, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'          AS key,
      CASE
        WHEN p.wash IS NOT NULL THEN
          CONCAT(REGEXP_REPLACE(TRIM(REGEXP_REPLACE(COALESCE(p.wash, ''), '{}', ' ','fixture')), 'fixture', '_', 'fixture'), 'fixture')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'               AS key,
      COALESCE(p.wash_description, '') AS value,
      'fixture'         AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'    AS key,
      CASE
        WHEN p.conformity IS NOT NULL THEN
          ARRAY_TO_STRING(
              ARRAY(
                  SELECT CONCAT(replace(element, ' ', '_'), 'fixture')
                  FROM UNNEST(STRING_TO_ARRAY(p.conformity, ', ')) AS element
                  WHERE element IN (SELECT conformity_value FROM bc_conformity_values)
              ), ', '
          )
        ELSE ''
        END                    AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'               AS key,
      COALESCE(p.conformity_description, '') AS value,
      'fixture'               AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture' AS key,
      ARRAY_TO_STRING(
          ARRAY(
              SELECT CONCAT(replace(element, ' ', '_'), 'fixture')
              FROM UNNEST(STRING_TO_ARRAY(p.conformity, ', ')) AS element
              WHERE element LIKE 'fixture'
          ), ', '
      )                        AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'               AS key,
      COALESCE(p.conformity_description, '') AS value,
      'fixture'               AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                              AS key,
      COALESCE(p.country_of_origin_name, '') AS value,
      'fixture'               AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'           AS key,
      COALESCE(p.related_item, '') AS value,
      'fixture'     AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'     AS key,
      CASE
        WHEN p.fsc_claim IS NOT NULL THEN
          CONCAT(REGEXP_REPLACE(TRIM(REGEXP_REPLACE(COALESCE(p.fsc_claim, ''), '{}', ' ','fixture')), 'fixture', '_', 'fixture'), 'fixture')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'              AS key,
      COALESCE(p.hs_code, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'           AS key,
      COALESCE(p.case_pack, '') AS value,
      'fixture'  AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                   AS key,
      COALESCE(p.carton_qty_per_unit, '') AS value,
      'fixture'            AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'  AS key,
      CASE
        WHEN CAST(REPLACE(SPLIT_PART(s.b2b_stock, ',', 1), '.', '') AS numeric) <= 0
          THEN COALESCE(p.expected_receipt_date, '')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN __hss_bc_product_stock s ON p.item_no = s.item_no
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'        AS key,
      CASE
        WHEN CAST(REPLACE(SPLIT_PART(s.b2b_stock, ',', 1), '.', '') AS numeric) <= 0 THEN 'fixture'
        ELSE 'fixture' END    AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN __hss_bc_product_stock s ON p.item_no = s.item_no
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      m.shopify_metafield_key      AS key,
      COALESCE(sp.unit_price, '1') AS value,
      'fixture'     AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id) AS v
                ON p.item_no = v.sku
      JOIN __hss_bc_product_sales_prices sp
            ON p.item_no = sp.item_no
      LEFT JOIN schema_sales_code_metafield_mapping m
                ON m.bc_sales_code = sp.sales_code
WHERE m.bc_sales_code IS NOT NULL
  AND p.item_no = @item_no
ORDER BY key

-- fixture postgresql-29a1cdef46c810ee6a66
select v.__id as __from_id, 
  v.__id,
  i.item_sku as __destination_id ,
  o.id as order_id,
  o.increment_id, 
  o.grand_total,
  o.subtotal,
  s.coi_qty_ordered_conv,
  s.coi_item,
  i.item_sku , 
  i.item_price ,
  i.item_qty_ordered ,
  i.item_name ,
  i.item_id
from "__hss_hexasync_shipments" v
left join __hss_syteline_shipments s on s.co_num = v.co_num and s.tracking_number = v.tracking_number
left join "__hss_magento_sales_orders" o on o.increment_id = s.co_num 
left join "__hss_magento_sales_order_items" i on i.increment_id = o.increment_id and i.item_sku = s.coi_item
where v.__id = any(@Ids) and s.coi_item != 'fixture' and i.item_sku is not null
order by v.__id, i.item_sku

-- fixture postgresql-29ff7199db139682134b
SELECT
    s.item_no                               AS item_no,
    s.available_inventory_on_location       AS available_inventory,
    i.quantity                              AS shopify_quantity,
    s.description                           AS description
FROM **FixtureVariable1** s
INNER JOIN **FixtureVariable2** w
    ON (
         s.inventory_location_code = w.bc_inventory_location_code
         OR (s.inventory_location_code IS NULL AND w.bc_inventory_location_code = 'fixture')
       )
INNER JOIN **FixtureVariable3** i
    ON s.item_no = i.sku
    AND i.location_id = w.shopify_location_id
    AND lower(i.quantity_name) = 'fixture'
    AND (i.__status & 2) = 0
WHERE abs(s.available_inventory_on_location::numeric - i.quantity::numeric) > '{{ fixture_value }}'::numeric
  AND s.item_no > '{{ fixture_value }}'
  AND (s.__status & 7) = 0
ORDER BY s.item_no
LIMIT '{{ fixture_value }}'::int

-- fixture postgresql-2a0e4b012be9f19fd248
select i.sku                                as sku,
      i.quantity                            as shopify_available_quantity,
      s.ats                                 as available_to_sell,
      p.product_title                       as title
from __hss_ms_365_dropship s
left join __hss_spf_inventory_items i
    on (s.upc = i.sku or s.sku = i.sku)
    and i.quantity_name = 'fixture'
left join __hss_shopify_productvariant p
    on i.inventory_item_id = split_part(p.inventory_item_id, '/', 5)
where (i.quantity::numeric - s.ats::numeric) > 0
  AND s.sku > '{{ fixture_value }}'
  AND (s.__status & 2) = 0
  AND (i.__status & 2) = 0
ORDER BY s.sku, s.upc
LIMIT {{ fixture_value }}

-- fixture postgresql-2aa4c2326e8b6bbe51ed
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id like 'fixture' then t.__destination_id end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.media_id = s.media_id

-- fixture postgresql-2aacabf8d893d7fd26bd
select
    count(1) filter (where o.has_live_variant) as remappable,
    count(1) filter (where not o.has_live_variant) as removed
from (
    select exists (
        select 1
        from **FixtureVariable1** l
        where (l.__status & 2) = 0
          and **FixtureVariable2**
    ) as has_live_variant
    from **FixtureVariable3** s
    join **FixtureVariable1** v
        on v.inventory_item_admin_gid = 'fixture' || regexp_replace(s.__destination_id, '.*/', '')
    where (s.__status & 2) = 0
      and (v.__status & 2) > 0
) o;

-- fixture postgresql-2ab7b698289ef299770b
select to_char(to_timestamp(p.updated_at,'fixture') + interval '1' day, 'fixture') as updated_at
from __hss_shopify_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-2ae450c186ece97f7b7b
SELECT item_no
FROM **FixtureVariable1**
WHERE __last_seen >= (SELECT COALESCE(MAX(CASE WHEN comment LIKE 'fixture' THEN collected_timestamp::bigint END),
                                      MAX(collected_timestamp::bigint),
                                      (EXTRACT(EPOCH FROM now()) * 1000)::bigint) - 100000
                      FROM **FixtureVariable2**)
ORDER BY item_no;

-- fixture postgresql-2afb5f6a714c3e0558ed
SELECT value as so_not_synced_notification_trello_card_id
FROM __hss_profile_settings v
where upper(v.area) = 'fixture'
and upper(v.key) = 'fixture';

-- fixture postgresql-2b34a426321dd7619842
SELECT 
ti.invno              as tiremaster_invno,
case when ti.__destination_id is not null then 'fixture' else '' end as sync_status,
ti.cat                as tiremaster_cat,
ti.active             as tiremaster_status,
ti.name               as tiremaster_name,
case when ics.cat is not null then 'fixture' else '' end as cat_status, 
case when ti.cat = ics.cat then 'fixture' else 
  case when sp.sku is not null then sp.sku else 'fixture' end end as sku
FROM "**FixtureVariable1**" ti
LEFT JOIN "**FixtureVariable2**" ics on ti.cat = ics.cat
LEFT JOIN "**FixtureVariable3**" sp on sp.sku = ti.invno
ORDER BY ti.invno
LIMIT @__limit

-- fixture postgresql-2ba7a25f9e2c835a2ac8
SELECT COALESCE(v.shipping_address_company, v.shipping_address_name) AS shipping_company,
      COALESCE(v.billing_address_company, v.billing_address_name)     AS billing_company,
      COALESCE(v.shipping_address_zip, '1')                       AS shipping_postalcode,
      COALESCE(v.billing_address_zip, '1')                        AS billing_postalcode,
      COALESCE(v.shipping_address_country_code, 'fixture')                 AS shipping_country,
      COALESCE(v.billing_address_country_code, 'fixture')                  AS billing_country
FROM __hss_spf_refunded_sales_orders v
WHERE v.__id = @__id

-- fixture postgresql-2bcc7135a22161e6ef36
SELECT string_agg(DISTINCT twin.sku, ', ') AS active_twin_skus
FROM "**FixtureVariable1**" v
JOIN "**FixtureVariable2**" twin
  ON twin.__id <> @__id
 AND (twin.__status & 2) = 0
 AND v.sku IN (twin.sku, twin.upc)
WHERE (v.sku = @sku OR v.sku = @upc)
  AND (v.__status & 2) = 0
  AND (@__status & 2) <> 0

-- fixture postgresql-2bf61981a155eb68e07a
UPDATE "**FixtureVariable1**"
SET __status = __status | 1
WHERE customer_no = @customer_no
RETURNING __id;
UPDATE "**FixtureVariable2**"
SET __status = __status | 1
WHERE email = @email
RETURNING __id;

-- fixture postgresql-2c142f5fb2a485c594df
SELECT c.customer_bc_no                                              AS customer_no,
      COALESCE(c.bill_to_customer_no, c.customer_bc_no)             AS company_no,
      c.name                                                        AS first_name,
      ''                                                            AS last_name,
      LOWER(c.email)                                                AS email,
      CONCAT(billing_address.address, billing_address.address2)     AS billing_address,
      billing_address.city                                          AS billing_city,
      billing_address.county                                        AS billing_providence,
      billing_address.zip_code                                      AS billing_zip,
      billing_address.country                                       AS billing_country,
      CONCAT(shippping_address.address, shippping_address.address2) AS shipping_address,
      shippping_address.city                                        AS shipping_city,
      shippping_address.county                                      AS shipping_providence,
      shippping_address.zip_code                                    AS shipping_zip,
      shippping_address.country                                     AS shippping_country,
      CONCAT('fixture', ARRAY_TO_STRING(
          ARRAY [
            CASE WHEN c.active = '1' THEN 'fixture' END,
            CASE WHEN c.blocked = '1' THEN 'fixture' END
            ],
          ', '
                  ), 'fixture')                                           AS tags,
      SUBSTRING(LOWER(c.language_code), 1, 2)                       AS locale
FROM __hss_bc_customers c
      LEFT JOIN (SELECT * FROM __hss_bc_customer_addresses a WHERE a.code = 'fixture') billing_address
                ON c.customer_bc_no = billing_address.customer_no
      LEFT JOIN (SELECT * FROM __hss_bc_customer_addresses a WHERE a.code = 'fixture') AS shippping_address
                ON c.customer_bc_no = shippping_address.customer_no
WHERE c.customer_bc_no = @customer_bc_no

-- fixture postgresql-2c557454d7f55c2cdc66
SELECT id FROM __hss_magento_ar_invoice_payment_dist ORDER BY CAST(id AS int) DESC LIMIT 1

-- fixture postgresql-2c74267bf5c6810699f5
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_magento_order" s
left join "__hss_magento_order_item" t on t.order_id = s.entity_id

-- fixture postgresql-2c858c1a54e282a240a8
select 
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "__hss_hs_spf_shopify_product_variant_metafields" s
where coalesce(s.__destination_id, '') <> '' or coalesce(s.value, '') <> ''

-- fixture postgresql-2c9aa69bbd928bbaa8f1
select
  s.__id as __from_id,
  case
    when nullif(upper(trim(s.shipping_address_country)), '') is null
      or nullif(trim(s.company_external_id), '') is not null
      or r.__id is not null
      or not exists (select 1 from "**FixtureVariable1**" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)
  end as __id,
  case
    when nullif(upper(trim(s.shipping_address_country)), '') is null
      or nullif(trim(s.company_external_id), '') is not null
      or r.__id is not null
      or not exists (select 1 from "**FixtureVariable1**" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)::text
  end as __destination_id
from "**FixtureVariable2**" s
left join "**FixtureVariable1**" r
  on upper(trim(r.code)) = nullif(upper(trim(s.shipping_address_country)), '') and r.__status & (2|4) = 0

-- fixture postgresql-2c9c84632dec96c73c02
WITH
-- fixture
filtered_invoices AS (
    SELECT
        __id,
        __source_id,
        invoice
    FROM "__hss_tiremaster_invoices"
    WHERE __id = @__id
),
filtered_invoice_lines AS (
    SELECT
        __source_id,
        qty,
        amount,
        invno,
        cat
    FROM "__hss_tiremaster_invoice_line_items"
    WHERE __source_id = @__source_id
),

-- fixture
kit_items AS (
    SELECT
        tmli.invno AS source_sku,
        COALESCE(ski.quantity::numeric, 1) AS kit_quantity,
        'fixture' AS item_type,
        sp.id AS product_id,
        sp.sku AS product_sku,
        sp.__status
    FROM filtered_invoice_lines tmli
    INNER JOIN "__hss_skulabs_kits" slk ON UPPER(tmli.invno) = UPPER(slk.listing_sku)
    LEFT JOIN "__hss_skulabs_kit_items" ski ON ski.kit_id = slk._id
    LEFT JOIN "__hss_skulabs_products" sp ON sp.id = ski.item_id
),

-- fixture
listing_items AS (
    SELECT
        tmli.invno AS source_sku,
        1::numeric AS kit_quantity,
        'fixture' AS item_type,
        sp.id AS product_id,
        sp.sku AS product_sku,
        sp.__status
    FROM filtered_invoice_lines tmli
    INNER JOIN "__hss_skulabs_listings" sll ON UPPER(tmli.invno) = UPPER(sll.sku)
    LEFT JOIN "__hss_skulabs_product_listings" spl ON spl.item_id = sll.id
    LEFT JOIN "__hss_skulabs_products" sp ON sp.id = spl.product_id
),

-- fixture
direct_sku_items AS (
    SELECT
        tmli.invno AS source_sku,
        1::numeric AS kit_quantity,
        'fixture' AS item_type,
        sp.id AS product_id,
        sp.sku AS product_sku,
        sp.__status
    FROM filtered_invoice_lines tmli
    LEFT JOIN "__hss_skulabs_products" sp ON UPPER(sp.sku) = UPPER(tmli.invno)
),

-- fixture
skulabs_items AS (
    SELECT * FROM kit_items
    UNION ALL
    SELECT * FROM listing_items
    UNION ALL
    SELECT * FROM direct_sku_items
),

-- fixture
deduped_items AS (
    SELECT *
    FROM (
        SELECT
            source_sku,
            kit_quantity,
            item_type,
            product_id,
            product_sku,
            __status,
            ROW_NUMBER() OVER (
                PARTITION BY source_sku
                ORDER BY
                    CASE item_type WHEN 'fixture' THEN 1 ELSE 2 END,
                    product_id NULLS LAST
            ) AS rn
        FROM skulabs_items
    ) ranked
    WHERE rn = 1
),

-- fixture
final_result AS (
    SELECT
        tmi.invoice,
        tmli.qty::numeric / si.kit_quantity AS quantity,
        tmli.amount AS total_amount,
        tmli.invno,
        ics.cat AS category_ignored,
        CASE
            WHEN ics.cat IS NULL AND (si.__status & 2) = 0 THEN si.product_id
        END AS item_id,
        CASE
            WHEN ics.cat IS NULL AND (si.__status & 2) = 0 THEN si.product_sku
        END AS item_sku,
        si.item_type AS type
    FROM filtered_invoices tmi
    JOIN filtered_invoice_lines tmli ON tmi.__source_id = tmli.__source_id
    LEFT JOIN deduped_items si ON tmli.invno = si.source_sku
    LEFT JOIN "__schema_ignore_categories" ics ON tmli.cat = ics.cat
)

-- fixture
SELECT * FROM final_result;

-- fixture postgresql-2cef58bcddec5e09d728
SELECT count(*) FROM (
  SELECT sku FROM __hss_spf_inventory_items
  WHERE lower(quantity_name) = 'fixture' AND (__status & 2) = 0
  GROUP BY sku HAVING count(DISTINCT quantity) > 1
) x;   -- fixture

-- fixture postgresql-2dc4cb92a119079453fe
SELECT __hss_syteline_units.item,
      __hss_syteline_units.ser_num,
      __hss_syteline_units.usr_num,
      __hss_syteline_units.usr_seq,
      __hss_syteline_units.cust_num,
      __hss_companies.name                              AS cust_name,
      __hss_syteline_units.co_num,
      __hss_syteline_units.comp_id,
      __hss_syteline_units.description,
      __hss_syteline_units.ship_date,
      __hss_syteline_units.install_date,
      __hss_syteline_units.ind_hull_id,
      __hss_syteline_units.ind_engine_hours,
      __hss_syteline_units.record_date,
      __hss_syteline_active_unit_consumers.cons_name,
      __hss_syteline_active_unit_warranties.start_date,
      __hss_syteline_active_unit_warranties.end_date,
      __hss_syteline_active_unit_warranties.record_date as warranty_record_date
FROM __hss_syteline_units
INNER JOIN (
  SELECT ser_num, MAX(record_date) AS record_date
  FROM __hss_syteline_units
  WHERE ser_num = @ser_num
  GROUP BY ser_num
) a ON a.ser_num = __hss_syteline_units.ser_num AND a.record_date = __hss_syteline_units.record_date
LEFT JOIN __hss_syteline_active_unit_consumers ON __hss_syteline_units.ser_num = __hss_syteline_active_unit_consumers.ser_num
LEFT JOIN __hss_syteline_active_unit_warranties ON __hss_syteline_active_unit_warranties.comp_id = __hss_syteline_units.comp_id
LEFT JOIN __hss_companies ON __hss_companies.cust_num = __hss_syteline_units.cust_num

-- fixture postgresql-2dd713c82de91d85e85f
select value as shipping_terms
from __hss__profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-2de135f85c1158f0e19e
SELECT CASE
        WHEN c.bill_to_customer_no IS NOT NULL
          AND c.bill_to_customer_no != c.customer_no
          THEN c.bill_to_customer_no
        ELSE c.customer_no
        END                                   AS company_ext_id,
      CASE
        WHEN c.bill_to_customer_no IS NOT NULL
          AND c.bill_to_customer_no != c.customer_no
          THEN 'fixture' || c.customer_no
        ELSE 'fixture' || c.customer_no
        END                                   AS location_ext_id,
      CASE
        WHEN a.customer_no IN (SELECT customer_no FROM **FixtureVariable1** WHERE code = 'fixture' AND __destination_id LIKE 'fixture')
          THEN '1'
        ELSE '1' END                          AS has_shipping_addresses,
      c.email                                 AS email,
      SUBSTRING(LOWER(c.language_code), 1, 2) AS locale,
      CASE
        WHEN a.type = 'fixture' THEN 'fixture'
        WHEN a.type = 'fixture' THEN 'fixture'
        END                                   AS address_type,
      a.address                               AS address_name,
      p.id                                    AS payment_terms_template_id,
      a.address                               AS address1,
      a.address2                              AS address2,
      a.city                                  AS city,
      a.country_code                          AS country_code,
      a.zip_code                              AS zip,
      a.county_code                           AS zone_code,
      CASE
        WHEN COALESCE(a.phone_no, c.phone_no) LIKE 'fixture'
          THEN COALESCE(a.phone_no, c.phone_no)
        ELSE 'fixture' || m.phone_code || ' ' || COALESCE(a.phone_no, c.phone_no)
        END                                   AS phone
FROM **FixtureVariable1** a
      LEFT JOIN **FixtureVariable2** c
            ON a.customer_no = c.customer_no
      LEFT JOIN **FixtureVariable3** m
            ON m.country_code_2 = a.country
      LEFT JOIN **FixtureVariable4** p
            ON p.name = COALESCE(NULLIF((SELECT s.value
                                         FROM **FixtureVariable5** s
                                         WHERE UPPER(s.area) = 'fixture'
                                           AND UPPER(s.key) = 'fixture'
                                         LIMIT 1), ''), 'fixture')
WHERE a.__id = @__id

-- fixture postgresql-2e2fb8248bd43febba7a
select value as look_back_period
from __hss_profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';
select coalesce(nullif(max(value), ''), '1') as page_size
from __hss_profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-2e3bfef4e31de7d74228
select distinct 
  hti.name       as name,
  hti.invno      as sku,
  hti.cat        as category
FROM "__hss_tiremaster_inventories" hti
join "__hss_skulabs_listings" hsk on hti.invno = hsk.sku 
where not exists (select 1 from "__hss_skulabs_products" sp where sp.sku = hti.invno)
and not exists (select 1 from "__schema_ignore_categories" sic where sic.cat = hti.cat)
limit @__limit

-- fixture postgresql-2e4e11686f7d0e9f5c08
SELECT 
  v.item,
  v.line_price,
  v.line_discount,
  v.line_number,
  v.po_type,
  v.mark_for_po,
  v.total_open_quantity
FROM __hss_googlesheets_sales_order_line v
where exists (
  select 1 
  from __hss_googlesheets_sales_order c 
  where 
    c.order_number = v.order_number
    and c.__id = @__id
)

-- fixture postgresql-2e586aa8d4a2f30f42b3
WITH regions AS (
  SELECT upper(trim(r.code)) AS code
  FROM **FixtureVariable1** r
  WHERE r.__status & (2|4) = 0
)
SELECT
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN EXISTS (SELECT 1 FROM regions)
        AND nullif(upper(trim(s.shipping_address_country_code)), '') IS NOT NULL
        AND upper(trim(s.shipping_address_country_code)) NOT IN (SELECT code FROM regions)
      THEN 'fixture' || s.shipping_address_country_code || 'fixture'
    END
  ], NULL), E'fixture') AS error_message_unknown_country_region
FROM **FixtureVariable2** s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-2e5d4b96fee82e6d9fee
SELECT (
  (
    (EXTRACT(hour from (now() at time zone 'fixture')) >= 0)
    AND (EXTRACT(hour from (now() at time zone 'fixture')) < 1)
  )
  AND NOW() > @next_full_pull::timestamptz
)::varchar AS can_full_pull;

-- fixture postgresql-2e653d5e7896976f7627
select to_char(t.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from "**FixtureVariable1**" t
where t.updated_at is not null
order by t.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-2ef3ebcf8c6fd5014fe2
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN l.line_item_sku IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN v.sku IS NULL THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.sku IS NULL THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.price is null OR p.price = '1' OR position('-' in p.price) > 0 THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.status != 'fixture' THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_line_items
FROM __hss_shopify_maileg_sales_orders s
LEFT JOIN __hss_shopify_sales_order_line_items l ON s.order_id = l.order_id
LEFT JOIN __hss_shopify_product_variants v ON v.sku = l.line_item_sku AND v.product_id = l.line_item_product_id
LEFT JOIN __hss_bizcentral_shopify_product_mapping p ON l.line_item_sku = p.sku
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-2f2563ea70402805aedf
SELECT s.__id AS __from_id,
      s.__id,
      CASE
        WHEN r.shopify_resource = 'fixture'
          AND r.shopify_key = 'fixture'
          AND p.title IS NOT NULL
          THEN s.__id
        WHEN r.shopify_resource = 'fixture'
          AND r.shopify_key = 'fixture'
          AND p.description IS NOT NULL
          AND p.description_html IS NOT NULL
          THEN s.__id
        WHEN r.shopify_resource = 'fixture'
          AND m.value IS NOT NULL
          AND m.__destination_id IS NOT NULL
          AND m.__destination_id != '{}'
          THEN s.__id
        END  AS __destination_id
FROM **FixtureVariable1** s
      LEFT JOIN **FixtureVariable2** r
                ON r.bc_variant_code = s.variant
      LEFT JOIN **FixtureVariable3** v
                ON v.sku = s.item_no
                  AND (v.__status & 2) = 0
      LEFT JOIN **FixtureVariable4** p
                ON v.product_id = p.id
      LEFT JOIN **FixtureVariable5** m
                ON m.sku = s.item_no
                  AND m.key = r.shopify_key

-- fixture postgresql-2f38f87ba66039284b1b
select to_char(to_timestamp(p.updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_spf_company_locations p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-688f4f2777cf5e9b090a
select v.__id as __from_id,
  l.*
from hss_cust12_sample_product v
left join "hss_cust12_full_product" l on l.sku = v.sku
where (l.__status & 2) = 0

-- fixture postgresql-2fd4cd4cc969ff2e2a2a
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_number, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(s.shipping_address_address1, '') || 'fixture' || COALESCE(s.shipping_address_address2, '') || 'fixture' || COALESCE(s.shipping_address_city, '') || 'fixture' || COALESCE(s.shipping_address_zip, '') || 'fixture' || COALESCE(s.shipping_address_province, '') || 'fixture' || COALESCE(s.shipping_address_country, '') || 'fixture' || COALESCE(s.shipping_address_company, '') || 'fixture' || COALESCE(s.shipping_address_phone, '') || 'fixture' || COALESCE(s.shipping_address_country_code, '') || 'fixture' || COALESCE(s.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.financial_status, '') || 'fixture' || COALESCE(s.fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture',
    'fixture' || E'fixture'  || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.line_item_sku, '') || 'fixture' || COALESCE(li.line_item_price, '') || 'fixture' || COALESCE(li.line_item_quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM __hss_shopify_maileg_sales_orders s
LEFT JOIN __hss_shopify_sales_order_line_items li ON s.order_id = li.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND s.__created_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    -- fixture
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
    AND (
      (@customer_currency IS NULL OR @customer_currency = '' OR @customer_currency = 'fixture')
      OR (
        (
          POSITION('fixture' IN @customer_currency) = 0 
          AND s.customer_currency = @customer_currency
        )
        OR (
          POSITION('fixture' IN @customer_currency) > 0 
          AND s.customer_currency != SUBSTRING(@customer_currency, 2)
        )
      )
    )
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-2fe741c2a1c7fc374302
SELECT sc.id   AS publication_id,
       sc.name AS sales_channel_title
FROM "__hss_spf_sales_channels" sc
WHERE (sc.__status & (2|4)) = 0

-- fixture postgresql-2ff48ed7f8a02ef0b690
SELECT value AS group_id
FROM "__hss_reference_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS record_path
FROM "__hss_reference_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-2ffb55cc55c13428de3f
SELECT value AS group_id
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS record_path
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-7132143232fbfa63a3bf
select v.__id as __from_id,
  p.__id AS __id,
  p.__source_id AS __source_id,
  p.__destination_id AS __destination_id
from hss_cust12_product_color_tag v
left join "hss_cust12_full_product" p on p.sku = v.sku

-- fixture postgresql-30707344b087e3d2a548
-- fixture
-- fixture
BEGIN;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_name = 'fixture'
               AND column_name = 'fixture') THEN
    ALTER TABLE __hss_audit_orphan_inventory_items_summaries RENAME COLUMN collected_date TO collected_timestamp;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_name = 'fixture'
               AND column_name = 'fixture') THEN
    ALTER TABLE __hss_audit_orphan_inventory_items_summaries RENAME COLUMN mismatch_summary TO comment;
  END IF;
END $$;

ALTER TABLE __hss_audit_orphan_inventory_items_summaries
  ADD COLUMN IF NOT EXISTS collected_datetime varchar(64);

ALTER TABLE __hss_audit_orphan_inventory_items_summaries
  ALTER COLUMN collected_timestamp TYPE varchar(256) USING collected_timestamp::text,
  ALTER COLUMN collected_datetime  TYPE varchar(64)  USING collected_datetime::text,
  ALTER COLUMN comment             TYPE text         USING comment::text;

-- fixture
UPDATE __hss_audit_orphan_inventory_items_summaries
   SET collected_datetime  = coalesce(collected_datetime, collected_timestamp || 'fixture'),
       collected_timestamp = (extract(epoch from collected_timestamp::date) * 1000)::bigint::text
 WHERE collected_timestamp ~ 'fixture';

COMMIT;

-- fixture
-- fixture
-- fixture

-- fixture postgresql-308579fb0a2b38bc29c5
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.company_id

-- fixture postgresql-30870f49fa2e94318e0a
SELECT v.__id AS id
FROM **FixtureVariable1** v
WHERE v.__status & (2|4) = 0

-- fixture postgresql-30d0c01beefcbb6ca4a1
SELECT invdate
FROM __hss_tiremaster_completed_invoices i
ORDER BY i.invdate::timestamptz DESC
LIMIT 1;

-- fixture postgresql-30feca3a1d220351d76f
SELECT
    s.item_no                               AS item_no,
    s.available_inventory_b2c               AS available_inventory,
    i.quantity                              AS shopify_quantity,
    s.description                           AS description
FROM __hss_ms_bc_item_stock s
INNER JOIN schema_warehouse_mapping w
    ON (
         s.inventory_location_code = w.bc_inventory_location_code
         OR (s.inventory_location_code IS NULL AND w.bc_inventory_location_code = 'fixture')
       )
INNER JOIN __hss_spf_inventory_items i
    ON s.item_no = i.sku
    AND i.location_id = w.shopify_location_id
    AND lower(i.quantity_name) = 'fixture'
    AND (i.__status & 2) = 0
WHERE abs(s.available_inventory_b2c::numeric - i.quantity::numeric) > '{{ fixture_value }}'::numeric
  AND s.item_no > '{{ fixture_value }}'
  AND (s.__status & 7) = 0
ORDER BY s.item_no
LIMIT '{{ fixture_value }}'::int

-- fixture postgresql-3128ff28ef014820de3b
SELECT 
  i.location_id                        AS netsuite_warehouse_id,
  m.magento_source_id                  AS magento_source_id,
  m.magento_source_code                AS magento_source_code
FROM __hss_netsuite_iteminventory i
left join __hss_warehouse_mapping m on i.location_id = m.netsuite_warehouse_id
where i.__id = @__id

-- fixture postgresql-314786164892804f9314
SELECT
  v.item_no                                                           AS sku,
  v.available_inventory_on_location::numeric                          AS quantity,
  w.shopify_location_id                                               AS location_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** w
      ON COALESCE(@inventory_location_code, 'fixture') = w.bc_inventory_location_code
where v.item_no = @item_no

-- fixture postgresql-31491bc06d2fb07f1a3a
SELECT DISTINCT s.product_admin_gid AS product_id
FROM (SELECT DISTINCT v.product_id
      FROM __hss_shopify_product_variants v
      WHERE v.sku = @inventory_id::text
        AND v.__status & 2 = 0) p
JOIN __hss_shopify_product_variants s ON s.product_id = p.product_id AND s.__status & 2 = 0
JOIN __hss_acu_stock_items i ON i.inventory_id = s.sku AND i.__status & 2 = 0
WHERE TRIM(i.mpn) <> '' OR UPPER(TRIM(i.gtin)) NOT IN ('', 'fixture')

-- fixture postgresql-31decbd0d0e9b0401804
select o.id				as order_id,
    o.increment_id 	as order_increment_id,
    l.item_id		as line_item_id,
    l.item_name 	as line_item_name,
    l.item_sku 		as line_item_sku,
    i.id			as netsuite_item_id,
    d.sku			as magento_product_sku,
    case when d."type" = 'fixture' then '1' else d.base_price end as line_item_price ,
    d.qty 		as line_item_quantity,
    i.itemid 		as netsuite_item_sku,
    d.item_note 	as line_item_notes
from "__hss_magento_salesorder" o
left join "__hss_magento_sales_order_line_item" l on o.increment_id = l.increment_id 
left join "__hss_magento_sales_order_item_details" d on l.item_id = d.item_id 
left join "__hss_netsuite_item" i on d.sku = i.itemid 
where o.__id = @__id and (i.matrixtype != 'fixture' or i.matrixtype is null)

-- fixture postgresql-326b46c2e1708b5dc143
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-326c13a22c6726a1b6c1
SELECT COALESCE(c.bill_to_customer_no, c.customer_bc_no) AS company_no,
      c.customer_bc_no                                  AS customer_no,
      sc.title                                          AS catalog_title,
      sc.catalog_id                                     AS catalog_id,
      c.active                                          AS active,
      c.blocked                                         AS blocked,
      c.customer_price_group                            AS customer_price_group
FROM __hss_bc_customers c
      LEFT JOIN __hss_shopify_catalogs sc
                ON sc.sales_code = (CASE
                                      WHEN c.active = '1' AND c.blocked = '1' AND c.customer_price_group IS NOT NULL
                                        THEN c.customer_price_group
                                      WHEN c.active = '1' OR c.blocked = '1' OR c.customer_price_group IS NULL
                                        THEN 'fixture'
                  END)
WHERE c.customer_bc_no = @customer_bc_no

-- fixture postgresql-327b09f8020e3063fb0d
SELECT 
  s.netsuite_price_level_id,
  s.netsuite_price_level_name 
FROM "**FixtureVariable1**" c
join "**FixtureVariable2**" s on c.group_id = s.magento_customer_group_id 
where c.__id = @__id

-- fixture postgresql-32d78573557f15b973f8
SELECT o.__id                              AS __from_id,
      o.__source_id,
      p.__id,
      p.__destination_id,
      p.item_no                           AS sku,
      ROW_NUMBER() OVER (ORDER BY l.__id) AS item_no,
      p.description                       AS name,
      l.line_item_quantity                AS quantity,
      l.line_item_presentment_price       AS price_line,
      l.line_item_fulfillment_service,
      p.unit_price                        AS price,
      o.currency,
      p.global_dimension_1_code           AS dimension_1,
      p.global_dimension_2_code           AS dimension_2
FROM __hss_shopify_maileg_sales_orders o
      LEFT JOIN __hss_shopify_sales_order_line_items l ON o.order_id = l.order_id
      LEFT JOIN __hss_bc_product p ON l.line_item_sku = p.item_no

-- fixture postgresql-32e1564df9248faae8d8
SELECT a.__id                                                                  AS __from_id,
      CASE
        WHEN c.__destination_id LIKE 'fixture' AND c.__destination_id IS NOT NULL
          THEN c.__id
        END                                                                   AS __id,
      CASE
        WHEN c.__destination_id LIKE 'fixture' AND c.__destination_id IS NOT NULL
          THEN c.__id
        END                                                                   AS __destination_id,
      CASE
        WHEN c.__destination_id LIKE 'fixture' AND c.__destination_id IS NOT NULL
          THEN c.__destination_id
        END                                                                   AS company_id,
      c.company_no,
      CASE
        WHEN COALESCE(a.phone, bc.phone_no) LIKE 'fixture' THEN COALESCE(a.phone, bc.phone_no)
        ELSE 'fixture' || m.phone_code || ' ' || COALESCE(a.phone, bc.phone_no) END AS phone
FROM __hss_bc_customer_addresses a
      LEFT JOIN __hss_bc_customers bc
                ON a.customer_no = bc.customer_bc_no
      LEFT JOIN __hss_hexasync_shopify_companies c
                ON COALESCE(bc.bill_to_customer_no, bc.customer_bc_no) = c.company_no
      LEFT JOIN country_phone_code_mapping m
                ON m.country_code_2 = a.country

-- fixture postgresql-32fc12765aefee0e27fa
SELECT 
  msd.sku,
  msd.upc,
  msd.description,
  msd.ats
FROM
  "**FixtureVariable1**" msd 
JOIN "**FixtureVariable2**" mp ON msd.sku = mp.sku OR msd.upc = mp.sku
LIMIT @__limit

-- fixture postgresql-33395601aa572a8fa6ee
SELECT
  REPLACE(c.order_name, 'fixture', '') AS so_header_external_document_no,
  c.order_admin_gid,
  c.note
FROM __hss_shopify_sales_order c
WHERE c.order_id = @order_id

-- fixture postgresql-3339e1ad5718479c4ded
select
  s.__id as __from_id,
  t.__id,
  t.address_id as __destination_id
from "__hss_acu_pm_buildings" s
left join "__hss_acu_pm_addresses" t
  on trim(t.address_id) = trim(s.address_id)
  and coalesce(trim(t.address_line_1), '') <> ''
  and coalesce(trim(t.city), '') <> ''
  and coalesce(trim(t.state), '') <> ''
  and coalesce(trim(t.country), '') <> ''

-- fixture postgresql-33706fcf98140f910b96
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_dataforma_building_warranties" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-33798fe582ac163801e2
SELECT 
  m.magento_product_availability_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** m on i.custitem_tpi_productavailability = m.netsuite_product_availability_id AND (m.__status & 2) = 0
where i.__id = @__id

-- fixture postgresql-341448be54e19cdbd590
select to_char(to_timestamp(p.updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_shopify_product_variants p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-3425c2f77f73921b5731
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

-- fixture
-- fixture
-- fixture
ALTER TABLE __hss_shopify_sales_order_line_items
  ADD COLUMN IF NOT EXISTS header_updated_at varchar(10000);

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-15d802ae1668e40c8204
select v.__id as __from_id,
  l.*
from hss_cust12_product v
left join "hss_cust12_product_brand_category" l on l.sku = v.sku

-- fixture postgresql-346fb70407b4ceee11e2
select to_char(p.last_modified_date_time::timestamptz - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.last_modified_date_time::timestamptz desc
limit 1;

-- fixture postgresql-347d51eac6147f3919ce
select
  s.__id as __from_id,
  p.__id,
  p.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" v on UPPER(s.main_sku) = UPPER(v.sku)
left join "**FixtureVariable3**" p on p.id = v.product_id
where p.__status & 2 = 0

-- fixture postgresql-348939c5ca2aa62dc0a1
SELECT value as payment_exceeds_order_total_notification_trello_card_id
FROM __hss_profile_settings v
where upper(v.area) = 'fixture'
and upper(v.key) = 'fixture';

-- fixture postgresql-34e7672529a295208ed6
SELECT
  tmi.__id as __from_id,
  tmli.__id,
  tmli.__destination_id
FROM "**FixtureVariable1**" tmi
JOIN "**FixtureVariable2**" tmli ON  tmi.__source_id = tmli.__source_id

-- fixture postgresql-34f824b9e3452b93264d
-- fixture
WITH sl_agg AS (
  SELECT DISTINCT ON (order_id)
    order_id,
    source,
    shipping_code
  FROM **FixtureVariable1**
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
)
SELECT
  o.order_id                                           AS shopify_order_id,
  i.fulfillment_order_id                               AS fulfillment_order_id,
  s.tracking_nbr                                       AS tracking_number,
  ssm.shopify_tracking_company                         AS tracking_company,
  -- fixture
  COALESCE(o.shipping_lines_source, sl.source)         AS shipping_lines_source,
  COALESCE(o.shipping_lines_code,   sl.shipping_code)  AS shipping_lines_code
FROM **FixtureVariable2** s
-- fixture
LEFT JOIN **FixtureVariable3** o
  ON s.order_nbr = o.order_name
-- fixture
LEFT JOIN sl_agg sl
  ON sl.order_id = o.order_id
-- fixture
LEFT JOIN LATERAL (
  SELECT MIN(fulfillment_order_id) AS fulfillment_order_id
  FROM **FixtureVariable4**
  WHERE order_id = o.order_id
    AND LOWER(status) = 'fixture'
) i ON TRUE
-- fixture
LEFT JOIN **FixtureVariable5** ssm
  ON COALESCE(o.shipping_lines_source, sl.source) = ssm.shopify_shipping_method
-- fixture
WHERE s.__id = @__id
LIMIT 1

-- fixture postgresql-3532d8e8557d512f5350
SELECT s.order_name,
       s.created_at,
       CASE WHEN (s.__status & 32) > 0 THEN '1' END AS held,
       split_part(s.__pushed_notes, E'fixture', 1) AS push_note
FROM __hss_shopify_sales_order s
WHERE s.__destination_id IS NULL
  AND (s.__status & (2|4)) = 0
  AND s.created_at::timestamptz >= now() - make_interval(days => '{{ fixture_value }}'::int)
ORDER BY s.order_name

-- fixture postgresql-3602382eb47a3738740b
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_spf_products p
order by p.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-364abb3b75efdcfd3364
(SELECT UPPER(TRIM(a.inventory_id)) FROM "__hss_acu_stock_items" a
 WHERE (a.__status & 2) <> 2)

-- fixture postgresql-366a72fea9f16c57099f
select i.item_id as sku, i.quantity_onhand , w.magento_source_code
from "__hss_netsuite_itemfulfillment" f
left join "__hss_netsuite_itemfulfillmentline"  l on f.id = l."transaction" 
left join "__hss_netsuite_iteminventory" i on l.item = i.id and l."location" = i.location_id 
left join "__hss_warehouse_mapping" w on l."location" = w.netsuite_warehouse_id 
where w.netsuite_warehouse_id is not null and f.__id = @__id

-- fixture postgresql-366ee98ff6e7b7e1aa7f
select 
  s.__id as __from_id,
  s.__id,
  t.magento_customer_category_id as __destination_id
from "__hss_netsuite_customer" s
left join "__hss_schema_customer_category" t on t.netsuite_customer_category_id = s.category

-- fixture postgresql-36a4e1bb455439f6eb4f
select 
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "**FixtureVariable1**" s
where coalesce(s.__destination_id, '') <> '' or coalesce(s.value, '') <> ''

-- fixture postgresql-36c8b73152551e68fe26
SELECT 
  v.item_no                                                             AS sku,
  v.available_inventory::numeric                                        AS quantity,
  w.shopify_location_id                                                 AS location_id
FROM __hss_ms_bc_item_stock v
LEFT JOIN schema_warehouse_mapping w 
      ON COALESCE(v.inventory_location_code, 'fixture') = w.bc_inventory_location_code
where v.__id = @__id

-- fixture postgresql-36e726e934ed677af4a0
WITH none AS (SELECT 0)
{{ fixture_value }}
, ignored_{{ fixture_value }} AS (
    UPDATE {{ fixture_value }} v
    SET __destination_id = '{}', __status = v.__status | 4
    WHERE {{ fixture_value }} > 0
      AND {{ if fixture_value }}v.__status IN (33, 35){{ else }}v.__status IN (1, 3, 33, 35) AND v.__is_valid IS false{{ end }}
      AND v.__first_updated_at <= floor(extract(epoch FROM now()) * 1000) - {{ fixture_value }}::bigint * 10000
    RETURNING 1)
{{ fixture_value }}
SELECT 1 AS done;

-- fixture postgresql-370524ed658a7c70d073
SELECT COALESCE(r.acumatica_order_type, @order_type) AS order_type
FROM **FixtureVariable1** r
WHERE r.rule = @order_type_mapping_pattern

-- fixture postgresql-371aafb5e8b1a10583e0
select v.__id as __from_id,
  c.*
from __hss_magento_shipments v
left join __hss_magento_sales_orders o on o.id = v.order_id
left join "__hss_magento_sales_order_customers" c.increment_id = o.increment_id
where v.__id = any(@Ids)
order by v.__id

-- fixture postgresql-371f8e66b23e858e67c6
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** 
order by to_timestamp(updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-373e606df0aaf03e4fdb
SELECT inventory_id                                                 AS sku,
      magento_name                                                 AS name,
      CASE WHEN magento_active = 'fixture' THEN '1' ELSE '1' END      AS status,
      '1'                                                          AS attribute_set_id,
      base_price                                                   AS price,
      msrp                                                         AS msrp,
      map                                                          AS map,
      magento_visibility                                           AS visibility,
      'fixture'                                                     AS type_id,
      '1'                                                          AS tax_class_id,
      '1'                                                          AS website_ids,
      weight                                                       AS weight,
      magento_short_desc                                           AS short_description
FROM __hss_acumatica_item
WHERE inventory_id > '{{ fixture_value }}' AND (__status & 2) = 0
ORDER BY sku
LIMIT {{ fixture_value }}

-- fixture postgresql-37500fd7d6f0f0c989eb
SELECT
  n.title,
  n.item_no,
  COALESCE(i.description, n.description) AS description
FROM "**FixtureVariable1**" n
LEFT JOIN "**FixtureVariable2**" i
  ON n.item_no = i.item_no
WHERE n.title IN ('fixture', 'fixture')

-- fixture postgresql-378e1c7aa0db89d69227
SELECT REPLACE(v.order_name, 'fixture', '') AS so_header_external_document_no
FROM **FixtureVariable1** v
where v.__id = @__id

-- fixture postgresql-37dcf27a40c53fcb004d
SELECT TO_CHAR(TO_TIMESTAMP(MAX(p.record_date), 'fixture') - MAKE_INTERVAL(days => @look_back_days::int), 'fixture') AS record_date
FROM __hss_syteline_unit_serials_removals p;

-- fixture postgresql-386260bff1ce9c83698c
SELECT COALESCE(a.sku, m.sku) AS sku,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN CAST(a.quantity AS numeric) - CAST(m.quantity AS numeric) > 0
                THEN 'fixture' || ABS(CAST(a.quantity AS numeric) - CAST(m.quantity AS numeric))
              END,
            CASE
              WHEN a.status != m.status
                THEN 'fixture' || COALESCE(a.sku, m.sku)
              END
            ],
          CONCAT(CHR(13), CHR(10))
      )                      AS issues,
      a.source_code          AS acumatica_warehouse,
      m.source_code          AS megento_warehouse,
      a.quantity             AS a_qty,
      m.quantity             AS m_qty,
      a.status               AS a_status,
      m.status               AS m_status,
      a.created_at,
      a.updated_at
FROM (SELECT sku,
            source_code,
            quantity,
            status,
            TO_CHAR(TO_TIMESTAMP(__created_at / 1000.0), 'fixture') AS created_at,
            TO_CHAR(TO_TIMESTAMP(__updated_at / 1000.0), 'fixture') AS updated_at
      FROM __hss_acumatica_to_magento_products_stock) a
      LEFT JOIN
    (SELECT sku, source_code, quantity, status
      FROM __hss_magento_product_stock
      WHERE source_code = 'fixture'
        OR source_code = 'fixture') m
    ON a.sku = m.sku AND a.source_code = (CASE
                                            WHEN m.source_code = 'fixture'
                                              OR m.source_code = 'fixture' THEN 'fixture' END)
WHERE (CAST(a.quantity AS numeric) - CAST(m.quantity AS numeric) > 0 OR a.status != m.status)
AND (
        (@created_at IS NULL AND @updated_at IS NULL)
          OR a.created_at > @created_at
          OR (a.created_at = @created_at AND a.updated_at > @updated_at)
          OR (a.created_at = @created_at AND a.updated_at = @updated_at AND a.sku > @sku)
        )

-- fixture postgresql-38ccef09b5b6fe863302
WITH cte AS (SELECT hsc.display_name                        as shopify_customer_name,
                    ARRAY_TO_STRING(
                        ARRAY [
                          
                          ],
                        CONCAT(CHR(13), CHR(10))
                    )                                       as issues,
                    hsc.id                                  as shopify_customer_id,
                    hsc.email                               as shopify_customer_email,
                    hmbc.customer_no                        as bc_customer_number,
                    hmbc.bill_to_customer_no                as bc_bill_to_customer_number,
                    hmbc.email                              as bc_customer_email,
                    hmbc.active                             as bc_customer_is_active
            FROM **FixtureVariable1** hsc
                    JOIN **FixtureVariable2** hmbc
                        ON COALESCE(hmbc.bill_to_customer_no, hmbc.customer_no) = hsc.company_ext_id
                    JOIN **FixtureVariable3** hscl
                        ON hscl.company_external_id = hsc.company_ext_id)
SELECT *
FROM cte
WHERE LENGTH(issues) > 0

-- fixture postgresql-3916cbedceeb67108ff6
select p.record_date
from __hss_syteline_product_categories p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-395cb85ec9d36513e2b2
SELECT MAX(value) AS alert_after
FROM "__hss_profile_settings"
WHERE UPPER(area) = 'fixture'
  AND UPPER(key) = 'fixture';

-- fixture postgresql-397da0aa709f688fe89d
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN b.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_shipping_info_mapping s
      LEFT JOIN __hss_bc_product b ON s.sku = b.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-398ab325bc19a50a0a20
select 
  s.__id as __from_id,
  t.__id,
  t.id as __destination_id
from "__hss_netsuite_customer" s
left join "__hss_magento_customer" t on lower(t.email) = lower(s.email) 
where t.company_id IS NULL

-- fixture postgresql-39944c8f38b12aa053d4
SELECT value AS company_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS warehouse_filter
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-399f375055177686c069
SELECT o.__id AS __from_id,
      sc.__id,
      sc.__id AS __destination_id,
      sc.company_no AS customer_bc_no,
      c.name,
      c.contact,
      c.phone_no,
      c.payment_terms_code
FROM __hss_shopify_maileg_sales_orders o
      LEFT JOIN __hss_bc_customers c ON lower(o.email) = lower(c.email)
      LEFT JOIN __hss_hexasync_shopify_companies sc 
                  ON sc.__destination_id = o.company_admin_graph_id
                    OR (
                        CASE
                          WHEN c.bill_to_customer_no IS NOT NULL
                            THEN sc.company_no = c.bill_to_customer_no
                          ELSE sc.company_no = c.customer_bc_no
                          END
                        )

-- fixture postgresql-39aac19a1bdab1ec57aa
select
  s.__id as __from_id,
  b.__id,
  b.__destination_id
from "__hss_shopify_sales_order_fulfillment" s
left join lateral (
  select b.__id, b.__destination_id
  from "__hss_shopify_sales_order_fulfillment" b
  where b.order_id = s.order_id
    and b.__id <> s.__id
    and coalesce(s.__destination_id, '') = ''
    and coalesce(b.__destination_id, '') = ''
    and (b.__status & 6) = 0
    and (coalesce(nullif(b.created_at, '')::timestamptz, 'fixture'), b.fulfillment_id)
      > (coalesce(nullif(s.created_at, '')::timestamptz, 'fixture'), s.fulfillment_id)
  limit 1
) b on true

-- fixture postgresql-39b80d708cdbdcc1fc9d
SELECT customer_no
FROM __hss_audit_orphan_customers
WHERE (__status & 2) = 0
ORDER BY customer_no;

-- fixture postgresql-39c34f5e6dc009eec3e3
select now() as last_updated_at
from "__hsr_product_metafield_report"

-- fixture postgresql-39f9b58c47039813699a
SELECT p.item_no                                AS bc_product_id,
      sp.shopify_product_id                     AS shopify_product_id,
      COALESCE(p.item_no, '')                   AS sku,
      COALESCE(p.net_weight, '1')               AS weight,
      'fixture'                                      AS weight_unit,
      COALESCE(p.country_of_origin, '')         AS country_code_origin,
      COALESCE(p.hs_code, '')                   AS harmonized_system_code
FROM __hss_bc_product p
      LEFT JOIN (SELECT p.id  AS shopify_product_id,
                        v.sku AS sku,
                        v.id  AS shopify_variant_id
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v
                                  ON p.id = v.product_id) sp
                ON sp.sku = p.item_no
WHERE p.item_no = @item_no
GROUP BY p.type, p.category_code, p.item_no, p.net_weight, p.country_of_origin, p.hs_code, sp.shopify_product_id

-- fixture postgresql-3a2e1a9ebe6b8670cb53
select to_char(p.lastmodifieddate::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.lastmodifieddate, 'fixture') desc
limit 1;

-- fixture postgresql-3a9fc7845c44f719e793
WITH cte AS (SELECT p.item_no      AS sku,
                    sp.shopify_product_id,
                    sc.currency,
                    psp.sales_code,
                    sc.publication_id,
                    CASE
                      WHEN ((psp.sales_code != 'fixture') OR (psp.sales_code = 'fixture' AND p.not_uk = 'fixture'))
                        AND p.b2b = '1'
                        AND p.active = '1'
                        AND (CAST(REPLACE(REPLACE(psp.unit_price, '.', ''), ',', '.') AS numeric) > 0)
                        THEN '1'
                      ELSE '1' END AS b2b
            FROM schema_sales_code_mapping m
                    LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
                    LEFT JOIN __hss_bc_product_sales_prices psp ON m.bc_sales_code = psp.sales_code
                    LEFT JOIN __hss_bc_product p ON p.item_no = psp.item_no
                    LEFT JOIN (SELECT p.id  AS shopify_product_id,
                                      v.sku AS sku,
                                      v.id  AS shopify_variant_id
                              FROM __hss_shopify_products p
                                      LEFT JOIN __hss_shopify_product_variants v
                                                ON p.id = v.product_id) sp
                              ON sp.sku = p.item_no
            WHERE p.item_no = @item_no
              AND m.bc_sales_code = @sales_code)
SELECT *
FROM cte
UNION ALL
SELECT DISTINCT cte.sku                                       AS sku,
                cte.shopify_product_id                        AS shopify_product_id,
                sc.currency                                   AS currency,
                m.bc_sales_code                               AS sales_code,
                sc.publication_id                             AS publication_id,
                CASE WHEN cte.b2b = '1' THEN '1' ELSE '1' END AS b2b
FROM cte
      LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = 'fixture'
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
WHERE cte.sku = @item_no
and cte.sales_code = @sales_code

-- fixture postgresql-3be9035048f575bbee01
select s.magento_customer_category_name, s.magento_customer_category_id
from "**FixtureVariable1**" c
left join "**FixtureVariable2**" s on c.category = s.netsuite_customer_category_id 
where c.__id = @__id

-- fixture postgresql-3be91f4e9370f8b48ff7
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 7) AS window_start_hour_utc;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 4) AS window_length_hours;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 1) AS look_back_days;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 10000) AS page_size;

-- fixture postgresql-3c2ecf55717870486c9a
SELECT TO_CHAR(TO_TIMESTAMP(MAX(p.record_date), 'fixture') - MAKE_INTERVAL(days => @look_back_days::int), 'fixture') AS record_date
FROM __hss_syteline_unit_boms p;

-- fixture postgresql-3c4a6ddc118b821ef3a1
SELECT MAX(m.bc_value) FILTER (WHERE m.form_field = 'fixture') AS bc_shop_type,
       MAX(m.bc_value) FILTER (WHERE m.form_field = 'fixture') AS bc_channel_type,
       MAX(m.bc_value) FILTER (WHERE m.form_field = 'fixture') AS bc_sales_floor_size,
       MAX(m.bc_value) FILTER (WHERE m.form_field = 'fixture') AS bc_approval
FROM "__hss_reference_retailer_applicant_options_mapping" m
JOIN (VALUES ('fixture', @shop_category::text),
             ('fixture', @shop_type::text),
             ('fixture', @sales_floor_size::text),
             ('fixture', 'fixture')) a (form_field, form_value)
  ON a.form_field = m.form_field
 AND LOWER(TRIM(a.form_value)) = LOWER(TRIM(m.form_value))
WHERE m.__status & 2 = 0

-- fixture postgresql-3c64f56a4b24ae8fbae4
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(s.shipping_address_address1, '') || 'fixture' || COALESCE(s.shipping_address_address2, '') || 'fixture' || COALESCE(s.shipping_address_city, '') || 'fixture' || COALESCE(s.shipping_address_zip, '') || 'fixture' || COALESCE(s.shipping_address_province, '') || 'fixture' || COALESCE(s.shipping_address_country, '') || 'fixture' || COALESCE(s.shipping_address_company, '') || 'fixture' || COALESCE(s.shipping_address_phone, '') || 'fixture' || COALESCE(s.shipping_address_country_code, '') || 'fixture' || COALESCE(s.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.display_financial_status, '') || 'fixture' || COALESCE(s.display_fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping_price, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture',
    'fixture' || E'fixture'  || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.sku, '') || 'fixture' || COALESCE(li.original_unit_price_presentment, '') || 'fixture' || COALESCE(li.quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM __hss_shopify_sales_order s
LEFT JOIN __hss_shopify_sales_order_line_items li ON s.order_id = li.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND s.__created_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    -- fixture
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
    AND (
      (@customer_currency IS NULL OR @customer_currency = '' OR @customer_currency = 'fixture')
      OR (
        (
          POSITION('fixture' IN @customer_currency) = 0 
          AND s.currency = @customer_currency
        )
        OR (
          POSITION('fixture' IN @customer_currency) > 0 
          AND s.currency != SUBSTRING(@customer_currency, 2)
        )
      )
    )
    AND (
        s.tags NOT LIKE 'fixture'
        OR s.tags IS NULL
    )
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-3c6f40cb92eccd53b1a5
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.entity_id

-- fixture postgresql-3c8dd19dae16a380b20b
select value as look_back_period
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';
select coalesce(nullif(max(value), ''), '{{ fixture_value }}') as page_size
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-3ce82ea27c9153006fbd
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_completed_sales_orders p
order by p.last_modified desc
limit 1;

-- fixture postgresql-3cf60d64bfdb701ad970
SELECT a.address      AS address1,
       a.address2     AS address2,
       a.city         AS city,
       a.county_code  AS province,
       a.zip_code     AS zip,
       a.country_code AS country
FROM **FixtureVariable1** a
WHERE a.customer_no = @customer_no
  AND a.code = 'fixture'

-- fixture postgresql-3d425c9103e4b1d272e3
select 
  s.__id AS __from_id,
  t.__id,
  CASE 
    WHEN t.first_name IS NOT NULL AND t.last_name IS NOT NULL THEN t.__id
    ELSE NULL
  END as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.contact_id

-- fixture postgresql-3d48088acc9d1cf04b09
SELECT CASE WHEN c.item_no IN (SELECT item_no FROM schema_excluded_stock_sync_products) THEN '1' ELSE '1' END AS is_excluded
FROM __hss_bc_product_stock c WHERE c.item_no = @item_no

-- fixture postgresql-3d58f1e84e46844b1128
select to_char(t.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from "__hss_magento_products" t
where t.updated_at is not null
order by t.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-3d725b37ed28e1527452
SELECT string_agg(DISTINCT i.__id::text, ',') as hss_item_stock_ids
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** i ON i.item_no = v.sku
WHERE v.order_id = COALESCE(@order_id, '')

-- fixture postgresql-3d8808cc2ca7db84b299
SELECT
    s.customer_no,
    s.email,
    s.first_name,
    s.last_name,
    s.active,
    s.tags
FROM **FixtureVariable1** s
JOIN **FixtureVariable2** p
    ON lower(s.email) = lower(p.email)
WHERE s.email IS NOT NULL
    AND s.active = '1'
    AND p.company_id IS NULL
    AND (p.tags NOT ILIKE 'fixture' OR p.tags IS NULL)
    AND (s.__status & (2|4)) = 0
    AND (p.__status & (2|4)) = 0

-- fixture postgresql-3db90fa1d98eba2989b3
SELECT value AS customer_created_by
FROM __hss_profile_settings
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-3dd12ff03b95ffe87298
SELECT SUM(s.refund_shipping_subtotal::numeric) AS refund_shipping_subtotal
FROM __hss_spf_refunded_sales_orders v
JOIN __hss_spf_sales_order_refunded_shipping_lines s ON v.order_id = s.order_id AND v.refund_id = s.refund_id
WHERE v.__id = @__id
GROUP BY s.order_id, s.refund_id

-- fixture postgresql-842f3ca1c6d48514e1ff
SELECT 
    rp.*,
    case when rp.shopify_value = rp.rms_value then 'fixture' else 'fixture' end  as meta_compare
FROM (
    SELECT
        s.sku               AS shopify_sku,
        s.meta_value            AS shopify_value,
        s.meta_key AS shopify_key,
        r.attribute_id        AS rms_value
    FROM (
        SELECT
            sku as sku,
            'fixture' as meta_key,
            mf_value as meta_value
        FROM __hss_sp_product_metafields WHERE mf_key = 'fixture'
        UNION ALL
        SELECT
            sku as sku,
            'fixture' as meta_key,
            mf_value as meta_value
        FROM __hss_sp_product_metafields WHERE mf_key = 'fixture'
        UNION ALL
        SELECT
            sku as sku,
            'fixture' as meta_key,
            mf_value as meta_value
        FROM __hss_sp_product_metafields WHERE mf_key = 'fixture'
    ) s
    INNER JOIN hss_cust12_product_single_attribute r ON r.sku = s.sku AND r.attribute_code = s.meta_key
) rp WHERE rp.shopify_value != rp.rms_value
ORDER BY rp.shopify_sku

-- fixture postgresql-3debc896ce220c07ab7f
SELECT 'fixture' || @location_id   AS company_location_id,
  v.id                                                    AS staff_member_id
FROM __hss_spf_staff_members v
WHERE v.name = @contact_owner

-- fixture postgresql-fd037ea0d13d1cd5444d
select p.last_updated
from hss_cust12_product p
order by p.last_updated desc
limit 1;

-- fixture postgresql-3e2630d55df610cdd42a
SELECT 
  COALESCE(s.order_id, '') as order_id, 
  COALESCE(s.order_admin_gid, '') as order_admin_gid,
  CASE
    WHEN s.order_id IS NULL THEN ''
    WHEN COALESCE(s.note, '') != '' THEN
      CASE
        WHEN s.note NOT LIKE 'fixture' THEN
          'fixture' || @invoice_no || E'fixture' || s.note
        ELSE s.note
      END
    ELSE 'fixture' || @invoice_no
  END as notes,
  COALESCE(@package_tracking_no, '') as tracking_number
FROM (SELECT 1) dummy
LEFT JOIN **FixtureVariable1** s 
  ON s.__destination_id = @order_no

-- fixture postgresql-3e78c3a112b08e48b70e
select created_at, updated_at
from __hsr_products_stock
order by created_at desc, updated_at desc
limit 1

-- fixture postgresql-3ea541321c3d2e32229b
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN c.__id IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM __hss_shopify_sales_order s
LEFT JOIN __hss_shopify_sales_order_customers c ON s.customer_id = c.customer_id AND lower(s.email) = lower(c.email)
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-3f16d1d789cdf27057ba
select to_char(t.created_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from "**FixtureVariable1**" t
where t.created_at is not null
order by t.created_at::timestamptz desc
limit 1;

-- fixture postgresql-3f39327491a107703370
SELECT v.__id                      AS __from_id,
      v.__id,
      c.__id                      AS __destination_id,
      v.order_number,
      CASE
        WHEN v.tags LIKE 'fixture'
          THEN '1'
        ELSE c.customer_bc_no END AS customer_bc_no,
      CASE
        WHEN v.tags LIKE 'fixture'
          THEN 'fixture'
        ELSE c.name END           AS name,
      c.payment_terms_code,
      v.email,
      v.processed_email,
      CASE
        WHEN v.email ~ 'fixture'
          THEN 'fixture'
        ELSE 'fixture' END          AS error_collective_email
FROM (SELECT *,
            CASE
              WHEN o.email LIKE 'fixture'
                THEN CONCAT(SPLIT_PART(CAST(o.email AS text), 'fixture', 1), 'fixture', SPLIT_PART(CAST(o.email AS text), 'fixture', 2))
              ELSE o.email END
              AS processed_email
      FROM __hss_shopify_maileg_sales_orders o) v
      LEFT JOIN __hss_bc_customers c
                ON LOWER(v.processed_email) = LOWER(c.email)
                  AND v.shipping_lines_source = 'fixture'

-- fixture postgresql-3f892a947dc92ced8565
SELECT so.order_id       as order_id,
      so.order_name     as order_name,
      so.__pushed_notes as message,
      so.created_at     as created_at,
      so.updated_at     as updated_at
FROM **FixtureVariable1** so
WHERE (
    (@created_at IS NULL AND @updated_at IS NULL)
    OR so.created_at > @created_at
    OR (so.created_at = @created_at AND so.updated_at > @updated_at)
    OR (so.created_at = @created_at AND so.updated_at = @updated_at AND so.order_id > @order_id)
  )
  AND LENGTH(so.__pushed_notes) > 0
limit @__limit;

-- fixture postgresql-3ff734d7d9d6bafb3043
select to_char(t.created_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from "__hss_magento_transactions" t
where t.created_at is not null
order by t.created_at::timestamptz desc
limit 1;

-- fixture postgresql-4015f76d78135d090adf
select p.last_record_date
from __hss_sl_to_mag_ar_invoice_credit_memo p
where p.last_record_date is not null
order by p.last_record_date desc
limit 1;

-- fixture postgresql-4048422cfd32894fd787
select 
  t.itemid			as netsuite_item_sku,
  t.price,
  t.name			as netsuite_price_level_name,
  s.magento_customer_group_id,
  s.magento_customer_group_code
from "__hss_netsuite_tier_price" t 
left join "__hss_schema_customer_group_price_level" s on  t."name" = s.netsuite_price_level_name 
where t.itemid = @itemid and s.magento_customer_group_code is not null and position('fixture' in t.name) > 0

-- fixture postgresql-4065582c46876df84ab9
select value as limit
from __hss__profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-4069c57f89d61fd2041e
select v.__id as __from_id,
  p.*
from __hss_magento_sales_order_payment v
left join "__hss_magento_sales_order_customers" p on p.increment_id = v.order_increment_id

-- fixture postgresql-406b6387ce0f879bf335
SELECT
  (SELECT t.acumatica_terms_id
     FROM "__hss_reference_ar_terms_mappings" t
    WHERE UPPER(TRIM(t.df_terms)) = UPPER(TRIM(@default_invoice_terms))
    ORDER BY t.acumatica_terms_id
    LIMIT 1) AS acu_terms_id;

-- fixture postgresql-40bfa097282bf0b0d90f
select distinct 
hss.__id as __from_id,
hss.shipmentid as shipmentid ,
hscol.*
from "__hss_syteline_shipments" hss 
left join (
    select shipmentid , order_id
    from "__hss_syteline_shipment_line_items"        
) hssli on hssli.shipmentid  = hss.shipmentid 
left join "__hss_syteline_customer_order_lines" hscol  on hscol.customerorderid  = hssli.order_id

-- fixture postgresql-40f18a082ed4792473ac
SELECT hbspm.__source_id      AS product_sku,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN hbspm.__source_id != hbspm.__destination_id AND hbspm.__destination_id IS NOT NULL AND
                    p.status = 'fixture' AND
                    ((hbp.active = '1' AND hbp.b2c = '1') OR (hbp.active = '1' AND hbp.b2c = '1'))
                THEN 'fixture' END,
            CASE
              WHEN hbspm.__source_id != hbspm.__destination_id AND hbspm.__destination_id IS NOT NULL AND
                    (p.title IS NULL OR LENGTH(p.title) = 0) AND hbp.active = '1' AND hbp.b2c = '1'
                THEN 'fixture'
              END,
            CASE
              WHEN hbspm.__pushed_notes LIKE 'fixture' AND
                    hbspm.__pushed_notes LIKE 'fixture'
                THEN 'fixture' END,
            CASE
              WHEN hbp.category_code != p.tags AND LENGTH(hbp.category_code) > LENGTH(p.tags) THEN
                'fixture' END,
            CASE
              WHEN ABS(CAST(hbp.rrp_eur_price AS float) - CAST(p.price AS float)) > 0 THEN CONCAT(
                  'fixture',
                  ABS(CAST(hbp.rrp_eur_price AS float) - CAST(p.price AS float))) END,
            CASE
              WHEN ABS(CAST(hbp.unit_price AS float) - CAST(p.dkk_price AS float)) > 0 THEN CONCAT(
                  'fixture',
                  ABS(CAST(hbp.unit_price AS float) - CAST(p.dkk_price AS float))) END ],
          CONCAT(CHR(13), CHR(10))
      )                      AS issues,
      p.product_id           AS shopify_product_id,
      p.variant_id           AS shopify_variant_id,
      hbspm.__pushed_notes   AS sync_message,
      hbspm.__destination_id AS product_mapping_destination_id,
      p.title                AS product_title,
      hbspm.status           AS product_mapping_status,
      p.status               AS shopify_status,
      hbp.active             AS bc_active,
      hbp.b2c                AS bc_b2c,
      hbp.category_code      AS bc_product_category,
      p.tags                 AS shopify_product_tags,
      hbp.rrp_eur_price      AS bc_euro_price,
      p.price                AS shopify_euro_price,
      hbp.unit_price         AS bc_dkk_price,
      p.dkk_price            AS shopify_dkk_price,
      p.created_at,
      p.updated_at
FROM __hss_bizcentral_shopify_product_mapping hbspm
      LEFT JOIN __hss_bc_product hbp
                ON hbspm.sku = hbp.item_no
      LEFT JOIN (SELECT sp.id          AS product_id,
                        sp.title,
                        sp.status,
                        sp.tags,
                        sp.created_at,
                        sp.updated_at,
                        spv.id         AS variant_id,
                        spv.sku,
                        spv.price,
                        spv.dkk_price  AS dkk_price,
                        spv.created_at AS variant_created_at
                  FROM __hss_shopify_products sp
                        LEFT JOIN (SELECT v.*,
                                          pp.price_amount                                             AS dkk_price,
                                          ROW_NUMBER()
                                          OVER (PARTITION BY v.product_id ORDER BY v.created_at DESC) AS rn
                                    FROM __hss_shopify_product_variants v
                                          LEFT JOIN
                                        __hss_shopify_product_prices pp ON v.id = pp.variant_id
                                    WHERE pp.price_currency_code = 'fixture'
                                      OR pp.variant_id IS NULL) AS spv ON sp.id = spv.product_id
                  WHERE spv.rn = 1
                    OR spv.id IS NULL) AS p
                ON hbspm.sku = p.sku
WHERE
  (
    (@created_at IS NULL AND @updated_at IS NULL)
    OR p.created_at > @created_at
    OR (p.created_at = @created_at AND p.updated_at > @updated_at)
    OR (p.created_at = @created_at AND p.updated_at = @updated_at AND hbspm.sku > @sku)
  )
  AND
  ((hbspm.__source_id != hbspm.__destination_id
  AND hbspm.__destination_id IS NOT NULL
  AND p.status = 'fixture'
  AND ((hbp.active = '1' AND hbp.b2c = '1') OR (hbp.active = '1' AND hbp.b2c = '1')))
  OR (hbspm.__source_id != hbspm.__destination_id
    AND hbspm.__destination_id IS NOT NULL
    AND (p.title IS NULL OR LENGTH(p.title) = 0) AND hbp.active = '1' AND hbp.b2c = '1')
  OR hbp.category_code != p.tags
  OR ABS(CAST(hbp.rrp_eur_price AS float) - CAST(p.price AS float)) > 0
  OR ABS(CAST(hbp.unit_price AS float) - CAST(p.dkk_price AS float)) > 0)
ORDER BY p.created_at, p.sku
limit @__limit;

-- fixture postgresql-4122a40267d6064f65e8
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.order_name NOT LIKE 'fixture' THEN 'fixture' || s.order_name || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_invalid_order
FROM **FixtureVariable1** s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-413ba72ea03d54aeaa57
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "__hss_spf_product_sales_channel_publications" s
left join "__hss_hs_spf_products" t on t.sku = s.sku

-- fixture postgresql-4157426d9fda8241e958
SELECT cla.__id                    AS __from_id,
      cla.__id                    AS __id,
      CASE
        WHEN MIN(a.__destination_id) IS NOT NULL
          OR MIN(sta.__destination_id) IS NOT NULL
          THEN cla.catalog_id END AS __destination_id
FROM __hss_hexasync_shopify_company_catalog_assignment cla
      LEFT JOIN __hss_bc_customer_addresses a
                ON a.customer_no = cla.customer_no
      LEFT JOIN __hss_bc_customer_ship_to_addresses sta
                ON sta.customer_no = cla.customer_no
GROUP BY cla.__id, cla.catalog_id

-- fixture postgresql-419465ee17fe7a8e119b
SELECT (SELECT ps.value FROM __hss_profile_settings ps
        WHERE UPPER(ps.area) = 'fixture' AND UPPER(ps.key) = 'fixture' LIMIT 1) AS ignore_payment_type
FROM __hss_shopify_sales_order_transactions t
WHERE t.__id = @__id

-- fixture postgresql-41a5a175aaa9e273fe9a
SELECT CASE
        WHEN o.source_name = 'fixture' THEN 'fixture'
        ELSE c.__destination_id END AS customer_nbr
FROM **FixtureVariable1** t
      LEFT JOIN **FixtureVariable2** o
                ON o.order_id = t.order_id
      LEFT JOIN LATERAL (
        SELECT cc.__destination_id
        FROM **FixtureVariable3** cc
        WHERE cc.customer_id = o.customer_id
        ORDER BY (cc.__destination_id IS NOT NULL AND cc.__destination_id != '{}') DESC NULLS LAST,
                 NULLIF(cc.updated_at, '')::timestamptz DESC NULLS LAST,
                 cc.__updated_at DESC NULLS LAST,
                 cc.__id
        LIMIT 1
      ) c ON TRUE
WHERE t.__id = @__id

-- fixture postgresql-41cf17b35467d73b30e4
select 
v.__id,
v.__id as __from_id,
v.__source_id,
t.isocountrycode as __destination_id,
s.sh_country_code
from __hss_syteline_shipments v
left join __hss_syteline_countries t on LOWER(v.consigneecountry) = LOWER(t.country)
left join "__hss_shiphawk_countries" s on s.sh_country_code = t.isocountrycode

-- fixture postgresql-4213b7939e96542b3f35
SELECT 
  r.code	as region_code,
  r.name	as region_name
FROM "**FixtureVariable1**" c
join **FixtureVariable2** r on c.region_id = r.id
where c.__id = @__id

-- fixture postgresql-426a2c6f6f6fc97c1d13
SELECT COALESCE(shopify.product_sku, bc.product_sku)                AS product_sku,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN ABS(CAST(shopify.shopify_stock AS int) -
                        CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0 THEN
                CONCAT('fixture', ABS(CAST(shopify.shopify_stock AS int) -
                                                  CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int))) END
            ],
          CONCAT(CHR(13), CHR(10))
      )                                                            AS issues,
      CASE
        WHEN bc.bc_stock IS NULL THEN '1'
        ELSE SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) END AS bc_stock,
      CASE
        WHEN shopify.shopify_stock IS NULL THEN '1'
        ELSE shopify.shopify_stock END                             AS shopify_stock,
      shopify.last_updated                                         AS shopify_last_updated,
      bc.last_updated                                              AS bc_last_updated,
      shopify.created_at,
      shopify.updated_at
FROM (SELECT DISTINCT spv.sku                                                                 AS product_sku,
                      CASE
                        WHEN spv.inventory_quantity IS NULL THEN '1'
                        ELSE spv.inventory_quantity END                                       AS shopify_stock,
                      '1'                                                                     AS bc_stock,
                      TO_CHAR(TO_TIMESTAMP(spv.__updated_at / 1000), 'fixture') AS last_updated,
                      spv.created_at,
                      spv.updated_at
      FROM __hss_shopify_product_variants spv
      WHERE spv.sku IS NOT NULL) AS shopify
      FULL OUTER JOIN
    (SELECT DISTINCT bcps.item_no                                                             AS product_sku,
                      '1'                                                                      AS shopify_stock,
                      CASE
                        WHEN bcps.b2c_stock IS NULL THEN '1'
                        ELSE bcps.b2c_stock END                                                AS bc_stock,
                      TO_CHAR(TO_TIMESTAMP(bcps.__updated_at / 1000), 'fixture') AS last_updated
      FROM __hss_bc_product_stock bcps
      WHERE bcps.item_no IS NOT NULL) AS bc
    ON shopify.product_sku = bc.product_sku
WHERE (
    (@created_at IS NULL AND @updated_at IS NULL)
    OR shopify.created_at > @created_at
    OR (shopify.created_at = @created_at AND shopify.updated_at > @updated_at)
    OR (shopify.created_at = @created_at AND shopify.updated_at = @updated_at 
      AND 
      (shopify.product_sku > @product_sku OR bc.product_sku > @product_sku))
  )
  AND ABS(CAST(shopify.shopify_stock AS int) -
          CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0
ORDER BY shopify.created_at, shopify.updated_at, shopify.product_sku, bc.product_sku
limit @__limit;

-- fixture postgresql-42f10c61cce58965c059
select value as look_back_period
from __hss_profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';
select coalesce(nullif(max(value), ''), '{{ fixture_value }}') as page_size
from __hss_profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-42fe3cf5e920b6c1b091
SELECT
  (SELECT t.acumatica_terms_id
     FROM "__hss_reference_ar_terms_mappings" t
    WHERE UPPER(TRIM(t.df_terms)) = UPPER(TRIM(@terms))
    ORDER BY t.acumatica_terms_id
    LIMIT 1)                                              AS acu_terms_id,
  (SELECT COALESCE(json_agg(json_build_object(
            'fixture', r.df_revenue_account_id,
            'fixture',     r.acumatica_account))::text, '{}')
     FROM "__hss_reference_ar_revenue_account_mappings" r) AS account_mappings,
  (SELECT COALESCE(json_agg(json_build_object(
            'fixture',           i.df_item_type,
            'fixture', i.acumatica_inventory_id))::text, '{}')
     FROM "__hss_reference_ar_item_type_mappings" i) AS item_type_mappings,
  (SELECT p.value
     FROM "__hss__profile_settings" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_uom,
  (SELECT p.value
     FROM "__hss__profile_settings" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_location_id,
  (SELECT p.value
     FROM "__hss__profile_settings" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_subaccount,
  (SELECT p.value
     FROM "__hss__profile_settings" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_revenue_account,
  (SELECT p.value
     FROM "__hss__profile_settings" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_hold;

-- fixture postgresql-436d69b1f0bf6eaa28cc
SELECT CASE WHEN v.code LIKE 'fixture' THEN '1' ELSE '1' END AS is_default_address
FROM __hss_ms_bc_customer_addresses v
where v.__id = @__id

-- fixture postgresql-43ce761d43bf808557de
-- fixture
select to_char(to_timestamp(max(p.__last_seen) / 1000) at time zone 'fixture' - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
where exists (select 1 from **FixtureVariable2**)
having max(p.__last_seen) is not null;

-- fixture postgresql-440ab50a136254556a87
SELECT h.*
FROM __hx_items_history_tracking v
INNER JOIN __hx_items_push_history_summary h on v.id = h.item_tracking_id
WHERE v.item_id = @hss_order_id
ORDER BY h.executed_at DESC
LIMIT 1

-- fixture postgresql-4468fd739e73fbebaba4
SELECT DISTINCT ON (t.task_id, h.signal)
    t.task_id,
    quote_literal(t.task_name) AS task_name_literal,
    quote_ident(t.table_name) AS table_ident,
    h.signal,
    h.min_minutes::int AS min_minutes,
    coalesce(nullif(h.ignore_minutes, ''), '1')::int AS ignore_minutes
FROM __hss_incidents_rules t
JOIN __hss_incidents_rules h
    ON h.signal IN ('fixture', 'fixture') AND (h.task_id = t.task_id OR h.task_id = '*')
WHERE t.__status & 2 = 0 AND h.__status & 2 = 0
  AND t.task_id ~* 'fixture'
  AND to_regclass(t.table_name) IS NOT NULL
ORDER BY t.task_id, h.signal, h.priority::int;

-- fixture postgresql-447431ed36e9e1431660
SELECT c.customer_id as customer_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** c
      ON LOWER(c.email) = LOWER(v.email)
WHERE v.order_name = @order_name

-- fixture postgresql-44c1bf557eafd183b441
select 
    g.magento_customer_group_code 	as customer_group_name,
    g.netsuite_price_level_id			as netsuite_price_level_id,
    g.netsuite_price_level_name 		as netsuite_price_level_name,
    c.dealer_email,
    s.id                          as netsuite_salesrep_id
from "**FixtureVariable1**" o
left join "**FixtureVariable2**" c on o.customer_id = c.id
left join "**FixtureVariable3**" g on o.customer_group_id = g.magento_customer_group_id
left join "**FixtureVariable4**" s on c.dealer_email = s.email 
where o.__id = @__id

-- fixture postgresql-44d98e41f43568a87365
(SELECT 1
 FROM "__hss_acu_sales_credit_memos" i
 WHERE i.customer_order = s.__destination_id
   AND (i.status <> 'fixture' OR COALESCE(NULLIF(i.balance, '')::numeric, 0) = 0)
 LIMIT 1)

-- fixture postgresql-44f14b2866c9c525b3da
SELECT sa.__id                                                          AS __from_id,
      sa.__id,
      COALESCE(MAX(sa.cust_num), ma.cust_num, a.cust_num, ca.cust_num, c.cust_num) AS __destination_id,
      COALESCE(MAX(sa.cust_num), ma.cust_num, a.cust_num, ca.cust_num) AS cust_num,
      COALESCE(MIN(sa.cust_seq), ma.cust_seq, a.cust_seq, ca.cust_seq) AS cust_seq
FROM __hss_magento_order_shipping_addresses sa
LEFT JOIN __hss_magento_addresses ma ON sa.customer_address_id = ma.id
LEFT JOIN __hss_addresses a ON sa.customer_address_id = a.__destination_id
LEFT JOIN __hss_cached_addresses ca ON sa.customer_address_id = ca.address_id
LEFT JOIN __hss_companies c on c.__destination_id = sa.company_id
GROUP BY sa.__id, ma.cust_num, ma.cust_seq, a.cust_num, a.cust_seq, ca.cust_num, ca.cust_seq, c.cust_num

-- fixture postgresql-45069bb59a09fe3e5f98
SELECT
  m.netsuite_item_attribute,
  m.attribute_type,
  m.magento_product_attribute,
  m.excluded_matrix_type
FROM "**FixtureVariable1**" m
WHERE
  m.magento_product_attribute IS NOT NULL
  AND (lower(m.attribute_type) = 'fixture' OR m.attribute_type IS NULL)
  AND (m.__status & 2) = 0

-- fixture postgresql-4510a7dd9d051f5c828a
select
  s.__id as __from_id,
  coalesce(i.__id, s.__id) as __id,
  case
    when (s.__status & 2) <> 0
      or p.stk_item = 'fixture'
      or l.line_item_quantity::numeric <= coalesce(i.qty_available::numeric, 0)
    then s.order_nbr
  end as __destination_id
from "__hss_acu_sales_orders_on_hold" s
join "__hss_shopify_sales_order_line_items" l on l.order_id = s.order_id
left join "__hss_acu_stock_items" p on lower(p.inventory_id) = lower(l.line_item_sku)
left join "__hss_acu_spf_stock_item_inventory_quantities" i
  on upper(i.inventory_id) = upper(l.line_item_sku)
  and (i.__status & 2) = 0

-- fixture postgresql-45145b3b4c38f77d5ec5
select 
  s.__id as __from_id,
  t.__id,
  case when c.__id is null then coalesce(nullif(t.__destination_id, ''), t.order_id::text) end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id
left join "**FixtureVariable3**" c on c.order_nbr = t.__destination_id

-- fixture postgresql-45562d74d4aeb256ff3d
SELECT
  n.item_no,
  COALESCE(i.description, n.description) AS description
FROM "**FixtureVariable1**" n
LEFT JOIN "**FixtureVariable2**" i
  ON n.item_no = i.item_no
WHERE n.title = 'fixture'
LIMIT 1

-- fixture postgresql-45612ac752e56676cc6f
-- fixture
WITH RuleMapping AS (
  SELECT
    r.sales_order_type,
    r.acumatica_order_type,
    r.priority,
    SPLIT_PART(r.rule, '||', 1) AS rule_source_name,
    SPLIT_PART(r.rule, '||', 2) AS rule_shipping_source,
    SPLIT_PART(r.rule, '||', 3) AS rule_fulfillment_service,
    SPLIT_PART(r.rule, '||', 4) AS rule_shipping_code
  FROM **FixtureVariable1** r
),

-- fixture
sl_agg AS (
  SELECT DISTINCT ON (order_id)
    order_id,
    source,
    shipping_code
  FROM **FixtureVariable2**
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
),

-- fixture
SelectedOrder AS (
  SELECT
    t.__id AS transaction_id,
    o.order_id,
    o.order_name,
    o.source_name,
    COALESCE(o.shipping_lines_source, sl.source)        AS shipping_lines_source,
    o.fulfillments_service,
    COALESCE(o.shipping_lines_code,   sl.shipping_code) AS shipping_lines_code
  FROM **FixtureVariable3** t
  LEFT JOIN **FixtureVariable4** o
    ON o.order_id = t.order_id
  LEFT JOIN sl_agg sl
    ON sl.order_id = o.order_id
  WHERE t.__id = @__id
),

-- fixture
MatchedRule AS (
  SELECT
    r.acumatica_order_type,
    r.priority
  FROM SelectedOrder o
  JOIN RuleMapping r ON
    (r.rule_source_name = o.source_name OR r.rule_source_name = '*')
    AND (
      (r.rule_shipping_source = 'fixture' AND o.shipping_lines_source IS NULL) OR
      (r.rule_shipping_source = o.shipping_lines_source) OR
      (r.rule_shipping_source = '*')
    )
    AND (
      (r.rule_fulfillment_service = 'fixture' AND o.fulfillments_service IS NULL) OR
      (r.rule_fulfillment_service = o.fulfillments_service) OR
      (r.rule_fulfillment_service = '*')
    )
    AND (
      (r.rule_shipping_code = 'fixture' AND o.shipping_lines_code IS NULL) OR
      (r.rule_shipping_code = o.shipping_lines_code) OR
      (r.rule_shipping_code = '*')
    )
  ORDER BY r.priority
  LIMIT 1
)

-- fixture
SELECT
  o.order_name,
  r.acumatica_order_type AS order_type
FROM SelectedOrder o
LEFT JOIN MatchedRule r ON TRUE

-- fixture postgresql-4562e021094f62463809
SELECT 
  tmi.invoice,
  tmi.wodate,
  tmi.outdate, 
  tmi.vhno,
  tmi.comments    
FROM
  "__hss_tiremaster_invoices" tmi 
JOIN "__hss_tiremaster_completed_invoices" tmci ON tmi.__source_id = tmci.__source_id
ORDER BY tmi.invoice
LIMIT @__limit

-- fixture postgresql-4567d9306f40d663c5f7
select __status & 1 as changed, __status & 2 as removed, __status & 4 as ignored,
       __status & 32 as dependency_error, __is_valid, count(*)
from "<task table>" group by 1,2,3,4,5 order by 6 desc;

-- fixture postgresql-457c8e2f1db684fbe0dc
SELECT
    s.item_no                               AS item_no,
    s.available_inventory                   AS available_inventory,
    i.quantity                              AS shopify_quantity,
    s.description                           AS description
FROM __hss_ms_bc_item_stock s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
INNER JOIN schema_warehouse_mapping w
    ON (
         s.inventory_location_code = w.bc_inventory_location_code
         OR (s.inventory_location_code IS NULL AND w.bc_inventory_location_code = 'fixture')
       )
INNER JOIN __hss_spf_inventory_items i
    ON s.item_no = i.sku
    AND i.location_id = w.shopify_location_id
    AND lower(i.quantity_name) = 'fixture'
    AND (i.__status & 2) = 0
WHERE abs(s.available_inventory::numeric - i.quantity::numeric) > '{{ fixture_value }}'::numeric
  AND s.item_no > '{{ fixture_value }}'
  AND (s.__status & 7) = 0
ORDER BY s.item_no
LIMIT '{{ fixture_value }}'::int

-- fixture postgresql-459bcf4f537e2b2720af
SELECT COALESCE(v.sku, i.inventory_id) as sku,
      ARRAY_TO_STRING(
          ARRAY [
            CASE WHEN COALESCE(i.base_price, i.msrp)::numeric != v.price::numeric THEN 'fixture' END,
            CASE
              WHEN (CASE WHEN i.base_price IS NOT NULL AND i.base_price != i.msrp THEN i.msrp END)::numeric !=
                    v.compare_at_price::numeric THEN 'fixture' END
            ],
          CONCAT(CHR(13), CHR(10))
      )                               as issues,
      v.price                         as spf_price,
      v.compare_at_price              as spf_compare_at_price,
      i.base_price                    as acu_base_price,
      i.msrp                          as acu_msrp,
      p.id                            as spf_product_id,
      p.title                         as spf_product_title,
      i.magento_name                  as acu_product_name
FROM __hss_shopify_product_variants v
      LEFT JOIN __hss_shopify_product p
                ON v.product_id = p.id
      FULL OUTER JOIN __hss_acu_stock_items i
                      ON i.inventory_id = v.sku
WHERE v.price IS NOT NULL
  AND i.base_price IS NOT NULL
  AND COALESCE(v.sku, i.inventory_id) IS NOT NULL
  AND ((COALESCE(i.base_price, i.msrp)::numeric != v.price::numeric)
  OR (CASE WHEN i.base_price IS NOT NULL AND i.base_price != i.msrp THEN i.msrp END)::numeric !=
    v.compare_at_price::numeric)
  ORDER BY COALESCE(v.sku, i.inventory_id)

-- fixture postgresql-45befeb3c34b005f51c4
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "**FixtureVariable1**" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-45bf031f0cb816cf65c2
select p.record_date
from __hss_syteline_shipments p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-460b0ab7d2ab40ac48e4
SELECT 'fixture' || @location_id   AS company_location_id,
  v.id                                                    AS staff_member_id
FROM **FixtureVariable1** v
WHERE v.name = @contact_owner

-- fixture postgresql-46163031f7de61935402
SELECT s.value AS default_location_code
FROM __hss_profile_settings s
WHERE UPPER(s.area) = 'fixture'
  AND UPPER(s.key) = 'fixture'
LIMIT 1

-- fixture postgresql-4616c0be877a69c02b41
select value as shipping_terms
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-461c88c954145aa74054
SELECT T0.__id        AS __from_id,
      T0.__id,
      T0.__source_id,
      T0.source_code AS __destination_id,
      T0.source_code AS source_code
FROM __hss_acumatica_to_magento_warehouse T0
WHERE T0.source_code IS NOT NULL

-- fixture postgresql-e6f0347ac2300f2f480f
select v.__id as __from_id,
  l.*
from hss_cust12_part_product v
left join "hss_cust12_product_brand_category" l on l.sku = v.sku

-- fixture postgresql-463cff78a0383519e33b
SELECT 
  s.magento_customer_category_name,
  s.netsuite_customer_category_id
FROM "**FixtureVariable1**" c
join "**FixtureVariable2**" a on c.id = a.customer_id and a.attribute_code = 'fixture'
join "**FixtureVariable3**" s on s.magento_customer_category_id = a.value 
where c.__id = @__id

-- fixture postgresql-467a4f302db70ebe2b11
(SELECT 1
 FROM "__hss_acu_open_refund_orders" a
 WHERE a.order_nbr = s.__destination_id
   AND (a.__status & 6) = 0
 LIMIT 1)

-- fixture postgresql-46a5846f7236442aab1e
SELECT
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN l.sku IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN v.sku IS NULL THEN 'fixture' || l.sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.item_no IS NULL THEN 'fixture' || l.sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.unit_price is null OR p.unit_price = '1' OR position('-' in p.unit_price) > 0 THEN 'fixture' || l.sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.active != '1' THEN 'fixture' || l.sku || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_line_items
FROM __hss_shopify_sales_order s
LEFT JOIN __hss_shopify_sales_order_line_items l ON s.order_id = l.order_id
LEFT JOIN __hss_shopify_product_variants v ON v.sku = l.sku AND v.product_id = l.product_id
LEFT JOIN __hss_ms_bc_items p ON l.sku = p.item_no
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-46b409cc739b681093c5
SELECT COALESCE(p.item_no, '') AS sku,
      t.title                 AS title,
      t.description           AS description,
      (CASE
          WHEN p.active = '1' AND p.b2c = '1' THEN 'fixture'
          ELSE 'fixture'
        END)                  AS status
FROM __hss_bc_product p
      LEFT JOIN (SELECT item_no,
                        MAX(CASE WHEN variant = 'fixture' THEN maileg_description END)  AS description,
                        MAX(CASE WHEN variant = 'fixture' THEN maileg_description END) AS title
                  FROM __hss_bc_product_translations
                  WHERE languagecode = 'fixture'
                    AND item_no = @item_no
                  GROUP BY item_no) AS t ON t.item_no = p.item_no
WHERE p.item_no = @item_no
GROUP BY p.item_no, p.b2c, p.active, t.title, t.description

-- fixture postgresql-46c1ddeff85d968012ca
select to_char(to_timestamp(p.posting_date, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.posting_date, 'fixture') desc
limit 1;

-- fixture postgresql-46c8b39edf39b7c4fc16
(SELECT 1
 FROM "__hss_acu_sales_credit_memos" i
 WHERE i.customer_order LIKE s.order_name || 'fixture'
 LIMIT 1)

-- fixture postgresql-46db45b754f50a855609
SELECT COALESCE(sl.refund_shipping_subtotal, '1') AS pre_tax_amount,
      st.tax_price                                AS amount,
      st.tax_title                                AS title,
      st.tax_rate                                 AS rate
FROM **FixtureVariable1** st
LEFT JOIN **FixtureVariable2** sl
  ON sl.refund_shipping_line_id = st.refund_shipping_line_id
WHERE EXISTS (SELECT 1
              FROM **FixtureVariable3** c
              WHERE c.refund_id = st.refund_id
                AND c.__id = @__id)

-- fixture postgresql-47176d444819e561c708
SELECT t.pre_tax_amount::numeric                                                            AS taxable_amount,
      t.amount::numeric                                                                    AS tax_amount,
      CASE
        WHEN COALESCE(o.shipping_address_country_code, o.billing_address_country_code) = 'fixture'
          THEN t.title
        ELSE 'fixture' END                                                               AS tax_id,
      t.rate::numeric * 100                                                                AS tax_rate
FROM __hss_spf_sales_order_tax_lines t
      LEFT JOIN __hss_spf_acu_sales_order_details o ON t.order_id = o.order_id
WHERE EXISTS (SELECT 1
              FROM __hss_spf_acu_sales_order_details c
              WHERE c.order_id = t.order_id
                AND c.__id = @__id)

-- fixture postgresql-47b6569bff6775ee4736
SELECT COALESCE(v.total_shipping::NUMERIC, SUM(sl.discounted_price::NUMERIC)) AS total_shipping
FROM __hss_shopify_sales_order v
LEFT JOIN __hss_spf_sales_order_shipping_lines sl
  ON sl.order_id = v.order_id
WHERE v.__id = @__id
GROUP BY v.total_shipping

-- fixture postgresql-47d9752f17601385cfaa
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN c.__id IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND (c.customer_no IS NULL OR c.customer_no = '') THEN 'fixture' || s.email || 'fixture' || c.customer_no || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND sc.company_ext_id IS NOT NULL AND (sc.company_name IS NULL OR sc.company_name = '') THEN 'fixture' || s.email || 'fixture' || sc.company_ext_id || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND COALESCE(c.bill_to_customer_no, c.customer_no) IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.email !~* 'fixture' THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** c ON lower(s.email) = lower(c.email)
LEFT JOIN **FixtureVariable3** sc ON sc.company_ext_id = COALESCE(c.bill_to_customer_no, c.customer_no) 
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-47da2d3ec6fc83e132e9
SELECT a.sku, a.upc, a.ats, i.quantity AS shopify_snoq
FROM "__hss_ms_365_dropship" a
JOIN "__hss_ms_365_dropship" r
  ON r.__id <> a.__id AND (r.__status & 2) <> 0 AND r.upc = a.upc
JOIN "__hss_spf_inventory_items" i
  ON i.sku = a.upc AND i.location_id = '1' AND i.quantity_name = 'fixture'
WHERE (a.__status & 2) = 0
  AND i.quantity::int <> CASE WHEN COALESCE(NULLIF(regexp_replace(a.ats, '{}', '', 'fixture'), ''), '1')::int <= 2
                              THEN 0 ELSE regexp_replace(a.ats, '{}', '', 'fixture')::int END;

-- fixture postgresql-4840b0fa24688cdafecd
SELECT to_char(last_modified_date_time::timestamptz - interval 'fixture', 'fixture') as last_modified_date_time FROM **FixtureVariable1** ORDER BY last_modified_date_time::timestamptz DESC LIMIT 1

-- fixture postgresql-4846406d494430efcae7
-- fixture
-- fixture
-- fixture
-- fixture
SELECT t.__id              AS __from_id,
      CASE WHEN o.source_name = 'fixture' THEN o.__id ELSE c.__id END AS __id,
      CASE
        WHEN o.source_name = 'fixture' THEN o.__id
        WHEN c.__destination_id IS NOT NULL AND c.__destination_id != '{}'
          THEN c.__id END AS __destination_id
FROM __hss_shopify_sales_order_transactions t
      LEFT JOIN __hss_shopify_sales_order o
                ON o.order_id = t.order_id
      -- fixture
      -- fixture
      LEFT JOIN LATERAL (
        SELECT cc.__id, cc.__destination_id
        FROM __hss_shopify_sales_order_customers cc
        WHERE cc.customer_id = o.customer_id
        ORDER BY (cc.__destination_id IS NOT NULL AND cc.__destination_id != '{}') DESC NULLS LAST,
                 -- fixture
                 -- fixture
                 NULLIF(cc.updated_at, '')::timestamptz DESC NULLS LAST,
                 cc.__updated_at DESC NULLS LAST, -- fixture
                 cc.__id
        LIMIT 1
      ) c ON TRUE

-- fixture postgresql-48e9d44f6705b3ef888f
select n.item_id as sku,
  n.display_name,
  n.quantity_onhand as netsuite_quantity_onhand,
  m.quantity as magento_quantity_onhand
from "__hss_netsuite_iteminventory" n 
left join "__hss_magento_inventory" m on n.item_id = m.sku
where n.__id > UUID(@__id) and n.quantity_onhand::numeric <> m.quantity::numeric and n.location_id = '1' and (n.__status & 2) = 0 and (m.__status & 4) = 0
order by n.item_id desc

-- fixture postgresql-49163c3573976a971eb4
select to_char(p.updated_on::timestamptz - INTERVAL 'fixture', 'fixture') as updated_on
from __hss_brightpearl_contacts p
order by p.updated_on desc
limit 1;

-- fixture postgresql-497fbd43aedefc0f6d76
WITH regions AS (
  SELECT upper(trim(r.code)) AS code
  FROM __hss_ms_bc_country_regions r
  WHERE r.__status & (2|4) = 0
)
SELECT
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN EXISTS (SELECT 1 FROM regions)
        AND nullif(upper(trim(s.billing_address_country_code)), '') IS NOT NULL
        AND upper(trim(s.billing_address_country_code)) NOT IN (SELECT code FROM regions)
      THEN 'fixture' || s.billing_address_country_code || 'fixture'
    END,
    CASE
      WHEN EXISTS (SELECT 1 FROM regions)
        AND nullif(upper(trim(s.shipping_address_country_code)), '') IS NOT NULL
        AND upper(trim(s.shipping_address_country_code)) NOT IN (SELECT code FROM regions)
      THEN 'fixture' || s.shipping_address_country_code || 'fixture'
    END
  ], NULL), E'fixture') AS error_message_unknown_country_region
FROM __hss_shopify_sales_order s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-499f304e5b62ed9ae6aa
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acu_spf_stock_item_warehouse_details p
order by p.last_modified::timestamptz desc
limit 1;

-- fixture postgresql-49e160423b0d03668f00
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_sales_order_release" s
left join "__hss_shopify_sales_order" t on t.order_id = s.order_id

-- fixture postgresql-49f5892444a43c4d5b1c
SELECT 
  a.attribute_name, 
  a.attribute_value,
  m.attribute_type, 
  m.magento_product_attribute
FROM "**FixtureVariable1**" i
LEFT JOIN "**FixtureVariable2**" a ON i.id = a.id 
LEFT JOIN "**FixtureVariable3**" m 
  ON a.attribute_name = m.netsuite_item_attribute 
  AND (
      m.excluded_matrix_type IS NULL
      OR i.matrixtype IS NULL
      OR m.excluded_matrix_type not like '%' || i.matrixtype || '%'
    )
WHERE 
  m.magento_product_attribute IS NOT NULL
  AND LOWER(m.attribute_type) = 'fixture'
  AND (m.__status & 2) = 0 
  AND i.__id = @__id

-- fixture postgresql-49fa0a37d627b0fc3056
SELECT COALESCE(v.shipping_address_company, v.shipping_address_name) AS shipping_company,
      COALESCE(v.billing_address_company, v.billing_address_name)     AS billing_company,
      COALESCE(v.shipping_address_zip, '1')                       AS shipping_postalcode,
      COALESCE(v.billing_address_zip, '1')                        AS billing_postalcode,
      COALESCE(v.shipping_address_country_code, 'fixture')                 AS shipping_country,
      COALESCE(v.billing_address_country_code, 'fixture')                  AS billing_country
FROM **FixtureVariable1** v
WHERE v.__id = @__id

-- fixture postgresql-4a13d62a4cb44a852882
select distinct 
hss.__id as __from_id,
hss.shipmentid as shipmentid ,
hscon.*
from "__hss_syteline_shipments" hss 
left join (
    select shipmentid , order_id
    from "__hss_syteline_shipment_line_items"        
) hssli on hssli.shipmentid  = hss.shipmentid 
left join "__hss_syteline_customer_order_lines" hscol on hssli.order_id = hscol.customerorderid
left join "__hss_syteline_customer_order_notes" hscon on hscol.rowpointer = hscon.order_note_id

-- fixture postgresql-4a60d1dd915d75ffb79c
SELECT c.admin_id AS owner_id
FROM **FixtureVariable1** c
WHERE c.external_id = @company_ext_id::text
LIMIT 1

-- fixture postgresql-4ae5893ce27120d8d64f
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_acu_refunded_sales_order_details" s
left join "__hss_acu_customer_primary_contacts" t on lower(t.email) = lower(s.email)

-- fixture postgresql-4af45795a635df1b1285
SELECT
  o.order_id                        AS order_id,
  m.shopify_tracking_company        AS tracking_company
FROM __hss_acu_spf_completed_sales_orders v
      LEFT JOIN __hss_shopify_sales_order o
                ON v.order_nbr = o.__destination_id
      LEFT JOIN __hss_acumatica_shipment s
                ON s.order_nbr = v.order_nbr
      LEFT JOIN schema_shipping_method m
                ON v.ship_via = m.acumatica_shipping_method
WHERE v.__id = @__id

-- fixture postgresql-4bbfc2e29c0cd9706224
SELECT * 
FROM __hss_ms_bc_item_measurements v 
WHERE v.item_no = @item_no

-- fixture postgresql-4be662f51e3f163c459f
SELECT ssm.acumatica_order_type,
      ssm.shopify_shipping_code,
      ssm.acumatica_shipping_method
FROM schema_shipping_method ssm

-- fixture postgresql-4c68ba9392ad6036b6ab
SELECT a.__id                                                                  AS __from_id,
      CASE
        WHEN c.__destination_id LIKE 'fixture' AND c.__destination_id IS NOT NULL
          THEN c.__id
        END                                                                   AS __id,
      CASE
        WHEN c.__destination_id LIKE 'fixture' AND c.__destination_id IS NOT NULL
          THEN c.__id
        END                                                                   AS __destination_id,
      CASE
        WHEN c.__destination_id LIKE 'fixture' AND c.__destination_id IS NOT NULL
          THEN c.__destination_id
        END                                                                   AS company_id,
      CASE
        WHEN bc.bill_to_customer_no IS NOT NULL AND bc.bill_to_customer_no != bc.customer_bc_no
          THEN CONCAT('fixture', bc.customer_bc_no)
        END                                                                   AS code,
      c.company_no,
      CASE
        WHEN COALESCE(a.phone, bc.phone_no) LIKE 'fixture' THEN COALESCE(a.phone, bc.phone_no)
        ELSE 'fixture' || m.phone_code || ' ' || COALESCE(a.phone, bc.phone_no) END AS phone
FROM __hss_bc_customer_ship_to_addresses a
      LEFT JOIN __hss_bc_customers bc
                ON a.customer_no = bc.customer_bc_no
      LEFT JOIN __hss_hexasync_shopify_companies c
                ON COALESCE(bc.bill_to_customer_no, bc.customer_bc_no) = c.company_no
      LEFT JOIN country_phone_code_mapping m
                ON m.country_code_2 = a.country

-- fixture postgresql-4ca8c7df3ca5301550e8
-- fixture
WITH normalized_payment_gateways AS (
  SELECT
    o.__id,
    o.order_name,
    o.source_name,

    -- fixture
    CASE
      WHEN ARRAY_LENGTH(STRING_TO_ARRAY(o.payment_gateway_names, ','), 1) = 1 THEN
        COALESCE(NULLIF(ARRAY [TRIM(o.payment_gateway_names)], ARRAY ['']), ARRAY ['fixture'])
      ELSE
        COALESCE(
          NULLIF(
            ARRAY(
              SELECT DISTINCT TRIM(pg)
              FROM UNNEST(STRING_TO_ARRAY(o.payment_gateway_names, ',')) AS pg
              WHERE TRIM(pg) <> 'fixture'  -- fixture
            ),
            ARRAY []::text[]
          ),
          ARRAY ['fixture']
        )
    END AS normalized_pg_array
  FROM **FixtureVariable1** o
  WHERE o.__id = @__id
)

-- fixture
SELECT
  -- fixture
  CASE
    WHEN pg.source_name = 'fixture' THEN
      'fixture' || REPLACE(pg.order_name, 'fixture', 'fixture')
    ELSE
      REPLACE(pg.order_name, 'fixture', 'fixture')
  END AS order_nbr,

  -- fixture
  spm.acumatica_payment_method AS payment_method,
  spm.acumatica_cash_account   AS cash_account

FROM normalized_payment_gateways pg

-- fixture
LEFT JOIN **FixtureVariable2** spm
  ON spm.shopify_payment_method = ANY (pg.normalized_pg_array);

-- fixture postgresql-4caeaf96b59389947336
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
SELECT
  r.customer_id,
  CAST(SUM(CASE
    WHEN UPPER(r.doc_type) IN ('fixture', 'fixture', 'fixture')
    THEN COALESCE(NULLIF(r.cury_doc_bal, ''), '1')::NUMERIC ELSE 0
  END) AS VARCHAR) AS total_pmt,
  CAST(SUM(CASE
    WHEN UPPER(r.doc_type) IN ('fixture', 'fixture')
    THEN COALESCE(NULLIF(r.cury_doc_bal, ''), '1')::NUMERIC ELSE 0
  END) AS VARCHAR) AS total_inv,
  CAST(SUM(CASE
    WHEN UPPER(r.doc_type) IN ('fixture', 'fixture', 'fixture') THEN 1 ELSE 0
  END) AS VARCHAR) AS pmt_doc_count,
  CAST(SUM(CASE
    WHEN UPPER(r.doc_type) IN ('fixture', 'fixture') THEN 1 ELSE 0
  END) AS VARCHAR) AS inv_doc_count
FROM "__hss_acumatica_ar_register" r
WHERE NULLIF(r.customer_id, '') IS NOT NULL
  AND LOWER(COALESCE(NULLIF(r.released, ''), 'fixture')) IN ('fixture', '1')
  AND LOWER(COALESCE(NULLIF(r.open_doc, ''), 'fixture')) IN ('fixture', '1')
GROUP BY
  r.customer_id
HAVING SUM(CASE
  WHEN UPPER(r.doc_type) IN ('fixture', 'fixture', 'fixture')
  THEN COALESCE(NULLIF(r.cury_doc_bal, ''), '1')::NUMERIC ELSE 0
END) > 0

-- fixture postgresql-4d6a3294d4ca670314f1
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
          on t.refund_id = s.refund_id
          and lower(t.kind) = 'fixture'

-- fixture postgresql-4d9ba6842b6da4c70b02
SELECT MAX(value) AS list_limit
FROM __hss_profile_settings
WHERE UPPER(area) = 'fixture'
  AND UPPER(key) = 'fixture';

-- fixture postgresql-4dbaf318c563703500cb
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_number, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(s.shipping_address_address1, '') || 'fixture' || COALESCE(s.shipping_address_address2, '') || 'fixture' || COALESCE(s.shipping_address_city, '') || 'fixture' || COALESCE(s.shipping_address_zip, '') || 'fixture' || COALESCE(s.shipping_address_province, '') || 'fixture' || COALESCE(s.shipping_address_country, '') || 'fixture' || COALESCE(s.shipping_address_company, '') || 'fixture' || COALESCE(s.shipping_address_phone, '') || 'fixture' || COALESCE(s.shipping_address_country_code, '') || 'fixture' || COALESCE(s.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.financial_status, '') || 'fixture' || COALESCE(s.fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture',
    'fixture' || E'fixture'  || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.line_item_sku, '') || 'fixture' || COALESCE(li.line_item_price, '') || 'fixture' || COALESCE(li.line_item_quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** li ON s.order_id = li.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND s.__created_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    -- fixture
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
    AND (
      (@customer_currency IS NULL OR @customer_currency = '' OR @customer_currency = 'fixture')
      OR (
        (
          POSITION('fixture' IN @customer_currency) = 0 
          AND s.customer_currency = @customer_currency
        )
        OR (
          POSITION('fixture' IN @customer_currency) > 0 
          AND s.customer_currency != SUBSTRING(@customer_currency, 2)
        )
      )
    )
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-4e0128cd0f694c56d877
select to_char(to_timestamp(p.updated_at, 'fixture') - interval 'fixture', 'fixture') as updated_at
from __hss_spf_company_locations p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-4e0f7d7a6b305e206480
with excluded_orders as (
  select distinct l.order_id
  from "__hss_shopify_sales_order_line_items" l
  join "__hss_reference_order_sync_excluded_items" e on e.item_no = l.sku and e.__status & 2 = 0
  where l.__status & 2 = 0
)
select
  s.__id as __from_id,
  s.__id,
  s.order_id as __destination_id
from "__hss_shopify_sales_order" s
where not exists (select 1 from excluded_orders x where x.order_id = s.order_id)

-- fixture postgresql-45d6a6c9aa9d51f93f95
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "hss_cust12_part_product" t on t.sku = s.sku

-- fixture postgresql-4e2a5e107d83e3e628c5
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_indmar_sales_order_not_synced_notification p
order by p.updated_at desc
limit 1;

-- fixture postgresql-4ee9c153875f6c992c22
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_coordinatesvalidated" TO default_address_coordinates_validated;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_countrycodev2"        TO default_address_country_code_v2;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_firstname"            TO default_address_first_name;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_formattedarea"        TO default_address_formatted_area;

COMMIT;


-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_coordinatesvalidated" TO default_address_coordinates_validated;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_countrycodev2"        TO default_address_country_code_v2;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_firstname"            TO default_address_first_name;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_formattedarea"        TO default_address_formatted_area;

COMMIT;


-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_coordinatesvalidated" TO default_address_coordinates_validated;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_countrycodev2"        TO default_address_country_code_v2;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_firstname"            TO default_address_first_name;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_formattedarea"        TO default_address_formatted_area;

-- fixture
-- fixture
-- fixture
-- fixture
ALTER TABLE __hss_spf_company_locations
  DROP COLUMN IF EXISTS buyer_experience_configuration_checkout_to_draft,
  DROP COLUMN IF EXISTS buyer_experience_configuration_editable_shipping_address,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_id,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_name,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_descripti,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_due_in_da,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_payment_t,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_translate;

COMMIT;


-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_coordinatesvalidated" TO default_address_coordinates_validated;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_countrycodev2"        TO default_address_country_code_v2;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_firstname"            TO default_address_first_name;
ALTER TABLE __hss_spf_customers RENAME COLUMN "default_address_formattedarea"        TO default_address_formatted_area;

-- fixture
ALTER TABLE __hss_spf_company_locations
  DROP COLUMN IF EXISTS buyer_experience_configuration_checkout_to_draft,
  DROP COLUMN IF EXISTS buyer_experience_configuration_editable_shipping_address,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_id,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_name,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_descripti,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_due_in_da,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_payment_t,
  DROP COLUMN IF EXISTS buyer_experience_configuration_payment_terms_template_translate;

COMMIT;


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
              WHERE table_schema = current_schema()
                AND table_name   = 'fixture'
                AND column_name  = 'fixture') THEN
    UPDATE __hss_audit_available_inventory_mismatch_summary
       SET collected_timestamp = (extract(epoch from collected_date::date) * 1000)::bigint::text,
           collected_datetime  = collected_date || 'fixture'
     WHERE collected_timestamp IS NULL
       AND collected_date ~ 'fixture';
    ALTER TABLE __hss_audit_available_inventory_mismatch_summary DROP COLUMN collected_date;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.columns
              WHERE table_schema = current_schema()
                AND table_name   = 'fixture'
                AND column_name  = 'fixture') THEN
    UPDATE __hss_audit_available_inventory_mismatch_summary SET comment = mismatch_summary WHERE comment IS NULL;
    ALTER TABLE __hss_audit_available_inventory_mismatch_summary DROP COLUMN mismatch_summary;
  END IF;
END $$;

-- fixture
-- fixture
ALTER TABLE __hss_audit_available_inventory_mismatch_summary
  ALTER COLUMN collected_timestamp TYPE varchar(256) USING collected_timestamp::text,
  ALTER COLUMN collected_datetime  TYPE varchar(64)  USING collected_datetime::text,
  ALTER COLUMN comment             TYPE text         USING comment::text;

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
ALTER TABLE __hss_audit_orders_not_syncing_daily_summaries RENAME COLUMN collected_date TO collected_timestamp;
ALTER TABLE __hss_audit_orders_not_syncing_daily_summaries RENAME COLUMN daily_summary TO comment;

ALTER TABLE __hss_audit_orders_not_syncing_daily_summaries
  ADD COLUMN IF NOT EXISTS collected_datetime varchar(64);

-- fixture
-- fixture
ALTER TABLE __hss_audit_orders_not_syncing_daily_summaries
  ALTER COLUMN collected_timestamp TYPE varchar(256) USING collected_timestamp::text,
  ALTER COLUMN collected_datetime  TYPE varchar(64)  USING collected_datetime::text;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
UPDATE __hss_audit_orders_not_syncing_daily_summaries
   SET collected_datetime  = coalesce(collected_datetime, collected_timestamp || 'fixture'),
       collected_timestamp = (extract(epoch from collected_timestamp::date) * 1000)::bigint::text
 WHERE collected_timestamp ~ 'fixture';

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
              WHERE table_schema = current_schema()
                AND table_name   = 'fixture'
                AND column_name  = 'fixture') THEN
    UPDATE __hss_audit_new_invoice_summaries SET comment = mismatch_summary WHERE comment IS NULL;
    ALTER TABLE __hss_audit_new_invoice_summaries DROP COLUMN mismatch_summary;
  END IF;
END $$;

-- fixture
-- fixture
ALTER TABLE __hss_audit_new_invoice_summaries
  ALTER COLUMN collected_timestamp TYPE varchar(256) USING collected_timestamp::text,
  ALTER COLUMN collected_datetime  TYPE varchar(64)  USING collected_datetime::text,
  ALTER COLUMN comment             TYPE text         USING comment::text;

UPDATE __hss_profile_settings
   SET area = 'fixture',
       key = 'fixture'
 WHERE upper(area) = 'fixture'
   AND upper(key) = 'fixture';

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
ALTER TABLE __hss_audit_orphan_customers_summaries RENAME COLUMN collected_date TO collected_timestamp;
ALTER TABLE __hss_audit_orphan_customers_summaries RENAME COLUMN mismatch_summary TO comment;

ALTER TABLE __hss_audit_orphan_customers_summaries
  ADD COLUMN IF NOT EXISTS collected_datetime varchar(64);

-- fixture
-- fixture
ALTER TABLE __hss_audit_orphan_customers_summaries
  ALTER COLUMN collected_timestamp TYPE varchar(256) USING collected_timestamp::text,
  ALTER COLUMN collected_datetime  TYPE varchar(64)  USING collected_datetime::text;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
UPDATE __hss_audit_orphan_customers_summaries
   SET collected_datetime  = coalesce(collected_datetime, collected_timestamp || 'fixture'),
       collected_timestamp = (extract(epoch from collected_timestamp::date) * 1000)::bigint::text
 WHERE collected_timestamp ~ 'fixture';

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-4ef76348496f74797c98
SELECT 
  m.connector
FROM __hss_trello_failed_pull_job v
LEFT JOIN schema_puller_connector_mapping m ON v.entity_id = m.entity_id
where v.__id = @__id

-- fixture postgresql-4f46c308680a7e7c4d4c
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_customers p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-4f54599526aa35f29d3f
select to_char(p.updated::timestamptz - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.updated desc
limit 1;

-- fixture postgresql-4f620386710713e69dc8
SELECT sp.*, m.shopify_metafield_key
FROM __hss_ms_bc_sales_prices sp
LEFT JOIN schema_sales_price_metafields_mapping m
  ON sp.sales_code = m.bc_sales_code
WHERE sp.item_no = @item_no

-- fixture postgresql-4f94e01a62d3c39a630d
SELECT @warranty_document_id as warranty_document_id, @file_name as file_name, @hashed_file_name as hashed_file_name

-- fixture postgresql-4fc03e488ea5fbd55a8a
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 7) AS window_start_hour_utc;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 4) AS window_length_hours;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 10000) AS page_size;

-- fixture postgresql-4fc62e99c29da952281f
SELECT i.__id                                               AS __from_id,
      i.__id,
      CASE WHEN sp.product_id IS NOT NULL THEN sp.__id END AS __destination_id,
      sp.sku,
      sp.product_id,
      sp.variant_id
FROM __hss_skyfish_images i
      LEFT JOIN __hss_bc_product p ON p.item_no = i.sku
      LEFT JOIN (SELECT p.id AS product_id, v.id AS variant_id, v.sku, p.__id
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v
                                  ON p.id = v.product_id) sp ON i.sku = sp.sku

-- fixture postgresql-4fdf65f7947a55e828ad
SELECT sic.item_category_code
FROM **FixtureVariable1** sic
WHERE sic.item_category_code = @item_category_code

-- fixture postgresql-4fea3780c1301e3153e4
select p.updated_at
from __hss_magento_rma p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-4fec2d6204cc5737b94c
select 
  s.__id as __from_id,
  case 
    when not exists (
      select 1 from "**FixtureVariable1**" v where v.__destination_id is null
    )
    then s.__id
  end as __id,
  s.__destination_id
from "**FixtureVariable2**" s

-- fixture postgresql-4fecb2e9ccdd43369e1c
SELECT ROUND(NULLIF(o.total_price, '')::numeric
               / NULLIF(NULLIF(o.total_price_presentment, '')::numeric, 0), 10) AS order_exchange_rate
FROM **FixtureVariable1** o
WHERE o.__id = @__id

-- fixture postgresql-4fff81794e76c9430603
SELECT
  a.id,
  a.attribute_name,
  a.attribute_value
FROM "**FixtureVariable1**" a
WHERE a.id = @id

-- fixture postgresql-506d52285df3640aa5b8
-- fixture
WITH sl_agg AS (
  SELECT DISTINCT ON (order_id)
    order_id,
    source,
    shipping_code
  FROM __hss_spf_sales_order_shipping_lines
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
)
SELECT
  o.order_id                                           AS shopify_order_id,
  i.fulfillment_order_id                               AS fulfillment_order_id,
  s.tracking_nbr                                       AS tracking_number,
  ssm.shopify_tracking_company                         AS tracking_company,
  -- fixture
  COALESCE(o.shipping_lines_source, sl.source)         AS shipping_lines_source,
  COALESCE(o.shipping_lines_code,   sl.shipping_code)  AS shipping_lines_code
FROM __hss_acumatica_shipment s
-- fixture
LEFT JOIN __hss_shopify_sales_order o
  ON s.order_nbr = o.order_name
-- fixture
LEFT JOIN sl_agg sl
  ON sl.order_id = o.order_id
-- fixture
LEFT JOIN LATERAL (
  SELECT MIN(fulfillment_order_id) AS fulfillment_order_id
  FROM __hss_shopify_sales_order_fulfillment_line_items
  WHERE order_id = o.order_id
    AND LOWER(status) = 'fixture'
) i ON TRUE
-- fixture
LEFT JOIN schema_shipping_method ssm
  ON COALESCE(o.shipping_lines_source, sl.source) = ssm.shopify_shipping_method
-- fixture
WHERE s.__id = @__id
LIMIT 1

-- fixture postgresql-5077e129ab39385dbb90
select p.record_date
from __hss_syteline_partners p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-508906ae17d18aae56f8
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_magento_sales_order_payment" s
left join "__hss_magento_salesorder" t on s.order_id = t.id

-- fixture postgresql-5092b0c6d67d0cf6485d
select TO_CHAR( TO_TIMESTAMP(p.record_date, 'fixture') - INTERVAL 'fixture', 'fixture' )

from __hss_syteline_units p

where p.record_date is not null

order by p.record_date desc

limit 1;

-- fixture postgresql-50c4fdac9bab8335fabc
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN p.__id END AS __destination_id
FROM __hss_bc_product_metafields s
      LEFT JOIN __hss_bc_product b ON s.item_no = b.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.item_no

-- fixture postgresql-50fd10a6bb69b272cefb
SELECT
  COALESCE(
    string_agg(regexp_replace(ca.value, 'fixture', ''), ' - ' ORDER BY ca.__id),
    ''
  ) AS marketplacer_your_reference
FROM __hss_reference_included_custom_attributes ref
INNER JOIN __hss_spf_sales_order_custom_attributes ca
  ON ca.key = ref.custom_attribute_key
  AND ca.order_id = @order_id
  AND ca.value IS NOT NULL
  AND ca.value <> ''
WHERE ref.app_id = @order_app_id
  AND ref.__status & (2|4) = 0

-- fixture postgresql-515779b3d3476fc2e8d8
SELECT v.inventory_id                                      AS sku,
      CASE WHEN UPPER(v.item_status) = 'fixture' THEN 0 
            ELSE v.qty_available::numeric::int END        AS quantity,
      'fixture' || w.shopify_warehouse_id AS location_id
FROM __hss_acu_spf_stock_item_inventory_quantities v
      LEFT JOIN schema_warehouse_mapping w ON v.warehouse = w.acumatica_warehouse_code
      LEFT JOIN __hss_acu_stock_items p ON v.inventory_id = p.inventory_id
where v.__id = @__id

-- fixture postgresql-516524d92349b67924eb
select sub.id,
string_agg(error_message, ', ') as error_message_missing_line_items
from (SELECT 
    so.id,
    so.__id,
        CASE 
            WHEN d.sku IS NULL THEN 'fixture'
            WHEN p.itemid IS NULL THEN 'fixture' || d.sku || 'fixture'
            WHEN p.isinactive != 'fixture' THEN 'fixture' || d.sku || 'fixture'
            WHEN d.sku = l.item_sku AND p.matrixtype = 'fixture' THEN 'fixture' || d.sku || 'fixture'
        END AS error_message
FROM "__hss_magento_salesorder" so
JOIN "__hss_magento_sales_order_line_item" l ON so.id = l.order_id
JOIN __hss_magento_sales_order_item_details d ON l.item_id = d.item_id
LEFT JOIN __hss_netsuite_item p ON d.sku = p.itemid) sub
WHERE sub.__id = @hss_id::uuid
GROUP BY sub.id;

-- fixture postgresql-518b484c46123dc4a1ed
SELECT CASE
        WHEN c.bill_to_customer_no IS NOT NULL
          AND c.bill_to_customer_no != c.customer_no
          THEN c.bill_to_customer_no
        ELSE c.customer_no
        END                                   AS company_ext_id,
      CASE
        WHEN c.bill_to_customer_no IS NOT NULL
          AND c.bill_to_customer_no != c.customer_no
          THEN 'fixture' || c.customer_no
        ELSE 'fixture' || c.customer_no
        END                                   AS location_ext_id,
      CASE
        WHEN a.customer_no IN (SELECT customer_no FROM __hss_ms_bc_customer_addresses WHERE code = 'fixture' AND __destination_id LIKE 'fixture')
          THEN '1'
        ELSE '1' END                          AS has_shipping_addresses,
      c.email                                 AS email,
      SUBSTRING(LOWER(c.language_code), 1, 2) AS locale,
      CASE
        WHEN a.type = 'fixture' THEN 'fixture'
        WHEN a.type = 'fixture' THEN 'fixture'
        END                                   AS address_type,
      a.address                               AS address_name,
      p.id                                    AS payment_terms_template_id,
      a.address                               AS address1,
      a.address2                              AS address2,
      a.city                                  AS city,
      a.country_code                          AS country_code,
      a.zip_code                              AS zip,
      a.county_code                           AS zone_code,
      CASE
        WHEN COALESCE(a.phone_no, c.phone_no) LIKE 'fixture'
          THEN COALESCE(a.phone_no, c.phone_no)
        ELSE 'fixture' || m.phone_code || ' ' || COALESCE(a.phone_no, c.phone_no)
        END                                   AS phone
FROM __hss_ms_bc_customer_addresses a
      LEFT JOIN __hss_ms_bc_customers c
            ON a.customer_no = c.customer_no
      LEFT JOIN schema_phone_code_mapping m
            ON m.country_code_2 = a.country
      LEFT JOIN __hss_shopify_payment_terms p
            ON p.name = COALESCE(NULLIF((SELECT s.value
                                         FROM __hss_profile_settings s
                                         WHERE UPPER(s.area) = 'fixture'
                                           AND UPPER(s.key) = 'fixture'
                                         LIMIT 1), ''), 'fixture')
WHERE a.__id = @__id

-- fixture postgresql-519a2ad03cf441c18e93
select 
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "**FixtureVariable1**" s
where not exists (
  select 1
  from "**FixtureVariable2**" m
  where m.inventory_id = s.sku
    and m.__is_enabled is true
)

-- fixture postgresql-51d726f001654bf4dea9
SELECT SPLIT_PART(l.company_id, '/', 5)  AS company_id,
      l.company_ext_id                  AS company_no,
      l.company_name,
      SPLIT_PART(l.location_id, '/', 5) AS location_id,
      l.location_ext_id                 AS location_code,
      l.location_name                   AS location_name,
      l.shipping_address_province       AS shipping_state,
      l.shipping_address_country_code   AS shipping_country,
      c.phone,
      c.email,
      ARRAY_TO_STRING(
          ARRAY [
            CASE WHEN l.company_ext_id IS NULL THEN 'fixture' END,
            CASE WHEN l.location_ext_id IS NULL THEN 'fixture' END,
            CASE WHEN l.billing_address_phone IS NULL THEN 'fixture' END,
            CASE WHEN l.shipping_address_phone IS NULL THEN 'fixture' END,
            CASE WHEN l.location_phone IS NULL THEN 'fixture' END,
            CASE WHEN c.phone IS NULL THEN 'fixture' END,
            CASE WHEN c.email IS NULL THEN 'fixture' END
            ],
          CONCAT(CHR(13), CHR(10))
      )                                 AS issues
FROM __hss_shopify_company_locations l
      LEFT JOIN __hss_shopify_customers c
                ON c.bc_customer_number = l.company_ext_id
WHERE (l.billing_address_phone IS NULL
  OR l.shipping_address_phone IS NULL
  OR l.location_phone IS NULL)
  AND l.__id > UUID(@__id)
  AND (l.__status & 2) = 0
ORDER BY l.__id
LIMIT @__limit

-- fixture postgresql-523be9f612ae233f46d0
select
  s.__id as __from_id,
  v.__id,
  v.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" v on v.sku = s.sku
left join "**FixtureVariable3**" p on p.id = v.product_id
where p.__status & 2 = 0

-- fixture postgresql-52c05a4c650b29a27644
select p.record_date
from __hss_syteline_customers p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-52e44e31c3806948f77e
SELECT o.order_name                                   AS order_document_name,
       o.currency                                     AS order_currency,
       o.presentment_currency                         AS order_presentment_currency,
       NULLIF(o.total_price, '')::numeric             AS order_document_total,
       NULLIF(o.total_price, '')::numeric             AS order_rate_shop,
       NULLIF(o.total_price_presentment, '')::numeric AS order_rate_presentment,
       p.paid                                         AS order_paid,
       p.paid_presentment                             AS order_paid_presentment,
       p.transactions                                 AS order_paid_transactions
FROM __hss_shopify_sales_order_transactions t
      JOIN __hss_shopify_sales_order o ON o.order_id = t.order_id
      LEFT JOIN LATERAL (
        SELECT SUM(NULLIF(x.amount, '')::numeric)             AS paid,
               SUM(NULLIF(x.presentment_amount, '')::numeric) AS paid_presentment,
               string_agg('fixture' || COALESCE(x.gateway, '') || 'fixture' || COALESCE(x.amount, '') || 'fixture'
                            || COALESCE(x.presentment_amount, '') || 'fixture', E'fixture' ORDER BY x.processed_at) AS transactions
        FROM __hss_shopify_sales_order_transactions x
        WHERE x.order_id = t.order_id AND lower(x.kind) = 'fixture' AND (x.status IS NULL OR x.status = '' OR lower(x.status) = 'fixture')
      ) p ON true
WHERE t.__id = @__id

-- fixture postgresql-52f45ef8b6590594705c
SELECT v.acumatica_order_type AS order_type
FROM **FixtureVariable1** v
ORDER BY v.priority::numeric DESC
LIMIT 1

-- fixture postgresql-53051e69a4d450d72798
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_invoicing_sales_orders" s
left join "__hss_shopify_sales_order" o on o.order_id = s.order_id
left join "__hss_acu_sales_invoices" t on t.customer_order = o.__destination_id
where lower(t.status) = 'fixture'

-- fixture postgresql-5341d1bdb7a28aa41857
select 
  s.__id as __from_id,
  t.__id,
  t.sku as __destination_id,
  t.id  as magento_product_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.itemid

-- fixture postgresql-5360edb352a9f2c23a47
SELECT UPPER(c.item_status) AS item_status
FROM **FixtureVariable1** c
WHERE c.parent_id = @inventory_id::text

-- fixture postgresql-5361a231ba700cc70081
select __status & 1  as changed,
       __status & 2  as removed,
       __status & 4  as ignored,
       __status & 32 as dependency_error,
       __is_valid,
       count(*)
from "<task table>"
group by 1,2,3,4,5
order by 6 desc;

-- fixture postgresql-53ae457d783d524a372a
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS contact_default_date
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-e388f88c2f1d96a0d48f
select 
  p.sku || '_' || c.name  AS  id,
  p.sku                   AS  sku,
  p.__status              AS  __status,
  @product_id             AS  product_id,
  c.id                    AS  channel_id,
  p.description           AS  product_title,
  c.name                  AS  channel_name,
  p.web_item              AS  on_web
from hss_cust12_full_product p,hss_shopify_channels c 
where p.sku = @sku

-- fixture postgresql-54431c8be27554bf52be
SELECT v.__id         as hss_order_id,
    v.__pushed_notes  as hss_pushed_notes,
    v.__status        as hss_status,
    v.__is_valid      as hss_item_valid
FROM **FixtureVariable1** v
where v.id = @order_id

-- fixture postgresql-54c35faab6cb26c99b82
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_stock_items p
order by p.last_modified::timestamptz desc
limit 1;

-- fixture postgresql-54e8274d98da6bb49aa2
select value as ship_via
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-54f0d414e20a499ecd57
SELECT CASE
        WHEN o.source_name = 'fixture' THEN 'fixture' || REPLACE(order_name, 'fixture', 'fixture')
        ELSE REPLACE(order_name, 'fixture', 'fixture') END                            AS order_nbr,
      CASE
        WHEN COALESCE(o.shipping_address_country_code, 'fixture') = 'fixture' THEN 'fixture'
        ELSE 'fixture'
        END                                                                AS customer_tax_zone,
      CASE
        WHEN o.source_name = 'fixture' THEN 'fixture'
        WHEN c.__destination_id != '{}' THEN c.__destination_id END AS customer_id,
      COALESCE(c.note, '')                                                 AS customer_note
FROM **FixtureVariable1** o
      -- fixture
      -- fixture
      -- fixture
      -- fixture
      -- fixture
      LEFT JOIN LATERAL (
        SELECT cc.__destination_id, cc.note
        FROM **FixtureVariable2** cc
        WHERE cc.customer_id = o.customer_id
        ORDER BY (cc.__destination_id IS NOT NULL AND cc.__destination_id != '{}') DESC NULLS LAST,
                 -- fixture
                 -- fixture
                 NULLIF(cc.updated_at, '')::timestamptz DESC NULLS LAST,
                 cc.__updated_at DESC NULLS LAST, -- fixture
                 cc.__id
        LIMIT 1
      ) c ON TRUE
WHERE o.__id = @__id

-- fixture postgresql-550d1b6b749de0990824
SELECT s.__id AS __from_id,
      CASE
        WHEN s.total_tax::numeric::float > 0.00 THEN t.__id
        WHEN s.total_tax::numeric::float = 0.00 THEN s.__id
        END  AS __id,
      CASE
        WHEN s.total_tax::numeric::float > 0.00 THEN t.__id
        WHEN s.total_tax::numeric::float = 0.00 THEN s.__id
        END  AS __destination_id
FROM __hss_shopify_sales_order s
      FULL OUTER JOIN __hss_shopify_sales_order_tax t 
                ON t.order_id = s.order_id

-- fixture postgresql-551cd263ff748ab646e1
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_dataforma_contacts" s
left join "__hss_dataforma_companies" t on t.id = s.company_id

-- fixture postgresql-555b764876807770cc01
SELECT value AS company_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS warehouse_filter
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-55a05e2aa5b46643e177
select
  o.__id as __from_id,
  p.__id,
  p.__source_id,
  p.__destination_id,
  o.created_at
from __hss_shopify_maileg_sales_orders_fulfilled o
left join __hss_shopify_maileg_sales_orders p on o.order_id = p.order_id
where (split_part(o.created_at, 'fixture', 1)) > '2000-01-01'

-- fixture postgresql-55b9fea00cf827ffcd89
select f.__id as __from_id,
  f.__id,
  m.item_id as __destination_id
  from "__hss_netsuite_itemfulfillment" f
  left join "__hss_netsuite_itemfulfillmentline"  l on f.id = l."transaction" 
  left join "__hss_netsuite_item" i on l.item = i.id 
  left join "__hss_magento_salesorder" o on f.previousdoc = o."__destination_id" 
  left join "__hss_magento_sales_order_line_item" m on position(i.itemid in m.item_sku) > 0 and o.id = m.order_id 
  group by m.item_id, m.item_sku, f.__id

-- fixture postgresql-55dbd744ae4ee4cc54c2
SELECT sta.customer_no,
      sta.type,
      CASE
        WHEN COALESCE(sta.address, sta.address2) IN (SELECT COALESCE(address, address2)
                                                      FROM __hss_bc_customer_addresses
                                                      WHERE type = 'fixture'
                                                        AND customer_no = @customer_no)
          THEN CONCAT('fixture', a.customer_no)
        ELSE
          CASE
            WHEN COALESCE(sta.address, sta.address2) IN (SELECT COALESCE(address, address2)
                                                          FROM __hss_bc_customer_ship_to_addresses
                                                          WHERE COALESCE(address, address2) IS NOT NULL
                                                            AND customer_no = @customer_no
                                                          GROUP BY customer_no, COALESCE(address, address2)
                                                          HAVING COUNT(*) > 1)
              THEN CASE
                      WHEN COALESCE(sta.address, sta.address2) LIKE '%' || sta.customer_no || '%'
                        THEN REPLACE(sta.code, ' ', '_')
                      ELSE CONCAT('fixture', sta.customer_no)
              END
            ELSE REPLACE(sta.code, ' ', '_')
            END
        END                             AS code,
      sta.name,
      LOWER(c.email)                    AS email,
      c.active,
      CONCAT(sta.address, sta.address2) AS shipping_address,
      sta.zip_code                      AS shipping_zip,
      sta.city                          AS shipping_city,
      sta.county                        AS shipping_county,
      sta.country                       AS shipping_country,
      CONCAT(a.address, a.address2)     AS billing_address,
      a.zip_code                        AS billing_zip,
      a.city                            AS billing_city,
      a.county                          AS billing_county,
      a.country                         AS billing_country,
      t.name                            AS payment_term_title,
      t.id                              AS payment_term_id,
      CASE
        WHEN c.customer_bc_no IN (SELECT customer_no FROM exclude_sync_customers)
          THEN '1'
        ELSE '1'
        END                             AS excluded
FROM __hss_bc_customer_ship_to_addresses sta
      LEFT JOIN __hss_bc_customer_addresses a
                ON sta.customer_no = a.customer_no
                  AND a.type = 'fixture'
      LEFT JOIN __hss_shopify_payment_terms t
                ON t.name = 'fixture'
      LEFT JOIN __hss_bc_customers c
                ON c.customer_bc_no = a.customer_no
WHERE sta.customer_no = @customer_no
  AND sta.code = @code

-- fixture postgresql-ba812e4454139eea0af6
SELECT
    o.__id as __from_id,
    p.__id AS __id ,
    p.__source_id AS __source_id ,
    p.__destination_id AS  __destination_id,
    q.product_id as product_id,
    p.name AS name ,
    p.sku AS sku ,
    p.price AS price ,
    q.qty
FROM hss_shopify_sales_order o
LEFT JOIN (
    SELECT
        s.order_id,
        s.product_id,
        SUM(s.quantity::DECIMAL) AS qty
    FROM (
        SELECT 
            l.order_id AS order_id,
            COALESCE(p2.id,p1.id) AS product_id,
            l.quantity
        FROM hss_shopify_so_line_item l
        LEFT JOIN hss_cust12_full_product p1 ON l.product_id = p1.__destination_id
        LEFT JOIN hss_cust12_part_product p2 ON l.product_id = p2.__destination_id
    ) s
    GROUP by s.product_id,s.order_id) q ON q.order_id = o.id AND q.product_id IS NOT NULL
LEFT JOIN (
    SELECT 
        __id,
        __source_id,
        __destination_id,
        id,
        name,
        sku,
        CASE WHEN sale_price::decimal > 0 THEN sale_price ELSE PRICE END AS price
    FROM hss_cust12_full_product
) p ON p.id = q.product_id
WHERE p.__id IS NOT NULL
UNION ALL
SELECT
    o1.__id as __from_id,
    '10000000-0000-0000-0000-100000000000' AS __id,
    '1' AS __source_id,
    '1' as __destination_id,
    '1' AS product_id,
    'fixture' AS name,
    'fixture' AS sku,
    l1.price,
    l1.quantity::decimal as qty
FROM hss_shopify_sales_order o1
INNER JOIN hss_shopify_so_line_item l1 on o1.id = l1.order_id AND l1.product_id IS NULL

-- fixture postgresql-5648a6fd65e1440649c5
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_shopify_sales_order" s
left join "__hss_shopify_sales_order_header" t on t.order_id = s.order_id

-- fixture postgresql-565b5844835a5b92b465
SELECT 
  s.id	as salesrep_id,
  s.email 	as salesrep_email
FROM "**FixtureVariable1**" c
join "**FixtureVariable2**" s on LOWER(c.dealer_email) = LOWER(s.email) 
where c.__id = @__id

-- fixture postgresql-567873d3f865cbcd07c5
SELECT to_char(to_timestamp(max(__created_at) / 1000) AT TIME ZONE 'fixture', 'fixture') AS last_invoice,
       (SELECT count(*)
        FROM generate_series((to_timestamp(max(__created_at) / 1000) AT TIME ZONE 'fixture')::date + 1,
                             (now() AT TIME ZONE 'fixture')::date - 1, interval 'fixture') d
        WHERE extract(isodow FROM d) < 6) AS idle_days
FROM **FixtureVariable1**
HAVING max(__created_at) IS NOT NULL

-- fixture postgresql-56c5d6ca5960d82a70ee
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
      on t.customer_no = s.customer_no
        and t.__destination_id is not null 
        and t.__destination_id != '{}'
        and t.__destination_id != '{}'

-- fixture postgresql-56ea28e1de1d692d1f5c
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN p.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_coli_quantity_mapping s
      LEFT JOIN __hss_bc_product b ON b.item_no = s.sku
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-56f36277d11127328ca4
select created_at, updated_at
from __hsr_products_not_synced
order by created_at desc, updated_at desc
limit 1

-- fixture postgresql-57051f5a92d248e58d49
(SELECT p.id FROM "__hss_shopify_product" p
 WHERE p.status = 'fixture' AND (p.__status & 2) <> 2)

-- fixture postgresql-57b4d3becc6f70b5c7a4
SELECT COUNT(*)::int AS total,
       string_agg(line, E'fixture' ORDER BY rn) FILTER (WHERE rn <= '{{ fixture_value }}'::int) AS lines
FROM (
  SELECT '- ' || a.order_name AS line,
         row_number() OVER (ORDER BY a.order_name) AS rn
  FROM **FixtureVariable1** a
  WHERE (a.__status & 2) = 0
    AND a.__last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                          FROM **FixtureVariable2**)
    AND NOT EXISTS (SELECT 1
                    FROM **FixtureVariable3** s
                    WHERE s.order_name = a.order_name
                      AND s.__destination_id IS NULL
                      AND (s.__status & (2|4)) = 0
                      AND s.created_at::timestamptz >= now() - make_interval(days => '{{ fixture_value }}'::int))
) t

-- fixture postgresql-57ba252bcfea3caec8d8
select value as starting_point
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-57f0dfc74382439759c6
select to_char(to_timestamp(p.updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_spf_inventory_items p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-58035e3ec4552e98617c
SELECT item_no
FROM __hss_audit_available_inventory_mismatch
WHERE __last_seen >= (SELECT COALESCE(MAX(CASE WHEN comment LIKE 'fixture' THEN collected_timestamp::bigint END),
                                      MAX(collected_timestamp::bigint),
                                      (EXTRACT(EPOCH FROM now()) * 1000)::bigint) - 100000
                      FROM __hss_audit_available_inventory_mismatch_summary)
ORDER BY item_no;

-- fixture postgresql-580d1cf1f52c89427b99
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS invoice_page_size
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_from_date
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-5834c80730f528dc6599
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acu_spf_stock_items p
order by p.last_modified::timestamptz desc
limit 1;

-- fixture postgresql-5836adb56f05741169f8
select v.__id as __from_id,
  l.__id,
  p.__source_id,
  p.__destination_id,
  l.item_id,
  l.shipment_id,
  l.item_name,
  l.item_price,
  l.item_product_id,
  l.item_weight,
  l.item_qty,
  l.item_sku,
  l.item_order_item_id
from __hss_magento_shipments v
left join "__hss_magento_shipment_lines" l.shipment_id = v.id
left join "__hss_acumatica_to_magento_product" p.sku = l.item_sku
where v.__id = @__id
order by v.__id, i.__id

-- fixture postgresql-587b477aeb884c3d971f
SELECT MAX(value) AS alert_after
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture'
  AND UPPER(key) = 'fixture';

-- fixture postgresql-590e70852d4d79c3f1d2
select to_char(to_timestamp(p.updated_at, 'fixture') - interval 'fixture', 'fixture') as updated_at
from __hss_shopify_customers p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-5974dd04a07836217489
select to_char(to_timestamp(p.updated_at, 'fixture') - interval 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**" p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-59a2bd47874bac440993
select 
  s.__id as __from_id,
  t.__id,
  case
    when ((nullif(t.cancelled_at, '')::timestamptz at time zone 'fixture') + z.utc_offset)::date
         is distinct from ((nullif(t.created_at, '')::timestamptz at time zone 'fixture') + z.utc_offset)::date
    then coalesce(nullif(t.__destination_id, ''), t.order_id::text)
  end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id
cross join lateral (
  select coalesce(max(v.value) filter (where v.value ~ 'fixture'), 'fixture')::interval as utc_offset
  from "**FixtureVariable3**" v
  where upper(v.area) = 'fixture' and upper(v.key) = 'fixture'
) z

-- fixture postgresql-59efc714641b6e53828c
SELECT cm.country_code AS country_code
FROM __hss_reference_country_mappings cm
WHERE UPPER(cm.country_of_mfg) = UPPER(@country_of_mfg::text)

-- fixture postgresql-59f26555b3e1856dd27f
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS payment_default_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-5a1dfb5f5b2a0c4653b0
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_product_data_discrepancies"
order by __updated_at desc
limit 1;

-- fixture postgresql-5a2a5760263fe87ebd06
SELECT to_char(last_modified_date_time::timestamptz - interval 'fixture', 'fixture') as last_modified_date_time FROM **FixtureVariable1**   ORDER BY last_modified_date_time::timestamptz DESC LIMIT 1

-- fixture postgresql-5a88e93622de210b5ba1
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_canceled_sales_orders p
order by p.last_modified desc
limit 1;

-- fixture postgresql-5b2a20ed5daaa9a045b3
select 
  s.__id as __from_id,
  s.__id,
  s.item_no as __destination_id
from "**FixtureVariable1**" s
where s.item_no not in (select item_no from "**FixtureVariable2**" where __status & 2 = 0)

-- fixture postgresql-5b359f36d61a56eefc01
SELECT k.cache_value AS file_id, i.posting_date, i.invoice_no
FROM __hss_ms_bc_sales_invoice_header i
JOIN __hx_item_cached k
      ON k.object_id = '{}'::uuid
      AND k.cache_key = 'fixture'
      AND k.source_hashed_keys = '{}' || array_to_string(ARRAY(
            SELECT get_byte(i.__hashed_keys, n)
            FROM generate_series(0, length(i.__hashed_keys) - 1) n), ', ') || ']'
WHERE i.bill_to_customer_no = @company_ext_id::text
  AND k.cache_value LIKE 'fixture'

-- fixture postgresql-5b4c245f3dca70693b2a
SELECT c.email,
      c.default_address_name AS customer_name,
      CASE 
        WHEN sc.magento_customer_id IS NOT NULL AND sc.magento_customer_id NOT LIKE 'fixture' 
        THEN sc.magento_customer_id
          ELSE ''
      END AS magento_customer_id,
      COALESCE(
          (COALESCE(c.shipping_address_zip, c.default_address_zip, '1') ~ v1.postal_code_validation_regexp AND
            COALESCE(c.billing_address_zip, c.default_address_zip, '1') ~ v2.postal_code_validation_regexp)::text,
          'fixture'
      ) AS is_valid_postcode
FROM **FixtureVariable1** c
LEFT JOIN **FixtureVariable2** sc
      ON c.customer_id = sc.id
LEFT JOIN **FixtureVariable3** v1
      ON COALESCE(c.shipping_address_country_code, c.default_address_country_code) = v1.country_id
LEFT JOIN **FixtureVariable3** v2
      ON COALESCE(c.billing_address_country_code, c.default_address_country_code) = v2.country_id
WHERE c.__id = @__id

-- fixture postgresql-5b596a1a4177409c2d34
SELECT 
  COALESCE(s.order_id, '') as order_id, 
  COALESCE(s.order_admin_gid, '') as order_admin_gid,
  CASE
    WHEN s.order_id IS NULL THEN ''
    WHEN COALESCE(s.note, '') != '' THEN
      CASE
        WHEN s.note NOT LIKE 'fixture' THEN
          'fixture' || @invoice_no || E'fixture' || s.note
        ELSE s.note
      END
    ELSE 'fixture' || @invoice_no
  END as notes,
  COALESCE(@package_tracking_no, '') as tracking_number
FROM (SELECT 1) dummy
LEFT JOIN __hss_shopify_sales_order s 
  ON s.__destination_id = @order_no

-- fixture postgresql-5b867c78e053b9ab3ea2
SELECT s.__id AS __from_id,
      s.__id,
      p.__destination_id
FROM **FixtureVariable1** s
      LEFT JOIN **FixtureVariable2** p
                ON s.item_no = p.sku

-- fixture postgresql-5ba13ad28daf752bd266
with m as (
    select s.__id as row_id,
           s.sku,
           s.upc,
           s.description,
           CASE WHEN COALESCE(NULLIF(regexp_replace(s.ats, '{}', '', 'fixture'), ''), '1')::numeric <= 2
                THEN 0
                ELSE regexp_replace(s.ats, '{}', '', 'fixture')::numeric END as expected,
           i.sku as shopify_sku,
           i.quantity as shopify_quantity,
           i.inventory_item_id
    from **FixtureVariable1** s
    left join **FixtureVariable2** w
        on upper(w.warehouse_code) = 'fixture'
       and (w.__status & 6) = 0
    left join **FixtureVariable3** i
        on s.sku = i.sku
        or s.upc = i.sku
    where i.quantity::numeric != CASE WHEN COALESCE(NULLIF(regexp_replace(s.ats, '{}', '', 'fixture'), ''), '1')::numeric <= 2
                                      THEN 0
                                      ELSE regexp_replace(s.ats, '{}', '', 'fixture')::numeric END
      and i.location_id = w.shopify_warehouse_id
      and i.quantity_name = 'fixture'
      and (s.__status & 2) = 0
      and (i.__status & 2) = 0
),
r as (
    select m.row_id, m.sku, m.upc, m.description, m.expected,
           string_agg(m.shopify_quantity || 'fixture' || m.shopify_sku || 'fixture' || coalesce(v.product_title, 'fixture') || ')', '; '
                      order by m.shopify_sku, m.inventory_item_id) as shopify
    from m
    left join lateral (
        select v.product_title
        from **FixtureVariable4** v
        where v.inventory_item_id = 'fixture' || m.inventory_item_id
          and (v.__status & 2) = 0
        limit 1
    ) v on true
    group by m.row_id, m.sku, m.upc, m.description, m.expected
),
l as (
    select row_number() over (order by r.sku, r.upc) as n,
           left('fixture' || r.sku || 'fixture' || coalesce(r.upc, '') || 'fixture' || left(coalesce(r.description, ''), 80)
                || 'fixture' || r.expected || 'fixture' || r.shopify
                || coalesce('fixture' || to_char(to_timestamp(nullif(t.last_log_executed_at, 0) / 1000) at time zone 'fixture', 'fixture'), ''),
                300) as line
    from r
    left join __hx_items_history_tracking t
        on t.item_id = r.row_id
       and t.object_id = '**FixtureVariable5**'
)
select (select count(1) from m) as total,
       count(1) as row_count,
       coalesce(string_agg(l.line, E'fixture' order by l.n) filter (where l.n <= 50), '') as lines
from l;

-- fixture postgresql-5bcbbac250952d89de6a
select to_char(to_timestamp(p.contact_updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.contact_updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-5c89707f5432ebec1ff9
select v.__id as __from_id, 
  v.__id,
  m.id as __destination_id,
  case when v.country is null then 'fixture' else v.country end as syteline_country_name,
  v.state as syteline_region_code,
  m.country_id AS magento_country_code,
  m.code as magento_region_code,
  m.name AS magento_region_name,
  m.id AS magento_region_id
from "__hss_addresses" v

inner join __hss_magento_regions m on m.code = v.state

-- fixture postgresql-5da9ea1805f21b1d39cd
select
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.inventory_id
where exists (
  select 1
  from "**FixtureVariable3**" r
  where r.id = t.product_id and r.__status & 2 = 0
)

-- fixture postgresql-5dbb626b116628783d09
SELECT s.id                                    AS publication_id,
       s.name                                  AS name,
       (SELECT STRING_AGG(m.acumatica_attribute_value, ',')
        FROM **FixtureVariable1** m
        WHERE m.__is_enabled = TRUE
          AND m.shopify_publication_id = s.id) AS attribute_values
FROM **FixtureVariable2** s

-- fixture postgresql-5dcb14a538bceef2de5d
SELECT shopify_catalog_id AS default_catalog_id
FROM **FixtureVariable1**
WHERE bc_sales_code = 'fixture'
LIMIT 1;

-- fixture postgresql-5dcd4a804eeff796b287
select count(1) as total
from **FixtureVariable1** s
left join **FixtureVariable2** m
    on s.warehouse = m.acumatica_warehouse_code
left join **FixtureVariable3** i
    on s.inventory_id = i.sku
    and m.shopify_warehouse_id = i.location_id
    and i.quantity_name = 'fixture'
where coalesce(nullif(i.quantity, ''), '1')::numeric
    != coalesce(nullif(s.qty_available, ''), '1')::numeric
  and (s.__status & 2) = 0
  and (i.__status & 2) = 0;

-- fixture postgresql-5ddc8f4e4a960b88f3fa
select value as mapping_sheet_id
from __hss_profile_settings
where upper(area) = 'fixture' and upper(key) = 'fixture';
select value as mapping_table_name
from __hss_profile_settings
where upper(area) = 'fixture' and upper(key) = 'fixture';

-- fixture postgresql-5df07f1111fc67adc5ed
WITH OrderShipments AS (
  SELECT DISTINCT
    sl.order_type,
    sl.order_nbr,
    sl.shipment_nbr
  FROM "__hss_acumatica_so_ship_line" sl
  WHERE NULLIF(sl.order_type, '') IS NOT NULL
    AND NULLIF(sl.order_nbr, '') IS NOT NULL
    AND NULLIF(sl.shipment_nbr, '') IS NOT NULL
)
SELECT
  os.order_type,
  os.order_nbr,
  CAST(COUNT(DISTINCT os.shipment_nbr) AS VARCHAR) AS shipment_count,
  CAST(
    COUNT(DISTINCT CASE
      WHEN UPPER(sh.status) = 'fixture'
      AND UPPER(ar.doc_type) = 'fixture'
      AND UPPER(ar.status) = 'fixture'
      THEN ar.ref_nbr
    END)
    AS VARCHAR
  ) AS closed_invoice_count
FROM OrderShipments os
LEFT JOIN "__hss_acumatica_so_shipment" sh
  ON sh.shipment_nbr = os.shipment_nbr
LEFT JOIN "__hss_acumatica_ar_tran" t
  ON t.shipment_nbr = os.shipment_nbr
LEFT JOIN "__hss_acumatica_ar_register" ar
  ON ar.ref_nbr = t.reference_nbr
  AND ar.doc_type = t.tran_type
GROUP BY
  os.order_type,
  os.order_nbr

-- fixture postgresql-5e04827016f86ab3b659
SELECT c.customer_id as customer_id
FROM __hss_spf_acu_sales_order_details v
LEFT JOIN __hss_acu_customer_primary_contacts c
      ON LOWER(c.email) = LOWER(v.email)
WHERE v.order_name = @order_name

-- fixture postgresql-5e187155cc6afe35ffb4
SELECT TO_CHAR(TO_TIMESTAMP(last_datetime_modified, 'fixture') - INTERVAL 'fixture', 'fixture') AS last_datetime_modified
FROM __hss_bc_product_sales_prices
WHERE last_datetime_modified IS NOT NULL
ORDER BY TO_TIMESTAMP(last_datetime_modified, 'fixture') DESC
LIMIT 1;

-- fixture postgresql-5e3529a30ee630ccd5f5
select
  s.__id as __from_id,
  case
    when nullif(trim(s.company_external_id), '') is not null then s.__id
    else c.__id
  end as __id,
  case
    when nullif(trim(s.company_external_id), '') is not null then s.__id::text
    else c.__id::text
  end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" c
  on upper(trim(c.country_code)) = nullif(upper(trim(s.shipping_address_country)), '') and c.__status & 2 = 0

-- fixture postgresql-5e5e0382f486c6680937
SELECT DISTINCT ON (r.task_id)
    r.task_id,
    quote_literal(r.task_name) AS task_name_literal,
    quote_ident(r.table_name) AS table_ident,
    r.min_minutes::int AS min_minutes
FROM __hss_incidents_rules r
WHERE r.signal = 'fixture' AND r.__status & 2 = 0
  AND r.task_id ~* 'fixture'
  AND to_regclass(r.table_name) IS NOT NULL
ORDER BY r.task_id, r.priority::int;

-- fixture postgresql-5e7fdea0e02f24c59da7
SELECT COALESCE(
          (COALESCE(o.shipping_address_zip, '1') ~ v1.postal_code_validation_regexp AND
            COALESCE(o.billing_address_zip, '1') ~ v2.postal_code_validation_regexp)::text,
          'fixture'
      ) AS is_valid_postcode
FROM __hss_spf_acu_sales_order_details o
      LEFT JOIN __hss_acu_country_validations v1
                ON COALESCE(o.shipping_address_country_code, 'fixture') = v1.country_id
      LEFT JOIN __hss_acu_country_validations v2
                ON COALESCE(o.billing_address_country_code, 'fixture') = v2.country_id
WHERE o.__id = @__id

-- fixture postgresql-5ec09165d92cd9fa8e92
select 
  s.__id as __from_id,
  t.__id,
  case when i.item_no is not null then i.__id end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id and (t.__status & 2) = 0
left join "**FixtureVariable3**" i on i.item_no = t.sku

-- fixture postgresql-cb570eb340f4a5f7e456
DELETE FROM hss_cust12_category WHERE parent_name = 'fixture';
SELECT 1 AS result

-- fixture postgresql-5f3fc3306ed731ca2f51
SELECT CASE
        WHEN o.source_name = 'fixture' THEN 'fixture'
        ELSE c.__destination_id END AS customer_nbr
FROM __hss_shopify_sales_order_transactions t
      LEFT JOIN __hss_shopify_sales_order o
                ON o.order_id = t.order_id
      LEFT JOIN LATERAL (
        SELECT cc.__destination_id
        FROM __hss_shopify_sales_order_customers cc
        WHERE cc.customer_id = o.customer_id
        ORDER BY (cc.__destination_id IS NOT NULL AND cc.__destination_id != '{}') DESC NULLS LAST,
                 NULLIF(cc.updated_at, '')::timestamptz DESC NULLS LAST,
                 cc.__updated_at DESC NULLS LAST,
                 cc.__id
        LIMIT 1
      ) c ON TRUE
WHERE t.__id = @__id

-- fixture postgresql-5f5594903b459bd8154b
(SELECT v.barcode FROM "__hss_shopify_productvariant" v
 WHERE v.barcode <> '' AND (v.__status & 2) <> 2)

-- fixture postgresql-5f884f635fb8291b2024
SELECT COALESCE(t.pre_tax_amount::numeric, (o.total_price::numeric - o.total_tax::numeric)) AS taxable_amount,
      t.amount::numeric                                                                    AS tax_amount,
      CASE
        WHEN COALESCE(o.shipping_address_country_code, o.billing_address_country_code) = 'fixture'
          THEN t.title
        ELSE 'fixture' END                                                               AS tax_id,
      t.rate::numeric * 100                                                                AS tax_rate
FROM **FixtureVariable1** t
      LEFT JOIN **FixtureVariable2** o ON t.order_id = o.order_id
WHERE EXISTS (SELECT 1
              FROM **FixtureVariable2** c
              WHERE c.order_id = t.order_id
                AND c.__id = @__id)

-- fixture postgresql-5fa60c572847bad200bf
SELECT m.sku           as sku,
      sp.title        as shopify_product_title,
      m.tags          as bc_product_tags,
      sp.tags         as shopify_product_tags,
      m.type          as bc_product_type,
      sp.product_type as shopify_product_type,
      ARRAY_TO_STRING(
          ARRAY [
            CASE WHEN m.tags != sp.tags THEN 'fixture' END,
            CASE WHEN m.type != sp.product_type THEN 'fixture' END
            ],
          CONCAT(CHR(13), CHR(10))
      )               as issues
FROM __hss_shopify_products sp
      LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
      LEFT JOIN __hss_bizcentral_shopify_product_mapping m ON spv.sku = m.sku
WHERE (m.tags != sp.tags
  OR m.type != sp.product_type)
  AND sp.__status & 2 = 0
  AND sp.__id > UUID(@__id)

-- fixture postgresql-5fadd526cccdacee87a6
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_shopify_customers p
order by p.updated_at desc
limit 1;

-- fixture postgresql-5fd8d559931dcd5a4e0b
select to_char(to_timestamp(p.updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-601b60a2f89156088ff0
SELECT c.terms as payment_term
FROM __hss_acu_customers c
WHERE c.customer_id = @customer_id

-- fixture postgresql-605d8b5e4e59d8463551
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

UPDATE __hss_ms_bc_item_stock
SET inventory = CASE WHEN inventory IS NULL OR inventory = '' THEN '1'
                     ELSE greatest(round(replace(inventory, ',', '')::numeric), 0)::text END
WHERE inventory IS NULL OR inventory !~ 'fixture';

UPDATE __hss_ms_bc_item_stock
SET available_inventory = CASE WHEN available_inventory IS NULL OR available_inventory = '' THEN '1'
                               ELSE greatest(round(replace(available_inventory, ',', '')::numeric), 0)::text END
WHERE available_inventory IS NULL OR available_inventory !~ 'fixture';

UPDATE __hss_ms_bc_item_stock
SET available_inventory_on_location = CASE WHEN available_inventory_on_location IS NULL OR available_inventory_on_location = '' THEN '1'
                                           ELSE greatest(round(replace(available_inventory_on_location, ',', '')::numeric), 0)::text END
WHERE available_inventory_on_location IS NULL OR available_inventory_on_location !~ 'fixture';

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_name = 'fixture' AND column_name = 'fixture') THEN
    UPDATE __hss_ms_bc_item_stock
    SET inventory_b2c = CASE WHEN inventory_b2c IS NULL OR inventory_b2c = '' THEN '1'
                             ELSE greatest(round(replace(inventory_b2c, ',', '')::numeric), 0)::text END
    WHERE inventory_b2c IS NULL OR inventory_b2c !~ 'fixture';

    UPDATE __hss_ms_bc_item_stock
    SET available_inventory_b2c = CASE WHEN available_inventory_b2c IS NULL OR available_inventory_b2c = '' THEN '1'
                                       ELSE greatest(round(replace(available_inventory_b2c, ',', '')::numeric), 0)::text END
    WHERE available_inventory_b2c IS NULL OR available_inventory_b2c !~ 'fixture';
  END IF;
END $$;

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-60ae85fc646653617608
SELECT DISTINCT ON (r.task_id)
    r.task_id,
    quote_literal(r.task_name) AS task_name_literal,
    quote_ident(r.table_name) AS table_ident
FROM __hss_incidents_rules r
WHERE r.__status & 2 = 0
  AND r.task_id ~* 'fixture'
  AND to_regclass(r.table_name) IS NOT NULL
  AND EXISTS (SELECT 1 FROM __hx_items_queue_error q WHERE q.object_id = r.task_id::uuid)
ORDER BY r.task_id, r.priority::int;

-- fixture postgresql-60bcca9272c39589cd81
SELECT soc.__id AS item_id
FROM __hss_shopify_sales_order_customers soc
LEFT JOIN __hss_shopify_customers sc ON sc.id = soc.customer_id
CROSS JOIN (SELECT * FROM __hss_acumatica_customer_gi WHERE __id = @__id) gi
WHERE COALESCE(soc.__destination_id, '') NOT IN ('', '{}')
  AND soc.__destination_id <> gi.customer_id AND soc.__status & 2 = 0
  AND gi.created_by_id = (SELECT value FROM __hss_profile_settings
        WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture' LIMIT 1)
  AND CASE WHEN COALESCE(gi.magento_customer_id, '1') NOT IN ('', '1')
           THEN CASE WHEN sc.magento_customer_id NOT LIKE 'fixture'
                     THEN sc.magento_customer_id ELSE '' END = gi.magento_customer_id
           ELSE COALESCE(sc.magento_customer_id, '') = ''
                AND LOWER(soc.email) = LOWER(gi.email) END

-- fixture postgresql-60d8f426d7adb1dde8d7
SELECT c.customer_bc_no                                  AS customer_no,
      COALESCE(c.bill_to_customer_no, c.customer_bc_no) AS company_no,
      LOWER(c.email)                                    AS email,
      CASE
        WHEN c.bill_to_customer_no IS NOT NULL AND c.bill_to_customer_no != c.customer_bc_no
          THEN CONCAT('fixture', c.customer_bc_no)
        ELSE CONCAT('fixture', c.customer_bc_no)
        END                                             AS code,
      c.active
FROM __hss_bc_customers c
WHERE c.customer_bc_no = @customer_bc_no

-- fixture postgresql-610d3c77e0ffe78f64e7
SELECT CASE
        WHEN o.source_name = 'fixture' THEN 'fixture' || REPLACE(order_name, 'fixture', 'fixture')
        ELSE REPLACE(order_name, 'fixture', 'fixture') END                            AS order_nbr,
      COALESCE(
          (COALESCE(o.shipping_address_zip, '1') ~ v1.postal_code_validation_regexp AND
            COALESCE(o.billing_address_zip, '1') ~ v2.postal_code_validation_regexp)::text,
          'fixture'
      )                                                                    AS is_valid_postcode
FROM **FixtureVariable1** o
      LEFT JOIN **FixtureVariable2** v1
                ON COALESCE(o.shipping_address_country_code, 'fixture') = v1.country_id
      LEFT JOIN **FixtureVariable2** v2
                ON COALESCE(o.billing_address_country_code, 'fixture') = v2.country_id
WHERE o.__id = @__id

-- fixture postgresql-613fa5a0a63285b6b6e5
(SELECT 1
 FROM "**FixtureVariable1**" i
 WHERE i.customer_order = s.__destination_id
   AND (i.status <> 'fixture' OR COALESCE(NULLIF(i.balance, '')::numeric, 0) = 0)
 LIMIT 1)

-- fixture postgresql-6196868d144a87028ec1
select v.__id as __from_id,
  c.*
from __hss_magento_shipments v
left join __hss_magento_sales_orders o on o.id = v.order_id
left join "__hss_magento_sales_order_customers" c.increment_id = o.increment_id
where v.__id = @__id
order by v.__id, i.__id

-- fixture postgresql-61ab76d7e03ce9422eca
select p.updated_at
from __hss_magento_addresses p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-623f756b8ad3abab6ee2
select v.__id as __from_id, 
  p.*
from "__hss_magento_sales_order_items" v
left join "__hss_products" p on p."__destination_id" = v.item_product_id or p.item = v.item_sku

-- fixture postgresql-62481b9a19f436739dad
SELECT cca.__id       AS __from_id,
      cus.__id        AS __id,
      CASE
        WHEN cus.__destination_id IS NOT NULL AND cus.__destination_id != cus.__source_id
          THEN cus.__id
        END        AS __destination_id
FROM __hss_hexasync_shopify_company_customer_assignment cca
      LEFT JOIN __hss_hexasync_shopify_customers cus
                ON cca.company_no = cus.company_no

-- fixture postgresql-6248a3a30061b285b554
SELECT TRIM(BOTH 'fixture' FROM to_json(NOW())::varchar) AS start_time;
SELECT TRIM(BOTH 'fixture' FROM to_json(
  (date_trunc('fixture', now() at time zone 'fixture')
    + (COALESCE(NULLIF(MAX(value), ''), '1') || 'fixture')::interval)
  at time zone 'fixture'
)::varchar) AS tomorrow_0am_utc
FROM __hss_profile_settings
WHERE UPPER(area) = 'fixture'
AND UPPER(key) = 'fixture';
SELECT (
  EXTRACT(hour FROM (now() at time zone 'fixture')) >= s.window_start_hour_utc
  AND EXTRACT(hour FROM (now() at time zone 'fixture')) < s.window_start_hour_utc + s.window_length_hours
  AND NOW() > COALESCE(NULLIF(@next_full_pull::text, ''), s.epoch, '2000-01-01')::timestamptz
)::varchar AS can_full_pull
FROM (
  SELECT
    COALESCE(NULLIF(MAX(value) FILTER (WHERE UPPER(key) = 'fixture'), ''), '1')::numeric AS window_start_hour_utc,
    COALESCE(NULLIF(MAX(value) FILTER (WHERE UPPER(key) = 'fixture'), ''), '1')::numeric AS window_length_hours,
    NULLIF(MAX(value) FILTER (WHERE UPPER(key) = 'fixture'), '') AS epoch
  FROM __hss_profile_settings
  WHERE UPPER(area) = 'fixture'
) s;

-- fixture postgresql-62becb68303581bd3836
select
  s.__id as __from_id,
  case
    when c.code is null or r.__id is not null
      or not exists (select 1 from "__hss_ms_bc_country_regions" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)
  end as __id,
  case
    when c.code is null or r.__id is not null
      or not exists (select 1 from "__hss_ms_bc_country_regions" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)::text
  end as __destination_id
from "__hss_shopify_sales_order" s
cross join lateral (values
  (nullif(upper(trim(s.billing_address_country_code)), '')),
  (nullif(upper(trim(s.shipping_address_country_code)), ''))
) c(code)
left join "__hss_ms_bc_country_regions" r
  on upper(trim(r.code)) = c.code and r.__status & (2|4) = 0

-- fixture postgresql-62dfbcbb6966efd9ed92
SELECT @gateway || '/' || @payment_id AS last_trans_id,
      pm.acumatica_payment_method     AS payment_method,
      pm.acumatica_cash_account       AS cash_account,
      pm.acumatica_payment_type       AS payment_type
FROM **FixtureVariable1** pm
WHERE lower(@gateway) = lower(pm.shopify_payment_method)
  AND lower(@kind) = lower(pm.shopify_payment_kind)

-- fixture postgresql-632f2a1c8997db139eed
select v.__id as __from_id, 
  v.__id,
  i.item_sku as __destination_id ,
  o.id as order_id,
  o.increment_id, 
  o.grand_total,
  o.subtotal,
  i.item_sku , 
  i.item_price ,
  i.item_qty_ordered ,
  i.item_name ,
  i.item_id 
from "__hss_syteline_shipments" v left join "__hss_magento_sales_orders" o on o.increment_id = v.co_num  left join "__hss_magento_sales_order_items" i on i.increment_id = o.increment_id and i.item_sku = v.coi_item where v.__id = @__id order by v.__id offset 0 limit 1

-- fixture postgresql-63584dc7bdf171d7ce2c
SELECT COALESCE(n.itemid, m.sku)	AS sku,
  CASE
    WHEN n.itemid is not null THEN 'fixture'
    WHEN m.sku is not null THEN 'fixture'
    END AS issue
FROM "__hss_netsuite_item" n
FULL OUTER JOIN "__hss_magento_product" m ON n.itemid = m.sku 
WHERE n.itemid IS NULL OR m.sku IS NULL

-- fixture postgresql-6365a405ae0ef81fb157
SELECT v.payment_id as so_header_external_payment_reference
FROM **FixtureVariable1** v
WHERE v.order_id = @order_id
  AND LOWER(v.kind) = 'fixture'
  AND LOWER(v.status) = 'fixture'
ORDER BY created_at
LIMIT 1

-- fixture postgresql-637a0b8ddd9109e8c0fb
SELECT 
  a.__id AS __from_id,
  t.__id,
  s.id AS __destination_id
FROM "__hss_hexasync_shopify_company_catalog_assignment" a
LEFT JOIN "__hss_ms_bc_customers" c 
          ON a.company_ext_id = COALESCE(NULLIF(c.bill_to_customer_no, c.customer_no), c.customer_no)
LEFT JOIN "__hss_ms_bc_customer_addresses" t 
          ON c.customer_no = t.customer_no
LEFT JOIN "__hss_spf_company_locations" s 
          ON t."__destination_id" = s.id
WHERE t."__is_valid" is true

-- fixture postgresql-63bbf2dbf7353033b9a7
select p.record_date
from __hss_syteline_workcodes p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-63e73d5b40d7f30898e4
SELECT 
  v.item_no                                                             AS sku,
  v.available_inventory_b2c::numeric                                    AS quantity,
  w.shopify_location_id                                                 AS location_id
FROM __hss_ms_bc_item_stock v
LEFT JOIN schema_warehouse_mapping w 
      ON COALESCE(v.inventory_location_code, 'fixture') = w.bc_inventory_location_code
where v.__id = @__id

-- fixture postgresql-63fdb93a5f307ab63658
SELECT COALESCE(c.bill_to_customer_no, c.customer_bc_no) AS company_no,
      a.customer_no,
      CASE
        WHEN c.bill_to_customer_no IS NOT NULL AND c.bill_to_customer_no != c.customer_bc_no
          THEN CONCAT('fixture', c.customer_bc_no)
        ELSE CONCAT('fixture', c.customer_bc_no)
        END                                             AS code,
      sc.title                                          AS catalog_title,
      sc.catalog_id                                     AS catalog_id,
      c.active,
      c.blocked,
      c.customer_price_group
FROM __hss_bc_customer_addresses a
      LEFT JOIN __hss_bc_customers c
                ON c.customer_bc_no = a.customer_no
      LEFT JOIN schema_sales_code_mapping m
                ON m.bc_sales_code =
                    (CASE
                      WHEN c.active = '1' AND c.blocked = '1' AND c.customer_price_group IS NOT NULL
                        THEN c.customer_price_group
                      WHEN c.active = '1' OR c.blocked = '1' OR c.customer_price_group IS NULL
                        THEN 'fixture'
                      END)
      LEFT JOIN __hss_shopify_catalogs sc
                ON sc.catalog_id = m.shopify_catalog_id
WHERE m.bc_sales_code IS NOT NULL
  AND a.customer_no = @customer_bc_no

-- fixture postgresql-6476b79b08e919011ccc
SELECT 
  c.__destination_id as netsuite_company_id
FROM __hss_magento_customer_company v
LEFT JOIN __hss_magento_company c on v.company_id = c.id 
where v.__id = @__id

-- fixture postgresql-64bf725bdd8037a3dcf9
SELECT 
  msd.sku,
  msd.upc,
  msd.description,
  msd.ats
FROM
  "__hss_ms_office_365_dropship" msd 
LEFT JOIN "__hss_magento_products" mp ON msd.sku = mp.sku OR msd.upc = mp.sku
WHERE mp.sku is null
LIMIT @__limit

-- fixture postgresql-64eac24c441e899cbc52
SELECT 
    source AS shipping_source,
    shipping_code AS shipping_code
FROM __hss_spf_sales_order_shipping_lines
WHERE source IS NOT NULL 
    AND shipping_code IS NOT NULL 
    AND order_id = @order_id
ORDER BY shipping_line_id DESC NULLS LAST
LIMIT 1

-- fixture postgresql-65021a48d9e00e0b0088
select 
  s.__id as __from_id,
  s.__id,
  CASE
    WHEN s.isinactive = 'fixture' THEN s.__id
    WHEN s.isinactive = 'fixture' THEN 
        CASE 
            WHEN t.sku IS NOT NULL THEN s.__id
            ELSE NULL
        END 
    END as __destination_id
FROM "__hss_netsuite_item" s
LEFT JOIN "__hss_magento_product" t ON t.sku = s.itemid

-- fixture postgresql-6553857a96dfc745a161
select
  s.__id as __from_id,
  t.__id,
  case when i.item_no is not null then i.__id end as __destination_id
from "__hss_shopify_sales_order" s
left join "__hss_shopify_sales_order_line_items" t on t.order_id = s.order_id and (t.__status & 2) = 0
  and not exists (select 1 from "__hss_reference_order_sync_ignored_line_items" r where r.item_no = t.sku and r.__status & 2 = 0)
left join "__hss_ms_bc_items" i on i.item_no = t.sku

-- fixture postgresql-659889052c5806c3cca8
WITH translatable AS (
    SELECT
        t.__id,
        t.variant,
        t.item_no,
        t.language_code,
        t.maileg_description,
        r.shopify_resource,
        r.shopify_key,
        r.shopify_resource_key,
        l.language_code_2 AS translation_locale,
        CASE
            WHEN r.shopify_resource = 'fixture' THEN s.admin_gid
            WHEN r.shopify_resource = 'fixture' THEN m.__destination_id
        END AS translation_resource_id,
        CASE
            WHEN r.shopify_resource = 'fixture' AND r.shopify_key = 'fixture' THEN s.title
            WHEN r.shopify_resource = 'fixture' AND r.shopify_key = 'fixture' THEN s.description_html
            WHEN r.shopify_resource = 'fixture' THEN m.value
        END AS translatable_content
    FROM __hss_ms_bc_item_translation t
    LEFT JOIN schema_translation_resource_mapping r 
        ON r.bc_variant_code = t.variant
    LEFT JOIN "__hss_reference_language_code_mappings" l 
        ON l.language_code_3 = t.language_code
    LEFT JOIN (
        SELECT DISTINCT
            v.sku,
            p.admin_gid,
            p.title,
            p.description,
            p.description_html
        FROM __hss_shopify_product_variants v
        LEFT JOIN __hss_shopify_products p
            ON v.product_id = p.id
        WHERE (v.__status & 2) = 0
    ) s ON s.sku = t.item_no
    LEFT JOIN __hss_hs_spf_product_metafields m 
        ON m.sku = t.item_no AND m.key = r.shopify_key
    WHERE t.maileg_description IS NOT NULL
)

SELECT
    translation_resource_id,
    translation_locale,
    shopify_resource_key AS translation_key,
    maileg_description AS translation_value,
    translatable_content,
    SUBSTR(
        CAST(
            SHA256(
                convert_to(
                    BTRIM(translatable_content),
                    'fixture'
                )
            ) AS varchar
        ),
        3, 64
    ) AS translatable_content_digest
FROM translatable
WHERE translation_resource_id IS NOT NULL
  AND shopify_resource_key IS NOT NULL
  AND translatable_content IS NOT NULL
  AND __id = @__id

-- fixture postgresql-65fb5185e12617bc16ef
SELECT cla.__id AS __from_id,
      a.__id   AS __id,
      CASE
        WHEN a.__destination_id LIKE 'fixture'
          THEN a.__id
        END    AS __destination_id,
      cla.code,
      cla.company_no,
      cla.customer_no
FROM __hss_hexasync_shopify_catalog_location_assignment cla
      LEFT JOIN __hss_bc_customer_addresses a
                ON cla.company_no = a.customer_no
WHERE a.type = 'fixture'

-- fixture postgresql-6606986f2c5d656c4263
select p.record_date

from __hss_syteline_unit_boms p

where p.record_date is not null

order by p.record_date desc

limit 1;

-- fixture postgresql-660c4a28797590a69888
SELECT 
  v.id                        AS df_issuing_company_id,
  v.office_id                 AS df_issuing_office_id
FROM **FixtureVariable1** v
where v.__destination_id = @customer

-- fixture postgresql-660ddd4519c21e7499b3
select to_char(p.lastmodifieddate::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_netsuite_noninventoryitem p
order by to_timestamp(p.lastmodifieddate, 'fixture') desc
limit 1;

-- fixture postgresql-662d30d32f01b25caec7
select to_char(p.last_modified_date_time::timestamptz - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from __hss_acu_faire_customers_mappings p
order by p.last_modified_date_time::timestamptz desc
limit 1;

-- fixture postgresql-663d13ef13daef86ab5a
SELECT value AS credit_memo_doc_types
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-663ffd9c1231bb6bc6cb
select 
  s.__id as __from_id,
  t.__id,
  c.id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
      on t.customer_no = s.customer_no
left join "**FixtureVariable3**" c 
      on c.email = s.email
where t.__destination_id != '{}'
      and t.__destination_id != '{}'

-- fixture postgresql-6663be30ba87735182a9
SELECT ('- ' || STRING_AGG(order_message, '. '))  as error_message_missing_customer_order_line_info
FROM (
    SELECT 
    	case when l.order_id is not null then
        'fixture' || c.sku || 'fixture' ||
        TRIM(BOTH ', ' FROM 
            (
        CASE WHEN c.name IS NULL THEN 'fixture' else '' END ||
        CASE WHEN c.unitprice IS NULL THEN 'fixture' else '' end 
        )
    ) 
    else null end
    AS order_message
    from "__hss_indmar_shipment_not_synced_notification" s
  join "__hss_syteline_shipment_line_items" l on s.shipmentid = l.shipmentid
    JOIN __hss_syteline_customer_order_lines c ON c.customerorderid = l.order_id and l.sku = c.sku
    WHERE (c.name IS NULL OR c.sku IS NULL OR c.unitprice IS null) and c.customerorderid is not null and s.__id = @__id
    GROUP BY  c.sku, c.orderline_id, c.name, c.sku, c.unitprice, l.order_id
) AS formatted_messages;

-- fixture postgresql-666431cd8299dda1b25a
SELECT c.admin_id AS owner_id
FROM __hss_hexasync_shopify_company_metafields v
      LEFT JOIN __hss_spf_companies c
            ON c.external_id = v.company_ext_id
WHERE v.__id = @__id

-- fixture postgresql-66b900095232ab54df76
SELECT v.id, v.fulfillment_status, v.name, v.customer_id, v.cancel_reason, v.cancelled_at, v.confirmation_number, v.confirmed, v.contact_email, v.created_at, v.total_price, v.total_tax, v.payment_terms, v.updated_at, v.billing_address_address1, v.billing_address_phone, v.billing_address_city, v.billing_address_zip, v.billing_address_province, v.billing_address_country, v.billing_address_first_name, v.billing_address_last_name
FROM hss_shopify_sales_order v
WHERE 
    v.__id = @hss_id::uuid

-- fixture postgresql-66d939780e46625f85e4
select coalesce(nullif(max(value), ''), '{{ fixture_value }}') as page_size
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';
select coalesce(nullif(max(value), ''), '**FixtureVariable2**') as look_back_period
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-66e6f568aa30fb5962e3
SELECT MAX(value) AS list_limit
FROM **FixtureVariable1**
WHERE UPPER(area) = 'fixture'
AND UPPER(key) = 'fixture';

-- fixture postgresql-66fe77aeaf8ffadd7a29
select to_char(to_timestamp(p.updated_at,'fixture') + interval '1' day, 'fixture') as updated_at
from __hss_shopify_product_variants p
order by p.updated_at desc
limit 1;

-- fixture postgresql-671914bfdbdc80c1ee60
select
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "**FixtureVariable1**" s
where coalesce(s.__destination_id, '') <> '' or coalesce(s.value, '') <> ''

-- fixture postgresql-6734f16c6dae9c2ec509
SELECT COALESCE(shopify.product_sku, bc.product_sku)                as product_sku,
        ARRAY_TO_STRING(
            ARRAY [
              CASE
                WHEN ABS(CAST(shopify.shopify_stock AS int) -
                          CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0 THEN
                  CONCAT('fixture', ABS(CAST(shopify.shopify_stock AS int) -
                                                    CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int))) END
              ],
            CONCAT(CHR(13), CHR(10))
        )                                                            as discrepancies,
        CASE
          WHEN bc.bc_stock IS NULL THEN '1'
          ELSE SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) END as bc_stock,
        CASE
          WHEN shopify.shopify_stock IS NULL THEN '1'
          ELSE shopify.shopify_stock END                             as shopify_stock,
        shopify.last_updated                                         as shopify_last_updated,
        bc.last_updated                                              as bc_last_updated,
        shopify.created_at                                           as created_at,
        shopify.updated_at                                           as updated_at
  FROM (SELECT DISTINCT spv.sku                                                                 AS product_sku,
                        CASE
                          WHEN spv.inventory_quantity IS NULL THEN '1'
                          ELSE spv.inventory_quantity END                                       AS shopify_stock,
                        '1'                                                                     AS bc_stock,
                        TO_CHAR(TO_TIMESTAMP(spv.__updated_at / 1000), 'fixture') AS last_updated,
                        spv.created_at,
                        spv.updated_at
        FROM **FixtureVariable1** spv
        WHERE spv.sku IS NOT NULL) AS shopify
        FULL OUTER JOIN
      (SELECT DISTINCT bcps.item_no                                                             AS product_sku,
                        '1'                                                                      AS shopify_stock,
                        CASE
                          WHEN bcps.available_inventory IS NULL THEN '1'
                          ELSE bcps.available_inventory END                                       AS bc_stock,
                        TO_CHAR(TO_TIMESTAMP(bcps.__updated_at / 1000), 'fixture') AS last_updated
        FROM **FixtureVariable2** bcps
        WHERE bcps.item_no IS NOT NULL) AS bc
      ON shopify.product_sku = bc.product_sku
  WHERE (
      (@created_at IS NULL AND @updated_at IS NULL)
      OR shopify.created_at > @created_at
      OR (shopify.created_at = @created_at AND shopify.updated_at > @updated_at)
      OR (shopify.created_at = @created_at AND shopify.updated_at = @updated_at AND shopify.product_sku > @product_sku)
    )
    AND ABS(CAST(shopify.shopify_stock AS int) -
            CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0
  ORDER BY shopify.created_at, shopify.updated_at, shopify.product_sku;

-- fixture postgresql-6776912ad90701cf3a6f
select 
  products.__id as __from_id,
  prices.__id,
  prices.__destination_id,
  prices.price

from __hss_syteline_products products
left join __hss_syteline_product_prices prices on products.item = prices.item

-- fixture postgresql-67cbe6de269759389f48
WITH cte AS (SELECT hsc.display_name                        as shopify_customer_name,
                    ARRAY_TO_STRING(
                        ARRAY [
                          CASE
                            WHEN hmbc.email IN (SELECT email
                                                FROM __hss_ms_bc_customers
                                                WHERE active = '1'
                                                GROUP BY email
                                                HAVING COUNT(*) > 1)
                              THEN 'fixture' END,
                          CASE
                            WHEN hsc.company_ext_id IS NULL
                              OR hsc.company_ext_id NOT IN
                                (SELECT COALESCE(bill_to_customer_no, customer_no) as company_ext_id
                                  FROM __hss_ms_bc_customers)
                              THEN 'fixture' END,
                          CASE
                            WHEN hsc.default_address_phone IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hsc.email IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hsc.phone IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.company_external_id IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.external_id IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_phone IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_phone IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_address1 IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_city IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_province IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_country IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_zip IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_zone_code IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_address1 IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_city IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_province IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_country IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_zip IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_zone_code IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.phone IS NULL
                              THEN 'fixture' END],
                        CONCAT(CHR(13), CHR(10))
                    )                                       as issues,
                    hsc.id                                  as shopify_customer_id,
                    hsc.email                               as shopify_customer_email,
                    hscl.billing_address_formatted_address  as shopify_company_location_billing_address,
                    hscl.shipping_address_formatted_address as shopify_company_location_shipping_address,
                    hmbc.customer_no                        as bc_customer_number,
                    hmbc.bill_to_customer_no                as bc_bill_to_customer_number,
                    hmbc.email                              as bc_customer_email,
                    hmbc.active                             as bc_customer_is_active
            FROM __hss_spf_customers hsc
                    JOIN __hss_ms_bc_customers hmbc
                        ON COALESCE(hmbc.bill_to_customer_no, hmbc.customer_no) = hsc.company_ext_id
                    JOIN __hss_spf_company_locations hscl
                        ON hscl.company_external_id = hsc.company_ext_id)
SELECT *
FROM cte
WHERE LENGTH(issues) > 0

-- fixture postgresql-9ef3e447dce6ea70aca9
select 
  p.name || '_' || c.name  AS  id,
  p.name                   AS  collection_name,
  p.__destination_id      AS  collection_id,
  c.id                    AS  channel_id,
  c.name                  AS  channel_name
from hss_cust12_category p,hss_shopify_channels c where (p.__status & 2) = 0

-- fixture postgresql-67fb6528d19b3a457230
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_credit_memo p
order by p.updated_at desc
limit 1;

-- fixture postgresql-68009f94889e54da4747
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spf_sales_order_headers p
order by p.updated_at desc
limit 1;

-- fixture postgresql-6818b764528baf8fb899
select to_char(to_timestamp(p.lastmodifieddate, 'fixture') - INTERVAL 'fixture', 'fixture') as lastmodifieddate
from **FixtureVariable1** p
order by to_timestamp(p.lastmodifieddate, 'fixture') desc
limit 1;

-- fixture postgresql-68197202cb91352d9747
SELECT v.payment_id as so_header_external_payment_reference
FROM __hss_spf_sales_order_transactions v
WHERE v.order_id = @order_id
  AND LOWER(v.kind) = 'fixture'
  AND LOWER(v.status) = 'fixture'
ORDER BY created_at
LIMIT 1

-- fixture postgresql-682d39e511337aee1e5a
SELECT __destination_id AS order_nbr
FROM **FixtureVariable1**
WHERE order_name = @order_name

-- fixture postgresql-6916ba1901ba49fdd35d
SELECT c.customer_bc_no,
      c.bill_to_customer_no,
      c.active,
      c.blocked,
      CASE WHEN c.bill_to_customer_no IS NOT NULL AND c.bill_to_customer_no != c.customer_bc_no THEN t.customer_bc_no ELSE c.customer_bc_no END AS company_no,
      CASE WHEN c.bill_to_customer_no IS NOT NULL AND c.bill_to_customer_no != c.customer_bc_no THEN t.name ELSE c.name END                     AS company_name
FROM __hss_bc_customers c
      LEFT JOIN __hss_bc_customers t ON COALESCE(c.bill_to_customer_no, c.customer_bc_no) = t.customer_bc_no
WHERE c.customer_bc_no = @customer_bc_no

-- fixture postgresql-6954b723989dacc39642
WITH order_cte AS (
  -- fixture
  SELECT
    array_remove(
      array_cat(
        array_remove(regexp_split_to_array(LOWER(COALESCE(v.tags , '')), 'fixture'), ''),
        array_remove(regexp_split_to_array(LOWER(COALESCE(v.custom_attributes, '')), 'fixture'), '')
      ),
      ''
    ) AS concatenated_tags
  FROM __hss_shopify_sales_order AS v
  WHERE v.__id = @__id
)
SELECT r.customer_no  AS retailer_customer_no,
    r.discount_rate   AS retailer_discount_rate
FROM order_cte o
LEFT JOIN __hss_ggsheet_3rd_app_retailers_mappings r
  ON (o.concatenated_tags @> ARRAY[LOWER(TRIM(r.customer_name))])
  AND r.app_id = @order_app_id
  AND r.__status & (2|4) = 0;

-- fixture postgresql-696a7a2a026d81721ccf
select
  s.__id as __from_id,
  case
    when c.code is null or r.__id is not null
      or not exists (select 1 from "**FixtureVariable1**" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)
  end as __id,
  case
    when c.code is null or r.__id is not null
      or not exists (select 1 from "**FixtureVariable1**" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)::text
  end as __destination_id
from "**FixtureVariable2**" s
cross join lateral (values
  (nullif(upper(trim(s.billing_address_country_code)), '')),
  (nullif(upper(trim(s.shipping_address_country_code)), ''))
) c(code)
left join "**FixtureVariable1**" r
  on upper(trim(r.code)) = c.code and r.__status & (2|4) = 0

-- fixture postgresql-69c19461f16e1498680b
SELECT 
  msd.sku,
  msd.upc,
  msd.description,
  msd.ats
FROM
  "__hss_ms_office_365_dropship" msd 
JOIN "__hss_magento_products" mp ON msd.sku = mp.sku OR msd.upc = mp.sku
LIMIT @__limit

-- fixture postgresql-69f7fc3b9effe7cc6d84
select created_at, updated_at
from __hsr_product_not_exists
order by created_at desc, updated_at desc
limit 1

-- fixture postgresql-6a5597419845ad631d23
UPDATE __hss_bc_customers
SET __status = __status | 1
WHERE customer_bc_no = @customer_no
RETURNING __id;

-- fixture postgresql-6a6f00023ed485e2e03a
SELECT record_date
FROM __hss_syteline_current_invoice_credit_memo
ORDER BY TO_TIMESTAMP(record_date, 'fixture') DESC
LIMIT 1

-- fixture postgresql-b5cf902feb87fd738dd6
SELECT 
  array_to_string(array_remove(array[
    CASE
      WHEN l.order_id IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN l.order_id IS NOT NULL AND p.product_id IS NULL THEN 'fixture' || l.sku || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS message
FROM hss_shopify_sales_order s
LEFT JOIN hss_shopify_so_line_item l ON s.id = l.order_id
LEFT JOIN (
  SELECT 
    l.order_id,
    COALESCE(p2.id, p1.id) AS product_id,
    l.sku,
    l.name
  FROM hss_shopify_so_line_item l
  LEFT JOIN hss_cust12_full_product p1 ON l.product_id = p1.__destination_id
  LEFT JOIN hss_cust12_part_product p2 ON l.product_id = p2.__destination_id
  GROUP BY l.order_id, l.sku, l.name, p1.id, p2.id
) p ON l.order_id = p.order_id and l.sku = p.sku
WHERE s.__id = @hss_id::uuid;

-- fixture postgresql-6a872e8fcb092c64bbda
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_payment p
order by p.updated_at desc
limit 1;

-- fixture postgresql-6ac4522c924622da4cb7
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS stock_item_wh_page_size
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-6b5309565436d35f472b
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" o on o.order_id = s.order_id
left join "**FixtureVariable3**" t on t.customer_order = o.__destination_id
where lower(t.status) = 'fixture'

-- fixture postgresql-6c09f7bcb20b89932d9e
select
    o.id as magento_id,
    array_to_string(
        ARRAY[
            case when c.shipping_address_postcode is null then 'fixture' end,
            case when c.billing_address_postcode is null then 'fixture' end,
            case when c.billing_address_firstname is null and c.billing_address_lastname is null then 'fixture' end,
            case when length(c.shipping_address_postcode) < 5 then concat('fixture', c.shipping_address_postcode) end,
            case when length(c.billing_address_postcode) < 5 then concat('fixture', c.billing_address_postcode) end,
            case when i.item_sku is not null and i.acumatica_sku is null then concat('fixture', i.item_sku, 'fixture') end,
            case when i.item_sku is null then concat('fixture', i.item_id, 'fixture') end,
            case when i.item_sku is not null and i.acumatica_sku is not null and i.item_qty_ordered::int <= 0 then concat('fixture', i.item_sku, 'fixture', i.item_qty_ordered, 'fixture') end,
            case when i.acumatica_status & 2 > 0 then concat('fixture', i.item_sku, 'fixture') end
        ],
        concat(CHR(13), CHR(10))
    ) as issues,
    o.increment_id,
    i.item_sku,
    o.grand_total,
    o.subtotal,
    o.tax_amount,
    o.discount_amount,
    o.shipping_amount,
    c.billing_address_postcode,
    c.shipping_address_postcode,
    c.billing_address_firstname,
    c.billing_address_lastname,
    o.created_at,
    o.updated_at
from __hss_magento_sales_orders o
left join __hss_magento_sales_order_customers c on c.increment_id = o.increment_id
left join (
    select k.increment_id, k.item_id, k.item_sku, k.item_qty_ordered, p.sku as acumatica_sku, p.__status as acumatica_status
    from __hss_magento_sales_order_items k
    left join __hss_acumatica_to_magento_product p on k.item_sku = p.sku
) i on i.increment_id = o.increment_id
where
    o.__destination_id is null
    and (
        (@created_at is null and @updated_at is null)
        or o.created_at > @created_at
        or (o.created_at = @created_at and o.updated_at > @updated_at)
        or (o.created_at = @created_at and o.updated_at = @updated_at and i.item_sku > @item_sku)
    )
    and (
        c.shipping_address_postcode is null or c.billing_address_postcode is null
        or (c.billing_address_firstname is null and c.billing_address_lastname is null)
        or length(c.shipping_address_postcode) < 5 or length(c.billing_address_postcode) < 5
        or i.item_sku is null or i.acumatica_sku is null
        or i.item_qty_ordered::int <= 0
        or i.acumatica_status & 2 > 0
    )
order by o.created_at, o.updated_at, i.item_sku
limit @__limit;

-- fixture postgresql-6c41e2d4ab959ef28d7a
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "__hss_hs_spf_product_fixed_prices" s
left join "__hss_hs_spf_products" t on t.sku = s.sku

-- fixture postgresql-6c448956051e83805a2b
SELECT o.__id                                                               AS __id,
      COALESCE(
          (COALESCE(o.shipping_address_zip, '1') ~ v1.postal_code_validation_regexp AND
            COALESCE(o.billing_address_zip, '1') ~ v2.postal_code_validation_regexp)::text,
          'fixture'
      )                                                                    AS is_valid_postcode
FROM **FixtureVariable1** o
      LEFT JOIN **FixtureVariable2** v1
                ON COALESCE(o.shipping_address_country_code, 'fixture') = v1.country_id
      LEFT JOIN **FixtureVariable2** v2
                ON COALESCE(o.billing_address_country_code, 'fixture') = v2.country_id
WHERE o.__id = @__id

-- fixture postgresql-6c69cdb18432fb96c6b7
select
  s.__id as __from_id,
  p.__id,
  p.__id as __destination_id
from "__hss_hs_spf_shopify_product_statuses" s
left join "__hss_shopify_product_variants" v on UPPER(s.main_sku) = UPPER(v.sku)
left join "__hss_shopify_product" p on p.id = v.product_id
where p.__status & 2 = 0

-- fixture postgresql-6ce768b451c1c5913412
SELECT
  spm.acumatica_payment_method AS payment_method,
  spm.acumatica_cash_account   AS cash_account
FROM **FixtureVariable1** spm
WHERE LOWER(spm.shopify_payment_method) = LOWER(@payment_gateway);

-- fixture postgresql-6d23bdc83026448bed35
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_hexasync_shopify_customer_company_assignment" s
left join "__hss_hexasync_shopify_companies" t 
      on t.company_ext_id = s.company_ext_id
        and t.__destination_id is not null 
        and t.__destination_id != '{}' 
        and t.__destination_id != '{}'

-- fixture postgresql-6d8644f2e4f100ef8cf8
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_acu_spf_stock_item_warehouse_details" s
left join "__hss_spf_product_variants" t on t.sku = s.inventory_id

-- fixture postgresql-6d8d268809f8a683d783
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_invoice p
order by p.updated_at desc
limit 1;

-- fixture postgresql-6db0d6b7e12c64db9d4a
SELECT (gi.created_by_id = (SELECT value FROM __hss_profile_settings
          WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture' LIMIT 1)
        AND EXISTS (SELECT 1
          FROM __hss_shopify_sales_order_customers soc
          LEFT JOIN __hss_shopify_customers sc ON sc.id = soc.customer_id
          WHERE COALESCE(soc.__destination_id, '') NOT IN ('', '{}')
            AND soc.__destination_id <> gi.customer_id AND soc.__status & 2 = 0
            AND CASE WHEN COALESCE(gi.magento_customer_id, '1') NOT IN ('', '1')
                     THEN CASE WHEN sc.magento_customer_id NOT LIKE 'fixture'
                               THEN sc.magento_customer_id ELSE '' END = gi.magento_customer_id
                     ELSE COALESCE(sc.magento_customer_id, '') = ''
                          AND LOWER(soc.email) = LOWER(gi.email) END))::text AS resync_required
FROM __hss_acumatica_customer_gi gi
WHERE gi.__id = @__id

-- fixture postgresql-6dc0a6db43b544ff2026
SELECT to_char(last_modified_date_time::timestamptz - interval 'fixture', 'fixture') as last_modified_date_time FROM __hss_acumatica_shipment   ORDER BY last_modified_date_time::timestamptz DESC LIMIT 1

-- fixture postgresql-6e039e3a39ba412726aa
SELECT __hss_syteline_units.item,
      __hss_syteline_units.ser_num,
      __hss_syteline_units.usr_num,
      __hss_syteline_units.usr_seq,
      __hss_syteline_units.cust_num,
      __hss_companies.name                              AS cust_name,
      __hss_syteline_units.co_num,
      __hss_syteline_units.comp_id,
      __hss_syteline_units.description,
      __hss_syteline_units.ship_date,
      __hss_syteline_units.install_date,
      __hss_syteline_units.ind_hull_id,
      __hss_syteline_units.ind_engine_hours,
      __hss_syteline_units.record_date,
      __hss_syteline_active_unit_consumers.cons_name,
      __hss_syteline_active_unit_warranties.start_date,
      __hss_syteline_active_unit_warranties.end_date,
      __hss_syteline_active_unit_warranties.record_date as warranty_record_date
FROM __hss_syteline_units
        INNER JOIN (SELECT ser_num, MAX(record_date) AS record_date
                    FROM __hss_syteline_units
                    WHERE ser_num > '{{ fixture_value }}'{{ if fixture_value }} AND FALSE{{ end }}
                    GROUP BY ser_num
                    ORDER BY ser_num
                    LIMIT @pageSize::numeric) a
                    ON a.ser_num = __hss_syteline_units.ser_num AND a.record_date = __hss_syteline_units.record_date
        LEFT JOIN __hss_syteline_active_unit_consumers
                  ON __hss_syteline_units.ser_num = __hss_syteline_active_unit_consumers.ser_num
        LEFT JOIN __hss_syteline_active_unit_warranties
                  ON __hss_syteline_active_unit_warranties.comp_id = __hss_syteline_units.comp_id
        LEFT JOIN __hss_companies ON __hss_companies.cust_num = __hss_syteline_units.cust_num
ORDER BY a.ser_num

-- fixture postgresql-6e0412b7bfd374aa552f
SELECT cla.__id AS __from_id,
      a.__id   AS __id,
      CASE
        WHEN a.__destination_id LIKE 'fixture'
          THEN a.__id
        END    AS __destination_id,
      cla.code,
      cla.company_no,
      cla.customer_no
FROM __hss_hexasync_shopify_catalog_location_assignment cla
      LEFT JOIN __hss_bc_customer_ship_to_addresses a
                ON cla.company_no = a.customer_no
WHERE a.code IS NOT NULL

-- fixture postgresql-6e283559de1c8ec226a2
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.item_no and (t.__status & 2) = 0
left join "**FixtureVariable3**" p on p.id = t.product_id and p.__status & 2 = 0

-- fixture postgresql-6e3c506a3e7ead6c0e9e
SELECT
  s.order_id,
  array_to_string(array_remove(array_agg(DISTINCT
    CASE
      WHEN e.item_no IS NOT NULL THEN 'fixture' || l.sku || 'fixture'
    END
  ), NULL), E'fixture') AS error_message_order_sync_excluded_items
FROM __hss_shopify_sales_order s
LEFT JOIN __hss_shopify_sales_order_line_items l ON l.order_id = s.order_id AND l.__status & 2 = 0
LEFT JOIN __hss_reference_order_sync_excluded_items e ON e.item_no = l.sku AND e.__status & 2 = 0
WHERE s.__id = @hss_id::uuid
GROUP BY s.order_id

-- fixture postgresql-6ebb50bfdd930f4a9399
SELECT MAX(CASE WHEN UPPER(key) = 'fixture' THEN value END) AS tolerance,
       MAX(CASE WHEN UPPER(key) = 'fixture' THEN value END) AS page_size
FROM **FixtureVariable1**
WHERE UPPER(area) = 'fixture';

-- fixture postgresql-6ed8345f21e54630bb11
select m.id as magento_inventory_item_id,
        m.sku as inventory_item_sku, 
        m.name as inventory_item_name,
        m.status as inventory_item_status
from "__hss_magento_product" m
left join "__hss_netsuite_item" n on m.sku = n.itemid
where n.itemid is null

-- fixture postgresql-6ee9d56d3701024ef06f
SELECT cla.__id                    AS __from_id,
      cla.__id                    AS __id,
      CASE
        WHEN MIN(a.__destination_id) IS NOT NULL
          THEN cla.catalog_id END AS __destination_id
FROM __hss_hexasync_shopify_company_catalog_assignment cla
      LEFT JOIN __hss_bc_customer_addresses a
                ON a.customer_no = cla.customer_no
GROUP BY cla.__id, cla.catalog_id

-- fixture postgresql-6f14214eeb2c1e0c8594
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_acumatica_payment" s
left join "__hss_magento_order" t on t.__destination_id = s.ref_no

-- fixture postgresql-6fe55249187f9767dde2
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_ms_365_dropship" s
left join "__hss_shopify_productvariant" t 
    on s.sku = t.sku or s.upc = t.sku
where (t.__status & 2) = 0

-- fixture postgresql-700d7382b0e11aae0f74
select p.updated_at
from __hss_magento_warranty_documents_new p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-70602ea883004439fdf8
SELECT MAX(CASE WHEN UPPER(key) = 'fixture' THEN value END) AS tolerance,
       MAX(CASE WHEN UPPER(key) = 'fixture' THEN value END) AS page_size
FROM __hss_profile_settings
WHERE UPPER(area) = 'fixture';

-- fixture postgresql-706418bf72b7e4d5c338
select p.record_date
from __hss_syteline_regions p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-707915d24de866d5b3c7
WITH cte AS (SELECT p.item_no      AS sku,
                    sp.shopify_product_id,
                    sc.currency,
                    psp.sales_code,
                    sc.publication_id,
                    CASE
                      WHEN ((psp.sales_code != 'fixture') OR (psp.sales_code = 'fixture' AND p.not_uk = 'fixture'))
                        AND p.b2b = '1'
                        AND p.active = '1'
                        AND (CAST(REPLACE(REPLACE(psp.unit_price, '.', ''), ',', '.') AS numeric) > 0)
                        THEN '1'
                      ELSE '1' END AS b2b
            FROM schema_sales_code_mapping m
                    LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
                    LEFT JOIN __hss_bc_product_sales_prices psp ON m.bc_sales_code = psp.sales_code
                    LEFT JOIN __hss_bc_product p ON p.item_no = psp.item_no
                    LEFT JOIN (SELECT p.id  AS shopify_product_id,
                                      v.sku AS sku,
                                      v.id  AS shopify_variant_id
                              FROM __hss_shopify_products p
                                      LEFT JOIN __hss_shopify_product_variants v
                                                ON p.id = v.product_id) sp
                              ON sp.sku = p.item_no
            WHERE p.item_no = @item_no)
SELECT *
FROM cte
UNION ALL
SELECT DISTINCT cte.sku                                       AS sku,
                cte.shopify_product_id                        AS shopify_product_id,
                sc.currency                                   AS currency,
                m.bc_sales_code                               AS sales_code,
                sc.publication_id                             AS publication_id,
                CASE WHEN cte.b2b = '1' THEN '1' ELSE '1' END AS b2b
FROM cte
      LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = 'fixture'
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
WHERE cte.sku = @item_no

-- fixture postgresql-70ae1129099fff3efd71
SELECT
  soi.order_type,
  soi.order_nbr,
  CAST(COUNT(CASE WHEN inv.type NOT IN ({{ fixture_value }}) THEN inv.reference_nbr END) AS VARCHAR) AS non_crm_invoice_count,
  CAST(COALESCE(SUM(
    CASE WHEN inv.type IN ({{ fixture_value }})
      THEN -CAST(inv.tax_total AS NUMERIC)
      ELSE CAST(inv.tax_total AS NUMERIC)
    END
  ), 0) AS VARCHAR) AS net_invoice_tax
FROM "__hss_acumatica_so_invoice" soi
LEFT JOIN "__hss_acumatica_ar_invoice" inv
  ON soi.doc_type = inv.type
  AND soi.ref_nbr = inv.reference_nbr
GROUP BY soi.order_type, soi.order_nbr

-- fixture postgresql-70e37f89d16710af5588
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spf_customers p
order by p.updated_at desc
limit 1;

-- fixture postgresql-7101871b82378df9ab39
select to_char(to_timestamp(p.lastmodifieddate, 'fixture') - INTERVAL 'fixture', 'fixture') as lastmodifieddate
from __hss_netsuite_company p
order by to_timestamp(p.lastmodifieddate, 'fixture') desc
limit 1;

-- fixture postgresql-f81eb9887ba8c05269f9
select
    (select count(1) from hss_cust12_product_image
      where __destination_id = 'fixture' and (__status & 6) = 0) as product_images,
    (select count(1) from **FixtureVariable1**
      where __destination_id = 'fixture' and (__status & 6) = 0) as part_product_images;

-- fixture postgresql-716800667abfc363ce7f
SELECT value AS sheet_id
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS table_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-7187b53b098e65ea0a52
WITH cte AS (SELECT p.item_no      AS sku,
                    sp.shopify_product_id,
                    sc.currency,
                    psp.sales_code,
                    sc.publication_id,
                    CASE
                      WHEN p.b2b = '1'
                        AND p.active = '1'
                        AND (CAST(REPLACE(REPLACE(psp.unit_price, '.', ''), ',', '.') AS numeric) > 0)
                        THEN '1'
                      ELSE '1' END AS b2b
            FROM schema_sales_code_mapping m
                    LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
                    LEFT JOIN __hss_bc_product_sales_prices psp ON m.bc_sales_code = psp.sales_code
                    LEFT JOIN __hss_bc_product p ON p.item_no = psp.item_no
                    LEFT JOIN (SELECT p.id  AS shopify_product_id,
                                      v.sku AS sku,
                                      v.id  AS shopify_variant_id
                              FROM __hss_shopify_products p
                                      LEFT JOIN __hss_shopify_product_variants v
                                                ON p.id = v.product_id) sp
                              ON sp.sku = p.item_no
            WHERE p.item_no = @item_no)
SELECT *
FROM cte
UNION ALL
SELECT DISTINCT cte.sku                                       AS sku,
                cte.shopify_product_id                        AS shopify_product_id,
                sc.currency                                   AS currency,
                m.bc_sales_code                               AS sales_code,
                sc.publication_id                             AS publication_id,
                '1'                                           AS b2b
FROM cte
      LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = 'fixture'
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
WHERE cte.sku = @item_no

-- fixture postgresql-719b5ebfc3d050bca33e
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 6) AS full_pull_interval_hours;
SELECT TO_CHAR(DATE_TRUNC('fixture', NOW()) - MAKE_INTERVAL(years => COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 2)), 'fixture') AS full_pull_from;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 1000) AS page_size;

-- fixture postgresql-71a102df3e7672b08f49
SELECT '1' AS has_company
FROM **FixtureVariable1**
WHERE company_ext_id = @bill_to_customer_no::text
  AND coalesce(__destination_id, '') <> '{}'
LIMIT 1

-- fixture postgresql-71c372f2e12d087d917c
SELECT COALESCE(shopify.product_sku, bc.product_sku)                AS product_sku,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN ABS(CAST(shopify.shopify_stock AS int) -
                        CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0 THEN
                CONCAT('fixture', ABS(CAST(shopify.shopify_stock AS int) -
                                                  CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int))) END
            ],
          CONCAT(CHR(13), CHR(10))
      )                                                            AS issues,
      CASE
        WHEN bc.bc_stock IS NULL THEN '1'
        ELSE SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) END AS bc_stock,
      CASE
        WHEN shopify.shopify_stock IS NULL THEN '1'
        ELSE shopify.shopify_stock END                             AS shopify_stock,
      shopify.last_updated                                         AS shopify_last_updated,
      bc.last_updated                                              AS bc_last_updated,
      shopify.created_at,
      shopify.updated_at
FROM (SELECT DISTINCT spv.sku                                                                 AS product_sku,
                      CASE
                        WHEN spv.inventory_quantity IS NULL THEN '1'
                        ELSE spv.inventory_quantity END                                       AS shopify_stock,
                      '1'                                                                     AS bc_stock,
                      TO_CHAR(TO_TIMESTAMP(spv.__updated_at / 1000), 'fixture') AS last_updated,
                      spv.created_at,
                      spv.updated_at
      FROM __hss_shopify_product_variants spv
      WHERE spv.sku IS NOT NULL) AS shopify
      FULL OUTER JOIN
    (SELECT DISTINCT bcps.item_no                                                             AS product_sku,
                      '1'                                                                      AS shopify_stock,
                      CASE
                        WHEN bcps.b2c_stock IS NULL THEN '1'
                        ELSE bcps.b2c_stock END                                                AS bc_stock,
                      TO_CHAR(TO_TIMESTAMP(bcps.__updated_at / 1000), 'fixture') AS last_updated
      FROM __hss_bc_product_stock bcps
      WHERE bcps.item_no IS NOT NULL) AS bc
    ON shopify.product_sku = bc.product_sku
WHERE (
    (@created_at IS NULL AND @updated_at IS NULL)
    OR shopify.created_at > @created_at
    OR (shopify.created_at = @created_at AND shopify.updated_at > @updated_at)
    OR (shopify.created_at = @created_at AND shopify.updated_at = @updated_at AND shopify.product_sku > @product_sku)
  )
  AND ABS(CAST(shopify.shopify_stock AS int) -
          CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0
ORDER BY shopify.created_at, shopify.updated_at, shopify.product_sku;

-- fixture postgresql-71c67741764b1df63682
SELECT UPPER(c.item_status) AS item_status
FROM __hss_acu_stock_items c
WHERE c.parent_id = @inventory_id::text

-- fixture postgresql-4d12f98abde956f3b726
SELECT v.__destination_id as product_id
FROM hss_cust12_full_product v
where v.sku = @sku

-- fixture postgresql-72230f4a3248ea6c9a0f
-- fixture
WITH RuleMapping AS (
  SELECT
    r.sales_order_type,
    r.acumatica_order_type,
    r.priority,
    SPLIT_PART(r.rule, '||', 1) AS rule_source_name,
    SPLIT_PART(r.rule, '||', 2) AS rule_shipping_source,
    SPLIT_PART(r.rule, '||', 3) AS rule_fulfillment_service,
    SPLIT_PART(r.rule, '||', 4) AS rule_shipping_code
  FROM **FixtureVariable1** r
),

-- fixture
sl_agg AS (
  SELECT DISTINCT ON (order_id)
    order_id,
    source,
    shipping_code
  FROM **FixtureVariable2**
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
),

-- fixture
MatchedRule AS (
  SELECT
    r.sales_order_type,
    r.acumatica_order_type,
    r.priority
  FROM **FixtureVariable3** o
  LEFT JOIN sl_agg sl ON sl.order_id = o.order_id
  JOIN RuleMapping r ON
    (r.rule_source_name = o.source_name OR r.rule_source_name = '*')
    AND (
      (r.rule_shipping_source = 'fixture' AND COALESCE(o.shipping_lines_source, sl.source) IS NULL) OR
      (r.rule_shipping_source = COALESCE(o.shipping_lines_source, sl.source)) OR
      (r.rule_shipping_source = '*')
    )
    AND (
      (r.rule_fulfillment_service = 'fixture' AND o.fulfillments_service IS NULL) OR
      (r.rule_fulfillment_service = o.fulfillments_service) OR
      (r.rule_fulfillment_service = '*')
    )
    AND (
      (r.rule_shipping_code = 'fixture' AND COALESCE(o.shipping_lines_code, sl.shipping_code) IS NULL) OR
      (r.rule_shipping_code = COALESCE(o.shipping_lines_code, sl.shipping_code)) OR
      (r.rule_shipping_code = '*')
    )
  WHERE o.__id = @__id
  ORDER BY r.priority
  LIMIT 1  -- fixture
),

-- fixture
ShippingCodeMatch AS (
  SELECT
    o.__id,
    ssm.acumatica_shipping_method AS ship_via
  FROM **FixtureVariable3** o
  LEFT JOIN sl_agg sl ON sl.order_id = o.order_id
  JOIN MatchedRule r ON TRUE  -- fixture
  LEFT JOIN **FixtureVariable4** ssm ON
    ssm.acumatica_order_type = r.acumatica_order_type
    AND ssm.shopify_shipping_code = COALESCE(
      (
        SELECT code
        FROM UNNEST(STRING_TO_ARRAY(COALESCE(o.shipping_lines_code, sl.shipping_code), ', ')) AS code
        WHERE code IN (SELECT shopify_shipping_code FROM **FixtureVariable4**)
        LIMIT 1
      ),
      'fixture'
    )
  WHERE o.__id = @__id
)

-- fixture
SELECT
  CASE
    WHEN o.source_name = 'fixture' THEN 'fixture' || REPLACE(o.order_name, 'fixture', 'fixture')
    ELSE REPLACE(o.order_name, 'fixture', 'fixture')
  END AS order_nbr,

  scm.ship_via,                                 -- fixture
  r.acumatica_order_type AS order_type          -- fixture

FROM **FixtureVariable3** o
LEFT JOIN sl_agg sl ON sl.order_id = o.order_id
LEFT JOIN MatchedRule r ON TRUE
LEFT JOIN ShippingCodeMatch scm ON o.__id = scm.__id
WHERE o.__id = @__id

-- fixture postgresql-725117e072c4e9289c0e
SELECT
  -- fixture
  CASE
    WHEN o.poster_fulfillment_id IS NULL THEN 'fixture'
    WHEN o.poster_fulfillment_id = @fulfillment_id THEN 'fixture'
    ELSE 'fixture'
  END AS is_invoice_poster,
  o.order_invoice_no
FROM (
  -- fixture
  SELECT
    (array_agg(f.fulfillment_id ORDER BY NULLIF(f.created_at, '')::timestamptz DESC NULLS LAST, f.fulfillment_id DESC)
      FILTER (WHERE COALESCE(f.__destination_id, '') = '' AND (f.__status & 6) = 0)
    )[1] AS poster_fulfillment_id,
    (array_agg(f.__destination_id ORDER BY NULLIF(f.created_at, '')::timestamptz DESC NULLS LAST)
      FILTER (WHERE COALESCE(f.__destination_id, '') NOT IN ('', 'fixture', '{}'))
    )[1] AS order_invoice_no
  FROM **FixtureVariable1** f
  WHERE f.order_id = @order_id
) o

-- fixture postgresql-7253672d0787678e23e2
SELECT * FROM "schema_include_metafield_values" WHERE __is_enabled IS TRUE

-- fixture postgresql-72b844b8303d5810f4b2
select to_char(to_timestamp(p.updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_shopify_products p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-72bc8c0c400f69412495
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_dataforma_companies" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-72fa27160b81f951397f
SELECT TO_CHAR(TO_TIMESTAMP(MAX(p.record_date), 'fixture') - MAKE_INTERVAL(days => @look_back_days::int), 'fixture') AS record_date
FROM __hss_syteline_unit_consumers p;

-- fixture postgresql-73115457b9035d877290
WITH d (key, area, value, display_type, notes) AS (
  VALUES
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture')
)
SELECT d.key,
       d.area,
       COALESCE(s.value, d.value) AS value,
       COALESCE(s.display_type, d.display_type) AS display_type,
       COALESCE(s.notes, d.notes) AS notes
FROM d
LEFT JOIN "__hsr_profile_settings" s
  ON UPPER(s.key) = d.key AND UPPER(s.area) = d.area;

-- fixture postgresql-7322a6ac53516b6bf9a8
select 
  s.__id as __from_id,
  si.__id,
  t.__destination_id
from "__hss_faire_acu_sales_orders" s
left join "__hss_faire_sales_order_items" t on t.order_id = s.id
left join "__hss_acu_stock_items" si on upper(si.inventory_id) = upper(t.sku) and lower(si.item_status) = 'fixture'

-- fixture postgresql-7330a95593315ea2d159
SELECT m.__id AS __from_id, c.__id, c.__destination_id
FROM __hss_hexasync_shopify_customer_metafields m
      LEFT JOIN __hss_hexasync_shopify_customers c ON m.customer_no = c.customer_no

-- fixture postgresql-7341230a21743d77239a
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS payment_default_date
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-73730fe539e73b38bf49
select p.record_date
from __hss_syteline_ar_transactions p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-73b37562bc1796edf7e9
(SELECT 1
 FROM "__hss_shopify_sales_order_transactions" t
 WHERE t.order_id = s.order_id
   AND lower(t.kind) IN ('fixture', 'fixture')
   AND t.__destination_id IN (SELECT p.reference_nbr FROM "__hss_acu_prepayments" p
                              WHERE p.status NOT IN ('fixture', 'fixture')
                              UNION ALL
                              SELECT p.reference_nbr FROM "__hss_acu_payments" p
                              WHERE p.status NOT IN ('fixture', 'fixture'))
 LIMIT 1)

-- fixture postgresql-73b62107335f83123bc4
SELECT v.__id
FROM **FixtureVariable1** v
where v.__status & (2|4) = 0
  AND LOWER(v.email) = LOWER(@email);

-- fixture postgresql-744dcedbd84c481f943b
(SELECT coalesce(nullif(max(value), ''), '1')::numeric FROM **FixtureVariable1** WHERE upper(area) = 'fixture' AND upper(key) = 'fixture')

-- fixture postgresql-7499dd811ed744f3e757
SELECT s.__id AS __from_id,
      s.__id,
      CASE
        WHEN b.__destination_id = '{}' OR b.__destination_id IS NULL THEN s.__id::text
        ELSE b.__destination_id
        END  AS __destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN (SELECT sku,
                        COALESCE(MIN(CASE
                                        WHEN __destination_id = __source_id THEN NULL
                                        ELSE __destination_id
                          END), '{}') AS __destination_id
                  FROM __hss_shp_product_translations
                  WHERE __is_valid = '1'
                  GROUP BY sku) b 
                ON s.sku = b.sku

-- fixture postgresql-74cf26a4eecabca84331
select p.record_date
from __hss_hexasync_shipments p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-74f353b53219fb996e51
select o."__destination_id" as netsuite_oredr_id, o.created_at
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" o on p.order_id = o.id
where p.__id = @__id

-- fixture postgresql-750e7f27c75414799182
-- fixture
WITH matched_items AS (
  SELECT
    l.order_id,
    l.order_name,

    -- fixture
    COALESCE(i.inventory_id, 'fixture') AS item_sku,

    l.line_item_sku,
    l.line_item_quantity,
    i.qty_available,  -- fixture
    p.stk_item

  FROM __hss_shopify_sales_order_line_items l

  -- fixture
  LEFT JOIN __hss_acu_stock_items p
    ON lower(p.inventory_id) = lower(l.line_item_sku)

  -- fixture
  LEFT JOIN __hss_acu_spf_stock_item_inventory_quantities i
    ON UPPER(i.inventory_id) = UPPER(l.line_item_sku)
    AND i.__status & 2 = 0
)

-- fixture
-- fixture
SELECT
  v.order_name,

  -- fixture
  EXISTS (
    SELECT 1
    FROM matched_items m
    WHERE m.order_id = v.order_id
      AND m.stk_item IS DISTINCT FROM 'fixture'
      AND m.line_item_quantity::NUMERIC > COALESCE(m.qty_available::NUMERIC, 0)
  ) AS is_hold

FROM __hss_shopify_sales_order v
WHERE v.__id = @__id

-- fixture postgresql-7578c3e32b172f6904e5
select
  s.__id as __from_id,
  case
    when s.total_refund::numeric > 0
      and t.__id is null
      and m.__destination_id is not null
    then s.__id
  else t.__id end as __id,
  case
    when s.total_refund::numeric > 0
      and t.__id is null
      and m.__destination_id is not null
    then s.__id
  else t.__id end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.refund_id = s.refund_id
left join "**FixtureVariable3**" p on lower(t.line_item_sku) = lower(p.inventory_id)
left join "**FixtureVariable4**" m on m.order_id = s.order_id

-- fixture postgresql-759a3c0749cd0eed2147
SELECT
  (SELECT COALESCE(json_agg(json_build_object(
            'fixture', UPPER(TRIM(COALESCE(m.building_state, ''))),
            'fixture',         TRIM(m.acumatica_branch)))::text, '{}')
     FROM "__hss_reference_ar_branch_mappings" m
    WHERE TRIM(m.df_division_id) = TRIM(@from_division_id)
      AND COALESCE(TRIM(m.acumatica_branch), '') <> '')        AS ar_branch_mappings,
  (SELECT COALESCE(TRIM(p.value), '')
     FROM "__hss__profile_settings" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                                   AS ar_default_branch,
  (SELECT COALESCE(json_agg(UPPER(TRIM(b.branch_cd)))::text, '{}')
     FROM "__hss_acumatica_branches" b
    WHERE LOWER(TRIM(b.active)) = 'fixture')                      AS ar_active_branches,
  (SELECT COUNT(*) FROM "__hss_acumatica_branches") AS ar_branch_count,
  (SELECT COALESCE(json_agg(json_build_object(
            'fixture', UPPER(TRIM(c.country)),
            'fixture',   UPPER(TRIM(c.country_code_2)),
            'fixture',   UPPER(TRIM(c.country_code_3))))::text, '{}')
     FROM "__hss_reference_country_code_mappings" c)  AS country_code_mappings,
  (SELECT COALESCE(TRIM(p.value), '')
     FROM "__hss__profile_settings" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                                   AS df_tax_authority_id,
  (SELECT COALESCE(TRIM(p.value), '')
     FROM "__hss__profile_settings" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                                   AS df_tax_accounts;

-- fixture postgresql-76055971338064cf9ee0
-- fixture
SELECT __status, __can_enqueue, count(*) FROM "__hss_ms_365_dropship"
WHERE __destination_id = '{}' GROUP BY 1, 2;

-- fixture
UPDATE "__hss_ms_365_dropship"
SET __destination_id = '{}', __can_enqueue = true
WHERE __destination_id = '{}' AND (__status & 2) = 0;

-- fixture postgresql-76aa70a0e60c384cdd1b
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_shopify_sales_order p
order by p.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-76bc3c73e51758b6f34b
SELECT NULLIF(value, '') AS invoices_from_date
FROM __hss_profile_settings
WHERE UPPER(area) = 'fixture'
  AND UPPER(key) = 'fixture'
LIMIT 1

-- fixture postgresql-76eb09f8e2a7a508473f
SELECT c.id AS df_company_id
FROM __hss_dataforma_companies c
WHERE c.alt_number = @customer_id;

-- fixture postgresql-772f3eb5b3f56e9110e6
SELECT m.bc_sales_code, m.shopify_catalog_id, sc.price_list_id,
  sc.publication_id, sc.title AS catalog_title,
  sc.price_list_currency AS currency, true AS is_b2b
FROM "schema_sales_code_catalog_mapping" m
LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.id
UNION ALL
SELECT m.bc_sales_code, m.shopify_catalog_id, sc.price_list_id,
  sc.publication_id, sc.title AS catalog_title,
  sc.price_list_currency AS currency, false AS is_b2b
FROM "__hss_reference_bonded_catalog_mapping" m
LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.id

-- fixture postgresql-779bc7be17033bb87feb
SELECT s.__id                                             AS __from_id,
      S.__id,
      CASE WHEN p.product_id IS NOT NULL THEN b.__id END AS __destination_id
FROM __hss_bc_product_metafields s
      LEFT JOIN __hss_bc_product b ON s.item_no = b.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.item_no

-- fixture postgresql-77ac7c0e238a76761c3d
SELECT COALESCE(p.item_no, '') AS sku,
      t.title                 AS title,
      t.description           AS description,
      (CASE
          WHEN p.active = '1'  AND p.b2c = '1' THEN 'fixture'
          ELSE 'fixture'
        END)                  AS status
FROM __hss_bc_product p
      LEFT JOIN (SELECT item_no,
                        MAX(CASE WHEN variant = 'fixture' THEN maileg_description END)  AS description,
                        MAX(CASE WHEN variant = 'fixture' THEN maileg_description END) AS title
                  FROM __hss_bc_product_translations
                  WHERE languagecode = 'fixture'
                    AND item_no = @item_no
                  GROUP BY item_no) AS t ON t.item_no = p.item_no
WHERE p.item_no = @item_no
GROUP BY p.item_no, p.b2c, p.active, t.title, t.description

-- fixture postgresql-77b830fbf684918dedcb
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_contact p
order by p.updated_at desc
limit 1;

-- fixture postgresql-77ddd06e48c8362d1877
SELECT 
  v.__destination_id                          AS df_building_id
FROM **FixtureVariable1** v
where v.building_id = @building_number

-- fixture postgresql-780623b312dfcb7ae3be
WITH d (key, area, value, display_type, notes) AS (
  VALUES
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '2000-01-01', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', '1', 'fixture', 'fixture'),
    ('fixture', 'fixture', 'fixture', 'fixture', 'fixture')
)
SELECT d.key,
       d.area,
       COALESCE(s.value, d.value) AS value,
       COALESCE(s.display_type, d.display_type) AS display_type,
       COALESCE(s.notes, d.notes) AS notes
FROM d
LEFT JOIN "**FixtureVariable1**" s
  ON UPPER(s.key) = d.key AND UPPER(s.area) = d.area;

-- fixture postgresql-b4cd7774cc101a550b57
SELECT v.__destination_id as product_id
FROM hss_cust12_part_product v
where v.sku = @sku

-- fixture postgresql-7816b66436d24ca79732
SELECT *
FROM **FixtureVariable1** v
where (v.__status & (2|4)) = 0
  and __destination_id is null
  and v.mapping_type = 'fixture'

-- fixture postgresql-7896bdb2aaaf22c93224
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
    on s.sku = t.sku or s.upc = t.sku
where (t.__status & 2) = 0

-- fixture postgresql-78e542dcb4fc72202de9
SELECT CASE
        WHEN o.source_name = 'fixture' THEN 'fixture' || REPLACE(order_name, 'fixture', 'fixture')
        ELSE REPLACE(order_name, 'fixture', 'fixture') END                     AS order_nbr,
      COALESCE(o.shipping_address_company, o.shipping_address_name) AS shipping_company,
      COALESCE(o.billing_address_company, o.billing_address_name)   AS billing_company,
      COALESCE(o.shipping_address_zip, '1')                     AS shipping_postalcode,
      COALESCE(o.billing_address_zip, '1')                      AS billing_postalcode,
      COALESCE(o.shipping_address_country_code, 'fixture')               AS shipping_country,
      COALESCE(o.billing_address_country_code, 'fixture')                AS billing_country
FROM __hss_shopify_sales_order o
WHERE o.__id = @__id

-- fixture postgresql-7919c25c9f074479446e
update __hss_sl_to_mag_ar_invoice_credit_memo
set __status = __status | 1
where __source_id = @inv_num
returning __source_id;

-- fixture postgresql-7923cbd4a7b2a19559a3
SELECT SUM(NULLIF(t.amount, '')::numeric)                                          AS payment_amount,
       SUM(NULLIF(t.presentment_amount, '')::numeric)                              AS payment_presentment_amount,
       ROUND(SUM(NULLIF(t.amount, '')::numeric)
               / NULLIF(SUM(NULLIF(t.presentment_amount, '')::numeric), 0), 10)    AS payment_exchange_rate
FROM **FixtureVariable1** t
WHERE EXISTS (SELECT 1
              FROM **FixtureVariable2** o
              WHERE o.order_id = t.order_id
                AND o.__id = @__id)
      AND lower(t.kind) = 'fixture'
      AND (t.status IS NULL OR t.status = '' OR lower(t.status) = 'fixture')

-- fixture postgresql-7955f8e6a3e4feab31a9
select to_char(to_timestamp(p.updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_shopify_sales_order_header p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-7986875ab4450519070a
SELECT 
  i.itemid, 
  t."name" as master_template_name
FROM "__hss_netsuite_item" i
left join "__hss_netsuite_mastertemplate" t on i.master_template = t.id 
where i.__id = @__id

-- fixture postgresql-7991584f6d8f4b29f0d8
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN v.product_id IS NOT NULL THEN v.__id END AS __destination_id,
      s.__source_id,
      s.b2c_stock,
      s.b2b_stock,
      v.product_id,
      v.inventory_quantity
FROM __hss_bc_product_stock s
      LEFT JOIN __hss_bc_product p ON p.item_no = s.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) v ON v.sku = s.item_no

-- fixture postgresql-79c4e0e269d15b8cd9f9
select value as starting_point
from __hss_profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-79e643391125eb43a70a
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_fulfilled_sales_orders" s
left join "__hss_shopify_sales_order" o on o.order_id = s.order_id
left join "__hss_acu_sales_orders" t on t.order_nbr = o.__destination_id
where lower(t.status) = 'fixture'

-- fixture postgresql-7a41eb53f07aca53a1f0
SELECT 
  hsc.__id                          AS hss_id,
  hsc.admin_id                      AS company_id, 
  hsc.external_id, 
  hsc.name, 
  hsc.created_at, 
  hsc.locations_count,
  sum(hscl.catalogs_count::numeric) as catalogs_count ,              
  array_to_string(array[
    'fixture' || COALESCE(hsc.admin_id, '') || 'fixture',
    'fixture' || COALESCE(hsc.external_id, '') || 'fixture',
    'fixture' || COALESCE(hsc.name, '') || 'fixture',
    'fixture' || COALESCE(hsc.locations_count, '') || 'fixture',
    'fixture' || COALESCE(hsc.created_at, '') || 'fixture'
  ], E'fixture') AS company_details
FROM **FixtureVariable1** hsc
LEFT JOIN **FixtureVariable2** hscl on hsc.admin_id = hscl.company_id
WHERE hsc.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (1800 * 1000))
  AND hsc.__first_updated_at > (EXTRACT(EPOCH FROM @created_at::date) * 1000)
GROUP BY hsc.__id, hsc.admin_id, hsc.external_id, hsc.name, hsc.locations_count, hsc.created_at
HAVING SUM(hscl.catalogs_count::numeric) = 0
    OR BOOL_AND(COALESCE(hscl.catalogs_id, '') IN ('', '{{ fixture_value }}'))
ORDER BY hsc.created_at DESC

-- fixture postgresql-7ab55082ce80f74da547
-- fixture
WITH active_customers AS (
  -- fixture
  SELECT c.cust_num, c.cust_seq, c.cust_type, c.account_name, c.customer_email_addr, c.active_for_data_integration,
    c.addr_1, c.addr_2, c.addr_3, c.addr_4, c.bill_to_country, c.bill_to_email, c.ship_to_email,
    c.county, c.city, c.state, c.zip, c.country, c.phone_1, c.phone_2, c.phone_3,
    c.default_ship_to, c.empl_name, c.name, c.internal_email_addr, c.external_email_addr, c.terms_code,
    c.credit_limit, c.order_credit_limit, c.der_posted_bal, c.der_order_bal, c.credit_hold, c.ind_dropship,
    c.record_date,
    -- fixture
    -- fixture
    CASE
      WHEN c.der_posted_bal::numeric > 0
        THEN c.der_posted_bal::numeric
      ELSE 0
    END                                                AS posted,
    -- fixture
    COALESCE(NULLIF(c.credit_limit,   '')::numeric, 0) AS credit,
    cc.__destination_id                                AS magento_customer_id
  FROM __hss_syteline_customers c
  -- fixture
    LEFT JOIN __hss_customers cc
        ON cc.cust_num = c.cust_num
        AND cc.cust_seq = c.cust_seq
        AND (cc.__status & 2) = 0
  WHERE (c.__status & 2) = 0
    AND c.cust_seq = '1'
    AND c.cust_type <> 'fixture'
    AND c.cust_num > @lastId
),

-- fixture
unsynced_order_customers AS (
  SELECT cp.cust_num
  FROM __hss_companies cp
  JOIN __hss_magento_sales_orders o
    ON o.company_id = cp.__destination_id
  -- fixture
  WHERE o.__destination_id IS NULL
    AND o.increment_id IS NOT NULL
    -- fixture
    AND o.__created_at > EXTRACT(EPOCH FROM (NOW() - INTERVAL 'fixture')) * 1000
    -- fixture
    AND NOT EXISTS (
      SELECT 1
      FROM __hss_syteline_conum s
      WHERE s.co_num = o.increment_id
    )
  -- fixture
  GROUP BY cp.cust_num
)

-- fixture
SELECT a.*,
  -- fixture
  a.posted AS syteline_total_balance,

  -- fixture
  (a.credit - a.posted) AS syteline_available_balance,

  -- fixture
  COALESCE(NULLIF(mc.credit_available, '')::numeric, 0) AS magento_available_balance,

  -- fixture
  (uo.cust_num IS NOT NULL)::int AS has_unsynced_sales_orders

FROM active_customers a

-- fixture
LEFT JOIN __hss_magento_credit_infors mc
  ON mc.customer_id = a.magento_customer_id AND (mc.__status & 2) = 0

-- fixture
LEFT JOIN unsynced_order_customers uo
  ON uo.cust_num = a.cust_num

-- fixture
ORDER BY a.cust_num
LIMIT @pageSize::numeric

-- fixture postgresql-7ab7db7fa1f4afb6d4cf
SELECT CASE WHEN v.customer_no IN (SELECT customer_no FROM schema_excluded_customers) THEN '1' ELSE '1' END AS is_excluded_customer
FROM __hss_ms_bc_customers v
where v.__id = @__id

-- fixture postgresql-7b26fd060f9522cd9a42
SELECT
  n.title,
  n.item_no,
  n.description
FROM "**FixtureVariable1**" n
WHERE n.title IN ('fixture', 'fixture')

-- fixture postgresql-7b3214ced04dadf84952
SELECT COALESCE(shopify.product_sku, bc.product_sku)                AS product_sku,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN ABS(CAST(shopify.shopify_stock AS int) -
                        CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0 THEN
                CONCAT('fixture', ABS(CAST(shopify.shopify_stock AS int) -
                                                  CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int))) END
            ],
          CONCAT(CHR(13), CHR(10))
      )                                                            AS issues,
      CASE
        WHEN bc.bc_stock IS NULL THEN '1'
        ELSE SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) END AS bc_stock,
      CASE
        WHEN shopify.shopify_stock IS NULL THEN '1'
        ELSE shopify.shopify_stock END                             AS shopify_stock,
      shopify.last_updated                                         AS shopify_last_updated,
      bc.last_updated                                              AS bc_last_updated,
      shopify.created_at,
      shopify.updated_at
FROM (SELECT DISTINCT spv.sku                                                                 AS product_sku,
                      CASE
                        WHEN spv.inventory_quantity IS NULL THEN '1'
                        ELSE spv.inventory_quantity END                                       AS shopify_stock,
                      '1'                                                                     AS bc_stock,
                      TO_CHAR(TO_TIMESTAMP(spv.__updated_at / 1000), 'fixture') AS last_updated,
                      spv.created_at,
                      spv.updated_at
      FROM __hss_shopify_product_variants spv
      WHERE spv.sku IS NOT NULL) AS shopify
      FULL OUTER JOIN
    (SELECT DISTINCT bcps.item_no                                                             AS product_sku,
                      '1'                                                                      AS shopify_stock,
                      CASE
                        WHEN bcps.b2b_stock IS NULL THEN '1'
                        ELSE bcps.b2b_stock END                                                AS bc_stock,
                      TO_CHAR(TO_TIMESTAMP(bcps.__updated_at / 1000), 'fixture') AS last_updated
      FROM __hss_bc_product_stock bcps
      WHERE bcps.item_no IS NOT NULL) AS bc
    ON shopify.product_sku = bc.product_sku
WHERE (
  (@created_at IS NULL AND @updated_at IS NULL)
    OR shopify.created_at > @created_at
    OR (shopify.created_at = @created_at AND shopify.updated_at > @updated_at)
    OR (shopify.created_at = @created_at AND shopify.updated_at = @updated_at AND shopify.product_sku > @product_sku)
  )
  AND
ABS(CAST(shopify.shopify_stock AS int) -
    CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0
ORDER BY shopify.created_at, shopify.updated_at
LIMIT @__limit;

-- fixture postgresql-7b987774dc1400656a62
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS stock_items_page_size
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-7bd2aeeb694d61d2add5
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_spf_acu_sales_order_details" s
left join "__hss_spf_sales_order_tax_lines" t on t.order_id = s.order_id

-- fixture postgresql-7c210d7d0372128a3561
SELECT p.__source_id                       AS bc_product_id,
      v.id                                AS shopify_product_id,
      COALESCE(p.item_no, '')             AS sku,
      MAX(COALESCE(p.rrp_gbp_price, '1')) AS price,
      MAX(COALESCE(p.unit_price, '1'))    AS gbp_price
FROM __hss_bc_product p
      LEFT JOIN __hss_shopify_product_variants v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
  GROUP BY p.__source_id, p.item_no, v.id, v.updated_at
ORDER BY v.updated_at DESC
limit 1

-- fixture postgresql-7c3811ed05ec501fae82
WITH selected_order AS (
  SELECT
    s.order_id,
    LOWER(
      CASE
        WHEN s.email IS NULL THEN NULL
        WHEN s.email LIKE 'fixture'
          THEN CONCAT(SPLIT_PART(s.email::text, 'fixture', 1), 'fixture', SPLIT_PART(s.email::text, 'fixture', 2))
        ELSE s.email
      END
    ) AS normalized_email
  FROM "**FixtureVariable1**" s
  WHERE s.__id = @hss_id::uuid
    AND s.shipping_lines_source ILIKE 'fixture'
)
SELECT
  o.order_id,
  CONCAT_WS(
    E'fixture',
    NULLIF(@error_message_missing_customer, ''),                                   -- fixture
    CASE
      WHEN c.customer_no IS NULL
        THEN 'fixture' || COALESCE(o.normalized_email, 'fixture')
      ELSE NULL
    END
  ) AS error_message_missing_customer
FROM selected_order o
LEFT JOIN "**FixtureVariable2**" c
  ON LOWER(c.email) = o.normalized_email;

-- fixture postgresql-7c6396a15bce5189800d
SELECT order_name
FROM __hss_audit_orders_not_syncing
WHERE (__status & 2) = 0
  AND __last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                      FROM __hss_audit_orders_not_syncing_daily_summaries)
ORDER BY order_name;

-- fixture postgresql-7c6d928a1410773668a9
SELECT v.customer_number as webshop_customer_no
FROM "**FixtureVariable1**" v
WHERE v.country_code = (
        CASE
          WHEN COALESCE(@shipping_address_country_code, @billing_address_country_code) = 'fixture'
            THEN 'fixture'
          ELSE 'fixture'
        END
    ) AND v.__is_enabled = true

-- fixture postgresql-7c9d2f201f2877d6d85d
SELECT TO_CHAR(TO_TIMESTAMP(system_modified_at, 'fixture') - INTERVAL 'fixture', 'fixture') AS last_datetime_modified
FROM __hss_bc_customers
WHERE system_modified_at IS NOT NULL
ORDER BY TO_TIMESTAMP(system_modified_at, 'fixture') DESC
LIMIT 1;

-- fixture postgresql-7ca44d84e66ca3ccfd66
SELECT 
   __id as hss_id,
   shipmentid, 
   customer_id,
   consigneecountry,
   record_date,
   shipdate,
   status,
   __pushed_notes as pushed_notes
 FROM "__hss_syteline_shipments" v
 WHERE 
     (
         v.__destination_id IS NULL
         OR (v.__destination_id != '{}' AND v.__destination_id != 'fixture' AND v.__status & 1 > 0)
         OR v.__is_valid = FALSE
     )
     AND v.__status & 2 = 0
     AND v.__status & 4 = 0
     AND v.__created_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
     AND v.record_date::timestamptz >= '2000-01-01' -- fixture
     AND v.record_date::date >= @record_date::date
 ORDER BY __created_at ASC
 LIMIT 100;

-- fixture postgresql-7ca856edc17c2eca62d0
select p.record_date
from __hss_syteline_products p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-7cdb5547153dc351ff3b
SELECT s.__id AS __from_id,
      s.__id,
      CASE
        WHEN r.shopify_resource = 'fixture'
          AND r.shopify_key = 'fixture'
          AND p.title IS NOT NULL
          THEN s.__id
        WHEN r.shopify_resource = 'fixture'
          AND r.shopify_key = 'fixture'
          AND p.description IS NOT NULL
          AND p.description_html IS NOT NULL
          THEN s.__id
        WHEN r.shopify_resource = 'fixture'
          AND m.value IS NOT NULL
          AND m.__destination_id IS NOT NULL
          AND m.__destination_id != '{}'
          THEN s.__id
        END  AS __destination_id
FROM __hss_ms_bc_item_translation s
      LEFT JOIN schema_translation_resource_mapping r
                ON r.bc_variant_code = s.variant
      LEFT JOIN __hss_shopify_product_variants v
                ON v.sku = s.item_no
                  AND (v.__status & 2) = 0
      LEFT JOIN __hss_shopify_products p
                ON v.product_id = p.id
      LEFT JOIN __hss_hs_spf_product_metafields m
                ON m.sku = s.item_no
                  AND m.key = r.shopify_key

-- fixture postgresql-7d0c9b6824d254386aaf
SELECT 
    id,
    entity_id,
    entity_type,
    job_type,
    created_at,
    execute_at,
    execution_status,
    message,
    retry_at
FROM "__hx_jobs_queue_history"
WHERE 
    entity_type = 'fixture'
ORDER BY created_at DESC

-- fixture postgresql-7d110a7bdf9c12269f4b
SELECT
  (SELECT t.acumatica_terms_id
     FROM "**FixtureVariable1**" t
    WHERE UPPER(TRIM(t.df_terms)) = UPPER(TRIM(@terms))
    ORDER BY t.acumatica_terms_id
    LIMIT 1)                                              AS acu_terms_id,
  (SELECT COALESCE(json_agg(json_build_object(
            'fixture', r.df_revenue_account_id,
            'fixture',     r.acumatica_account))::text, '{}')
     FROM "**FixtureVariable2**" r) AS account_mappings,
  (SELECT COALESCE(json_agg(json_build_object(
            'fixture',           i.df_item_type,
            'fixture', i.acumatica_inventory_id))::text, '{}')
     FROM "**FixtureVariable3**" i) AS item_type_mappings,
  (SELECT p.value
     FROM "**FixtureVariable4**" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_uom,
  (SELECT p.value
     FROM "**FixtureVariable4**" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_location_id,
  (SELECT p.value
     FROM "**FixtureVariable4**" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_subaccount,
  (SELECT p.value
     FROM "**FixtureVariable4**" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_revenue_account,
  (SELECT p.value
     FROM "**FixtureVariable4**" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                              AS default_hold;

-- fixture postgresql-7d1e697c414f12ed2094
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acu_non_stock_items p
order by p.last_modified_date_time::timestamptz desc
limit 1;

-- fixture postgresql-7d203decb2bdc9983938
SELECT
    format(
        'fixture',
        COALESCE(v.shipping_address_address1, ''),
        COALESCE(v.shipping_address_address2, ''),
        COALESCE(v.shipping_address_city, ''),
        COALESCE(v.shipping_address_postcode, ''),
        COALESCE(v.shipping_address_region, ''),
        COALESCE(v.shipping_address_country, ''),
        COALESCE(v.shipping_address_company, ''),
        COALESCE(v.shipping_address_telephone, '')
    ) AS order_shipping_address_details
FROM **FixtureVariable1** v
WHERE v.__id = @hss_id::uuid;

-- fixture postgresql-7d2961c4409c55984615
select v.__id as __from_id,
  i.__id as __oiid, i.item_product_id, 
  p.sku as item_sku, 
  -- fixture
  i.item_qty_ordered , i.item_price , i.item_product_type ,
  i.__id,
  p.__source_id as __destination_id
from __hss_magento_sales_orders v
left join (
    select 
      s.__id,
      s.increment_id,
      s.item_product_id, 
      s.item_sku, 
      case when t.__id is null then s.item_qty_ordered else t.item_qty_ordered end as item_qty_ordered, 
      case when t.__id is null then s.item_price else t.item_price end as item_price, 
      s.item_product_type
    from __hss_magento_sales_order_items s
    left join __hss_magento_sales_order_items t on t.increment_id = s.increment_id and t.item_sku = s.item_sku and t.item_product_type = 'fixture'
    where (s.item_product_type = 'fixture' or s.item_product_type = 'fixture')
) i on i.increment_id = v.increment_id
left join "__hss_acumatica_to_magento_product" p on (p."__destination_id" = i.item_product_id or UPPER(p.sku) = UPPER(i.item_sku))
  and (i.item_product_type = 'fixture' or i.item_product_type = 'fixture') and (p.__status & 2 = 0)

-- fixture postgresql-7d309b45a1d0a296ceed
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN s.total_tax::numeric::float > 0.00 AND t.__id IS NULL 
        THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.total_tax::numeric::float = 0.00 AND t.__id IS NOT NULL 
        THEN 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_tax_lines
FROM __hss_shopify_sales_order s
FULL OUTER JOIN __hss_shopify_sales_order_tax t ON t.order_id = s.order_id
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-7dac7ed73178bb4079b3
SELECT value AS limit
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sleep
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS root_filter
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-7dacaf014cf59b27c70b
SELECT
  f.__id AS __from_id,
  f.__id AS __id,
  CASE
    WHEN r.customer_no IS NOT NULL
      OR f.total_tax::numeric = 0
      OR t.country_code IS NULL
      OR (f.total_tax::numeric > 0 AND t.tax_sku IS NOT NULL)
    THEN f.__id
  END AS __destination_id
FROM (
  SELECT s.*,
    array_cat(
      array_remove(regexp_split_to_array(LOWER(COALESCE(s.tags, '')), 'fixture'), ''),
      array_remove(regexp_split_to_array(LOWER(COALESCE(s.custom_attributes, '')), 'fixture'), '')
    ) AS concatenated_tags
  FROM "**FixtureVariable1**" s
) f
LEFT JOIN "**FixtureVariable2**" a ON a.order_id = f.order_id
LEFT JOIN "**FixtureVariable3**" t ON t.state_code = COALESCE(f.shipping_address_province_code, f.billing_address_province_code)
LEFT JOIN "**FixtureVariable4**" r ON r.__status & (2|4) = 0 AND r.app_id = a.app_id AND f.concatenated_tags @> ARRAY[LOWER(TRIM(r.customer_name))]

-- fixture postgresql-7dc013c73bc5cc2b30cc
SELECT t. FROM "**FixtureVariable1**_vrr_payments" as t
WHERE t.__id = uuid(@id)

-- fixture postgresql-7dd2a59a40fb729b0f5e
SELECT
  o.order_id                        AS order_id,
  m.shopify_tracking_company        AS tracking_company
FROM **FixtureVariable1** v
      LEFT JOIN **FixtureVariable2** o
                ON v.order_nbr = o.__destination_id
      LEFT JOIN **FixtureVariable3** s
                ON s.order_nbr = v.order_nbr
      LEFT JOIN **FixtureVariable4** m
                ON v.ship_via = m.acumatica_shipping_method
WHERE v.__id = @__id

-- fixture postgresql-7dddc21f8787c5975d11
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_non_stock_items p
order by p.last_modified_date_time::timestamptz desc
limit 1;

-- fixture postgresql-7deaef50a396b047385e
select value as order_type
from __hss__profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-7e3158bf08ce4dfe50a4
SELECT
    format(
        'fixture',
        COALESCE(v.billing_address_address1, ''),
        COALESCE(v.billing_address_address2, ''),
        COALESCE(v.billing_address_city, ''),
        COALESCE(v.billing_address_postcode, ''),
        COALESCE(v.billing_address_region, ''),
        COALESCE(v.billing_address_country, ''),
        COALESCE(v.billing_address_company, ''),
        COALESCE(v.billing_address_telephone, '')
    ) AS order_billing_address_details
FROM **FixtureVariable1** v
WHERE v.__id = @hss_id::uuid;

-- fixture postgresql-7e523fde2fbf59110440
SELECT
  n.title,
  n.item_no,
  COALESCE(i.description, n.description) AS description
FROM "schema_non_item_skus" n
LEFT JOIN "__hss_ms_bc_items" i
  ON n.item_no = i.item_no
WHERE n.title IN ('fixture', 'fixture')

-- fixture postgresql-7e72ed614cb03594fbd7
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN p.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_shipping_info_mapping s
      LEFT JOIN __hss_bc_product b ON s.sku = b.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-7e9c02c3156f52e5bf0c
SELECT t.item_no                                                           AS sku,
      CASE
        WHEN c.shopify_resource = 'fixture' THEN s.admin_graphql_api_id
        WHEN c.shopify_resource = 'fixture'
          THEN 'fixture' || m.__destination_id::text END AS resource_id,
      l.language_code_2                                                   AS locale,
      c.shopify_key                                                       AS key,
      t.maileg_description                                                AS value,
      CASE
        WHEN c.shopify_resource = 'fixture' AND c.shopify_key = 'fixture' THEN s.title
        WHEN c.shopify_resource = 'fixture' AND c.shopify_key = 'fixture' THEN s.body_html
        WHEN c.shopify_resource = 'fixture' THEN m.value
        END                                                               AS original_content,
      SUBSTR(CAST(SHA256(CAST((CASE
                                  WHEN c.shopify_resource = 'fixture' AND c.shopify_key = 'fixture' THEN s.title
                                  WHEN c.shopify_resource = 'fixture' AND c.shopify_key = 'fixture' THEN s.body_html
                                  WHEN c.shopify_resource = 'fixture' THEN m.value
        END) AS bytea)) AS varchar), 3, 64)                               AS encrypted_content
FROM __hss_bc_product_translations t
      LEFT JOIN (SELECT p.admin_graphql_api_id, p.title, p.body_html, v.sku
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v
                                  ON p.id = v.product_id) s
                ON t.item_no = s.sku
      LEFT JOIN schema_variant_code_mapping c
                ON c.bc_variant_code = t.variant
      LEFT JOIN __hss_bc_product_metafields m
                ON m.item_no = t.item_no AND m.key = c.shopify_key
      LEFT JOIN schema_language_code_mapping l
                ON l.language_code_3 = t.languagecode
WHERE s.admin_graphql_api_id IS NOT NULL
  AND s.title IS NOT NULL
  AND s.body_html IS NOT NULL
  AND t.maileg_description IS NOT NULL
  AND c.bc_variant_code IS NOT NULL
  AND t.languagecode != 'fixture'
  AND t.item_no = @item_no

-- fixture postgresql-7eafc701c6cd34d6d1ed
select value as order_type
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-a188c2f8f89a2e4ca7c8
SELECT 
    rp.*,
    CASE WHEN rp.channel_count != '1' and rp.web_item = 'fixture' then 'fixture' ELSE
    CASE WHEN rp.channel_count != '1' and rp.web_item = 'fixture' then 'fixture' END END
    AS issue
FROM (
    SELECT 
        s.sku,
        s.channel_count,
        r.web_item
    FROM __hss_sp_products s
    INNER JOIN hss_cust12_product r ON r.sku = s.sku AND (r.__status & 2) = 0
    ) rp
WHERE (rp.channel_count != '1' and rp.web_item = 'fixture') OR rp.channel_count != '1' and rp.web_item = 'fixture'

-- fixture postgresql-7ede2ceb89ddaf69b5c0
SELECT *
FROM **FixtureVariable1** v
WHERE v.__status & 2 = 0

-- fixture postgresql-7f07fface87c6bd1c970
(SELECT UPPER(TRIM(a.inventory_id)) FROM "__hss_acu_stock_items" a
 WHERE a.inventory_id IS NOT NULL AND (a.__status & 2) <> 2)

-- fixture postgresql-7f71344fba96d4a59b44
SELECT m.shipping_agent_code
FROM "**FixtureVariable1**" m
WHERE m.__status & 2 = 0
  AND m.shopify_shipping_title <> ''
  AND (m.shopify_shipping_title = @shipping_lines_title::text
    OR (lower(m.match_type) = 'fixture' AND starts_with(@shipping_lines_title::text, m.shopify_shipping_title)))
  AND (coalesce(nullif(m.country_code, ''), '*') = '*' OR upper(m.country_code) = @shipping_address_country_code::text)
ORDER BY length(m.shopify_shipping_title) DESC, coalesce(nullif(m.country_code, ''), '*') = '*'
LIMIT 1

-- fixture postgresql-7f7f0ae9036f19919a5f
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.faire_customer_id = s.retailer_id

-- fixture postgresql-7fcf1874e83ecf2248a9
SELECT ROUND(NULLIF(o.total_price, '')::numeric
               / NULLIF(NULLIF(o.total_price_presentment, '')::numeric, 0), 10) AS order_exchange_rate
FROM __hss_shopify_sales_order o
WHERE o.__id = @__id

-- fixture postgresql-7fe1e952df1252cd4777
SELECT CASE WHEN LOWER(v.payment_gateway_names) LIKE 'fixture' AND v.shipping_address_country_code = 'fixture'
        THEN COALESCE(NULLIF((SELECT s.value
                              FROM **FixtureVariable1** s
                              WHERE UPPER(s.area) = 'fixture'
                                AND UPPER(s.key) = 'fixture'
                              LIMIT 1), ''), '1')
      ELSE COALESCE(wc.customer_number,
                    CASE WHEN NULLIF(TRIM(COALESCE(v.shipping_address_country_code, '')), '') IS NULL
                           THEN COALESCE(NULLIF((SELECT s.value
                                                 FROM **FixtureVariable1** s
                                                 WHERE UPPER(s.area) = 'fixture'
                                                   AND UPPER(s.key) = 'fixture'
                                                 LIMIT 1), ''), '1')
                      END) END                                        AS so_header_customer_no
FROM "**FixtureVariable2**" v
      LEFT JOIN "**FixtureVariable3**" wc
                ON wc.country_code = COALESCE(v.shipping_address_country_code, v.billing_address_country_code)
                and wc.__is_enabled = true
WHERE v.__id = @__id

-- fixture postgresql-7ff535a8c4ea4de119bb
select
    s.__id as __from_id,
    s.__id,
    s.__destination_id
from "__hss_shopify_sales_order" s
left join "__hss_profile_settings" ps
    on upper(ps.key) = 'fixture'
    and upper(ps.area) = 'fixture'
where (
    trim(ps.value) ~ 'fixture'
    and s.created_at::timestamptz >= now() - trim(ps.value)::int * interval 'fixture'
) or (
    (ps.value is null or trim(ps.value) !~ 'fixture')
    and s.created_at::timestamptz <= now()
)

-- fixture postgresql-803a31ef41bca151f98b
SELECT id FROM __hss_magento_ar_finance_charges ORDER BY CAST(id AS int) DESC LIMIT 1

-- fixture postgresql-804c8dff9bab9af24c24
SELECT invoice
FROM __hss_tiremaster_completed_invoice_line_items i
ORDER BY i.invoice::numeric DESC
LIMIT 1;

-- fixture postgresql-804e5f06497a5686a597
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_spf_refunded_sales_order_transactions
  ADD COLUMN IF NOT EXISTS presentment_amount   varchar(10000),
  ADD COLUMN IF NOT EXISTS presentment_currency varchar(10000);

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_spf_refunded_sales_orders
  ADD COLUMN IF NOT EXISTS total_price_presentment varchar(10000);

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_shopify_sales_order
  ADD COLUMN IF NOT EXISTS total_price_presentment varchar(10000);

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

ALTER TABLE __hss_shopify_sales_order_transactions
  ADD COLUMN IF NOT EXISTS presentment_amount   varchar(10000),
  ADD COLUMN IF NOT EXISTS presentment_currency varchar(10000);

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
ALTER TABLE __hss_audit_orphan_inventory_items_summaries RENAME COLUMN collected_date TO collected_timestamp;
ALTER TABLE __hss_audit_orphan_inventory_items_summaries RENAME COLUMN mismatch_summary TO comment;

ALTER TABLE __hss_audit_orphan_inventory_items_summaries
  ADD COLUMN IF NOT EXISTS collected_datetime varchar(64);

-- fixture
-- fixture
ALTER TABLE __hss_audit_orphan_inventory_items_summaries
  ALTER COLUMN collected_timestamp TYPE varchar(256) USING collected_timestamp::text,
  ALTER COLUMN collected_datetime  TYPE varchar(64)  USING collected_datetime::text,
  ALTER COLUMN comment             TYPE text         USING comment::text;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
UPDATE __hss_audit_orphan_inventory_items_summaries
   SET collected_datetime  = coalesce(collected_datetime, collected_timestamp || 'fixture'),
       collected_timestamp = (extract(epoch from collected_timestamp::date) * 1000)::bigint::text
 WHERE collected_timestamp ~ 'fixture';

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture


-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

-- fixture
-- fixture
-- fixture
-- fixture
DO $$
BEGIN
  IF to_regclass('fixture') IS NOT NULL THEN
    ALTER TABLE __hss_audit_available_inventory_mismatch_summary
      ADD COLUMN IF NOT EXISTS collected_timestamp varchar(256),
      ADD COLUMN IF NOT EXISTS collected_datetime  varchar(64),
      ADD COLUMN IF NOT EXISTS comment             text;

    ALTER TABLE __hss_audit_available_inventory_mismatch_summary
      ALTER COLUMN collected_timestamp TYPE varchar(256) USING collected_timestamp::text,
      ALTER COLUMN collected_datetime  TYPE varchar(64)  USING collected_datetime::text,
      ALTER COLUMN comment             TYPE text         USING comment::text;
  END IF;
END $$;

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-8057d2a3ffe8f5b735f4
UPDATE **FixtureVariable1** AS soc
SET __destination_id = NULL
FROM (SELECT customer_id, magento_customer_id, email, created_by_id
        FROM **FixtureVariable2**
       WHERE __id::text = @customer_item_id) gi
WHERE COALESCE(soc.__destination_id, '') NOT IN ('', '{}')
  AND soc.__destination_id <> gi.customer_id
  AND soc.__status & 2 = 0
  AND gi.created_by_id = (SELECT value FROM **FixtureVariable3**
        WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture' LIMIT 1)
  AND CASE WHEN COALESCE(gi.magento_customer_id, '1') NOT IN ('', '1')
           THEN COALESCE((SELECT CASE WHEN sc.magento_customer_id NOT LIKE 'fixture'
                                      THEN sc.magento_customer_id ELSE '' END
                            FROM **FixtureVariable4** sc
                           WHERE sc.id = soc.customer_id LIMIT 1), '') = gi.magento_customer_id
           ELSE COALESCE((SELECT sc.magento_customer_id
                            FROM **FixtureVariable4** sc
                           WHERE sc.id = soc.customer_id LIMIT 1), '') = ''
                AND LOWER(soc.email) = LOWER(gi.email) END
RETURNING soc.__id;

-- fixture postgresql-806ed7de469d3c31c5f9
SELECT value AS limit
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_name
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_date
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-807ef9cb444add4b5207
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS stock_items_page_size
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-80ac81a26a7bc3e84d8f
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id

-- fixture postgresql-80ea34eee4f3397ec333
SELECT v.__id                                                                                                     AS __from_id,
      o.__id,
      CASE
        WHEN o.__destination_id != '{}' AND o.__destination_id IS NOT NULL
          THEN o.__destination_id END                                                                            AS __destination_id
FROM "__hss_magento_sales_order_items" v
      LEFT JOIN "__hss_magento_sales_orders" o ON o.increment_id = v.increment_id

-- fixture postgresql-811aa6a3ed796da8ade5
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable1**" t on t.__id = s.__id
where t.__destination_id is not null or t.value is not null

-- fixture postgresql-817fef5db572626f45ef
SELECT value AS limit
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sleep
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-81aadb91801d605d5393
SELECT sic.item_category_code
FROM schema_included_item_category sic
WHERE sic.item_category_code = @item_category_code

-- fixture postgresql-81d9786f600888ec0782
SELECT o.order_id as order_id,
      o.order_name as order_name,
      o.created_at as created_at,
      o.processed_at as processed_at,
      o.cancelled_at as cancelled_at,
      o.cancel_reason as cancel_reason,
      o.fulfillment_status as fulfillment_status,
      o.financial_status as financial_status,
      o.fulfillments_shipment_status as fulfillments_shipment_status
FROM __hss_shopify_sales_order o
WHERE o.created_at::timestamptz < NOW()::timestamptz - INTERVAL 'fixture'
  AND o.__destination_id IS NULL
  AND o.cancelled_at IS NULL
ORDER BY order_name DESC
LIMIT @__limit

-- fixture postgresql-82270ab889a8f9ef0b6d
WITH target_shipment AS (
  -- fixture
  SELECT s.shipment_nbr
  FROM **FixtureVariable1** s
  WHERE s.__id = @__id
),
ship_contents AS (
  -- fixture
  SELECT c.*
  FROM **FixtureVariable2** c
  JOIN target_shipment ts ON ts.shipment_nbr = c.shipment_nbr
),
orders AS (
  -- fixture
  SELECT sc.*, o.order_id
  FROM ship_contents sc
  JOIN **FixtureVariable3** o
    ON o.order_name = sc.order_nbr
),
open_fulfillments AS (
  -- fixture
  SELECT
    i.order_id,
    i.variant_id,
    i.fulfillment_order_line_item_id,
    i.fulfillable_quantity
  FROM **FixtureVariable4** i
  WHERE LOWER(i.status) = 'fixture'
)

SELECT i.fulfillment_order_line_item_id                                   AS fulfillment_order_line_items_id,
  LEAST(o_c.quantity::numeric, i.fulfillable_quantity::numeric)::integer  AS item_quantity
FROM orders o_c
JOIN open_fulfillments i
  ON i.order_id = o_c.order_id
WHERE EXISTS (
  -- fixture
  SELECT 1
  FROM **FixtureVariable5** v
  WHERE v.id  = i.variant_id
    AND v.sku = o_c.inventory_id
);

-- fixture postgresql-823ee3378c24951fc64e
SELECT m.bc_sales_code AS bc_sales_code,
       sc.id           AS catalog_id,
       sc.title        AS catalog_title
FROM **FixtureVariable1** m
      LEFT JOIN **FixtureVariable2** sc
                ON sc.id = m.shopify_catalog_id AND LOWER(sc.status) = 'fixture'

-- fixture postgresql-824b694ff41ce75c683a
(SELECT 1
 FROM "__hss_shopify_sales_order" o
 WHERE o.order_id = s.order_id
   AND NULLIF(o.cancelled_at, '') IS NOT NULL
 LIMIT 1)

-- fixture postgresql-8268b75fe6b691f4be4e
WITH cte AS (SELECT p.item_no AS sku,
                    sp.shopify_product_id,
                    sp.shopify_variant_id,
                    sc.currency,
                    psp.sales_code,
                    sc.price_list_id,
                    CASE
                      WHEN psp.unit_price IS NOT NULL
                        THEN REPLACE(REPLACE(psp.unit_price, '.', ''), ',', '.')
                      ELSE '1'
                      END     AS price_amount
            FROM schema_sales_code_mapping m
                    LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
                    LEFT JOIN __hss_bc_product_sales_prices psp ON m.bc_sales_code = psp.sales_code
                    LEFT JOIN __hss_bc_product p ON p.item_no = psp.item_no
                    LEFT JOIN (SELECT p.id  AS shopify_product_id,
                                      v.sku AS sku,
                                      v.id  AS shopify_variant_id
                              FROM __hss_shopify_products p
                                      LEFT JOIN __hss_shopify_product_variants v
                                                ON p.id = v.product_id) sp
                              ON sp.sku = p.item_no
            WHERE p.item_no = @item_no
              AND m.bc_sales_code = @sales_code)
SELECT *
FROM cte
UNION ALL
SELECT DISTINCT cte.sku                AS sku,
                cte.shopify_product_id AS shopify_product_id,
                cte.shopify_variant_id AS shopify_variant_id,
                sc.currency            AS currency,
                m.bc_sales_code        AS sales_code,
                sc.price_list_id       AS price_list_id,
                '1'                    AS price_amount
FROM cte
      LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = 'fixture'
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
WHERE cte.sku = @item_no
  AND cte.sales_code = @sales_code

-- fixture postgresql-82a59b935e04bcee845d
SELECT o.order_name || 'fixture' || o.refund_id            AS order_document_name,
       o.currency                                     AS order_currency,
       o.presentment_currency                         AS order_presentment_currency,
       NULLIF(o.total_refund, '')::numeric            AS order_document_total,
       NULLIF(o.total_price, '')::numeric             AS order_rate_shop,
       NULLIF(o.total_price_presentment, '')::numeric AS order_rate_presentment,
       p.paid                                         AS order_paid,
       p.paid_presentment                             AS order_paid_presentment,
       p.transactions                                 AS order_paid_transactions
FROM __hss_spf_refunded_sales_order_transactions t
      JOIN __hss_spf_refunded_sales_orders o ON o.refund_id = t.refund_id
      LEFT JOIN LATERAL (
        SELECT SUM(NULLIF(x.amount, '')::numeric)             AS paid,
               SUM(NULLIF(x.presentment_amount, '')::numeric) AS paid_presentment,
               string_agg('fixture' || COALESCE(x.gateway, '') || 'fixture' || COALESCE(x.amount, '') || 'fixture'
                            || COALESCE(x.presentment_amount, '') || 'fixture', E'fixture' ORDER BY x.processed_at) AS transactions
        FROM __hss_spf_refunded_sales_order_transactions x
        WHERE x.refund_id = t.refund_id AND lower(x.kind) = 'fixture' AND (x.status IS NULL OR x.status = '' OR lower(x.status) = 'fixture')
      ) p ON true
WHERE t.__id = @__id

-- fixture postgresql-82ba0bbd6bc73b1dd4d5
SELECT *
FROM __hss_ms_bc_item_bonded_stock v
where v.item_no = @item_no

-- fixture postgresql-83044b9e37f5f64aab9c
with excluded_orders as (
  select distinct l.order_id
  from "**FixtureVariable1**" l
  join "**FixtureVariable2**" e on e.item_no = l.sku and e.__status & 2 = 0
  where l.__status & 2 = 0
)
select
  s.__id as __from_id,
  s.__id,
  s.order_id as __destination_id
from "**FixtureVariable3**" s
where not exists (select 1 from excluded_orders x where x.order_id = s.order_id)

-- fixture postgresql-83810a7d87032aa2b1b8
SELECT s.value AS default_shipping_agent_code
FROM __hss_profile_settings s
WHERE UPPER(s.area) = 'fixture'
  AND UPPER(s.key) = 'fixture'
LIMIT 1

-- fixture postgresql-83b6c633b2570b3f3026
select to_char(to_timestamp(p.updated_at, 'fixture') - interval 'fixture', 'fixture') as updated_at
from __hss_spf_inventory_items p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-83f432d0fdba4b867761
select to_char(t.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from "__hss_magento_sales_orders" t
where t.updated_at is not null
order by t.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-8434d1ea7885712d8c42
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(s.shipping_address_address1, '') || 'fixture' || COALESCE(s.shipping_address_address2, '') || 'fixture' || COALESCE(s.shipping_address_city, '') || 'fixture' || COALESCE(s.shipping_address_zip, '') || 'fixture' || COALESCE(s.shipping_address_province, '') || 'fixture' || COALESCE(s.shipping_address_country, '') || 'fixture' || COALESCE(s.shipping_address_company, '') || 'fixture' || COALESCE(s.shipping_address_phone, '') || 'fixture' || COALESCE(s.shipping_address_country_code, '') || 'fixture' || COALESCE(s.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.display_financial_status, '') || 'fixture' || COALESCE(s.display_fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping_price, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture',
    'fixture' || E'fixture'  || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.sku, '') || 'fixture' || COALESCE(li.original_unit_price_presentment, '') || 'fixture' || COALESCE(li.quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** li ON s.order_id = li.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND s.__created_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    -- fixture
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
    AND (
      (@customer_currency IS NULL OR @customer_currency = '' OR @customer_currency = 'fixture')
      OR (
        (
          POSITION('fixture' IN @customer_currency) = 0 
          AND s.currency = @customer_currency
        )
        OR (
          POSITION('fixture' IN @customer_currency) > 0 
          AND s.currency != SUBSTRING(@customer_currency, 2)
        )
      )
    )
    AND (
        s.tags NOT LIKE 'fixture'
        OR s.tags IS NULL
    )
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-844cbec6c5bb495a6343
SELECT 
  s.magento_customer_category_name,
  s.netsuite_customer_category_id
FROM "__hss_magento_customer" c
join "__hss_magento_customer_custom_attribute" a on c.id = a.customer_id and a.attribute_code = 'fixture'
join "__hss_schema_customer_category" s on s.magento_customer_category_id = a.value 
where c.__id = @__id

-- fixture postgresql-849afcfbd11a2f857710
select product_id as id
from "**FixtureVariable1**" pl
where pl._id = listing_id
limit 1;

-- fixture postgresql-84bc851f3212e0200a38
SELECT value AS limit
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sleep
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS root_filter
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-9601fc9c0e9bfaa82572
select p.attribute_id
from hss_cust12_product_single_attribute p
where p.attribute_code = 'fixture' and p.sku = @sku
limit 1;

-- fixture postgresql-85451cba2b2915d54607
select p.sku
from hss_quarter_product p

-- fixture postgresql-8572ddc867870ea35ffa
select coalesce(nullif(max(value), ''), '{{ fixture_value }}') as page_size
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-858bc66bbc35a26480a0
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_inventory_items" s
left join "__hss_reference_warehouse_mappings" t
    on t.shopify_warehouse_id = s.location_id
where (s.__status & 2) = 0 and upper(t.warehouse_code) != 'fixture'

-- fixture postgresql-85ae038d5eba34490921
WITH cte AS (SELECT p.item_no      AS sku,
                    sp.shopify_product_id,
                    sc.currency,
                    psp.sales_code,
                    sc.publication_id,
                    CASE
                      WHEN ((psp.sales_code != 'fixture') OR (psp.sales_code = 'fixture' AND p.not_uk = 'fixture'))
                        AND p.b2b = '1'
                        AND p.active = '1'
                        AND (CAST(REPLACE(REPLACE(psp.unit_price, '.', ''), ',', '.') AS numeric) > 0)
                        THEN '1'
                      ELSE '1' END AS b2b
            FROM schema_sales_code_mapping m
                    LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
                    LEFT JOIN __hss_bc_product_sales_prices psp ON m.bc_sales_code = psp.sales_code
                    LEFT JOIN __hss_bc_product p ON p.item_no = psp.item_no
                    LEFT JOIN (SELECT p.id  AS shopify_product_id,
                                      v.sku AS sku,
                                      v.id  AS shopify_variant_id
                              FROM __hss_shopify_products p
                                      LEFT JOIN __hss_shopify_product_variants v
                                                ON p.id = v.product_id) sp
                              ON sp.sku = p.item_no
            WHERE p.item_no = @item_no)
SELECT *
FROM cte
UNION ALL
SELECT DISTINCT cte.sku                                       AS sku,
                cte.shopify_product_id                        AS shopify_product_id,
                sc.currency                                   AS currency,
                m.bc_sales_code                               AS sales_code,
                sc.publication_id                             AS publication_id,
                '1'                                           AS b2b
FROM cte
      LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = 'fixture'
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
WHERE cte.sku = @item_no

-- fixture postgresql-85f1e5a11d0dae791840
select to_char(t.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from "__hss_magento_customers" t
where t.updated_at is not null
order by t.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-85fe68c65024892dbae3
select 
  s.__id as __from_id,
  s.__id,
  CASE
    WHEN s.isinactive = 'fixture' THEN s.__id
    WHEN s.isinactive = 'fixture' THEN 
        CASE 
            WHEN t.sku IS NOT NULL THEN s.__id
            ELSE NULL
        END 
    END as __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t ON t.sku = s.itemid

-- fixture postgresql-8617dfc35d0b37e66ad2
SELECT o.__id AS __from_id,
      o.__id,
      p.__id AS __destination_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** l ON o.order_id = l.order_id
LEFT JOIN **FixtureVariable3** p ON lower(l.line_item_sku) = lower(p.inventory_id) and p.item_status = 'fixture'
WHERE l.line_item_id IS NOT NULL

-- fixture postgresql-864c9f1315929a793697
WITH cte AS (SELECT hsc.display_name                        as shopify_customer_name,
                    ARRAY_TO_STRING(
                        ARRAY [
                          CASE
                            WHEN hmbc.email IN (SELECT email
                                                FROM **FixtureVariable1**
                                                WHERE active = '1'
                                                GROUP BY email
                                                HAVING COUNT(*) > 1)
                              THEN 'fixture' END,
                          CASE
                            WHEN hsc.company_ext_id IS NULL
                              OR hsc.company_ext_id NOT IN
                                (SELECT COALESCE(bill_to_customer_no, customer_no) as company_ext_id
                                  FROM **FixtureVariable1**)
                              THEN 'fixture' END,
                          CASE
                            WHEN hsc.default_address_phone IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hsc.email IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hsc.phone IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.company_external_id IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.external_id IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_phone IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_phone IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_address1 IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_city IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_province IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_country IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_zip IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.billing_address_zone_code IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_address1 IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_city IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_province IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_country IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_zip IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.shipping_address_zone_code IS NULL
                              THEN 'fixture' END,
                          CASE
                            WHEN hscl.phone IS NULL
                              THEN 'fixture' END],
                        CONCAT(CHR(13), CHR(10))
                    )                                       as issues,
                    hsc.id                                  as shopify_customer_id,
                    hsc.email                               as shopify_customer_email,
                    hscl.billing_address_formatted_address  as shopify_company_location_billing_address,
                    hscl.shipping_address_formatted_address as shopify_company_location_shipping_address,
                    hmbc.customer_no                        as bc_customer_number,
                    hmbc.bill_to_customer_no                as bc_bill_to_customer_number,
                    hmbc.email                              as bc_customer_email,
                    hmbc.active                             as bc_customer_is_active
            FROM **FixtureVariable2** hsc
                    JOIN **FixtureVariable1** hmbc
                        ON COALESCE(hmbc.bill_to_customer_no, hmbc.customer_no) = hsc.company_ext_id
                    JOIN **FixtureVariable3** hscl
                        ON hscl.company_external_id = hsc.company_ext_id)
SELECT *
FROM cte
WHERE LENGTH(issues) > 0

-- fixture postgresql-86650eaecf9933cd8dbc
SELECT t.gateway AS payment_gateway
FROM **FixtureVariable1** t
WHERE (t.kind = 'fixture' OR t.kind = 'fixture')
  AND t.order_name = @order_name
ORDER BY t.created_at
LIMIT 1

-- fixture postgresql-868e0b5a5ed994a339ef
select distinct 
  c.id as category_id, 
  c.name as category_name,
  pc.item
from __hss_syteline_product_categories pc
inner join __hss_syteline_category_types ct on ct.name = pc.category_name
inner join __hss_magento_categories c on lower(c.name) = lower(ct.description)
where (pc.__status & 2) = 0 and pc.item = '{{ fixture_value }}'
order by c.id

-- fixture postgresql-8691ae0ba68ab127be01
SELECT 
  s.magento_customer_category_name,
  s.netsuite_customer_category_id
FROM "**FixtureVariable1**" c
join "**FixtureVariable2**" s on c.customer_category = s.magento_customer_category_id
where c.__id = @__id

-- fixture postgresql-86fbab6ae9e9fcb07588
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_dataforma_warranty_statuses" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-8713355e5a8eb6c49f92
SELECT c.customer_no AS supplier_customer_no
FROM "**FixtureVariable1**" v
INNER JOIN "**FixtureVariable2**" a
  ON v.order_id = a.order_id
  AND a.app_id = COALESCE(NULLIF((SELECT s.value
                                  FROM **FixtureVariable3** s
                                  WHERE UPPER(s.area) = 'fixture'
                                    AND UPPER(s.key) = 'fixture'
                                  LIMIT 1), ''), '1')
INNER JOIN "**FixtureVariable4**" c
  ON LOWER(c.email) = LOWER(v.formatted_email)
WHERE v.order_id = @order_id

-- fixture postgresql-8777f92fa2117b672c73
select 
  s.__id as __from_id,
  t.__id,
  c.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
      on t.customer_no = s.customer_no
left join "**FixtureVariable3**" c 
      on c.company_ext_id = (CASE
                              WHEN t.bill_to_customer_no IS NOT NULL
                                AND t.bill_to_customer_no != t.customer_no
                                THEN t.bill_to_customer_no
                              ELSE t.customer_no
                              END)
        and c.__destination_id is not null
        and c.__destination_id != '{}'
        and c.__destination_id != '{}'

-- fixture postgresql-877ca2a1a3fa7de0c4b5
select now() as last_updated_at
from "**FixtureVariable1**"

-- fixture postgresql-87e1611361d73e21d922
select c.category as netsuite_customer_category_id, s.netsuite_customer_category_name 
from "__hss_magento_salesorder" o
left join "__hss_netsuite_company" c on o.customer_email= c.email 
left join "__hss_schema_customer_category" s on c.category = s.netsuite_customer_category_id 
where o.__id = @__id

-- fixture postgresql-87f04152b409452210b9
SELECT
    format(
        'fixture',
        COALESCE(v.status, ''),
        COALESCE(v.shipping_po, ''),
        COALESCE(v.subtotal::text, ''),
        COALESCE(v.discount_amount::text, ''),
        COALESCE(v.tax_amount::text, ''),
        COALESCE(v.created_at::text, ''),
        COALESCE(v.updated_at::text, '')
    ) AS order_information_details
FROM __hss_magento_salesorder v
WHERE v.__id = @hss_id::uuid;

-- fixture postgresql-88126b926114e40a46d4
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__destination_id = s.ref_no

-- fixture postgresql-882f0df9423760419bff
SELECT 
  r.code	as region_code,
  r.name	as region_name
FROM "__hss_magento_company" c
join __hss_magento_region r on c.region_id = r.id
where c.__id = @__id

-- fixture postgresql-883614942d8dac20b7c4
select
  case
      when c_user.company_id is not null 
          then com.__destination_id
        else c.__destination_id
      end as netsuite_customer_id
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" o on p.order_id = o.id
left join "**FixtureVariable3**" c on o.customer_id = c.id
LEFT JOIN **FixtureVariable4** c_user on c.id = c_user.id
left join **FixtureVariable5** com on c_user.company_id = com.id
where p.__id = @__id

-- fixture postgresql-885602a5290ad51f80ac
select to_char(p.last_modified::timestamptz - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.last_modified::timestamptz desc
limit 1;

-- fixture postgresql-8859f283ab3b583e6dd7
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_ms_bc_item_translation" s
left join "__hss_reference_language_code_mappings" t on t.language_code_3 = s.language_code and (t.__status & 2) = 0

-- fixture postgresql-8872fa421f68cc2dfca4
SELECT id,
      cust_num,
      CASE
          WHEN payment_type = '1'
              THEN 'fixture' || credit_memo_num || ' ' || credit_memo_chk_ref
          ELSE 'fixture' || magento_sales_order_id END AS description,
      CASE
          WHEN payment_type = '1'
              THEN credit_memo_chk_ref
          ELSE REPLACE(magento_sales_order_id, 'fixture', '') END     AS check_num,
      CASE
          WHEN payment_type = '1'
              THEN 'fixture' || credit_memo_num || ' ' || credit_memo_chk_ref
          ELSE 'fixture' || magento_sales_order_id END          AS ref,
      amount                                                     AS dom_check_amt,
      amount                                                     AS for_check_amt,
      created_at,
      'fixture'                                                        AS type,
      CASE WHEN payment_type = '1' THEN 'fixture' ELSE 'fixture' END      AS bank_code,
      '1'                                                        AS exch_rate,
      amount                                                     AS payment_check_amt,
      '1'                                                        AS payment_exch_rate,
      'fixture'                                                      AS payment_curr_code,
      credit_memo_num
FROM __hss_magento_ar_invoice_payment WHERE CAST(id AS int) > {{ fixture_value }}
ORDER BY CAST(id AS int) LIMIT 1000

-- fixture postgresql-88869cb2d5a9980d58b9
SELECT c.admin_id AS owner_id
FROM __hss_spf_companies c
WHERE c.external_id = @company_ext_id::text
LIMIT 1

-- fixture postgresql-88a93823c61438a92481
SELECT ser_num, usr_num, cons_name, record_date
FROM __hss_syteline_unit_consumers
WHERE ser_num = @ser_num
ORDER BY record_date DESC
LIMIT 1

-- fixture postgresql-8904c73b67a793a69331
WITH child_items AS (
    SELECT
        parent_id,
        COUNT(*) AS child_count,
        BOOL_OR(UPPER(item_status) = 'fixture') AS has_active_child
    FROM __hss_acu_stock_items
    WHERE parent_id IS NOT NULL
    GROUP BY parent_id
),
main_data AS (
    SELECT
        COALESCE(v.sku, i.inventory_id) AS sku,
        p.status AS spf_status,
        CASE WHEN i.__status & 2 > 0 THEN 'fixture' ELSE 'fixture' END AS hs_item_is_removed,
        i.item_status AS acu_status,
        p.id AS spf_product_id,
        p.title AS spf_product_title,
        i.__status,
        i.item_status,
        c.child_count,
        c.has_active_child
    FROM __hss_shopify_product_variants v
    LEFT JOIN __hss_shopify_product p ON v.product_id = p.id
    LEFT JOIN __hss_acu_stock_items i ON i.inventory_id = v.sku
    LEFT JOIN child_items c ON i.inventory_id = c.parent_id
    WHERE COALESCE(v.sku, i.inventory_id) IS NOT NULL
)
SELECT
    sku,
    spf_status,
    hs_item_is_removed,
    acu_status,
    spf_product_id,
    spf_product_title
FROM main_data
WHERE (
    CASE
        WHEN LOWER(item_status) = 'fixture' THEN 'fixture'
        WHEN __status & 2 > 0 THEN 'fixture'
        WHEN child_count > 0 THEN
            CASE WHEN has_active_child THEN 'fixture' ELSE 'fixture' END
        ELSE
            CASE WHEN UPPER(item_status) = 'fixture' THEN 'fixture' ELSE 'fixture' END
    END
) != UPPER(spf_status)
ORDER BY sku

-- fixture postgresql-8942c5e6e1d2dc6b7fe1
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_acu_refunded_sales_order_details" s
left join "__hss_spf_acu_sales_order_details" t on t.order_id = s.order_id

-- fixture postgresql-895b8ae629abd04cce24
SELECT 
  i.option_id AS option_id,
  i.option_value AS option_value,
  ABS(i.price::numeric) AS price,
  i.sku AS sku,
  i.order_id AS order_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** i
  ON o.entity_id = i.order_id
WHERE 
  o.__id = @__id

-- fixture postgresql-896f171ef984d011627f
SELECT
    s.item_no                               AS item_no,
    s.available_inventory_on_location       AS available_inventory,
    i.quantity                              AS shopify_quantity,
    s.description                           AS description
FROM __hss_ms_bc_item_stock s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
INNER JOIN schema_warehouse_mapping w
    ON (
         s.inventory_location_code = w.bc_inventory_location_code
         OR (s.inventory_location_code IS NULL AND w.bc_inventory_location_code = 'fixture')
       )
INNER JOIN __hss_spf_inventory_items i
    ON s.item_no = i.sku
    AND i.location_id = w.shopify_location_id
    AND lower(i.quantity_name) = 'fixture'
    AND (i.__status & 2) = 0
WHERE abs(s.available_inventory_on_location::numeric - i.quantity::numeric) > '{{ fixture_value }}'::numeric
  AND s.item_no > '{{ fixture_value }}'
  AND (s.__status & 7) = 0
ORDER BY s.item_no
LIMIT '{{ fixture_value }}'::int

-- fixture postgresql-8992b6f997fb3fb26389
select s.inventory_id                 as sku,
      i.quantity                      as spf_avail_qty,
      s.qty_available                 as acu_avail_qty,
      p.description                   as title
from **FixtureVariable1** s
left join **FixtureVariable2** m
    on s.warehouse = m.acumatica_warehouse_code
left join **FixtureVariable3** i
    on s.inventory_id = i.sku
    and m.shopify_warehouse_id = i.location_id
    and i.quantity_name = 'fixture'
left join **FixtureVariable4** p
    on p.inventory_id = s.inventory_id
where coalesce(nullif(i.quantity, ''), '1')::numeric
    != coalesce(nullif(s.qty_available, ''), '1')::numeric
  and (s.__status & 2) = 0
  and (i.__status & 2) = 0
  and s.inventory_id > '{{ fixture_value }}'
order by s.inventory_id
limit {{ fixture_value }};

-- fixture postgresql-89a7a0041795053d4e54
select value as limit
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-89d1ce82fe3b02978069
select TO_CHAR( TO_TIMESTAMP(p.updated_at, 'fixture') - INTERVAL 'fixture', 'fixture' )
from __hss_magento_sales_orders p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-8a00bf838659f73c5555
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_acu_spf_completed_sales_orders" s
left join "__hss_acumatica_shipment" t on t.order_nbr = s.order_nbr

-- fixture postgresql-8a2472284b43c6fbf525
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
    on t.shopify_warehouse_id = s.location_id
where (s.__status & 2) = 0 and upper(t.warehouse_code) != 'fixture'

-- fixture postgresql-8a38fd6a9b270a3ea86d
SELECT v.__id         as hss_order_id,
    v.__pushed_notes  as hss_pushed_notes,
    v.__status        as hss_status,
    v.__is_valid      as hss_item_valid
FROM __hss_magento_salesorder v
where v.id = @order_id

-- fixture postgresql-8a3ae3fbda7783861826
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN c.__id IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND (c.customer_bc_no IS NULL OR c.customer_bc_no = '') THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.email !~* 'fixture' THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.customer_phone !~* 'fixture' THEN 'fixture' || s.customer_phone || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_phone !~* 'fixture' THEN 'fixture' || s.billing_address_phone || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.shipping_address_phone !~* 'fixture' THEN 'fixture' || s.shipping_address_phone || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM __hss_shopify_maileg_sales_orders s
LEFT JOIN __hss_bc_customers c ON lower(s.email) = lower(c.email)
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-8a8b4564c14fd0a0c678
SELECT icm.inv_num                   AS invoice_num,
      icm.amount                    AS invoice_total,
      icm.cust_num,
      icm.inv_date                  AS invoice_date,
      icm.due_date,
      COALESCE(CASE
                  WHEN icm.inv_num ILIKE 'fixture' OR
                      icm.inv_num ILIKE 'fixture'
                    THEN (CAST(icm.amount AS decimal) -
                          COALESCE((SELECT SUM(CAST(der_tc_amt_total AS decimal))
                                    FROM __hss_syteline_ar_transactions
                                    WHERE inv_num = icm.inv_num
                                      AND apply_to_inv_num != '1'), 0))
                  ELSE (SELECT SUM(CAST(der_tc_amt_total AS decimal))
                        FROM __hss_syteline_ar_transactions
                        WHERE apply_to_inv_num = icm.inv_num) END,
                0)                   AS invoice_remaining,
      CASE
        WHEN icm.inv_num ILIKE 'fixture' OR
              icm.inv_num ILIKE 'fixture' OR
              icm.inv_num ILIKE 'fixture'
          THEN (SELECT inv_seq
                FROM __hss_syteline_ar_transactions
                WHERE inv_num = icm.inv_num
                  AND (__status & 2) = 0
                ORDER BY record_date DESC
                LIMIT 1)
        ELSE '1' END                AS chk_ref,
      (SELECT MAX(record_date)
        FROM __hss_syteline_ar_transactions
        WHERE (apply_to_inv_num = icm.inv_num
          OR inv_num = icm.inv_num)) AS last_record_date
FROM __hss_syteline_invoice_credit_memo icm
WHERE inv_num = @inv_num
  OR inv_num = @apply_to_inv_num

-- fixture postgresql-8aae4e83bcba2b02ceea
select 
  s.__id as __from_id,
  t.__id,
  case when c.__id is null then coalesce(nullif(t.__destination_id, ''), t.order_id::text) end as __destination_id
from "__hss_spf_refunded_sales_orders" s
left join "__hss_shopify_sales_order" t on t.order_id = s.order_id
left join "__hss_acu_canceled_sales_orders" c on c.order_nbr = t.__destination_id

-- fixture postgresql-8ac0e25321f6875ed3b3
select 
  p.cust_num,
  p.cust_seq,
  case when p.cust_type is null or p.cust_type = '' then 'fixture' else p.cust_type end as cust_type,
  p.name,
  p.account_name,
  p.customer_email_addr,
  p.bill_to_email,
  p.ship_to_email,
  p.internal_email_addr,
  p.external_email_addr,
  p.credit_hold,
  p.terms_code,
  p.default_ship_to,
  p.credit_limit,
  pp.rate
from __hss_syteline_customers p
left join __hss_syteline_partners pp on pp.ref_cust_num = p.cust_num
where 
  p.cust_seq = '1'
  and p.cust_num > @lastId
order by p.cust_num, p.cust_seq
LIMIT @pageSize::numeric

-- fixture postgresql-e1254dd748c923048b0a
select v.__id as __from_id,
  l.*
from hss_shopify_collections_channels v
left join "hss_cust12_category" l on l.name = v.collection_name
where (l.__status & 2) = 0

-- fixture postgresql-8b325db3fc0f987900fe
select distinct 
  hti.name          as name,
  hti.invno         as sku,
  hti.cat           as category
  FROM "__hss_tiremaster_inventories" hti
  join "__hss_skulabs_kits" hsk on hti.invno = hsk.listing_sku 
  where not exists (select 1 from "__hss_skulabs_products" sp where sp.sku = hti.invno)
  and not exists (select 1 from "__schema_ignore_categories" sic where sic.cat = hti.cat)
  limit @__limit

-- fixture postgresql-8b5ad19bab073817410c
SELECT
  tmci.__id as __from_id,
  tmi.__id,
  tmi.__destination_id
FROM "**FixtureVariable1**" tmci
JOIN "**FixtureVariable2**" tmi ON  tmci.__source_id = tmi.__source_id

-- fixture postgresql-8b6357e0800b18f2c894
SELECT s.table_name AS staging_table,
          (xpath('fixture', query_to_xml(
              format('fixture',
                     s.table_name,
                     ((EXTRACT(EPOCH FROM NOW()) * 1000) - 24 * 3600 * 1000)::bigint),
              false, true, '')))[1]::text::bigint AS removed_count
   FROM (SELECT c.table_name
         FROM information_schema.columns c
         WHERE c.table_schema = current_schema()
           AND c.table_name LIKE 'fixture'
           AND c.column_name IN ('fixture', 'fixture')
         GROUP BY c.table_name
         HAVING count(DISTINCT c.column_name) = 2) s
   ORDER BY 2 DESC;

-- fixture postgresql-8bed85229207afde9060
SELECT 
  s.magento_status_name,
  s.magento_status_id 
FROM "__hss_acumatica_invoice" i
LEFT JOIN "__hss_invoice_status_schema" s ON i.status = s.acumatica_status 
where I.__id = @__id

-- fixture postgresql-8c2967a1f27293ea01da
select r.id as region_id, r."name" as region_name
from "__hss_acumatica_customer" c
left join "__hss_magento_region" r on c.state = r.code and c.country = r.country_id 
where c.__id = @__id

-- fixture postgresql-8c2e076950769f20fbf5
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_netsuite_iteminventory 
order by to_timestamp(updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-8c4a660cb2ee7ca1b4d5
SELECT ROUND(NULLIF(o.total_price, '')::numeric
               / NULLIF(NULLIF(o.total_price_presentment, '')::numeric, 0), 10) AS order_exchange_rate
FROM __hss_spf_refunded_sales_orders o
WHERE o.__id = @__id

-- fixture postgresql-8c936e5c42c857424af0
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
  on trim(t.id) = trim(s.building_type_id)
where coalesce(trim(s.building_type_id), '') <> ''

-- fixture postgresql-8caf0ebdb2841e06f60a
SELECT cca.__id       AS __from_id,
      com.__id        AS __id,
      CASE
        WHEN com.__destination_id LIKE 'fixture'
          THEN com.__id
        END        AS __destination_id
FROM __hss_hexasync_shopify_customer_company_assignment cca
      LEFT JOIN __hss_hexasync_shopify_companies com
                ON cca.company_no = com.company_no

-- fixture postgresql-8ccbaba1d96e17cd404a
SELECT COALESCE(UPPER(p.inventory_id), 'fixture')                    AS item_sku,
      COALESCE(UPPER(p.description), l.line_item_sku, l.line_item_name)   AS line_description,
      l.line_item_return_quantity                                         AS item_qty_ordered,
      l.line_item_refund_price                                            AS item_price
FROM __hss_spf_refunded_sales_order_line_items l
      LEFT JOIN __hss_acu_stock_items p ON lower(l.line_item_sku) = lower(p.inventory_id)
WHERE EXISTS (SELECT 1
              FROM __hss_spf_refunded_sales_orders o
              WHERE o.refund_id = l.refund_id
                AND o.__id = @__id)
      AND l.line_item_id IS NOT NULL

-- fixture postgresql-8cfcd7aaa19b7aec2328
SELECT
    format(
        'fixture',
        COALESCE(v.status, ''),
        COALESCE(v.shipping_po, ''),
        COALESCE(v.subtotal::text, ''),
        COALESCE(v.discount_amount::text, ''),
        COALESCE(v.tax_amount::text, ''),
        COALESCE(v.created_at::text, ''),
        COALESCE(v.updated_at::text, '')
    ) AS order_information_details
FROM **FixtureVariable1** v
WHERE v.__id = @hss_id::uuid;

-- fixture postgresql-8d3e5b01a33d7728893f
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_spf_acu_refunded_sales_order_details" s
inner join "__hss_spf_refunded_sales_order_shipping_tax_lines" t on t.order_id = s.order_id

-- fixture postgresql-8dc208d46f41d54d6af9
SELECT 
  netsuite.__id         AS __from_id,
  magento.__id,
  magento.id            AS __destination_id
FROM __hss_netsuite_iteminventory netsuite
LEFT JOIN __hss_magento_product magento ON netsuite.item_id = magento.sku

-- fixture postgresql-8e3b47bde975c5692442
SELECT COALESCE(r.acumatica_order_type, @order_type) AS order_type
FROM __hss__order_type_mappings r
WHERE r.rule = @order_type_mapping_pattern

-- fixture postgresql-8e4fcadd960d0dca909f
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-8e65e0213b855b1fad49
{{ if fixture_value }}
select 
  'fixture' as cust_type, 
  'fixture' as description, 
  'fixture' as taxable_price,
  null as record_date
union {{ end }}
(
  select 
    p.cust_type, 
    p.description, 
    p.taxable_price,
    p.record_date
  from __hss_syteline_customer_groups p
  where 
    p.cust_type > @lastId
  order by p.cust_type
  LIMIT @pageSize::numeric
);

-- fixture postgresql-8e9a6dcb2806909e7e2d
SELECT value as payment_exceeds_order_total_notification_trello_card_id
FROM **FixtureVariable1** v
where upper(v.area) = 'fixture'
and upper(v.key) = 'fixture';

-- fixture postgresql-8ed518cb51867a84c2da
SELECT CASE WHEN v.customer_no IN (SELECT customer_no FROM **FixtureVariable1**) THEN '1' ELSE '1' END AS is_excluded_customer
FROM **FixtureVariable2** v
where v.__id = @__id

-- fixture postgresql-8ef838effa5691f9f79b
select to_char(to_timestamp(p.updated_at, 'fixture') - interval 'fixture', 'fixture') as updated_at
from "__hss_shopify_productvariant" p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-8efd470b1bfb377b4bd4
SELECT
  TRIM(c.alt_number) AS acu_customer_id,
  c.name             AS acu_customer_name
FROM "**FixtureVariable1**" cu
LEFT JOIN "**FixtureVariable2**" o
  ON LOWER(TRIM(cu.root_root)) = 'fixture'
  AND TRIM(o.id) = TRIM(cu.root_id)
LEFT JOIN "**FixtureVariable3**" ct
  ON LOWER(TRIM(cu.root_root)) = 'fixture'
  AND TRIM(ct.id) = TRIM(cu.root_id)
JOIN "**FixtureVariable4**" c
  ON TRIM(c.id) = NULLIF(TRIM(COALESCE(o.company_id, ct.company_id)), '1')
WHERE TRIM(cu.id) = TRIM(@to_customer_id)
  AND TRIM(cu.root_id) <> '1'
  AND COALESCE(TRIM(c.alt_number), '') <> '';

-- fixture postgresql-8f8291566532c5415d28
SELECT value AS limit
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sleep
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_date
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS look_back_period
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS list_name
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-8ffb3916786f95d2b95b
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_hexasync_shopify_customer_metafields" s
left join "__hss_hexasync_shopify_customer_metafields" t  on t.__id = s.__id
where t.__destination_id is not null or t.value is not null

-- fixture postgresql-9006ebd55bb32279a145
select v.__id as __from_id,
  p.*
from __hss_magento_sales_order_payment v
left join "__hss_magento_sales_orders" p on p.increment_id = v.order_increment_id

-- fixture postgresql-908e3b20fdb46bba022a
SELECT s.__id AS __from_id,
      s.__id,
      b.__destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN __hss_bizcentral_shopify_product_mapping b
                ON s.sku = b.sku

-- fixture postgresql-90a1e01bc906ca94a479
SELECT 
  c.__destination_id as netsuite_company_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** c on v.company_id = c.id 
where v.__id = @__id

-- fixture postgresql-90d828bb33a95dbad2c9
SELECT
  f.__id AS __from_id,
  f.__id AS __id,
  CASE
    WHEN r.customer_no IS NOT NULL
      OR f.total_tax::numeric = 0
      OR t.country_code IS NULL
      OR (f.total_tax::numeric > 0 AND t.tax_sku IS NOT NULL)
    THEN f.__id
  END AS __destination_id
FROM (
  SELECT s.*,
    array_cat(
      array_remove(regexp_split_to_array(LOWER(COALESCE(s.tags, '')), 'fixture'), ''),
      array_remove(regexp_split_to_array(LOWER(COALESCE(s.custom_attributes, '')), 'fixture'), '')
    ) AS concatenated_tags
  FROM "__hss_shopify_sales_order" s
) f
LEFT JOIN "__hss_spf_sales_orders_apps" a ON a.order_id = f.order_id
LEFT JOIN "schema_tax_sku" t ON t.state_code = COALESCE(f.shipping_address_province_code, f.billing_address_province_code)
LEFT JOIN "__hss_ggsheet_3rd_app_retailers_mappings" r ON r.__status & (2|4) = 0 AND r.app_id = a.app_id AND f.concatenated_tags @> ARRAY[LOWER(TRIM(r.customer_name))]

-- fixture postgresql-90deba0cfc02344ccda8
SELECT cca.__id       AS __from_id,
      com.__id        AS __id,
      CASE
        WHEN com.__destination_id LIKE 'fixture'
          THEN com.__id
        END        AS __destination_id
FROM __hss_hexasync_shopify_company_customer_assignment cca
      LEFT JOIN __hss_hexasync_shopify_companies com
                ON cca.company_no = com.company_no

-- fixture postgresql-90e48e9086b85551fe7a
SELECT CASE WHEN LOWER(v.payment_gateway_names) LIKE 'fixture' AND v.shipping_address_country_code = 'fixture'
        THEN COALESCE(NULLIF((SELECT s.value
                              FROM __hss_profile_settings s
                              WHERE UPPER(s.area) = 'fixture'
                                AND UPPER(s.key) = 'fixture'
                              LIMIT 1), ''), '1')
      ELSE COALESCE(wc.customer_number,
                    CASE WHEN NULLIF(TRIM(COALESCE(v.shipping_address_country_code, '')), '') IS NULL
                           THEN COALESCE(NULLIF((SELECT s.value
                                                 FROM __hss_profile_settings s
                                                 WHERE UPPER(s.area) = 'fixture'
                                                   AND UPPER(s.key) = 'fixture'
                                                 LIMIT 1), ''), '1')
                      END) END                                        AS so_header_customer_no
FROM "__hss_shopify_sales_order" v
      LEFT JOIN "schema_webshop_customers" wc
                ON wc.country_code = COALESCE(v.shipping_address_country_code, v.billing_address_country_code)
                and wc.__is_enabled = true
WHERE v.__id = @__id

-- fixture postgresql-910b4d99ad7676e320b8
SELECT value as trello_card_id
FROM **FixtureVariable1** v
where upper(v.area) = 'fixture'
and upper(v.key) = 'fixture';

-- fixture postgresql-915379b009bcef6871f4
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_spf_acu_sales_order_details" s
left join "__hss_spf_sales_order_shipping_lines" t on t.order_id = s.order_id

-- fixture postgresql-9163c4d41d955bda91d5
SELECT m.bc_sales_code, m.shopify_catalog_id, sc.price_list_id,
  sc.publication_id, sc.title AS catalog_title,
  sc.price_list_currency AS currency, true AS is_b2b
FROM "**FixtureVariable1**" m
LEFT JOIN **FixtureVariable2** sc ON m.shopify_catalog_id = sc.id
UNION ALL
SELECT m.bc_sales_code, m.shopify_catalog_id, sc.price_list_id,
  sc.publication_id, sc.title AS catalog_title,
  sc.price_list_currency AS currency, false AS is_b2b
FROM "**FixtureVariable3**" m
LEFT JOIN **FixtureVariable2** sc ON m.shopify_catalog_id = sc.id

-- fixture postgresql-916d13078ce72ecd32e6
SELECT to_char(to_timestamp(max(__created_at) / 1000) AT TIME ZONE 'fixture', 'fixture') AS last_invoice,
       (SELECT count(*)
        FROM generate_series((to_timestamp(max(__created_at) / 1000) AT TIME ZONE 'fixture')::date + 1,
                             (now() AT TIME ZONE 'fixture')::date - 1, interval 'fixture') d
        WHERE extract(isodow FROM d) < 6) AS idle_days
FROM __hss_ms_bc_sales_invoice_header
HAVING max(__created_at) IS NOT NULL

-- fixture postgresql-917143f8e04f9026f1d5
select __updated_at, __created_at
from "__hsr_sales_order_not_sync"
order by __updated_at, __created_at desc
limit 1;

-- fixture postgresql-91bcf88c9e987f483a57
SELECT s.__id                                                                             AS __from_id,
      t.__id,
      CASE WHEN i.fulfillment_order_line_item_id IS NOT NULL THEN i.__id END AS __destination_id
FROM **FixtureVariable1** s
      LEFT JOIN **FixtureVariable2** t ON t.order_name = s.order_nbr
      LEFT JOIN **FixtureVariable3** i ON t.order_id = i.order_id AND i.status = 'fixture'

-- fixture postgresql-91c36f3442c9be5f9187
SELECT o.__destination_id AS order_nbr
FROM **FixtureVariable1** t
      LEFT JOIN **FixtureVariable2** o
                ON o.order_id = t.order_id
WHERE t.__id = @__id

-- fixture postgresql-91d68648de8895255cc1
select case when exists (select 1 from **FixtureVariable1**)
            then to_char(max(m) - INTERVAL '{{ fixture_value }}', 'fixture')
       end as updated_at
from (
  select max(last_modified_date_time::timestamptz) as m from **FixtureVariable2**
  union all
  select max(last_modified_date_time::timestamptz) from **FixtureVariable1**
  union all
  select max(last_modified_date_time::timestamptz) from **FixtureVariable3**
  union all
  select max(last_modified_date_time::timestamptz) from **FixtureVariable4**
) x;

-- fixture postgresql-91ec0e1e09358ae71a5a
SELECT order_admin_gid
FROM __hss_shopify_sales_order
WHERE __destination_id = @order_no::text
  AND coalesce(order_admin_gid, '') <> ''
LIMIT 1

-- fixture postgresql-92068e588ed32c829359
SELECT order_name
FROM **FixtureVariable1**
WHERE (__status & 2) = 0
  AND __last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                      FROM **FixtureVariable2**)
ORDER BY order_name;

-- fixture postgresql-920b7b478d6d4ac8d4e6
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_name = s.order_nbr

-- fixture postgresql-9222d23ce805814bda18
select to_char(to_timestamp(p.system_modified_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_ms_bc_items p
order by to_timestamp(p.system_modified_at, 'fixture') desc
limit 1;

-- fixture postgresql-922c58533ed90c852e9f
select 
  case
    when c_user.company_id is not null 
        then com.__destination_id
      else cus.__destination_id
    end as netsuite_customer_id,
  c_user.__destination_id as netsuite_company_contact_id
from "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" cus on o.customer_id = cus.id
LEFT JOIN **FixtureVariable3** c_user on cus.id = c_user.id
left join **FixtureVariable4** com on c_user.company_id = com.id
where o.__id = @__id

-- fixture postgresql-9235672640c1cf252367
SELECT o.__destination_id AS order_nbr
FROM __hss_shopify_sales_order_transactions t
      LEFT JOIN __hss_shopify_sales_order o
                ON o.order_id = t.order_id
WHERE t.__id = @__id

-- fixture postgresql-925362c83b6d8b6abdec
SELECT hbspm.__source_id      AS product_sku,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN hbspm.__source_id != hbspm.__destination_id AND hbspm.__destination_id IS NOT NULL AND
                    p.status = 'fixture' AND
                    (((hbp.active = '1' OR hbp.usa_active = '1') AND hbp.b2b = '1') OR
                    ((hbp.active = '1' AND hbp.usa_active = '1') AND hbp.b2b = '1'))
                THEN 'fixture' END,
            CASE
              WHEN hbspm.__source_id != hbspm.__destination_id AND hbspm.__destination_id IS NOT NULL AND
                    (p.title IS NULL OR LENGTH(p.title) = 0)
                THEN 'fixture'
              END,
            CASE
              WHEN hbspm.__pushed_notes LIKE 'fixture' AND
                    hbspm.__pushed_notes LIKE 'fixture'
                THEN 'fixture' END,
            CASE
              WHEN hbp.category_code != p.tags
                THEN 'fixture' END],
          CONCAT(CHR(13), CHR(10))
      )                      AS issues,
      p.product_id           AS shopify_product_id,
      p.variant_id           AS shopify_variant_id,
      hbspm.__pushed_notes   AS sync_message,
      hbspm.__destination_id AS product_mapping_destination_id,
      p.title                AS product_title,
      hbspm.status           AS product_mapping_status,
      p.status               AS shopify_status,
      hbp.active             AS bc_active,
      hbp.usa_active         AS bc_usa_active,
      hbp.b2b                AS bc_b2b,
      hbp.category_code      AS bc_product_category,
      p.tags                 AS shopify_product_tags,
      p.created_at,
      p.updated_at
FROM __hss_bizcentral_shopify_product_mapping hbspm
      LEFT JOIN __hss_bc_product hbp
                ON hbspm.sku = hbp.item_no
      LEFT JOIN (SELECT sp.id          AS product_id,
                        sp.title,
                        sp.status,
                        sp.tags,
                        sp.created_at,
                        sp.updated_at,
                        spv.id         AS variant_id,
                        spv.sku,
                        spv.price,
                        spv.created_at AS variant_created_at
                  FROM __hss_shopify_products sp
                        LEFT JOIN (SELECT v.*,
                                          ROW_NUMBER()
                                          OVER (PARTITION BY v.product_id ORDER BY v.created_at DESC) AS rn
                                    FROM __hss_shopify_product_variants v) AS spv ON sp.id = spv.product_id
                  WHERE spv.rn = 1
                    OR spv.id IS NULL) AS p
                ON hbspm.sku = p.sku
WHERE
  (
  (@created_at IS NULL AND @updated_at IS NULL)
    OR p.created_at > @created_at
    OR (p.created_at = @created_at AND p.updated_at > @updated_at)
    OR (p.created_at = @created_at AND p.updated_at = @updated_at AND hbspm.sku > @sku)
  )
  AND
  (hbspm.__source_id != hbspm.__destination_id
    AND hbspm.__destination_id IS NOT NULL)
  AND (
  (p.status = 'fixture'
    AND (((hbp.active = '1' OR hbp.usa_active = '1') AND hbp.b2b = '1') OR
        ((hbp.active = '1' AND hbp.usa_active = '1') AND hbp.b2b = '1')))
    OR p.title IS NULL OR LENGTH(p.title) = 0
    OR (hbp.category_code != p.tags
    ))
ORDER BY p.created_at, p.sku
LIMIT @__limit;

-- fixture postgresql-92bc48d48d6cd6ecb476
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on s.order_id = t.entity_id

-- fixture postgresql-930ab5a071dfb5f02bd7
select
  s.__id as __from_id,
  case when upper(s.status) = 'fixture'
         and exists (select 1
                     from "**FixtureVariable1**" sv
                     join "**FixtureVariable2**" p on p.id = sv.product_id
                     where upper(sv.sku) = upper(s.main_sku) and p.__status & 2 = 0)
       then v.__id end as __id,
  v.__destination_id
from "**FixtureVariable3**" s
left join "**FixtureVariable4**" v on v.sku = s.main_sku

-- fixture postgresql-93367b2feeb89258f27e
WITH ar_trans_tmp2 AS (
    WITH ar_trans_tmp AS (
        SELECT *
        FROM __hss_syteline_ar_transactions
        WHERE record_date > ''
          OR (record_date = '' AND row_pointer > '')
        ORDER BY record_date, row_pointer
    )
    SELECT inv_num, record_date, cust_num, inv_date, due_date
    FROM ar_trans_tmp
    WHERE inv_num NOT ILIKE 'fixture'
      AND inv_num NOT ILIKE 'fixture'
    UNION
    SELECT apply_to_inv_num AS inv_num, record_date, cust_num, inv_date, due_date
    FROM ar_trans_tmp
    WHERE apply_to_inv_num != '1')
SELECT inv_last_record_date.inv_num               AS invoice_num,
      __hss_syteline_invoice_credit_memo.amount   AS invoice_total,
      inv_last_record_date.cust_num               AS cust_num,
      inv_last_record_date.inv_date               AS invoice_date,
      inv_last_record_date.due_date               AS due_date,
      COALESCE(CASE
                    WHEN inv_last_record_date.inv_num ILIKE 'fixture' OR inv_last_record_date.inv_num ILIKE 'fixture'
                        THEN (SELECT CAST(der_tc_amt_total AS decimal)
                              FROM __hss_syteline_ar_transactions
                              WHERE __hss_syteline_ar_transactions.apply_to_inv_num = '1'
                                AND inv_num = inv_last_record_date.inv_num
                              ORDER BY __hss_syteline_ar_transactions.record_date ASC
                              LIMIT 1)
                    ELSE (SELECT SUM(CAST(der_tc_amt_total AS decimal))
                          FROM __hss_syteline_ar_transactions
                          WHERE apply_to_inv_num = inv_last_record_date.inv_num) END,
                0)                               AS invoice_remaining,
      CASE
          WHEN inv_last_record_date.inv_num ILIKE 'fixture' OR inv_last_record_date.inv_num ILIKE 'fixture' OR
                inv_last_record_date.inv_num ILIKE 'fixture' THEN (SELECT inv_seq
                                                              FROM __hss_syteline_ar_transactions
                                                              WHERE __hss_syteline_ar_transactions.apply_to_inv_num = '1'
                                                                AND inv_num = inv_last_record_date.inv_num
                                                              ORDER BY __hss_syteline_ar_transactions.record_date ASC
                                                              LIMIT 1)
          ELSE '1' END                          AS chk_ref,
      last_record_date
FROM (
  SELECT 
    inv_num,
    MAX(record_date) AS last_record_date,
    MAX(cust_num)    AS cust_num,
    MIN(inv_date)    AS inv_date,
    MIN(due_date)    AS due_date
  FROM ar_trans_tmp2
  WHERE 
    record_date > '{{ fixture_value }}'
    OR (record_date = '{{ fixture_value }}' AND inv_num > '{{ fixture_value }}')
  GROUP BY inv_num
  ORDER BY MAX(record_date), inv_num
  LIMIT 500
) inv_last_record_date
LEFT JOIN __hss_syteline_invoice_credit_memo ON __hss_syteline_invoice_credit_memo.inv_num = inv_last_record_date.inv_num
ORDER BY last_record_date, inv_last_record_date.inv_num

-- fixture postgresql-933984f2c700cd262db4
SELECT value as trello_card_id
FROM __hss_profile_settings v
where upper(v.area) = 'fixture'
and upper(v.key) = 'fixture';

-- fixture postgresql-93818459470376c21289
WITH order_cte AS (
  -- fixture
  SELECT
    array_remove(
      array_cat(
        array_remove(regexp_split_to_array(LOWER(COALESCE(v.tags , '')), 'fixture'), ''),
        array_remove(regexp_split_to_array(LOWER(COALESCE(v.custom_attributes, '')), 'fixture'), '')
      ),
      ''
    ) AS concatenated_tags
  FROM **FixtureVariable1** AS v
  WHERE v.__id = @__id
)
SELECT r.customer_no  AS retailer_customer_no,
    r.discount_rate   AS retailer_discount_rate
FROM order_cte o
LEFT JOIN **FixtureVariable2** r
  ON (o.concatenated_tags @> ARRAY[LOWER(TRIM(r.customer_name))])
  AND r.app_id = @order_app_id
  AND r.__status & (2|4) = 0;

-- fixture postgresql-93866125094863cf6786
SELECT v.inventory_item_id as id
FROM "**FixtureVariable1**" v
WHERE v.sku = @sku 
  AND (v.__status & 2) = 0

-- fixture postgresql-938ed1407690128550fc
SELECT 
  netsuite.item_id      AS netsuite_sku,
  netsuite.id           AS netsuite_produtc_id,
  magento.sku						AS magento_sku,
  magento.id						AS magento_product_id
FROM __hss_netsuite_iteminventory netsuite
LEFT JOIN __hss_magento_product magento ON netsuite.item_id = magento.sku
WHERE netsuite.__id = @__id

-- fixture postgresql-93b40fe658c3d7e5fa24
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.last_modified desc
limit 1;

-- fixture postgresql-93b4d075e5be177af31b
SELECT v.__id              AS __from_id,
      v.__id,
      m.id                AS __destination_id,
      c.full_name_english AS syteline_country_name,
      m.code              AS syteline_region_code,
      m.country_id        AS magento_country_code,
      m.code              AS magento_region_code,
      m.name              AS magento_region_name,
      m.id                AS magento_region_id
FROM "__hss_magento_order_shipping_addresses" v
        INNER JOIN __hss_magento_regions m
                    ON m.id = v.region_id
        INNER JOIN __hss_magento_countries c ON c.id = m.country_id

-- fixture postgresql-93bc62b2ed6c486b9ca7
SELECT MAX(collected_timestamp::bigint) AS last_daily
FROM __hss_audit_available_inventory_mismatch_summary
WHERE comment LIKE 'fixture';

-- fixture postgresql-93d3e58c639480efef24
SELECT
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN l.sku IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN v.sku IS NULL THEN 'fixture' || l.sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.item_no IS NULL THEN 'fixture' || l.sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.unit_price is null OR p.unit_price = '1' OR position('-' in p.unit_price) > 0 THEN 'fixture' || l.sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.active != '1' THEN 'fixture' || l.sku || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_line_items
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** l ON s.order_id = l.order_id
LEFT JOIN **FixtureVariable3** v ON v.sku = l.sku AND v.product_id = l.product_id
LEFT JOIN **FixtureVariable4** p ON l.sku = p.item_no
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-93d5bb02d1580b48f5b7
select 
  s.__id as __from_id,
  t.__id,
  c.id as __destination_id
from "__hss_hexasync_shopify_customer_metafields" s
left join "__hss_hexasync_shopify_customers" t 
      on t.customer_no = s.customer_no
left join "__hss_spf_customers" c 
      on c.email = s.email
where t.__destination_id != '{}'
      and t.__destination_id != '{}'

-- fixture postgresql-93ee4acfff966e43cf5d
SELECT CASE WHEN c.customer_bc_no IN (SELECT customer_no FROM exclude_sync_customers) THEN '1' ELSE '1' END  AS excluded
FROM __hss_bc_customers c WHERE c.customer_bc_no = @customer_bc_no

-- fixture postgresql-93f29de439ab6c6145ac
SELECT spm.acumatica_payment_method AS payment_method,
       spm.acumatica_cash_account   AS cash_account,
       spm.acumatica_payment_type   AS payment_type
FROM **FixtureVariable1** t
      LEFT JOIN **FixtureVariable2** spm
                ON t.gateway = spm.shopify_payment_method
                AND lower(t.kind) = lower(spm.shopify_payment_kind)
WHERE t.__id = @__id

-- fixture postgresql-942e4ceadd95ae1058b4
SELECT CASE WHEN p.variant IN (SELECT bc_variant_code FROM schema_variant_code_mapping) THEN '1' ELSE '1' END  AS included
FROM __hss_bc_product_translations p WHERE p.item_no = @item_no AND p.variant = @variant

-- fixture postgresql-94350f37b7416340bc4e
select v.__id as __from_id,
  p.*
from __hss_magento_sales_orders v
left join "__hss_magento_sales_order_customers" p on p.increment_id = v.increment_id

-- fixture postgresql-9449678807972e27f367
SELECT 
  s.email as salesrep_email
FROM "**FixtureVariable1**" c
join "**FixtureVariable2**" s on c.salesrep = s.id
where c.__id = @__id

-- fixture postgresql-9460ab3e63075cdb5edc
UPDATE **FixtureVariable1**
SET __destination_id = NULL, __status = (__status | 1)
WHERE company_ext_id = @company_ext_id;

-- fixture postgresql-94a37b825aeb181dacac
WITH cte AS (SELECT p.item_no AS sku,
                    sp.shopify_product_id,
                    sp.shopify_variant_id,
                    sc.currency,
                    psp.sales_code,
                    sc.price_list_id,
                    CASE
                      WHEN psp.unit_price IS NOT NULL
                        THEN REPLACE(REPLACE(psp.unit_price, '.', ''), ',', '.')
                      ELSE '1'
                      END     AS price_amount
            FROM schema_sales_code_mapping m
                    LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
                    LEFT JOIN __hss_bc_product_sales_prices psp ON m.bc_sales_code = psp.sales_code
                    LEFT JOIN __hss_bc_product p ON p.item_no = psp.item_no
                    LEFT JOIN (SELECT p.id  AS shopify_product_id,
                                      v.sku AS sku,
                                      v.id  AS shopify_variant_id
                              FROM __hss_shopify_products p
                                      LEFT JOIN __hss_shopify_product_variants v
                                                ON p.id = v.product_id) sp
                              ON sp.sku = p.item_no
            WHERE p.item_no = @item_no)
SELECT *
FROM cte
UNION ALL
SELECT DISTINCT cte.sku                AS sku,
                cte.shopify_product_id AS shopify_product_id,
                cte.shopify_variant_id AS shopify_variant_id,
                sc.currency            AS currency,
                m.bc_sales_code        AS sales_code,
                sc.price_list_id       AS price_list_id,
                '1'                    AS price_amount
FROM cte
      LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = 'fixture'
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
WHERE cte.sku = @item_no

-- fixture postgresql-9508263402886acf1bb0
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_spf_acu_refunded_sales_order_details" s
left join "__hss_spf_refunded_sales_order_tax_lines_mappings" t on t.order_id = s.order_id

-- fixture postgresql-951307f6fad7529708d5
select v.__id as __from_id, 
  v.__id,
  m.id as __destination_id,
  v.country AS syteline_country_name,
  m.code as syteline_region_code,
  m.country_id AS magento_country_code,
  m.code as magento_region_code,
  m.name AS magento_region_name,
  m.id AS magento_region_id 
from "__hss_magento_unit_regs" v
left join __hss_magento_countries c on c.full_name_english = v.country
left join __hss_magento_regions m on m.code = v.state and c.id = m.country_id
where v.__id = any(@Ids)
order by v.__id

-- fixture postgresql-952156b437b2cd5135e8
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_hexasync_shopify_company_metafields" s
left join "__hss_hexasync_shopify_company_metafields" t on t.__id = s.__id
where t.__destination_id is not null or t.value is not null

-- fixture postgresql-953354a96687a0b4804c
select p.updated_at
from __hss_magento_warranty_sros p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-95603ae3c30c52eb6bc6
select 
  o.__id              as  __from_id,
  l.__id,
  i.id			as __destination_id
from "__hss_magento_salesorder" o
left join "__hss_magento_sales_order_line_item" l on o.increment_id = l.increment_id 
left join "__hss_magento_sales_order_item_details" d on l.item_id = d.item_id 
left join "__hss_netsuite_item" i on d.sku = i.itemid 
where (i.matrixtype != 'fixture' or i.matrixtype is null)

-- fixture postgresql-956d83d8d9704837d4a6
SELECT MAX(m.bc_value) FILTER (WHERE m.form_field = 'fixture') AS bc_shop_type,
       MAX(m.bc_value) FILTER (WHERE m.form_field = 'fixture') AS bc_channel_type,
       MAX(m.bc_value) FILTER (WHERE m.form_field = 'fixture') AS bc_sales_floor_size,
       MAX(m.bc_value) FILTER (WHERE m.form_field = 'fixture') AS bc_approval
FROM "**FixtureVariable1**" m
JOIN (VALUES ('fixture', @shop_category::text),
             ('fixture', @shop_type::text),
             ('fixture', @sales_floor_size::text),
             ('fixture', 'fixture')) a (form_field, form_value)
  ON a.form_field = m.form_field
 AND LOWER(TRIM(a.form_value)) = LOWER(TRIM(m.form_value))
WHERE m.__status & 2 = 0

-- fixture postgresql-95ad00b8f6d51042fc22
SELECT v.customer_id as customer_id
FROM **FixtureVariable1** v
where v.faire_customer_id = @retailer_id

-- fixture postgresql-95d2b3298c34fbd7c5df
SELECT
  o.street1   AS office_street1,
  o.street2   AS office_street2,
  o.city      AS office_city,
  UPPER(TRIM(o.state))     AS office_state,
  o.mail_code AS office_mail_code,
  COALESCE(cc.country_code_2, UPPER(TRIM(o.country))) AS office_country
FROM __hss_dataforma_offices o
LEFT JOIN __hss_reference_country_code_mappings cc
  ON UPPER(TRIM(o.country)) IN (
       UPPER(TRIM(cc.country)),
       UPPER(TRIM(cc.country_code_2)),
       UPPER(TRIM(cc.country_code_3))
     )
WHERE o.id = @office_id;

-- fixture postgresql-95dbf7d19f07a459ce6d
SELECT r.acumatica_order_type,
      r.priority,
      SPLIT_PART(r.rule, '||', 1) AS rule_source_name,
      SPLIT_PART(r.rule, '||', 2) AS rule_shipping_source,
      SPLIT_PART(r.rule, '||', 3) AS rule_fulfillment_service,
      SPLIT_PART(r.rule, '||', 4) AS rule_shipping_code
FROM schema_sales_order_type_mapping r

-- fixture postgresql-95e34dd729b2f7d794a3
SELECT m.bc_sales_code        AS bc_sales_code,
       sc.price_list_id       AS price_list_id,
       sc.publication_id      AS publication_id,
       sc.title               AS catalog_title,
       sc.price_list_currency AS currency
FROM **FixtureVariable1** m
      LEFT JOIN **FixtureVariable2** sc ON m.shopify_catalog_id = sc.id

-- fixture postgresql-966edead9306495dca3a
UPDATE **FixtureVariable1**
SET __destination_id = NULL, __status = __status | 1
WHERE __id IN ({{ fixture_value }});

-- fixture postgresql-967014eb125b32bde044
SELECT cm.country_code AS country_code
FROM **FixtureVariable1** cm
WHERE UPPER(cm.country_of_mfg) = UPPER(@country_of_mfg::text)

-- fixture postgresql-969bb30b3c48f0e24b19
SELECT
  v.sku   as sku,
  p.title as product_name,
  p.id    as shopify_product_id
FROM __hss_shopify_product p
  LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id
WHERE v.sku NOT IN (SELECT DISTINCT inventory_id FROM __hss_acu_stock_items)
  AND (p.__status & 2) = 0
  AND p.__id > UUID(@__id)
ORDER BY p.__id
  LIMIT @__limit

-- fixture postgresql-96da49c201b09accc093
select 
  case
    when c_user.company_id is not null 
        then com.__destination_id
      else cus.__destination_id
    end as netsuite_customer_id,
  c_user.__destination_id as netsuite_company_contact_id
from "__hss_magento_salesorder" o
LEFT JOIN "__hss_magento_customer" cus on o.customer_id = cus.id
LEFT JOIN __hss_magento_customer_company c_user on cus.id = c_user.id
left join __hss_magento_company com on c_user.company_id = com.id
where o.__id = @__id

-- fixture postgresql-97340095ccde03e80489
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_dataforma_building_types" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-979d28770948857f7a3b
select
  o.__id as __from_id,
  o.__source_id,
  p.__id,
  p.__destination_id,
  p.item_no as sku,
  row_number() over (ORDER BY l.__id)as item_no,
  p.description as name,
  l.line_item_quantity as quantity,
  l.line_item_pre_tax_price_presentment_price_no_discount as pre_tax_price_line,
  l.line_item_presentment_price as price_line,
  l.line_item_fulfillment_service,
  p.unit_price as price,
  o.currency,
  p.global_dimension_1_code as dimension_1,
  p.global_dimension_2_code as dimension_2,
  concat(l.customer_first_name,' ', l.customer_last_name) as customer_name
from __hss_shopify_maileg_sales_orders o
left join __hss_shopify_sales_order_line_items l on o.order_id = l.order_id 
left join __hss_bc_product p on l.line_item_sku = p.item_no

-- fixture postgresql-97d4d61eab335b0aaaf9
SELECT
    format(
        'fixture',
        COALESCE(v.billing_address_address1, ''),
        COALESCE(v.billing_address_address2, ''),
        COALESCE(v.billing_address_city, ''),
        COALESCE(v.billing_address_postcode, ''),
        COALESCE(v.billing_address_region, ''),
        COALESCE(v.billing_address_country, ''),
        COALESCE(v.billing_address_company, ''),
        COALESCE(v.billing_address_telephone, '')
    ) AS order_billing_address_details
FROM __hss_magento_salesorder v
WHERE v.__id = @hss_id::uuid;

-- fixture postgresql-97d4f6e39a442cb7e2e8
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_netsuite_itemfulfillment p
order by to_timestamp(updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-97ff52ff762bd475595f
SELECT s.__id AS __from_id,
      s.__id,
      b.__destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN (SELECT MIN(__destination_id) AS __destination_id, sku
                  FROM __hss_bizcentral_shopify_product_shipping_info_mapping
                  GROUP BY sku) b
                ON s.sku = b.sku

-- fixture postgresql-98175057ad46a255577e
SELECT customer_bc_no AS customer_bc_no,
      name           AS name,
      email          AS email,
      active         AS active
FROM __hss_bc_customers
WHERE email IN (SELECT email
                FROM __hss_bc_customers
                GROUP BY email
                HAVING COUNT(active) > 1)
  AND (__id > UUID(@__id))
ORDER BY email, customer_bc_no, __id
LIMIT @__limit

-- fixture postgresql-9840bdf4fdcf40c48c2e
SELECT
    o.__id AS hss_id,
    o.id AS order_id,
    o.increment_id AS order_number,
    o.__pushed_notes AS pushed_notes,
    concat_ws(
        E'fixture',
        format('fixture', 
            COALESCE(o.id::text, ''), 
            COALESCE(o.increment_id, '')
        )
    ) AS order_details
FROM "__hss_magento_salesorder" o
WHERE
    o.__destination_id IS NULL                                                                -- fixture
    AND (o.__status & (2 | 4)) = 0                                                            -- fixture
    AND o.__is_valid = true                                                                   -- fixture
    AND o.__first_updated_at > @created_at::int8
    AND o.__updated_at < (EXTRACT(EPOCH FROM NOW()) * 1000 - @delay_period::numeric * 10000)  -- fixture
    AND o.created_at::timestamptz >= @starting_point::timestamptz                             -- fixture

-- fixture postgresql-985955470094ed20fe2d
SELECT v.__id              AS __from_id,
      v.__id,
      m.id                AS __destination_id,
      c.full_name_english AS syteline_country_name,
      m.code              AS syteline_region_code,
      m.country_id        AS magento_country_code,
      m.code              AS magento_region_code,
      m.name              AS magento_region_name,
      m.id                AS magento_region_id
FROM "__hss_magento_addresses" v
        INNER JOIN __hss_magento_regions m
                    ON m.id = v.region_id
        INNER JOIN __hss_magento_countries c ON c.id = m.country_id

-- fixture postgresql-989b54f1b2c3d4b83a2a
SELECT MAX(value) AS allowed_days
FROM **FixtureVariable1**
WHERE UPPER(area) = 'fixture'
  AND UPPER(key) = 'fixture';

-- fixture postgresql-99b9ef4f93bc5420a8c4
SELECT __id
FROM "__hss_shopify_sales_order_line_items"
WHERE (header_updated_at != @header_updated_at OR current_quantity = '1')
  AND __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-9a0d5a2186c51e3648cd
SELECT s.__id AS __from_id,
      s.__id,
      b.__destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN (SELECT MIN(CASE
                              WHEN __destination_id = __source_id THEN NULL
                              ELSE __destination_id END) AS __destination_id,
                        item_no
                  FROM __hss_bc_product_metafields
                  WHERE __is_valid = 'fixture'
                  GROUP BY item_no) b
                ON S.sku = b.item_no

-- fixture postgresql-9a176d73728e36ea2ace
SELECT m.bc_sales_code          AS bc_sales_code,
       sc.price_list_id         AS price_list_id,
       sc.title                 AS catalog_title,
       sc.price_list_currency   AS currency
FROM "**FixtureVariable1**" m
      LEFT JOIN "**FixtureVariable2**" sc ON m.shopify_catalog_id = sc.id
WHERE m.__is_enabled = true
  AND sc.price_list_id IS NOT NULL

-- fixture postgresql-9ab08d7854fe71b771c5
select to_char(p.location_updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_shopify_company_locations p
order by p.location_updated_at desc
limit 1;

-- fixture postgresql-9abb071020059fbc29f1
SELECT @address_id                                                                                     AS address_id,
      @cust_num                                                                                       AS cust_num,
      COALESCE((SELECT cust_seq FROM __hss_magento_addresses WHERE id = @address_id), @cust_seq, '1') AS cust_seq

-- fixture postgresql-9ac856dc45226626cd16
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_number, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(s.shipping_address_address1, '') || 'fixture' || COALESCE(s.shipping_address_address2, '') || 'fixture' || COALESCE(s.shipping_address_city, '') || 'fixture' || COALESCE(s.shipping_address_zip, '') || 'fixture' || COALESCE(s.shipping_address_province, '') || 'fixture' || COALESCE(s.shipping_address_country, '') || 'fixture' || COALESCE(s.shipping_address_company, '') || 'fixture' || COALESCE(s.shipping_address_phone, '') || 'fixture' || COALESCE(s.shipping_address_country_code, '') || 'fixture' || COALESCE(s.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.financial_status, '') || 'fixture' || COALESCE(s.fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture',
    'fixture' || E'fixture'  || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.line_item_sku, '') || 'fixture' || COALESCE(li.line_item_price, '') || 'fixture' || COALESCE(li.line_item_quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM __hss_shopify_maileg_sales_orders s
LEFT JOIN __hss_shopify_sales_order_line_items li ON s.order_id = li.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND s.__created_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    -- fixture
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-9b060e25d82af538421f
SELECT s.value AS default_payment_terms_code
FROM **FixtureVariable1** s
WHERE UPPER(s.area) = 'fixture'
  AND UPPER(s.key) = 'fixture'
LIMIT 1

-- fixture postgresql-9b30bd8a3887d8539e3a
with m as (
    select s.__id as row_id,
           s.sku,
           s.upc,
           s.description,
           CASE WHEN COALESCE(NULLIF(regexp_replace(s.ats, '{}', '', 'fixture'), ''), '1')::numeric <= 2
                THEN 0
                ELSE regexp_replace(s.ats, '{}', '', 'fixture')::numeric END as expected,
           i.sku as shopify_sku,
           i.quantity as shopify_quantity,
           i.inventory_item_id
    from __hss_ms_365_dropship s
    left join __hss_reference_warehouse_mappings w
        on upper(w.warehouse_code) = 'fixture'
       and (w.__status & 6) = 0
    left join __hss_spf_inventory_items i
        on s.sku = i.sku
        or s.upc = i.sku
    where i.quantity::numeric != CASE WHEN COALESCE(NULLIF(regexp_replace(s.ats, '{}', '', 'fixture'), ''), '1')::numeric <= 2
                                      THEN 0
                                      ELSE regexp_replace(s.ats, '{}', '', 'fixture')::numeric END
      and i.location_id = w.shopify_warehouse_id
      and i.quantity_name = 'fixture'
      and (s.__status & 2) = 0
      and (i.__status & 2) = 0
),
r as (
    select m.row_id, m.sku, m.upc, m.description, m.expected,
           string_agg(m.shopify_quantity || 'fixture' || m.shopify_sku || 'fixture' || coalesce(v.product_title, 'fixture') || ')', '; '
                      order by m.shopify_sku, m.inventory_item_id) as shopify
    from m
    left join lateral (
        select v.product_title
        from __hss_shopify_productvariant v
        where v.inventory_item_id = 'fixture' || m.inventory_item_id
          and (v.__status & 2) = 0
        limit 1
    ) v on true
    group by m.row_id, m.sku, m.upc, m.description, m.expected
),
l as (
    select row_number() over (order by r.sku, r.upc) as n,
           left('fixture' || r.sku || 'fixture' || coalesce(r.upc, '') || 'fixture' || left(coalesce(r.description, ''), 80)
                || 'fixture' || r.expected || 'fixture' || r.shopify
                || coalesce('fixture' || to_char(to_timestamp(nullif(t.last_log_executed_at, 0) / 1000) at time zone 'fixture', 'fixture'), ''),
                300) as line
    from r
    left join __hx_items_history_tracking t
        on t.item_id = r.row_id
       and t.object_id = '10000000-0000-0000-0000-100000000000'
)
select (select count(1) from m) as total,
       count(1) as row_count,
       coalesce(string_agg(l.line, E'fixture' order by l.n) filter (where l.n <= 50), '') as lines
from l;

-- fixture postgresql-9b58ecbb3d386b805ad0
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN p.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_publication_mapping s
      LEFT JOIN __hss_bc_product b ON b.item_no = s.sku
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-9c224fe23fb6bcc3793a
SELECT p.item_no                                  AS bc_product_id,
      product_title.title                        AS title,
      product_description.description            AS description,
      (CASE
          WHEN p.active = '1' OR p.usa_active = '1'
            THEN 'fixture'
          ELSE 'fixture'
        END)                                     AS status,
      COALESCE(
          (CASE
              WHEN p.item_posting_group LIKE '%: %'
                THEN SPLIT_PART(p.item_posting_group, ': ', 2)
              ELSE p.item_posting_group END), '') AS type,
      (CASE
          WHEN p.item_category_code = 'fixture' AND p.category_code IS NOT NULL
            THEN CONCAT(COALESCE(p.category_code, ''), ', ', p.item_category_code)
          WHEN p.item_category_code = 'fixture' AND p.category_code IS NULL
            THEN p.item_category_code
          ELSE COALESCE(p.category_code, '') END) AS tags,
      COALESCE(p.item_no, '')                    AS sku,
      COALESCE(p.bar_code, '')                   AS barcode,
      COALESCE(product_price.unit_price, '1')    AS price,
      COALESCE(p.net_weight, '1')                AS weight,
      'fixture'                                       AS weight_unit,
      COALESCE(p.country_of_origin, '')          AS country_code_origin,
      COALESCE(p.hs_code, '')                    AS harmonized_system_code
FROM __hss_bc_product p
      LEFT JOIN (SELECT t.item_no,
                        t.maileg_description AS title
                  FROM __hss_bc_product_translations t
                        LEFT JOIN schema_variant_code_mapping vm
                                  ON t.variant = vm.bc_variant_code
                        LEFT JOIN schema_language_code_mapping lm
                                  ON t.languagecode = lm.language_code_3
                  WHERE lm.is_default_language = 'fixture'
                    AND vm.shopify_resource = 'fixture'
                    AND vm.shopify_key = 'fixture') AS product_title ON product_title.item_no = p.item_no
      LEFT JOIN (SELECT t.item_no,
                        t.maileg_description AS description
                  FROM __hss_bc_product_translations t
                        LEFT JOIN schema_variant_code_mapping vm
                                  ON t.variant = vm.bc_variant_code
                        LEFT JOIN schema_language_code_mapping lm
                                  ON t.languagecode = lm.language_code_3
                  WHERE lm.is_default_language = 'fixture'
                    AND vm.shopify_resource = 'fixture'
                    AND vm.shopify_key = 'fixture') AS product_description ON product_description.item_no = p.item_no
      LEFT JOIN (SELECT *
                  FROM __hss_bc_product_sales_prices p
                        LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = p.sales_code
                  WHERE m.bc_default_price = 'fixture') product_price ON p.item_no = product_price.item_no
WHERE p.item_no = @item_no
GROUP BY p.item_posting_group, p.category_code, p.item_category_code, p.item_no, p.bar_code,
        p.net_weight, p.active, p.usa_active, p.country_of_origin, p.hs_code,
        product_price.unit_price, product_title.title, product_description.description

-- fixture postgresql-9c247245d2e98754fa1a
select 
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "**FixtureVariable1**" s
where exists (
  select 1
  from "**FixtureVariable1**" v
  where v.main_sku = s.sku
)

-- fixture postgresql-9c28143d51f9b6b8817c
SELECT 
    i.id as shopify_line_id,
    i.sku as shopify_line_sku,
    i.name as shopify_line_name,
    i.price as shopify_line_price,
    i.quantity as shopify_line_quantity,
    o.__destination_id as shopify_order_destination,
    o.name as shopify_order_name,
    o.created_at,
    o.updated_at,
    o.source_name as shopify_order_source,
    e.transaction_number as rms_transaction_number,
    e.sku as rms_line_sku,
    e.price as rms_line_price,
    e.quantity as rms_line_quantity
FROM (
SELECT 
    l.id,
    COALESCE(l.sku,'fixture') as sku,
    l.name,
    l.price,
    l.quantity,
    l.order_id
FROM hss_shopify_so_line_item l
) i
LEFT JOIN hss_shopify_sales_order o ON i.order_id = o.id
LEFT JOIN hss_rms_transaction_entry e ON o.__destination_id = e.transaction_number AND i.sku = e.sku
WHERE (e.sku IS NULL AND o.__destination_id <> '{}' AND i.sku NOT LIKE 'fixture') AND ((@created_at = '' and @updated_at = '') 
            or ( o.created_at > @created_at) 
            or (o.created_at = @created_at and o.updated_at > @updated_at))
ORDER BY i.id
LIMIT @__limit;

-- fixture postgresql-9c2bfbf97d0fc526b88e
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_acu_pm_buildings" s
left join "__hss_dataforma_building_types" t
  on trim(t.id) = trim(s.building_type_id)
where coalesce(trim(s.building_type_id), '') <> ''

-- fixture postgresql-9c4f0b35a6a26e259b8f
SELECT COALESCE(sl.refund_shipping_subtotal, '1') AS pre_tax_amount,
      st.tax_price                                AS amount,
      st.tax_title                                AS title,
      st.tax_rate                                 AS rate
FROM __hss_spf_sales_order_refunded_shipping_tax_lines st
LEFT JOIN __hss_spf_sales_order_refunded_shipping_lines sl
  ON sl.refund_shipping_line_id = st.refund_shipping_line_id
WHERE EXISTS (SELECT 1
              FROM __hss_spf_refunded_sales_orders c
              WHERE c.refund_id = st.refund_id
                AND c.__id = @__id)

-- fixture postgresql-bb2dfcd6d814bef6a8b3
select v.__id as __from_id,
  l.*
from hss_cust12_part_product v
left join "hss_cust12_product_image" l on l.sku = v.sku

-- fixture postgresql-9c82f0fde91c3e18a1c0
SELECT value AS page_size
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_updated
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS look_back_period
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-9ca83cebd97ed215f9d3
SELECT value AS sheet_id
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS table_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-9d24ac18ed82e45ca6a7
SELECT 'fixture' || v.shopify_warehouse_id AS id
FROM **FixtureVariable1** v
WHERE v.__status & (2|4) = 0 and v.warehouse_code != 'fixture'

-- fixture postgresql-9d40e103fb6d6e50956d
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id
where upper(t.display_fulfillment_status) = 'fixture'

-- fixture postgresql-9d6c368fc7ffc6829960
SELECT a.customer_no,
      a.type,
      CASE
        WHEN a.code LIKE 'fixture'
          THEN CONCAT('fixture', a.customer_no)
        ELSE a.code
        END                                                                                                AS code,
      a.name,
      LOWER(c.email)                                                                                       AS email,
      c.active,
      t.name                                                                                               AS payment_term_title,
      t.id                                                                                                 AS payment_term_id,
      CASE WHEN c.customer_bc_no IN (SELECT customer_no FROM exclude_sync_customers) THEN '1' ELSE '1' END AS excluded
FROM __hss_bc_customer_addresses a
      LEFT JOIN __hss_shopify_payment_terms t
                ON t.name = 'fixture'
      LEFT JOIN __hss_bc_customers c
                ON c.customer_bc_no = a.customer_no
WHERE a.customer_no = @customer_no

-- fixture postgresql-9d997df48656cd658525
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS credit_memo_default_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-9d9e5d8314d9a5d3d1e5
(SELECT 1
 FROM "__hss_shopify_productvariant" l
 WHERE (l.__status & 2) = 0
   AND l.__id <> v.__id
   AND l.sku = s.sku
 LIMIT 1)

-- fixture postgresql-9dca775bfb09249b694b
SELECT TO_CHAR(TO_TIMESTAMP(last_datetime_modified, 'fixture') - INTERVAL 'fixture', 'fixture') AS last_datetime_modified
FROM __hss_bc_product
WHERE last_datetime_modified IS NOT NULL
ORDER BY TO_TIMESTAMP(last_datetime_modified, 'fixture') DESC
LIMIT 1;

-- fixture postgresql-9dd08e619c5c5eefb5ea
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable1**" t  on t.__id = s.__id
where t.__destination_id is not null or t.value is not null

-- fixture postgresql-9e611d09d522b9287ba2
UPDATE "**FixtureVariable1**"
SET __status = __status | 1
WHERE sku = @sku
RETURNING __id;

-- fixture postgresql-9e746a90f7f49f3c27e8
SELECT __hss_acumatica_packages.__id                                                                AS __from_id,
      __hss_magento_sales_order_items.__id                                                         AS __id,
      __hss_acumatica_to_magento_product.__destination_id                                          AS __destination_id,
      COALESCE(__hss_magento_sales_order_items.parent_id, __hss_magento_sales_order_items.item_id) AS item_id,
      __hss_acumatica_package_contents.quantity::float::integer                                    AS quantity
FROM __hss_acumatica_packages
      LEFT JOIN __hss_acumatica_package_contents
                ON __hss_acumatica_package_contents.package_id = __hss_acumatica_packages.package_id
                  AND (__hss_acumatica_package_contents.__status & 2) = 0
      LEFT JOIN __hss_acumatica_to_magento_product
                ON __hss_acumatica_to_magento_product.sku = __hss_acumatica_package_contents.inventory_id
      LEFT JOIN __hss_magento_sales_order_items
                ON
                  __hss_magento_sales_order_items.item_product_id = __hss_acumatica_to_magento_product.__destination_id
                    AND (__hss_magento_sales_order_items.__status & 2) = 0
                    AND __hss_acumatica_package_contents.order_nbr = __hss_acumatica_package_contents.order_type ||
                                                                      LPAD(__hss_magento_sales_order_items.increment_id::TEXT, 7, '1')
WHERE (__hss_acumatica_packages.__destination_id != '{}' OR __hss_acumatica_packages.__destination_id IS NULL)
  AND __hss_acumatica_to_magento_product.__destination_id IS NOT NULL
ORDER BY __hss_acumatica_packages.__created_at, __hss_acumatica_packages.__id

-- fixture postgresql-9ec5a8c2a638856f8632
SELECT
  i.item_no            AS tax_line_item_no,
  i.description        AS tax_line_description,
  o.total_tax::numeric AS tax_line_unit_price
FROM "**FixtureVariable1**" o
      LEFT JOIN "**FixtureVariable2**" c
                ON c.__destination_id = o.customer_contact_company_id
      LEFT JOIN "**FixtureVariable3**" s
                ON c.company_ext_id = s.company_no
      LEFT JOIN "**FixtureVariable4**" i
                ON i.item_no = s.tax_sku
WHERE o.__id = @__id
  AND s.tax_sku IS NOT NULL

-- fixture postgresql-9ed78214f3f3acd341e5
select
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_ms_bc_item_stock" s
left join "__hss_spf_inventory_items" t on upper(t.sku) = upper(s.item_no) and (t.__status & 2) = 0

-- fixture postgresql-9ee2f8b77907b19a17f5
SELECT CASE
        WHEN o.source_name = 'fixture' THEN 'fixture' || REPLACE(order_name, 'fixture', 'fixture')
        ELSE REPLACE(order_name, 'fixture', 'fixture') END                            AS order_nbr,
      COALESCE(
          (COALESCE(o.shipping_address_zip, '1') ~ v1.postal_code_validation_regexp AND
            COALESCE(o.billing_address_zip, '1') ~ v2.postal_code_validation_regexp)::text,
          'fixture'
      )                                                                    AS is_valid_postcode
FROM __hss_shopify_sales_order o
      LEFT JOIN __hss_acumatica_country_validation v1
                ON COALESCE(o.shipping_address_country_code, 'fixture') = v1.country_id
      LEFT JOIN __hss_acumatica_country_validation v2
                ON COALESCE(o.billing_address_country_code, 'fixture') = v2.country_id
WHERE o.__id = @__id

-- fixture postgresql-9f1e03d0490f94ce07a0
SELECT
  (SELECT COALESCE(json_agg(json_build_object(
            'fixture', UPPER(TRIM(COALESCE(m.building_state, ''))),
            'fixture',         TRIM(m.acumatica_branch)))::text, '{}')
     FROM "**FixtureVariable1**" m
    WHERE TRIM(m.df_division_id) = TRIM(@from_division_id)
      AND COALESCE(TRIM(m.acumatica_branch), '') <> '')        AS ar_branch_mappings,
  (SELECT COALESCE(TRIM(p.value), '')
     FROM "**FixtureVariable2**" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                                   AS ar_default_branch,
  (SELECT COALESCE(json_agg(UPPER(TRIM(b.branch_cd)))::text, '{}')
     FROM "**FixtureVariable3**" b
    WHERE LOWER(TRIM(b.active)) = 'fixture')                      AS ar_active_branches,
  (SELECT COUNT(*) FROM "**FixtureVariable3**") AS ar_branch_count,
  (SELECT COALESCE(json_agg(json_build_object(
            'fixture', UPPER(TRIM(c.country)),
            'fixture',   UPPER(TRIM(c.country_code_2)),
            'fixture',   UPPER(TRIM(c.country_code_3))))::text, '{}')
     FROM "**FixtureVariable4**" c)  AS country_code_mappings,
  (SELECT COALESCE(TRIM(p.value), '')
     FROM "**FixtureVariable2**" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                                   AS df_tax_authority_id,
  (SELECT COALESCE(TRIM(p.value), '')
     FROM "**FixtureVariable2**" p
    WHERE UPPER(p.area) = 'fixture' AND UPPER(p.key) = 'fixture'
    LIMIT 1)                                                   AS df_tax_accounts;

-- fixture postgresql-9f8139bdcdea72d4040e
SELECT value AS limit
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sleep
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_date
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS look_back_period
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-9f8accd22831fcaf6e7c
SELECT 
    source AS shipping_source,
    shipping_code AS shipping_code
FROM **FixtureVariable1**
WHERE source IS NOT NULL 
    AND shipping_code IS NOT NULL 
    AND order_id = @order_id
ORDER BY shipping_line_id DESC NULLS LAST
LIMIT 1

-- fixture postgresql-9f9f8d4a277711b7916f
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__destination_id = s.order_no

-- fixture postgresql-9fb530101c5102ebd806
SELECT 'fixture' || v.shopify_warehouse_id AS location_id
FROM __hss_reference_warehouse_mappings v
WHERE v.__status & (2|4) = 0
  AND UPPER(v.warehouse_code) = 'fixture'

-- fixture postgresql-9fc881eef0b12e30afad
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_fulfilled_sales_orders" s
left join "__hss_shopify_sales_order_transactions" t 
      on t.order_id = s.order_id and lower (t.__is_valid::text) = 'fixture'

-- fixture postgresql-9fd98e561f1aa3011335
select p.updated_at
from __hss_magento_companies p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-0d092ae02802c9729766
select
    (select count(1) from hss_cust12_product_image
      where __destination_id = 'fixture' and (__status & 6) = 0) as product_images,
    (select count(1) from __hss_rms_spf_part_product_images
      where __destination_id = 'fixture' and (__status & 6) = 0) as part_product_images;

-- fixture postgresql-9ff41aabf4a9012530a3
select to_char(p.created_at::timestamptz - INTERVAL 'fixture', 'fixture') as created_at
from **FixtureVariable1** p
order by p.created_at desc
limit 1;

-- fixture postgresql-a074453ec2f01a42c75a
SELECT 
  s.netsuite_price_level_id,
  s.netsuite_price_level_name 
FROM "__hss_magento_customer" c
join "__hss_schema_customer_group_price_level" s on c.group_id = s.magento_customer_group_id 
where c.__id = @__id

-- fixture postgresql-a0843362c65346d91612
SELECT p.item_no                           AS bc_product_id,
      t.title                             AS title,
      t.description                       AS description,
      (CASE
          WHEN p.active = '1' THEN 'fixture'
          WHEN p.active = '1' THEN 'fixture'
        END)                              AS status,
      COALESCE(
        (CASE
          WHEN p.item_posting_group LIKE '%: %'
            THEN SPLIT_PART(p.item_posting_group, ': ', 2)
          ELSE p.item_posting_group END), '') AS type,
      COALESCE(p.category_code, '')       AS tags,
      COALESCE(p.item_no, '')             AS sku,
      COALESCE(p.bar_code, '')            AS barcode,
      MAX(COALESCE(p.unit_price, '1'))    AS price,
      COALESCE(p.net_weight, '1')         AS weight,
      'fixture'                                AS weight_unit,
      COALESCE(p.country_of_origin, '')   AS country_code_origin,
      COALESCE(p.hs_code, '')             AS harmonized_system_code
FROM __hss_bc_product p
      LEFT JOIN (SELECT item_no,
                        MAX(CASE WHEN variant = 'fixture' THEN COALESCE(maileg_description, description) END)  AS description,
                        MAX(CASE WHEN variant = 'fixture' THEN COALESCE(maileg_description, description) END) AS title
                  FROM __hss_bc_product_translations
                  WHERE item_no = @item_no
                    AND languagecode = 'fixture'
                  GROUP BY item_no) AS t ON t.item_no = p.item_no
WHERE p.item_no = @item_no
GROUP BY p.item_posting_group, p.category_code, p.item_no, p.bar_code, p.net_weight, p.active,
        p.country_of_origin, p.hs_code, t.title, t.description

-- fixture postgresql-a0870f7c45b8bd6e7643
SELECT value AS endpoint_name
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-a08e42c71fa13076aa98
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

DROP TABLE IF EXISTS __hss_reference_shipping_agent_mappings_queue;
DROP TABLE IF EXISTS __hss_reference_shipping_agent_mappings;

COMMIT;

-- fixture
-- fixture
-- fixture

-- fixture postgresql-a0fd46be00e7c9a147c4
SELECT v.__id           as hss_order_id,
      v.__pushed_notes  as hss_pushed_note,
      v.__status        as hss_status,
      v.__is_valid      as hss_item_valid
FROM __hss_magento_sales_orders v
WHERE v.id = @id

-- fixture postgresql-a1395d0677b93f2a0679
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN c.__id IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND (c.customer_no IS NULL OR c.customer_no = '') THEN 'fixture' || s.email || 'fixture' || c.customer_no || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND sc.company_ext_id IS NOT NULL AND (sc.company_name IS NULL OR sc.company_name = '') THEN 'fixture' || s.email || 'fixture' || sc.company_ext_id || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND COALESCE(c.bill_to_customer_no, c.customer_no) IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.email !~* 'fixture' THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM __hss_shopify_sales_order s
LEFT JOIN __hss_ms_bc_customers c ON lower(s.email) = lower(c.email)
LEFT JOIN __hss_hexasync_shopify_companies sc ON sc.company_ext_id = COALESCE(c.bill_to_customer_no, c.customer_no) 
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-a15604e96735c474fc91
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_product_price_mismatch"
order by __updated_at desc
limit 1;

-- fixture postgresql-a189d36d44677f2322e3
SELECT value AS company_name
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-a2336c7f48e5383fa34b
SELECT COALESCE(t.pre_tax_amount::numeric, (o.total_price::numeric - o.total_tax::numeric)) AS taxable_amount,
      t.amount::numeric                                                                    AS tax_amount,
      CASE
        WHEN COALESCE(o.shipping_address_country_code, o.billing_address_country_code) = 'fixture'
          THEN t.title
        ELSE 'fixture' END                                                               AS tax_id,
      t.rate::numeric * 100                                                                AS tax_rate
FROM __hss_shopify_sales_order_tax t
      LEFT JOIN __hss_shopify_sales_order o ON t.order_id = o.order_id
WHERE EXISTS (SELECT 1
              FROM __hss_shopify_sales_order c
              WHERE c.order_id = t.order_id
                AND c.__id = @__id)

-- fixture postgresql-a246c385c27b405bae96
select v.__id as __from_id, 
  a.magento_shipping_method as "__id",
  a.syteline_shipping_method as "__destination_id", 
  a.*
from "__hss_magento_sales_orders" v

left join "shipping_method_mapping" a on a.magento_shipping_method = v.shipping_address_method

-- fixture postgresql-a24c21a8da2f657130ea
SELECT s.value AS default_shipping_agent_code
FROM **FixtureVariable1** s
WHERE UPPER(s.area) = 'fixture'
  AND UPPER(s.key) = 'fixture'
LIMIT 1

-- fixture postgresql-a25f4839a8273c1cf7ed
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

-- fixture
-- fixture
-- fixture
ALTER TABLE __hss_ms_bc_item_stock
  ADD COLUMN IF NOT EXISTS available_inventory_on_location varchar(10000);

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-a260b86c3199c14f8e5a
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_dataforma_emails" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-a2771454f109697cbb05
select
  s.__id as __from_id,
  case
    when nullif(upper(trim(s.shipping_address_country)), '') is null
      or nullif(trim(s.company_external_id), '') is not null
      or r.__id is not null
      or not exists (select 1 from "__hss_ms_bc_country_regions" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)
  end as __id,
  case
    when nullif(upper(trim(s.shipping_address_country)), '') is null
      or nullif(trim(s.company_external_id), '') is not null
      or r.__id is not null
      or not exists (select 1 from "__hss_ms_bc_country_regions" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)::text
  end as __destination_id
from "__hss_spf_retailer_applicants" s
left join "__hss_ms_bc_country_regions" r
  on upper(trim(r.code)) = nullif(upper(trim(s.shipping_address_country)), '') and r.__status & (2|4) = 0

-- fixture postgresql-a284c300d80f6c310564
SELECT 
  a.attribute_value as tariff_surcharge_amount,
  i.id as tariff_surcharge_item_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** a 
    ON v.id = a.entity_id and a.attribute_name = 'fixture'
LEFT JOIN **FixtureVariable3** m 
    ON a.attribute_name = m.magento_sales_order_attribute 
LEFT JOIN **FixtureVariable4** i 
    ON i.itemid = m.netsuite_sales_order_attribute_desc
where v.__id = @__id and (m.__status & 2) = 0

-- fixture postgresql-a2cb28bb0130adbea3ad
SELECT 
  v.item_no                                                             AS sku,
  v.available_inventory::numeric                                        AS quantity,
  w.shopify_location_id                                                 AS location_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** w 
      ON COALESCE(v.inventory_location_code, 'fixture') = w.bc_inventory_location_code
where v.__id = @__id

-- fixture postgresql-a2ee28dd2cf14fe01ff9
select t.order_nbr,
       t.order_type,
       o.order_name,
       o.order_id
from __hss_spf_fulfilled_sales_orders s
join __hss_shopify_sales_order o
    on o.order_id = s.order_id
join __hss_acu_sales_orders t
    on t.order_nbr = o.__destination_id
where (s.__status & 2) = 0
  and (t.__status & 2) = 0
  and lower(t.status) = 'fixture'
  and t.order_nbr > '{{ fixture_value }}'
order by t.order_nbr
limit {{ fixture_value }};

-- fixture postgresql-a31eb68128d6e6bcc7d9
SELECT b.__id AS id
FROM "__hss_acu_pm_buildings" b
WHERE b.__status & 2 = 0
  AND COALESCE(TRIM(@address_id), '') <> ''
  AND TRIM(b.address_id) = TRIM(@address_id);

-- fixture postgresql-a34188ccf83ebce65cf6
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_googlesheets_staff_account_import" s
left join "__hss_spf_staff_members" t on t.name = s.contact_owner

-- fixture postgresql-4c46003f876550c31799
select v.__id as __from_id,
  p.__id AS __id,
  p.__source_id AS __source_id,
  p.__destination_id AS __destination_id
from hss_cust12_product_stock v
left join "hss_cust12_full_product" p on p.sku = v.sku

-- fixture postgresql-a3d7e879389f8853d1c9
SELECT t. FROM "aar_qbd_vrr_vrr_payments" as t
WHERE t.__id = uuid(@id)

-- fixture postgresql-a42d460021d02e7b50ab
select to_char(p.record_date::timestamptz - INTERVAL 'fixture', 'fixture') as record_date
from **FixtureVariable1** p
order by p.record_date desc
limit 1;

-- fixture postgresql-a4517eb1b65f86188df3
update __hss_magento_sales_orders
set 
  __destination_id = t.co_num, 
  __status = (__hss_magento_sales_orders.__status | 1) # 1 -- fixture
from __hss_syteline_conum t
where
  t.co_num = __hss_magento_sales_orders.increment_id
  and __hss_magento_sales_orders.__destination_id is null;
select 1 as result;

-- fixture postgresql-a477d21692e9ba8a78bb
SELECT m.bc_sales_code        AS bc_sales_code,
       sc.price_list_id       AS price_list_id,
       sc.publication_id      AS publication_id,
       sc.title               AS catalog_title,
       sc.price_list_currency AS currency
FROM schema_sales_code_catalog_mapping m
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.id

-- fixture postgresql-a4784124c85c9b83f129
SELECT
    i.inventory_id,
    i.description,
    i.source_data
FROM schema_refund_orders_non_stock_items i

-- fixture postgresql-a488f6e60fcb7134a696
select created_at, updated_at
from __hsr_sales_order_report
order by created_at desc, updated_at desc
limit 1;

-- fixture postgresql-a498a46fd69274b97a7e
SELECT t.gateway AS payment_gateway
FROM __hss_spf_sales_order_transactions t
WHERE (t.kind = 'fixture' OR t.kind = 'fixture')
  AND t.order_name = @order_name
ORDER BY t.created_at
LIMIT 1

-- fixture postgresql-a4e4f71806b7d7fd140b
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS non_stock_items_page_size
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-a51bb8ce580bff751990
SELECT 
  tmi.invoice,
  tmi.wodate,
  tmi.outdate, 
  tmi.vhno,
  tmi.comments    
FROM
  "**FixtureVariable1**" tmi 
JOIN "**FixtureVariable2**" tmci ON tmi.__source_id = tmci.__source_id
ORDER BY tmi.invoice
LIMIT @__limit

-- fixture postgresql-a5b30449613f56a7fcd3
SELECT 
  m.magento_product_availability_id
FROM __hss_netsuite_item i
LEFT JOIN __hss__product_availability_mapping m on i.custitem_tpi_productavailability = m.netsuite_product_availability_id AND (m.__status & 2) = 0
where i.__id = @__id

-- fixture postgresql-a5df276b195bb8f97227
select value as look_back_period
from __hss_profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-a64b0bcdf3d37be4f329
UPDATE __hss_profile_settings
   SET area = 'fixture', key = 'fixture'
 WHERE upper(area) = 'fixture' AND upper(key) = 'fixture';

-- fixture postgresql-a6574f207c614ac52c42
SELECT t.pre_tax_amount, t.amount, t.title, t.rate
FROM __hss_spf_refunded_sales_order_tax_lines t
WHERE EXISTS (SELECT 1
              FROM __hss_spf_refunded_sales_orders c
              WHERE c.refund_id = t.refund_id
                AND c.__id = @__id)

-- fixture postgresql-a66af1504c097655214b
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "__hss_hs_spf_product_statuses" s
left join "__hss_hs_spf_products" t on t.sku = s.sku

-- fixture postgresql-a6a27139eaf0674317bb
SELECT
  COALESCE(
    string_agg(regexp_replace(ca.value, 'fixture', ''), ' - ' ORDER BY ca.__id),
    ''
  ) AS marketplacer_your_reference
FROM **FixtureVariable1** ref
INNER JOIN **FixtureVariable2** ca
  ON ca.key = ref.custom_attribute_key
  AND ca.order_id = @order_id
  AND ca.value IS NOT NULL
  AND ca.value <> ''
WHERE ref.app_id = @order_app_id
  AND ref.__status & (2|4) = 0

-- fixture postgresql-a6bd4242cc722e164414
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.package_id = s.package_id

-- fixture postgresql-a6cc09d943c3fe8d6b9a
select v.__id as __from_id, 
  v.__id,
  v.invoice_total as __destination_id,
  v.invoice_total
from "__hss_sl_to_mag_ar_invoice_credit_memo" v
where v.__id = @__id
order by v.__id
offset 0
limit 1

-- fixture postgresql-a6ee59f844baff9e87f9
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS ar_invoice_page_size
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_from_date
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-a6f35b881a18ef00bf0d
SELECT icm.inv_num                   AS invoice_num,
      icm.amount                    AS invoice_total,
      icm.cust_num,
      icm.inv_date                  AS invoice_date,
      icm.due_date,
      COALESCE(CASE
                  WHEN icm.inv_num ILIKE 'fixture' OR
                      icm.inv_num ILIKE 'fixture'
                    THEN (SELECT CAST(der_tc_amt_total AS decimal)
                          FROM __hss_syteline_ar_open_transactions
                          WHERE inv_num = icm.inv_num
                            AND (__status & 2) = 0
                          ORDER BY record_date DESC
                          LIMIT 1)
                  ELSE (SELECT SUM(CAST(der_tc_amt_total AS decimal))
                        FROM __hss_syteline_ar_transactions
                        WHERE apply_to_inv_num = icm.inv_num) END,
                0)                   AS invoice_remaining,
      CASE
        WHEN icm.inv_num ILIKE 'fixture' OR
              icm.inv_num ILIKE 'fixture' OR
              icm.inv_num ILIKE 'fixture'
          THEN (SELECT inv_seq
                FROM __hss_syteline_ar_transactions
                WHERE inv_num = icm.inv_num
                ORDER BY record_date DESC
                LIMIT 1)
        ELSE '1' END                AS chk_ref,
      (SELECT MAX(record_date)
        FROM __hss_syteline_ar_transactions
        WHERE (apply_to_inv_num = icm.inv_num
          OR inv_num = icm.inv_num)) AS last_record_date
FROM __hss_syteline_invoice_credit_memo icm
WHERE inv_num = @inv_num
  OR inv_num = @apply_to_inv_num

-- fixture postgresql-a6f39eb53d66305881a9
SELECT CASE
        WHEN o.source_name = 'fixture' THEN 'fixture' || REPLACE(order_name, 'fixture', 'fixture')
        ELSE REPLACE(order_name, 'fixture', 'fixture') END                            AS order_nbr,
      CASE
        WHEN COALESCE(o.shipping_address_country_code, 'fixture') = 'fixture' THEN 'fixture'
        ELSE 'fixture'
        END                                                                AS customer_tax_zone,
      CASE
        WHEN o.source_name = 'fixture' THEN 'fixture'
        WHEN c.__destination_id != '{}' THEN c.__destination_id END AS customer_id,
      COALESCE(c.note, '')                                                 AS customer_note
FROM __hss_shopify_sales_order o
      -- fixture
      -- fixture
      -- fixture
      -- fixture
      -- fixture
      LEFT JOIN LATERAL (
        SELECT cc.__destination_id, cc.note
        FROM __hss_shopify_sales_order_customers cc
        WHERE cc.customer_id = o.customer_id
        ORDER BY (cc.__destination_id IS NOT NULL AND cc.__destination_id != '{}') DESC NULLS LAST,
                 -- fixture
                 -- fixture
                 NULLIF(cc.updated_at, '')::timestamptz DESC NULLS LAST,
                 cc.__updated_at DESC NULLS LAST, -- fixture
                 cc.__id
        LIMIT 1
      ) c ON TRUE
WHERE o.__id = @__id

-- fixture postgresql-a7a3c61ef6580c0e99ef
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.inventory_id

-- fixture postgresql-a7a8c8404db4986390cd
(SELECT TRIM(a.gtin) FROM "__hss_acu_stock_items" a
 WHERE (a.__status & 2) <> 2
 GROUP BY TRIM(a.gtin)
 HAVING COUNT(*) = 1)

-- fixture postgresql-a7ec7b3d66c0a88e1b23
UPDATE __hss_skyfish_images
SET __status = __status | 1
WHERE sku = @sku
RETURNING __id;

-- fixture postgresql-a82cdcb6f609aa53bc67
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_sales_order_transactions" s
left join "__hss_spf_acu_sales_order_details" t on t.order_id = s.order_id

-- fixture postgresql-a85b743065470114be9e
WITH OrderShipments AS (
  SELECT DISTINCT
    sl.order_type,
    sl.order_nbr,
    sl.shipment_nbr
  FROM "**FixtureVariable1**" sl
  WHERE NULLIF(sl.order_type, '') IS NOT NULL
    AND NULLIF(sl.order_nbr, '') IS NOT NULL
    AND NULLIF(sl.shipment_nbr, '') IS NOT NULL
)
SELECT
  os.order_type,
  os.order_nbr,
  CAST(COUNT(DISTINCT os.shipment_nbr) AS VARCHAR) AS shipment_count,
  CAST(
    COUNT(DISTINCT CASE
      WHEN UPPER(sh.status) = 'fixture'
      AND UPPER(ar.doc_type) = 'fixture'
      AND UPPER(ar.status) = 'fixture'
      THEN ar.ref_nbr
    END)
    AS VARCHAR
  ) AS closed_invoice_count
FROM OrderShipments os
LEFT JOIN "**FixtureVariable2**" sh
  ON sh.shipment_nbr = os.shipment_nbr
LEFT JOIN "**FixtureVariable3**" t
  ON t.shipment_nbr = os.shipment_nbr
LEFT JOIN "**FixtureVariable4**" ar
  ON ar.ref_nbr = t.reference_nbr
  AND ar.doc_type = t.tran_type
GROUP BY
  os.order_type,
  os.order_nbr

-- fixture postgresql-a88090dbea80b7c18ac4
SELECT
  (
    SELECT TRIM(e.email)
    FROM "**FixtureVariable1**" e
    WHERE TRIM(e.contact_id) = TRIM(@id)
      AND COALESCE(TRIM(e.email), '') <> ''
    ORDER BY NULLIF(TRIM(e.id), '')::bigint
    LIMIT 1
  ) AS acu_email,
  (
    SELECT TRIM(p.formatted_phone_number)
    FROM "**FixtureVariable2**" p
    WHERE LOWER(TRIM(p.root_root)) = 'fixture'
      AND TRIM(p.root_id) = TRIM(@id)
      AND COALESCE(TRIM(p.formatted_phone_number), '') <> ''
      AND LOWER(COALESCE(TRIM(p.private), 'fixture')) <> 'fixture'
    ORDER BY NULLIF(TRIM(p.id), '')::bigint
    LIMIT 1
  ) AS acu_phone1;

-- fixture postgresql-a8d310579f66e69f0600
SELECT *
FROM __hss_ms_bc_item_stock v
where v.item_no = @item_no

-- fixture postgresql-a8df99794ac985cef0a4
select to_char(to_timestamp(updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_netsuite_itemfulfillmentline p
order by to_timestamp(updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-a924a797992ec9afcad1
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_hexasync_shopify_customer_company_assignment" s
left join "__hss_hexasync_shopify_customers" t 
      on t.customer_no = s.customer_no
        and t.__destination_id is not null 
        and t.__destination_id != '{}'
        and t.__destination_id != '{}'

-- fixture postgresql-a962f4a351172d7e52a7
(SELECT v.sku FROM "__hss_shopify_productvariant" v
 WHERE v.sku IS NOT NULL AND (v.__status & 2) <> 2)

-- fixture postgresql-a9ecd1d812998f88082e
SELECT 
  i.order_id
from "__hss_indmar_shipment_not_synced_notification" s
left join "__hss_syteline_shipment_line_items" i on s.shipmentid = i.shipmentid
where s.__id = @__id
group by i.order_id

-- fixture postgresql-aa20e9102a41a63d715d
DELETE FROM __hss_syteline_ar_transactions WHERE row_pointer NOT IN (SELECT row_pointer FROM __hss_syteline_ar_open_transactions WHERE __status = 1) AND apply_to_inv_num = '1';
SELECT 1 AS result

-- fixture postgresql-aa4642bd331b5e063902
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.order_name NOT LIKE 'fixture' THEN 'fixture' || s.order_name || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_invalid_order
FROM __hss_shopify_sales_order s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-aa93e22549cfa8a3302d
SELECT COUNT(*) > 1 AS is_duplicated
FROM __hss_ms_bc_customers v
WHERE v.__status & 2 = 0
AND NULLIF(TRIM(@email::text), '') IS NOT NULL
AND LOWER(TRIM(v.email)) = LOWER(TRIM(@email))

-- fixture postgresql-aac3b8455a855cf9a63f
SELECT (EXISTS (SELECT 1
              FROM __hss_hexasync_shopify_customer_company_assignment AS sub
              WHERE sub.email = main.email
                AND sub.active = '1'
                AND sub.company_no != main.company_no
                AND __destination_id != '{}'))::text AS is_duplicated
FROM __hss_hexasync_shopify_customer_company_assignment AS main
WHERE email = @email AND company_no = @company_no

-- fixture postgresql-aadcc1df0f242e2f3c64
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
      on t.order_id = s.order_id and lower (t.__is_valid::text) = 'fixture'

-- fixture postgresql-ab2289068bf5485c5333
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-ab824e97424dd3a937be
select to_char(p.updated::timestamptz - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from __hss_klaviyo_audience_profiles p
order by p.updated desc
limit 1;

-- fixture postgresql-abc4bb97d55d18924112
UPDATE __hss_netsuite_company
SET __destination_id = NULL, __status = __status | 1
WHERE __id IN ({{ fixture_value }});

-- fixture postgresql-abe20af81c9832eb6195
SELECT r.acumatica_order_type,
      r.priority,
      SPLIT_PART(r.rule, '||', 1) AS rule_source_name,
      SPLIT_PART(r.rule, '||', 2) AS rule_shipping_source,
      SPLIT_PART(r.rule, '||', 3) AS rule_fulfillment_service,
      SPLIT_PART(r.rule, '||', 4) AS rule_shipping_code
FROM **FixtureVariable1** r

-- fixture postgresql-abf8985ed5dc57a1f78e
SELECT t.__destination_id AS id
FROM "__hss_shipstation_packages" t
LEFT JOIN "__hss_acu_shipvia_packages" p
    ON UPPER(p.box_id) = UPPER(t.__destination_id)
    AND UPPER(p.carrier_id) = UPPER(@carrier_id)
WHERE p.box_id IS NULL

-- fixture postgresql-ac12ee37dfb95618c214
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS order_page_size
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_from_date
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-ac62757fef49a302757e
SELECT assignee AS trello_mentions
FROM **FixtureVariable1**
WHERE task_id = '**FixtureVariable2**'
  AND __status & 2 = 0
LIMIT 1

-- fixture postgresql-acee75b190646c545016
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
SELECT o.__id                                                      AS __from_id,
        CASE
        WHEN o.source_name = 'fixture' THEN o.__id
        ELSE c.__id END                                            AS __id,
        CASE
        WHEN o.source_name = 'fixture' THEN o.__id
        WHEN c.__destination_id IS NOT NULL AND c.__destination_id != '{}'
          THEN c.__id END                                          AS __destination_id
FROM __hss_shopify_sales_order o
      -- fixture
      -- fixture
      LEFT JOIN LATERAL (
        SELECT cc.__id, cc.__destination_id
        FROM __hss_shopify_sales_order_customers cc
        WHERE cc.customer_id = o.customer_id
        ORDER BY (cc.__destination_id IS NOT NULL AND cc.__destination_id != '{}') DESC NULLS LAST,
                 -- fixture
                 -- fixture
                 NULLIF(cc.updated_at, '')::timestamptz DESC NULLS LAST,
                 cc.__updated_at DESC NULLS LAST, -- fixture
                 cc.__id
        LIMIT 1
      ) c ON TRUE

-- fixture postgresql-ad07a80269183add3edf
SELECT o.__id                              AS __from_id,
      p.__id,
      o.__source_id,
      p.__destination_id,
      p.item_no                           AS sku,
      ROW_NUMBER() OVER (ORDER BY l.__id) AS item_no,
      p.description                       AS name,
      l.line_item_quantity                AS quantity,
      l.line_item_price                   AS price_line,
      l.line_item_fulfillment_service,
      p.unit_price                        AS price,
      o.currency,
      p.global_dimension_1_code           AS dimension_1,
      p.global_dimension_2_code           AS dimension_2
FROM __hss_shopify_maileg_sales_orders o
      LEFT JOIN __hss_shopify_sales_order_line_items l ON o.order_id = l.order_id
      LEFT JOIN __hss_bc_product p ON l.line_item_sku = p.item_no

-- fixture postgresql-ad2f53eef25fcf2ce6d2
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_product_status_mismatch"
order by __updated_at desc
limit 1;

-- fixture postgresql-ad65c5c95d8b938d597c
SELECT 
  br.code   AS billing_state_code,
  sr.code   AS shipping_state_code
FROM **FixtureVariable1** v
LEFT JOIN "**FixtureVariable2**" br ON v.billing_address_region = br.name
LEFT JOIN "**FixtureVariable2**" sr ON v.shipping_address_region = sr.name
WHERE v.__id = @__id

-- fixture postgresql-ad7b09fcdd199c3e4ced
SELECT MAX(CASE WHEN t.variant = 'fixture' THEN t.maileg_description END) AS title,
       MAX(CASE WHEN t.variant = 'fixture' THEN t.maileg_description END)  AS description
FROM __hss_ms_bc_item_translation t
      LEFT JOIN "__hss_reference_language_code_mappings" m
                ON t.language_code = m.language_code_3
                  AND LOWER(m.is_default_language) = 'fixture'
WHERE t.item_no = @item_no
  AND m.language_code_3 IS NOT NULL

-- fixture postgresql-ad841537592173712031
SELECT COUNT(*)::int AS total,
       string_agg(line, E'fixture' ORDER BY rn) FILTER (WHERE rn <= '{{ fixture_value }}'::int) AS lines
FROM (
  SELECT '- ' || s.order_name || 'fixture' || COALESCE(NULLIF(split_part(s.__pushed_notes, E'fixture', 1), ''),
                             CASE WHEN (s.__status & 32) > 0 THEN 'fixture' ELSE 'fixture' END) AS line,
         row_number() OVER (ORDER BY s.order_name) AS rn
  FROM __hss_shopify_sales_order s
  WHERE s.__destination_id IS NULL
    AND (s.__status & (2|4)) = 0
    AND s.created_at::timestamptz >= now() - make_interval(days => '{{ fixture_value }}'::int)
    AND EXISTS (SELECT 1
                FROM __hss_audit_orders_not_syncing a
                WHERE a.order_name = s.order_name
                  AND (a.__status & 2) = 0
                  AND a.__last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                                        FROM __hss_audit_orders_not_syncing_daily_summaries))
) t

-- fixture postgresql-ad853d0ef18c664af2e8
SELECT 
  a.attribute_name, 
  a.attribute_value,
  m.attribute_type, 
  m.magento_product_attribute
FROM "__hss_netsuite_item" i
LEFT JOIN "__hss_netsuite_item_attributes" a ON i.id = a.id 
LEFT JOIN "__hss__mapping_product_attributes" m 
  ON a.attribute_name = m.netsuite_item_attribute 
  AND (
      m.excluded_matrix_type IS NULL
      OR i.matrixtype IS NULL
      OR m.excluded_matrix_type not like '%' || i.matrixtype || '%'
    )
WHERE 
  m.magento_product_attribute IS NOT NULL
  AND LOWER(m.attribute_type) = 'fixture'
  AND (m.__status & 2) = 0 
  AND i.__id = @__id

-- fixture postgresql-ad8db6dd9e9b2e572c57
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN b.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_coli_quantity_mapping s
      LEFT JOIN __hss_bc_product b ON s.sku = b.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-ada8a06d2488750862e8
SELECT
    s.item_no                               AS item_no,
    s.available_inventory_b2c               AS available_inventory,
    i.quantity                              AS shopify_quantity,
    s.description                           AS description
FROM **FixtureVariable1** s
INNER JOIN **FixtureVariable2** w
    ON (
         s.inventory_location_code = w.bc_inventory_location_code
         OR (s.inventory_location_code IS NULL AND w.bc_inventory_location_code = 'fixture')
       )
INNER JOIN **FixtureVariable3** i
    ON s.item_no = i.sku
    AND i.location_id = w.shopify_location_id
    AND lower(i.quantity_name) = 'fixture'
    AND (i.__status & 2) = 0
WHERE abs(s.available_inventory_b2c::numeric - i.quantity::numeric) > '{{ fixture_value }}'::numeric
  AND s.item_no > '{{ fixture_value }}'
  AND (s.__status & 7) = 0
ORDER BY s.item_no
LIMIT '{{ fixture_value }}'::int

-- fixture postgresql-adb08b33e0b3941c3a58
select coalesce(r."code", c.state) as magento_region, r.id as magento_region_id
from "__hss_netsuite_company" c
left join "__hss_magento_region" r on c.state = r.code or c.state = r.name
where c.__id = @__id

-- fixture postgresql-adc5319c104fd679d1d2
SELECT m.shipping_agent_code
FROM "__hss_reference_shipping_agent_mappings" m
WHERE m.__status & 2 = 0
  AND m.shopify_shipping_title <> ''
  AND (m.shopify_shipping_title = @shipping_lines_title::text
    OR (lower(m.match_type) = 'fixture' AND starts_with(@shipping_lines_title::text, m.shopify_shipping_title)))
  AND (coalesce(nullif(m.country_code, ''), '*') = '*' OR upper(m.country_code) = @shipping_address_country_code::text)
ORDER BY length(m.shopify_shipping_title) DESC, coalesce(nullif(m.country_code, ''), '*') = '*'
LIMIT 1

-- fixture postgresql-adedfee9f6e1b922acee
SELECT TO_CHAR(TO_TIMESTAMP(system_modified_at, 'fixture') - INTERVAL 'fixture', 'fixture') AS last_datetime_modified
FROM __hss_bc_customer_addresses
WHERE system_modified_at IS NOT NULL
ORDER BY TO_TIMESTAMP(system_modified_at, 'fixture') DESC
LIMIT 1;

-- fixture postgresql-adf5113dda32e6d4ef6d
SELECT
  v.__destination_id  AS media_id,
  c.media_id          AS alt_text,
  v.position          AS media_position
FROM **FixtureVariable1** c
LEFT JOIN **FixtureVariable2** v
  ON c.sku = v.sku
WHERE v.__destination_id IS NOT NULL
  AND v.__destination_id LIKE 'fixture'
  AND c.__id = @__id
ORDER BY v.position::numeric, v.created::timestamp

-- fixture postgresql-ae578bf1c2c1c17d5186
SELECT s.__id                 AS __from_id,
      s.__id,
      CASE
        WHEN b.__destination_id = '{}' OR b.__destination_id IS NULL
          THEN s.__id::text
        ELSE b.__destination_id
        END                  AS __destination_id,
      COALESCE(s.sku, b.sku) AS sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      FULL OUTER JOIN (SELECT sku,
                              COALESCE(MIN(CASE
                                              WHEN __destination_id = __source_id THEN NULL
                                              ELSE __destination_id
                                          END), '{}') AS __destination_id
                        FROM __hss_skyfish_images
                        WHERE __is_valid = TRUE
                        GROUP BY sku) b
                      ON s.sku = b.sku

-- fixture postgresql-ae5cf964abe694227c52
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_magento_salesorder p
order by p.updated_at desc
limit 1;

-- fixture postgresql-aec24f68c210532982d2
SELECT string_agg(DISTINCT twin.sku, ', ') AS active_twin_skus
FROM "__hss_shopify_productvariant" v
JOIN "__hss_ms_365_dropship" twin
  ON twin.__id <> @__id
 AND (twin.__status & 2) = 0
 AND v.sku IN (twin.sku, twin.upc)
WHERE (v.sku = @sku OR v.sku = @upc)
  AND (v.__status & 2) = 0
  AND (@__status & 2) <> 0

-- fixture postgresql-aecfaa7fd717d0e5ce06
SELECT o.__id                                                               AS __id,
      COALESCE(
          (COALESCE(o.shipping_address_zip, '1') ~ v1.postal_code_validation_regexp AND
            COALESCE(o.billing_address_zip, '1') ~ v2.postal_code_validation_regexp)::text,
          'fixture'
      )                                                                    AS is_valid_postcode
FROM __hss_spf_refunded_sales_orders o
      LEFT JOIN __hss_acumatica_country_validation v1
                ON COALESCE(o.shipping_address_country_code, 'fixture') = v1.country_id
      LEFT JOIN __hss_acumatica_country_validation v2
                ON COALESCE(o.billing_address_country_code, 'fixture') = v2.country_id
WHERE o.__id = @__id

-- fixture postgresql-95e4b48c0a7c1aa5c164
select v.__id as __from_id,
  l.*
from hss_shopify_products_channels v
left join "hss_cust12_full_product" l on l.sku = v.sku
where (l.__status & 2) = 0

-- fixture postgresql-aee575b5b6ed44356173
select 
  p.cust_num,
  p.cust_seq,
  case when p.cust_type is null or p.cust_type = '' then 'fixture' else p.cust_type end as cust_type,
  p.name,
  p.account_name,
  p.customer_email_addr,
  p.bill_to_email,
  p.ship_to_email,
  p.internal_email_addr,
  p.external_email_addr,
  p.ind_dropship,
  p.addr_1, p.addr_2, p.addr_3, p.addr_4,
  p.city, p.country, p.state, p.zip,
  p.phone_1, p.phone_2, p.phone_3
from __hss_syteline_customers p
where 
  p.cust_seq = '1'
  and (
    (p.cust_num = @lastId and p.cust_seq > @lastSeq)
    or p.cust_num > @lastId
  )
order by p.cust_num, p.cust_seq
LIMIT @pageSize::numeric

-- fixture postgresql-af880d51159a0ce45807
(SELECT 1
 FROM "**FixtureVariable1**" i
 JOIN "**FixtureVariable2**" w
   ON w.shopify_warehouse_id = i.location_id
  AND UPPER(w.warehouse_code) = 'fixture'
  AND (w.__status & 6) = 0
 WHERE ARRAY[_.sku, _.upc] && ARRAY(
         SELECT unnest(ARRAY[twin.sku, twin.upc])
         FROM "**FixtureVariable3**" twin
         WHERE (twin.__status & 2) <> 0)
   AND i.sku IN (_.sku, _.upc)
   AND i.sku IN (
         SELECT unnest(ARRAY[twin.sku, twin.upc])
         FROM "**FixtureVariable3**" twin
         WHERE (twin.__status & 2) <> 0)
   AND i.sku IN (SELECT v.sku FROM "**FixtureVariable4**" v WHERE (v.__status & 2) = 0)
   AND i.quantity_name = 'fixture'
   AND (i.__status & 2) = 0
   AND i.quantity::numeric <> CASE WHEN COALESCE(NULLIF(regexp_replace(_.ats, '{}', '', 'fixture'), ''), '1')::numeric <= 2
                                   THEN 0
                                   ELSE regexp_replace(_.ats, '{}', '', 'fixture')::numeric END
 LIMIT 1)

-- fixture postgresql-afd3fdf25d17fd01a6e4
SELECT c.admin_id AS owner_id
FROM **FixtureVariable1** v
      LEFT JOIN **FixtureVariable2** c
            ON c.email = v.email
WHERE v.__id = @__id

-- fixture postgresql-afd5ddd7a493ea3dd3ca
select 
  s.__id as __from_id,
  t.__id,
  c.external_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
      on t.company_ext_id = s.company_ext_id
left join "**FixtureVariable3**" c
      on c.external_id = s.company_ext_id
where t.__destination_id != '{}'
      and t.__destination_id != '{}'

-- fixture postgresql-b0834d0c8f6b064fbd95
SELECT
  n.title,
  n.item_no,
  n.description
FROM "schema_non_item_skus" n
WHERE n.title IN ('fixture', 'fixture')

-- fixture postgresql-b0d2852591a88e13e6cf
SELECT
    s.item_no                               AS item_no,
    s.available_inventory                   AS available_inventory,
    i.quantity                              AS shopify_quantity,
    s.description                           AS description
FROM **FixtureVariable1** s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
INNER JOIN **FixtureVariable2** w
    ON (
         s.inventory_location_code = w.bc_inventory_location_code
         OR (s.inventory_location_code IS NULL AND w.bc_inventory_location_code = 'fixture')
       )
INNER JOIN **FixtureVariable3** i
    ON s.item_no = i.sku
    AND i.location_id = w.shopify_location_id
    AND lower(i.quantity_name) = 'fixture'
    AND (i.__status & 2) = 0
WHERE abs(s.available_inventory::numeric - i.quantity::numeric) > '{{ fixture_value }}'::numeric
  AND s.item_no > '{{ fixture_value }}'
  AND (s.__status & 7) = 0
ORDER BY s.item_no
LIMIT '{{ fixture_value }}'::int

-- fixture postgresql-b0ddc7c4337eadaf0fbb
UPDATE "__hss_spf_product_sales_channel_publications"
SET __status = __status | 1
WHERE sku = @sku
RETURNING __id;

-- fixture postgresql-b12fa2354b3360591c78
SELECT warehouse_id                                  AS source_code,
      description                                   AS name,
      description                                   AS description,
      COALESCE(__hss_magento_regions.id, '')        AS region_id,
      COALESCE(__hss_acumatica_warehouse.state, '') AS region,
      LOWER(active)                                 AS enabled,
      COALESCE(postal_code, '1')                AS postcode,
      COALESCE(country, 'fixture')                       AS country_id
FROM __hss_acumatica_warehouse
        LEFT JOIN __hss_magento_regions ON __hss_magento_regions.country_id = __hss_acumatica_warehouse.country AND
                                            __hss_magento_regions.code = __hss_acumatica_warehouse.state
WHERE __hss_acumatica_warehouse.warehouse_id > '{{ fixture_value }}' AND (__hss_acumatica_warehouse.__status & 2) = 0 
ORDER BY __hss_acumatica_warehouse.warehouse_id

-- fixture postgresql-b13cce5384e14b81ecd3
SELECT 
    COALESCE(@shipping_lines_source, source) AS shipping_source,
    COALESCE(@shipping_lines_code, shipping_code) AS shipping_code
FROM **FixtureVariable1**
WHERE source IS NOT NULL 
    AND shipping_code IS NOT NULL 
    AND order_id = @order_id
ORDER BY shipping_line_id DESC NULLS LAST
LIMIT 1

-- fixture postgresql-b19842cc8e2a7e84c819
SELECT c.alt_number AS business_account
FROM **FixtureVariable1** c
WHERE c.id = @company_id;

-- fixture postgresql-b1b162c0b1b002c98e5b
SELECT comp_id, start_date, end_date, record_date 
FROM __hss_syteline_unit_warranties 
WHERE comp_id = @comp_id 
ORDER BY end_date DESC 
LIMIT 1

-- fixture postgresql-b1ebb35c75ffd28a1f5c
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
  on t.id = ('fixture' || s.location_id)

-- fixture postgresql-b201a723b59ff36d9a71
SELECT
  v.sku                                        AS sku,
  v.quantity::numeric                          AS quantity,
  v.original_unit_price_presentment::numeric   AS unit_price,
  v.tax_lines_rate                             AS tax_lines_rate,
  v.discounted_unit_price_after_all_discounts_presentment::numeric AS discounted_unit_price,
  i.description                                AS description
FROM "**FixtureVariable1**" v
      LEFT JOIN "**FixtureVariable2**" i
                ON v.sku = i.item_no
WHERE (v.__status & 2) = 0
  AND EXISTS (SELECT 1
              FROM "**FixtureVariable3**" c
              WHERE c.order_id = v.order_id
                AND c.__id = @__id)

-- fixture postgresql-b2069b8e5b2e40ffe285
SELECT
  t.tax_sku       AS tax_line_item_no,
  i.description   AS tax_line_description,
  @total_tax::numeric AS tax_line_unit_price
FROM "**FixtureVariable1**" t
LEFT JOIN "**FixtureVariable2**" i
  ON t.tax_sku = i.item_no
WHERE t.tax_sku IS NOT NULL
  AND t.country_code = COALESCE(@shipping_address_country_code, @billing_address_country_code)
  AND t.state_code   = COALESCE(@shipping_address_province_code, @billing_address_province_code)
  AND @total_tax::numeric > 0
  AND NULLIF(TRIM(@retailer_customer_no), '') IS NULL

-- fixture postgresql-b220a0d4fe5db60a9c77
select
  max(case when upper(key) = 'fixture' then value end) as delay_period,
  max(case when upper(key) = 'fixture' then value end) as starting_point,
  max(case when upper(key) = 'fixture' then value end) as limit
from **FixtureVariable1**
where upper(area) = 'fixture';

-- fixture postgresql-b23abaf1c767cce3dcff
SELECT s.__id AS __from_id,
      s.__id,
      CASE
        WHEN b.__destination_id = '{}' OR b.__destination_id IS NULL THEN s.__id::text
        ELSE b.__destination_id
        END  AS __destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN (SELECT COALESCE(MIN(CASE
                                        WHEN __destination_id = __source_id THEN NULL
                                        ELSE __destination_id END), '{}') AS __destination_id,
                        item_no
                  FROM __hss_bc_product_metafields
                  WHERE __is_valid = 'fixture'
                  GROUP BY item_no) b
                ON s.sku = b.item_no

-- fixture postgresql-b2622b0f044a3b31f780
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_faire_acu_sales_orders" s
left join "__hss_acu_faire_customers_mappings" t on t.faire_customer_id = s.retailer_id

-- fixture postgresql-b31bf2c6107048da0f0b
select
  o.__id as __from_id,
  c.__id,
  c.__destination_id,
  c.__source_id,
  c.customer_bc_no,
  c.name,
  c.phone_no,
  c.payment_terms_code
from __hss_shopify_maileg_sales_orders o
left join __hss_bc_customers c on lower(o.email) = lower(c.email)

-- fixture postgresql-b32f28065ba1997657f7
select m.item_id, m.item_sku, (COALESCE(l._quantity, l.quantity))::numeric * (-1) as quantity
from "__hss_netsuite_itemfulfillment" f
left join "__hss_netsuite_itemfulfillmentline"  l on f.id = l."transaction" 
left join "__hss_netsuite_item" i on l.item = i.id 
left join "__hss_magento_salesorder" o on f.previousdoc = o."__destination_id" 
left join "__hss_magento_sales_order_line_item" m on position(i.itemid in m.item_sku) > 0 and o.id = m.order_id 
where f.__id = @__id
group by m.item_id, m.item_sku, (COALESCE(l._quantity, l.quantity))::numeric * (-1)

-- fixture postgresql-b33951c72978b7193ac0
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spf_companies p
order by p.updated_at desc
limit 1;

-- fixture postgresql-b346eb3d2500d06ce9eb
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_refunded_sales_orders" s
left join "__hss_spf_refunded_sales_order_transactions" t
          on t.refund_id = s.refund_id
          and lower(t.kind) = 'fixture'

-- fixture postgresql-b392dcc7ddc3dfd20e6f
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN c.__id IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND (c.customer_bc_no IS NULL OR c.customer_bc_no = '') THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.email !~* 'fixture' THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.customer_phone !~* 'fixture' THEN 'fixture' || s.customer_phone || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_phone !~* 'fixture' THEN 'fixture' || s.billing_address_phone || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.shipping_address_phone !~* 'fixture' THEN 'fixture' || s.shipping_address_phone || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** c ON lower(s.email) = lower(c.email)
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-b395917d9b1c56e6e423
SELECT __id
FROM "**FixtureVariable1**"
WHERE (header_updated_at != @header_updated_at OR current_quantity = '1')
  AND __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-b3eb7c7710f42944930c
SELECT (NOW() > @next_full_pull::timestamptz
        AND EXTRACT(HOUR FROM NOW() AT TIME ZONE 'fixture') >= @window_start_hour_utc::int
        AND EXTRACT(HOUR FROM NOW() AT TIME ZONE 'fixture') < @window_start_hour_utc::int + @window_length_hours::int)::varchar AS can_full_pull;
SELECT TO_CHAR(DATE_TRUNC('fixture', NOW() AT TIME ZONE 'fixture') + INTERVAL 'fixture' + MAKE_INTERVAL(hours => @window_start_hour_utc::int), 'fixture') AS next_full_pull;

-- fixture postgresql-b3ed961f3c1be61c4606
select
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_acumatica_product_stock" s
left join "__hss_shopify_product_variants" t on t.sku = s.inventory_id
where exists (
  select 1
  from "__hss_shopify_product" r
  where r.id = t.product_id and r.__status & 2 = 0
)

-- fixture postgresql-b3ef94d4be6d33732339
SELECT COALESCE(UPPER(p.inventory_id), 'fixture')                    AS item_sku,
      COALESCE(UPPER(p.description), l.line_item_sku, l.line_item_name)   AS line_description,
      l.line_item_quantity                                                AS item_qty_ordered,
      l.line_item_price::numeric                                          AS item_price
FROM **FixtureVariable1** l
      LEFT JOIN **FixtureVariable2** p ON lower(l.line_item_sku) = lower(p.inventory_id)
WHERE EXISTS (SELECT 1
              FROM **FixtureVariable3** o
              WHERE o.order_id = l.order_id
                AND o.__id = @__id)
      AND l.line_item_id IS NOT NULL

-- fixture postgresql-a95095636895c7d6eecd
select v.__id as __from_id,
  l.*
from hss_cust12_full_product v
left join "hss_cust12_product_brand_category" l on l.sku = v.sku

-- fixture postgresql-b41c7c6bdf0a34c1cc14
select value as look_back_period
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-b49210f85d0fc1259ed0
SELECT value AS page_size
FROM "__hss_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_updated
FROM "__hss_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS look_back_period
FROM "__hss_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-b4b5408669bd20f5e4c4
SELECT 
  i.location_id                        AS netsuite_warehouse_id,
  m.magento_source_id                  AS magento_source_id,
  m.magento_source_code                AS magento_source_code
FROM **FixtureVariable1** i
left join **FixtureVariable2** m on i.location_id = m.netsuite_warehouse_id
where i.__id = @__id

-- fixture postgresql-b4c6b7386f46c65e449b
select coalesce(s.magento_customer_group_id, '1') as magento_customer_group_id
from "__hss_netsuite_company" c
left join "__hss_schema_customer_group_price_level" s on c.pricelevel = s.netsuite_price_level_id 
where c.__id = @__id

-- fixture postgresql-b4eb46577421007e8698
SELECT s.__id AS __from_id,
      CASE
        WHEN s.total_tax::numeric::float > 0.00 THEN t.__id
        WHEN s.total_tax::numeric::float = 0.00 THEN s.__id
        END  AS __id,
      CASE
        WHEN s.total_tax::numeric::float > 0.00 THEN t.__id
        WHEN s.total_tax::numeric::float = 0.00 THEN s.__id
        END  AS __destination_id
FROM **FixtureVariable1** s
      FULL OUTER JOIN **FixtureVariable2** t 
                ON t.order_id = s.order_id

-- fixture postgresql-b50cb800265b0ad9641f
select 
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "__hss_hs_spf_shopify_products" s
where exists (
  select 1
  from "__hss_hs_spf_shopify_products" v
  where v.main_sku = s.sku
)

-- fixture postgresql-b513072c878b8126054e
(SELECT 1
 FROM "__hss_spf_refunded_sales_order_line_items" l
 WHERE l.refund_id = s.refund_id
 LIMIT 1)

-- fixture postgresql-b51a59c404664b119c5f
SELECT SUM(s.refund_shipping_subtotal::numeric) AS refund_shipping_subtotal
FROM **FixtureVariable1** v
JOIN **FixtureVariable2** s ON v.order_id = s.order_id AND v.refund_id = s.refund_id
WHERE v.__id = @__id
GROUP BY s.order_id, s.refund_id

-- fixture postgresql-b558b394f921f85fe662
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spf_company_locations p
order by p.updated_at desc
limit 1;

-- fixture postgresql-b57657fc3a5c40c9f7d4
select
  s.__id as __from_id,
  v.__id,
  v.__id as __destination_id
from "__hss_hs_spf_shopify_product_variant_metafields" s
left join "__hss_shopify_product_variants" v on v.sku = s.sku
left join "__hss_shopify_product" p on p.id = v.product_id
where p.__status & 2 = 0

-- fixture postgresql-b584b8911fad6bc30bff
WITH cte AS (SELECT p.item_no                  AS sku,
                    sp.shopify_product_id,
                    sp.shopify_variant_id,
                    sc.currency,
                    psp.sales_code,
                    sc.price_list_id,
                    COALESCE(p.case_pack, '1') AS coli_quantity
            FROM schema_sales_code_mapping m
                    LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
                    LEFT JOIN __hss_bc_product_sales_prices psp ON m.bc_sales_code = psp.sales_code
                    LEFT JOIN __hss_bc_product p ON p.item_no = psp.item_no
                    LEFT JOIN (SELECT p.id  AS shopify_product_id,
                                      v.sku AS sku,
                                      v.id  AS shopify_variant_id
                              FROM __hss_shopify_products p
                                      LEFT JOIN __hss_shopify_product_variants v
                                                ON p.id = v.product_id) sp
                              ON sp.sku = p.item_no
            WHERE p.item_no = @item_no
              AND m.bc_sales_code = @sales_code)
SELECT *
FROM cte
UNION ALL
SELECT DISTINCT cte.sku                AS sku,
                cte.shopify_product_id AS shopify_product_id,
                cte.shopify_variant_id AS shopify_variant_id,
                sc.currency            AS currency,
                m.bc_sales_code        AS sales_code,
                sc.price_list_id       AS price_list_id,
                '1'                    AS coli_quantity
FROM cte
      LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = 'fixture'
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
WHERE cte.sku = @item_no
  AND cte.sales_code = @sales_code

-- fixture postgresql-b58c38a9b901f9e2d025
SELECT COALESCE(v.total_shipping::NUMERIC, SUM(sl.discounted_price::NUMERIC)) AS total_shipping
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** sl
  ON sl.order_id = v.order_id
WHERE v.__id = @__id
GROUP BY v.total_shipping

-- fixture postgresql-b5a4aed5d3deb2ff4011
SELECT TRIM(BOTH 'fixture' FROM to_json((date_trunc('fixture', now() at time zone 'fixture') + interval 'fixture') at time zone 'fixture')::varchar) AS tomorrow_0am_utc;

-- fixture postgresql-b5e2310f5918dbe186a9
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_magento_customer p
order by p.updated_at desc
limit 1;

-- fixture postgresql-b64376108725cf5cb87a
SELECT credit_memo,
      ARRAY_TO_STRING(
          ARRAY [
            issues
            ],
          CONCAT(CHR(13), CHR(10))
      ) AS issues,
      created_at,
      updated_at
FROM (SELECT mc.invoice_num                                          AS credit_memo,
            'fixture' AS issues,
            CAST(mc.__created_at AS text)                           AS created_at,
            CAST(mc.__updated_at AS text)                           AS updated_at
      FROM __hss_magento_current_credit_memo mc
      WHERE mc.invoice_num LIKE 'fixture'
        AND NOT EXISTS(SELECT 1
                      FROM __hss_syteline_current_invoice_credit_memo sc
                      WHERE sc.inv_num = mc.invoice_num
                        AND sc.inv_num LIKE 'fixture')
      UNION ALL
      SELECT sc.inv_num                            AS credit_memo,
            'fixture' AS issues,
            CAST(sc.__created_at AS text)         AS created_at,
            CAST(sc.__updated_at AS text)         AS updated_at
      FROM __hss_syteline_current_invoice_credit_memo sc
      WHERE sc.inv_num LIKE 'fixture'
        AND NOT EXISTS (SELECT 1
                        FROM __hss_magento_current_credit_memo mc
                        WHERE sc.inv_num = mc.invoice_num
                          AND mc.invoice_num LIKE 'fixture')
      UNION ALL
      SELECT cm.invoice_num                                                                AS credit_memo,
            'fixture' AS issues,
            CAST(cm.__created_at AS text)                                                 AS created_at,
            CAST(cm.__updated_at AS text)                                                 AS updated_at
      FROM __hss_sl_to_mag_ar_invoice_credit_memo cm
      WHERE cm.invoice_num LIKE 'fixture'
        AND cm.__destination_id IS NOT NULL
        AND NOT EXISTS(SELECT 1
                      FROM __hss_syteline_current_invoice_credit_memo sc
                      WHERE sc.inv_num = cm.invoice_num
                        AND sc.inv_num LIKE 'fixture')) AS combined_issues
WHERE (
        (@created_at IS NULL AND @updated_at IS NULL)
          OR (created_at > @created_at)
          OR (created_at = @created_at AND updated_at > @updated_at)
          OR (created_at = @created_at AND updated_at = @updated_at)
        )
GROUP BY credit_memo, issues, created_at, updated_at
ORDER BY credit_memo
LIMIT @__limit;

-- fixture postgresql-b64e0fef434661b04c17
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_faire_sales_order_processing" s
left join "__hss_faire_acu_sales_orders" t on t.id = s.id

-- fixture postgresql-b696cbbd684b20d3bad8
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on s.order_id = t.id

-- fixture postgresql-b6d379170bae93b129ca
UPDATE __hss_hexasync_shopify_company_catalog_assignment
SET __destination_id = NULL, __status = (__status | 1)
WHERE company_ext_id = @company_ext_id;

-- fixture postgresql-b6fd527d2057a306a380
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" cu
  on trim(cu.id) = trim(s.to_customer_id)
  and trim(cu.root_id) <> '1'
left join "**FixtureVariable3**" o
  on lower(trim(cu.root_root)) = 'fixture'
  and trim(o.id) = trim(cu.root_id)
left join "**FixtureVariable4**" ct
  on lower(trim(cu.root_root)) = 'fixture'
  and trim(ct.id) = trim(cu.root_id)
left join "**FixtureVariable5**" t
  on trim(t.id) = nullif(trim(coalesce(o.company_id, ct.company_id)), '1')

-- fixture postgresql-b7454c17c203e3a51b7e
select 
  s.__id AS __from_id,
  t.__id,
  CASE 
    WHEN t.first_name IS NOT NULL AND t.last_name IS NOT NULL THEN t.__id
    ELSE NULL
  END as __destination_id
from "__hss_acumatica_customer" s
left join "__hss_acumatica_contact" t on t.id = s.contact_id

-- fixture postgresql-b766ada4c7e702a8fbb8
SELECT 
  hsc.__id                          AS hss_id,
  hsc.admin_id                      AS company_id, 
  hsc.external_id, 
  hsc.name, 
  hsc.created_at, 
  hsc.locations_count,
  sum(hscl.catalogs_count::numeric) as catalogs_count ,              
  array_to_string(array[
    'fixture' || COALESCE(hsc.admin_id, '') || 'fixture',
    'fixture' || COALESCE(hsc.external_id, '') || 'fixture',
    'fixture' || COALESCE(hsc.name, '') || 'fixture',
    'fixture' || COALESCE(hsc.locations_count, '') || 'fixture',
    'fixture' || COALESCE(hsc.created_at, '') || 'fixture'
  ], E'fixture') AS company_details
FROM __hss_spf_companies hsc
LEFT JOIN __hss_spf_company_locations hscl on hsc.admin_id = hscl.company_id
WHERE hsc.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (1800 * 1000))
  AND hsc.__first_updated_at > (EXTRACT(EPOCH FROM @created_at::date) * 1000)
GROUP BY hsc.__id, hsc.admin_id, hsc.external_id, hsc.name, hsc.locations_count, hsc.created_at
HAVING SUM(hscl.catalogs_count::numeric) = 0
    OR BOOL_AND(COALESCE(hscl.catalogs_id, '') IN ('', '{{ fixture_value }}'))
ORDER BY hsc.created_at DESC

-- fixture postgresql-b7a53facc985229e962b
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acu_spf_completed_sales_orders p
order by p.last_modified desc
limit 1;

-- fixture postgresql-b7acc0b097265d80d62a
select 
  s.__id as __from_id,
  case when wc.customer_number is not null or nullif(trim(coalesce(s.shipping_address_country_code, '')), '') is null then s.__id end as __id,
  case when wc.customer_number is not null or nullif(trim(coalesce(s.shipping_address_country_code, '')), '') is null then s.__id end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" wc on wc.country_code = COALESCE(s.shipping_address_country_code, s.billing_address_country_code) and wc.__is_enabled = true
left join "**FixtureVariable3**" t on lower(t.email) = lower(s.email)

-- fixture postgresql-b7c3a3510d1c0f66c755
SELECT 
  i.__id         AS __from_id,
  so.__source_id  AS __source_id,
  so.__id,
  so.__destination_id,
  i.bc_order_no,
  so.order_id     AS shopify_order_id
FROM __hss_bc_invoices i
LEFT JOIN __hss_shopify_maileg_sales_orders so
  ON i.bc_order_no = so.__destination_id
WHERE so.__destination_id IS NOT NULL

-- fixture postgresql-b83bfa3050e2dd14fad4
select coalesce(s.magento_customer_group_id, '1') as magento_customer_group_id
from "**FixtureVariable1**" c
left join "**FixtureVariable2**" s on c.pricelevel = s.netsuite_price_level_id 
where c.__id = @__id

-- fixture postgresql-b847f0154aec2b0c1484
SELECT COALESCE(v.inventory_item_admin_gid, 'fixture' || v.inventory_item_id) as id
FROM __hss_shopify_product_variants v
WHERE UPPER(v.sku) = UPPER(@inventory_id) and v.__status & 2 = 0

-- fixture postgresql-b863ff5ce7ec70786c44
SELECT v.country_code_2 AS shipping_address_country_code
FROM **FixtureVariable1** v
WHERE UPPER(v.country_code_3) = UPPER(@address_country_code)

-- fixture postgresql-b871b3dbb5cea9d0853b
SELECT
  @item_no AS sku,
  psp.sales_code AS bc_sales_code,
  COALESCE(psp.unit_price, '1') AS price_amount
FROM "__hss_ms_bc_sales_prices" psp
WHERE psp.item_no = @item_no

-- fixture postgresql-b8ed84b4cd42cec83289
SELECT r.item_no
FROM "**FixtureVariable1**" r
WHERE r.__status & 2 = 0

-- fixture postgresql-b9096266668827f314c7
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "__hss_skyfish_image" s
left join "__hss_hs_spf_products" t on t.sku = s.sku

-- fixture postgresql-b94194c7f5d231d3e006
SELECT cca.__id       AS __from_id,
      cus.__id        AS __id,
      CASE
        WHEN cus.__destination_id IS NOT NULL AND cus.__destination_id != cus.__source_id
          THEN cus.__id
        END        AS __destination_id
FROM __hss_hexasync_shopify_customer_company_assignment cca
      LEFT JOIN __hss_hexasync_shopify_customers cus
                ON cca.company_no = cus.company_no 
                      AND LOWER(cca.email) = LOWER(cus.email)

-- fixture postgresql-b94b440c16404e69ab8a
(SELECT 1
 FROM "__hss_spf_refunded_sales_order_line_items" l
 JOIN "__hss_shopify_sales_order" o ON o.order_id = l.order_id
 WHERE l.refund_id = s.refund_id
   AND (upper(coalesce(l.line_item_restock_type, '')) = 'fixture' OR (upper(coalesce(l.line_item_restock_type, '')) <> 'fixture' AND lower(coalesce(l.line_item_fulfillment_status, o.fulfillment_status, '')) IN ('fixture', 'fixture', 'fixture')))
 LIMIT 1)

-- fixture postgresql-5256d949a844aaaf3b6b
select v.__id as __from_id,
  p.__id AS __id,
  p.__source_id AS __source_id,
  p.__destination_id AS __destination_id
from hss_cust12_product_brand_category v
left join "hss_cust12_full_product" p on p.sku = v.sku

-- fixture postgresql-b9989bd57eb2823713ab
SELECT 
  s.email as salesrep_email
FROM "__hss_netsuite_customer" c
join "__hss_netsuite_salesrep" s on c.salesrep = s.id
where c.__id = @__id

-- fixture postgresql-b9d87830e598bb7685c8
SELECT 
  i.option_id AS option_id,
  i.option_value AS option_value,
  ABS(i.price::numeric) AS price,
  i.sku AS sku,
  i.order_id AS order_id
FROM __hss_magento_order o
LEFT JOIN __hss_magento_order_item i
  ON o.entity_id = i.order_id
WHERE 
  o.__id = @__id

-- fixture postgresql-b9e08d848b8fcfb5cd87
WITH selected_order AS (
  SELECT
    s.order_id,
    LOWER(
      CASE
        WHEN s.email IS NULL THEN NULL
        WHEN s.email LIKE 'fixture'
          THEN CONCAT(SPLIT_PART(s.email::text, 'fixture', 1), 'fixture', SPLIT_PART(s.email::text, 'fixture', 2))
        ELSE s.email
      END
    ) AS normalized_email
  FROM "__hss_shopify_sales_order" s
  WHERE s.__id = @hss_id::uuid
    AND s.shipping_lines_source ILIKE 'fixture'
)
SELECT
  o.order_id,
  CONCAT_WS(
    E'fixture',
    NULLIF(@error_message_missing_customer, ''),                                   -- fixture
    CASE
      WHEN c.customer_no IS NULL
        THEN 'fixture' || COALESCE(o.normalized_email, 'fixture')
      ELSE NULL
    END
  ) AS error_message_missing_customer
FROM selected_order o
LEFT JOIN "__hss_ms_bc_customers" c
  ON LOWER(c.email) = o.normalized_email;

-- fixture postgresql-ba50f938141322788b28
UPDATE __hss_hexasync_shopify_company_customer_assignment
SET __status = __status | 1
WHERE customer_no = @customer_no
RETURNING __id;

-- fixture postgresql-ba61b13c338bdf13a625
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from "__hss_acu_pm_buildings" p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-ba927cb5f0daa5fd713a
SELECT COUNT(*)::text AS shared_count
FROM "**FixtureVariable1**"
WHERE __destination_id = @location_id
  AND __id::text <> @item_id
  AND (__status & 2) = 0;

-- fixture postgresql-baad52da385e44fb4591
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "__hss_hs_spf_product_metafields" s
left join "__hss_hs_spf_products" t on t.sku = s.sku

-- fixture postgresql-bac857248206018c8496
SELECT
  @item_no AS sku,
  psp.sales_code AS bc_sales_code,
  COALESCE(psp.unit_price, '1') AS price_amount
FROM "**FixtureVariable1**" psp
WHERE psp.item_no = @item_no

-- fixture postgresql-bad71db028a73bc55992
select p.updated_at
from __hss_magento_categories p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-bc46e21d856ec976da84
SELECT m.bc_sales_code          AS bc_sales_code,
       sc.price_list_id         AS price_list_id,
       sc.title                 AS catalog_title,
       sc.price_list_currency   AS currency
FROM "schema_sales_code_catalog_mapping" m
      LEFT JOIN "__hss_shopify_catalogs" sc ON m.shopify_catalog_id = sc.id
WHERE m.__is_enabled = true
  AND sc.price_list_id IS NOT NULL

-- fixture postgresql-bca9d981ae633c9c4df2
SELECT 
          i.itemid as netsuite_sku,
          p.sku	as magento_sku,
          p.id 	as magento_id
        FROM __hss_netsuite_tier_price i
        left join __hss_magento_product p on i.itemid = p.sku
        where i.__id = @__id

-- fixture postgresql-bcfbd7bb8c4a31f4fa7b
SELECT 
  v.item_no                                                             AS sku,
  v.available_inventory_b2c::numeric                                    AS quantity,
  w.shopify_location_id                                                 AS location_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** w 
      ON COALESCE(v.inventory_location_code, 'fixture') = w.bc_inventory_location_code
where v.__id = @__id

-- fixture postgresql-bcfff3490da4d275d599
select 
  s.co_num, 
  case when s.tracking_number is not null and length(s.tracking_number) > 0 then s.tracking_number else 'fixture' end as tracking_number, 
  v.record_date, 
  v.total_items,
  v.coi_items,
  v.der_qty_shipped_convs
from __hss_syteline_shipments s
inner join (
  select 
    s.co_num, 
    s.tracking_number, 
    max(s.record_date) as record_date, 
    count(*) as total_items,
    string_agg(s.coi_item, ', ' ORDER BY s.coi_item) as coi_items,
    string_agg(s.der_qty_shipped_conv, ', ' ORDER BY s.coi_item) as der_qty_shipped_convs
  from __hss_syteline_shipments s
  where s.coi_item != 'fixture'
  group by s.co_num, s.tracking_number
) v on v.co_num = s.co_num and v.tracking_number = s.tracking_number
where 
  s.__destination_id is null
  and (
    @record_date = '' 
    or s.record_date >= @record_date
  )
  and (
    s.co_num > @co_num
    or (s.co_num = @co_num and s.tracking_number > @tracking_number)
  )
group by s.co_num, s.tracking_number, v.total_items, v.record_date, v.coi_items, v.der_qty_shipped_convs
order by s.co_num, s.tracking_number
LIMIT @pageSize::numeric

-- fixture postgresql-bd2621c1b9e181ac093e
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_hs_spf_product_variants" s
left join "__hss_shopify_product_variants" t on UPPER(t.sku) = UPPER(s.main_sku)
left join "__hss_shopify_product" p on p.id = t.product_id
where p.__status & 2 = 0

-- fixture postgresql-bd408353be3e8f5b2ee1
select to_char(to_timestamp(p.updated_at, 'fixture') - interval 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-bd730b7e151583c16ca4
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN p.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_gbp_price_mapping s
      LEFT JOIN __hss_bc_product b ON b.item_no = s.sku
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-bdbd55d48ced222ea69b
select c.cat
from "**FixtureVariable1**" c
where c.cat = '{{ fixture_value }}' AND c.cat is not null
limit 1;

-- fixture postgresql-bdbda9722e27847d7c58
select
  s.__id as __from_id,
  t.__id,
  t.address_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
  on trim(t.address_id) = trim(s.address_id)
  and coalesce(trim(t.address_line_1), '') <> ''
  and coalesce(trim(t.city), '') <> ''
  and coalesce(trim(t.state), '') <> ''
  and coalesce(trim(t.country), '') <> ''

-- fixture postgresql-bdd6e9bcec6cf4f5f1ee
SELECT invdate
FROM **FixtureVariable1** i
ORDER BY i.invdate::timestamptz DESC
LIMIT 1;

-- fixture postgresql-be13b3ebbd22fbf03939
select
  s.__id as __from_id,
  t.__id,
  t.id as __destination_id
from "__hss_dataforma_companies" s
left join "__hss_dataforma_offices" t
  on trim(t.id) = trim(s.office_id)
  and coalesce(trim(t.street1), '') <> ''
  and coalesce(trim(t.city), '') <> ''
  and coalesce(trim(t.state), '') <> ''
  and coalesce(trim(t.country), '') <> ''

-- fixture postgresql-be2ab9ad82415203c505
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
SELECT o.__id                                                      AS __from_id,
        CASE
        WHEN o.source_name = 'fixture' THEN o.__id
        ELSE c.__id END                                            AS __id,
        CASE
        WHEN o.source_name = 'fixture' THEN o.__id
        WHEN c.__destination_id IS NOT NULL AND c.__destination_id != '{}'
          THEN c.__id END                                          AS __destination_id
FROM **FixtureVariable1** o
      -- fixture
      -- fixture
      LEFT JOIN LATERAL (
        SELECT cc.__id, cc.__destination_id
        FROM **FixtureVariable2** cc
        WHERE cc.customer_id = o.customer_id
        ORDER BY (cc.__destination_id IS NOT NULL AND cc.__destination_id != '{}') DESC NULLS LAST,
                 -- fixture
                 -- fixture
                 NULLIF(cc.updated_at, '')::timestamptz DESC NULLS LAST,
                 cc.__updated_at DESC NULLS LAST, -- fixture
                 cc.__id
        LIMIT 1
      ) c ON TRUE

-- fixture postgresql-7c604c2948d74f55b9ed
SELECT
    rp.*
FROM (
    SELECT 
        total_rp.*,
        case when total_rp.rms_vendor = total_rp.shopify_vendor then 'fixture' else 'fixture' end  as vendor_compare
    FROM (
      SELECT
          r.sku               AS rms_sku,
          s.sku               AS shopify_sku,
          b.category_name     AS rms_vendor,
          s.vendor            AS shopify_vendor,
          s.updated_at        AS shopify_updated_at
      FROM __hss_sp_products s
      INNER JOIN hss_cust12_full_product r ON r.sku = s.sku
      LEFT JOIN hss_cust12_product_brand_category b ON b.sku = r.sku
    ) total_rp 
    WHERE total_rp.shopify_updated_at > @shopify_updated_at
) rp

-- fixture postgresql-be75de046cecc2f560c1
SELECT s.order_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** s ON v.order_no = s.__destination_id 
WHERE v.__id = @__id

-- fixture postgresql-bedaf9d5d7172376feb4
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_spf_acu_sales_order_details" s
left join "__hss_spf_sales_order_shipping_tax_lines" t on t.order_id = s.order_id

-- fixture postgresql-bfd2a1682ee25e415e34
-- fixture
WITH RuleMapping AS (
  SELECT
    r.sales_order_type,
    r.acumatica_order_type,
    r.priority,
    SPLIT_PART(r.rule, '||', 1) AS rule_source_name,
    SPLIT_PART(r.rule, '||', 2) AS rule_shipping_source,
    SPLIT_PART(r.rule, '||', 3) AS rule_fulfillment_service,
    SPLIT_PART(r.rule, '||', 4) AS rule_shipping_code
  FROM schema_sales_order_type_mapping r
),

-- fixture
sl_agg AS (
  SELECT DISTINCT ON (order_id)
    order_id,
    source,
    shipping_code
  FROM __hss_spf_sales_order_shipping_lines
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
),

-- fixture
SelectedOrder AS (
  SELECT
    t.__id AS transaction_id,
    o.order_id,
    o.order_name,
    o.source_name,
    COALESCE(o.shipping_lines_source, sl.source)        AS shipping_lines_source,
    o.fulfillments_service,
    COALESCE(o.shipping_lines_code,   sl.shipping_code) AS shipping_lines_code
  FROM __hss_shopify_sales_order_transactions t
  LEFT JOIN __hss_shopify_sales_order o
    ON o.order_id = t.order_id
  LEFT JOIN sl_agg sl
    ON sl.order_id = o.order_id
  WHERE t.__id = @__id
),

-- fixture
MatchedRule AS (
  SELECT
    r.acumatica_order_type,
    r.priority
  FROM SelectedOrder o
  JOIN RuleMapping r ON
    (r.rule_source_name = o.source_name OR r.rule_source_name = '*')
    AND (
      (r.rule_shipping_source = 'fixture' AND o.shipping_lines_source IS NULL) OR
      (r.rule_shipping_source = o.shipping_lines_source) OR
      (r.rule_shipping_source = '*')
    )
    AND (
      (r.rule_fulfillment_service = 'fixture' AND o.fulfillments_service IS NULL) OR
      (r.rule_fulfillment_service = o.fulfillments_service) OR
      (r.rule_fulfillment_service = '*')
    )
    AND (
      (r.rule_shipping_code = 'fixture' AND o.shipping_lines_code IS NULL) OR
      (r.rule_shipping_code = o.shipping_lines_code) OR
      (r.rule_shipping_code = '*')
    )
  ORDER BY r.priority
  LIMIT 1
)

-- fixture
SELECT
  o.order_name,
  r.acumatica_order_type AS order_type
FROM SelectedOrder o
LEFT JOIN MatchedRule r ON TRUE

-- fixture postgresql-c032657569618c88dd21
SELECT 
  c.customer_id                    AS customer_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** i
  ON v.customer_id = i.customer_id
LEFT JOIN **FixtureVariable3** c
  ON i.company_id = c.__destination_id
where v.__id = @__id

-- fixture postgresql-c0683af0c17283699c84
select to_char(to_timestamp(p.updated_at,'fixture') + interval '1' day, 'fixture') as updated_at
from hss_shopify_cancelled_sales_order p
order by updated_at desc
limit 1;

-- fixture postgresql-c06afe6f33e636aede24
WITH ConfirmedShipLines AS (
  SELECT
    sl.order_type,
    sl.order_nbr,
    sl.order_line_nbr,
    SUM(CAST(NULLIF(sl.shipped_qty, '') AS NUMERIC)) AS shipped_qty
  FROM "__hss_acumatica_so_ship_line" sl
  JOIN "__hss_acumatica_so_shipment" sh
    ON sh.shipment_nbr = sl.shipment_nbr
  AND UPPER(sh.status) = 'fixture'
  WHERE NULLIF(sl.order_type, '') IS NOT NULL
    AND NULLIF(sl.order_nbr, '') IS NOT NULL
    AND NULLIF(sl.order_line_nbr, '') IS NOT NULL
  GROUP BY
    sl.order_type,
    sl.order_nbr,
    sl.order_line_nbr
)
SELECT
  l.order_type,
  l.order_nbr,
  CAST(COUNT(*) AS VARCHAR) AS line_count,
  CAST(SUM(CASE
    WHEN LOWER(COALESCE(NULLIF(l.completed, ''), 'fixture')) IN ('fixture', '1')
    THEN 1 ELSE 0
  END) AS VARCHAR) AS completed_line_count,
  CAST(SUM(CASE
    WHEN COALESCE(cs.shipped_qty, 0) >= CAST(NULLIF(l.quantity, '') AS NUMERIC)
    THEN 1 ELSE 0
  END) AS VARCHAR) AS shipment_completed_line_count
FROM "__hss_acumatica_so_line" l
LEFT JOIN ConfirmedShipLines cs
  ON cs.order_type = l.order_type
AND cs.order_nbr = l.order_nbr
AND cs.order_line_nbr = l.line_nbr
WHERE NULLIF(l.order_type, '') IS NOT NULL
  AND NULLIF(l.order_nbr, '') IS NOT NULL
GROUP BY
  l.order_type,
  l.order_nbr

-- fixture postgresql-c098e5517a51488716b5
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS order_page_size
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sales_order_type
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_from_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-c0a532043f7c4d22f222
SELECT v.customer_id as customer_id
FROM __hss_acu_faire_customers_mappings v
where v.faire_customer_id = @retailer_id

-- fixture postgresql-c10abab25b8654c9d1ec
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_acu_pm_buildings" s
left join "__hss_dataforma_companies" t on t.alt_number = s.customer_id

-- fixture postgresql-c17a68195bedce2092d8
SELECT COALESCE(c.bill_to_customer_no, c.customer_bc_no) AS company_no,
      a.customer_no,
      CASE
        WHEN c.bill_to_customer_no IS NOT NULL AND c.bill_to_customer_no != c.customer_bc_no
          THEN CONCAT('fixture', c.customer_bc_no)
        ELSE CONCAT('fixture', c.customer_bc_no)
        END                                             AS code,
      sc.title                                          AS catalog_title,
      sc.catalog_id                                     AS catalog_id,
      c.active
FROM __hss_bc_customer_addresses a
      LEFT JOIN __hss_bc_customers c
                ON c.customer_bc_no = a.customer_no
      LEFT JOIN __hss_shopify_catalogs sc
                ON sc.sales_code = (CASE
                                      WHEN c.active = '1' AND c.blocked = '1' AND c.customer_price_group IS NOT NULL
                                        THEN c.customer_price_group
                                      WHEN c.active = '1' OR c.blocked = '1' OR c.customer_price_group IS NULL
                                        THEN 'fixture'
                                    END)
WHERE a.customer_no = @customer_bc_no
UNION ALL
SELECT COALESCE(c.bill_to_customer_no, c.customer_bc_no) AS company_no,
      sta.customer_no,
      CASE
        WHEN COALESCE(sta.address, sta.address2) IN (SELECT COALESCE(address, address2)
                                                      FROM __hss_bc_customer_addresses
                                                      WHERE type = 'fixture'
                                                        AND customer_no = @customer_bc_no)
          THEN CONCAT('fixture', sta.customer_no)
        ELSE
          CASE
            WHEN COALESCE(sta.address, sta.address2) IN (SELECT COALESCE(address, address2)
                                                          FROM __hss_bc_customer_ship_to_addresses
                                                          WHERE COALESCE(address, address2) IS NOT NULL
                                                            AND customer_no = @customer_bc_no
                                                          GROUP BY customer_no, COALESCE(address, address2)
                                                          HAVING COUNT(*) > 1)
              THEN CASE
                      WHEN COALESCE(sta.address, sta.address2) LIKE '%' || sta.customer_no || '%'
                        THEN REPLACE(sta.code, ' ', '_')
                      ELSE CONCAT('fixture', sta.customer_no)
              END
            ELSE REPLACE(sta.code, ' ', '_')
            END
        END                                             AS code,
      sc.title                                          AS catalog_title,
      sc.catalog_id                                     AS catalog_id,
      c.active
FROM __hss_bc_customer_ship_to_addresses sta
      LEFT JOIN __hss_bc_customers c
                ON c.customer_bc_no = sta.customer_no
      LEFT JOIN __hss_shopify_catalogs sc
                ON sc.sales_code = (CASE
                                      WHEN c.active = '1' AND c.blocked = '1' AND c.customer_price_group IS NOT NULL
                                        THEN c.customer_price_group
                                      WHEN c.active = '1' OR c.blocked = '1' OR c.customer_price_group IS NULL
                                        THEN 'fixture'
                                    END)
WHERE sta.customer_no = @customer_bc_no

-- fixture postgresql-c1b475376085e6db3dba
SELECT cus.__id       AS __from_id,
      com.__id        AS __id,
      CASE
        WHEN com.__destination_id LIKE 'fixture'
          THEN com.__id
        END        AS __destination_id,
      CASE
        WHEN com.__destination_id LIKE 'fixture'
          THEN com.__destination_id
        END        AS company_id,
      com.active
FROM __hss_hexasync_shopify_customers cus
      LEFT JOIN __hss_hexasync_shopify_companies com
                ON cus.company_no = com.company_no

-- fixture postgresql-c1dae69e46c36643773f
WITH cte AS (SELECT p.item_no                  AS sku,
                    sp.shopify_product_id,
                    sp.shopify_variant_id,
                    sc.currency,
                    psp.sales_code,
                    sc.price_list_id,
                    COALESCE(p.case_pack, '1') AS coli_quantity
            FROM schema_sales_code_mapping m
                    LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
                    LEFT JOIN __hss_bc_product_sales_prices psp ON m.bc_sales_code = psp.sales_code
                    LEFT JOIN __hss_bc_product p ON p.item_no = psp.item_no
                    LEFT JOIN (SELECT p.id  AS shopify_product_id,
                                      v.sku AS sku,
                                      v.id  AS shopify_variant_id
                              FROM __hss_shopify_products p
                                      LEFT JOIN __hss_shopify_product_variants v
                                                ON p.id = v.product_id) sp
                              ON sp.sku = p.item_no
            WHERE p.item_no = @item_no)
SELECT *
FROM cte
UNION ALL
SELECT DISTINCT cte.sku                AS sku,
                cte.shopify_product_id AS shopify_product_id,
                cte.shopify_variant_id AS shopify_variant_id,
                sc.currency            AS currency,
                m.bc_sales_code        AS sales_code,
                sc.price_list_id       AS price_list_id,
                '1'                    AS coli_quantity
FROM cte
      LEFT JOIN schema_sales_code_mapping m ON m.bc_sales_code = 'fixture'
      LEFT JOIN __hss_shopify_catalogs sc ON m.shopify_catalog_id = sc.catalog_id
WHERE cte.sku = @item_no

-- fixture postgresql-c1e2d2b425fcc4b2b889
select v.__id as __from_id,
  p.*
from __hss_magento_sales_order_tax v
left join "__hss_magento_sales_orders" p on p.increment_id = v.order_increment_id

-- fixture postgresql-c1e6c339f5e0741539f8
UPDATE __hss_shopify_maileg_sales_orders
SET __status = 1
WHERE order_number = @order_number;
SELECT __id, __status
FROM __hss_shopify_maileg_sales_orders
WHERE order_number = @order_number
  AND __status = 1;

-- fixture postgresql-c202bd1e984cf85cbde7
SELECT t.pre_tax_amount, t.amount, t.title, t.rate
FROM **FixtureVariable1** t
WHERE EXISTS (SELECT 1
              FROM **FixtureVariable2** c
              WHERE c.refund_id = t.refund_id
                AND c.__id = @__id)

-- fixture postgresql-c221e9e8c66004a9dabd
select p.updated_at
from __hss_magento_unit_regs p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-c27ff7fc37851abfae70
SELECT
    i.inventory_id,
    i.description,
    i.source_data
FROM **FixtureVariable1** i

-- fixture postgresql-c29fba094b866a6567bb
SELECT p.item_no                                  AS bc_product_id,
      t.title                                    AS title,
      t.description                              AS description,
      (CASE
          WHEN p.active = '1' THEN 'fixture'
          WHEN p.active = '1' THEN 'fixture'
        END)                                     AS status,
      COALESCE(
          (CASE
              WHEN p.item_posting_group LIKE '%: %'
                THEN SPLIT_PART(p.item_posting_group, ': ', 2)
              ELSE p.item_posting_group END), '') AS type,
      COALESCE(p.category_code, '')              AS tags,
      COALESCE(p.item_no, '')                    AS sku,
      COALESCE(p.bar_code, '')                   AS barcode,
      MAX(COALESCE(p.rrp_eur_price, '1'))        AS price,
      MAX(COALESCE(p.unit_price, '1'))           AS dkk_price,
      COALESCE(p.net_weight, '1')                AS weight,
      'fixture'                                       AS weight_unit,
      COALESCE(p.country_of_origin, '')          AS country_code_origin,
      COALESCE(p.hs_code, '')                    AS harmonized_system_code
FROM __hss_bc_product p
      LEFT JOIN (SELECT item_no,
                        MAX(CASE WHEN variant = 'fixture' THEN maileg_description END)  AS description,
                        MAX(CASE WHEN variant = 'fixture' THEN maileg_description END) AS title
                  FROM __hss_bc_product_translations
                  WHERE item_no = @item_no
                    AND languagecode = 'fixture'
                  GROUP BY item_no) AS t ON t.item_no = p.item_no
WHERE p.item_no = @item_no
GROUP BY p.item_posting_group, p.category_code, p.item_no, p.bar_code, p.net_weight, p.active, p.country_of_origin,
        p.hs_code, t.title, t.description

-- fixture postgresql-c3061ed75b8095608470
SELECT r.action_hint, r.assignees
FROM __hss_incidents i
JOIN __hss_incidents_rules r ON r.rule_id = i.rule_id
WHERE i.__id = @__id
  AND r.__status & 2 = 0;

-- fixture postgresql-c322b61c677d75c821ea
SELECT spm.shopify_payment_method,
      spm.acumatica_payment_method,
      spm.acumatica_cash_account
FROM **FixtureVariable1** spm

-- fixture postgresql-c338925e96cc9ebd2d1e
select p.updated_at
from __hss_magento_warranty_matls p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-c36892066837739c48d0
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "__hss_ms_bc_item_bonded_stock" s
left join "__hss_hs_spf_products" t on t.sku = s.item_no

-- fixture postgresql-c37a63e58064adaf625f
SELECT
  tmi.__id as __from_id,
  tmli.__id,
  tmli.__destination_id
FROM "__hss_tiremaster_completed_invoices" tmi
JOIN "__hss_tiremaster_completed_invoice_line_items" tmli ON  tmi.__source_id = tmli.__source_id

-- fixture postgresql-c38d27c909869fdf9751
SELECT COALESCE(v.inventory_item_admin_gid, 'fixture' || v.inventory_item_id) as id
FROM **FixtureVariable1** v
WHERE UPPER(v.sku) = UPPER(@inventory_id) and v.__status & 2 = 0

-- fixture postgresql-c399b24470dc0e8ea1bc
select 
  s.__id as __from_id,
  t.__id,
  t.id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on lower(t.email) = lower(s.email) 
where t.company_id IS NULL

-- fixture postgresql-c39c850d97ccb5f42fa0
SELECT cla.__id       AS __from_id,
      com.__id        AS __id,
      CASE
        WHEN com.__destination_id LIKE 'fixture'
          THEN com.__id
        END        AS __destination_id
FROM __hss_hexasync_shopify_company_catalog_assignment cla
      LEFT JOIN __hss_hexasync_shopify_companies com
                ON cla.company_no = com.company_no

-- fixture postgresql-c3a773512bdd59ce8704
select p.updated_at
from __hss_magento_sales_order_items p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-c407606b4ed61016730d
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS order_page_size
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_from_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-c430ea27b121555d24d6
SELECT c.__id AS __from_id,
      c.__id,
      a.__id AS __destination_id,
      a.addr_1,
      a.addr_2,
      a.addr_3,
      a.addr_4,
      a.city,
      a.zip,
      a.phone_1,
      a.phone_2,
      a.phone_3
FROM __hss_companies c
      LEFT JOIN __hss_addresses a
                ON c.cust_num = a.cust_num AND c.cust_seq = a.cust_seq

-- fixture postgresql-c4c49ec6c81aa7767242
select to_char(
  to_timestamp(p.updated_at, 'fixture') - INTERVAL 'fixture',
  'fixture'
) as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-c4f0c2825433d8893d60
SELECT id FROM __hss_magento_to_syteline_ar_invoice_payment ORDER BY CAST(id AS int) DESC LIMIT 1

-- fixture postgresql-c506b714360aa30165a8
select v.__id as __from_id, 
  v.__id,
  i.item_sku as __destination_id ,
  o.id as order_id,
  o.increment_id, 
  o.grand_total,
  o.subtotal,
  s.coi_qty_ordered_conv,
  s.coi_item,
  i.item_sku , 
  i.item_price ,
  i.item_qty_ordered ,
  i.item_name ,
  i.item_id 
from "__hss_hexasync_shipments" v
left join __hss_syteline_shipments s on s.co_num = v.co_num and s.tracking_number = v.tracking_number
left join "__hss_magento_sales_orders" o on o.increment_id = s.co_num 
left join "__hss_magento_sales_order_items" i on i.increment_id = o.increment_id and i.item_sku = s.coi_item
where v.__id = @__id and s.coi_item != 'fixture' and i.item_sku is not null
order by v.__id, i.item_sku

-- fixture postgresql-c547cba00b7d4259ba5f
select p.record_date
from __hss_syteline_countries p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-c54b9b25782645a61247
select case when exists (select 1 from __hss_acu_prepayments)
            then to_char(max(m) - INTERVAL '{{ fixture_value }}', 'fixture')
       end as updated_at
from (
  select max(last_modified_date_time::timestamptz) as m from __hss_acu_refund_payments
  union all
  select max(last_modified_date_time::timestamptz) from __hss_acu_prepayments
  union all
  select max(last_modified_date_time::timestamptz) from __hss_acu_payments
  union all
  select max(last_modified_date_time::timestamptz) from __hss_acu_voided_payments
) x;

-- fixture postgresql-c55d87423d6f277cd5c8
SELECT v.customer_number as webshop_customer_no
FROM "schema_webshop_customers" v
WHERE v.country_code = (
        CASE
          WHEN COALESCE(@shipping_address_country_code, @billing_address_country_code) = 'fixture'
            THEN 'fixture'
          ELSE 'fixture'
        END
    ) AND v.__is_enabled = true

-- fixture postgresql-c57ce93fe42328a8b9de
SELECT value as trello_card_id
FROM __hss_reference_profile_settings v
where upper(v.area) = 'fixture'
and upper(v.key) = 'fixture';

-- fixture postgresql-c61b88e9a6f2645140c5
SELECT
  c.name                AS bc_customer_name,
  c.phone_no            AS bc_customer_phone_no,
  c.email               AS bc_customer_email,
  c.payment_terms_code  AS bc_customer_payment_terms_code
FROM "__hss_spf_sales_order_formatted_emails" f
LEFT JOIN "__hss_ms_bc_customers" c
  ON LOWER(f.formatted_email) = LOWER(c.email)
  AND @shipping_lines_source = 'fixture'
WHERE f.order_id = @order_id

-- fixture postgresql-c621ad02377a55383978
select to_char(t.updated_at::timestamptz - INTERVAL 'fixture',
               'fixture') as updated_at
from "__hss_magento_credit_memos" t
where t.updated_at is not null
order by t.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-c634a9a5cb4935c6ae2e
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS order_page_size
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sales_order_type
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_from_date
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-c67559d15ebbf83d336f
SELECT CASE WHEN v.customer_no IN (SELECT customer_no FROM schema_excluded_customers) THEN '1' ELSE '1' END AS is_excluded_customer
FROM __hss_ms_bc_customer_addresses v
where v.__id = @__id

-- fixture postgresql-c6abef39907c9652b890
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.alt_number = s.customer_id

-- fixture postgresql-c6d404280cb031e837c1
SELECT value as so_not_synced_notification_trello_card_id
FROM **FixtureVariable1** v
where upper(v.area) = 'fixture'
and upper(v.key) = 'fixture';

-- fixture postgresql-c6fabde9a7bb10a2ef6a
select
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "__hss_hs_spf_product_metafields" s
where coalesce(s.__destination_id, '') <> '' or coalesce(s.value, '') <> ''

-- fixture postgresql-c7070125cc22b9c8d1ca
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acu_sales_orders p
order by p.last_modified desc
limit 1;

-- fixture postgresql-c7313defcb25b24bc161
SELECT o.order_name || 'fixture' || o.refund_id            AS order_document_name,
       o.currency                                     AS order_currency,
       o.presentment_currency                         AS order_presentment_currency,
       NULLIF(o.total_refund, '')::numeric            AS order_document_total,
       NULLIF(o.total_price, '')::numeric             AS order_rate_shop,
       NULLIF(o.total_price_presentment, '')::numeric AS order_rate_presentment,
       p.paid                                         AS order_paid,
       p.paid_presentment                             AS order_paid_presentment,
       p.transactions                                 AS order_paid_transactions
FROM **FixtureVariable1** t
      JOIN **FixtureVariable2** o ON o.refund_id = t.refund_id
      LEFT JOIN LATERAL (
        SELECT SUM(NULLIF(x.amount, '')::numeric)             AS paid,
               SUM(NULLIF(x.presentment_amount, '')::numeric) AS paid_presentment,
               string_agg('fixture' || COALESCE(x.gateway, '') || 'fixture' || COALESCE(x.amount, '') || 'fixture'
                            || COALESCE(x.presentment_amount, '') || 'fixture', E'fixture' ORDER BY x.processed_at) AS transactions
        FROM **FixtureVariable1** x
        WHERE x.refund_id = t.refund_id AND lower(x.kind) = 'fixture' AND (x.status IS NULL OR x.status = '' OR lower(x.status) = 'fixture')
      ) p ON true
WHERE t.__id = @__id

-- fixture postgresql-c731887ea7dc38f23de0
SELECT *
FROM (SELECT inventory_id                                                                AS sku,
            warehouse                                                                   AS source_code,
            qty_available                                                               AS quantity,
            CASE WHEN (__hss_acumatica_item_qty.__status & 2) = 0 THEN '1' ELSE '1' END AS status
      FROM __hss_acumatica_item_qty
      UNION
      SELECT inventory_id                                                            AS sku,
            'fixture'                                                                  AS source_code,
            '1'                                                                     AS quantity,
            CASE WHEN (__hss_acumatica_item.__status & 2) = 0 THEN '1' ELSE '1' END AS status
      FROM __hss_acumatica_item
      WHERE __hss_acumatica_item.stk_item = 'fixture') a
WHERE sku > '{{ fixture_value }}'
  OR (sku = '{{ fixture_value }}' AND source_code > '{{ fixture_value }}')
ORDER BY sku, source_code
LIMIT {{ fixture_value }}

-- fixture postgresql-c7521d48149cd434b190
select
  o.__id as __from_id,
  p.__id,
  p.__source_id,
  p.__destination_id,
  p.item_no as sku,
  row_number() over (ORDER BY l.__id)as item_no,
  p.description as name,
  l.line_item_quantity as quantity,
  l.line_item_price as price_line,
  l.line_item_fulfillment_service,
  p.unit_price as price,
  o.currency,
  p.global_dimension_1_code as dimension_1,
  p.global_dimension_2_code as dimension_2
from __hss_shopify_maileg_sales_orders_fulfilled o
left join __hss_shopify_sales_order_line_items l on o.order_id = l.order_id 
left join __hss_bc_product p on l.line_item_sku = p.item_no

-- fixture postgresql-c75638cba19170fcb982
SELECT to_char(last_modified_date_time::timestamptz - interval 'fixture', 'fixture') as last_modified_date_time FROM __hss_acumatica_packages  ORDER BY last_modified_date_time::timestamptz DESC LIMIT 1

-- fixture postgresql-c75a5f0c1330c8e45fb7
SELECT * 
FROM **FixtureVariable1** v 
WHERE v.item_no = @item_no

-- fixture postgresql-c79cbc78ef7d3e693ba8
SELECT MAX(value) AS allowed_days
FROM __hss_profile_settings
WHERE UPPER(area) = 'fixture'
  AND UPPER(key) = 'fixture';

-- fixture postgresql-c7d4084d3fce27dfda6c
SELECT t.__destination_id AS id
FROM "**FixtureVariable1**" t
LEFT JOIN "**FixtureVariable2**" p
    ON UPPER(p.box_id) = UPPER(t.__destination_id)
    AND UPPER(p.carrier_id) = UPPER(@carrier_id)
WHERE p.box_id IS NULL

-- fixture postgresql-c84e1a15823073e9758e
WITH limits AS (
  SELECT COALESCE(NULLIF((SELECT p.value
                          FROM __hss_profile_settings p
                          WHERE UPPER(p.area) = 'fixture'
                            AND UPPER(p.key) = 'fixture'
                          LIMIT 1), ''), '1')::int AS po_number_length_limit
)
SELECT
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN length(s.po_number) > l.po_number_length_limit THEN 'fixture' || s.po_number || 'fixture' || l.po_number_length_limit || 'fixture' || length(s.po_number) || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_po_number_too_long
FROM __hss_shopify_sales_order s
CROSS JOIN limits l
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-c86430e2a0dc6f59ff0e
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_number, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(s.shipping_address_address1, '') || 'fixture' || COALESCE(s.shipping_address_address2, '') || 'fixture' || COALESCE(s.shipping_address_city, '') || 'fixture' || COALESCE(s.shipping_address_zip, '') || 'fixture' || COALESCE(s.shipping_address_province, '') || 'fixture' || COALESCE(s.shipping_address_country, '') || 'fixture' || COALESCE(s.shipping_address_company, '') || 'fixture' || COALESCE(s.shipping_address_phone, '') || 'fixture' || COALESCE(s.shipping_address_country_code, '') || 'fixture' || COALESCE(s.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.financial_status, '') || 'fixture' || COALESCE(s.fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.cancel_reason, '') || 'fixture' || COALESCE(s.cancelled_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture',
    'fixture' || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.line_item_sku, '') || 'fixture' || COALESCE(li.line_item_price, '') || 'fixture' || COALESCE(li.line_item_quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM __hss_shopify_sales_order s
LEFT JOIN __hss_shopify_sales_order_line_items li ON s.order_id = li.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND COALESCE(s.__updated_at, s.__created_at) < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    AND s.cancelled_at IS NULL
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at, s.__updated_at
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-c86ba6628d8fa03edff9
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS customer_page_size
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-c870c4ddc4ac1609609d
select to_char(p.last_modified::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_stock_item_warehouse_details p
order by p.last_modified::timestamptz desc
limit 1;

-- fixture postgresql-c8abcd141210eb90c004
WITH ranked AS (
  SELECT v.__id,
        ROW_NUMBER() OVER (
          PARTITION BY v.order_name
          ORDER BY v.created_at, v.refund_id
        ) AS refund_number
  FROM **FixtureVariable1** v
)
SELECT r.refund_number
FROM ranked r
WHERE r.__id = @__id

-- fixture postgresql-c8b6608075b9414b99f7
select p.record_date
from __hss_syteline_conum p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-c8bd1f706bf51fee877d
SELECT
    v.shipping_lines_source,
    v.shipping_lines_code,
    v.source_name,
    v.fulfillments_service
FROM **FixtureVariable1** v
where v.order_name = @order_name

-- fixture postgresql-38403a7da78e849296d8
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_rms_spf_part_product_images" s
left join "hss_cust12_part_product" t on t.sku = s.sku

-- fixture postgresql-c8c546621cd18c99e0fe
SELECT
  v.sku                                        AS sku,
  v.quantity::numeric                          AS quantity,
  v.original_unit_price_presentment::numeric   AS unit_price,
  v.tax_lines_rate                             AS tax_lines_rate,
  i.description                                AS description
FROM "__hss_shopify_sales_order_line_items" v
      LEFT JOIN "__hss_ms_bc_items" i
                ON v.sku = i.item_no
WHERE (v.__status & 2) = 0
  AND EXISTS (SELECT 1
              FROM "__hss_shopify_sales_order" c
              WHERE c.order_id = v.order_id
                AND c.__id = @__id)

-- fixture postgresql-c8cc0e2b24b4e7a59be8
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.inventory_id
where exists (
  select 1
  from "**FixtureVariable3**" r
  where r.id = t.product_id and r.__status & 2 = 0
)

-- fixture postgresql-c8eb61b88c9d10c28f4c
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 6) AS full_pull_interval_hours;
SELECT TO_CHAR(DATE_TRUNC('fixture', NOW()) - MAKE_INTERVAL(years => COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 2)), 'fixture') AS full_pull_from;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 1000) AS page_size;

-- fixture postgresql-c8f28ca12bffd6242df8
SELECT
  tmi.__id as __from_id,
  tmli.__id,
  tmli.__destination_id
FROM "__hss_tiremaster_invoices" tmi
JOIN "__hss_tiremaster_invoice_line_items" tmli ON  tmi.__source_id = tmli.__source_id

-- fixture postgresql-c9518c06f31288054ec0
select
  s.__id as __from_id,
  case
    when nullif(trim(s.company_external_id), '') is not null then s.__id
    else c.__id
  end as __id,
  case
    when nullif(trim(s.company_external_id), '') is not null then s.__id::text
    else c.__id::text
  end as __destination_id
from "__hss_spf_retailer_applicants" s
left join "__hss_reference_retailer_applicant_allowed_countries" c
  on upper(trim(c.country_code)) = nullif(upper(trim(s.shipping_address_country)), '') and c.__status & 2 = 0

-- fixture postgresql-c96e24f9791094f93e8e
SELECT COALESCE(shopify.sku, bc.sku) AS product_sku,
      CASE
        WHEN shopify.shopify_exist = 'fixture' THEN 'fixture'
        WHEN bc.bc_exist = 'fixture' THEN 'fixture'
        END                         AS issues,
      CASE
        WHEN shopify.shopify_exist = 'fixture' THEN shopify.created_at
        WHEN bc.bc_exist = 'fixture' THEN bc.created_at
        END                         AS created_at,
      CASE
        WHEN shopify.shopify_exist = 'fixture' THEN shopify.updated_at
        WHEN bc.bc_exist = 'fixture' THEN bc.updated_at
        END                         AS updated_at
FROM (SELECT DISTINCT spv.sku,
                      spv.created_at,
                      spv.updated_at,
                      'fixture'  AS shopify_exist,
                      'fixture' AS bc_exist
      FROM __hss_shopify_product_variants spv
      WHERE spv.sku IS NOT NULL) AS shopify
      FULL OUTER JOIN
    (SELECT DISTINCT bcp.item_no                                                                  AS sku,
                      TO_CHAR(TO_TIMESTAMP(bcp.__created_at / 1000.0), 'fixture') AS created_at,
                      TO_CHAR(TO_TIMESTAMP(bcp.__updated_at / 1000.0), 'fixture') AS updated_at,
                      'fixture'                                                                      AS shopify_exist,
                      'fixture'                                                                       AS bc_exist
      FROM __hss_bc_product bcp
      WHERE bcp.item_no IS NOT NULL) AS bc
    ON shopify.sku = bc.sku
WHERE (
    (@created_at IS NULL AND @updated_at IS NULL)
    OR shopify.created_at > @created_at
    OR (shopify.created_at = @created_at AND shopify.updated_at > @updated_at)
    OR (shopify.created_at = @created_at AND shopify.updated_at = @updated_at 
      AND 
      (shopify.sku > @product_sku OR bc.sku > @product_sku))
  )
ORDER BY shopify.sku, bc.sku, shopify.created_at, shopify.updated_at
limit @__limit;

-- fixture postgresql-c9e423124ffb87d1075c
select 
  s.__id                                AS __from_id,
  s.__id,
  m.magento_source_id 					       AS __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" m on s.location_id = m.netsuite_warehouse_id

-- fixture postgresql-ca27bc77aad5d2f20b06
SELECT (SELECT pv.product_admin_gid
        FROM **FixtureVariable1** pv
        WHERE pv.sku = v.sku AND (pv.__status & 2) = 0
        ORDER BY pv.__id
        LIMIT 1) AS owner_id
FROM **FixtureVariable2** v
WHERE v.__id = @__id

-- fixture postgresql-ca2f7dc0975de7129dee
select p.updated_at
from __hss_magento_warranties p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-ca87aa9013b4764e15c7
SELECT 
  s.netsuite_price_level_id,
  s.netsuite_price_level_name 
FROM "**FixtureVariable1**"  c
join "**FixtureVariable2**" s on c.customer_group_id = s.magento_customer_group_id 
where c.__id = @__id

-- fixture postgresql-cabc3bac524b0bca8e67
UPDATE "**FixtureVariable1**"
SET __status = __status | 1
WHERE __id IN (SELECT unnest(string_to_array(@hss_item_stock_ids, ','))::uuid)
RETURNING __id;

-- fixture postgresql-cacd13196c8710efc7cd
select v.__id as __from_id, 
  v.__id,
  v.invoice_total as __destination_id,
  v.invoice_total
from "__hss_sl_to_mag_ar_invoice_credit_memo" v
where v.__id = any(@Ids)
order by v.__id

-- fixture postgresql-cb0abb95b2c42482dc0c
SELECT COUNT(*)::int AS total,
       string_agg(line, E'fixture' ORDER BY rn) FILTER (WHERE rn <= '{{ fixture_value }}'::int) AS lines
FROM (
  SELECT '- ' || s.order_name || 'fixture' || COALESCE(NULLIF(split_part(s.__pushed_notes, E'fixture', 1), ''),
                             CASE WHEN (s.__status & 32) > 0 THEN 'fixture' ELSE 'fixture' END) AS line,
         row_number() OVER (ORDER BY s.order_name) AS rn
  FROM **FixtureVariable1** s
  WHERE s.__destination_id IS NULL
    AND (s.__status & (2|4)) = 0
    AND s.created_at::timestamptz >= now() - make_interval(days => '{{ fixture_value }}'::int)
    AND EXISTS (SELECT 1
                FROM **FixtureVariable2** a
                WHERE a.order_name = s.order_name
                  AND (a.__status & 2) = 0
                  AND a.__last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                                        FROM **FixtureVariable3**))
) t

-- fixture postgresql-cb0d1f70279b68515d91
SELECT value AS credit_memo_doc_types
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-cb2ec2cdf161736f610b
SELECT 
  n.category,
  m.magento_customer_category_id,
  m.magento_customer_category_name 
FROM "__hss_netsuite_customer" n
join "__hss_schema_customer_category" m on n.category = m.netsuite_customer_category_id 
where n.__id = @__id

-- fixture postgresql-cb4768c21e897cbff0f0
SELECT v.last_datetime_modified
FROM (
    SELECT TO_CHAR(MAX(TO_TIMESTAMP(system_modified_at, 'fixture') - INTERVAL 'fixture'), 'fixture') AS last_datetime_modified
    FROM __hss_bc_customer_addresses
    UNION ALL
    SELECT TO_CHAR(MAX(TO_TIMESTAMP(system_modified_at, 'fixture') - INTERVAL 'fixture'), 'fixture') AS last_datetime_modified
    FROM __hss_bc_customer_ship_to_addresses
) v
ORDER BY TO_TIMESTAMP(last_datetime_modified, 'fixture') DESC
LIMIT 1;

-- fixture postgresql-cbc0cbd9e60f7e4186c8
(SELECT 1
 FROM "__hss_shopify_product_variants" l
 WHERE (l.__status & 2) = 0
   AND l.__id <> v.__id
   AND upper(l.sku) = upper(s.inventory_id)
 LIMIT 1)

-- fixture postgresql-cc2933433a7f4f77ffb3
select
  s.__id as __from_id,
  t.__id,
  c.id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
      on lower(t.email) = lower(s.email)
left join "**FixtureVariable3**" c
      on c.id = s.customer_id

-- fixture postgresql-cc35e964c95d5f1143a2
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_acu_cw_compliance_details" s
left join "__hss_acu_pm_buildings" t on t.building_id = s.building_number

-- fixture postgresql-cc5736b0fb997364ed11
SELECT
  s.order_id,
  array_to_string(array_remove(array_agg(DISTINCT
    CASE
      WHEN e.item_no IS NOT NULL THEN 'fixture' || l.sku || '**FixtureVariable1**'
    END
  ), NULL), E'fixture') AS error_message_order_sync_excluded_items
FROM **FixtureVariable2** s
LEFT JOIN **FixtureVariable3** l ON l.order_id = s.order_id AND l.__status & 2 = 0
LEFT JOIN **FixtureVariable4** e ON e.item_no = l.sku AND e.__status & 2 = 0
WHERE s.__id = @hss_id::uuid
GROUP BY s.order_id

-- fixture postgresql-cc71185d5391786f4f6d
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.language_code_3 = s.language_code and (t.__status & 2) = 0

-- fixture postgresql-cc8ea89961d9881eefe1
SELECT v.tracking_nbr AS nbrs
FROM __hss_acumatica_shipment v
WHERE EXISTS (
  SELECT 1 
  FROM __hss_acu_spf_completed_sales_orders c 
  WHERE  c.order_nbr = v.order_nbr AND c.__id = @__id
)

-- fixture postgresql-ccc6401ddb806cb11547
SELECT 
    sa.__id   AS __from_id,
    sa.__id,
    c.cust_num as __destination_id,
    c.cust_num,
    c.cust_type
FROM __hss_magento_order_shipping_addresses sa
LEFT JOIN __hss_companies c on c.__destination_id = sa.company_id or c.cust_num = sa.cust_num

-- fixture postgresql-ccdd5772c9082b5e7a5f
SELECT value AS company_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-cce964c3a30c790fdbba
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on lower(t.email) = lower(s.email)

-- fixture postgresql-cd52735046bacc9b76e9
SELECT COALESCE(NULLIF(c.bill_to_customer_no, c.customer_no), c.customer_no) AS company_ext_id,
       CASE WHEN b.customer_no IS NOT NULL THEN b.name ELSE c.name END       AS company_name,
       CASE WHEN b.customer_no IS NOT NULL THEN b.active ELSE c.active END   AS company_active,
       CASE WHEN b.customer_no IS NOT NULL THEN b.blocked ELSE c.blocked END AS company_blocked,
       CASE WHEN b.customer_no IS NOT NULL
              THEN b.customer_price_group ELSE c.customer_price_group END    AS company_price_group,
       CASE WHEN b.customer_no IS NOT NULL THEN 'fixture' ELSE 'fixture' END      AS is_bill_to,
       c.bill_to_customer_no                                                 AS bill_to_customer_no
FROM **FixtureVariable1** c
      LEFT JOIN **FixtureVariable1** b
                ON b.customer_no = c.bill_to_customer_no
                  AND c.bill_to_customer_no IS NOT NULL
                  AND c.bill_to_customer_no != c.customer_no
WHERE c.__id = @__id::uuid

-- fixture postgresql-cd8ff9f4315cc28037ec
SELECT
  v.sku                                        AS sku,
  v.quantity::numeric                          AS quantity,
  v.original_unit_price_presentment::numeric   AS unit_price,
  v.tax_lines_rate                             AS tax_lines_rate,
  i.description                                AS description
FROM "**FixtureVariable1**" v
      LEFT JOIN "**FixtureVariable2**" i
                ON v.sku = i.item_no
WHERE (v.__status & 2) = 0
  AND EXISTS (SELECT 1
              FROM "**FixtureVariable3**" c
              WHERE c.order_id = v.order_id
                AND c.__id = @__id)

-- fixture postgresql-cdae4d3080447c9f3911
select value as starting_point
from __hss__profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-cdb66932fe1f2af68d0d
SELECT CASE
        WHEN o.source_name = 'fixture' THEN 'fixture' || REPLACE(order_name, 'fixture', 'fixture')
        ELSE REPLACE(order_name, 'fixture', 'fixture') END                     AS order_nbr,
      COALESCE(o.shipping_address_company, o.shipping_address_name) AS shipping_company,
      COALESCE(o.billing_address_company, o.billing_address_name)   AS billing_company,
      COALESCE(o.shipping_address_zip, '1')                     AS shipping_postalcode,
      COALESCE(o.billing_address_zip, '1')                      AS billing_postalcode,
      COALESCE(o.shipping_address_country_code, 'fixture')               AS shipping_country,
      COALESCE(o.billing_address_country_code, 'fixture')                AS billing_country
FROM **FixtureVariable1** o
WHERE o.__id = @__id

-- fixture postgresql-cdc366452af79dd312b4
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_spf_product_variants p
order by p.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-cdd88bae8618d14cb06a
SELECT sc.company_ext_id AS so_header_customer_no,
       CASE WHEN v.customer_contact_company_id <> '' AND sc.__id IS NULL THEN '**FixtureVariable1**' END AS ignore_note
FROM "**FixtureVariable2**" v
      LEFT JOIN "**FixtureVariable3**" sc
                ON sc.__destination_id = v.customer_contact_company_id
WHERE v.__id = @__id

-- fixture postgresql-cdeb7e10b348ce6b838f
(SELECT 1
 FROM "__hss_acu_sales_credit_memos" i
 WHERE i.customer_order = s.__destination_id
   AND i.status = 'fixture'
   AND COALESCE(NULLIF(i.balance, '')::numeric, 0) <> 0
 LIMIT 1)

-- fixture postgresql-ce2537d3b0625e19f074
SELECT
  o.street1   AS office_street1,
  o.street2   AS office_street2,
  o.city      AS office_city,
  UPPER(TRIM(o.state))     AS office_state,
  o.mail_code AS office_mail_code,
  COALESCE(cc.country_code_2, UPPER(TRIM(o.country))) AS office_country
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** cc
  ON UPPER(TRIM(o.country)) IN (
       UPPER(TRIM(cc.country)),
       UPPER(TRIM(cc.country_code_2)),
       UPPER(TRIM(cc.country_code_3))
     )
WHERE o.id = @office_id;

-- fixture postgresql-ce2a0da89a00730d260b
select p.updated_at
from __hss_magento_warranty_miscs p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-ce913932e53ed9fb44d0
SELECT soc.__id AS item_id
FROM **FixtureVariable1** soc
LEFT JOIN **FixtureVariable2** sc ON sc.id = soc.customer_id
CROSS JOIN (SELECT * FROM **FixtureVariable3** WHERE __id = @__id) gi
WHERE COALESCE(soc.__destination_id, '') NOT IN ('', '{}')
  AND soc.__destination_id <> gi.customer_id AND soc.__status & 2 = 0
  AND gi.created_by_id = (SELECT value FROM **FixtureVariable4**
        WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture' LIMIT 1)
  AND CASE WHEN COALESCE(gi.magento_customer_id, '1') NOT IN ('', '1')
           THEN CASE WHEN sc.magento_customer_id NOT LIKE 'fixture'
                     THEN sc.magento_customer_id ELSE '' END = gi.magento_customer_id
           ELSE COALESCE(sc.magento_customer_id, '') = ''
                AND LOWER(soc.email) = LOWER(gi.email) END

-- fixture postgresql-ce9629d56f9f032058d1
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_magento_creditmemoitem p
order by p.updated_at desc
limit 1;

-- fixture postgresql-ce98658d57963c13fa9c
select to_char(p.updated_at::timestamptz - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from __hss_faire_acu_sales_orders p
order by p.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-cebd242c9a2706618042
SELECT *
FROM (SELECT c.increment_id,
            v.country_id,
            c.shipping_address_postcode,
            CASE
              WHEN c.shipping_address_postcode ~ v.postal_code_validation_regexp THEN TRUE
              ELSE FALSE END AS is_valid_shipping_postcode,
            c.billing_address_postcode,
            CASE
              WHEN c.billing_address_postcode ~ v.postal_code_validation_regexp THEN TRUE
              ELSE FALSE END AS is_valid_billing_postcode
      FROM __hss_magento_sales_order_customers c
            LEFT JOIN __hss_acumatica_country_validation v
                      ON c.shipping_address_country = v.country_id OR c.billing_address_country = v.country_id) AS res
WHERE res.is_valid_billing_postcode = TRUE
  AND res.is_valid_shipping_postcode = TRUE
  AND res.increment_id = @increment_id;

-- fixture postgresql-cec3e5f5796f69757b65
select value as ship_via
from __hss__profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-cec9d2b67e6fa0bc804a
SELECT MAX(collected_timestamp::bigint) AS last_daily
FROM **FixtureVariable1**
WHERE comment LIKE 'fixture';

-- fixture postgresql-cece18f9d077eba76f40
select
    count(1) filter (where o.has_live_variant) as remappable,
    count(1) filter (where not o.has_live_variant) as removed
from (
    select exists (
        select 1
        from __hss_shopify_productvariant l
        where (l.__status & 2) = 0
          and l.sku in (s.sku, s.upc)
    ) as has_live_variant
    from __hss_ms_365_dropship s
    join __hss_shopify_productvariant v
        on v.inventory_item_id = 'fixture' || regexp_replace(s.__destination_id, '.*/', '')
    where (s.__status & 2) = 0
      and (v.__status & 2) > 0
) o;

-- fixture postgresql-cf483eb03b9e1fa6272c
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_sales_order_transactions" s
left join "__hss_shopify_sales_order" t on t.order_id = s.order_id

-- fixture postgresql-cf4f3d2af060beb730d3
select 
  s.__id as __from_id,
  s.__id,
  s.item_no as __destination_id
from "__hss_ms_bc_item_stock" s
where s.item_no not in (select item_no from "__hss_ggsheet_excluded_product_stocks" where __status & 2 = 0)

-- fixture postgresql-cf6f58c2056fd0dc5704
-- fixture
WITH RuleMapping AS (
  SELECT
    r.sales_order_type,
    r.acumatica_order_type,
    r.priority,
    SPLIT_PART(r.rule, '||', 1) AS rule_source_name,
    SPLIT_PART(r.rule, '||', 2) AS rule_shipping_source,
    SPLIT_PART(r.rule, '||', 3) AS rule_fulfillment_service,
    SPLIT_PART(r.rule, '||', 4) AS rule_shipping_code
  FROM schema_sales_order_type_mapping r
),

-- fixture
sl_agg AS (
  SELECT DISTINCT ON (order_id)
    order_id,
    source,
    shipping_code
  FROM __hss_spf_sales_order_shipping_lines
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
),

-- fixture
MatchedRule AS (
  SELECT
    r.sales_order_type,
    r.acumatica_order_type,
    r.priority
  FROM __hss_shopify_sales_order o
  LEFT JOIN sl_agg sl ON sl.order_id = o.order_id
  JOIN RuleMapping r ON
    (r.rule_source_name = o.source_name OR r.rule_source_name = '*')
    AND (
      (r.rule_shipping_source = 'fixture' AND COALESCE(o.shipping_lines_source, sl.source) IS NULL) OR
      (r.rule_shipping_source = COALESCE(o.shipping_lines_source, sl.source)) OR
      (r.rule_shipping_source = '*')
    )
    AND (
      (r.rule_fulfillment_service = 'fixture' AND o.fulfillments_service IS NULL) OR
      (r.rule_fulfillment_service = o.fulfillments_service) OR
      (r.rule_fulfillment_service = '*')
    )
    AND (
      (r.rule_shipping_code = 'fixture' AND COALESCE(o.shipping_lines_code, sl.shipping_code) IS NULL) OR
      (r.rule_shipping_code = COALESCE(o.shipping_lines_code, sl.shipping_code)) OR
      (r.rule_shipping_code = '*')
    )
  WHERE o.__id = @__id
  ORDER BY r.priority
  LIMIT 1  -- fixture
),

-- fixture
ShippingCodeMatch AS (
  SELECT
    o.__id,
    ssm.acumatica_shipping_method AS ship_via
  FROM __hss_shopify_sales_order o
  LEFT JOIN sl_agg sl ON sl.order_id = o.order_id
  JOIN MatchedRule r ON TRUE  -- fixture
  LEFT JOIN schema_shipping_method ssm ON
    ssm.acumatica_order_type = r.acumatica_order_type
    AND ssm.shopify_shipping_code = COALESCE(
      (
        SELECT code
        FROM UNNEST(STRING_TO_ARRAY(COALESCE(o.shipping_lines_code, sl.shipping_code), ', ')) AS code
        WHERE code IN (SELECT shopify_shipping_code FROM schema_shipping_method)
        LIMIT 1
      ),
      'fixture'
    )
  WHERE o.__id = @__id
)

-- fixture
SELECT
  CASE
    WHEN o.source_name = 'fixture' THEN 'fixture' || REPLACE(o.order_name, 'fixture', 'fixture')
    ELSE REPLACE(o.order_name, 'fixture', 'fixture')
  END AS order_nbr,

  scm.ship_via,                                 -- fixture
  r.acumatica_order_type AS order_type          -- fixture

FROM __hss_shopify_sales_order o
LEFT JOIN sl_agg sl ON sl.order_id = o.order_id
LEFT JOIN MatchedRule r ON TRUE
LEFT JOIN ShippingCodeMatch scm ON o.__id = scm.__id
WHERE o.__id = @__id

-- fixture postgresql-cf9458aad197e0558cbb
select
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on upper(t.sku) = upper(s.item_no) and (t.__status & 2) = 0

-- fixture postgresql-cfc857bf17e2b59a146b
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_hexasync_shopify_customer_company_assignment" s
left join "__hss_spf_companies" t on t.external_id = s.company_ext_id

-- fixture postgresql-cfd1c7b77b4d79f75d23
SELECT o.__id                                                                                                   AS __from_id,
      o.__source_id,
      p.__id,
      p.__destination_id,
      p.item_no                                                                                                AS sku,
      ROW_NUMBER() OVER (ORDER BY l.__id)                                                                      AS item_no,
      p.description                                                                                            AS name,
      l.line_item_quantity                                                                                     AS quantity,
      COALESCE(l.line_item_pre_tax_price_presentment_price_no_discount,
                l.line_item_pre_tax_presentment_price)                                                          AS pre_tax_price_line,
      l.line_item_presentment_price                                                                            AS price_line,
      p.unit_price                                                                                             AS price,
      o.currency,
      CONCAT(l.customer_first_name, ' ', l.customer_last_name)                                                 AS customer_name
FROM __hss_shopify_maileg_sales_orders o
      LEFT JOIN __hss_shopify_sales_order_line_items l ON o.order_id = l.order_id
      LEFT JOIN __hss_bc_product p ON l.line_item_sku = p.item_no

-- fixture postgresql-d00a5b40552175f91d51
SELECT MAX(value) AS list_limit
FROM __hss_profile_settings
WHERE UPPER(area) = 'fixture'
AND UPPER(key) = 'fixture';

-- fixture postgresql-d027a5ae8436266ad109
select 
  s.__id as __from_id,
  t.__id,
  t.sku as __destination_id,
  t.id  as magento_product_id
from "__hss_netsuite_tier_price" s
left join "__hss_magento_product" t on t.sku = s.itemid

-- fixture postgresql-d06ff86dc8cb54fdd718
select 
  s.__id     as __from_id,
  t.__id,
  t.sku      as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on s.sku = t.sku or s.upc = t.sku

-- fixture postgresql-d0722e5839d0c0a2196e
select to_char(p.last_modified_date_time::timestamptz - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from __hss_acu_non_stock_items p
order by p.last_modified_date_time::timestamptz desc
limit 1;

-- fixture postgresql-d08878b23f891ad1f9c7
select to_char(to_timestamp(p.contact_updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_spf_company_contacts p
order by to_timestamp(p.contact_updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-d0ddbaf786627e8f0a13
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on UPPER(t.sku) = UPPER(s.main_sku)
left join "**FixtureVariable3**" p on p.id = t.product_id
where p.__status & 2 = 0

-- fixture postgresql-d121375ff7825b5b7267
select 
  s.__id     as __from_id,
  t.__id,
  t.sku      as __destination_id
from "__hss_ms_office_365_dropship" s
join "__hss_magento_products" t on s.sku = t.sku or s.upc = t.sku

-- fixture postgresql-d14b9b317d2ebe662ccd
SELECT COALESCE(UPPER(p.inventory_id), 'fixture')                    AS item_sku,
      COALESCE(UPPER(p.description), l.line_item_sku, l.line_item_name)   AS line_description,
      l.line_item_return_quantity                                         AS item_qty_ordered,
      l.line_item_refund_price                                            AS item_price
FROM **FixtureVariable1** l
      LEFT JOIN **FixtureVariable2** p ON lower(l.line_item_sku) = lower(p.inventory_id)
WHERE EXISTS (SELECT 1
              FROM **FixtureVariable3** o
              WHERE o.refund_id = l.refund_id
                AND o.__id = @__id)
      AND l.line_item_id IS NOT NULL

-- fixture postgresql-d1698230927459cdd55f
SELECT s.__id AS __from_id,
      s.__id,
      CASE WHEN b.__destination_id = '{}' OR b.__destination_id IS NULL THEN s.__id::text ELSE b.__destination_id END AS __destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN (SELECT sku,
                        COALESCE(MIN(CASE
                                        WHEN __destination_id = __source_id THEN NULL
                                        ELSE __destination_id
                          END), '{}') AS __destination_id
                  FROM __hss_bizcentral_shopify_product_catalog_price_mapping
                  WHERE __is_valid = '1'
                  GROUP BY sku) b
                ON s.sku = b.sku

-- fixture postgresql-d1737c60cba0a311de9c
SELECT v.acumatica_order_type AS order_type
FROM __hss__order_type_mappings v
ORDER BY v.priority::numeric DESC
LIMIT 1

-- fixture postgresql-d1b02210e9625ded73b4
SELECT
  spm.acumatica_payment_method AS payment_method,
  spm.acumatica_cash_account   AS cash_account
FROM __hss__order_payment_method_mappings spm
WHERE LOWER(spm.shopify_payment_method) = LOWER(@payment_gateway);

-- fixture postgresql-a6468591fd2cb9a6fc1e
select v.__id as __from_id,
  p.__id AS __id,
  p.__source_id AS __source_id,
  p.__destination_id AS __destination_id
from hss_cust12_product_category v
left join "hss_cust12_full_product" p on p.sku = v.sku

-- fixture postgresql-d1fb855e8ef7764a8d6d
SELECT TRIM(BOTH 'fixture' FROM to_json(
  (date_trunc('fixture', now() at time zone 'fixture') + interval 'fixture')
  at time zone 'fixture'
)::varchar) AS tomorrow_0am_utc;

-- fixture postgresql-d2100575f9a7830ea854
select
  s.__id as __from_id,
  case
    when c.code is null or r.__id is not null
      or not exists (select 1 from "__hss_ms_bc_country_regions" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)
  end as __id,
  case
    when c.code is null or r.__id is not null
      or not exists (select 1 from "__hss_ms_bc_country_regions" a where a.__status & (2|4) = 0)
    then coalesce(r.__id, s.__id)::text
  end as __destination_id
from "__hss_shopify_sales_order" s
cross join lateral (values
  (nullif(upper(trim(s.shipping_address_country_code)), ''))
) c(code)
left join "__hss_ms_bc_country_regions" r
  on upper(trim(r.code)) = c.code and r.__status & (2|4) = 0

-- fixture postgresql-d227281cc1b104e37ca9
select 
  s.__id as __from_id,
  t.__id,
  c.__destination_id
from "__hss_ms_bc_customer_addresses" s
left join "__hss_ms_bc_customers" t 
      on t.customer_no = s.customer_no
left join "__hss_hexasync_shopify_companies" c 
      on c.company_ext_id = (CASE
                              WHEN t.bill_to_customer_no IS NOT NULL
                                AND t.bill_to_customer_no != t.customer_no
                                THEN t.bill_to_customer_no
                              ELSE t.customer_no
                              END)
        and c.__destination_id is not null
        and c.__destination_id != '{}'
        and c.__destination_id != '{}'

-- fixture postgresql-d25bae93e1cf747e79d3
SELECT
  i.item_no            AS tax_line_item_no,
  i.description        AS tax_line_description,
  o.total_tax::numeric AS tax_line_unit_price
FROM "__hss_shopify_sales_order" o
      LEFT JOIN "__hss_hexasync_shopify_companies" c
                ON c.__destination_id = o.customer_contact_company_id
      LEFT JOIN "schema_taxable_company" s
                ON c.company_ext_id = s.company_no
      LEFT JOIN "__hss_ms_bc_items" i
                ON i.item_no = s.tax_sku
WHERE o.__id = @__id
  AND s.tax_sku IS NOT NULL

-- fixture postgresql-d2873ca2da2d0610c9fe
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_hs_spf_product_metafields" s
left join "__hss_shopify_product_variants" t on t.sku = s.sku and (t.__status & 2) = 0

-- fixture postgresql-d287a2eada8e3333e4a7
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.last_modified_date_time::timestamptz desc
limit 1;

-- fixture postgresql-d2b29119932030519f1d
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_acu_spf_completed_sales_orders" s
left join "__hss_shopify_sales_order" t on t.__destination_id = s.order_nbr

-- fixture postgresql-d2b33fce534b7af10ef5
SELECT value AS limit
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sleep
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS look_back_period
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS list_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-d2c489b6eaa6016de1ab
SELECT MAX(value) AS list_limit
FROM **FixtureVariable1**
WHERE UPPER(area) = 'fixture'
  AND UPPER(key) = 'fixture';

-- fixture postgresql-d2d70df04c63671fa9a1
SELECT CASE WHEN p.item_no IN (SELECT item_no FROM exclude_sync_products) THEN '1' ELSE '1' END  AS excluded
FROM __hss_bc_product p WHERE p.item_no = @item_no

-- fixture postgresql-d2e185fbe9e8e3012a32
SELECT 
  s.magento_customer_category_name,
  s.netsuite_customer_category_id
FROM "__hss_magento_company" c
join "__hss_schema_customer_category" s on c.customer_category = s.magento_customer_category_id
where c.__id = @__id

-- fixture postgresql-d30beff1045d2255a4f0
select created_at, updated_at
from __hsr_sku_mismatch
order by created_at desc, updated_at desc
limit 1

-- fixture postgresql-d31f842c368046e0728c
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_customer_invalid_data_collection"
order by __updated_at desc
limit 1;

-- fixture postgresql-d34b0348387230f82ce3
SELECT
  TRIM(c.alt_number) AS acu_customer_id,
  c.name             AS acu_customer_name
FROM "__hss_dataforma_customers" cu
LEFT JOIN "__hss_dataforma_offices" o
  ON LOWER(TRIM(cu.root_root)) = 'fixture'
  AND TRIM(o.id) = TRIM(cu.root_id)
LEFT JOIN "__hss_dataforma_contacts" ct
  ON LOWER(TRIM(cu.root_root)) = 'fixture'
  AND TRIM(ct.id) = TRIM(cu.root_id)
JOIN "__hss_dataforma_companies" c
  ON TRIM(c.id) = NULLIF(TRIM(COALESCE(o.company_id, ct.company_id)), '1')
WHERE TRIM(cu.id) = TRIM(@to_customer_id)
  AND TRIM(cu.root_id) <> '1'
  AND COALESCE(TRIM(c.alt_number), '') <> '';

-- fixture postgresql-d34e0fb9171df4efb961
SELECT s.value AS default_location_code
FROM **FixtureVariable1** s
WHERE UPPER(s.area) = 'fixture'
  AND UPPER(s.key) = 'fixture'
LIMIT 1

-- fixture postgresql-d37e428ab9e3076d6e62
SELECT order_id   AS order_id,
      order_name AS order_name,
      SUBSTRING(__pushed_notes FROM 'fixture')
                  AS pushed_notes
FROM __hss_shopify_maileg_sales_orders_fulfilled
WHERE __pushed_notes LIKE 'fixture'
ORDER BY order_number DESC

-- fixture postgresql-d3d0c02649a2552fba09
select to_char(
  to_timestamp(p.updated_at, 'fixture') - INTERVAL 'fixture',
  'fixture'
) as updated_at
from __hss_netsuite_customer p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-d3f4d5a4ebb40886745d
select 
  s.__id as __from_id,
  c.__id as __id,
  c.__id as __destination_id
from "__hss_shopify_sales_order" s
left join "__hss_hexasync_shopify_companies" c on c.__destination_id = s.customer_contact_company_id
where s.customer_contact_company_id <> ''

-- fixture postgresql-d42a61216e09fe1fa9a9
select __updated_at, __created_at
from "__hsr_product_stock_mismatch"
order by __updated_at, __created_at desc
limit 1;

-- fixture postgresql-d43e5af937c04938a062
select value as mapping_sheet_id
from **FixtureVariable1**
where upper(area) = 'fixture' and upper(key) = 'fixture';
select value as mapping_table_name
from **FixtureVariable1**
where upper(area) = 'fixture' and upper(key) = 'fixture';

-- fixture postgresql-d467bef898d44ccdd487
-- fixture
select to_char(to_timestamp(max(p.__last_seen) / 1000) at time zone 'fixture' - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from __hss_acu_sales_invoices p
where exists (select 1 from __hss_acu_sales_credit_memos)
having max(p.__last_seen) is not null;

-- fixture postgresql-d480466e6de0fe963610
SELECT t.item_no                                                           AS sku,
      CASE
        WHEN c.shopify_resource = 'fixture' THEN s.admin_graphql_api_id
        WHEN c.shopify_resource = 'fixture'
          THEN 'fixture' || m.__destination_id::text END AS resource_id,
      l.language_code_2                                                   AS locale,
      c.shopify_key                                                       AS key,
      t.maileg_description                                                AS value,
      CASE
        WHEN c.shopify_resource = 'fixture' AND c.shopify_key = 'fixture' THEN s.title
        WHEN c.shopify_resource = 'fixture' AND c.shopify_key = 'fixture' THEN s.body_html
        WHEN c.shopify_resource = 'fixture' THEN m.value
        END                                                               AS original_content,
      SUBSTR(CAST(SHA256(CAST((CASE
                                  WHEN c.shopify_resource = 'fixture' AND c.shopify_key = 'fixture' THEN s.title
                                  WHEN c.shopify_resource = 'fixture' AND c.shopify_key = 'fixture' THEN s.body_html
                                  WHEN c.shopify_resource = 'fixture' THEN m.value
        END) AS bytea)) AS varchar), 3, 64)                               AS encrypted_content
FROM __hss_bc_product_translations t
      LEFT JOIN (SELECT p.admin_graphql_api_id, p.title, p.body_html, v.sku
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v
                                  ON p.id = v.product_id) s
                ON t.item_no = s.sku
      LEFT JOIN schema_variant_code_mapping c
                ON c.bc_variant_code = t.variant
      LEFT JOIN __hss_bc_product_metafields m
                ON m.item_no = t.item_no AND m.key = c.shopify_key
      LEFT JOIN schema_language_code_mapping l
                ON l.language_code_3 = t.languagecode
WHERE s.admin_graphql_api_id IS NOT NULL
  AND s.title IS NOT NULL
  AND s.body_html IS NOT NULL
  AND t.maileg_description IS NOT NULL
  AND c.bc_variant_code IS NOT NULL
  AND t.item_no = @item_no
  AND t.languagecode = @languagecode
  AND t.variant = @variant

-- fixture postgresql-d4a8d2806cad197b3f7b
SELECT p.item_no,
      v.product_id,
      'fixture'              AS key,
      COALESCE(p.size, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'                  AS key,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN p.height != '1'
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.height, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.width != '1'
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.width, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.depth != '1'
                THEN CONCAT('fixture', ROUND(CAST(REPLACE(REPLACE(p.depth, '.', ''), ',', '.') AS numeric), 2),
                            'fixture') END,
            CASE
              WHEN p.net_weight != '1'
                THEN CONCAT('fixture',
                            ROUND(CAST(p.net_weight AS numeric), 2),
                            'fixture') END
            ],
          ', '
      )                        AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'  AS key,
      CASE
        WHEN CAST(REPLACE(SPLIT_PART(s.b2b_stock, ',', 1), '.', '') AS numeric) <= 0
          THEN COALESCE(p.expected_receipt_date, '')
        ELSE '' END            AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN __hss_bc_product_stock s ON p.item_no = s.item_no
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'        AS key,
      CASE
        WHEN CAST(REPLACE(SPLIT_PART(s.b2b_stock, ',', 1), '.', '') AS numeric) <= 0 THEN 'fixture'
        ELSE 'fixture' END    AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN __hss_bc_product_stock s ON p.item_no = s.item_no
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE p.item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      'fixture'              AS key,
      COALESCE(p.hs_code, '')  AS value,
      'fixture' AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id
                  WHERE spv.sku = @item_no
                  ORDER BY spv.updated_at DESC
                  LIMIT 1) AS v
                ON p.item_no = v.sku
WHERE item_no = @item_no
UNION
SELECT p.item_no,
      v.product_id,
      m.shopify_metafield_key      AS key,
      COALESCE(sp.unit_price, '1') AS value,
      'fixture'     AS type
FROM __hss_bc_product p
      LEFT JOIN (SELECT spv.product_id, spv.sku
                  FROM __hss_shopify_products sp
                        LEFT JOIN __hss_shopify_product_variants spv ON sp.id = spv.product_id) AS v
                ON p.item_no = v.sku
      JOIN __hss_bc_product_sales_prices sp
            ON p.item_no = sp.item_no
      LEFT JOIN schema_sales_code_metafield_mapping m
                ON m.bc_sales_code = sp.sales_code
WHERE m.bc_sales_code IS NOT NULL
  AND p.item_no = @item_no
ORDER BY key

-- fixture postgresql-d4bfbd80206050a4a8f0
SELECT c.customer_id as customer_id, c.note as customer_note
FROM **FixtureVariable1** c
WHERE LOWER(c.email) = LOWER(@email)

-- fixture postgresql-d4e54a35114741a0b5d9
select p.record_date
from __hss_syteline_product_prices p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-d5395c71dbd3f0894435
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_dataforma_buildings" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-d5667233927a2dac2f8d
SELECT s.__id                                                                       AS __from_id,
      s.__id,
      CASE WHEN b.__destination_id = '{}' OR b.__destination_id IS NULL THEN s.__id::text ELSE b.__destination_id END AS __destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN (SELECT sku,
                        COALESCE(MIN(CASE
                                        WHEN __destination_id = __source_id THEN NULL
                                        ELSE __destination_id
                          END), '{}') AS __destination_id
                  FROM __hss_bizcentral_shopify_product_publication_mapping
                  WHERE __is_valid = '1'
                  GROUP BY sku) b
                ON s.sku = b.sku

-- fixture postgresql-9c4e67adbe6fd3b73f7c
select v.__id as __from_id,
  p.__id AS __id,
  p.__source_id AS __source_id,
  p.__destination_id AS __destination_id,
  (p.__status & 2) AS __status
from hss_cust12_product_image v
left join "hss_cust12_full_product" p on v.sku = p.sku

-- fixture postgresql-d5e9fba0bc83a0f69be3
SELECT string_agg(DISTINCT i.__id::text, ',') as hss_item_stock_ids
FROM __hss_shopify_sales_order_line_items v
LEFT JOIN __hss_ms_bc_item_stock i ON i.item_no = v.sku
WHERE v.order_id = COALESCE(@order_id, '')

-- fixture postgresql-d633912bb6cf0d209b5f
SELECT '1' AS is_listed_customer
FROM __hss_ms_bc_customers cu
JOIN __hss_reference_company_invoice_statistics_groups g
      ON upper(trim(g.statistics_group)) = upper(trim(cu.statisticsgroup))
      AND g.__status & 2 = 0
WHERE cu.customer_no = @bill_to_customer_no::text
LIMIT 1

-- fixture postgresql-d63fbcb9b1abf620885d
WITH
-- fixture
filtered_invoices AS (
    SELECT
        __id,
        __source_id,
        invoice
    FROM "__hss_tiremaster_completed_invoices"
    WHERE __id = @__id
),
filtered_invoice_lines AS (
    SELECT
        __source_id,
        qty,
        amount,
        invno,
        cat
    FROM "__hss_tiremaster_completed_invoice_line_items"
    WHERE __source_id = @__source_id
),

-- fixture
kit_items AS (
    SELECT
        tmli.invno AS source_sku,
        COALESCE(ski.quantity::numeric, 1) AS kit_quantity,
        'fixture' AS item_type,
        sp.id AS product_id,
        sp.sku AS product_sku,
        sp.__status
    FROM filtered_invoice_lines tmli
    INNER JOIN "__hss_skulabs_kits" slk ON UPPER(tmli.invno) = UPPER(slk.listing_sku)
    LEFT JOIN "__hss_skulabs_kit_items" ski ON ski.kit_id = slk._id
    LEFT JOIN "__hss_skulabs_products" sp ON sp.id = ski.item_id
),

-- fixture
listing_items AS (
    SELECT
        tmli.invno AS source_sku,
        1::numeric AS kit_quantity,
        'fixture' AS item_type,
        sp.id AS product_id,
        sp.sku AS product_sku,
        sp.__status
    FROM filtered_invoice_lines tmli
    INNER JOIN "__hss_skulabs_listings" sll ON UPPER(tmli.invno) = UPPER(sll.sku)
    LEFT JOIN "__hss_skulabs_product_listings" spl ON spl.item_id = sll.id
    LEFT JOIN "__hss_skulabs_products" sp ON sp.id = spl.product_id
),

-- fixture
direct_sku_items AS (
    SELECT
        tmli.invno AS source_sku,
        1::numeric AS kit_quantity,
        'fixture' AS item_type,
        sp.id AS product_id,
        sp.sku AS product_sku,
        sp.__status
    FROM filtered_invoice_lines tmli
    LEFT JOIN "__hss_skulabs_products" sp ON UPPER(sp.sku) = UPPER(tmli.invno)
),

-- fixture
skulabs_items AS (
    SELECT * FROM kit_items
    UNION ALL
    SELECT * FROM listing_items
    UNION ALL
    SELECT * FROM direct_sku_items
),

-- fixture
deduped_items AS (
    SELECT *
    FROM (
        SELECT
            source_sku,
            kit_quantity,
            item_type,
            product_id,
            product_sku,
            __status,
            ROW_NUMBER() OVER (
                PARTITION BY source_sku
                ORDER BY
                    CASE item_type WHEN 'fixture' THEN 1 ELSE 2 END,
                    product_id NULLS LAST
            ) AS rn
        FROM skulabs_items
    ) ranked
    WHERE rn = 1
),

-- fixture
final_result AS (
    SELECT
        tmi.invoice,
        tmli.qty::numeric / si.kit_quantity AS quantity,
        tmli.amount AS total_amount,
        tmli.invno,
        ics.cat AS category_ignored,
        CASE
            WHEN ics.cat IS NULL AND (si.__status & 2) = 0 THEN si.product_id
        END AS item_id,
        CASE
            WHEN ics.cat IS NULL AND (si.__status & 2) = 0 THEN si.product_sku
        END AS item_sku,
        si.item_type AS type
    FROM filtered_invoices tmi
    JOIN filtered_invoice_lines tmli ON tmi.__source_id = tmli.__source_id
    LEFT JOIN deduped_items si ON tmli.invno = si.source_sku
    LEFT JOIN "__schema_ignore_categories" ics ON tmli.cat = ics.cat
)

-- fixture
SELECT * FROM final_result;

-- fixture postgresql-d68b5cbab65dedefccd3
SELECT 
  c.customer_id                    AS customer_id
FROM __hss_magento_order v
LEFT JOIN __hss_magento_customer i
  ON v.customer_id = i.customer_id
LEFT JOIN __hss_acumatica_customer c
  ON i.company_id = c.__destination_id
where v.__id = @__id

-- fixture postgresql-d6d4162ae1ff4877e157
SELECT
  m.netsuite_item_attribute,
  m.attribute_type,
  m.magento_product_attribute,
  m.excluded_matrix_type
FROM "__hss__mapping_product_attributes" m
WHERE
  m.magento_product_attribute IS NOT NULL
  AND (lower(m.attribute_type) = 'fixture' OR m.attribute_type IS NULL)
  AND (m.__status & 2) = 0

-- fixture postgresql-d6d45ddb7a73021eed0b
SELECT so.order_id       AS order_id,
      so.order_number   AS order_number,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN
                so.email NOT IN (SELECT DISTINCT email FROM __hss_bc_customers)
                  AND so.company_admin_graph_id IN (SELECT DISTINCT __destination_id
                                                    FROM __hss_bizcentral_shopify_companies_mapping
                                                    WHERE __destination_id IS NOT NULL
                                                      AND __destination_id != __source_id)
                  OR
                so.company_admin_graph_id NOT IN (SELECT DISTINCT __destination_id
                                                  FROM __hss_bizcentral_shopify_companies_mapping
                                                  WHERE __destination_id IS NOT NULL
                                                    AND __destination_id != __source_id)
                THEN 'fixture' END,
            CASE
              WHEN so.__pushed_notes LIKE 'fixture' THEN 'fixture' END,
            CASE
              WHEN so.__pushed_notes LIKE 'fixture'
                THEN 'fixture' END,
            CASE
              WHEN so.__pushed_notes NOT LIKE 'fixture' AND
                    so.__pushed_notes NOT LIKE 'fixture'
                THEN CONCAT('fixture', so.__pushed_notes) END ],
          CONCAT(CHR(13), CHR(10))
      )                 AS issues,
      so.__pushed_notes AS sync_message,
      so.created_at,
      so.updated_at
FROM __hss_shopify_maileg_sales_orders so
WHERE (
  (@created_at IS NULL AND @updated_at IS NULL)
    OR so.created_at > @created_at
    OR (so.created_at = @created_at AND so.updated_at > @updated_at)
    OR (so.created_at = @created_at AND so.updated_at = @updated_at AND so.order_number > @order_number)
  )
  AND LENGTH(so.__pushed_notes) > 0
  AND so.__pushed_notes != 'fixture'
LIMIT @__limit;

-- fixture postgresql-d6d9cd041995185a8621
SELECT c.seq::text AS customer_seq,
       v.id as profile_id,
       LOWER(TRIM(c.customer_email)) AS customer_email,
       c.customer_display_name
FROM (
  SELECT ct.customer_email,
         ct.customer_display_name,
         ROW_NUMBER() OVER (
            ORDER BY NULLIF(TRIM(ct.customer_created_at), '')::timestamptz ASC NULLS LAST,
                     ct.customer_id ASC
         ) - 1 AS seq
  FROM "**FixtureVariable1**" ct
  WHERE ct.__status & 2 = 0
  AND ct.company_external_id = COALESCE(
            NULLIF(NULLIF(TRIM(@bill_to_customer_no::text), ''), TRIM(@customer_no::text)),
            TRIM(@customer_no::text))
) c
LEFT JOIN "**FixtureVariable2**" v
ON LOWER(TRIM(v.email)) = LOWER(TRIM(c.customer_email))
AND v.__status & 2 = 0
ORDER BY c.seq

-- fixture postgresql-d708a8021888a9775825
select coalesce(nullif(max(value), ''), '{{ fixture_value }}') as page_size
from __hss_profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';
select coalesce(nullif(max(value), ''), '1') as look_back_period
from __hss_profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-d73f33e84a81b4342112
SELECT cla.__id       AS __from_id,
      com.__id        AS __id,
      CASE
        WHEN com.__destination_id LIKE 'fixture'
          THEN com.__id
        END        AS __destination_id
FROM __hss_hexasync_shopify_catalog_location_assignment cla
      LEFT JOIN __hss_hexasync_shopify_companies com
                ON cla.company_no = com.company_no

-- fixture postgresql-d7a28de2c60b904df100
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.item_no

-- fixture postgresql-d7c83e89f36de11036b7
select value as tax_category
from __hss__profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-d81b1140fcc7f7f3b1ff
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-d8477e3645466a363517
-- fixture
-- fixture
-- fixture
-- fixture
SELECT t.__id              AS __from_id,
      CASE WHEN o.source_name = 'fixture' THEN o.__id ELSE c.__id END AS __id,
      CASE
        WHEN o.source_name = 'fixture' THEN o.__id
        WHEN c.__destination_id IS NOT NULL AND c.__destination_id != '{}'
          THEN c.__id END AS __destination_id
FROM **FixtureVariable1** t
      LEFT JOIN **FixtureVariable2** o
                ON o.order_id = t.order_id
      -- fixture
      -- fixture
      LEFT JOIN LATERAL (
        SELECT cc.__id, cc.__destination_id
        FROM **FixtureVariable3** cc
        WHERE cc.customer_id = o.customer_id
        ORDER BY (cc.__destination_id IS NOT NULL AND cc.__destination_id != '{}') DESC NULLS LAST,
                 -- fixture
                 -- fixture
                 NULLIF(cc.updated_at, '')::timestamptz DESC NULLS LAST,
                 cc.__updated_at DESC NULLS LAST, -- fixture
                 cc.__id
        LIMIT 1
      ) c ON TRUE

-- fixture postgresql-d84bdd160dd7eceb8fd9
SELECT psp.sales_code                 AS bc_sales_code,
       COALESCE(psp.unit_price, '1')  AS price_amount
FROM "**FixtureVariable1**" psp
WHERE psp.item_no = @item_no

-- fixture postgresql-d858b8a75d961012814e
select to_char(p.created_at::timestamptz - INTERVAL 'fixture', 'fixture') as created_at
from __hss_magento_transaction p
order by p.created_at desc
limit 1;

-- fixture postgresql-d866243809dc4aaf412f
SELECT record_date FROM "__hss_syteline_shipments" hss ORDER BY record_date DESC LIMIT 1

-- fixture postgresql-d87a541322fb71647e1c
SELECT (NOT EXISTS(SELECT 1 FROM **FixtureVariable1**))::varchar AS is_full_pull

-- fixture postgresql-d889d41e65afbad3c9b5
SELECT 
  s.id,
  array_to_string(array_remove(array[
    CASE
      WHEN c.__destination_id IS NULL THEN 'fixture' || s.customer_email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM "__hss_magento_salesorder" s 
LEFT JOIN "__hss_magento_customer" c ON s.customer_id = c.id AND lower(s.customer_email) = lower(c.email)
WHERE  s.__id = @hss_id::uuid

-- fixture postgresql-d8b22037455c4bf31597
select created_at, updated_at
from __hsr_credit_memo_existence
order by created_at desc, updated_at desc
limit 1

-- fixture postgresql-d8c31991e2dbea4a28f6
SELECT t.__id                                             AS __from_id,
      t.__id,
      CASE WHEN p.product_id IS NOT NULL THEN b.__id END AS __destination_id
FROM __hss_shp_product_translations t
      LEFT JOIN __hss_bc_product b ON t.sku = b.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.sku
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) AS p ON t.sku = p.sku

-- fixture postgresql-d8cb9997e8db684dcf08
-- fixture
WITH matched_items AS (
  SELECT
    l.order_id,
    l.order_name,

    -- fixture
    COALESCE(i.inventory_id, 'fixture') AS item_sku,

    l.line_item_sku,
    l.line_item_quantity,
    i.qty_available,  -- fixture
    p.stk_item

  FROM **FixtureVariable1** l

  -- fixture
  LEFT JOIN **FixtureVariable2** p
    ON lower(p.inventory_id) = lower(l.line_item_sku)

  -- fixture
  LEFT JOIN **FixtureVariable3** i
    ON UPPER(i.inventory_id) = UPPER(l.line_item_sku)
    AND i.__status & 2 = 0
)

-- fixture
-- fixture
SELECT
  v.order_name,

  -- fixture
  EXISTS (
    SELECT 1
    FROM matched_items m
    WHERE m.order_id = v.order_id
      AND m.stk_item IS DISTINCT FROM 'fixture'
      AND m.line_item_quantity::NUMERIC > COALESCE(m.qty_available::NUMERIC, 0)
  ) AS is_hold

FROM **FixtureVariable4** v
WHERE v.__id = @__id

-- fixture postgresql-d8cc5084c3ef8b5190ba
select n.id as netsuite_inventory_item_id,
    n.itemid as inventory_item_sku,
    n.displayname,
    n.fullname,
    n.created_at,
    n.itemtype
from "__hss_netsuite_item" n
left join "__hss_magento_product" m on  n.itemid = m.sku
where m.sku is null

-- fixture postgresql-d8ff4c2f61eb077e7d0f
UPDATE "__hss_ms_bc_item_stock"
SET __status = __status | 1
WHERE __id IN (SELECT unnest(string_to_array(@hss_item_stock_ids, ','))::uuid)
RETURNING __id;

-- fixture postgresql-d9808feac2dc93c6a2b2
SELECT s.__id                                       AS __from_id,
      s.__id,
      CASE WHEN p.__id IS NOT NULL THEN b.__id END AS __destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN __hss_bc_product b
                ON s.sku = b.item_no
      LEFT JOIN (SELECT p.__id,
                        v.sku
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v
                                  ON p.id = v.product_id
                  WHERE (p.__status & 2) = 0) p
                ON p.sku = s.sku

-- fixture postgresql-da3b77e36965bf8ca32d
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN length(s.po_number) > 25 THEN 'fixture' || s.po_number || 'fixture' || length(s.po_number) || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_po_number_too_long
FROM **FixtureVariable1** s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-da8c3d4d542ef53f36fd
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN s.email IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.email !~* 'fixture' THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM __hss_shopify_sales_order s
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-dae786b1f1ae4e102310
select
    coalesce(sum(n), 0) as total,
    string_agg(order_type || ' ' || n, ', ' order by n desc) as by_order_type
from (
    select t.order_type, count(1) as n
    from **FixtureVariable1** s
    join **FixtureVariable2** o
        on o.order_id = s.order_id
    join **FixtureVariable3** t
        on t.order_nbr = o.__destination_id
    where (s.__status & 2) = 0
      and (t.__status & 2) = 0
      and lower(t.status) = 'fixture'
    group by t.order_type
) x;

-- fixture postgresql-db322932ff9b6c1195b2
select  'fixture' || o.consigneecountry || 'fixture' || t.isocountrycode || 'fixture' as error_message_unavailable_shiphawk_country
from "__hss_indmar_shipment_not_synced_notification"  o 
left join __hss_syteline_countries t on LOWER(o.consigneecountry) = LOWER(t.country)
where
    not exists (
        select 1
        from __hss_shiphawk_countries s
        where s.sh_country_code = t.isocountrycode
    )
  and o.__id = @__id

-- fixture postgresql-db5a84fbdd46505e490c
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN p.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_fixed_price_mapping s
      LEFT JOIN __hss_bc_product b ON b.item_no = s.sku
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-db79d22fca8ac000e1c8
SELECT 
  s.netsuite_price_level_id,
  s.netsuite_price_level_name 
FROM "__hss_magento_company"  c
join "__hss_schema_customer_group_price_level" s on c.customer_group_id = s.magento_customer_group_id 
where c.__id = @__id

-- fixture postgresql-dba8cbf0166cc784001a
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_number, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(s.shipping_address_address1, '') || 'fixture' || COALESCE(s.shipping_address_address2, '') || 'fixture' || COALESCE(s.shipping_address_city, '') || 'fixture' || COALESCE(s.shipping_address_zip, '') || 'fixture' || COALESCE(s.shipping_address_province, '') || 'fixture' || COALESCE(s.shipping_address_country, '') || 'fixture' || COALESCE(s.shipping_address_company, '') || 'fixture' || COALESCE(s.shipping_address_phone, '') || 'fixture' || COALESCE(s.shipping_address_country_code, '') || 'fixture' || COALESCE(s.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.financial_status, '') || 'fixture' || COALESCE(s.fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture',
    'fixture' || E'fixture'  || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.line_item_sku, '') || 'fixture' || COALESCE(li.line_item_price, '') || 'fixture' || COALESCE(li.line_item_quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** li ON s.order_id = li.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND s.__created_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    -- fixture
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-dbb761f833f90285e08e
SELECT spm.shopify_payment_method,
      spm.acumatica_payment_method,
      spm.acumatica_cash_account
FROM schema_order_payment_mapping spm

-- fixture postgresql-dc402454ea0a1467a351
SELECT
    'fixture' ||
    COALESCE(
        string_agg(
            format(
                'fixture',
                COALESCE(v.item_id::text, ''),
                COALESCE(v.item_sku, ''),
                COALESCE(v.item_price::text, ''),
                COALESCE(v.item_qty_ordered::text, '')
            ),
            'fixture'
            ORDER BY v.item_id
        ),
        ''
    ) AS order_line_items_details
FROM **FixtureVariable1** v
WHERE v.order_id = @order_id;

-- fixture postgresql-dc713f3144e828d9a4d5
SELECT s.__id AS __from_id,
      s.__id,
      CASE WHEN b.__destination_id = '{}' OR b.__destination_id IS NULL THEN s.__id::text ELSE b.__destination_id END AS __destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN (SELECT sku,
                        COALESCE(MIN(CASE
                                        WHEN __destination_id = __source_id THEN NULL
                                        ELSE __destination_id
                          END), '{}') AS __destination_id
                  FROM __hss_bizcentral_shopify_product_coli_quantity_mapping
                  WHERE __is_valid = '1'
                  GROUP BY sku) b
                ON s.sku = b.sku

-- fixture postgresql-dcb992499417812bceeb
SELECT s.inventory_id                                      AS sku,
      CASE WHEN UPPER(s.item_status) = 'fixture' THEN 0 
            ELSE s.qty_on_hand::numeric::int END          AS quantity,
      'fixture' || w.shopify_warehouse_id AS location_id
FROM __hss_acumatica_product_stock s
      LEFT JOIN schema_warehouse_mapping w ON s.warehouse = w.acumatica_warehouse_code
      LEFT JOIN __hss_acu_stock_items p ON s.inventory_id = p.inventory_id
WHERE s.__id = @__id

-- fixture postgresql-dceedb04880c783f386e
SELECT r.item_no
FROM "__hss_reference_order_sync_ignored_line_items" r
WHERE r.__status & 2 = 0

-- fixture postgresql-dd030a7240225ad4b677
SELECT *
FROM ((SELECT TO_CHAR(TO_TIMESTAMP(p.posting_date, 'fixture') - INTERVAL 'fixture', 'fixture') AS updated_from,
              TO_CHAR(CURRENT_DATE, 'fixture')                                                AS updated_to
      FROM __hss_bc_invoices p
      ORDER BY TO_TIMESTAMP(p.posting_date, 'fixture') DESC
      LIMIT 1)
      UNION
      SELECT 'fixture'                        AS updated_from,
            TO_CHAR(CURRENT_DATE, 'fixture') AS updated_to) AS res
ORDER BY res.updated_from DESC
LIMIT 1

-- fixture postgresql-dd0af39d0ac697a8e6f9
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 7) AS window_start_hour_utc;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 4) AS window_length_hours;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 10000) AS page_size;

-- fixture postgresql-dd82343d7226f0bd4609
SELECT c.admin_id AS owner_id
FROM __hss_hexasync_shopify_customer_metafields v
      LEFT JOIN __hss_spf_customers c
            ON c.email = v.email
WHERE v.__id = @__id

-- fixture postgresql-de1f33e697fa1773f1d1
SELECT '1' AS is_listed_customer
FROM **FixtureVariable1** cu
JOIN **FixtureVariable2** g
      ON upper(trim(g.statistics_group)) = upper(trim(cu.statisticsgroup))
      AND g.__status & 2 = 0
WHERE cu.customer_no = @bill_to_customer_no::text
LIMIT 1

-- fixture postgresql-de457e7800717c53bf7c
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN p.__id END AS __destination_id
FROM __hss_bc_product_metafields s
      LEFT JOIN __hss_bc_product b ON b.item_no = s.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.item_no

-- fixture postgresql-de58df0b4e309bc076d7
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_df_ar_invoices" s
left join "__hss_dataforma_customers" cu
  on trim(cu.id) = trim(s.to_customer_id)
  and trim(cu.root_id) <> '1'
left join "__hss_dataforma_offices" o
  on lower(trim(cu.root_root)) = 'fixture'
  and trim(o.id) = trim(cu.root_id)
left join "__hss_dataforma_contacts" ct
  on lower(trim(cu.root_root)) = 'fixture'
  and trim(ct.id) = trim(cu.root_id)
left join "__hss_dataforma_companies" t
  on trim(t.id) = nullif(trim(coalesce(o.company_id, ct.company_id)), '1')

-- fixture postgresql-de6b2905852d5698f1d9
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_spf_acu_refunded_sales_order_details" s
left join "__hss_spf_refunded_sales_order_shipping_lines" t on t.order_id = s.order_id

-- fixture postgresql-de7e80064bb8906516f7
select to_char(p.last_modified::timestamptz - INTERVAL '{{ fixture_value }}', 'fixture') as updated_at
from __hss_acu_stock_items p
order by p.last_modified::timestamptz desc
limit 1;

-- fixture postgresql-de7f8bd1826f86d88342
SELECT assignee AS trello_mentions
FROM __hss_reference_audit_notification_assignees
WHERE task_id = '10000000-0000-0000-0000-100000000000'
  AND __status & 2 = 0
LIMIT 1

-- fixture postgresql-dec640c8c75474b9313c
SELECT c.customer_bc_no                                AS customer_no,
      COALESCE(c.bill_to_customer_no, c.customer_bc_no) AS company_no,
      LOWER(c.email)                                    AS email,
      CASE
        WHEN c.bill_to_customer_no IS NOT NULL AND c.bill_to_customer_no != c.customer_bc_no
          THEN CONCAT('fixture', c.customer_bc_no)
        ELSE CONCAT('fixture', c.customer_bc_no)
        END                                             AS code,
      c.active
FROM __hss_bc_customers c
WHERE c.customer_bc_no = @customer_bc_no

-- fixture postgresql-df1b731d480cc92f7c7c
SELECT c.email,
      c.default_address_name AS customer_name,
      CASE 
        WHEN sc.magento_customer_id IS NOT NULL AND sc.magento_customer_id NOT LIKE 'fixture' 
        THEN sc.magento_customer_id
          ELSE ''
      END AS magento_customer_id,
      COALESCE(
          (COALESCE(c.shipping_address_zip, c.default_address_zip, '1') ~ v1.postal_code_validation_regexp AND
            COALESCE(c.billing_address_zip, c.default_address_zip, '1') ~ v2.postal_code_validation_regexp)::text,
          'fixture'
      ) AS is_valid_postcode
FROM __hss_shopify_sales_order_customers c
LEFT JOIN __hss_shopify_customers sc
      ON c.customer_id = sc.id
LEFT JOIN __hss_acumatica_country_validation v1
      ON COALESCE(c.shipping_address_country_code, c.default_address_country_code) = v1.country_id
LEFT JOIN __hss_acumatica_country_validation v2
      ON COALESCE(c.billing_address_country_code, c.default_address_country_code) = v2.country_id
WHERE c.__id = @__id

-- fixture postgresql-df51d9f871097ad85644
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-df6cde3b9b36e6169746
select 
  s.__id as __from_id,
  si.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.id
left join "**FixtureVariable3**" si on upper(si.inventory_id) = upper(t.sku) and lower(si.item_status) = 'fixture'

-- fixture postgresql-df771fa9de2f8955baa7
SELECT s.__id AS __from_id,
      s.__id,
      CASE
        WHEN b.__destination_id = '{}' OR b.__destination_id IS NULL THEN s.__id::text
        ELSE b.__destination_id
        END  AS __destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN (SELECT sku,
                        COALESCE(MIN(CASE
                                        WHEN __destination_id = __source_id THEN NULL
                                        ELSE __destination_id
                          END), '{}') AS __destination_id
                  FROM __hss_bizcentral_shopify_product_shipping_info_mapping
                  WHERE __is_valid = '1'
                  GROUP BY sku) b
                ON s.sku = b.sku

-- fixture postgresql-df84479da87562d101f5
SELECT 
  m.connector
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** m ON v.entity_id = m.entity_id
where v.__id = @__id

-- fixture postgresql-df8a32fda7fb4aea5dc7
SELECT id,
      'fixture'      AS cadr_curr_code,
      cust_num,
      created_at AS fin_chg_date,
      amount     AS fin_chg_amt,
      '1'     AS ar_acct,
      '1'     AS fin_acct,
      '1'      AS fin_acct_unit1
FROM __hss_magento_ar_finance_charges
WHERE CAST(id AS int) > {{ fixture_value }}
ORDER BY CAST(id AS int)
LIMIT 1000

-- fixture postgresql-dfcb1ab5ddb40ae108d5
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 7) AS window_start_hour_utc;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 4) AS window_length_hours;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 1) AS look_back_days;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM __hss__profile_settings WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 5000) AS page_size;

-- fixture postgresql-dfecbef99a56c093d0b4
select to_char(p.date::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_sales_invoices p
order by p.date desc
limit 1;

-- fixture postgresql-e0467cc28df222db46aa
select to_char(to_timestamp(p.company_updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_spf_retailer_applicants p
order by to_timestamp(p.company_updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-e080be26edeb0b873cf8
SELECT
    s.item_no                               AS item_no,
    s.available_inventory_on_location       AS available_inventory,
    i.quantity                              AS shopify_quantity,
    s.description                           AS description
FROM __hss_ms_bc_item_stock s
INNER JOIN schema_warehouse_mapping w
    ON (
         s.inventory_location_code = w.bc_inventory_location_code
         OR (s.inventory_location_code IS NULL AND w.bc_inventory_location_code = 'fixture')
       )
INNER JOIN __hss_spf_inventory_items i
    ON s.item_no = i.sku
    AND i.location_id = w.shopify_location_id
    AND lower(i.quantity_name) = 'fixture'
    AND (i.__status & 2) = 0
WHERE abs(s.available_inventory_on_location::numeric - i.quantity::numeric) > '{{ fixture_value }}'::numeric
  AND s.item_no > '{{ fixture_value }}'
  AND (s.__status & 7) = 0
ORDER BY s.item_no
LIMIT '{{ fixture_value }}'::int

-- fixture postgresql-e08609a2a27a626f429d
SELECT (SELECT s.value
        FROM **FixtureVariable1** s
        WHERE UPPER(s.area) = 'fixture'
          AND UPPER(s.key) = 'fixture'
        LIMIT 1) AS colli_measurement_code,
       (SELECT s.value
        FROM **FixtureVariable1** s
        WHERE UPPER(s.area) = 'fixture'
          AND UPPER(s.key) = 'fixture'
        LIMIT 1) AS uk_sales_code

-- fixture postgresql-e0893600ba70743442e5
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
SELECT
  MD5(CONCAT_WS('|',
    p.customer, p.payment_ref, COALESCE(p.cury_id, ''), p.payment_amount,
    COALESCE(p.payment_date, ''), COALESCE(p.adj_fin_period_id, ''),
    COALESCE(p.doc_desc, '')
  )) AS group_key,
  p.customer,
  p.payment_ref,
  COALESCE(p.cury_id, '') AS cury_id,
  p.payment_amount,
  COALESCE(p.payment_date, '') AS payment_date,
  COALESCE(p.adj_fin_period_id, '') AS adj_fin_period_id,
  COALESCE(p.doc_desc, '') AS doc_desc,
  CAST(COUNT(*) AS VARCHAR) AS duplicate_count,
  STRING_AGG(p.reference_nbr, ', ' ORDER BY p.reference_nbr) AS ref_nbr_list,
  CAST(MIN(NULLIF(p.created_date_time, '')::TIMESTAMP) AS VARCHAR) AS first_created_time,
  CAST(MAX(NULLIF(p.created_date_time, '')::TIMESTAMP) AS VARCHAR) AS last_created_time
FROM "__hss_acumatica_ar_payment" p
WHERE UPPER(COALESCE(p.type, '')) IN ('fixture', 'fixture')
  AND UPPER(COALESCE(p.status, '')) <> 'fixture'
  AND NULLIF(p.payment_ref, '') IS NOT NULL
  AND NULLIF(p.created_date_time, '') IS NOT NULL
GROUP BY
  p.customer,
  p.payment_ref,
  COALESCE(p.cury_id, ''),
  p.payment_amount,
  COALESCE(p.payment_date, ''),
  COALESCE(p.adj_fin_period_id, ''),
  COALESCE(p.doc_desc, '')
HAVING COUNT(*) > 1
   AND EXTRACT(EPOCH FROM (
         MAX(NULLIF(p.created_date_time, '')::TIMESTAMP)
       - MIN(NULLIF(p.created_date_time, '')::TIMESTAMP)
       )) <= 300

-- fixture postgresql-e09747e97cdfeb4c5ede
SELECT c.customer_bc_no                                              AS customer_no,
      COALESCE(c.bill_to_customer_no, c.customer_bc_no)             AS company_no,
      c.name                                                        AS first_name,
      ''                                                            AS last_name,
      LOWER(c.email)                                                AS email,
      CONCAT(billing_address.address, billing_address.address2)     AS billing_address,
      billing_address.city                                          AS billing_city,
      billing_address.county                                        AS billing_providence,
      billing_address.zip_code                                      AS billing_zip,
      billing_address.country                                       AS billing_country,
      CONCAT(shippping_address.address, shippping_address.address2) AS shipping_address,
      shippping_address.city                                        AS shipping_city,
      shippping_address.county                                      AS shipping_providence,
      shippping_address.zip_code                                    AS shipping_zip,
      shippping_address.country                                     AS shippping_country,
      CONCAT('fixture', ARRAY_TO_STRING(
          ARRAY [
            CASE WHEN c.active = '1' THEN 'fixture' END,
            CASE WHEN c.blocked = '1' THEN 'fixture' END
            ],
          ', '
                  ), 'fixture')                                           AS tags
FROM __hss_bc_customers c
      LEFT JOIN (SELECT * FROM __hss_bc_customer_addresses a WHERE a.code = 'fixture') billing_address
                ON c.customer_bc_no = billing_address.customer_no
      LEFT JOIN (SELECT * FROM __hss_bc_customer_addresses a WHERE a.code = 'fixture') AS shippping_address
                ON c.customer_bc_no = shippping_address.customer_no
WHERE c.customer_bc_no = @customer_bc_no

-- fixture postgresql-e0b402da76c7e4cc96f8
SELECT * FROM "**FixtureVariable1**" WHERE __is_enabled IS TRUE

-- fixture postgresql-e118ef7f4289646f9735
select
  s.__id as __from_id,
  t.__id,
  c.external_id as __destination_id
from "__hss_hexasync_shopify_company_invoices" s
left join "__hss_hexasync_shopify_companies" t
      on t.company_ext_id = s.company_ext_id
left join "__hss_spf_companies" c
      on c.external_id = s.company_ext_id
where t.__destination_id != '{}'
      and t.__destination_id != '{}'

-- fixture postgresql-e1358c717fc471b87505
SELECT 'fixture' || v.shopify_warehouse_id AS id
FROM __hss_reference_warehouse_mappings v
WHERE v.__status & (2|4) = 0 and v.warehouse_code != 'fixture'

-- fixture postgresql-e144c6ee5143dafda74a
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_dataforma_warranty_types" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-e157e70a3edfd69f6195
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN c.__id IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND (c.customer_bc_no IS NULL OR c.customer_bc_no = '') THEN 'fixture' || s.email || 'fixture' || c.customer_bc_no || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND sc.company_no IS NOT NULL AND (sc.company_name IS NULL OR sc.company_name = '') THEN 'fixture' || s.email || 'fixture' || sc.company_no || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND COALESCE(c.bill_to_customer_no, c.customer_bc_no) IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.email !~* 'fixture' THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.customer_phone !~* 'fixture' THEN 'fixture' || s.customer_phone || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_phone !~* 'fixture' THEN 'fixture' || s.billing_address_phone || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.shipping_address_phone !~* 'fixture' THEN 'fixture' || s.shipping_address_phone || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** c ON lower(s.email) = lower(c.email)
LEFT JOIN **FixtureVariable3** sc ON sc.company_no = COALESCE(c.bill_to_customer_no, c.customer_bc_no) 
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-e195ef5e1b984f42095d
(SELECT 1
 FROM "__hss_shopify_sales_order" o
 WHERE o.order_id = s.order_id
   AND NULLIF(o.cancelled_at, '') IS NOT NULL
   AND lower(COALESCE(o.fulfillment_status, 'fixture')) = 'fixture'
 LIMIT 1)

-- fixture postgresql-e1a0daf2f3e4b5c8e80b
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
SELECT
  r.customer_id,
  CAST(SUM(CASE
    WHEN UPPER(r.doc_type) IN ('fixture', 'fixture', 'fixture')
    THEN COALESCE(NULLIF(r.cury_doc_bal, ''), '1')::NUMERIC ELSE 0
  END) AS VARCHAR) AS total_pmt,
  CAST(SUM(CASE
    WHEN UPPER(r.doc_type) IN ('fixture', 'fixture')
    THEN COALESCE(NULLIF(r.cury_doc_bal, ''), '1')::NUMERIC ELSE 0
  END) AS VARCHAR) AS total_inv,
  CAST(SUM(CASE
    WHEN UPPER(r.doc_type) IN ('fixture', 'fixture', 'fixture') THEN 1 ELSE 0
  END) AS VARCHAR) AS pmt_doc_count,
  CAST(SUM(CASE
    WHEN UPPER(r.doc_type) IN ('fixture', 'fixture') THEN 1 ELSE 0
  END) AS VARCHAR) AS inv_doc_count
FROM "**FixtureVariable1**" r
WHERE NULLIF(r.customer_id, '') IS NOT NULL
  AND LOWER(COALESCE(NULLIF(r.released, ''), 'fixture')) IN ('fixture', '1')
  AND LOWER(COALESCE(NULLIF(r.open_doc, ''), 'fixture')) IN ('fixture', '1')
GROUP BY
  r.customer_id
HAVING SUM(CASE
  WHEN UPPER(r.doc_type) IN ('fixture', 'fixture', 'fixture')
  THEN COALESCE(NULLIF(r.cury_doc_bal, ''), '1')::NUMERIC ELSE 0
END) > 0

-- fixture postgresql-e275744cb14994b54ab2
UPDATE __hss_shopify_sales_order_customers AS soc
SET __destination_id = NULL
FROM (SELECT customer_id, magento_customer_id, email, created_by_id
        FROM __hss_acumatica_customer_gi
       WHERE __id::text = @customer_item_id) gi
WHERE COALESCE(soc.__destination_id, '') NOT IN ('', '{}')
  AND soc.__destination_id <> gi.customer_id
  AND soc.__status & 2 = 0
  AND gi.created_by_id = (SELECT value FROM __hss_profile_settings
        WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture' LIMIT 1)
  AND CASE WHEN COALESCE(gi.magento_customer_id, '1') NOT IN ('', '1')
           THEN COALESCE((SELECT CASE WHEN sc.magento_customer_id NOT LIKE 'fixture'
                                      THEN sc.magento_customer_id ELSE '' END
                            FROM __hss_shopify_customers sc
                           WHERE sc.id = soc.customer_id LIMIT 1), '') = gi.magento_customer_id
           ELSE COALESCE((SELECT sc.magento_customer_id
                            FROM __hss_shopify_customers sc
                           WHERE sc.id = soc.customer_id LIMIT 1), '') = ''
                AND LOWER(soc.email) = LOWER(gi.email) END
RETURNING soc.__id;

-- fixture postgresql-e291cfb524371fe428ac
SELECT
  v.df_warranty_type_id                        AS df_warranty_type_id,
  v.df_warranty_status_id                      AS df_warranty_status_id
FROM __hss_reference_warranty_type_status_mappings v
where v.acumatica_warranty_type = @df_warranty_type

-- fixture postgresql-e2d55780da92e1205d8a
select to_char(to_timestamp(p.system_modified_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_ms_bc_customers p
order by to_timestamp(p.system_modified_at, 'fixture') desc
limit 1;

-- fixture postgresql-e2ee65e39951c0a43fe5
SELECT MAX(CASE WHEN variant = 'fixture' THEN maileg_description END) AS title,
       MAX(CASE WHEN variant = 'fixture' THEN maileg_description END)  AS description
FROM **FixtureVariable1**
WHERE item_no = @item_no
  AND language_code = '**FixtureVariable2**'

-- fixture postgresql-e2f594e801b381f05f44
SELECT sc.id   AS publication_id,
       sc.name AS sales_channel_title
FROM "**FixtureVariable1**" sc
WHERE (sc.__status & (2|4)) = 0

-- fixture postgresql-e3233cba81a026ee6bdb
SELECT value AS limit
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sleep
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS look_back_period
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-e32d2d1c6b4a1c28c6d0
SELECT REPLACE(v.order_name, 'fixture', '') AS so_header_external_document_no
FROM __hss_shopify_sales_order_release v
where v.__id = @__id

-- fixture postgresql-e37d8bb6c341cb7e56c5
SELECT c.customer_bc_no,
      c.bill_to_customer_no,
      c.active,
      c.blocked,
      CASE WHEN c.bill_to_customer_no IS NOT NULL AND c.bill_to_customer_no != c.customer_bc_no 
        THEN t.customer_bc_no ELSE c.customer_bc_no END AS company_no,
      CASE WHEN c.bill_to_customer_no IS NOT NULL AND c.bill_to_customer_no != c.customer_bc_no 
        THEN t.name ELSE c.name END                     AS company_name
FROM __hss_bc_customers c
      LEFT JOIN __hss_bc_customers t ON COALESCE(c.bill_to_customer_no, c.customer_bc_no) = t.customer_bc_no
WHERE c.customer_bc_no = @customer_bc_no

-- fixture postgresql-e3c752c27df1ffb7b686
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN s.total_tax::numeric::float > 0.00 AND t.__id IS NULL 
        THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.total_tax::numeric::float = 0.00 AND t.__id IS NOT NULL 
        THEN 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_tax_lines
FROM **FixtureVariable1** s
FULL OUTER JOIN **FixtureVariable2** t ON t.order_id = s.order_id
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-e4111dd467f92ac27cec
SELECT created_at, updated_at
FROM __hsr_products_not_synced
ORDER BY TO_TIMESTAMP(created_at, 'fixture') DESC,
        TO_TIMESTAMP(updated_at, 'fixture') DESC
LIMIT 1

-- fixture postgresql-e41dd7f298882b943ee8
select to_char(p.last_modified_date_time::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from "__hss_acu_pm_addresses" p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-e41ec8fa982f6ef625ce
SELECT ssm.acumatica_order_type,
      ssm.shopify_shipping_code,
      ssm.acumatica_shipping_method
FROM **FixtureVariable1** ssm

-- fixture postgresql-e42f44dc33f72a5e90d5
SELECT created_at, updated_at
FROM __hsr_products_stock
ORDER BY TO_TIMESTAMP(created_at, 'fixture') DESC,
        TO_TIMESTAMP(updated_at, 'fixture') DESC
LIMIT 1

-- fixture postgresql-e44f2338f03f8d0f404c
SELECT
  v.sku,
  v.quantity::numeric             AS quantity,
  v.original_unit_price::numeric  AS unit_price,
  i.description,
  CASE WHEN i.__source_id IS NOT NULL
       THEN 'fixture' ELSE 'fixture' END AS __has_bc_item,
  CASE WHEN COALESCE(v.original_unit_price::numeric, 0) <= 0
       THEN 'fixture' ELSE 'fixture' END AS __has_zero_price
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" i
  ON v.sku = i.item_no
WHERE v.order_id = @order_id
  AND (v.__status & 2) = 0

-- fixture postgresql-e455b93eabe88978cfe5
SELECT MAX(CASE WHEN t.variant = 'fixture' THEN t.maileg_description END) AS title,
       MAX(CASE WHEN t.variant = 'fixture' THEN t.maileg_description END)  AS description
FROM **FixtureVariable1** t
      LEFT JOIN "**FixtureVariable2**" m
                ON t.language_code = m.language_code_3
                  AND LOWER(m.is_default_language) = 'fixture'
WHERE t.item_no = @item_no
  AND m.language_code_3 IS NOT NULL

-- fixture postgresql-e47c554cb6b44153e270
SELECT 
  a.__id AS __from_id,
  t.__id,
  s.id AS __destination_id
FROM "**FixtureVariable1**" a
LEFT JOIN "**FixtureVariable2**" c 
          ON a.company_ext_id = COALESCE(NULLIF(c.bill_to_customer_no, c.customer_no), c.customer_no)
LEFT JOIN "**FixtureVariable3**" t 
          ON c.customer_no = t.customer_no
LEFT JOIN "**FixtureVariable4**" s 
          ON t."__destination_id" = s.id
WHERE t."__is_valid" is true

-- fixture postgresql-e481018a235cc47da634
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

DROP TABLE IF EXISTS __hss_ms_bc_item_formatted_stock_tmp;
DROP TABLE IF EXISTS __hss_ms_bc_item_formatted_stock_queue;
DROP TABLE IF EXISTS __hss_ms_bc_item_formatted_stock_o;
DROP TABLE IF EXISTS __hss_ms_bc_item_formatted_stock_n;
DROP TABLE IF EXISTS __hss_ms_bc_item_formatted_stock;

COMMIT;

-- fixture
-- fixture
-- fixture

-- fixture postgresql-e48964b200490a286d70
SELECT CASE WHEN m.acumatica_warehouse_id LIKE 'fixture'
    THEN m.acumatica_warehouse_id
    ELSE 'fixture' || m.shopify_location_id
    END AS location_id
FROM **FixtureVariable1** m 
WHERE m.acumatica_warehouse_id = @warehouse_id

-- fixture postgresql-e4b3f735846bb9a5ce5e
SELECT 
  br.code   AS billing_state_code,
  sr.code   AS shipping_state_code
FROM __hss_mgt_netsuite_customer_addresses v
LEFT JOIN "__hss_magento_region" br ON v.billing_address_region = br.name
LEFT JOIN "__hss_magento_region" sr ON v.shipping_address_region = sr.name
WHERE v.__id = @__id

-- fixture postgresql-e4d5df39b9dbf8444fb6
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-e4d9f938967f504f22d0
SELECT 
  i.option_value                   AS ar_document_number
FROM __hss_magento_creditmemoitem v
LEFT JOIN __hss_magento_order_item i
  ON v.order_item_id = i.item_id
where v.__id = @__id

-- fixture postgresql-e4ea2f4ab0107314e846
SELECT COALESCE(shopify.product_sku, bc.product_sku)                as product_sku,
        ARRAY_TO_STRING(
            ARRAY [
              CASE
                WHEN ABS(CAST(shopify.shopify_stock AS int) -
                          CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0 THEN
                  CONCAT('fixture', ABS(CAST(shopify.shopify_stock AS int) -
                                                    CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int))) END
              ],
            CONCAT(CHR(13), CHR(10))
        )                                                            as discrepancies,
        CASE
          WHEN bc.bc_stock IS NULL THEN '1'
          ELSE SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) END as bc_stock,
        CASE
          WHEN shopify.shopify_stock IS NULL THEN '1'
          ELSE shopify.shopify_stock END                             as shopify_stock,
        shopify.last_updated                                         as shopify_last_updated,
        bc.last_updated                                              as bc_last_updated,
        shopify.created_at                                           as created_at,
        shopify.updated_at                                           as updated_at
  FROM (SELECT DISTINCT spv.sku                                                                 AS product_sku,
                        CASE
                          WHEN spv.inventory_quantity IS NULL THEN '1'
                          ELSE spv.inventory_quantity END                                       AS shopify_stock,
                        '1'                                                                     AS bc_stock,
                        TO_CHAR(TO_TIMESTAMP(spv.__updated_at / 1000), 'fixture') AS last_updated,
                        spv.created_at,
                        spv.updated_at
        FROM __hss_shopify_product_variants spv
        WHERE spv.sku IS NOT NULL) AS shopify
        FULL OUTER JOIN
      (SELECT DISTINCT bcps.item_no                                                             AS product_sku,
                        '1'                                                                      AS shopify_stock,
                        CASE
                          WHEN bcps.available_inventory IS NULL THEN '1'
                          ELSE bcps.available_inventory END                                       AS bc_stock,
                        TO_CHAR(TO_TIMESTAMP(bcps.__updated_at / 1000), 'fixture') AS last_updated
        FROM __hss_ms_bc_item_stock bcps
        WHERE bcps.item_no IS NOT NULL) AS bc
      ON shopify.product_sku = bc.product_sku
  WHERE (
      (@created_at IS NULL AND @updated_at IS NULL)
      OR shopify.created_at > @created_at
      OR (shopify.created_at = @created_at AND shopify.updated_at > @updated_at)
      OR (shopify.created_at = @created_at AND shopify.updated_at = @updated_at AND shopify.product_sku > @product_sku)
    )
    AND ABS(CAST(shopify.shopify_stock AS int) -
            CAST(SPLIT_PART(REPLACE(bc.bc_stock, '.', ''), ',', 1) AS int)) > 0
  ORDER BY shopify.created_at, shopify.updated_at, shopify.product_sku;

-- fixture postgresql-e5285bd5448337aa4f12
SELECT
  -- fixture
  CASE
    WHEN o.poster_fulfillment_id IS NULL THEN 'fixture'
    WHEN o.poster_fulfillment_id = @fulfillment_id THEN 'fixture'
    ELSE 'fixture'
  END AS is_invoice_poster,
  o.order_invoice_no
FROM (
  -- fixture
  SELECT
    (array_agg(f.fulfillment_id ORDER BY NULLIF(f.created_at, '')::timestamptz DESC NULLS LAST, f.fulfillment_id DESC)
      FILTER (WHERE COALESCE(f.__destination_id, '') = '' AND (f.__status & 6) = 0)
    )[1] AS poster_fulfillment_id,
    (array_agg(f.__destination_id ORDER BY NULLIF(f.created_at, '')::timestamptz DESC NULLS LAST)
      FILTER (WHERE COALESCE(f.__destination_id, '') NOT IN ('', 'fixture', '{}'))
    )[1] AS order_invoice_no
  FROM __hss_shopify_sales_order_fulfillment f
  WHERE f.order_id = @order_id
) o

-- fixture postgresql-e52a93228633d9b46364
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_hexasync_shopify_customer_company_assignment" s
left join "__hss_spf_customers" t on t.email = s.email

-- fixture postgresql-e544a0091976ffe966e8
select
  s.__id as __from_id,
  v.__id,
  v.__id as __destination_id
from "__hss_hs_spf_product_sales_channels" s
left join "__hss_shopify_product_variants" v on UPPER(s.main_sku) = UPPER(v.sku)
left join "__hss_shopify_product" p on p.id = v.product_id
where v.__status & 2 = 0 and p.__status & 2 = 0 and lower(p.status) = 'fixture'

-- fixture postgresql-e557a8befbcc4e0e7783
SELECT value AS limit
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-e56b9d4f5f1db4bd0478
SELECT spm.acumatica_payment_method AS payment_method,
       spm.acumatica_cash_account   AS cash_account,
       spm.acumatica_payment_type   AS payment_type
FROM __hss_shopify_sales_order_transactions t
      LEFT JOIN schema_order_payment_mapping spm
                ON t.gateway = spm.shopify_payment_method
                AND lower(t.kind) = lower(spm.shopify_payment_kind)
WHERE t.__id = @__id

-- fixture postgresql-e56cba7f7ac8e159bc08
SELECT 
  v.item_no                                                             AS sku,
  v.available_inventory_on_location::numeric                            AS quantity,
  w.shopify_location_id                                                 AS location_id
FROM __hss_ms_bc_item_stock v
LEFT JOIN schema_warehouse_mapping w 
      ON COALESCE(v.inventory_location_code, 'fixture') = w.bc_inventory_location_code
where v.__id = @__id

-- fixture postgresql-e598b5c1f57501cddb0a
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS invoice_page_size
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS default_from_date
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-e5b59368720ae3a6a4f6
select 
  s.__id as __from_id,
  t.__id,
  case when t.__destination_id != '{}' then t.__destination_id end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = s.sku

-- fixture postgresql-e5d3b68877f635665648
SELECT so.order_id       as order_id,
      so.order_name     as order_name,
      so.__pushed_notes as message,
      so.created_at     as created_at,
      so.updated_at     as updated_at
FROM __hss_shopify_sales_order so
WHERE (
    (@created_at IS NULL AND @updated_at IS NULL)
    OR so.created_at > @created_at
    OR (so.created_at = @created_at AND so.updated_at > @updated_at)
    OR (so.created_at = @created_at AND so.updated_at = @updated_at AND so.order_id > @order_id)
  )
  AND LENGTH(so.__pushed_notes) > 0
limit @__limit;

-- fixture postgresql-e5d98741a2c68c684f6e
SELECT s.__id                                                                             AS __from_id,
      t.__id,
      CASE WHEN i.fulfillment_order_line_item_id IS NOT NULL THEN i.__id END AS __destination_id
FROM __hss_acumatica_shipment s
      LEFT JOIN __hss_shopify_sales_order t ON t.order_name = s.order_nbr
      LEFT JOIN __hss_shopify_sales_order_fulfillment_line_items i ON t.order_id = i.order_id AND i.status = 'fixture'

-- fixture postgresql-e5ff48c9ac0b4a663726
select sum(cast(netprice as decimal ))
from "__hss_syteline_customer_order_lines" hscol 
where hscol .sku in (select sku from "__hss_syteline_shipment_line_items" hssli  where hscol .sku = hssli.sku )
and hscol.customerorderid  = '{{ fixture_value }}'

-- fixture postgresql-e6120d14d635a9f3c85f
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" o on o.order_id = s.order_id
left join "**FixtureVariable3**" t on t.order_nbr = o.__destination_id
where lower(t.status) = 'fixture'

-- fixture postgresql-e63278163205407f6255
SELECT *
FROM __hss_reference_customer_custom_properties_mappings v
WHERE v.__status & 2 = 0

-- fixture postgresql-e656665f381cee5b776a
select to_char(to_timestamp(p.__updated_at / 1000.0) - interval '{{ fixture_value }}','fixture') as updated_at
from "__hss_dataforma_offices" p
order by p.__updated_at desc
limit 1;

-- fixture postgresql-e68f0678a1cc2bf3ebe0
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 7) AS window_start_hour_utc;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 4) AS window_length_hours;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 1) AS look_back_days;
SELECT COALESCE((SELECT NULLIF(MAX(value), '')::int FROM **FixtureVariable1** WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture'), 5000) AS page_size;

-- fixture postgresql-e6a3bf36263000a89bce
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.external_id = s.company_ext_id

-- fixture postgresql-e6d3f02cbd185ccce072
select c.category as netsuite_customer_category_id, s.netsuite_customer_category_name 
from "**FixtureVariable1**" o
left join "**FixtureVariable2**" c on o.customer_email= c.email 
left join "**FixtureVariable3**" s on c.category = s.netsuite_customer_category_id 
where o.__id = @__id

-- fixture postgresql-e6f94ce4537865ce0cb3
SELECT sp.*, m.shopify_metafield_key
FROM **FixtureVariable1** sp
LEFT JOIN **FixtureVariable2** m
  ON sp.sales_code = m.bc_sales_code
WHERE sp.item_no = @item_no

-- fixture postgresql-e6fdf3cb89c577e840cf
SELECT so.__id                  AS __from_id,
      so.__id,
      tm.maileg_tax_state_code AS __destination_id,
      tm.maileg_tax_sku,
      tm.maileg_tax_state,
      tm.maileg_tax_state_code
FROM __hss_shopify_maileg_sales_orders so
      LEFT JOIN taxes_mapping tm
                ON tm.maileg_tax_state_code =
                    COALESCE(so.shipping_address_province_code, so.billing_address_province_code)

-- fixture postgresql-e706f0256c8024a9ca37
SELECT v.inventory_id                                      AS sku,
      CASE WHEN UPPER(v.item_status) = 'fixture' THEN 0 
            ELSE v.qty_available::numeric::int END        AS quantity,
      'fixture' || w.shopify_warehouse_id AS location_id
FROM **FixtureVariable1** v
      LEFT JOIN **FixtureVariable2** w ON v.warehouse = w.acumatica_warehouse_code
      LEFT JOIN **FixtureVariable3** p ON v.inventory_id = p.inventory_id
where v.__id = @__id

-- fixture postgresql-e70d3640c734aab77a85
select p.record_date
from __hss_syteline_product_stocks p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-e720c6e65c8c13bf3de9
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_netsuite_accounting_items p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-e773c3ce5b770a02de84
select p.updated_at
from __hss_magento_warranty_labors p
where p.updated_at is not null
order by p.updated_at desc
limit 1;

-- fixture postgresql-e7af35da94ba6de4a088
select string_agg(distinct QUOTE_LITERAL(country), ',')
from "__hss_acumatica_customer" c

-- fixture postgresql-e7c26f16c029bfe07766
SELECT s.product_admin_gid    AS product_id,
       s.admin_graphql_api_id AS variant_id,
       s.sku                  AS sku
FROM (SELECT DISTINCT v.product_id
      FROM **FixtureVariable1** v
      WHERE v.sku = @inventory_id::text
        AND v.__status & 2 = 0) p
JOIN **FixtureVariable1** s ON s.product_id = p.product_id AND s.__status & 2 = 0
WHERE s.sku <> ''
ORDER BY s.product_id::bigint DESC, s.id::bigint

-- fixture postgresql-e7ef7460ce533d2a9bc5
(SELECT 1
 FROM "__hss_shopify_productvariant" l
 WHERE (l.__status & 2) = 0
   AND l.__id <> v.__id
   AND l.sku in (s.sku, s.upc)
 LIMIT 1)

-- fixture postgresql-e8ac270aa35c551d86d8
select
    count(1) filter (where o.has_live_variant) as remappable,
    count(1) filter (where not o.has_live_variant) as removed
from (
    select exists (
        select 1
        from __hss_shopify_product_variants l
        where (l.__status & 2) = 0
          and upper(l.sku) = upper(s.inventory_id)
    ) as has_live_variant
    from __hss_acu_spf_stock_item_inventory_quantities s
    join __hss_shopify_product_variants v
        on v.inventory_item_admin_gid = 'fixture' || regexp_replace(s.__destination_id, '.*/', '')
    where (s.__status & 2) = 0
      and (v.__status & 2) > 0
) o;

-- fixture postgresql-e8c83ceaaac5de39cccb
(SELECT coalesce(nullif(max(value), ''), '1')::numeric FROM __hss_profile_settings WHERE upper(area) = 'fixture' AND upper(key) = 'fixture')

-- fixture postgresql-e8f44b181222dda8b095
SELECT 
  s.__id AS __from_id,
  s.__id,
  CASE 
    WHEN t.excluded_substring IS NOT NULL THEN null 
    ELSE s.itemid END AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t 
  ON replace(t.excluded_substring, ' ', '') <> ''
  AND (t.__status & 2) = 0
  AND (
        (LOWER(t.condition) LIKE 'fixture' AND lower(s.itemid) LIKE '%' || lower(t.excluded_substring) || '%')
        OR (LOWER(t.condition) LIKE 'fixture' AND lower(s.itemid) LIKE lower(t.excluded_substring) || '%')
        OR (LOWER(t.condition) LIKE 'fixture' AND lower(s.itemid) LIKE '%' || lower(t.excluded_substring))
      )

-- fixture postgresql-e8fc24b10d7e46d62c6d
select s.magento_customer_category_name, s.magento_customer_category_id
from "__hss_netsuite_company" c
left join "__hss_schema_customer_category" s on c.category = s.netsuite_customer_category_id 
where c.__id = @__id

-- fixture postgresql-e9299ba52e7880c30af6
select
  s.__id as __from_id,
  t.__id,
  t.id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
  on trim(t.id) = trim(s.office_id)
  and coalesce(trim(t.street1), '') <> ''
  and coalesce(trim(t.city), '') <> ''
  and coalesce(trim(t.state), '') <> ''
  and coalesce(trim(t.country), '') <> ''

-- fixture postgresql-e979239682b7cad1c557
SELECT 'fixture' || v.shopify_warehouse_id AS location_id
FROM **FixtureVariable1** v
WHERE v.__status & (2|4) = 0
  AND UPPER(v.warehouse_code) = 'fixture'

-- fixture postgresql-e996ba1c2f6981335bdf
select to_char(p.lastmodifieddate::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_netsuite_salesrep p
order by to_timestamp(p.lastmodifieddate, 'fixture') desc
limit 1;

-- fixture postgresql-e9c22ab743cdc7a3b419
select pc.__id as __from_id, 
c.__id as __id, 
c.__destination_id as __destination_id, 
c."name", 
c."description",
pc.item
from __hss_syteline_product_category_types pc
left join __hss_syteline_category_types c on pc.category_name = c."name"

-- fixture postgresql-e9c34d314663fd8f9b96
select p.record_date
from __hss_syteline_slinvoices p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-e9d97e0028094668719d
SELECT 
  n.category,
  m.magento_customer_category_id,
  m.magento_customer_category_name 
FROM "**FixtureVariable1**" n
join "**FixtureVariable2**" m on n.category = m.netsuite_customer_category_id 
where n.__id = @__id

-- fixture postgresql-e9eb5597a3d5b9d4e4b4
SELECT v.app_id as order_app_id
FROM **FixtureVariable1** v
where v.order_id = @order_id

-- fixture postgresql-e9fbe3f651ab862e6cd8
SELECT v.__id                                                              AS __from_id,
      v.__id,
      m.id                                                                AS __destination_id,
      CASE WHEN a.country IS NULL THEN 'fixture' ELSE a.country END AS syteline_country_name,
      a.state                                                             AS syteline_region_code,
      m.country_id                                                        AS magento_country_code,
      m.code                                                              AS magento_region_code,
      m.name                                                              AS magento_region_name,
      m.id                                                                AS magento_region_id
FROM "__hss_companies" v
INNER JOIN "__hss_addresses" a ON a.cust_num = v.cust_num AND a.cust_seq = '1'
INNER JOIN __hss_magento_regions m ON m.code = a.state

-- fixture postgresql-ea009152a1a819679ec1
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS customer_page_size
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-ea1fbf53f6a9d17720c8
SELECT invoice
FROM **FixtureVariable1** i
ORDER BY i.invoice::numeric DESC
LIMIT 1;

-- fixture postgresql-ea47091404ac397f4cd4
select  'fixture' || lines || 'fixture'  as error_message_unvalid_line_item_quantity
from
( SELECT 
      subquery.lines
    from (
    select 
      STRING_AGG(sku, ', ') as lines
    from "__hss_indmar_shipment_not_synced_notification" s
    left join "__hss_syteline_shipment_line_items" i on s.shipmentid = i.shipmentid
    where i.quantity::DOUBLE PRECISION <= 0 and s.__id = @__id
    ) as subquery) as skus
    group by lines

-- fixture postgresql-eac1ebac5c9372217c65
select
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_spf_acu_sales_order_details" s
left join "__hss_spf_sales_order_line_items" t on t.order_id = s.order_id
left join "__hss_acu_spf_stock_items" p
  on lower(t.line_item_sku) = lower(p.inventory_id)
where t.line_item_id is not null
  and lower(p.item_status) = 'fixture'

-- fixture postgresql-eb242af14583c78b6daa
SELECT 
  __id as hss_id,
  name as id, 
  __pushed_notes as pushed_notes -- fixture
FROM hss_shopify_sales_order v
WHERE 
    ( -- fixture
      v.__destination_id IS NULL
      AND v.__created_at BETWEEN 
        GREATEST(@created_at::int8, EXTRACT(EPOCH FROM @from_date::timestamp) * 1000)
        AND ((EXTRACT(EPOCH FROM NOW()) * 1000) - (@delayed::int*10000)) 
    ) -- fixture
    AND v.__status & (2 | 4) = 0
    -- fixture
ORDER BY v.__created_at ASC
LIMIT 100;

-- fixture postgresql-eb31885a04e47d2533f7
SELECT DISTINCT s.product_admin_gid AS product_id
FROM (SELECT DISTINCT v.product_id
      FROM **FixtureVariable1** v
      WHERE v.sku = @inventory_id::text
        AND v.__status & 2 = 0) p
JOIN **FixtureVariable1** s ON s.product_id = p.product_id AND s.__status & 2 = 0
JOIN **FixtureVariable2** i ON i.inventory_id = s.sku AND i.__status & 2 = 0
WHERE TRIM(i.mpn) <> '' OR UPPER(TRIM(i.gtin)) NOT IN ('', 'fixture')

-- fixture postgresql-eb4bdca48be92fc50ee0
select v.__id as __from_id,
  l.__id,
  p.__source_id,
  p.__destination_id,
  l.item_id,
  l.shipment_id,
  l.item_name,
  l.item_price,
  l.item_product_id,
  l.item_weight,
  l.item_qty,
  l.item_sku,
  l.item_order_item_id
from __hss_magento_shipments v
left join "__hss_magento_shipment_lines" l.shipment_id = v.id
left join "__hss_acumatica_to_magento_product" p.sku = l.item_sku
where v.__id = any(@Ids)
order by v.__id

-- fixture postgresql-eb7c68f338d8b2dc17f6
SELECT (SELECT ps.value FROM **FixtureVariable1** ps
        WHERE UPPER(ps.area) = 'fixture' AND UPPER(ps.key) = 'fixture' LIMIT 1) AS ignore_payment_type
FROM **FixtureVariable2** t
WHERE t.__id = @__id

-- fixture postgresql-eb7c75ff86c8c3d5ca70
SELECT 
  s.id	as salesrep_id,
  s.email 	as salesrep_email
FROM "__hss_magento_customer" c
join "__hss_netsuite_salesrep" s on LOWER(c.dealer_email) = LOWER(s.email) 
where c.__id = @__id

-- fixture postgresql-eb899cca7131280105f8
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN b.__id END AS __destination_id,
      p.product_id
FROM __hss_bizcentral_shopify_product_publication_mapping s
      LEFT JOIN __hss_bc_product b ON s.sku = b.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-ebcc7005fe83f1ea0be4
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_creditmemo p
order by p.updated_at desc
limit 1;

-- fixture postgresql-39757c56d26751449aa6
select p.last_updated
from hss_cust12_full_product p
order by p.last_updated desc
limit 1;

-- fixture postgresql-ebfdbd74be68db9b7730
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS stock_item_wh_page_size
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-ec3b3d7d3ee6d89e8e26
SELECT value AS customer_created_by
FROM **FixtureVariable1**
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-ec5c07857f5c7855d209
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN p.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_catalog_price_mapping s
      LEFT JOIN __hss_bc_product b ON b.item_no = s.sku
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-ec6a73859547dbe41aeb
WITH ranked AS (
  SELECT v.__id,
        ROW_NUMBER() OVER (
          PARTITION BY v.order_name
          ORDER BY v.created_at, v.refund_id
        ) AS refund_number
  FROM __hss_spf_refunded_sales_orders v
)
SELECT r.refund_number
FROM ranked r
WHERE r.__id = @__id

-- fixture postgresql-ed2505e76ca7f88f6978
select 
  s.__id as __from_id,
  case 
    when not exists (
      select 1 from "__hss_shipstation_packages" v where v.__destination_id is null
    )
    then s.__id
  end as __id,
  s.__destination_id
from "__hss_acu_ship_vias" s

-- fixture postgresql-ed4358e534420fc739b2
select v.__id as __from_id, 
  i.__id as __oiid, i.item_product_id, i.item_sku , i.item_qty_ordered , i.item_price , i.item_product_type ,
  i.__id, 
  p.__destination_id
from __hss_magento_sales_orders v
left join "__hss_magento_sales_order_items" i on i.increment_id = v.increment_id
left join "__hss_products" p on (p."__destination_id" = i.item_product_id or p.item = i.item_sku) 
  and (i.item_product_type = 'fixture' or i.item_product_type = 'fixture')

-- fixture postgresql-ed53c030038c6dbe5122
SELECT __hss_magento_ar_invoice_payment_dist.id,
      cust_num,
      cust_num                                          AS apply_cust_num,
      __hss_magento_to_syteline_ar_invoice_payment.check_num,
      __hss_magento_ar_invoice_payment_dist.invoice_num AS inv_num,
      applied_amount                                    AS dom_amt_applied,
      applied_amount                                    AS for_amt_applied,
      __hss_magento_to_syteline_ar_invoice_payment.bank_code,
      __hss_magento_to_syteline_ar_invoice_payment.type,
      __hss_magento_to_syteline_ar_invoice_payment.exch_rate,
      credit_memo_num,
      CASE WHEN __hss_magento_ar_invoice_payment_dist.invoice_num = '1' THEN '1' END AS deposit_acct
FROM __hss_magento_ar_invoice_payment_dist
        LEFT JOIN __hss_magento_to_syteline_ar_invoice_payment
                  ON __hss_magento_ar_invoice_payment_dist.ar_invoice_payment_id =
                      __hss_magento_to_syteline_ar_invoice_payment.id
WHERE __hss_magento_to_syteline_ar_invoice_payment.__destination_id IS NOT NULL AND CAST(__hss_magento_ar_invoice_payment_dist.id AS int) > {{ fixture_value }}
ORDER BY CAST(__hss_magento_ar_invoice_payment_dist.id AS int) LIMIT 1000

-- fixture postgresql-ed5812454536847ad367
select
  s.__id as __from_id,
  t.__id,
  case when i.item_no is not null then i.__id end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id and (t.__status & 2) = 0
  and not exists (select 1 from "**FixtureVariable3**" r where r.item_no = t.sku and r.__status & 2 = 0)
left join "**FixtureVariable4**" i on i.item_no = t.sku

-- fixture postgresql-ed7fe46219f9747f25c1
select p.updated_at
from __hss_magento_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-ed88efd72e56f11c4dcb
SELECT p.item,
    p.description,
    p.code_description,
    p.active,
    COALESCE(p.weight, '1') AS weight,
    p.um,
    p.record_date,
    p.width,
    p.height,
    p.length,
    p.overview,
    p.product_code,
    COALESCE(dp.price, '1') AS price
FROM __hss_syteline_products p
    LEFT JOIN (
        SELECT DISTINCT ON (__source_id) 
            __source_id,
            effect_date,
            price
        FROM __hss_syteline_product_prices
        WHERE to_date(effect_date, 'fixture') < now()
            AND (__status & 2) = 0
        ORDER BY __source_id, to_date(effect_date, 'fixture') DESC
    ) dp ON dp.__source_id = p.__source_id

WHERE p.__source_id > @lastId ORDER BY p.__source_id LIMIT @pageSize::numeric

-- fixture postgresql-ed89829922a0bc7856e6
SELECT value AS endpoint_name
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS non_stock_items_page_size
FROM "**FixtureVariable1**"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-ed913efe358e05b4118c
SELECT s.__id AS __from_id,
      s.__id,
      b.__destination_id,
      s.sku
FROM __hss_bizcentral_shopify_product_status_mapping s
      LEFT JOIN (SELECT MIN(__destination_id) AS __destination_id, sku
                  FROM __hss_skyfish_images
                  GROUP BY sku) b
                ON s.sku = b.sku

-- fixture postgresql-ed93196e62fb33eeac62
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_magento_product p
order by p.updated_at desc
limit 1;

-- fixture postgresql-edded74095353d8cccfa
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_refunded_sales_orders" s
left join "__hss_shopify_sales_order" t on t.order_id = s.order_id

-- fixture postgresql-ee0e6febd4d86df7b1fb
select to_char(to_timestamp(p.updated_at, 'fixture') - interval 'fixture', 'fixture') as updated_at
from __hss_shopify_product_variants p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-ee28b5cf5153d6036e74
select p.record_date
from __hss_syteline_invoice_credit_memo p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-ee61d7fd140c0aecba1a
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN l.line_item_sku IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN v.sku IS NULL THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.sku IS NULL THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.price is null OR p.price = '1' OR position('-' in p.price) > 0 THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN p.status != 'fixture' THEN 'fixture' || l.line_item_sku || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_line_items
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** l ON s.order_id = l.order_id
LEFT JOIN **FixtureVariable3** v ON v.sku = l.line_item_sku AND v.product_id = l.line_item_product_id
LEFT JOIN **FixtureVariable4** p ON l.line_item_sku = p.sku
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-ee6f5b3a1f034201237b
SELECT o.__id	as __from_id,
      cus.__id,
      case
        when c_user.company_id is not null 
          then c_user.__destination_id
        else cus.__destination_id
      end as __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" cus on o.customer_id = cus.id
LEFT JOIN **FixtureVariable3** c_user on cus.id = c_user.id

-- fixture postgresql-ee78b769abe7161d05a0
select __updated_at, __created_at
from "**FixtureVariable1**"
order by __updated_at, __created_at desc
limit 1;

-- fixture postgresql-eeae345feca97d44918c
select coalesce(nullif(max(value), ''), '{{ fixture_value }}') as page_size
from __hss_profile_settings
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-eec0d254e4e352dcd586
SELECT CASE WHEN m.acumatica_warehouse_id LIKE 'fixture'
    THEN m.acumatica_warehouse_id
    ELSE 'fixture' || m.shopify_location_id
    END AS location_id
FROM __hss_warehouse_location_mappings m 
WHERE m.acumatica_warehouse_id = @warehouse_id

-- fixture postgresql-eeda29390ca09846c717
SELECT *
FROM (SELECT a.sku,
            a.name,
            'fixture'                                                 AS issues,
            TO_CHAR(TO_TIMESTAMP(a.__created_at / 1000.0), 'fixture') AS created_at,
            TO_CHAR(TO_TIMESTAMP(a.__updated_at / 1000.0), 'fixture') AS updated_at
      FROM __hss_acumatica_to_magento_product a
      WHERE NOT EXISTS(SELECT 1
                      FROM __hss_migration_magento_product m
                      WHERE m.sku = a.sku)
      UNION
      SELECT m.sku,
            m.name,
            'fixture'                                                   AS issues,
            TO_CHAR(TO_TIMESTAMP(m.__created_at / 1000.0), 'fixture') AS created_at,
            TO_CHAR(TO_TIMESTAMP(m.__updated_at / 1000.0), 'fixture') AS updated_at
      FROM __hss_migration_magento_product m
      WHERE NOT EXISTS(SELECT 1
                      FROM __hss_acumatica_to_magento_product a
                      WHERE a.sku = m.sku)) res
WHERE (
        (@created_at IS NULL AND @updated_at IS NULL)
          OR res.created_at > @created_at
          OR (res.created_at = @created_at AND res.updated_at > @updated_at)
          OR (res.created_at = @created_at AND res.updated_at = @updated_at AND res.sku > @sku)
        )
ORDER BY res.created_at, res.sku
LIMIT @__limit;

-- fixture postgresql-eef2a45e439c9d799911
select 
  s.__id as __from_id,
  t.__id,
  case when i.item_no is not null then i.__id end as __destination_id
from "__hss_shopify_sales_order" s
left join "__hss_shopify_sales_order_line_items" t on t.order_id = s.order_id and (t.__status & 2) = 0
left join "__hss_ms_bc_items" i on i.item_no = t.sku

-- fixture postgresql-ef18a72f64eb09c870dc
SELECT o.__id                                                               AS __id,
      CASE
        WHEN COALESCE(o.shipping_address_country_code, 'fixture') = 'fixture' THEN 'fixture'
        ELSE 'fixture'
        END                                                                AS customer_tax_zone,
      CASE
        WHEN o.source_name = 'fixture' THEN 'fixture'
        WHEN c.__destination_id != '{}' THEN c.__destination_id END AS customer_id,
      COALESCE(c.note, '')                                                 AS customer_note
FROM **FixtureVariable1** o
      LEFT JOIN **FixtureVariable2** c
                ON o.customer_id = c.customer_id
WHERE o.__id = @__id

-- fixture postgresql-ef699732cca28e73bbe8
SELECT shopify_catalog_id AS default_catalog_id
FROM schema_sales_code_catalog_mapping
WHERE bc_sales_code = 'fixture'
LIMIT 1;

-- fixture postgresql-efa3041229cfbc9cb73f
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__destination_id = s.order_nbr

-- fixture postgresql-f06ad0f6007a577b6b3a
select created_at, updated_at
from __hsr_sales_orders_not_synced
order by created_at desc, updated_at desc
limit 1

-- fixture postgresql-f0ab79b246204ea0ab88
WITH sl AS (
  SELECT DISTINCT ON (order_id) order_id, source, shipping_code
  FROM **FixtureVariable1**
  WHERE source IS NOT NULL AND shipping_code IS NOT NULL
  ORDER BY order_id, shipping_line_id DESC NULLS LAST
)
SELECT COALESCE(o.shipping_lines_source, sl.source)      AS resolved_shipping_source,
      COALESCE(o.shipping_lines_code, sl.shipping_code)  AS resolved_shipping_code
FROM **FixtureVariable2** o
LEFT JOIN sl ON sl.order_id = o.order_id
WHERE o.__id = @__id

-- fixture postgresql-f0d5e12e4b41eddbcb87
SELECT 
  v.__destination_id                          AS df_building_id
FROM __hss_acu_pm_buildings v
where v.building_id = @building_number

-- fixture postgresql-f128718913c734743e0b
SELECT
  v.sku                                        AS sku,
  v.quantity::numeric                          AS quantity,
  v.original_unit_price_presentment::numeric   AS unit_price,
  v.tax_lines_rate                             AS tax_lines_rate,
  v.discounted_unit_price_after_all_discounts_presentment::numeric AS discounted_unit_price,
  i.description                                AS description
FROM "__hss_shopify_sales_order_line_items" v
      LEFT JOIN "__hss_ms_bc_items" i
                ON v.sku = i.item_no
WHERE (v.__status & 2) = 0
  AND EXISTS (SELECT 1
              FROM "__hss_shopify_sales_order" c
              WHERE c.order_id = v.order_id
                AND c.__id = @__id)

-- fixture postgresql-f14b3b09931f3d41c4b7
SELECT a.__id                                                                  AS __from_id,
      CASE
        WHEN c.__destination_id LIKE 'fixture' AND c.__destination_id IS NOT NULL
          THEN c.__id
        END                                                                   AS __id,
      CASE
        WHEN c.__destination_id LIKE 'fixture' AND c.__destination_id IS NOT NULL
          THEN c.__id
        END                                                                   AS __destination_id,
      CASE
        WHEN c.__destination_id LIKE 'fixture' AND c.__destination_id IS NOT NULL
          THEN c.__destination_id
        END                                                                   AS company_id,
      CASE
        WHEN bc.bill_to_customer_no IS NOT NULL AND bc.bill_to_customer_no != bc.customer_bc_no
          THEN CONCAT('fixture', bc.customer_bc_no)
        END                                                                   AS code,
      c.company_no,
      CASE
        WHEN COALESCE(a.phone, bc.phone_no) LIKE 'fixture' THEN COALESCE(a.phone, bc.phone_no)
        ELSE 'fixture' || m.phone_code || ' ' || COALESCE(a.phone, bc.phone_no) END AS phone
FROM __hss_bc_customer_addresses a
      LEFT JOIN __hss_bc_customers bc
                ON a.customer_no = bc.customer_bc_no
      LEFT JOIN __hss_hexasync_shopify_companies c
                ON COALESCE(bc.bill_to_customer_no, bc.customer_bc_no) = c.company_no
      LEFT JOIN country_phone_code_mapping m
                ON m.country_code_2 = a.country

-- fixture postgresql-f18e87052a852c87da78
select v.__id as __from_id, 
  v.__id,
  i.item_sku as __destination_id ,
  o.id as order_id,
  o.increment_id, 
  o.grand_total,
  o.subtotal,
  i.item_sku , 
  i.item_price ,
  i.item_qty_ordered ,
  i.item_name ,
  i.item_id
from "__hss_syteline_shipments" v left join "__hss_magento_sales_orders" o on o.increment_id = v.co_num  left join "__hss_magento_sales_order_items" i on i.increment_id = o.increment_id and i.item_sku = v.coi_item where v.__id = any(@Ids) order by v.__id

-- fixture postgresql-f1f9e00591faf038941e
SELECT 
  netsuite.__id         AS __from_id,
  magento.__id,
  magento.id            AS __destination_id
FROM **FixtureVariable1** netsuite
LEFT JOIN **FixtureVariable2** magento ON netsuite.item_id = magento.sku

-- fixture postgresql-f203b7a2d17647430dcb
SELECT so.order_id       AS order_id,
      so.order_number   AS order_number,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN so.__pushed_notes LIKE 'fixture' THEN 'fixture' END,
            CASE
              WHEN so.__pushed_notes LIKE 'fixture'
                THEN 'fixture' END,
            CASE
              WHEN so.__pushed_notes NOT LIKE 'fixture' AND
                    so.__pushed_notes NOT LIKE 'fixture'
                THEN CONCAT('fixture', so.__pushed_notes) END
            ],
          CONCAT(CHR(13), CHR(10))
      )                 AS issues,
      so.__pushed_notes AS message,
      so.created_at,
      so.updated_at
FROM __hss_shopify_maileg_sales_orders so
WHERE (
    (@created_at IS NULL AND @updated_at IS NULL)
    OR so.created_at > @created_at
    OR (so.created_at = @created_at AND so.updated_at > @updated_at)
    OR (so.created_at = @created_at AND so.updated_at = @updated_at AND so.order_number > @order_number)
  )
  AND LENGTH(so.__pushed_notes) > 0
  AND so.__pushed_notes != 'fixture'
limit @__limit;

-- fixture postgresql-f20efca5e3ec09afd9c9
SELECT 
  s.is_parent_in_magento,
  s.is_parent_in_netsuite 
FROM "__hss_netsuite_item" i
left join "__hss_parent_product_schema" s on i.itemid = s.sku
where i.__id = @__id

-- fixture postgresql-f23d6c43fd55aee1da49
SELECT MAX(CASE WHEN variant = 'fixture' THEN maileg_description END) AS title,
       MAX(CASE WHEN variant = 'fixture' THEN maileg_description END)  AS description
FROM __hss_ms_bc_item_translation
WHERE item_no = @item_no
  AND language_code = 'fixture'

-- fixture postgresql-f24ec0d8c70ce5d236bc
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

BEGIN;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_name = 'fixture'
               AND column_name = 'fixture') THEN
    ALTER TABLE __hss_audit_orphan_inventory_items_summaries RENAME COLUMN collected_date TO collected_timestamp;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_name = 'fixture'
               AND column_name = 'fixture') THEN
    ALTER TABLE __hss_audit_orphan_inventory_items_summaries RENAME COLUMN mismatch_summary TO comment;
  END IF;
END $$;

ALTER TABLE __hss_audit_orphan_inventory_items_summaries
  ADD COLUMN IF NOT EXISTS collected_datetime varchar(64);

ALTER TABLE __hss_audit_orphan_inventory_items_summaries
  ALTER COLUMN collected_timestamp TYPE varchar(256) USING collected_timestamp::text,
  ALTER COLUMN collected_datetime  TYPE varchar(64)  USING collected_datetime::text,
  ALTER COLUMN comment             TYPE text         USING comment::text;

-- fixture
-- fixture
-- fixture
-- fixture
UPDATE __hss_audit_orphan_inventory_items_summaries
   SET collected_datetime  = coalesce(collected_datetime, collected_timestamp || 'fixture'),
       collected_timestamp = (extract(epoch from collected_timestamp::date) * 1000)::bigint::text
 WHERE collected_timestamp ~ 'fixture';

COMMIT;

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture postgresql-f292fce67d7f53bc67e5
SELECT so.order_id       AS order_id,
      so.order_number   AS order_number,
      ARRAY_TO_STRING(
          ARRAY [
            CASE
              WHEN so.__pushed_notes LIKE 'fixture' THEN 'fixture' END,
            CASE
              WHEN so.__pushed_notes LIKE 'fixture'
                THEN 'fixture' END,
            CASE
              WHEN so.__pushed_notes NOT LIKE 'fixture' AND
                    so.__pushed_notes NOT LIKE 'fixture'
                THEN CONCAT('fixture', so.__pushed_notes) END
            ],
          CONCAT(CHR(13), CHR(10))
      )                 AS issues,
      so.__pushed_notes AS message,
      so.created_at,
      so.updated_at
FROM __hss_shopify_maileg_sales_orders so
WHERE (
    (@created_at IS NULL AND @updated_at IS NULL)
    OR so.created_at > @created_at
    OR (so.created_at = @created_at AND so.updated_at > @updated_at)
    OR (so.created_at = @created_at AND so.updated_at = @updated_at AND so.order_number > @order_number)
  )
  AND so.__destination_id IS NULL
  AND LENGTH(so.__pushed_notes) > 0
limit @__limit;

-- fixture postgresql-f29c5078ed91ab17a717
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_ms_365_dropship" s
left join "__hss_spf_inventory_items" t 
    on (t.sku = s.sku or t.sku = s.upc)
left join "__hss_reference_warehouse_mappings" w
    on w.shopify_warehouse_id = t.location_id
where upper(w.warehouse_code) = 'fixture' and (t.__status & 2) = 0

-- fixture postgresql-f305a8d9db169afba2a0
SELECT
  v.__destination_id  AS media_id,
  c.media_id          AS alt_text,
  v.position          AS media_position
FROM __hss_skyfish_image_position c
LEFT JOIN __hss_skyfish_image v
  ON c.sku = v.sku
WHERE v.__destination_id IS NOT NULL
  AND v.__destination_id LIKE 'fixture'
  AND c.__id = @__id
ORDER BY v.position::numeric, v.created::timestamp

-- fixture postgresql-743df350e308607f4f78
select v.__id as __from_id,
  l.*
from hss_cust12_product_omni_attr v
left join "hss_cust12_full_product" l on l.__source_id = v.__source_id

-- fixture postgresql-f40f884c3a09f1c827a1
SELECT s.__id                                             AS __from_id,
      s.__id,
      CASE WHEN p.product_id IS NOT NULL THEN b.__id END AS __destination_id
FROM __hss_bizcentral_shopify_product_catalog_price_mapping s
      LEFT JOIN __hss_bc_product b ON s.sku = b.item_no
      LEFT JOIN (SELECT p.__id, p.id AS product_id, v.id AS variant_id, v.sku, v.inventory_quantity
                  FROM __hss_shopify_products p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) p ON p.sku = s.sku

-- fixture postgresql-f4667ce051c3f580d527
select count(1) as total
from __hss_acu_spf_stock_item_inventory_quantities s
left join schema_warehouse_mapping m
    on s.warehouse = m.acumatica_warehouse_code
left join __hss_spf_inventory_items i
    on s.inventory_id = i.sku
    and m.shopify_warehouse_id = i.location_id
    and i.quantity_name = 'fixture'
where coalesce(nullif(i.quantity, ''), '1')::numeric
    != coalesce(nullif(s.qty_available, ''), '1')::numeric
  and (s.__status & 2) = 0
  and (i.__status & 2) = 0;

-- fixture postgresql-f487cc125f2b055faa7b
SELECT invoice
FROM __hss_tiremaster_invoice_line_items i
ORDER BY i.invoice::numeric DESC
LIMIT 1;

-- fixture postgresql-f4b5c3c8552662ded45c
SELECT 
  netsuite.item_id      AS netsuite_sku,
  netsuite.id           AS netsuite_produtc_id,
  magento.sku						AS magento_sku,
  magento.id						AS magento_product_id
FROM **FixtureVariable1** netsuite
LEFT JOIN **FixtureVariable2** magento ON netsuite.item_id = magento.sku
WHERE netsuite.__id = @__id

-- fixture postgresql-f4d4c49608e958a40857
select COALESCE(character_limit, '1') as character_limit
from hexasync_character_limit
order by character_limit desc
limit 1;

-- fixture postgresql-f4e756a60527a7d6685b
select
    coalesce(sum(n), 0) as total,
    string_agg(order_type || ' ' || n, ', ' order by n desc) as by_order_type
from (
    select t.order_type, count(1) as n
    from __hss_spf_fulfilled_sales_orders s
    join __hss_shopify_sales_order o
        on o.order_id = s.order_id
    join __hss_acu_sales_orders t
        on t.order_nbr = o.__destination_id
    where (s.__status & 2) = 0
      and (t.__status & 2) = 0
      and lower(t.status) = 'fixture'
    group by t.order_type
) x;

-- fixture postgresql-f506b29a870648356582
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_sales_order_fulfillment" s
left join "__hss_shopify_sales_order_release" t on t.order_id = s.order_id
where upper(t.display_fulfillment_status) = 'fixture'

-- fixture postgresql-f563d37f91b45aed28f1
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_ms365_csv_dropships" s
left join "__hss_spf_inventory_items" t
    on t.sku = s.sku
left join "__hss_reference_warehouse_mappings" w
    on w.shopify_warehouse_id = t.location_id
where upper(w.warehouse_code) = 'fixture' and (t.__status & 2) = 0

-- fixture postgresql-f581d4cd206abeeda30f
select 
  s.__id as __from_id,
  t.__id,
  case
    when ((nullif(t.cancelled_at, '')::timestamptz at time zone 'fixture') + z.utc_offset)::date
         is distinct from ((nullif(t.created_at, '')::timestamptz at time zone 'fixture') + z.utc_offset)::date
    then coalesce(nullif(t.__destination_id, ''), t.order_id::text)
  end as __destination_id
from "__hss_spf_refunded_sales_orders" s
left join "__hss_shopify_sales_order" t on t.order_id = s.order_id
cross join lateral (
  select coalesce(max(v.value) filter (where v.value ~ 'fixture'), 'fixture')::interval as utc_offset
  from "__hss_profile_settings" v
  where upper(v.area) = 'fixture' and upper(v.key) = 'fixture'
) z

-- fixture postgresql-f60e7949ad1a78b5c60b
SELECT p.inventory_id                         AS item_sku,
      p.description                           AS line_description,
      l.quantity                              AS item_qty_ordered,
      l.price_cents::numeric * 0.01           AS item_price,
      d.discount_amount_cents::numeric * 0.01 AS item_discount_amount,
      d.discount_percentage::numeric          AS item_discount_percent,
      d.discount_code                         AS item_discount_code
FROM __hss_faire_sales_order_items l
LEFT JOIN __hss_acu_stock_items p
  ON upper(l.sku) = upper(p.inventory_id)
LEFT JOIN __hss_faire_sales_order_item_discounts d
  ON l.item_id = d.item_id
WHERE EXISTS (SELECT 1
              FROM __hss_faire_acu_sales_orders o
              WHERE o.id = l.order_id
                AND o.__id = @__id)
      AND l.item_id IS NOT NULL

-- fixture postgresql-f610e3857b646dbe18bc
SELECT 
  v.id                        AS df_issuing_company_id,
  v.office_id                 AS df_issuing_office_id
FROM __hss_dataforma_companies v
where v.__destination_id = @customer

-- fixture postgresql-cc2ce705090c36e97633
select 
  p.sku || '_' || c.name  AS  id,
  p.sku                   AS  sku,
  p.__destination_id      AS  product_id,
  c.id                    AS  channel_id,
  p.description           AS  product_title,
  c.name                  AS  channel_name,
  p.web_item              AS  on_web
from hss_cust12_full_product p,hss_shopify_channels c 
where (p.__status & 2) = 0 and p.web_item = 'fixture'

-- fixture postgresql-f64b7d311f6dee3fda72
select
  s.__id as __from_id,
  coalesce(i.__id, s.__id) as __id,
  case
    when (s.__status & 2) <> 0
      or p.stk_item = 'fixture'
      or l.line_item_quantity::numeric <= coalesce(i.qty_available::numeric, 0)
    then s.order_nbr
  end as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" l on l.order_id = s.order_id
left join "**FixtureVariable3**" p on lower(p.inventory_id) = lower(l.line_item_sku)
left join "**FixtureVariable4**" i
  on upper(i.inventory_id) = upper(l.line_item_sku)
  and (i.__status & 2) = 0

-- fixture postgresql-f676811616e1f8418aad
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.building_id = s.building_number

-- fixture postgresql-f69fcb8241fca452ddec
SELECT id, email, concat(first_name, ' ', last_name) AS name
FROM __hss_shopify_customers
WHERE bc_customer_number IS NULL
  AND (__id > UUID(@__id)
  AND (__status & 2) = 0)
ORDER BY __id
LIMIT @__limit

-- fixture postgresql-f6ac28a0ffb312bc8165
select 
  i.__id as __from_id,
  p.__id,
  p.id        as __destination_id
from "__hss_netsuite_itemprice" i
left join "__hss_magento_product" p on i.itemid = p.sku

-- fixture postgresql-f6de6f1daf3ed2fddced
select
  s.__id as __from_id,
  t.__id,
  c.external_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
      on t.company_ext_id = s.company_ext_id
left join "**FixtureVariable3**" c
      on c.external_id = s.company_ext_id
where t.__destination_id != '{}'
      and t.__destination_id != '{}'

-- fixture postgresql-f6f3bd5a87ac97e34b50
SELECT invoice
FROM __hss_tiremaster_completed_invoices i
ORDER BY i.invoice::numeric DESC
LIMIT 1;

-- fixture postgresql-f720c4d6f252fb69c81e
SELECT id FROM __hss_magento_to_syteline_finance_charges ORDER BY CAST(id AS int) DESC LIMIT 1

-- fixture postgresql-f7453e0fd35295981767
WITH cte AS (SELECT COALESCE(bcp.item_no, spv.sku)      as sku,
                    ARRAY_TO_STRING(
                        ARRAY [
                          CASE
                            WHEN bcpt_title.maileg_description != sp.title
                              THEN 'fixture'
                            END,
                          CASE
                            WHEN bcpt_description.maileg_description != sp.description
                              THEN 'fixture'
                            END
                          ],
                        CONCAT(CHR(13), CHR(10))
                    )                                   as issues,
                    COALESCE(spv.product_id, '')        as shopify_product_id,
                    bcpt_title.maileg_description       as bc_product_title,
                    sp.title                            as shopify_product_title,
                    bcpt_description.maileg_description as bc_product_description,
                    sp.description                      as shopify_product_description
            FROM **FixtureVariable1** bcp
                    LEFT JOIN **FixtureVariable2** bcpt_title
                              ON bcpt_title.item_no = bcp.item_no
                                AND bcpt_title.language_code = 'fixture'
                                AND bcpt_title.variant = 'fixture'
                    LEFT JOIN **FixtureVariable2** bcpt_description
                              ON bcpt_description.item_no = bcp.item_no
                                AND bcpt_description.language_code = 'fixture'
                                AND bcpt_description.variant = 'fixture'
                    LEFT JOIN **FixtureVariable3** spv
                              ON bcp.item_no = spv.sku
                    LEFT JOIN **FixtureVariable4** sp
                              ON spv.product_id = sp.id)
SELECT *
FROM cte
WHERE LENGTH(issues) > 0

-- fixture postgresql-f750d2b3e02719d84df6
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_acumatica_customer p
order by p.updated_at desc
limit 1;

-- fixture postgresql-f780d16087621cbeb8b4
WITH regions AS (
  SELECT upper(trim(r.code)) AS code
  FROM "__hss_ms_bc_country_regions" r
  WHERE r.__status & (2|4) = 0
)
SELECT coalesce(
         nullif(upper(trim(v.billing_address_country_code)), '') NOT IN (SELECT code FROM regions)
         AND upper(trim(v.shipping_address_country_code)) IN (SELECT code FROM regions),
         false)::text AS sell_to_uses_ship_to,
       coalesce(
         nullif(upper(trim(v.billing_address_country_code)), '') NOT IN (SELECT code FROM regions)
         AND nullif(trim(v.shipping_address_country_code), '') IS NULL
         AND EXISTS (SELECT 1 FROM regions),
         false)::text AS ignore_unknown_sell_to
FROM "__hss_shopify_sales_order" v
WHERE v.__id = @__id

-- fixture postgresql-f787eca735979c5e251b
SELECT s.inventory_id                                      AS sku,
      CASE WHEN UPPER(s.item_status) = 'fixture' THEN 0 
            ELSE s.qty_on_hand::numeric::int END          AS quantity,
      'fixture' || w.shopify_warehouse_id AS location_id
FROM **FixtureVariable1** s
      LEFT JOIN **FixtureVariable2** w ON s.warehouse = w.acumatica_warehouse_code
      LEFT JOIN **FixtureVariable3** p ON s.inventory_id = p.inventory_id
WHERE s.__id = @__id

-- fixture postgresql-f7939a0130338d7b68fc
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.updated_at::timestamptz desc
limit 1;

-- fixture postgresql-f79b7453837544bddde3
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN c.__id IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** c ON s.customer_id = c.customer_id AND lower(s.email) = lower(c.email)
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-f7ea94753d54476e95b6
SELECT
    'fixture' ||
    COALESCE(
        string_agg(
            format(
                'fixture',
                COALESCE(v.item_id::text, ''),
                COALESCE(v.item_sku, ''),
                COALESCE(v.item_price::text, ''),
                COALESCE(v.item_qty_ordered::text, '')
            ),
            'fixture'
            ORDER BY v.item_id
        ),
        ''
    ) AS order_line_items_details
FROM __hss_magento_sales_order_line_item v
WHERE v.order_id = @order_id;

-- fixture postgresql-f85c71571a0f21c2fc4f
SELECT c.seq::text AS customer_seq,
       v.id as profile_id,
       LOWER(TRIM(c.customer_email)) AS customer_email,
       c.customer_display_name
FROM (
  SELECT ct.customer_email,
         ct.customer_display_name,
         ROW_NUMBER() OVER (
            ORDER BY NULLIF(TRIM(ct.customer_created_at), '')::timestamptz ASC NULLS LAST,
                     ct.customer_id ASC
         ) - 1 AS seq
  FROM "__hss_spf_company_contacts" ct
  WHERE ct.__status & 2 = 0
  AND ct.company_external_id = COALESCE(
            NULLIF(NULLIF(TRIM(@bill_to_customer_no::text), ''), TRIM(@customer_no::text)),
            TRIM(@customer_no::text))
) c
LEFT JOIN "__hss_klaviyo_audience_profiles" v
ON LOWER(TRIM(v.email)) = LOWER(TRIM(c.customer_email))
AND v.__status & 2 = 0
ORDER BY c.seq

-- fixture postgresql-f896e9fe9251dfd4ad41
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_netsuite_item p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-f8a0a37c6024abb703ee
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_magento_order p
order by p.updated_at desc
limit 1;

-- fixture postgresql-f8b37658f254bf15c7ea
select value as tax_category
from **FixtureVariable1**
where upper(area) = 'fixture'
and upper(key) = 'fixture';

-- fixture postgresql-f8caff04accedfda57b0
SELECT 
  v.item_no                                                             AS sku,
  v.available_inventory_on_location::numeric                            AS quantity,
  w.shopify_location_id                                                 AS location_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** w 
      ON COALESCE(v.inventory_location_code, 'fixture') = w.bc_inventory_location_code
where v.__id = @__id

-- fixture postgresql-f964da197bdb63560dac
SELECT b.__id AS id
FROM "**FixtureVariable1**" b
WHERE b.__status & 2 = 0
  AND COALESCE(TRIM(@address_id), '') <> ''
  AND TRIM(b.address_id) = TRIM(@address_id);

-- fixture postgresql-f9b0c8337c8dfa3232f6
select hss.__id as __from_id, CASE WHEN hssli.quantity::DOUBLE PRECISION > 0 THEN 'fixture' ELSE NULL END AS __destination_id, hssli.__id, hssli.__source_id, hssli.line_item_id, hssli.shipmentid, hssli.sku, hssli.quantity, hssli.order_id from __hss_syteline_shipments hss left join __hss_syteline_shipment_line_items hssli on hss.shipmentid = hssli.shipmentid

-- fixture postgresql-f9ff944c3dc4951d129a
select
  s.__id as __from_id,
  v.__id,
  v.__id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" v on UPPER(s.main_sku) = UPPER(v.sku)
left join "**FixtureVariable3**" p on p.id = v.product_id
where v.__status & 2 = 0 and p.__status & 2 = 0 and lower(p.status) = 'fixture'

-- fixture postgresql-fa12e7ace200f07a3265
SELECT c.name               AS bc_customer_name,
       c.contact            AS bc_customer_contact,
       c.phone_no           AS bc_customer_phone_no,
       c.email              AS bc_customer_email,
       c.payment_terms_code AS bc_customer_payment_terms_code
FROM "__hss_shopify_sales_order" v
      LEFT JOIN "__hss_ms_bc_customers" c
                ON LOWER(c.email) = LOWER(v.email)
WHERE v.__id = @__id

-- fixture postgresql-fa1e3e45e4b9bf947611
SELECT *
FROM **FixtureVariable1** v
where v.item_no = @item_no

-- fixture postgresql-fa6da35d07ca7d74f3ba
select v.__id as __from_id, 
  v.__id,
  m.id as __destination_id,
  v.country AS syteline_country_name,
  m.code as syteline_region_code,
  m.country_id AS magento_country_code,
  m.code as magento_region_code,
  m.name AS magento_region_name,
  m.id AS magento_region_id 
from "__hss_magento_unit_regs" v
left join __hss_magento_countries c on c.full_name_english = v.country
left join __hss_magento_regions m on m.code = v.state and c.id = m.country_id
where v.__id = @__id
order by v.__id
offset 0
limit 1

-- fixture postgresql-faaff60094f3184dcdc8
select to_char(to_timestamp(p.company_updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from **FixtureVariable1** p
order by to_timestamp(p.company_updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-fad24857a055f5938bd9
SELECT
  a.address_line_1 AS address_street1,
  a.address_line_2 AS address_street2,
  a.city           AS address_city,
  UPPER(TRIM(a.state))   AS address_state,
  a.postal_code    AS address_zip,
  COALESCE(cc.country_code_3, UPPER(TRIM(a.country))) AS address_country,
  a.latitude       AS address_latitude,
  a.longitude      AS address_longitude
FROM __hss_acu_pm_addresses a
LEFT JOIN __hss_reference_country_code_mappings cc
  ON UPPER(TRIM(a.country)) IN (
       UPPER(TRIM(cc.country_code_2)),
       UPPER(TRIM(cc.country_code_3)),
       UPPER(TRIM(cc.country))
     )
WHERE a.address_id = @address_id;

-- fixture postgresql-fb0e4beba071bd42ffe3
SELECT
    s.item_no                               AS item_no,
    s.available_inventory_on_location       AS available_inventory,
    i.quantity                              AS shopify_quantity,
    s.description                           AS description
FROM **FixtureVariable1** s
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
INNER JOIN **FixtureVariable2** w
    ON (
         s.inventory_location_code = w.bc_inventory_location_code
         OR (s.inventory_location_code IS NULL AND w.bc_inventory_location_code = 'fixture')
       )
INNER JOIN **FixtureVariable3** i
    ON s.item_no = i.sku
    AND i.location_id = w.shopify_location_id
    AND lower(i.quantity_name) = 'fixture'
    AND (i.__status & 2) = 0
WHERE abs(s.available_inventory_on_location::numeric - i.quantity::numeric) > '{{ fixture_value }}'::numeric
  AND s.item_no > '{{ fixture_value }}'
  AND (s.__status & 7) = 0
ORDER BY s.item_no
LIMIT '{{ fixture_value }}'::int

-- fixture postgresql-fb1a92b536ae45d76bfe
select p.record_date
from __hss_syteline_fsincidents p
where p.record_date is not null
order by p.record_date desc
limit 1;

-- fixture postgresql-fb3746ff276d9aea1a9a
SELECT value AS endpoint_name
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS endpoint_version
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS credit_memo_default_date
FROM "__hsr_profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-fb37925992b265644aab
select
  s.__id as __from_id,
  b.__id,
  b.__destination_id
from "**FixtureVariable1**" s
left join lateral (
  select b.__id, b.__destination_id
  from "**FixtureVariable1**" b
  where b.order_id = s.order_id
    and b.__id <> s.__id
    and coalesce(s.__destination_id, '') = ''
    and coalesce(b.__destination_id, '') = ''
    and (b.__status & 6) = 0
    and (coalesce(nullif(b.created_at, '')::timestamptz, 'fixture'), b.fulfillment_id)
      > (coalesce(nullif(s.created_at, '')::timestamptz, 'fixture'), s.fulfillment_id)
  limit 1
) b on true

-- fixture postgresql-fb3db69e5d98d3a1a05b
SELECT c.customer_bc_no             AS customer_no,
      m.__destination_id           AS customer_id,
      LOWER(c.email)               AS email,
      'fixture'               AS key,
      COALESCE(c.channel_type, '') AS value,
      'fixture'     AS type
FROM __hss_bc_customers c
      LEFT JOIN __hss_hexasync_shopify_customers m ON c.customer_bc_no = m.customer_no
WHERE c.customer_bc_no = @customer_bc_no

-- fixture postgresql-fb4d122e4465c5081121
SELECT id FROM __hss_magento_ar_invoice_payment ORDER BY CAST(id AS int) DESC LIMIT 1

-- fixture postgresql-fb58c76bd3f1da115894
SELECT 
  a.attribute_value as tariff_surcharge_amount,
  i.id as tariff_surcharge_item_id
FROM __hss_magento_salesorder v
LEFT JOIN __hss_mgt_sales_order_extension_attributes a 
    ON v.id = a.entity_id and a.attribute_name = 'fixture'
LEFT JOIN __hss__mapping_sales_order_attributes m 
    ON a.attribute_name = m.magento_sales_order_attribute 
LEFT JOIN __hss_netsuite_noninventoryitem i 
    ON i.itemid = m.netsuite_sales_order_attribute_desc
where v.__id = @__id and (m.__status & 2) = 0

-- fixture postgresql-fb96db5022253364d526
select to_char(to_timestamp(p.updated_at, 'fixture') - interval '{{ fixture_value }}', 'fixture') as updated_at
from __hss_spf_companies p
order by to_timestamp(p.updated_at, 'fixture') desc
limit 1;

-- fixture postgresql-fc1543bc21954d77d36e
SELECT v.id, v.order_id, v.product_id, v.name, v.price, v.total_discount
FROM hss_shopify_so_line_item v
LEFT JOIN hss_shopify_sales_order s ON v.order_id = s.id
WHERE 
  s.__id = @hss_id::uuid

-- fixture postgresql-fc372570772fa8419ad0
select 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
from "__hss_ms_bc_item_stock" s
left join "__hss_shopify_product_variants" t on t.sku = s.item_no and (t.__status & 2) = 0
left join "__hss_shopify_products" p on p.id = t.product_id and p.__status & 2 = 0

-- fixture postgresql-fc390e501a893bf09211
SELECT c.admin_id AS owner_id
FROM **FixtureVariable1** v
      LEFT JOIN **FixtureVariable2** c
            ON c.external_id = v.company_ext_id
WHERE v.__id = @__id

-- fixture postgresql-fc7dd063bbc80aeb7857
SELECT m.bc_sales_code AS bc_sales_code,
       sc.id           AS catalog_id,
       sc.title        AS catalog_title
FROM schema_sales_code_catalog_mapping m
      LEFT JOIN __hss_shopify_catalogs sc
                ON sc.id = m.shopify_catalog_id AND LOWER(sc.status) = 'fixture'

-- fixture postgresql-fc9da4844b6f4d55b48a
SELECT (SELECT pv.product_admin_gid
        FROM __hss_shopify_product_variants pv
        WHERE pv.sku = v.sku AND (pv.__status & 2) = 0
        ORDER BY pv.__id
        LIMIT 1) AS owner_id
FROM __hss_hs_spf_product_metafields v
WHERE v.__id = @__id

-- fixture postgresql-fca1a867c785ed032ed5
select 
  s.__id                                AS __from_id,
  s.__id,
  m.magento_source_id 					       AS __destination_id
from "__hss_netsuite_iteminventory" s
left join "__hss_warehouse_mapping" m on s.location_id = m.netsuite_warehouse_id

-- fixture postgresql-fcbd5107e18a9e53c8e2
SELECT to_char(last_modified_date_time::timestamptz - interval 'fixture', 'fixture') as last_modified_date_time FROM __hss_acu_spf_shipments ORDER BY last_modified_date_time::timestamptz DESC LIMIT 1

-- fixture postgresql-fcc0938a8882614a91f1
SELECT CASE
        WHEN email IN (SELECT email
                        FROM **FixtureVariable1**
                        WHERE active = '1'
                        GROUP BY email
                        HAVING COUNT(email) > 1)
          THEN '1'
        ELSE '1'
        END AS is_duplicated_entity,
      email,
      customer_no
FROM **FixtureVariable2**
WHERE __id = @__id

-- fixture postgresql-fcc5e466716bcbe540b4
SELECT value AS limit
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';
SELECT value AS sleep
FROM "__hss__profile_settings"
WHERE UPPER(area) = 'fixture' AND UPPER(key) = 'fixture';

-- fixture postgresql-fcea39e2c5f392621713
SELECT COALESCE(psp.unit_price, '1') AS price
FROM **FixtureVariable1** psp
      LEFT JOIN **FixtureVariable2** m
                ON psp.sales_code = m.bc_sales_code
                  AND LOWER(m.bc_is_default_price) = 'fixture'
WHERE psp.item_no = @item_no
  AND m.bc_sales_code IS NOT NULL

-- fixture postgresql-fcf195f878c4983e78ec
SELECT
    v.shipping_lines_source,
    v.shipping_lines_code,
    v.source_name,
    v.fulfillments_service
FROM __hss_spf_acu_sales_order_details v
where v.order_name = @order_name

-- fixture postgresql-fd0c3d2a391c76962ee1
SELECT s.value AS default_payment_terms_code
FROM __hss_profile_settings s
WHERE UPPER(s.area) = 'fixture'
  AND UPPER(s.key) = 'fixture'
LIMIT 1

-- fixture postgresql-fd2f92b0e8047e207466
SELECT sc.company_ext_id AS so_header_customer_no,
       CASE WHEN v.customer_contact_company_id <> '' AND sc.__id IS NULL THEN 'fixture' END AS ignore_note
FROM "__hss_shopify_sales_order" v
      LEFT JOIN "__hss_hexasync_shopify_companies" sc
                ON sc.__destination_id = v.customer_contact_company_id
WHERE v.__id = @__id

-- fixture postgresql-fd3a03bec670824c7314
WITH ConfirmedShipLines AS (
  SELECT
    sl.order_type,
    sl.order_nbr,
    sl.order_line_nbr,
    SUM(CAST(NULLIF(sl.shipped_qty, '') AS NUMERIC)) AS shipped_qty
  FROM "**FixtureVariable1**" sl
  JOIN "**FixtureVariable2**" sh
    ON sh.shipment_nbr = sl.shipment_nbr
  AND UPPER(sh.status) = 'fixture'
  WHERE NULLIF(sl.order_type, '') IS NOT NULL
    AND NULLIF(sl.order_nbr, '') IS NOT NULL
    AND NULLIF(sl.order_line_nbr, '') IS NOT NULL
  GROUP BY
    sl.order_type,
    sl.order_nbr,
    sl.order_line_nbr
)
SELECT
  l.order_type,
  l.order_nbr,
  CAST(COUNT(*) AS VARCHAR) AS line_count,
  CAST(SUM(CASE
    WHEN LOWER(COALESCE(NULLIF(l.completed, ''), 'fixture')) IN ('fixture', '1')
    THEN 1 ELSE 0
  END) AS VARCHAR) AS completed_line_count,
  CAST(SUM(CASE
    WHEN COALESCE(cs.shipped_qty, 0) >= CAST(NULLIF(l.quantity, '') AS NUMERIC)
    THEN 1 ELSE 0
  END) AS VARCHAR) AS shipment_completed_line_count
FROM "**FixtureVariable3**" l
LEFT JOIN ConfirmedShipLines cs
  ON cs.order_type = l.order_type
AND cs.order_nbr = l.order_nbr
AND cs.order_line_nbr = l.line_nbr
WHERE NULLIF(l.order_type, '') IS NOT NULL
  AND NULLIF(l.order_nbr, '') IS NOT NULL
GROUP BY
  l.order_type,
  l.order_nbr

-- fixture postgresql-fd67f4c0f4d65817a70f
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spf_acu_sales_order_details" s
left join "__hss_acu_customer_primary_contacts" t on lower(t.email) = lower(s.email)

-- fixture postgresql-fe023fe7821f8d33ad8f
SELECT comment AS last_comment
FROM **FixtureVariable1**
ORDER BY collected_timestamp DESC
LIMIT 1;

-- fixture postgresql-fe413fd16322e53ec3bc
SELECT 
  s.order_id,
  array_to_string(array_remove(array[
    CASE
      WHEN c.__id IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND (c.customer_bc_no IS NULL OR c.customer_bc_no = '') THEN 'fixture' || s.email || 'fixture' || c.customer_bc_no || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND sc.company_no IS NOT NULL AND (sc.company_name IS NULL OR sc.company_name = '') THEN 'fixture' || s.email || 'fixture' || sc.company_no || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN c.__id IS NOT NULL AND COALESCE(c.bill_to_customer_no, c.customer_bc_no) IS NULL THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_address1 IS NULL THEN 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.email !~* 'fixture' THEN 'fixture' || s.email || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.customer_phone !~* 'fixture' THEN 'fixture' || s.customer_phone || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.billing_address_phone !~* 'fixture' THEN 'fixture' || s.billing_address_phone || 'fixture'
      ELSE NULL
    END,
    CASE
      WHEN s.shipping_address_phone !~* 'fixture' THEN 'fixture' || s.shipping_address_phone || 'fixture'
      ELSE NULL
    END
  ], NULL), E'fixture') AS error_message_missing_customer
FROM __hss_shopify_maileg_sales_orders s
LEFT JOIN __hss_bc_customers c ON lower(s.email) = lower(c.email)
LEFT JOIN __hss_hexasync_shopify_companies sc ON sc.company_no = COALESCE(c.bill_to_customer_no, c.customer_bc_no) 
WHERE s.__id = @hss_id::uuid

-- fixture postgresql-fe8acd01d09ce7e3e42c
SELECT
  v.item_no                                                           AS sku,
  v.available_inventory_on_location::numeric                          AS quantity,
  w.shopify_location_id                                               AS location_id
FROM __hss_ms_bc_item_stock v
LEFT JOIN schema_warehouse_mapping w
      ON COALESCE(@inventory_location_code, 'fixture') = w.bc_inventory_location_code
where v.item_no = @item_no

-- fixture postgresql-feb83f6eb43a4bd21674
SELECT so.__id                                                                AS __from_id,
      so.__id,
      CASE WHEN COALESCE(cctm1.customer_number, cctm2.customer_number) IS NOT NULL THEN so.__id END            AS __destination_id,
      CASE
        WHEN LOWER(so.payment_gateway_names) LIKE 'fixture' AND so.shipping_address_country_code = 'fixture' THEN '1'
        ELSE COALESCE(cctm1.customer_number, cctm2.customer_number) END                                        AS customer_number
FROM __hss_shopify_maileg_sales_orders so
      LEFT JOIN country_customer_taxes_mapping cctm1 ON so.shipping_address_country_code = cctm1.country_code
      LEFT JOIN country_customer_taxes_mapping cctm2 ON so.billing_address_country_code = cctm2.country_code

-- fixture postgresql-ff087d78eb69d67e3b4c
SELECT item_no
FROM __hss_audit_available_inventory_mismatch
WHERE (__status & 2) = 0
  AND __last_seen >= (SELECT COALESCE(MAX(collected_timestamp::bigint), 0) - 100000
                      FROM __hss_audit_available_inventory_mismatch_summary)
ORDER BY item_no;

-- fixture postgresql-ff3e2f59577858786e3a
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_id = s.order_id

-- fixture postgresql-ff777c08b86957366061
SELECT v.app_id as order_app_id
FROM __hss_spf_sales_orders_apps v
where v.order_id = @order_id

-- fixture postgresql-ff9c808c9b3941ef9f60
SELECT a.customer_no,
      a.type,
      CASE
        WHEN c.bill_to_customer_no IS NOT NULL AND c.bill_to_customer_no != c.customer_bc_no
          THEN CONCAT('fixture', c.customer_bc_no)
        ELSE CONCAT('fixture', c.customer_bc_no)
        END         AS code,
      a.name,
      LOWER(c.email) AS email,
      c.active,
      t.name        AS payment_term_title,
      t.id          AS payment_term_id,
      CASE WHEN c.customer_bc_no IN (SELECT customer_no FROM exclude_sync_customers) THEN '1' ELSE '1' END AS excluded
FROM __hss_bc_customer_addresses a
      LEFT JOIN __hss_shopify_payment_terms t
                ON t.name = 'fixture'
      LEFT JOIN __hss_bc_customers c
                ON c.customer_bc_no = a.customer_no
WHERE a.customer_no = @customer_no

-- fixture postgresql-ffcc802b6ced6685c29b
SELECT v.__id
FROM __hss_netsuite_company v
where v.__status & (2|4) = 0
  AND LOWER(v.email) = LOWER(@email);

-- fixture postgresql-ffff5198a92326031610
select max(shopify_updated_at) as last_updated_at
from __hsr_product_vendor_report

