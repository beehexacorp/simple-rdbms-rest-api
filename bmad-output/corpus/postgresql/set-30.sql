-- fixture postgresql-028e3ab9faffb4d4b8c1
-- fixture
SELECT MAX(amis_id) AS amis_id
FROM "**FixtureVariable1**"
WHERE sapo_id = @sapo_user_id;

-- fixture postgresql-02f24ec9b9062c7b0b07
SELECT 
    o.__id                AS __from_id,
    l.__id,
    l.__destination_id
FROM __hss_sapo_return_order_line l
INNER JOIN __hss_sapo_return_order o on o.id = l.order_id
WHERE o.__id =  @__id;

-- fixture postgresql-036d0b55acdd7caa37bc
-- fixture
SELECT
  sku,
  packsize,
  packsize_quantity,
  inventory_item_id,
  inventory_item_code,
  sale_description,
  inventory_item_name,
  unit_price,
  sale_account,
  discount_account,
  cogs_account,
  inventory_account,
  unit_id,
  unit_name,
  convert_rate,
  is_main_unit,
  convert_rate_equals_packsize
FROM "**FixtureVariable1**"
WHERE sku = ANY (SELECT jsonb_array_elements_text(@skus::jsonb))
  AND is_active = '1'
  AND (is_main_unit = '1' OR convert_rate_equals_packsize = '1');

-- fixture postgresql-038ac3d12fd232cb5c40
SELECT
  o.__id              AS __from_id,
  a.__id              AS __id,
  a.account_object_id AS __destination_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** s ON o.customer_id = s.id
LEFT JOIN **FixtureVariable3** a ON a.account_object_code = s.code AND s.__destination_id = a.account_object_id
WHERE s.__destination_id != '{}'

-- fixture postgresql-03abb153779980562ad0
UPDATE __hss_sapo_customers
SET 
  __destination_id = @account_object_id,
  __status = 0
WHERE code = @account_object_code;
SELECT @account_object_code as code

-- fixture postgresql-0b7fe191f3964fb96b49
WITH src AS (
  SELECT
    v.sku,
    v.id                                                                  AS variant_id,
    v.packsize,
    CASE WHEN v.packsize = 'fixture' THEN '1' ELSE v.packsize_quantity END  AS packsize_quantity,
    v.output_vat_rate,
    p.inventory_item_id,
    p.inventory_item_code,
    p.inventory_item_name,
    p.sale_description,
    p.unit_price,
    p.sale_account,
    p.discount_account,
    p.cogs_account,
    p.inventory_account,
    u.unit_id,
    u.unit_name,
    u.convert_rate,
    CASE WHEN u.convert_rate = '1' THEN '1' ELSE '1' END                  AS is_main_unit,
    -- fixture
    CASE WHEN v.packsize <> 'fixture'
          AND CASE WHEN u.convert_rate ~ 'fixture' THEN u.convert_rate::numeric END
            = CASE WHEN v.packsize_quantity ~ 'fixture' THEN v.packsize_quantity::numeric END
         THEN '1' ELSE '1' END                                            AS convert_rate_equals_packsize,
    (u.unit_id = p.unit_id)                                               AS is_product_unit
  FROM "__hss_sapo_products_variants" v
  JOIN "__hss_misa_amis_products" p
    ON p.inventory_item_code = COALESCE(v.packsize_root_sku, v.sku)
   AND p.__status & (2|4) = 0
  JOIN "__hss_misa_amis_product_unit_mapping" u
    ON u.inventory_item_code = p.inventory_item_code
   AND u.__status & (2|4) = 0
   -- fixture
   -- fixture
   AND u.unit_id IS NOT NULL
  WHERE v.status = 'fixture'
    AND v.sku >= @last_sku
),
-- fixture
-- fixture
-- fixture
want AS (
  SELECT DISTINCT ON (sku, convert_rate)
    sku, variant_id, packsize, packsize_quantity, output_vat_rate,
    inventory_item_id, inventory_item_code, inventory_item_name, sale_description, unit_price,
    sale_account, discount_account, cogs_account, inventory_account,
    unit_id, unit_name, convert_rate, is_main_unit, convert_rate_equals_packsize,
    '1' AS is_active
  FROM src
  WHERE is_main_unit = '1' OR convert_rate_equals_packsize = '1'
  ORDER BY sku, convert_rate, is_product_unit DESC NULLS LAST, unit_id
),
cur AS (
  SELECT *
  FROM "__hss_sapo_misa_amis_product_unit_map"
  WHERE is_active = '1' AND __status & 2 = 0
    AND sku >= @last_sku
),
diff AS (
  SELECT w.*, false AS __is_removed
  FROM want w
  WHERE NOT EXISTS (
    SELECT 1 FROM cur c
    WHERE c.sku = w.sku AND c.convert_rate = w.convert_rate
      AND (c.variant_id, c.packsize, c.packsize_quantity, c.output_vat_rate,
           c.inventory_item_id, c.inventory_item_code, c.inventory_item_name, c.sale_description,
           c.unit_price, c.sale_account, c.discount_account, c.cogs_account, c.inventory_account,
           c.unit_id, c.unit_name, c.is_main_unit, c.convert_rate_equals_packsize)
          IS NOT DISTINCT FROM
          (w.variant_id, w.packsize, w.packsize_quantity, w.output_vat_rate,
           w.inventory_item_id, w.inventory_item_code, w.inventory_item_name, w.sale_description,
           w.unit_price, w.sale_account, w.discount_account, w.cogs_account, w.inventory_account,
           w.unit_id, w.unit_name, w.is_main_unit, w.convert_rate_equals_packsize)
  )
  UNION ALL
  -- fixture
  SELECT
    c.sku, c.variant_id, c.packsize, c.packsize_quantity, c.output_vat_rate,
    c.inventory_item_id, c.inventory_item_code, c.inventory_item_name, c.sale_description, c.unit_price,
    c.sale_account, c.discount_account, c.cogs_account, c.inventory_account,
    c.unit_id, c.unit_name, c.convert_rate, c.is_main_unit, c.convert_rate_equals_packsize,
    '1' AS is_active,
    true AS __is_removed
  FROM cur c
  WHERE NOT EXISTS (
    SELECT 1 FROM want w WHERE w.sku = c.sku AND w.convert_rate = c.convert_rate
  )
)
SELECT *
FROM diff
WHERE (sku, convert_rate) > (@last_sku, @last_convert_rate)
ORDER BY sku, convert_rate
LIMIT {{ fixture_value }}

-- fixture postgresql-0b9d511b2af2fdd77dd6
-- fixture
SELECT
  MAX(amis_warehouse_id)   AS stock_id,
  MAX(amis_warehouse_code) AS stock_code,
  MAX(amis_warehouse_name) AS stock_name,
  MAX(amis_debit_account)  AS debit_account,
  MAX(amis_credit_account) AS credit_account,
  MAX(amis_debit_account)  AS discount_account,
  MAX(amis_cost_account)   AS cost_account,
  MAX(amis_stock_account)  AS stock_account,
  MAX(amis_vat_account)    AS vat_account
FROM "__hss_warehouses_mappings"
WHERE sapo_warehouse_id = @location_id
  AND amis_debit_account IS NOT NULL
  AND amis_debit_account <> '';

-- fixture postgresql-0dd5dedb765375b07315
SELECT
o.__id AS __from_id,
a.__id,
a.__destination_id,
a.account_object_id,
a.account_object_name,
a.account_object_code
FROM __hss_misa_amis_customer a
INNER JOIN __hss_sapo_customers s on a.account_object_code = s.code
INNER JOIN __hss_sapo_return_order o on o.customer_id = s.id
WHERE o.__id =  @__id

-- fixture postgresql-0f15ece146dfd1bcdb04
SELECT
  s."key" AS source_name,
  TRIM(s."value") AS account_code,
  c.account_object_id,
  c.account_object_name,
  c.account_object_code,
  c.address,
  c.company_tax_code
FROM "**FixtureVariable1**" s
LEFT JOIN __hss_misa_amis_customer c ON c.account_object_code = TRIM(s."value")
WHERE s.area = 'fixture'
  AND LOWER(TRIM(s."key")) = LOWER(TRIM(@source_name))
  AND s.__status & (2|4) = 0
LIMIT 1

-- fixture postgresql-12ac1d57ce7b35fbc907
SELECT
  o.__id AS __from_id,
  w.__id,
  w.amis_branch_id AS __destination_id
FROM __hss_sapo_sales_voucher o
LEFT JOIN __hss_warehouses_mappings w
  ON w.sapo_warehouse_id = o.location_id
  AND w.amis_debit_account IS NOT NULL AND w.amis_debit_account != ''

-- fixture postgresql-12edc042f760a206eb54
select modified_on
from __hss_sapo_customers p
where p.modified_on is not null
order by p.modified_on desc
limit 1;

-- fixture postgresql-15bb38c4cd14f14f5110
UPDATE __hss_sapo_sales_voucher
SET __destination_id = 'fixture'
WHERE __id::text = @sapo_order_id;
UPDATE __hss_sapo_sales_voucher
SET __status = '1'
WHERE __id::text = @sapo_order_id;
SELECT __destination_id FROM __hss_sapo_sales_voucher WHERE __id::text = @sapo_order_id LIMIT 1;

-- fixture postgresql-15dfb86d2b30908b7127
WITH s AS (
  SELECT
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'   THEN "value" END), ''), '1')      AS open_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture' THEN "value" END), ''), '1')      AS issued_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'            THEN "value" END), ''), 'fixture') AS mode,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), ''), '1')::int AS max_rows,
    COALESCE(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), '')            AS app_id
  FROM "__hss__profile_settings"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
