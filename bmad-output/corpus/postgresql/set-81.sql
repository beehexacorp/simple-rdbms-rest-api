-- fixture postgresql-01ccc4787e59f3cd9018
SELECT p.shopify_location_id AS shopify_location_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** p ON p.bc_location_id = v.location_code
WHERE v.__id = @__id

-- fixture postgresql-056063dd3d13732a510e
select
  s.__destination_id,
  s.id as order_id
from "__hss_shopify_sales_order" s
left join "__hss_bc_posted_sales_invoices" t on t.external_document_numer = s.order_number
where s.__id = @__id

-- fixture postgresql-059337b4cf64691a1775
select 
  s.__id as __from_id,
  s.__id,
  s.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.external_document_numer = s.order_number

-- fixture postgresql-08214551f294a51cfa4b
SELECT 
    CUSTOMER.__id,
    CUSTOMER.email            AS email,
    CUSTOMER.first_name       AS first_name,
    CUSTOMER.last_name        AS last_name,
    CUSTOMER.default_address_country_code AS country_code,
    COALESCE(
        NULLIF(
            ARRAY_TO_STRING(
                ARRAY [
                  CASE WHEN CUSTOMER.default_address_country_code IS NULL THEN 'fixture' END,
                  CASE WHEN CUSTOMER.default_address_country_code != 'fixture' THEN 'fixture' END
                ],
                CONCAT(CHR(13), CHR(10))
            ),
            ''
        ),
        'fixture'
    )                 AS issues
FROM **FixtureVariable1** CUSTOMER
WHERE CUSTOMER.default_address_country_code != 'fixture' AND CUSTOMER.__id > UUID(@__id)
ORDER BY CUSTOMER.__id
LIMIT @__limit

-- fixture postgresql-0bb1eb0f8d0499e9a4cc
SELECT ITEM.__id,
      ITEM.id         AS id,
      ITEM.number     AS sku,
      ITEM.unit_cost  AS unit_cost,
      ITEM.unit_price AS unit_price,
      COALESCE(
          NULLIF(
              ARRAY_TO_STRING(
                  ARRAY [
                    CASE WHEN ITEM.unit_cost IS NULL THEN 'fixture' END,
                    CASE WHEN ITEM.unit_price IS NULL THEN 'fixture' END,
                    CASE WHEN ITEM.unit_price::float <= 0 THEN 'fixture' END,
                    CASE WHEN ITEM.unit_cost::float <= 0 THEN 'fixture' END
                  ],
                  CONCAT(CHR(13), CHR(10))
              ),
              ''
          ),
          'fixture'
      )               AS issues
FROM
  __hss_bc_product ITEM
WHERE
  (
    ITEM.unit_price IS NULL
    OR ITEM.unit_cost IS NULL
    OR ITEM.unit_price::float <= 0
    OR ITEM.unit_cost::float <= 0)
  AND ITEM.__id > UUID(@__id)
ORDER BY ITEM.__id
LIMIT @__limit

-- fixture postgresql-11e4f1ab251c5b431200
SELECT 
  id                                         AS bc_product_id,
  COALESCE(display_name, display_name_2, '') AS title,
  COALESCE(display_name, display_name_2, '') AS description,
  ''                                         AS vendor,
  COALESCE(type, '')                         AS type,
  COALESCE(item_category_code, '')           AS tags,
  COALESCE(number, '')                       AS sku,
  COALESCE(gtin, '')                         AS barcode,
  COALESCE(unit_price, '')                   AS price,
  '1'                                        AS weight
FROM __hss_bc_product v where v.__id = @__id

-- fixture postgresql-148fcf0d2a70dd713604
SELECT ITEM.__id,
      ITEM.id        AS id,
      ITEM.number    AS sku,
      ITEM.inventory AS inventory,
      COALESCE(
          NULLIF(
              ARRAY_TO_STRING(
                  ARRAY [
                    CASE WHEN ITEM.inventory IS NULL THEN 'fixture' END,
                    CASE WHEN ITEM.inventory::integer <= 0 THEN 'fixture' END
                  ],
              concat(CHR(13), CHR(10))
            ),
            ''
          ),
          'fixture'
      )              AS issues
FROM
  __hss_bc_inventory ITEM