m AS (
  SELECT r.dw_voucher_request_id, r.org_refid, r.voucher_type, r.refdate,
         r.voucher_request_status, r.app_info_config_id,
         COALESCE(NULLIF(res.refno, ''), o.code) AS org_refno,
         o.reference_number,
         COALESCE(o.__destination_id, '')        AS sapo_destination_id,
         s.open_st, s.mode, s.max_rows,
         string_to_array(s.open_st, ',')   AS open_arr,
         string_to_array(s.issued_st, ',') AS issued_arr
  FROM "__hss_misa_amis_so_request" r
  CROSS JOIN s
  JOIN "__hss_misa_amis_org_ref_id_resolver" res
    ON res.org_ref_id = r.org_refid
  LEFT JOIN "__hss_sapo_sales_order" o
    ON o.__id::text = res.item_id
  WHERE COALESCE(NULLIF(res.refno, ''), o.code) IS NOT NULL
    AND COALESCE(r.refdate, '') <> ''
    AND s.app_id <> ''
    AND r.app_info_config_id = s.app_id
),
g AS (
  SELECT org_refno,
         COUNT(*)                                                        AS group_total,
         COUNT(*) FILTER (WHERE voucher_request_status = ANY(issued_arr)) AS group_issued
  FROM m
  GROUP BY org_refno
),
c AS (
  SELECT m.*, g.group_total, g.group_issued,
         ROW_NUMBER() OVER (PARTITION BY m.org_refno
                            ORDER BY m.refdate, m.dw_voucher_request_id) AS rn
  FROM m
  JOIN g ON g.org_refno = m.org_refno
  WHERE m.voucher_request_status = ANY(m.open_arr)
    -- fixture
    -- fixture
    AND g.group_issued = 0
    -- fixture
    -- fixture
)
SELECT
  c.dw_voucher_request_id,
  c.org_refid,
  c.org_refno,
  c.reference_number,
  c.voucher_type,
  c.refdate,
  -- fixture
  -- fixture
  to_char((c.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS from_date,
  to_char((c.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS to_date,
  c.group_total::text  AS group_total,
  c.group_issued::text AS group_issued,
  c.app_info_config_id,
  c.open_st            AS open_status,
  c.mode
FROM c
-- fixture
WHERE c.rn = 1
ORDER BY c.refdate, c.org_refno
LIMIT (SELECT max_rows FROM s)

-- fixture postgresql-17d4784bacc5aa5298f6
SELECT 
o.__id AS __from_id,
a.__id,
a.__destination_id,
a.account_object_id,
a.account_object_name,
a.account_object_code
FROM __hss_misa_amis_customer a 
INNER JOIN __hss_sapo_customers s on a.account_object_code = s.code
INNER JOIN __hss_sapo_return_order o on o.customer_id = s.id
WHERE o.__id =  any(@Ids)

-- fixture postgresql-17def9dc830769addc87
SELECT
  o.__id                AS __from_id,
  l.__id,
  l.__destination_id
FROM __hss_sapo_fulfilled_sales_order_line l
LEFT JOIN __hss_sapo_sales_voucher o ON o.id = l.order_id

-- fixture postgresql-18c496b79eb841027c3a
WITH s AS (
  SELECT
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'   THEN "value" END), ''), '1')      AS open_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture' THEN "value" END), ''), '1')      AS issued_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'            THEN "value" END), ''), 'fixture') AS mode,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), ''), '1')::int AS max_rows,
    COALESCE(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), '')            AS app_id
  FROM "__hss__profile_settings"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
-- fixture
-- fixture
-- fixture
m AS (
  SELECT r.dw_voucher_request_id, r.org_refid, r.org_refno, r.voucher_type, r.refdate,
         r.voucher_request_status, r.app_info_config_id,
         s.open_st, s.mode, s.max_rows,
         string_to_array(s.open_st, ',')   AS open_arr,
         string_to_array(s.issued_st, ',') AS issued_arr
  FROM "__hss_misa_amis_sv_request" r
  CROSS JOIN s
  WHERE COALESCE(r.org_refno, '') <> ''
    AND COALESCE(r.refdate, '') <> ''
    AND s.app_id <> ''
    AND r.app_info_config_id = s.app_id
),
g AS (
  SELECT org_refno,
         COUNT(*)                                                        AS group_total,
         COUNT(*) FILTER (WHERE voucher_request_status = ANY(issued_arr)) AS group_issued
  FROM m
  GROUP BY org_refno
),
c AS (
  SELECT m.*, g.group_total, g.group_issued,
         ROW_NUMBER() OVER (PARTITION BY m.org_refno
                            ORDER BY m.refdate, m.dw_voucher_request_id) AS rn
  FROM m
  JOIN g ON g.org_refno = m.org_refno
  WHERE m.voucher_request_status = ANY(m.open_arr)
    -- fixture
    -- fixture
    AND g.group_issued = 0
    -- fixture
    AND EXISTS (
      SELECT 1 FROM "__hss_misa_amis_org_ref_id_resolver" res
      WHERE res.org_ref_id = m.org_refid
    )
)
SELECT
  c.dw_voucher_request_id,
  c.org_refid,
  c.org_refno,
  c.voucher_type,
  c.refdate,
  -- fixture
  -- fixture
  to_char((c.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS from_date,
  to_char((c.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS to_date,
  c.group_total::text  AS group_total,
  c.group_issued::text AS group_issued,
  c.app_info_config_id,
  c.open_st            AS open_status,
  c.mode
FROM c
-- fixture
WHERE c.rn = 1
ORDER BY c.refdate, c.org_refno
LIMIT (SELECT max_rows FROM s)

-- fixture postgresql-19783defdf5871bfb941
SELECT
  s.__id AS __from_id,
  v.__id,
  v.id AS __destination_id
FROM __hss_misa_amis_product_stock s
INNER JOIN __hss_sapo_products_variants v
  ON v.sku = s.inventory_item_code
  AND v.status = 'fixture'

-- fixture postgresql-19ac707cfd2abcc5be94
SELECT umap.inventory_item_code, 'fixture' AS source
FROM **FixtureVariable1** umap
WHERE umap.inventory_item_code = @sku
  AND umap.convert_rate::double precision = 1
UNION ALL
SELECT umap.inventory_item_code, 'fixture' AS source
FROM **FixtureVariable2** v
INNER JOIN **FixtureVariable1** umap
  ON umap.inventory_item_code = v.sku
  AND umap.convert_rate::double precision = NULLIF(@packsize_quantity, '')::double precision
WHERE v.id::text = NULLIF(@packsize_root_id, '')

-- fixture postgresql-19ed32819ab0b8a287d3
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_misa_amis_customer" s
left join "__hss_sapo_customers" t on t.code = s.account_object_code

-- fixture postgresql-1a779568cd976036ebf6
-- fixture
-- fixture
-- fixture
SELECT
  o.__id                                                                        AS __from_id,
  m.__id,
  CASE WHEN m.__id IS NOT NULL AND (m.packsize = 'fixture' OR pk.__id IS NOT NULL)
       THEN m.inventory_item_code ELSE NULL END                                 AS __destination_id
FROM "__hss_sapo_sales_order" o
LEFT JOIN "__hss_sapo_sales_order_line" l ON l.order_id = o.id
LEFT JOIN "__hss_sapo_misa_amis_product_unit_map" m
  ON m.sku = l.sku AND m.is_main_unit = '1' AND m.is_active = '1'
LEFT JOIN "__hss_sapo_misa_amis_product_unit_map" pk
  ON pk.sku = l.sku AND pk.convert_rate_equals_packsize = '1' AND pk.is_active = '1'

-- fixture postgresql-1b2292eab25d957fe199
SELECT
  s."key" AS source_name,
  TRIM(s."value") AS account_code,
  c.account_object_id,
  c.account_object_name,
  c.account_object_code,
  c.address,
  c.company_tax_code
FROM "__hss__profile_settings" s
LEFT JOIN __hss_misa_amis_customer c ON c.account_object_code = TRIM(s."value")
WHERE s.area = 'fixture'
  AND LOWER(TRIM(s."key")) = LOWER(TRIM(@source_name))
  AND s.__status & (2|4) = 0
LIMIT 1

-- fixture postgresql-1d4330c70e497a70e1c8
SELECT 
    r.*,
    array_to_string(
          array [
                      case when r.customer_code is null and r.order_status = 'fixture' then '{}' end,
                      case when p.inventory_item_code is null and r.order_status = 'fixture' then '{}'end,
                      case when r.line_id is null and r.order_status = 'fixture' then '{}'end,
                      case when u.unit_name is null then '{}'end,
                      case when u.unit_name is null then '{}'end,
                      case when r.order_status <> 'fixture'  then  '{}' end
              ],
              concat(chr(13), chr(10))
          )  as issues,
    u.unit_name as unit,
    m.unit_name             as main_unit,
    p.inventory_item_code   AS amis_sku
FROM(
      SELECT 
              o.id                    AS order_id,
              o.code                  AS order_code,
              o.status                AS order_status,
              l.id                    AS line_id,
              o.__destination_id      AS order_des_id,
              ac.account_object_code  AS customer_code,
              v.sku                   AS sapo_sku,
              o.created_on,
              o.modified_on,
              case 
                when v.packsize = 'fixture' 
                then '1' else v.packsize_quantity 
                end 
                as packsize_quantity,
              case 
                when v.packsize_root_sku is null  
                then v.sku else v.packsize_root_sku
                end 
                as root_sapo_sku 
          FROM __hss_sapo_sales_voucher o
          LEFT JOIN __hss_sapo_customers sc ON o.customer_id = sc.id
          LEFT JOIN __hss_misa_amis_customer ac ON sc.code = ac.account_object_code
          LEFT JOIN __hss_sapo_fulfilled_sales_order_line l ON o.id = l.order_id
          LEFT JOIN __hss_sapo_products_variants v ON l.sku = v.sku AND v.status = 'fixture'
          ) r 
LEFT JOIN __hss_misa_amis_products p ON r.root_sapo_sku = p.inventory_item_code
LEFT JOIN __hss_misa_amis_product_unit_mapping m ON m.inventory_item_code = p.inventory_item_code AND m.convert_rate = '1'
LEFT JOIN __hss_misa_amis_product_unit_mapping u ON u.inventory_item_code = p.inventory_item_code AND u.convert_rate::DOUBLE PRECISION =  r.packsize_quantity::DOUBLE PRECISION
WHERE r.order_des_id is null
      and ((@created_on = '' and @modified_on = '') 
      or ( r.created_on > @created_on) 
      or (r.created_on = @created_on and r.modified_on > @modified_on))  
ORDER BY r.order_id
LIMIT @__limit;

-- fixture postgresql-20ae2cb292bc1bd12624
SELECT
  key,
  value
FROM **FixtureVariable1** v
WHERE v.area = 'fixture'
  AND v.__status & (2|4) = 0

-- fixture postgresql-252534e80016762056c2
UPDATE __hss_sapo_customers
SET __destination_id = @amis_customer_id
WHERE __id::text = @sapo_customer_id;
UPDATE __hss_sapo_customers
SET __status = '1'
WHERE __id::text = @sapo_customer_id;
SELECT __destination_id FROM __hss_sapo_customers WHERE __id::text = @sapo_customer_id LIMIT 1;

-- fixture postgresql-2737f55542b0961a6f48
SELECT 
  @org_ref_id AS org_ref_id
WHERE NOT EXISTS (
  SELECT 1
  FROM __hss_misa_amis_org_ref_id_resolver r
  WHERE r.org_ref_id = @org_ref_id and r.object_id = @object_id
)

-- fixture postgresql-2c303240437135627a5e
-- fixture
SELECT
  sku,
  packsize,
  packsize_quantity,
  inventory_item_id,
  inventory_item_code,
  sale_description,
  inventory_item_name,
  unit_price,
  sale_account,
  discount_account,
  cogs_account,
  inventory_account,
  unit_id,
  unit_name,
  convert_rate,
  is_main_unit,
  convert_rate_equals_packsize
FROM "__hss_sapo_misa_amis_product_unit_map"
WHERE sku = ANY (SELECT jsonb_array_elements_text(@skus::jsonb))
  AND is_active = '1'
  AND (is_main_unit = '1' OR convert_rate_equals_packsize = '1');

-- fixture postgresql-2d4d40025aac18fe0629
SELECT 
    s.sku,
    s.packsize_quantity,
    m.convert_rate,
    'fixture' AS mapping_status
FROM __hss_sapo_variant_unit s
INNER JOIN __hss_misa_amis_product_unit_mapping m on s.sku = m.inventory_item_code
UNION ALL
SELECT 
    m.inventory_item_code,
    s.packsize_quantity,
    m.convert_rate,
    CASE    WHEN s.packsize_quantity is not null THEN 'fixture'
            ELSE 'fixture' END AS mapping_status
FROM __hss_misa_amis_product_unit_mapping m
INNER JOIN __hss_sapo_variant_unit s on s.packsize_root_sku = m.inventory_item_code AND s.packsize_quantity::double precision > 1 AND m.convert_rate::double precision > 1 AND s.packsize_quantity::double precision <> m.convert_rate::double precision 
UNION ALL
SELECT 
    s.sku,
    s.packsize_quantity,
    m.convert_rate,
    CASE    WHEN m.convert_rate is not null THEN 'fixture'
            ELSE 'fixture' END AS mapping_status
FROM __hss_sapo_variant_unit s
LEFT JOIN __hss_misa_amis_product_unit_mapping m on s.packsize_root_sku = m.inventory_item_code AND s.packsize_quantity::double precision > 1 AND m.convert_rate::double precision > 1 AND s.packsize_quantity::double precision <> m.convert_rate::double precision

-- fixture postgresql-3129a87bedf51ed45339
SELECT
  d.__id AS __from_id,
  s.__id,
  s.__destination_id
FROM **FixtureVariable1** d
JOIN **FixtureVariable2** s ON s.__destination_id = d.account_object_id

-- fixture postgresql-32fcf2dd930014eac027
SELECT
  o.__id AS __from_id,
  c.__id,
  c.account_object_id AS __destination_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** m ON m.sapo_id = o.assignee_id
LEFT JOIN **FixtureVariable3** c
  ON c.account_object_code = m.amis_id
  AND c.is_employee = 'fixture'

-- fixture postgresql-33c15de1208f21e066f3
SELECT
  s.__id          AS __from_id,
  s.__id          AS __id,
  s.__id::text    AS __destination_id
FROM **FixtureVariable1** s
WHERE (s.__status & 2) = 0

-- fixture postgresql-36c8434d837c25f0a5af
SELECT SUM(CAST(s2.quantity_balance AS DECIMAL)) AS quantity_balance
FROM **FixtureVariable1** curr
INNER JOIN **FixtureVariable1** s2
  ON s2.inventory_item_code = curr.inventory_item_code
  AND s2.stock_id = curr.stock_id
  AND (s2.__status & 2) = 0
WHERE curr.__id = @__id

-- fixture postgresql-38a7a7ed8e6575bd23c4
SELECT
  o.__id              AS __from_id,
  a.__id              AS __id,
  a.account_object_id AS __destination_id
FROM __hss_sapo_sales_voucher o
LEFT JOIN __hss_sapo_customers s ON o.customer_id = s.id
LEFT JOIN __hss_misa_amis_customer a ON a.account_object_code = s.code AND s.__destination_id = a.account_object_id
WHERE s.__destination_id != '{}'

-- fixture postgresql-3b1a2a34eaf5d534842f
select modified_on
from __hss_sapo_products_variants p
where p.modified_on is not null
order by p.modified_on desc
limit 1;

-- fixture postgresql-3ba506fbab8457148b0f
SELECT
  amis_branch_id,
  amis_branch_name,
  amis_warehouse_code,
  amis_warehouse_id,
  amis_warehouse_name,
  amis_cost_account,
  amis_credit_account,
  amis_debit_account,
  amis_stock_account
FROM "**FixtureVariable1**"
WHERE sapo_warehouse_id = @location_id
  AND amis_debit_account IS NOT NULL
  AND amis_debit_account <> '';

-- fixture postgresql-3c58a7f36c72932c88fb
SELECT
  o.__id AS __from_id,
  p.__id,
  p.inventory_item_code AS __destination_id
FROM **FixtureVariable1** o
INNER JOIN **FixtureVariable2** ps ON ps.area = 'fixture' AND ps.key = 'fixture'
INNER JOIN **FixtureVariable3** p
  ON p.inventory_item_code = ps.value
  AND p.__status & (2|4) = 0

-- fixture postgresql-3ce7d3a683917452c9e6
SELECT
  o.__id              AS __from_id,
  a.__id              AS __id,
  a.account_object_id AS __destination_id
FROM __hss_sapo_sales_order o
LEFT JOIN __hss_sapo_customers s ON o.customer_id = s.id
LEFT JOIN __hss_misa_amis_customer a ON a.account_object_code = s.code AND s.__destination_id = a.account_object_id
WHERE s.__destination_id != '{}'

-- fixture postgresql-42a57cac3cb61c24b7a9
SELECT
  id AS line_id,
  sku,
  quantity,
  price,
  line_amount,
  discount_rate,
  discount_amount,
  unit,
  tax_rate,
  tax_amount
FROM "**FixtureVariable1**"
WHERE order_id = @order_id
ORDER BY length(id), id;

-- fixture postgresql-43168c7e39fe6b02dc9f
WITH s AS (
  SELECT COALESCE(NULLIF(MAX("value"), ''), '1')::numeric AS ttl_hours
  FROM "**FixtureVariable1**"
  WHERE area = 'fixture' AND "key" = 'fixture'
    AND __status & (2|4) = 0
),
l AS (
  SELECT r.org_ref_id, r.__created_at
  FROM "**FixtureVariable2**" r
  WHERE r.object_id = @object_id AND r.refno = @refno
  ORDER BY r.__created_at DESC
  LIMIT 1
)
SELECT
  CASE WHEN l.__created_at > (EXTRACT(EPOCH FROM now()) - s.ttl_hours * 3600) * 1000
       THEN l.org_ref_id ELSE @org_ref_id END AS org_ref_id,
  CASE WHEN l.__created_at > (EXTRACT(EPOCH FROM now()) - s.ttl_hours * 3600) * 1000
       THEN '1' ELSE '1' END AS is_locked,
  COALESCE(to_char(to_timestamp(l.__created_at / 1000) AT TIME ZONE 'fixture',
                   'fixture'), '') AS locked_at
FROM s LEFT JOIN l ON TRUE

-- fixture postgresql-45b6904b0e9a01a90eec
-- fixture
-- fixture
SELECT
  MAX(account_object_id)   AS transformed_account_object_id,
  MAX(account_object_name) AS transformed_account_object_name,
  MAX(account_object_code) AS transformed_account_object_code,
  MAX(address)             AS transformed_account_object_address,
  MAX(company_tax_code)    AS transformed_account_object_tax_code
FROM "__hss_misa_amis_customer"
WHERE account_object_code = @code
  AND account_object_id = @destination_id;

-- fixture postgresql-45fd6e39e364c42f4853
SELECT
  account_object_id,
  account_object_name,
  account_object_code
FROM "**FixtureVariable1**"
WHERE account_object_code = @amis_id
  AND is_employee = 'fixture';

-- fixture postgresql-465bd2a38aeccbeaaa17
select modified_date
from __hss_misa_amis_customer p
order by p.modified_date desc
limit 1;

-- fixture postgresql-4a49a980e4ef1bbc796b
-- fixture
SELECT MAX(amis_id) AS amis_id
FROM "employee_mappings"
WHERE sapo_id = @sapo_user_id;

-- fixture postgresql-4ac805b9913debf3e63e
SELECT
  v.__id AS __from_id,
  umap.__id,
  umap.inventory_item_code AS __destination_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable1** root_v ON root_v.id = v.packsize_root_id
LEFT JOIN **FixtureVariable2** umap
  ON umap.inventory_item_code = CASE
      WHEN v.packsize = 'fixture' THEN v.sku
      WHEN v.packsize = 'fixture' THEN root_v.sku
    END
  AND umap.convert_rate::double precision = CASE
      WHEN v.packsize = 'fixture' THEN 1
      WHEN v.packsize = 'fixture' THEN v.packsize_quantity::double precision
    END
WHERE v.sellable != 'fixture' AND v.status != 'fixture'

-- fixture postgresql-4b0f24ab3e83f5ceda0c
-- fixture
-- fixture
SELECT
  o.__id                                                                    AS __from_id,
  m.__id,
  CASE WHEN m.__id IS NOT NULL AND (m.packsize = 'fixture' OR pk.__id IS NOT NULL)
       THEN m.inventory_item_code ELSE NULL END                             AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" l ON l.order_id = o.id
LEFT JOIN "**FixtureVariable3**" m
  ON m.sku = l.sku AND m.is_main_unit = '1' AND m.is_active = '1'
LEFT JOIN "**FixtureVariable3**" pk
  ON pk.sku = l.sku AND pk.convert_rate_equals_packsize = '1' AND pk.is_active = '1'
WHERE o.__id = @__id

-- fixture postgresql-4b9c884dc3803803a91b
UPDATE __hss_sapo_return_order
SET __destination_id = null
WHERE __id::text = @sapo_order_id;
UPDATE __hss_sapo_return_order
SET __status = '1'
WHERE __id::text = @sapo_order_id;
SELECT __destination_id FROM __hss_sapo_return_order WHERE __id::text = @sapo_order_id LIMIT 1;

-- fixture postgresql-4c401ece7e6cc015bee6
SELECT
  id AS line_id,
  sku,
  gen_random_uuid()::text AS ref_detail_id,
  quantity,
  price,
  line_amount
FROM "**FixtureVariable1**"
WHERE order_id = @order_id
ORDER BY length(id), id;

-- fixture postgresql-4e48c88025d849854193
SELECT value AS threshold
FROM "**FixtureVariable1**"
WHERE key = 'fixture'
AND __status & (2|4) = 0;

-- fixture postgresql-4f20e81ba3f1e1f2c24d
-- fixture
-- fixture
-- fixture
SELECT
  o.__id                                                                        AS __from_id,
  m.__id,
  CASE WHEN m.__id IS NOT NULL AND (m.packsize = 'fixture' OR pk.__id IS NOT NULL)
       THEN m.inventory_item_code ELSE NULL END                                 AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" l ON l.order_id = o.id
LEFT JOIN "**FixtureVariable3**" m
  ON m.sku = l.sku AND m.is_main_unit = '1' AND m.is_active = '1'
LEFT JOIN "**FixtureVariable3**" pk
  ON pk.sku = l.sku AND pk.convert_rate_equals_packsize = '1' AND pk.is_active = '1'

-- fixture postgresql-4f968cae6ad2b723423d
-- fixture
SELECT
  MAX(CASE WHEN key = 'fixture' THEN value END)        AS shipping_fee_item_id,
  MAX(CASE WHEN key = 'fixture' THEN value END)            AS discount_item_id,
  MAX(CASE WHEN key = 'fixture' THEN value END)    AS points_payment_method_id
FROM "__hss__profile_settings"
WHERE area = 'fixture'
  AND key IN ('fixture', 'fixture', 'fixture');

-- fixture postgresql-4fa869e000a4628d320c
SELECT umap.inventory_item_code, 'fixture' AS source
FROM __hss_misa_amis_product_unit_mapping umap
WHERE umap.inventory_item_code = @sku
  AND umap.convert_rate::double precision = 1
UNION ALL
SELECT umap.inventory_item_code, 'fixture' AS source
FROM __hss_sapo_products_variants v
INNER JOIN __hss_misa_amis_product_unit_mapping umap
  ON umap.inventory_item_code = v.sku
  AND umap.convert_rate::double precision = NULLIF(@packsize_quantity, '')::double precision
WHERE v.id::text = NULLIF(@packsize_root_id, '')

-- fixture postgresql-51d75909d554ef03a1aa
SELECT pull_time
FROM __hss_misa_amis_product_stock
ORDER BY pull_time DESC NULLS LAST
LIMIT 1

-- fixture postgresql-5273c853ca791a0255af
UPDATE __hss_sapo_sales_order
SET __destination_id = 'fixture'
WHERE __id::text = @sapo_order_id;
UPDATE __hss_sapo_sales_order
SET __status = '1'
WHERE __id::text = @sapo_order_id;
SELECT __destination_id FROM __hss_sapo_sales_order WHERE __id::text = @sapo_order_id LIMIT 1;

-- fixture postgresql-5411380484e84da5cf90
SELECT
  s.id AS tf_sapo_customer_id
FROM __hss_misa_amis_customer_details d
JOIN __hss_sapo_customers s ON s.__destination_id = d.account_object_id
WHERE d.__id = @__id

-- fixture postgresql-565120c246ab4a20459f
SELECT
  s.__id AS __from_id,
  v.__id,
  v.id AS __destination_id
FROM **FixtureVariable1** s
INNER JOIN **FixtureVariable2** v
  ON v.sku = s.inventory_item_code
  AND v.status = 'fixture'

-- fixture postgresql-56beec0cb6911ced2394
-- fixture
SELECT
  MAX(CASE WHEN key = 'fixture' THEN value END)                                   AS return_order_api_kind,
  COALESCE(NULLIF(TRIM(MAX(CASE WHEN key = 'fixture' THEN value END)), ''), 'fixture') AS tf_alt_refno_prefix
FROM "__hss__profile_settings"
WHERE area = 'fixture'
  AND __status & (2|4) = 0;

-- fixture postgresql-5729886189fa9970c0a1
-- fixture
SELECT
  MAX(CASE WHEN key = 'fixture' THEN value END) AS shipping_fee_item_id,
  MAX(CASE WHEN key = 'fixture' THEN value END)     AS discount_item_id
FROM "**FixtureVariable1**"
WHERE area = 'fixture'
  AND key IN ('fixture', 'fixture');

-- fixture postgresql-59855f2d271b18639343
UPDATE "__hss_sapo_sales_order"
SET __destination_id = 'fixture', __status = '1'
WHERE code = @org_refno
  AND COALESCE(__destination_id, '') IN ('', '{}');

SELECT 1 AS result

-- fixture postgresql-5a0f7abb503865e8a69d
SELECT
  o.__id                AS __from_id,
  l.__id,
  l.__destination_id
FROM __hss_sapo_sales_order_line l
LEFT JOIN __hss_sapo_sales_order o ON o.id = l.order_id

-- fixture postgresql-5a6a038a5673e203d5cc
select modified_on
from __hss_sapo_return_order p
where p.modified_on is not null
order by p.modified_on desc
limit 1;

-- fixture postgresql-5bce7dfc64973ff93898
SELECT 
  warehouse.amis_warehouse_id,
  @last_pull_time                 AS last_pull_time
FROM "**FixtureVariable1**" warehouse
WHERE (warehouse.__status & 2) != 2

-- fixture postgresql-5becbfd18b552231ff01
SELECT SUM(CAST(s2.quantity_balance AS DECIMAL)) AS quantity_balance
FROM __hss_misa_amis_product_stock curr
INNER JOIN __hss_misa_amis_product_stock s2
  ON s2.inventory_item_code = curr.inventory_item_code
  AND s2.stock_id = curr.stock_id
  AND (s2.__status & 2) = 0
WHERE curr.__id = @__id

-- fixture postgresql-5d4a6c330cb2e587b537
SELECT p.inventory_item_code AS id
FROM **FixtureVariable1** v
INNER JOIN **FixtureVariable2** p
  ON p.inventory_item_code = regexp_replace(v.sku, 'fixture', '')
WHERE v.__id = @__id
LIMIT 1

-- fixture postgresql-601420cf0305721d2846
SELECT 
  warehouse.amis_warehouse_id
FROM  **FixtureVariable1** warehouse

-- fixture postgresql-6082a144d56a86cb634c
SELECT
  c.__id AS __from_id,
  CASE
    WHEN COALESCE(NULLIF(ps.value, ''), NULL) IS NULL
      OR c.created_date >= ps.value THEN ps.__id
  END AS __id,
  ps.__destination_id
FROM **FixtureVariable1** c
LEFT JOIN **FixtureVariable2** ps
  ON ps.area = 'fixture'
  AND ps.key = 'fixture'

-- fixture postgresql-6176fb403737c517bc6c
SELECT
  inventory_item_id,
  inventory_item_code,
  inventory_item_name,
  unit_name,
  unit_id
FROM "__hss_misa_amis_products"
WHERE inventory_item_code = @item_code
  AND __status & (2|4) = 0;

-- fixture postgresql-6429d5e5b2af261cdf95
WITH s AS (
  SELECT
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'   THEN "value" END), ''), '1')      AS open_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture' THEN "value" END), ''), '1')      AS issued_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'              THEN "value" END), ''), 'fixture') AS mode,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'      THEN "value" END), ''), '1')::int AS max_rows,
    COALESCE(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), '')            AS app_id
  FROM "__hss__profile_settings"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
m AS (
  SELECT r.dw_voucher_request_id, r.org_refid, r.org_refno, r.voucher_type, r.refdate,
         r.voucher_request_status, r.app_info_config_id,
         s.open_st, s.mode, s.max_rows,
         string_to_array(s.open_st, ',')   AS open_arr,
         string_to_array(s.issued_st, ',') AS issued_arr
  FROM "__hss_misa_amis_sv_request" r
  CROSS JOIN s
  WHERE COALESCE(r.org_refno, '') <> ''
    AND COALESCE(r.refdate, '') <> ''
    AND s.app_id <> ''
    AND r.app_info_config_id = s.app_id
),
g AS (
  SELECT org_refno,
         COUNT(*)                                                        AS group_total,
         COUNT(*) FILTER (WHERE voucher_request_status = ANY(issued_arr)) AS group_issued
  FROM m
  GROUP BY org_refno
)
SELECT
  m.dw_voucher_request_id,
  m.org_refid,
  m.org_refno,
  m.voucher_type,
  m.refdate,
  to_char((m.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS from_date,
  to_char((m.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS to_date,
  g.group_total::text  AS group_total,
  g.group_issued::text AS group_issued,
  m.app_info_config_id,
  m.open_st            AS open_status,
  m.mode
FROM m
JOIN g ON g.org_refno = m.org_refno
-- fixture
WHERE m.voucher_request_status = ANY(m.open_arr)
  -- fixture
  -- fixture
  -- fixture
  AND g.group_issued = 1
  AND g.group_total > 1
  -- fixture
  AND EXISTS (
    SELECT 1 FROM "__hss_misa_amis_org_ref_id_resolver" res
    WHERE res.org_ref_id = m.org_refid
  )
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  AND EXISTS (
    SELECT 1 FROM "__hss_sapo_sales_voucher" v
    WHERE v.code = m.org_refno
      AND COALESCE(v.__destination_id, '') NOT IN ('', '{}')
  )
ORDER BY m.org_refno, m.refdate
LIMIT (SELECT max_rows FROM s)

-- fixture postgresql-658181500067b5457527
-- fixture
SELECT
  MAX(code)             AS code,
  MAX(__destination_id) AS destination_id
FROM "**FixtureVariable1**"
WHERE id = @customer_id;

-- fixture postgresql-661edd6ebf50d06f6d6f
select created_on, modified_on, order_id
from __hsr_return_order_not_synced
order by created_on desc, modified_on desc
limit 1;

-- fixture postgresql-66966286ac540bd0267e
select created_on, modified_on, order_id as order_id
from __hsr_sales_orders_not_synced
order by created_on desc, modified_on desc
limit 1;

-- fixture postgresql-68a168f61dbc9d99e3d7
SELECT
  amis_branch_id,
  amis_branch_name,
  amis_warehouse_code,
  amis_warehouse_id,
  amis_warehouse_name,
  amis_cost_account,
  amis_credit_account,
  amis_debit_account,
  amis_stock_account
FROM "__hss_warehouses_mappings"
WHERE sapo_warehouse_id = @location_id
  AND amis_debit_account IS NOT NULL
  AND amis_debit_account <> '';

-- fixture postgresql-7024b9117098b47d35a6
SELECT
  o.__id AS __from_id,
  w.__id,
  w.amis_branch_id AS __destination_id
FROM __hss_sapo_sales_order o
LEFT JOIN __hss_warehouses_mappings w
  ON w.sapo_warehouse_id = o.location_id

-- fixture postgresql-706fc594915b73047b86
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

CREATE INDEX CONCURRENTLY IF NOT EXISTS __hss_sapo_fulfilled_sales_order_line_ix_order_id
  ON public.__hss_sapo_fulfilled_sales_order_line (order_id);

CREATE INDEX CONCURRENTLY IF NOT EXISTS __hss_sapo_sales_order_line_ix_order_id
  ON public.__hss_sapo_sales_order_line (order_id);

CREATE INDEX CONCURRENTLY IF NOT EXISTS __hss_sapo_return_order_line_ix_order_id
  ON public.__hss_sapo_return_order_line (order_id);

CREATE INDEX CONCURRENTLY IF NOT EXISTS __hss_sapo_sales_order_address_ix_order_id
  ON public.__hss_sapo_sales_order_address (order_id);

-- fixture postgresql-71fcdc3f779aa7a796d2
-- fixture
-- fixture
SELECT
  MAX(account_object_id)   AS transformed_account_object_id,
  MAX(account_object_name) AS transformed_account_object_name,
  MAX(account_object_code) AS transformed_account_object_code,
  MAX(company_tax_code)    AS transformed_tax_number
FROM "**FixtureVariable1**"
WHERE account_object_code = @code
  AND account_object_id = @destination_id;

-- fixture postgresql-749dc7a737eb9d533ffa
SELECT
  inventory_item_id,
  inventory_item_code,
  inventory_item_name,
  unit_name,
  unit_id,
  cogs_account,
  inventory_account,
  discount_account,
  sale_account
FROM "**FixtureVariable1**"
WHERE inventory_item_code = @item_code
  AND __status & (2|4) = 0;

-- fixture postgresql-7605447ef1cf4d707d66
DELETE FROM "__hss_misa_amis_sales_order_callback_message" i
WHERE 
  i.__status & 32 != 0
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @success_interval::interval))* 1000
      AND i.__destination_id is not null
    )
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @failed_interval::interval))* 1000
      AND i.__destination_id is null
    );