WHERE
  (
    ITEM.inventory IS NULL
    OR ITEM.inventory::integer <= 0)
  AND ITEM.__id > UUID(@__id)
ORDER BY ITEM.__id
LIMIT @__limit

-- fixture postgresql-18d1c7c08790c279bb66
SELECT 
  id                                         AS bc_product_id,
  COALESCE(display_name, display_name_2, '') AS title,
  COALESCE(display_name, display_name_2, '') AS description,
  ''                                         AS vendor,
  COALESCE(type, '')                         AS type,
  COALESCE(item_category_code, '')           AS tags,
  COALESCE(number, '')                       AS sku,
  COALESCE(gtin, '')                         AS barcode,
  COALESCE(unit_price, '')                   AS price,
  '1'                                        AS weight
FROM **FixtureVariable1** v where v.__id = @__id

-- fixture postgresql-1a4808722bc63c767b2c
select to_char(to_timestamp(p.updated_at,'fixture') + interval '1' day, 'fixture') as updated_at
from __hss_shopify_product p
order by p.updated_at desc
limit 1;

-- fixture postgresql-213a45c1d54ef949e405
SELECT value AS tf_company_id
FROM "__hsr_profile_settings"
WHERE key = 'fixture'
AND area = 'fixture'
AND __status & (2|4) = 0

-- fixture postgresql-2b2be734664a13ae1d2a
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_number = s.order_number

-- fixture postgresql-2c4d4d7950192a3f9ce4
SELECT 
  COALESCE(c.customer_id)                  AS id,
  COALESCE(c.default_address_id)           AS addresses_id,
  COALESCE(c.first_name, c.last_name)      AS display_name,
  COALESCE(c.default_address_address1)     AS address1,
  COALESCE(c.default_address_address2)     AS address2,
  COALESCE(c.default_address_city)         AS city,
  COALESCE(c.default_address_province)     AS state,
  COALESCE(c.default_address_country_code) AS country,
  COALESCE(c.default_address_zip)          AS postal_code,
  COALESCE(c.phone)                        AS phone_number,
  COALESCE(c.email)                        AS email,
  COALESCE(c.currency)                     AS currency_code
FROM **FixtureVariable1** c
where c.__id = @__id

-- fixture postgresql-336af6657a719db307c4
SELECT 
    CUSTOMER.__id,
    CUSTOMER.email            AS email,
    CUSTOMER.first_name       AS first_name,
    CUSTOMER.last_name        AS last_name,
    CUSTOMER.default_address_country_code AS country_code,
    COALESCE(
        NULLIF(
            ARRAY_TO_STRING(
                ARRAY [
                  CASE WHEN CUSTOMER.default_address_country_code IS NULL THEN 'fixture' END,
                  CASE WHEN CUSTOMER.default_address_country_code != 'fixture' THEN 'fixture' END
                ],
                CONCAT(CHR(13), CHR(10))
            ),
            ''
        ),
        'fixture'
    )                 AS issues
FROM __hss_shopify_sales_order_customer CUSTOMER
WHERE CUSTOMER.default_address_country_code != 'fixture' AND CUSTOMER.__id > UUID(@__id)
ORDER BY CUSTOMER.__id
LIMIT @__limit