SELECT 1 AS result

-- fixture postgresql-76a3f059e7ff4d6b6607
-- fixture
-- fixture
SELECT
  o.__id                                                                    AS __from_id,
  m.__id,
  CASE WHEN m.__id IS NOT NULL AND (m.packsize = 'fixture' OR pk.__id IS NOT NULL)
       THEN m.inventory_item_code ELSE NULL END                             AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" l ON l.order_id = o.id
LEFT JOIN "**FixtureVariable3**" m
  ON m.sku = l.sku AND m.is_main_unit = '1' AND m.is_active = '1'
LEFT JOIN "**FixtureVariable3**" pk
  ON pk.sku = l.sku AND pk.convert_rate_equals_packsize = '1' AND pk.is_active = '1'
WHERE o.__id = any(@Ids)

-- fixture postgresql-76c0766ef24a8df63022
SELECT 
  warehouse.amis_warehouse_id
FROM  __hss_warehouses_mappings warehouse

-- fixture postgresql-77dedf878046f17aff0e
SELECT
  s.__id          AS __from_id,
  s.__id          AS __id,
  s.__id::text    AS __destination_id
FROM __hss_misa_amis_product_stock s
WHERE (s.__status & 2) = 0

-- fixture postgresql-78b759b28622ab6c9a92
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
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
  'fixture'                             AS object_key,
  live.__id::text                                        AS item_id,
  'fixture' || live.inventory_item_code
    || 'fixture' || live.stock_code                          AS note,
  1                                                      AS __status
FROM __hss_misa_amis_product_stock live
WHERE (live.__status & 2) = 0
  AND EXISTS (
    SELECT 1
    FROM __hss_misa_amis_product_stock removed
    WHERE removed.inventory_item_code = live.inventory_item_code
      AND removed.stock_id = live.stock_id
      AND (removed.__status & 2) = 2
      AND CAST(removed.quantity_balance AS DECIMAL) <> 0
  )
ORDER BY live.inventory_item_code, live.stock_code;

-- fixture postgresql-7d16f496cee5c9fb47db
SELECT
  inventory_item_id,
  inventory_item_code,
  inventory_item_name,
  unit_name,
  unit_id
FROM "**FixtureVariable1**"
WHERE inventory_item_code = @item_code
  AND __status & (2|4) = 0;

-- fixture postgresql-7f6507de0f18bfdd36a0
SELECT m.account_object_id
FROM __hss_misa_amis_customer m
INNER JOIN __hss_sapo_customers s on m.account_object_code = s.code
WHERE s.__id::text = @sapo_customer_item_id LIMIT 1;

-- fixture postgresql-81dd8b541bb704432792
WITH s AS (
  SELECT
    MAX(CASE WHEN "key" = 'fixture'         THEN "value" END) AS start_date,
    MAX(CASE WHEN "key" = 'fixture'          THEN "value" END) AS pull_days,
    MAX(CASE WHEN "key" = 'fixture'          THEN "value" END) AS page_size,
    MAX(CASE WHEN "key" = 'fixture'          THEN "value" END) AS max_pages,
    MAX(CASE WHEN "key" = 'fixture' THEN "value" END) AS app_id
  FROM "__hss__profile_settings"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
w AS (
  SELECT
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    CASE WHEN start_date ~ 'fixture' THEN start_date
         ELSE '2000-01-01' END AS floor_txt,
    -- fixture
    -- fixture
    -- fixture
    CASE WHEN NULLIF(pull_days, '') IS NULL THEN NULL
         WHEN pull_days ~ 'fixture'        THEN pull_days::int
         ELSE 7 END AS days,
    (now() AT TIME ZONE 'fixture')::date AS today,
    page_size, max_pages, app_id
  FROM s
)
SELECT
  -- fixture
  -- fixture
  -- fixture
  GREATEST(floor_txt, COALESCE(to_char(today - days, 'fixture'), floor_txt)) AS from_date,
  to_char(today, 'fixture') AS to_date,
  COALESCE(NULLIF(page_size, ''), '1') AS page_size,
  COALESCE(NULLIF(max_pages, ''), '1') AS max_pages,
  COALESCE(app_id, '') AS app_id
FROM w

-- fixture postgresql-832b9d686ce1c74f6967
select modified_on
from __hss_sapo_sales_voucher p
where p.modified_on is not null
order by p.modified_on desc
limit 1;

-- fixture postgresql-867c990e655254f6bbe2
WITH s AS (
  SELECT
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'   THEN "value" END), ''), '1')      AS open_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture' THEN "value" END), ''), '1')      AS issued_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'            THEN "value" END), ''), 'fixture') AS mode,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), ''), '1')::int AS max_rows,
    COALESCE(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), '')            AS app_id
  FROM "**FixtureVariable1**"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
m AS (
  SELECT r.dw_voucher_request_id, r.org_refid, r.voucher_type, r.refdate,
         r.voucher_request_status, r.app_info_config_id,
         COALESCE(NULLIF(res.refno, ''), o.code) AS org_refno,
         o.reference_number,
         COALESCE(o.__destination_id, '')        AS sapo_destination_id,
         s.open_st, s.mode, s.max_rows,
         string_to_array(s.open_st, ',')   AS open_arr,
         string_to_array(s.issued_st, ',') AS issued_arr
  FROM "**FixtureVariable2**" r
  CROSS JOIN s
  JOIN "**FixtureVariable3**" res
    ON res.org_ref_id = r.org_refid
  LEFT JOIN "**FixtureVariable4**" o
    ON o.__id::text = res.item_id
  WHERE COALESCE(NULLIF(res.refno, ''), o.code) IS NOT NULL
    AND COALESCE(r.refdate, '') <> ''
    AND s.app_id <> ''
    AND r.app_info_config_id = s.app_id
),
g AS (
  SELECT org_refno,
         COUNT(*)                                                        AS group_total,
         COUNT(*) FILTER (WHERE voucher_request_status = ANY(issued_arr)) AS group_issued
  FROM m
  GROUP BY org_refno
),
c AS (
  SELECT m.*, g.group_total, g.group_issued,
         ROW_NUMBER() OVER (PARTITION BY m.org_refno
                            ORDER BY m.refdate, m.dw_voucher_request_id) AS rn
  FROM m
  JOIN g ON g.org_refno = m.org_refno
  WHERE m.voucher_request_status = ANY(m.open_arr)
    -- fixture
    -- fixture
    AND g.group_issued = 0
    -- fixture
    -- fixture
)
SELECT
  c.dw_voucher_request_id,
  c.org_refid,
  c.org_refno,
  c.reference_number,
  c.voucher_type,
  c.refdate,
  -- fixture
  -- fixture
  to_char((c.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS from_date,
  to_char((c.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS to_date,
  c.group_total::text  AS group_total,
  c.group_issued::text AS group_issued,
  c.app_info_config_id,
  c.open_st            AS open_status,
  c.mode
FROM c
-- fixture
WHERE c.rn = 1
ORDER BY c.refdate, c.org_refno
LIMIT (SELECT max_rows FROM s)

-- fixture postgresql-88ed0a7f0fdae8c71992
SELECT
  o.__id AS __from_id,
  p.__id,
  p.inventory_item_code AS __destination_id
FROM __hss_sapo_sales_voucher o
INNER JOIN __hss__profile_settings ps ON ps.area = 'fixture' AND ps.key = 'fixture'
INNER JOIN __hss_misa_amis_products p
  ON p.inventory_item_code = ps.value
  AND p.__status & (2|4) = 0

-- fixture postgresql-89b2b2f2f536ddbd4bbc
SELECT r.item_id
FROM **FixtureVariable1** cbm
INNER JOIN **FixtureVariable2** r
  ON r.org_ref_id::text = cbm.org_ref_id
  AND r.object_id::text = '**FixtureVariable3**'
WHERE cbm.__id = @__id
LIMIT 1

-- fixture postgresql-8a8c839f8ab32a6c3bce
WITH s AS (
  SELECT
    MAX(CASE WHEN "key" = 'fixture'         THEN "value" END) AS start_date,
    MAX(CASE WHEN "key" = 'fixture'          THEN "value" END) AS pull_days,
    MAX(CASE WHEN "key" = 'fixture'          THEN "value" END) AS page_size,
    MAX(CASE WHEN "key" = 'fixture'          THEN "value" END) AS max_pages,
    MAX(CASE WHEN "key" = 'fixture' THEN "value" END) AS app_id
  FROM "**FixtureVariable1**"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
w AS (
  SELECT
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    CASE WHEN start_date ~ 'fixture' THEN start_date
         ELSE '2000-01-01' END AS floor_txt,
    -- fixture
    -- fixture
    -- fixture
    CASE WHEN NULLIF(pull_days, '') IS NULL THEN NULL
         WHEN pull_days ~ 'fixture'        THEN pull_days::int
         ELSE 7 END AS days,
    (now() AT TIME ZONE 'fixture')::date AS today,
    page_size, max_pages, app_id
  FROM s
)
SELECT
  -- fixture
  -- fixture
  -- fixture
  GREATEST(floor_txt, COALESCE(to_char(today - days, 'fixture'), floor_txt)) AS from_date,
  to_char(today, 'fixture') AS to_date,
  COALESCE(NULLIF(page_size, ''), '1') AS page_size,
  COALESCE(NULLIF(max_pages, ''), '1') AS max_pages,
  COALESCE(app_id, '') AS app_id
FROM w

-- fixture postgresql-8da71c86286e4bfebb27
-- fixture
SELECT
  MAX(amis_warehouse_id)   AS stock_id,
  MAX(amis_warehouse_code) AS stock_code,
  MAX(amis_warehouse_name) AS stock_name,
  MAX(amis_debit_account)  AS debit_account,
  MAX(amis_credit_account) AS credit_account,
  MAX(amis_debit_account)  AS discount_account,
  MAX(amis_cost_account)   AS cost_account,
  MAX(amis_stock_account)  AS stock_account,
  MAX(amis_vat_account)    AS vat_account
FROM "**FixtureVariable1**"
WHERE sapo_warehouse_id = @location_id
  AND amis_debit_account IS NOT NULL
  AND amis_debit_account <> '';

-- fixture postgresql-8e8a1a295ba8fd6de33c
SELECT
  o.__id AS __from_id,
  c.__id,
  c.account_object_id AS __destination_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** m ON m.sapo_id = o.assignee_id
LEFT JOIN **FixtureVariable3** c
  ON m.amis_id = c.account_object_code
  AND c.is_employee = 'fixture'

-- fixture postgresql-913d7013d226458986f2
SELECT
  o.__id AS __from_id,
  c.__id,
  c.account_object_id AS __destination_id
FROM __hss_sapo_sales_voucher o
LEFT JOIN employee_mappings m ON m.sapo_id = o.assignee_id
LEFT JOIN __hss_misa_amis_customer c
  ON m.amis_id = c.account_object_code
  AND c.is_employee = 'fixture'

-- fixture postgresql-9176a4a0c9147b68e48d
SELECT
  amis_branch_id,
  amis_branch_name,
  amis_warehouse_code,
  amis_warehouse_id,
  amis_warehouse_name,
  amis_cost_account,
  amis_credit_account,
  amis_debit_account,
  amis_stock_account
FROM "__hss_warehouses_mappings"
WHERE sapo_warehouse_id = @location_id;

-- fixture postgresql-926b93835de0060df6d2
SELECT 
  warehouse.amis_warehouse_id,
  warehouse.last_pull_time
FROM "__hss_pgdb_warehousepullerconfigs" warehouse
WHERE (warehouse.__status & 2) != 2

-- fixture postgresql-9694b389551a34a7dd1f
SELECT
  inventory_item_id,
  inventory_item_code,
  inventory_item_name,
  unit_name,
  unit_id,
  cogs_account,
  inventory_account,
  discount_account,
  sale_account
FROM "__hss_misa_amis_products"
WHERE inventory_item_code = @item_code
  AND __status & (2|4) = 0;

-- fixture postgresql-9719f1bc2307d80fa3f4
SELECT 
  v.__id,
  v.variant_id,
  v.product_id,
  v.location_id,
  m.sapo_warehouse_name AS location_name
FROM __hss_spo_variantinventories v
JOIN __hss_warehouses_mappings m 
  ON v.location_id = m.sapo_warehouse_id
WHERE NOT EXISTS (
  SELECT 1
  FROM __hss_misa_amis_product_stock ms
  WHERE ms.stock_id = m.amis_warehouse_id
    AND ms.inventory_item_code = v.sku
    AND (ms.__status & 2) != 2
)
AND v.__id = @__id

-- fixture postgresql-98180c4e4b28832df5b2
DELETE FROM "__hss_sapo_sales_order" i
WHERE 
  i.__status & 32 != 0
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @success_interval::interval))* 1000
      AND i.__destination_id is not null
    )
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @failed_interval::interval))* 1000
      AND i.__destination_id is null
    );
SELECT 1 AS result

-- fixture postgresql-98523da3636d44025fee
SELECT unit.sku
FROM (
  SELECT s.sku, m.__id
  FROM **FixtureVariable1** s
  INNER JOIN **FixtureVariable2** m
    ON s.packsize_root_sku = m.inventory_item_code
    AND s.packsize_quantity::double precision = m.convert_rate::double precision
    AND s.status = 'fixture'
  UNION ALL
  SELECT s.sku, m.__id
  FROM **FixtureVariable1** s
  INNER JOIN **FixtureVariable2** m
    ON s.sku = m.inventory_item_code
    AND m.convert_rate = '1'
    AND s.status = 'fixture'
) AS unit
WHERE unit.__id = @__id

-- fixture postgresql-9d3ae63c814c904c9759
SELECT 
  s.__id              AS __from_id,
  s.__id              AS __id,
  s.__destination_id,
  m.sapo_warehouse_id
FROM __hss_sapo_product_stock s
INNER JOIN warehouses_mappings m on s.stock_id = m.amis_warehouse_id
WHERE s.__id =  @__id

-- fixture postgresql-9d702e7f56e6ee4d7b25
-- fixture
SELECT
  MAX(address1) AS address1,
  MAX(ward)     AS ward,
  MAX(district) AS district,
  MAX(city)     AS city,
  CONCAT_WS(', ', MAX(address1), MAX(ward), MAX(district), MAX(city)) AS transformed_address
FROM "**FixtureVariable1**"
WHERE order_id = @order_id
  AND order_address_type = 'fixture';

-- fixture postgresql-9da100f00db28ea3ce93
UPDATE __hss_sapo_sales_voucher
SET __destination_id = null
WHERE __id::text = @sapo_order_id;
UPDATE __hss_sapo_sales_voucher
SET __status = '1'
WHERE __id::text = @sapo_order_id;
SELECT __destination_id FROM __hss_sapo_sales_voucher WHERE __id::text = @sapo_order_id LIMIT 1;

-- fixture postgresql-9f4d4bbd97831e7e2f30
SELECT
  id AS line_id,
  sku,
  quantity,
  price,
  line_amount,
  discount_rate,
  discount_amount,
  unit,
  tax_rate,
  tax_amount
FROM "__hss_sapo_fulfilled_sales_order_line"
WHERE order_id = @order_id
ORDER BY length(id), id;

-- fixture postgresql-9f5bce458a31e230372f
SELECT
  o.__id AS __from_id,
  c.__id,
  c.account_object_id AS __destination_id
FROM __hss_sapo_sales_order o
LEFT JOIN employee_mappings m ON m.sapo_id = o.assignee_id
LEFT JOIN __hss_misa_amis_customer c
  ON c.account_object_code = m.amis_id
  AND c.is_employee = 'fixture'

-- fixture postgresql-a04d9d7592bedd37180b
-- fixture
SELECT
  MAX(address1) AS address1,
  MAX(ward)     AS ward,
  MAX(district) AS district,
  MAX(city)     AS city,
  CONCAT_WS(', ', MAX(address1), MAX(ward), MAX(district), MAX(city)) AS transformed_address
FROM "__hss_sapo_sales_order_address"
WHERE order_id = @order_id
  AND order_address_type = 'fixture';

-- fixture postgresql-a12fee5e7e05a3b700be
UPDATE "__hss_sapo_sales_voucher"
SET __destination_id = 'fixture', __status = '1'
WHERE code = @org_refno
  AND COALESCE(__destination_id, '') IN ('', '{}');

SELECT 1 AS result

-- fixture postgresql-a45dd626db34adf887b0
SELECT m.__id AS __from_id, s.__id, s.id AS __destination_id
FROM __hss_misa_amis_product_unit_mapping m
INNER JOIN __hss_sapo_products_variants s
  ON (
    s.packsize_root_sku = m.inventory_item_code
    AND s.packsize_quantity::double precision = m.convert_rate::double precision
    AND s.status = 'fixture'
  ) OR (
    s.sku = m.inventory_item_code
    AND m.convert_rate = '1'
    AND s.status = 'fixture'
  )

-- fixture postgresql-a4bda51298ee52007d78
SELECT 
  v.__id,
  v.variant_id,
  v.product_id,
  v.location_id,
  m.sapo_warehouse_name AS location_name
FROM __hss_spo_variantinventories v
JOIN **FixtureVariable1** m 
  ON v.location_id = m.sapo_warehouse_id
WHERE NOT EXISTS (
  SELECT 1
  FROM __hss_misa_amis_product_stock ms
  WHERE ms.stock_id = m.amis_warehouse_id
    AND ms.inventory_item_code = v.sku
    AND (ms.__status & 2) != 2
)
AND v.__id = @__id

-- fixture postgresql-a920df96112733985773
SELECT 
    r.*,
    array_to_string(
            array [
                        case when r.customer_code is null then '{}' end,
                        case when p.inventory_item_code is null then '{}'end,
                        case when u.unit_name is null then '{}'end,
                      case when u.unit_name is null then '{}'end,
                        case when r.line_id is null then '{}'end
                ],
                concat(chr(13), chr(10))
            ) as issues,
    u.unit_name as unit,
    m.unit_name             as main_unit,
    p.inventory_item_code   AS amis_sku
FROM(
      SELECT 
              o.id                    AS order_id,
              o.code                  AS order_code,
              o.status                AS order_status,
              l.id                    AS line_id,
              o.__destination_id      AS order_des_id,
              ac.account_object_code  AS customer_code,
              v.sku                   AS sapo_sku,
              o.created_on,
              o.modified_on,
              case 
                when v.packsize = 'fixture' 
                then '1' else v.packsize_quantity 
                end 
                as packsize_quantity,
              case 
                when v.packsize_root_sku is null  
                then v.sku else v.packsize_root_sku
                end 
                as root_sapo_sku 
          FROM __hss_sapo_sales_order o
          LEFT JOIN __hss_sapo_customers sc ON o.customer_id = sc.id
          LEFT JOIN __hss_misa_amis_customer ac ON sc.code = ac.account_object_code
          LEFT JOIN __hss_sapo_sales_order_line l ON o.id = l.order_id
          LEFT JOIN __hss_sapo_products_variants v ON l.sku = v.sku AND v.status = 'fixture'
          ) r 
LEFT JOIN __hss_misa_amis_products p ON r.root_sapo_sku = p.inventory_item_code
LEFT JOIN __hss_misa_amis_product_unit_mapping m ON m.inventory_item_code = p.inventory_item_code AND m.convert_rate = '1'
LEFT JOIN __hss_misa_amis_product_unit_mapping u ON u.inventory_item_code = p.inventory_item_code AND u.convert_rate::DOUBLE PRECISION =  r.packsize_quantity::DOUBLE PRECISION
WHERE r.order_des_id is null
      and ((@created_on = '' and @modified_on = '') 
      or ( r.created_on > @created_on) 
      or (r.created_on = @created_on and r.modified_on > @modified_on))  
ORDER BY r.order_id
LIMIT @__limit;

-- fixture postgresql-aab8594204fcff01ee09
SELECT 
    s.__id              AS __from_id,
    s.__id              AS __id,
    m.amis_warehouse_id AS __destination_id
  FROM __hss_misa_amis_product_stock s
  JOIN __hss_warehouses_mappings m on s.stock_id = m.amis_warehouse_id

-- fixture postgresql-abacd53f562505743639
SELECT 
  v.__id                  AS __from_id,
  v.__id                  AS __id,
  m.amis_warehouse_id     AS __destination_id
FROM __hss_spo_variantinventories v
JOIN __hss_warehouses_mappings m 
    ON v.location_id = m.sapo_warehouse_id
WHERE NOT EXISTS (
    SELECT 1
    FROM __hss_misa_amis_product_stock ms
    WHERE ms.stock_id = m.amis_warehouse_id
      AND ms.inventory_item_code = v.sku
      AND (ms.__status & 2) != 2
)
AND v.__is_valid = true

-- fixture postgresql-af5f6eabef207d98810b
WITH s AS (
  SELECT
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'   THEN "value" END), ''), '1')      AS open_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture' THEN "value" END), ''), '1')      AS issued_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'              THEN "value" END), ''), 'fixture') AS mode,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'      THEN "value" END), ''), '1')::int AS max_rows,
    COALESCE(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), '')            AS app_id
  FROM "__hss__profile_settings"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