-- fixture postgresql-3aaf5c5349fd95fb54ea
SELECT ITEM.__id,
      ITEM.id           AS id,
      ITEM.number       AS sku,
      ITEM.display_name AS display_name,
      COALESCE(
          NULLIF(
              ARRAY_TO_STRING(
                  ARRAY [
                    CASE WHEN ITEM.number IS NULL THEN 'fixture' END,
                    CASE WHEN ITEM.display_name IS NULL THEN 'fixture' END,
                    CASE WHEN LENGTH(ITEM.number) > 32 THEN 'fixture' END,
                    CASE WHEN LENGTH(ITEM.display_name) > 256 THEN 'fixture' END,
                    CASE WHEN ITEM.number !~ 'fixture' THEN 'fixture'<>,.?/()[] )'fixture'^[a-zA-Z0-9\-_\[\]\(\)\s]+$'fixture'Item Display Name should not contains special characters( !@#$%^&*+={}|\:;"fixture

-- fixture postgresql-3d93cd3154978cca04aa
SELECT item_number AS sku, COALESCE(location_code, 'fixture') AS location_code, SUM(qty::numeric) AS qty
FROM **FixtureVariable1**
WHERE item_number = @sku
GROUP BY item_number, location_code

-- fixture postgresql-43d6aed91678766c81ae
SELECT 
  COALESCE(l.order_id)           AS order_id,
  COALESCE(l.line_item_id)       AS lines_item_id,
  COALESCE(l.order_number)       AS external_doc_no,
  COALESCE(l.line_item_sku)      AS item_no,
  COALESCE(l.line_item_quantity) AS quantity,
  COALESCE(l.line_item_price)    AS price,
  COALESCE(l.line_item_total_discount)    AS discount
FROM **FixtureVariable1** l
where l.order_number = @order_number

-- fixture postgresql-44001fd6b0b4bd845e28
select 
  s.__id       AS __from_id,
  l.__id,
  l.shopify_location_id         AS __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" l on l.bc_location_id = s.location_code
where l.__status & (2|4) = 0

-- fixture postgresql-48b04ce06b2f0a790d44
select to_char(to_timestamp(p.modified_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_posted_sales_invoices p
order by p.modified_at desc
limit 1;

-- fixture postgresql-4fb08c52967846592af3
select to_char(to_timestamp(p.updated_at,'fixture') + interval '1' day, 'fixture') as updated_at
from **FixtureVariable1** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-587d594491d04d0f0536
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.customer_id = s.customer_id

-- fixture postgresql-61228b0f65c385e0dbfa
SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_invalid_inventory
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_invalid_customer)::TEXT AS value 

UNION ALL
SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_invalid_order)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_invalid_price)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_invalid_sku)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_inventory_mismatch)::TEXT AS value 
  
UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_price_mismatch)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_sku_mismatch
    WHERE (__status & 2) = 0
  )::TEXT AS value

-- fixture postgresql-61408e7adb4b69560b73
SELECT 
  COALESCE(l.order_id)           AS order_id,
  COALESCE(l.line_item_id)       AS lines_item_id,
  COALESCE(l.order_number)       AS external_doc_no,
  COALESCE(l.line_item_sku)      AS item_no,
  COALESCE(l.line_item_quantity) AS quantity,
  COALESCE(l.line_item_price)    AS price,
  COALESCE(l.line_item_total_discount)    AS discount
FROM __hss_shopify_sales_order_lines l
where l.order_number = @order_number

-- fixture postgresql-66b485c885e274552522
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.number = s.number

-- fixture postgresql-67887e673901b924f649
SELECT COALESCE(v1.number, v2.sku)                                AS sku,
      CASE
        WHEN v1.number IS NOT NULL AND LENGTH(v1.number) > 0
          THEN v1.display_name
        WHEN v2.sku IS NOT NULL AND LENGTH(v2.sku) > 0
          THEN v2.title
        END                                                      AS product_name,
      CASE
        WHEN v1.number NOT IN (SELECT shopify_product.sku
                                FROM (SELECT v.*
                                      FROM __hss_shopify_product p
                                            LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) shopify_product)
          THEN 'fixture'
        WHEN v2.sku NOT IN (SELECT number FROM __hss_bc_product)
          THEN 'fixture' END AS issues
FROM __hss_bc_product v1
      LEFT JOIN (SELECT v.*
                  FROM __hss_shopify_product p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) v2 ON v2.sku = v1.number
WHERE v1.number NOT IN (SELECT shopify_product.sku
                        FROM (SELECT v.*
                              FROM __hss_shopify_product p
                                    LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) shopify_product)
  OR v2.sku NOT IN (SELECT number FROM __hss_bc_product)

-- fixture postgresql-6d432131e9c45b0c611c
SELECT p.shopify_location_id AS shopify_location_id
FROM __hss_bc_inventory v
LEFT JOIN __hss_msdbc_spf_warehouse_mappings p ON p.bc_location_id = v.location_code
WHERE v.__id = @__id

-- fixture postgresql-6f5fae0a96a156decb47
SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable2**
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable3**)::TEXT AS value 

UNION ALL
SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable4**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable5**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable6**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable7**)::TEXT AS value 
  
UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable8**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable9**
    WHERE (__status & 2) = 0
  )::TEXT AS value

-- fixture postgresql-6f981ebaada4acb805c6
SELECT 
  id                       AS bc_product_id,
  COALESCE(number, '')     AS sku,
  COALESCE(inventory, '1') AS stock
FROM **FixtureVariable1** v where v.__id = @__id

-- fixture postgresql-7a62849993100789f550
select 
  s.__id       AS __from_id,
  l.__id,
  l.shopify_location_id         AS __destination_id
from "__hss_bc_inventory" s
left join "__hss_msdbc_spf_warehouse_mappings" l on l.bc_location_id = s.location_code
where l.__status & (2|4) = 0

-- fixture postgresql-7c2f4dc83af10ec64986
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_sales_order" s
left join "__hss_shopify_sales_order_customer" t on t.customer_id = s.customer_id

-- fixture postgresql-805933b1832818654270
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_shopify_sales_order p
order by p.updated_at desc
limit 1;

-- fixture postgresql-8a3e6a827bd785999611
SELECT v1.number           AS sku,
      v1.unit_price       AS bc_price,
      v2.price            AS shopify_price,
      'fixture' AS issues
FROM __hss_bc_product v1
      LEFT JOIN (SELECT *
                  FROM __hss_shopify_product p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) v2 ON v2.sku = v1.number
WHERE (v1.unit_price::numeric - v2.price::numeric) > 0
  AND (
    ITEM.unit_price IS NOT NULL
    OR ITEM.unit_cost IS NOT NULL
    OR ITEM.unit_price::float <= 0
    OR ITEM.unit_cost::float <= 0)
ORDER BY v1.number

-- fixture postgresql-9c956982db88c600fe06
select
  s.__destination_id,
  s.id as order_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.external_document_numer = s.order_number
where s.__id = @__id