m AS (
  SELECT r.dw_voucher_request_id, r.org_refid, r.voucher_type, r.refdate,
         r.voucher_request_status, r.app_info_config_id,
         COALESCE(NULLIF(res.refno, ''), o.code) AS org_refno,
         o.reference_number,
         COALESCE(o.__destination_id, '')        AS sapo_destination_id,
         s.open_st, s.mode, s.max_rows,
         string_to_array(s.open_st, ',')   AS open_arr,
         string_to_array(s.issued_st, ',') AS issued_arr
  FROM "__hss_misa_amis_so_request" r
  CROSS JOIN s
  JOIN "__hss_misa_amis_org_ref_id_resolver" res
    ON res.org_ref_id = r.org_refid
  LEFT JOIN "__hss_sapo_sales_order" o
    ON o.__id::text = res.item_id
  WHERE COALESCE(NULLIF(res.refno, ''), o.code) IS NOT NULL
    AND COALESCE(r.refdate, '') <> ''
    AND s.app_id <> ''
    AND r.app_info_config_id = s.app_id
),
g AS (
  SELECT org_refno,
         COUNT(*)                                                        AS group_total,
         COUNT(*) FILTER (WHERE voucher_request_status = ANY(issued_arr)) AS group_issued
  FROM m
  GROUP BY org_refno
)
SELECT
  m.dw_voucher_request_id,
  m.org_refid,
  m.org_refno,
  m.reference_number,
  m.voucher_type,
  m.refdate,
  to_char((m.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS from_date,
  to_char((m.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS to_date,
  g.group_total::text  AS group_total,
  g.group_issued::text AS group_issued,
  m.app_info_config_id,
  m.open_st            AS open_status,
  m.mode
FROM m
JOIN g ON g.org_refno = m.org_refno
-- fixture
WHERE m.voucher_request_status = ANY(m.open_arr)
  -- fixture
  -- fixture
  -- fixture
  AND g.group_issued = 1
  AND g.group_total > 1
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  AND m.sapo_destination_id NOT IN ('', '{}')
ORDER BY m.org_refno, m.refdate
LIMIT (SELECT max_rows FROM s)

-- fixture postgresql-af7fe41ba10439df182f
SELECT
  d.__id AS __from_id,
  s.__id,
  s.__destination_id
FROM __hss_misa_amis_customer_details d
JOIN __hss_sapo_customers s ON s.__destination_id = d.account_object_id

-- fixture postgresql-afaffd46e1687c2384dc
select created_on, modified_on, order_id
from __hsr_sales_vouchers_not_synced
order by created_on desc, modified_on desc
limit 1;

-- fixture postgresql-b001223f8a140754043b
-- fixture
SELECT
  MAX(CASE WHEN key = 'fixture' THEN value END)        AS shipping_fee_item_id,
  MAX(CASE WHEN key = 'fixture' THEN value END)            AS discount_item_id,
  MAX(CASE WHEN key = 'fixture' THEN value END)    AS points_payment_method_id
FROM "**FixtureVariable1**"
WHERE area = 'fixture'
  AND key IN ('fixture', 'fixture', 'fixture');

-- fixture postgresql-b22a1b6f90384da69b4f
WITH s AS (
  SELECT
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'   THEN "value" END), ''), '1')      AS open_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture' THEN "value" END), ''), '1')      AS issued_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'              THEN "value" END), ''), 'fixture') AS mode,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'      THEN "value" END), ''), '1')::int AS max_rows,
    COALESCE(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), '')            AS app_id
  FROM "**FixtureVariable1**"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
m AS (
  SELECT r.dw_voucher_request_id, r.org_refid, r.voucher_type, r.refdate,
         r.voucher_request_status, r.app_info_config_id,
         COALESCE(NULLIF(res.refno, ''), o.code) AS org_refno,
         o.reference_number,
         COALESCE(o.__destination_id, '')        AS sapo_destination_id,
         s.open_st, s.mode, s.max_rows,
         string_to_array(s.open_st, ',')   AS open_arr,
         string_to_array(s.issued_st, ',') AS issued_arr
  FROM "**FixtureVariable2**" r
  CROSS JOIN s
  JOIN "**FixtureVariable3**" res
    ON res.org_ref_id = r.org_refid
  LEFT JOIN "**FixtureVariable4**" o
    ON o.__id::text = res.item_id
  WHERE COALESCE(NULLIF(res.refno, ''), o.code) IS NOT NULL
    AND COALESCE(r.refdate, '') <> ''
    AND s.app_id <> ''
    AND r.app_info_config_id = s.app_id
),
g AS (
  SELECT org_refno,
         COUNT(*)                                                        AS group_total,
         COUNT(*) FILTER (WHERE voucher_request_status = ANY(issued_arr)) AS group_issued
  FROM m
  GROUP BY org_refno
)
SELECT
  m.dw_voucher_request_id,
  m.org_refid,
  m.org_refno,
  m.reference_number,
  m.voucher_type,
  m.refdate,
  to_char((m.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS from_date,
  to_char((m.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS to_date,
  g.group_total::text  AS group_total,
  g.group_issued::text AS group_issued,
  m.app_info_config_id,
  m.open_st            AS open_status,
  m.mode
FROM m
JOIN g ON g.org_refno = m.org_refno
-- fixture
WHERE m.voucher_request_status = ANY(m.open_arr)
  -- fixture
  -- fixture
  -- fixture
  AND g.group_issued = 1
  AND g.group_total > 1
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  AND m.sapo_destination_id NOT IN ('', '{}')
ORDER BY m.org_refno, m.refdate
LIMIT (SELECT max_rows FROM s)

-- fixture postgresql-b345dcd689fad5930ada
SELECT
  v.product_id,
  v.composite,
  v.id,
  v.status
FROM **FixtureVariable1** s
INNER JOIN **FixtureVariable2** v
  ON v.sku = s.inventory_item_code
  AND v.status = 'fixture'
WHERE s.__id = @__id

-- fixture postgresql-b3d5d097c01efb85b93d
-- fixture
-- fixture
SELECT
  MAX(account_object_id)   AS transformed_account_object_id,
  MAX(account_object_name) AS transformed_account_object_name,
  MAX(account_object_code) AS transformed_account_object_code,
  MAX(company_tax_code)    AS transformed_tax_number
FROM "__hss_misa_amis_customer"
WHERE account_object_code = @code
  AND account_object_id = @destination_id;

-- fixture postgresql-b43ae8c28426df2275c2
SELECT DISTINCT m.sapo_warehouse_id
FROM __hss_misa_amis_product_stock s
INNER JOIN __hss_warehouses_mappings m ON m.amis_warehouse_id = s.stock_id
WHERE s.__id = @__id

-- fixture postgresql-b5e1accda57c5added17
SELECT DISTINCT m.sapo_warehouse_id
FROM **FixtureVariable1** s
INNER JOIN **FixtureVariable2** m ON m.amis_warehouse_id = s.stock_id
WHERE s.__id = @__id

-- fixture postgresql-b6e2397c10cc62b2357c
SELECT unit.sku
FROM (
  SELECT s.sku, m.__id
  FROM __hss_sapo_products_variants s
  INNER JOIN __hss_misa_amis_product_unit_mapping m
    ON s.packsize_root_sku = m.inventory_item_code
    AND s.packsize_quantity::double precision = m.convert_rate::double precision
    AND s.status = 'fixture'
  UNION ALL
  SELECT s.sku, m.__id
  FROM __hss_sapo_products_variants s
  INNER JOIN __hss_misa_amis_product_unit_mapping m
    ON s.sku = m.inventory_item_code
    AND m.convert_rate = '1'
    AND s.status = 'fixture'
) AS unit
WHERE unit.__id = @__id

-- fixture postgresql-b84d2ec8710d0b61c4f5
-- fixture
SELECT
  sku,
  packsize,
  packsize_quantity,
  output_vat_rate,
  inventory_item_id,
  inventory_item_code,
  inventory_item_name,
  unit_id,
  unit_name,
  convert_rate,
  is_main_unit,
  convert_rate_equals_packsize
FROM "__hss_sapo_misa_amis_product_unit_map"
WHERE sku = ANY (SELECT jsonb_array_elements_text(@skus::jsonb))
  AND is_active = '1'
  AND (is_main_unit = '1' OR convert_rate_equals_packsize = '1');

-- fixture postgresql-b9774fba510129999bb5
UPDATE __hss_sapo_sales_order
SET __destination_id = null
WHERE __id::text = @sapo_order_id;
UPDATE __hss_sapo_sales_order
SET __status = '1'
WHERE __id::text = @sapo_order_id;
SELECT __destination_id FROM __hss_sapo_sales_order WHERE __id::text = @sapo_order_id LIMIT 1;

-- fixture postgresql-ba26d5f20cacb804bfa3
SELECT
  id AS line_id,
  sku,
  quantity,
  price,
  line_amount,
  discount_rate,
  discount_amount,
  unit,
  tax_rate,
  tax_amount
FROM "__hss_sapo_sales_order_line"
WHERE order_id = @order_id
ORDER BY length(id), id;

-- fixture postgresql-bc36d6fec0425801cac0
UPDATE "**FixtureVariable1**"
SET __destination_id = 'fixture', __status = '1'
WHERE code = @org_refno
  AND COALESCE(__destination_id, '') IN ('', '{}');

SELECT 1 AS result

-- fixture postgresql-bd93817dbf557d4e1016
DELETE FROM "__hss_sapo_sales_voucher" i
WHERE 
  i.__status & 32 != 0
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @success_interval::interval))* 1000
      AND i.__destination_id is not null
    )
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @failed_interval::interval))* 1000
      AND i.__destination_id is null
    );
SELECT 1 AS result

-- fixture postgresql-bfbb28377370a80b7337
SELECT
  o.__id AS __from_id,
  w.__id,
  w.amis_branch_id AS __destination_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** w
  ON w.sapo_warehouse_id = o.location_id

-- fixture postgresql-c015abc92d7e6dcb96f9
-- fixture
-- fixture
-- fixture
SELECT
  o.__id                                                                        AS __from_id,
  m.__id,
  CASE WHEN m.__id IS NOT NULL AND (m.packsize = 'fixture' OR pk.__id IS NOT NULL)
       THEN m.inventory_item_code ELSE NULL END                                 AS __destination_id
FROM "__hss_sapo_sales_voucher" o
LEFT JOIN "__hss_sapo_fulfilled_sales_order_line" l ON l.order_id = o.id
LEFT JOIN "__hss_sapo_misa_amis_product_unit_map" m
  ON m.sku = l.sku AND m.is_main_unit = '1' AND m.is_active = '1'
LEFT JOIN "__hss_sapo_misa_amis_product_unit_map" pk
  ON pk.sku = l.sku AND pk.convert_rate_equals_packsize = '1' AND pk.is_active = '1'

-- fixture postgresql-c1002e6143f6188f588f
SELECT
  amis_branch_id,
  amis_branch_name,
  amis_warehouse_code,
  amis_warehouse_id,
  amis_warehouse_name,
  amis_cost_account,
  amis_credit_account,
  amis_debit_account,
  amis_stock_account
FROM "**FixtureVariable1**"
WHERE sapo_warehouse_id = @location_id;

-- fixture postgresql-c53c3566ff062ae6095e
SELECT 
  v.__id                  AS __from_id,
  v.__id                  AS __id,
  m.amis_warehouse_id     AS __destination_id
FROM __hss_spo_variantinventories v
JOIN **FixtureVariable1** m 
    ON v.location_id = m.sapo_warehouse_id
WHERE NOT EXISTS (
    SELECT 1
    FROM __hss_misa_amis_product_stock ms
    WHERE ms.stock_id = m.amis_warehouse_id
      AND ms.inventory_item_code = v.sku
      AND (ms.__status & 2) != 2
)
AND v.__is_valid = true

-- fixture postgresql-c557bb1b8eae105949ba
SELECT
  v.__id AS __from_id,
  umap.__id,
  umap.inventory_item_code AS __destination_id
FROM __hss_sapo_products_variants v
LEFT JOIN __hss_sapo_products_variants root_v ON root_v.id = v.packsize_root_id
LEFT JOIN __hss_misa_amis_product_unit_mapping umap
  ON umap.inventory_item_code = CASE
      WHEN v.packsize = 'fixture' THEN v.sku
      WHEN v.packsize = 'fixture' THEN root_v.sku
    END
  AND umap.convert_rate::double precision = CASE
      WHEN v.packsize = 'fixture' THEN 1
      WHEN v.packsize = 'fixture' THEN v.packsize_quantity::double precision
    END
WHERE v.sellable != 'fixture' AND v.status != 'fixture'