-- fixture postgresql-9cbd812ca6f9801b8c1f
select to_char(to_timestamp(p.last_modified_date_time,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_product p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-a440d58ddeaed53b13a9
SELECT value AS tf_company_id
FROM "**FixtureVariable1**"
WHERE key = 'fixture'
AND area = 'fixture'
AND __status & (2|4) = 0

-- fixture postgresql-a9bc7993682d2de103c5
SELECT ITEM.__id,
      ITEM.id         AS id,
      ITEM.number     AS sku,
      ITEM.unit_cost  AS unit_cost,
      ITEM.unit_price AS unit_price,
      COALESCE(
          NULLIF(
              ARRAY_TO_STRING(
                  ARRAY [
                    CASE WHEN ITEM.unit_cost IS NULL THEN 'fixture' END,
                    CASE WHEN ITEM.unit_price IS NULL THEN 'fixture' END,
                    CASE WHEN ITEM.unit_price::float <= 0 THEN 'fixture' END,
                    CASE WHEN ITEM.unit_cost::float <= 0 THEN 'fixture' END
                  ],
                  CONCAT(CHR(13), CHR(10))
              ),
              ''
          ),
          'fixture'
      )               AS issues
FROM
  **FixtureVariable1** ITEM
WHERE
  (
    ITEM.unit_price IS NULL
    OR ITEM.unit_cost IS NULL
    OR ITEM.unit_price::float <= 0
    OR ITEM.unit_cost::float <= 0)
  AND ITEM.__id > UUID(@__id)
ORDER BY ITEM.__id
LIMIT @__limit

-- fixture postgresql-ad0c7cbe1c73944dd19c
SELECT v1.number               AS sku,
      v1.inventory            AS bc_inventory,
      v2.inventory_quantity   AS shopify_inventory,
      'fixture' AS issues
FROM __hss_bc_product v1
      LEFT JOIN (SELECT *
                  FROM __hss_shopify_product p
                        LEFT JOIN __hss_shopify_product_variants v ON p.id = v.product_id) v2 ON v2.sku = v1.number
WHERE (v1.inventory::numeric - v2.inventory_quantity::numeric) > 0
ORDER BY v1.number

-- fixture postgresql-b30cd13fcee49ca2a93a
SELECT 
    SALES_ORDER.__id,
    SALES_ORDER.order_number as number,
    SALES_ORDER.__pushed_notes,
    COALESCE(
        NULLIF(
            ARRAY_TO_STRING(
                ARRAY [
                  CASE WHEN SALES_ORDER.__pushed_notes LIKE 'fixture'THEN 'fixture' END
                ],
                CONCAT(CHR(13), CHR(10))
            ),
            ''
        ),
        'fixture'
    )                 AS issues
FROM **FixtureVariable1** SALES_ORDER
WHERE SALES_ORDER.__pushed_notes LIKE 'fixture' AND SALES_ORDER.__id > UUID(@__id)
ORDER BY SALES_ORDER.__id
LIMIT @__limit

-- fixture postgresql-b411a9d2a83122a435e1
SELECT item_number AS sku, COALESCE(location_code, 'fixture') AS location_code, SUM(qty::numeric) AS qty
FROM __hss_bc_inventory
WHERE item_number = @sku
GROUP BY item_number, location_code

-- fixture postgresql-b8a13bfa88364b606ab3
SELECT ITEM.__id,
      ITEM.id        AS id,
      ITEM.number    AS sku,
      ITEM.inventory AS inventory,
      COALESCE(
          NULLIF(
              ARRAY_TO_STRING(
                  ARRAY [
                    CASE WHEN ITEM.inventory IS NULL THEN 'fixture' END,
                    CASE WHEN ITEM.inventory::integer <= 0 THEN 'fixture' END
                  ],
              concat(CHR(13), CHR(10))
            ),
            ''
          ),
          'fixture'
      )              AS issues
FROM
  **FixtureVariable1** ITEM
WHERE
  (
    ITEM.inventory IS NULL
    OR ITEM.inventory::integer <= 0)
  AND ITEM.__id > UUID(@__id)
ORDER BY ITEM.__id
LIMIT @__limit

-- fixture postgresql-b9a7bfa6b7a99c251a87
select
  s.id as order_id
from "**FixtureVariable1**" t
left join "**FixtureVariable2**" s on t.external_document_numer = s.order_number
where t.external_document_numer = @number
LIMIT 1;

-- fixture postgresql-bae48834edb0a674cb6e
SELECT 
  COALESCE(o.id)                                                               AS order_id,
  COALESCE(o.order_number)                                                      AS external_doc_no,
  COALESCE(split_part(o.created_at, 'fixture', 1))                                    AS order_date,
  COALESCE(split_part(o.created_at, 'fixture', 1))                                    AS posting_date,
  COALESCE(c.customer_no)                                                       AS customer_no,
  COALESCE(c.customer_no)                                                       AS bill_to_customer_no,
  COALESCE(CONCAT(o.shipping_address_first_name, o.shipping_address_last_name)) AS ship_to_name,
  COALESCE(CONCAT(o.shipping_address_first_name, o.shipping_address_last_name)) AS ship_to_contact,
  COALESCE(o.billing_address_address1)                                          AS sell_to_address1,
  COALESCE(o.billing_address_address2)                                          AS sell_to_address2,
  COALESCE(o.billing_address_city)                                              AS sell_to_city,
  COALESCE(o.billing_address_country_code)                                      AS sell_to_country,
  COALESCE(o.billing_address_province)                                          AS sell_to_state,
  COALESCE(o.billing_address_zip)                                               AS sell_to_postcode,
  COALESCE(o.shipping_address_address1)                                         AS ship_to_address1,
  COALESCE(o.shipping_address_address2)                                         AS ship_to_address2,
  COALESCE(o.shipping_address_city)                                             AS ship_to_city,
  COALESCE(o.shipping_address_country_code)                                     AS ship_to_country,
  COALESCE(o.shipping_address_province)                                         AS ship_to_state,
  COALESCE(o.shipping_address_zip)                                              AS ship_to_postcode,
  COALESCE(o.currency)                                                          AS currency_code,
  COALESCE(o.phone)                                                             AS phone_number,
  COALESCE(o.email, o.contact_email)                                            AS email
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** c on COALESCE(o.email, o.contact_email)  = c.email
where o.__id = @__id

-- fixture postgresql-c3eb1dd9265f8d27e142
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopify_sales_order" s
left join "__hss_shopify_sales_order_lines" t on t.order_number = s.order_number

-- fixture postgresql-c6349512351442ac81af
SELECT 
  COALESCE(c.customer_id)                  AS id,
  COALESCE(c.default_address_id)           AS addresses_id,
  COALESCE(c.first_name, c.last_name)      AS display_name,
  COALESCE(c.default_address_address1)     AS address1,
  COALESCE(c.default_address_address2)     AS address2,
  COALESCE(c.default_address_city)         AS city,
  COALESCE(c.default_address_province)     AS state,
  COALESCE(c.default_address_country_code) AS country,
  COALESCE(c.default_address_zip)          AS postal_code,
  COALESCE(c.phone)                        AS phone_number,
  COALESCE(c.email)                        AS email,
  COALESCE(c.currency)                     AS currency_code
FROM __hss_shopify_sales_order_customer c
where c.__id = @__id

-- fixture postgresql-cefd240026674dc4c661
SELECT 
  COALESCE(o.id)                                                               AS order_id,
  COALESCE(o.order_number)                                                      AS external_doc_no,
  COALESCE(split_part(o.created_at, 'fixture', 1))                                    AS order_date,
  COALESCE(split_part(o.created_at, 'fixture', 1))                                    AS posting_date,
  COALESCE(c.customer_no)                                                       AS customer_no,
  COALESCE(c.customer_no)                                                       AS bill_to_customer_no,
  COALESCE(CONCAT(o.shipping_address_first_name, o.shipping_address_last_name)) AS ship_to_name,
  COALESCE(CONCAT(o.shipping_address_first_name, o.shipping_address_last_name)) AS ship_to_contact,
  COALESCE(o.billing_address_address1)                                          AS sell_to_address1,
  COALESCE(o.billing_address_address2)                                          AS sell_to_address2,
  COALESCE(o.billing_address_city)                                              AS sell_to_city,
  COALESCE(o.billing_address_country_code)                                      AS sell_to_country,
  COALESCE(o.billing_address_province)                                          AS sell_to_state,
  COALESCE(o.billing_address_zip)                                               AS sell_to_postcode,
  COALESCE(o.shipping_address_address1)                                         AS ship_to_address1,
  COALESCE(o.shipping_address_address2)                                         AS ship_to_address2,
  COALESCE(o.shipping_address_city)                                             AS ship_to_city,
  COALESCE(o.shipping_address_country_code)                                     AS ship_to_country,
  COALESCE(o.shipping_address_province)                                         AS ship_to_state,
  COALESCE(o.shipping_address_zip)                                              AS ship_to_postcode,
  COALESCE(o.currency)                                                          AS currency_code,
  COALESCE(o.phone)                                                             AS phone_number,
  COALESCE(o.email, o.contact_email)                                            AS email
FROM __hss_shopify_sales_order o
LEFT JOIN __hss_bc_customer c on COALESCE(o.email, o.contact_email)  = c.email
where o.__id = @__id

-- fixture postgresql-dd5645db4535a0fe094a
select
  s.id as order_id
from "__hss_bc_posted_sales_invoices" t
left join "__hss_shopify_sales_order" s on t.external_document_numer = s.order_number
where t.external_document_numer = @number
LIMIT 1;

-- fixture postgresql-e24b9e3f3e6cbd727663
SELECT 
    SALES_ORDER.__id,
    SALES_ORDER.order_number as number,
    SALES_ORDER.__pushed_notes,
    COALESCE(
        NULLIF(
            ARRAY_TO_STRING(
                ARRAY [
                  CASE WHEN SALES_ORDER.__pushed_notes LIKE 'fixture'THEN 'fixture' END
                ],
                CONCAT(CHR(13), CHR(10))
            ),
            ''
        ),
        'fixture'
    )                 AS issues
FROM __hss_shopify_sales_order SALES_ORDER
WHERE SALES_ORDER.__pushed_notes LIKE 'fixture' AND SALES_ORDER.__id > UUID(@__id)
ORDER BY SALES_ORDER.__id
LIMIT @__limit

-- fixture postgresql-e68ee150efe1569c3273
select 
  s.__id AS __from_id,
  t.__id,
  t.__destination_id
from "__hss_bc_inventory" s
left join "__hss_bc_product" t on t.number = s.number