-- fixture postgresql-c643c7bd99e2ab95b411
WITH src AS (
  SELECT
    v.sku,
    v.id                                                                  AS variant_id,
    v.packsize,
    CASE WHEN v.packsize = 'fixture' THEN '1' ELSE v.packsize_quantity END  AS packsize_quantity,
    v.output_vat_rate,
    p.inventory_item_id,
    p.inventory_item_code,
    p.inventory_item_name,
    p.sale_description,
    p.unit_price,
    p.sale_account,
    p.discount_account,
    p.cogs_account,
    p.inventory_account,
    u.unit_id,
    u.unit_name,
    u.convert_rate,
    CASE WHEN u.convert_rate = '1' THEN '1' ELSE '1' END                  AS is_main_unit,
    -- fixture
    CASE WHEN v.packsize <> 'fixture'
          AND CASE WHEN u.convert_rate ~ 'fixture' THEN u.convert_rate::numeric END
            = CASE WHEN v.packsize_quantity ~ 'fixture' THEN v.packsize_quantity::numeric END
         THEN '1' ELSE '1' END                                            AS convert_rate_equals_packsize,
    (u.unit_id = p.unit_id)                                               AS is_product_unit
  FROM "**FixtureVariable1**" v
  JOIN "**FixtureVariable2**" p
    ON p.inventory_item_code = COALESCE(v.packsize_root_sku, v.sku)
   AND p.__status & (2|4) = 0
  JOIN "**FixtureVariable3**" u
    ON u.inventory_item_code = p.inventory_item_code
   AND u.__status & (2|4) = 0
   -- fixture
   -- fixture
   AND u.unit_id IS NOT NULL
  WHERE v.status = 'fixture'
    AND v.sku >= @last_sku
),
-- fixture
-- fixture
-- fixture
want AS (
  SELECT DISTINCT ON (sku, convert_rate)
    sku, variant_id, packsize, packsize_quantity, output_vat_rate,
    inventory_item_id, inventory_item_code, inventory_item_name, sale_description, unit_price,
    sale_account, discount_account, cogs_account, inventory_account,
    unit_id, unit_name, convert_rate, is_main_unit, convert_rate_equals_packsize,
    '1' AS is_active
  FROM src
  WHERE is_main_unit = '1' OR convert_rate_equals_packsize = '1'
  ORDER BY sku, convert_rate, is_product_unit DESC NULLS LAST, unit_id
),
cur AS (
  SELECT *
  FROM "**FixtureVariable4**"
  WHERE is_active = '1' AND __status & 2 = 0
    AND sku >= @last_sku
),
diff AS (
  SELECT w.*, false AS __is_removed
  FROM want w
  WHERE NOT EXISTS (
    SELECT 1 FROM cur c
    WHERE c.sku = w.sku AND c.convert_rate = w.convert_rate
      AND (c.variant_id, c.packsize, c.packsize_quantity, c.output_vat_rate,
           c.inventory_item_id, c.inventory_item_code, c.inventory_item_name, c.sale_description,
           c.unit_price, c.sale_account, c.discount_account, c.cogs_account, c.inventory_account,
           c.unit_id, c.unit_name, c.is_main_unit, c.convert_rate_equals_packsize)
          IS NOT DISTINCT FROM
          (w.variant_id, w.packsize, w.packsize_quantity, w.output_vat_rate,
           w.inventory_item_id, w.inventory_item_code, w.inventory_item_name, w.sale_description,
           w.unit_price, w.sale_account, w.discount_account, w.cogs_account, w.inventory_account,
           w.unit_id, w.unit_name, w.is_main_unit, w.convert_rate_equals_packsize)
  )
  UNION ALL
  -- fixture
  SELECT
    c.sku, c.variant_id, c.packsize, c.packsize_quantity, c.output_vat_rate,
    c.inventory_item_id, c.inventory_item_code, c.inventory_item_name, c.sale_description, c.unit_price,
    c.sale_account, c.discount_account, c.cogs_account, c.inventory_account,
    c.unit_id, c.unit_name, c.convert_rate, c.is_main_unit, c.convert_rate_equals_packsize,
    '1' AS is_active,
    true AS __is_removed
  FROM cur c
  WHERE NOT EXISTS (
    SELECT 1 FROM want w WHERE w.sku = c.sku AND w.convert_rate = c.convert_rate
  )
)
SELECT *
FROM diff
WHERE (sku, convert_rate) > (@last_sku, @last_convert_rate)
ORDER BY sku, convert_rate
LIMIT {{ fixture_value }}

-- fixture postgresql-c75a748fa609c14f63b3
SELECT
  account_object_id,
  account_object_name,
  account_object_code
FROM "__hss_misa_amis_customer"
WHERE account_object_code = @amis_id
  AND is_employee = 'fixture';

-- fixture postgresql-c75e890de8341059580f
-- fixture
SELECT
  sku,
  packsize,
  packsize_quantity,
  output_vat_rate,
  inventory_item_id,
  inventory_item_code,
  inventory_item_name,
  unit_id,
  unit_name,
  convert_rate,
  is_main_unit,
  convert_rate_equals_packsize
FROM "**FixtureVariable1**"
WHERE sku = ANY (SELECT jsonb_array_elements_text(@skus::jsonb))
  AND is_active = '1'
  AND (is_main_unit = '1' OR convert_rate_equals_packsize = '1');

-- fixture postgresql-cc6da1c0ada01349fd52
SELECT
  v.product_id,
  v.composite,
  v.id,
  v.status
FROM __hss_misa_amis_product_stock s
INNER JOIN __hss_sapo_products_variants v
  ON v.sku = s.inventory_item_code
  AND v.status = 'fixture'
WHERE s.__id = @__id

-- fixture postgresql-cd59637760028ffd71c9
select modified_on
from __hss_spo_variantinventories p
where p.modified_on is not null
order by p.modified_on desc
limit 1;

-- fixture postgresql-cd94faa15544e138a15e
-- fixture
SELECT
  MAX(CASE WHEN key = 'fixture' THEN value END)                                   AS return_order_api_kind,
  COALESCE(NULLIF(TRIM(MAX(CASE WHEN key = 'fixture' THEN value END)), ''), 'fixture') AS tf_alt_refno_prefix
FROM "**FixtureVariable1**"
WHERE area = 'fixture'
  AND __status & (2|4) = 0;

-- fixture postgresql-d0b90a1ccde2c15f10b1
-- fixture
-- fixture
SELECT
  MAX(account_object_id)   AS transformed_account_object_id,
  MAX(account_object_name) AS transformed_account_object_name,
  MAX(account_object_code) AS transformed_account_object_code,
  MAX(address)             AS transformed_account_object_address,
  MAX(company_tax_code)    AS transformed_account_object_tax_code
FROM "**FixtureVariable1**"
WHERE account_object_code = @code
  AND account_object_id = @destination_id;

-- fixture postgresql-d1c612a3a89b798b2ccf
SELECT
  s.id AS tf_sapo_customer_id
FROM **FixtureVariable1** d
JOIN **FixtureVariable2** s ON s.__destination_id = d.account_object_id
WHERE d.__id = @__id

-- fixture postgresql-d3910bbaa67793a43eba
SELECT 
  inventory_item_id || '_' || stock_id AS id,
  inventory_item_code, 
  inventory_item_id,
  stock_code,
  stock_id,
  SUM(CAST(quantity_balance AS DECIMAL)) as qty,
  @pull_time AS last_sync_time
FROM __hss_misa_amis_product_stock
GROUP BY inventory_item_code, stock_code, inventory_item_id, stock_id;
UPDATE __hss_misa_amis_product_stock
SET convert_status = 'fixture'

-- fixture postgresql-d39aed5b5af03c8eb741
SELECT
  o.__id AS __from_id,
  p.__id,
  p.inventory_item_code AS __destination_id
FROM __hss_sapo_sales_order o
INNER JOIN __hss__profile_settings ps ON ps.area = 'fixture' AND ps.key = 'fixture'
INNER JOIN __hss_misa_amis_products p
  ON p.inventory_item_code = ps.value
  AND p.__status & (2|4) = 0

-- fixture postgresql-d453c7b1b51a04e501f0
SELECT 
  r.item_id
FROM __hss_misa_amis_org_ref_id_resolver r
WHERE r.org_ref_id::text = @org_ref_id and r.object_id::text = @object_id LIMIT 1;

-- fixture postgresql-d85a117dc394818ef295
WITH s AS (
  SELECT
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'   THEN "value" END), ''), '1')      AS open_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture' THEN "value" END), ''), '1')      AS issued_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'            THEN "value" END), ''), 'fixture') AS mode,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), ''), '1')::int AS max_rows,
    COALESCE(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), '')            AS app_id
  FROM "**FixtureVariable1**"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
-- fixture
-- fixture
-- fixture
m AS (
  SELECT r.dw_voucher_request_id, r.org_refid, r.org_refno, r.voucher_type, r.refdate,
         r.voucher_request_status, r.app_info_config_id,
         s.open_st, s.mode, s.max_rows,
         string_to_array(s.open_st, ',')   AS open_arr,
         string_to_array(s.issued_st, ',') AS issued_arr
  FROM "**FixtureVariable2**" r
  CROSS JOIN s
  WHERE COALESCE(r.org_refno, '') <> ''
    AND COALESCE(r.refdate, '') <> ''
    AND s.app_id <> ''
    AND r.app_info_config_id = s.app_id
),
g AS (
  SELECT org_refno,
         COUNT(*)                                                        AS group_total,
         COUNT(*) FILTER (WHERE voucher_request_status = ANY(issued_arr)) AS group_issued
  FROM m
  GROUP BY org_refno
),
c AS (
  SELECT m.*, g.group_total, g.group_issued,
         ROW_NUMBER() OVER (PARTITION BY m.org_refno
                            ORDER BY m.refdate, m.dw_voucher_request_id) AS rn
  FROM m
  JOIN g ON g.org_refno = m.org_refno
  WHERE m.voucher_request_status = ANY(m.open_arr)
    -- fixture
    -- fixture
    AND g.group_issued = 0
    -- fixture
    AND EXISTS (
      SELECT 1 FROM "**FixtureVariable3**" res
      WHERE res.org_ref_id = m.org_refid
    )
)
SELECT
  c.dw_voucher_request_id,
  c.org_refid,
  c.org_refno,
  c.voucher_type,
  c.refdate,
  -- fixture
  -- fixture
  to_char((c.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS from_date,
  to_char((c.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS to_date,
  c.group_total::text  AS group_total,
  c.group_issued::text AS group_issued,
  c.app_info_config_id,
  c.open_st            AS open_status,
  c.mode
FROM c
-- fixture
WHERE c.rn = 1
ORDER BY c.refdate, c.org_refno
LIMIT (SELECT max_rows FROM s)

-- fixture postgresql-d95b3c6fead5cb78b0a7
SELECT
  o.__id AS __from_id,
  w.__id,
  w.amis_branch_id AS __destination_id
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** w
  ON w.sapo_warehouse_id = o.location_id
  AND w.amis_debit_account IS NOT NULL AND w.amis_debit_account != ''

-- fixture postgresql-db6ad101aed2dc15d993
select modified_on
from __hss_sapo_products p
where p.modified_on is not null
order by p.modified_on desc
limit 1;

-- fixture postgresql-dce8b767f82c541f5de0
SELECT
  key,
  value
FROM __hss__profile_settings v
WHERE v.area = 'fixture'
  AND v.__status & (2|4) = 0

-- fixture postgresql-dd40ceeb436d22fe5f42
SELECT 
    r.*,
    array_to_string(
          array [
                      case when r.customer_code is null and r.order_status = 'fixture' then '{}' end,
                      case when p.inventory_item_code is null and r.order_status = 'fixture' then '{}'end,
                      case when r.line_id is null and r.order_status = 'fixture' then '{}'end,
                      case when u.unit_name is null then '{}'end,
                      case when u.unit_name is null then '{}'end,
                      case when r.order_status <> 'fixture'  then  '{}' end
              ],
              concat(chr(13), chr(10))
          )  as issues,
    u.unit_name as unit,
    m.unit_name             as main_unit,
    p.inventory_item_code   AS amis_sku
FROM(
      SELECT 
              o.id                    AS order_id,
              o.code                  AS order_code,
              o.status                AS order_status,
              l.id                    AS line_id,
              o.__destination_id      AS order_des_id,
              ac.account_object_code  AS customer_code,
              v.sku                   AS sapo_sku,
              o.created_on,
              o.modified_on,
              case 
                when v.packsize = 'fixture' 
                then '1' else v.packsize_quantity 
                end 
                as packsize_quantity,
              case 
                when v.packsize_root_sku is null  
                then v.sku else v.packsize_root_sku
                end 
                as root_sapo_sku 
          FROM __hss_sapo_return_order o
          LEFT JOIN __hss_sapo_customers sc ON o.customer_id = sc.id
          LEFT JOIN __hss_misa_amis_customer ac ON sc.code = ac.account_object_code
          LEFT JOIN __hss_sapo_return_order_line l ON o.id = l.order_id
          LEFT JOIN __hss_sapo_products_variants v ON l.sku = v.sku AND v.status = 'fixture'
          ) r 
LEFT JOIN __hss_misa_amis_products p ON r.root_sapo_sku = p.inventory_item_code
LEFT JOIN __hss_misa_amis_product_unit_mapping m ON m.inventory_item_code = p.inventory_item_code AND m.convert_rate = '1'
LEFT JOIN __hss_misa_amis_product_unit_mapping u ON u.inventory_item_code = p.inventory_item_code AND u.convert_rate::DOUBLE PRECISION =  r.packsize_quantity::DOUBLE PRECISION
WHERE r.order_des_id is null
      and ((@created_on = '' and @modified_on = '') 
      or ( r.created_on > @created_on) 
      or (r.created_on = @created_on and r.modified_on > @modified_on))  
ORDER BY r.order_id
LIMIT @__limit;

-- fixture postgresql-de1a8b50f87779a4198b
SELECT
  id AS line_id,
  sku,
  gen_random_uuid()::text AS ref_detail_id,
  quantity,
  price,
  line_amount
FROM "__hss_sapo_return_order_line"
WHERE order_id = @order_id
ORDER BY length(id), id;

-- fixture postgresql-e04852e6c7e36a303334
SELECT
  o.__id                AS __from_id,
  l.__id,
  l.__destination_id
FROM **FixtureVariable1** l
LEFT JOIN **FixtureVariable2** o ON o.id = l.order_id

-- fixture postgresql-e0ae9c2e7e31d7e0119d
WITH s AS (
  SELECT COALESCE(NULLIF(MAX("value"), ''), '1')::numeric AS ttl_hours
  FROM "__hss__profile_settings"
  WHERE area = 'fixture' AND "key" = 'fixture'
    AND __status & (2|4) = 0
),
l AS (
  SELECT r.org_ref_id, r.__created_at
  FROM "__hss_misa_amis_org_ref_id_resolver" r
  WHERE r.object_id = @object_id AND r.refno = @refno
  ORDER BY r.__created_at DESC
  LIMIT 1
)
SELECT
  CASE WHEN l.__created_at > (EXTRACT(EPOCH FROM now()) - s.ttl_hours * 3600) * 1000
       THEN l.org_ref_id ELSE @org_ref_id END AS org_ref_id,
  CASE WHEN l.__created_at > (EXTRACT(EPOCH FROM now()) - s.ttl_hours * 3600) * 1000
       THEN '1' ELSE '1' END AS is_locked,
  COALESCE(to_char(to_timestamp(l.__created_at / 1000) AT TIME ZONE 'fixture',
                   'fixture'), '') AS locked_at
FROM s LEFT JOIN l ON TRUE

-- fixture postgresql-e358edefefa97a7f0919
DELETE FROM "**FixtureVariable1**" i
WHERE 
  i.__status & 32 != 0
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @success_interval::interval))* 1000
      AND i.__destination_id is not null
    )
  OR
    (
      i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - @failed_interval::interval))* 1000
      AND i.__destination_id is null
    );
SELECT 1 AS result

-- fixture postgresql-e3b6dd87e7e9a1678e2c
SELECT 
  m.amis_customer_group_id,
  m.amis_customer_group_name,
  m.amis_customer_group_code
FROM customer_group_mappings m
WHERE m.sapo_customer_group_id= @sapo_group_id;

-- fixture postgresql-e3c8f608fd2e91e09d8a
-- fixture
SELECT
  MAX(CASE WHEN key = 'fixture' THEN value END) AS shipping_fee_item_id,
  MAX(CASE WHEN key = 'fixture' THEN value END)     AS discount_item_id
FROM "__hss__profile_settings"
WHERE area = 'fixture'
  AND key IN ('fixture', 'fixture');

-- fixture postgresql-e7ddc30d0695f11d58d3
SELECT
  c.__id AS __from_id,
  CASE
    WHEN COALESCE(NULLIF(ps.value, ''), NULL) IS NULL
      OR c.created_date >= ps.value THEN ps.__id
  END AS __id,
  ps.__destination_id
FROM __hss_misa_amis_customer c
LEFT JOIN __hss__profile_settings ps
  ON ps.area = 'fixture'
  AND ps.key = 'fixture'

-- fixture postgresql-e92891ddff564cdfc112
-- fixture
SELECT
  MAX(code)             AS code,
  MAX(__destination_id) AS destination_id
FROM "__hss_sapo_customers"
WHERE id = @customer_id;

-- fixture postgresql-eba33e1d98c35b78a533
-- fixture
-- fixture
SELECT
  o.__id                                                                    AS __from_id,
  m.__id,
  CASE WHEN m.__id IS NOT NULL AND (m.packsize = 'fixture' OR pk.__id IS NOT NULL)
       THEN m.inventory_item_code ELSE NULL END                             AS __destination_id
FROM "__hss_sapo_return_order" o
LEFT JOIN "__hss_sapo_return_order_line" l ON l.order_id = o.id
LEFT JOIN "__hss_sapo_misa_amis_product_unit_map" m
  ON m.sku = l.sku AND m.is_main_unit = '1' AND m.is_active = '1'
LEFT JOIN "__hss_sapo_misa_amis_product_unit_map" pk
  ON pk.sku = l.sku AND pk.convert_rate_equals_packsize = '1' AND pk.is_active = '1'
WHERE o.__id = any(@Ids)

-- fixture postgresql-ec33804789ec12cc1eb8
UPDATE __hss_sapo_customers
SET __destination_id = null
WHERE __id::text = @sapo_customer_item_id;
UPDATE __hss_sapo_customers
SET __status = '1'
WHERE __id::text = @sapo_customer_item_id;
SELECT __destination_id FROM __hss_sapo_customers WHERE __id::text = @sapo_customer_item_id LIMIT 1;

-- fixture postgresql-ecf1749dc1aa581d4113
-- fixture
-- fixture
SELECT
  o.__id                                                                    AS __from_id,
  m.__id,
  CASE WHEN m.__id IS NOT NULL AND (m.packsize = 'fixture' OR pk.__id IS NOT NULL)
       THEN m.inventory_item_code ELSE NULL END                             AS __destination_id
FROM "__hss_sapo_return_order" o
LEFT JOIN "__hss_sapo_return_order_line" l ON l.order_id = o.id
LEFT JOIN "__hss_sapo_misa_amis_product_unit_map" m
  ON m.sku = l.sku AND m.is_main_unit = '1' AND m.is_active = '1'
LEFT JOIN "__hss_sapo_misa_amis_product_unit_map" pk
  ON pk.sku = l.sku AND pk.convert_rate_equals_packsize = '1' AND pk.is_active = '1'
WHERE o.__id = @__id

-- fixture postgresql-edff71517f775bd0a1dc
WITH s AS (
  SELECT
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'   THEN "value" END), ''), '1')      AS open_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture' THEN "value" END), ''), '1')      AS issued_st,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'              THEN "value" END), ''), 'fixture') AS mode,
    COALESCE(NULLIF(MAX(CASE WHEN "key" = 'fixture'      THEN "value" END), ''), '1')::int AS max_rows,
    COALESCE(MAX(CASE WHEN "key" = 'fixture'     THEN "value" END), '')            AS app_id
  FROM "**FixtureVariable1**"
  WHERE area = 'fixture' AND __status & (2|4) = 0
),
m AS (
  SELECT r.dw_voucher_request_id, r.org_refid, r.org_refno, r.voucher_type, r.refdate,
         r.voucher_request_status, r.app_info_config_id,
         s.open_st, s.mode, s.max_rows,
         string_to_array(s.open_st, ',')   AS open_arr,
         string_to_array(s.issued_st, ',') AS issued_arr
  FROM "**FixtureVariable2**" r
  CROSS JOIN s
  WHERE COALESCE(r.org_refno, '') <> ''
    AND COALESCE(r.refdate, '') <> ''
    AND s.app_id <> ''
    AND r.app_info_config_id = s.app_id
),
g AS (
  SELECT org_refno,
         COUNT(*)                                                        AS group_total,
         COUNT(*) FILTER (WHERE voucher_request_status = ANY(issued_arr)) AS group_issued
  FROM m
  GROUP BY org_refno
)
SELECT
  m.dw_voucher_request_id,
  m.org_refid,
  m.org_refno,
  m.voucher_type,
  m.refdate,
  to_char((m.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS from_date,
  to_char((m.refdate::timestamptz AT TIME ZONE 'fixture')::date - 1, 'fixture')
    || 'fixture' AS to_date,
  g.group_total::text  AS group_total,
  g.group_issued::text AS group_issued,
  m.app_info_config_id,
  m.open_st            AS open_status,
  m.mode
FROM m
JOIN g ON g.org_refno = m.org_refno
-- fixture
WHERE m.voucher_request_status = ANY(m.open_arr)
  -- fixture
  -- fixture
  -- fixture
  AND g.group_issued = 1
  AND g.group_total > 1
  -- fixture
  AND EXISTS (
    SELECT 1 FROM "**FixtureVariable3**" res
    WHERE res.org_ref_id = m.org_refid
  )
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  AND EXISTS (
    SELECT 1 FROM "**FixtureVariable4**" v
    WHERE v.code = m.org_refno
      AND COALESCE(v.__destination_id, '') NOT IN ('', '{}')
  )
ORDER BY m.org_refno, m.refdate
LIMIT (SELECT max_rows FROM s)

-- fixture postgresql-f1c5cf21e99ed62ee1a4
SELECT
  s.__id   as    __from_id,
  s.__id,
  v.id     as    __destination_id     
FROM __hss_misa_amis_product_stock s
JOIN __hss_sapo_products_variants v ON s.inventory_item_code = v.sku
WHERE v.status = 'fixture'

-- fixture postgresql-f309c937cb7f8e20b01c
SELECT p.inventory_item_code AS id
FROM __hss_sapo_products_variants v
INNER JOIN __hss_misa_amis_products p
  ON p.inventory_item_code = regexp_replace(v.sku, 'fixture', '')
WHERE v.__id = @__id
LIMIT 1

-- fixture postgresql-f3658f1f49aa747ad2ef
SELECT 
  s.__id              AS __from_id,
  s.__id              AS __id,
  s.__destination_id,
  m.sapo_warehouse_id
FROM __hss_sapo_product_stock s
INNER JOIN warehouses_mappings m on s.stock_id = m.amis_warehouse_id
WHERE s.__id =  any(@Ids)

-- fixture postgresql-f8f1949170084b26a48b
SELECT 
    s.__id              AS __from_id,
    s.__id              AS __id,
    m.amis_warehouse_id AS __destination_id
  FROM __hss_misa_amis_product_stock s
  JOIN **FixtureVariable1** m on s.stock_id = m.amis_warehouse_id

-- fixture postgresql-f9ae3acd77c6fbe230d7
SELECT r.item_id
FROM __hss_misa_amis_sales_order_callback_message cbm
INNER JOIN __hss_misa_amis_org_ref_id_resolver r
  ON r.org_ref_id::text = cbm.org_ref_id
  AND r.object_id::text = '10000000-0000-0000-0000-100000000000'
WHERE cbm.__id = @__id
LIMIT 1

-- fixture postgresql-fb02240ef953908106a5
SELECT 
    o.__id                AS __from_id,
    l.__id,
    l.__destination_id
FROM __hss_sapo_return_order_line l
INNER JOIN __hss_sapo_return_order o on o.id = l.order_id
WHERE o.__id =  any(@Ids);

-- fixture postgresql-fdf05163d9f58963ea6e
UPDATE __hss_sapo_return_order
SET __destination_id = 'fixture'
WHERE __id::text = @sapo_order_id;
UPDATE __hss_sapo_return_order
SET __status = '1'
WHERE __id::text = @sapo_order_id;
SELECT __destination_id FROM __hss_sapo_return_order WHERE __id::text = @sapo_order_id LIMIT 1;

-- fixture postgresql-fdf73db85474123173a7
SELECT 
  warehouse.amis_warehouse_id,
  warehouse.last_pull_time
FROM "**FixtureVariable1**" warehouse
WHERE (warehouse.__status & 2) != 2

-- fixture postgresql-fe255cb254394964496d
SELECT 
  warehouse.amis_warehouse_id,
  @last_pull_time                 AS last_pull_time
FROM "__hss_pgdb_warehousepullerconfigs" warehouse
WHERE (warehouse.__status & 2) != 2

-- fixture postgresql-fe2d50354234f5e096c4
SELECT m.__id AS __from_id, s.__id, s.id AS __destination_id
FROM **FixtureVariable1** m
INNER JOIN **FixtureVariable2** s
  ON (
    s.packsize_root_sku = m.inventory_item_code
    AND s.packsize_quantity::double precision = m.convert_rate::double precision
    AND s.status = 'fixture'
  ) OR (
    s.sku = m.inventory_item_code
    AND m.convert_rate = '1'
    AND s.status = 'fixture'
  )

-- fixture postgresql-fe4b6a71ef7a0b6f8d2a
SELECT r.item_id
FROM __hss_misa_amis_return_order_callback_message cbm
INNER JOIN __hss_misa_amis_org_ref_id_resolver r
  ON r.org_ref_id::text = cbm.org_ref_id
  AND r.object_id::text = '10000000-0000-0000-0000-100000000000'
WHERE cbm.__id = @__id
LIMIT 1

-- fixture postgresql-fff34edeb14ef61f5020
SELECT value AS threshold
FROM "__hss__profile_settings"
WHERE key = 'fixture'
AND __status & (2|4) = 0;

