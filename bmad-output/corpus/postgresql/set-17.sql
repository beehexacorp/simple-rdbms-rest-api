-- fixture postgresql-00fc28c34a72898be7ad
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.description,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  **FixtureVariable1** STOCK_ITEM

WHERE
  STOCK_ITEM.code IS NULL

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-01400b460a8fc6e41bf7
select
  s.__destination_id as invoice_no,
  p.order_name
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" s on p.order_name = s.order_name
where p.__id = @__id

-- fixture postgresql-01baa89e11b2068cad40
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name as full_name,
  CUSTOMER.email,
  CUSTOMER.phone
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.nick_name ~ '{}'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-0227c6f6ef238db46799
SELECT
  cu.id,
  cu.email,
  ARRAY_TO_STRING(
    ARRAY [
        CASE WHEN cu.email IS NULL THEN 'fixture' END,
        -- fixture
        CASE WHEN (case
                    when cu.default_address_country_code is not null
                      then cu.default_address_country_code
                    when sh.country_code is not null
                      then sh.country_code
                    else 'fixture'  
                  end) = 'fixture' THEN 'fixture'
        END,
        CASE WHEN cu.__destination_id = '{}' THEN 'fixture' END
    ],
    CONCAT(CHR(13), CHR(10))
) AS issues,
cu.created_at,
cu.updated_at
FROM "__hss_shopline_customer" cu
LEFT JOIN "__hss_shopline_customer_shipping_address" sh ON cu.id = sh.customer_id
WHERE cu.__destination_id IS NULL OR cu.__destination_id = '{}'

-- fixture postgresql-03c6a07b4a45699df18e
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title

FROM 
  __hss_shopline_product_variants PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_sku !~ 'fixture'

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-043fec44be89efea6120
SELECT
  SHOPLINE_PRODUCT_VARIANT.__id,
  
  SHOPLINE_PRODUCT_VARIANT.variant_sku,
  SHOPLINE_PRODUCT_VARIANT.product_id,
  SHOPLINE_PRODUCT_VARIANT.variant_id,
  SHOPLINE_PRODUCT_VARIANT.product_status,
  SHOPLINE_PRODUCT_VARIANT.product_title,
  SHOPLINE_PRODUCT_VARIANT.variant_title
  
FROM "**FixtureVariable1**" SHOPLINE_PRODUCT_VARIANT

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "**FixtureVariable2**" SQL_ACCOUNTING_STOCK_ITEM
    WHERE SQL_ACCOUNTING_STOCK_ITEM.code = SHOPLINE_PRODUCT_VARIANT.variant_sku
  )

  AND (
    SHOPLINE_PRODUCT_VARIANT.__id > UUID(@__id)
    AND (SHOPLINE_PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY
  SHOPLINE_PRODUCT_VARIANT.__id

LIMIT @__limit;

-- fixture postgresql-045a12fe1e7139d67122
select 
  s.__id as __from_id,
  s.__id,
  t.variant_sku as __destination_id
from "__hss_shopline_product_variants" s
left join "__hss_variant_test" t on t.variant_sku = s.variant_sku and t.allowed_sync = '1'

-- fixture postgresql-05178eacb1a55a3995b1
select 
  s.__id as __from_id,
  s.__id,
  case
    when s.default_address_country_code is not null
      then s.default_address_country_code
    when a.country_code is not null
      then a.country_code
  end as __destination_id,
  a.country,
  a.country_code
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" a on s.id = a.customer_id

-- fixture postgresql-05520eeb1d9b4e30cf41
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.description,
  STOCK_ITEM.ref_price as price,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  __hss_sqlaccounting_stockitems STOCK_ITEM

WHERE
  STOCK_ITEM.ref_price IS NULL

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-0807b2efe86f1f9b88d7
select 
  s.__id as __from_id,
  l.__id,
  CASE 
    WHEN LOWER(pv.product_tags) LIKE 'fixture' 
    THEN sp.item_code 
  ELSE p.code 
  END as __destination_id
from "__hss_shopline_salesorder" s
left join "__hss_shopline_salesorderline" l on s.order_name = l.order_name
left join "__hss_shopline_product_variants" pv on l.sku = pv.variant_sku and pv.__destination_id is distinct from '{}'
left join "__hss_google_sheet_service_product_details" sp on l.sku = sp.service_code and sp.__destination_id is distinct from '{}' and sp.item_code is not null
left join "__hss_sqlaccounting_stockitems" p on l.sku = p.code and p.__destination_id is distinct from '{}'

-- fixture postgresql-082855b51895b1a11340
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  PRODUCT_VARIANT.variant_sku

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_sku IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-08cc8bb6621fa8a7e3e0
select
  p.order_name,
  s.fee
from "__hss_shopline_sales_order_payments" p
left join "__hss_shopline_balance_transactions" s on p.order_id = s.source_order_id
where p.__id = @__id

-- fixture postgresql-0bd8eec5522d9ba1d39c
select
  case
    when s.default_address_country_code is not null
      then s.default_address_country_code
    when a.country_code is not null
      then a.country_code
  end as country_code,
  a.country
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" a on s.id = a.customer_id
where s.__id = @__id

-- fixture postgresql-0bffb58553520ef6e252
select 
  p.__id as __from_id,
  p.__id,
  s.__destination_id
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" s on p.order_name = s.order_name

-- fixture postgresql-0ccb80d9ecd685481b9d
select 
  p.__id as __from_id,
  p.__id,
  s.__destination_id
from "__hss_sql_accounting_sqlaccounting_customerpayment" p
left join "__hss_sql_accounting_sqlaccounting_customerinvoice" i on p.to_dockey = i.doc_key 
left join "__hss_shopline_salesorder" s on i.doc_no = s.__destination_id
where
  s.id is not null
  and s.__destination_id is not null
  and i.__destination_id is distinct from '{}'
  and s.__destination_id is distinct from '{}'

-- fixture postgresql-0dafb698cb50b58b04a7
select
  s.__destination_id as order_name,
  s.id as order_id,
  s.gateway
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" i on p.to_dockey = i.doc_key and i.__destination_id is distinct from '{}' 
left join "**FixtureVariable3**" s on i.doc_no = s.__destination_id and i.__destination_id is distinct from '{}' and s.__destination_id is distinct from '{}'
where p.__id = @__id

-- fixture postgresql-0db65927adb0572d28a0
select 
  case
    when p.pay_status = 'fixture'
      then 'fixture'
    else 
      'fixture'
  end as payment_method_order_type,
  case
    when p.pay_status = 'fixture'
      then ''
    else 
      'fixture'
  end as payment_method_term
from "__hss_shopline_salesorder" s
left join "__hss_shopline_sales_order_payments" p on s.order_name = p.order_name
where s.__id = @__id

-- fixture postgresql-0de9cb8e646459568a37
select 
  p.__id as __from_id,
  p.__id,
  s.__destination_id
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" i on p.to_dockey = i.doc_key 
left join "**FixtureVariable3**" s on i.doc_no = s.__destination_id
where
  s.id is not null
  and s.__destination_id is not null
  and i.__destination_id is distinct from '{}'
  and s.__destination_id is distinct from '{}'

-- fixture postgresql-0eda2ba85eb4bc7e5ad1
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.phone

FROM "__hss_shopline_customer" CUSTOMER

WHERE
  CUSTOMER.phone !~ 'fixture' 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-118136ef4c458e3461f3
select
  p.order_name,
  s.fee
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" s on p.order_id = s.source_order_id
where p.__id = @__id

-- fixture postgresql-186490e468025e31fbd7
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  PRODUCT_VARIANT.variant_sku

FROM 
  "__hss_shopline_product_variants" PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_image IS NULL

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-1954e6fc1eb2fb329ac1
select 
  s.__id as __from_id,
  s.__id,
  case
    when s.default_address_country_code is not null
      then s.default_address_country_code
    when a.country_code is not null
      then a.country_code
  end as __destination_id,
  a.country,
  a.country_code
from "__hss_shopline_customer" s
left join "__hss_shopline_customer_shipping_address" a on s.id = a.customer_id

-- fixture postgresql-1e19ed1d6c196ac4f166
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sqlaccounting_stock_adjustments_detail" s
left join "__hss_shopline_product_variants" t on t.variant_sku = s.item_code

-- fixture postgresql-1e2ddd1f8c44454968da
select 
  p.__id as __from_id,
  p.__id,
  s.__destination_id
from "__hss_shopline_sales_order_payments" p
left join "__hss_shopline_salesorder" s on p.order_name = s.order_name

-- fixture postgresql-1e5a2a4484ca3e43aecc
select item_code
from __hss_sql_accounting_products p
where item_code = @variant_sku
limit 1;

-- fixture postgresql-20b179f9dc392ab41520
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.email = s.email

-- fixture postgresql-22e442d99aa9522f7dd7
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.description,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.code,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  **FixtureVariable1** STOCK_ITEM

WHERE
  STOCK_ITEM.code ~ '{}'
  
  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-231ae5d3b637b59548b9
select
  case
    when s.default_address_country_code is not null
      then s.default_address_country_code
    when a.country_code is not null
      then a.country_code
  end as country_code,
  a.country
from "__hss_shopline_customer" s
left join "__hss_shopline_customer_shipping_address" a on s.id = a.customer_id
where s.__id = @__id

-- fixture postgresql-28b23f7a6cccfafa87d6
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title

FROM 
  __hss_shopline_product_variants PRODUCT_VARIANT

WHERE
  NOT EXISTS (
    SELECT 1
    FROM __hss_shopline_inventory INVENTORY
    WHERE INVENTORY.inventory_item_id = PRODUCT_VARIANT.variant_inventory_item_id
  )

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-28d3c94d6f5c860093a2
select
  s.__destination_id as order_name,
  s.id as order_id,
  s.gateway
from "__hss_sql_accounting_sqlaccounting_customerpayment" p
left join "__hss_sql_accounting_sqlaccounting_customerinvoice" i on p.to_dockey = i.doc_key and i.__destination_id is distinct from '{}' 
left join "__hss_shopline_salesorder" s on i.doc_no = s.__destination_id and i.__destination_id is distinct from '{}' and s.__destination_id is distinct from '{}'
where p.__id = @__id

-- fixture postgresql-290a4550a4096649237e
WITH duplicated_emails AS (
    SELECT email
    FROM __hss_shopline_customer
    WHERE email IS NOT NULL
    GROUP BY email
    HAVING COUNT(*) > 1
  )
  SELECT 
    sp.email,
    sp.status,
    sp.nick_name,
    sp.last_name,
    sp.first_name,
    sp.id,
    sp.phone
  FROM __hss_shopline_customer sp
  INNER JOIN duplicated_emails ds 
    ON sp.email = ds.email
  ORDER BY sp.email, sp.__id;

-- fixture postgresql-2990d8010bec194bcb0b
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone,
  CUSTOMER.first_name,
  CUSTOMER.last_name,
  CUSTOMER.status

FROM "__hss_shopline_customer" CUSTOMER

WHERE
  CUSTOMER.last_name IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-2bb0aa9b6dd1a3830083
SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.product_title,
  PRODUCT.product_body_html

FROM 
  "**FixtureVariable1**" PRODUCT

WHERE LENGTH(product_body_html) < 100

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-2dd882ce47357baa6d57
SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.product_title,
  PRODUCT.product_status

FROM 
  "**FixtureVariable1**" PRODUCT

WHERE
  PRODUCT.product_title ~ '{}'
  
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-2edc9e76714d1c8133d2
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.description,
  STOCK_ITEM.bals_qty,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  __hss_sqlaccounting_stockitems STOCK_ITEM

WHERE
  STOCK_ITEM.bals_qty::NUMERIC < 0

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-2fb641533d50b8b9affa
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  PRODUCT_VARIANT.variant_price

FROM 
  __hss_shopline_product_variants PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_price::NUMERIC < 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-30436e97b02bdbb158ae
select (now()::date - to_timestamp(c.last_modified::int8)::timestamptz::date) AS day
from **FixtureVariable1** c
order by c.last_modified desc
limit 1;

-- fixture postgresql-3051de1e37f37d194ac8
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_sku !~ 'fixture'
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-34d57b6471c3af3aed93
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  PRODUCT_VARIANT.variant_sku

FROM 
  __hss_shopline_product_variants PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_sku IS NULL

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-3526f58bf244480ff171
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  INVENTORY.available

FROM 
  **FixtureVariable1** PRODUCT_VARIANT
  LEFT JOIN **FixtureVariable2** INVENTORY ON INVENTORY.inventory_item_id = PRODUCT_VARIANT.variant_inventory_item_id

WHERE
  INVENTORY.available::NUMERIC < 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-36f12289a91afe3760fa
SELECT
  SHOPLINE_PRODUCT_VARIANT.__id,

  SHOPLINE_PRODUCT_VARIANT.variant_sku,
  SHOPLINE_PRODUCT_VARIANT.product_id,
  SHOPLINE_PRODUCT_VARIANT.variant_id,
  SHOPLINE_PRODUCT_VARIANT.product_status,
  SHOPLINE_PRODUCT_VARIANT.product_title,
  SHOPLINE_PRODUCT_VARIANT.variant_title
  
FROM "**FixtureVariable1**" SHOPLINE_PRODUCT_VARIANT
INNER JOIN "**FixtureVariable2**" SQL_ACCOUNTING_STOCK_ITEM ON SQL_ACCOUNTING_STOCK_ITEM.code = SHOPLINE_PRODUCT_VARIANT.variant_sku

WHERE
  SHOPLINE_PRODUCT_VARIANT.__id > UUID(@__id) 

ORDER BY
  SHOPLINE_PRODUCT_VARIANT.__id

LIMIT @__limit;

-- fixture postgresql-376acd42bd610d1a9bed
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  INVENTORY.inventory_item_id,
  INVENTORY.location_id,
  INVENTORY.available as available_quantity

FROM 
  __hss_shopline_product_variants PRODUCT_VARIANT
  LEFT JOIN __hss_shopline_inventory INVENTORY ON INVENTORY.inventory_item_id = PRODUCT_VARIANT.variant_inventory_item_id

WHERE
  INVENTORY.available::NUMERIC = 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-3a3a29caf32f34076037
select 
  s.__id as __from_id,
  s.__id,
  t.variant_sku as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_sku = s.sql_item_code and t.allowed_sync = '1'

-- fixture postgresql-3a79d6f56c3f36351f69
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  PRODUCT_VARIANT.variant_price

FROM 
  __hss_shopline_product_variants PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_price::NUMERIC = 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-3ac4bc0127f5a5c64e67
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.description,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.code,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  __hss_sqlaccounting_stockitems STOCK_ITEM

WHERE
  STOCK_ITEM.code ~ '{}'

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-3b0e2c2c2d2d831caadd
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  PRODUCT_VARIANT.variant_sku

FROM 
  "**FixtureVariable1**" PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_image IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-3e213ae2e49294f65902
WITH CTE AS (
  SELECT DISTINCT PRODUCT_VARIANT.variant_sku

  FROM **FixtureVariable1** PRODUCT_VARIANT
  
  WHERE
    PRODUCT_VARIANT.variant_sku IS NOT NULL
    AND (PRODUCT_VARIANT.__status & 2) = 0
    AND EXISTS (
      SELECT 1 
      FROM **FixtureVariable1** PRODUCT_VARIANT_2 
      WHERE PRODUCT_VARIANT_2.variant_sku = PRODUCT_VARIANT.variant_sku AND PRODUCT_VARIANT_2.__id != PRODUCT_VARIANT.__id
    ) 
)

SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title

FROM 
  **FixtureVariable1** PRODUCT_VARIANT
  
WHERE 
  EXISTS (SELECT 1 FROM CTE WHERE CTE.variant_sku = PRODUCT_VARIANT.variant_sku)
  AND PRODUCT_VARIANT.__id > UUID(@__id)

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-3fb6536bdf57d4fcdecf
SELECT NOW()::date - s.doc_date::timestamptz::date AS day
from __hss_sql_accounting_sqlaccounting_customerpayment s
order by s.doc_date desc                                                                                                                                                                                          
limit 1;

-- fixture postgresql-3fd995613caf4c68960c
select s.code, p.variant_id, p.product_id
from __hss_sqlaccounting_stockitems s
left join __hss_shopline_product_variants p on s.code = p.variant_sku and p.__destination_id is distinct from '{}'
where s.code = @code
limit 1

-- fixture postgresql-400a6384519907fd147b
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE LENGTH(variant_sku) > 40

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-40705a1202718abef9f0
WITH duplicated_phones AS (
    SELECT phone
    FROM __hss_shopline_customer
    WHERE phone IS NOT NULL
    GROUP BY phone
    HAVING COUNT(*) > 1
  )
  SELECT 
    sp.email,
    sp.status,
    sp.nick_name,
    sp.last_name,
    sp.first_name,
    sp.id,
    sp.phone
  FROM __hss_shopline_customer sp
  INNER JOIN duplicated_phones ds 
    ON sp.phone = ds.phone
  ORDER BY sp.phone, sp.__id;

-- fixture postgresql-40a54decbcd695fd3599
SELECT NOW()::date - s.doc_date::timestamptz::date AS day
from __hss_sqlaccounting_stock_adjustments s
order by s.doc_date desc                                                                                                                                                                                          
limit 1;

-- fixture postgresql-4196c6086bf51738d1cb
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone,
  CUSTOMER.first_name,
  CUSTOMER.last_name,
  CUSTOMER.status
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.first_name IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-43522056cfd1c45f627d
SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.product_title

FROM 
  "__hss_shopline_products" PRODUCT

WHERE
  PRODUCT.product_image IS NULL

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-446560a7163fe31cc020
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.description,
  STOCK_ITEM.ref_price,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  __hss_sqlaccounting_stockitems STOCK_ITEM

WHERE
  STOCK_ITEM.ref_price::NUMERIC = 0

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-478f83257155803f554e
select (now()::date - to_timestamp(s.lastmodified::int8)::timestamptz::date) AS day
from **FixtureVariable1** s
order by s.lastmodified desc                                                                                                                                                                                          
limit 1;

-- fixture postgresql-489f0fdda8876f7c6b04
SELECT
    GG_SHEET_SERVICE_DETAILS.__id,

    GG_SHEET_SERVICE_DETAILS.item_code,
    GG_SHEET_SERVICE_DETAILS.tools as disposable_item_name

  FROM "__hss_google_sheet_service_product_details" GG_SHEET_SERVICE_DETAILS

  WHERE
    NOT EXISTS (
      SELECT 1
      FROM "__hss_sqlaccounting_stockitems" SQL_ACCOUNT_ITEM
      WHERE GG_SHEET_SERVICE_DETAILS.item_code = SQL_ACCOUNT_ITEM.code
    )

  ORDER BY
    GG_SHEET_SERVICE_DETAILS.__id

  LIMIT @__limit;

-- fixture postgresql-4c709324f127c6d44710
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  PRODUCT_VARIANT.variant_price

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_price::NUMERIC < 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-4d07c181dbf574089f89
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_shopline_salesorder p
order by p.updated_at desc
limit 1;

-- fixture postgresql-4d301e61e1e8d5f8c053
select to_char(p.product_updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_shopline_products p
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-4efb8b2bac9221fe3d96
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.variant_price,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_price IS NULL

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-501870f6e0f681f054a2
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name as full_name,
  CUSTOMER.email,
  CUSTOMER.phone

FROM "__hss_shopline_customer" CUSTOMER

WHERE
  CUSTOMER.nick_name ~ '{}'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-50c5c9c2bad4552838a4
select 
  s.__id as __from_id,
  s.__id,
  t.variant_sku as __destination_id
from "__hss_shopline_variant_inventory_item" s
left join "__hss_variant_test" t on t.variant_sku = s.variant_sku and t.allowed_sync = '1'

-- fixture postgresql-50d17e1018d6176360b7
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone,
  CUSTOMER.default_address_zip,
  CUSTOMER.default_address_country,
  CUSTOMER.default_address_address1,
  CUSTOMER.default_address_address2,
  CUSTOMER.default_address_city,
  CUSTOMER.default_address_province_code,
  CUSTOMER.default_address_country_code,
  CUSTOMER.default_address_province

FROM "__hss_shopline_customer" CUSTOMER

WHERE
  CUSTOMER.default_address_zip IS NULL
  OR CUSTOMER.default_address_country IS NULL
  OR CUSTOMER.default_address_address1 IS NULL
  OR CUSTOMER.default_address_address2 IS NULL
  OR CUSTOMER.default_address_city IS NULL
  OR CUSTOMER.default_address_province_code IS NULL
  OR CUSTOMER.default_address_country_code IS NULL
  OR CUSTOMER.default_address_province IS NULL

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-511137bb54a12f5cfc36
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.product_title IS NULL
  
  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-51778dd512f5c3cf48b2
SELECT
  v.variant_sku as sku,
  v.variant_inventory_item_id as inventory_item_id,
  i.available as shopline_available_quantity,
  s.sql_item_quantity as sql_account_quantity,
  cast((i.available::numeric - s.sql_item_quantity::numeric) as varchar) as difference
FROM "**FixtureVariable1**" i
LEFT JOIN "**FixtureVariable2**" v on i.inventory_item_id = v.variant_inventory_item_id
LEFT JOIN "**FixtureVariable3**" s on v.variant_sku = s.sql_item_code
WHERE (i.available::numeric - s.sql_item_quantity::numeric) != 0

-- fixture postgresql-5737de77a941fbd58953
select to_char(p.product_updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from **FixtureVariable1** p
order by p.product_updated_at desc
limit 1;

-- fixture postgresql-57d48b4d3c62f193ca18
WITH duplicated_skus AS (
    SELECT variant_sku
    FROM __hss_shopline_product_variants
    WHERE variant_sku IS NOT NULL
    GROUP BY variant_sku
    HAVING COUNT(*) > 1
  )
  SELECT 
    sp.variant_sku,
    sp.product_id,
    sp.variant_id,
    sp.product_status,
    sp.product_title,
    sp.variant_title
  FROM __hss_shopline_product_variants sp
  INNER JOIN duplicated_skus ds 
    ON sp.variant_sku = ds.variant_sku
  ORDER BY sp.variant_sku, sp.__id;

-- fixture postgresql-58a0c1b3c5cd63eb447c
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.description,
  STOCK_ITEM.bals_qty,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  **FixtureVariable1** STOCK_ITEM

WHERE
  STOCK_ITEM.bals_qty::NUMERIC < 0

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-595902bf18b890d1ff98
select 
  s.__id as __from_id,
  s.__id,
  t.variant_sku as __destination_id
from "__hss_shopline_sql_accounting_stock_delta" s
left join "__hss_variant_test" t on t.variant_sku = s.sql_item_code and t.allowed_sync = '1'

-- fixture postgresql-5be7d7f9aa72fed2b7cf
SELECT
  PRODUCT.__id,
  PRODUCT.product_id

FROM 
  "__hss_shopline_products" PRODUCT

WHERE
  PRODUCT.product_title IS NULL

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-5db7d48efc66a179212a
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  INVENTORY.available

FROM 
  __hss_shopline_product_variants PRODUCT_VARIANT
  LEFT JOIN __hss_shopline_inventory INVENTORY ON INVENTORY.inventory_item_id = PRODUCT_VARIANT.variant_inventory_item_id

WHERE
  INVENTORY.available::NUMERIC < 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-5df05105a2787ed2f6f0
select (now()::date - to_timestamp(c.last_modified::int8)::timestamptz::date) AS day
from __hss_sqlaccounting_customer c
order by c.last_modified desc
limit 1;

-- fixture postgresql-5e1777bf66632cc9a37e
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.description,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  __hss_sqlaccounting_stockitems STOCK_ITEM

WHERE
  STOCK_ITEM.code IS NULL

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-5e34d5fd6b81df96f075
SELECT
  cu.id,
  cu.email,
  ARRAY_TO_STRING(
    ARRAY [
        CASE WHEN cu.email IS NULL THEN 'fixture' END,
        -- fixture
        CASE WHEN (case
                    when cu.default_address_country_code is not null
                      then cu.default_address_country_code
                    when sh.country_code is not null
                      then sh.country_code
                    else 'fixture'  
                  end) = 'fixture' THEN 'fixture'
        END,
        CASE WHEN cu.__destination_id = '{}' THEN 'fixture' END
    ],
    CONCAT(CHR(13), CHR(10))
) AS issues,
cu.created_at,
cu.updated_at
FROM "**FixtureVariable1**" cu
LEFT JOIN "**FixtureVariable2**" sh ON cu.id = sh.customer_id
WHERE cu.__destination_id IS NULL OR cu.__destination_id = '{}'

-- fixture postgresql-5ee2aaa51cceb91836af
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email

FROM "__hss_shopline_customer" CUSTOMER

WHERE
  CUSTOMER.phone IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-6042b5399f4e23d8cfa2
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.email !~ 'fixture'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-612b93fb84126c722252
select (now()::date - to_timestamp(s.lastmodified::int8)::timestamptz::date) AS day
from __hss_sql_sqlaccounting_item_template s
order by s.lastmodified desc                                                                                                                                                                                          
limit 1;

-- fixture postgresql-612f415536c6e0ce3991
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.bals_qty,
  STOCK_ITEM.description,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  **FixtureVariable1** STOCK_ITEM

WHERE
  STOCK_ITEM.bals_qty::NUMERIC = 0

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-618ee1fb424e5a764a3b
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.description,
  STOCK_ITEM.ref_price,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  **FixtureVariable1** STOCK_ITEM

WHERE
  STOCK_ITEM.ref_price::NUMERIC = 0

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-6589b7f8c0ab0515d55d
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone,
  CUSTOMER.first_name,
  CUSTOMER.last_name,
  CUSTOMER.status

FROM "__hss_shopline_customer" CUSTOMER

WHERE
  CUSTOMER.first_name IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-659f83375490681a10fe
SELECT
  SHOPLINE_PRODUCT_VARIANT.__id,

  SHOPLINE_PRODUCT_VARIANT.variant_sku,
  SHOPLINE_PRODUCT_VARIANT.product_id,
  SHOPLINE_PRODUCT_VARIANT.variant_id,
  SHOPLINE_PRODUCT_VARIANT.product_status,
  SHOPLINE_PRODUCT_VARIANT.product_title,
  SHOPLINE_PRODUCT_VARIANT.variant_title

FROM "__hss_shopline_product_variants" SHOPLINE_PRODUCT_VARIANT

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "__hss_sqlaccounting_stockitems" SQL_ACCOUNTING_STOCK_ITEM
    WHERE SQL_ACCOUNTING_STOCK_ITEM.code = SHOPLINE_PRODUCT_VARIANT.variant_sku
  )

  AND (
    SHOPLINE_PRODUCT_VARIANT.__id > UUID(@__id)
    AND (SHOPLINE_PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY
  SHOPLINE_PRODUCT_VARIANT.__id

LIMIT @__limit;

-- fixture postgresql-66e2791d9c090c0da37a
SELECT
  v.variant_sku as sku,
  v.variant_inventory_item_id as inventory_item_id,
  i.available as shopline_available_quantity,
  s.sql_item_quantity as sql_account_quantity,
  cast((i.available::numeric - s.sql_item_quantity::numeric) as varchar) as difference
FROM "__hss_shopline_inventory_level_update" i
LEFT JOIN "__hss_shopline_product_variants" v on i.inventory_item_id = v.variant_inventory_item_id
LEFT JOIN "__hss_sql_accounting_stock_item_mapper" s on v.variant_sku = s.sql_item_code
WHERE (i.available::numeric - s.sql_item_quantity::numeric) != 0

-- fixture postgresql-6d5745c5d866eb76900e
update __hss_shopline_inventory_level_update
set __status = 1
from __hss_sqlaccounting_stock_adjustments_detail s
left join __hss_shopline_product_variants v on s.item_code = v.variant_sku
where __hss_shopline_inventory_level_update.inventory_item_id = v.variant_inventory_item_id
returning v.variant_inventory_item_id;

-- fixture postgresql-6d9bb5a58e08a6eda0d2
select 
  s.__id as __from_id,
  s.__id,
  t.variant_sku as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_sku = s.variant_sku and t.allowed_sync = '1'

-- fixture postgresql-70a1624a4711e4a822f1
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from **FixtureVariable1** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-7230143be56109adab8d
SELECT
    GG_SHEET_SERVICE_DETAILS.__id,
    
    GG_SHEET_SERVICE_DETAILS.item_code,
    GG_SHEET_SERVICE_DETAILS.tools as disposable_item_name
    
  FROM "**FixtureVariable1**" GG_SHEET_SERVICE_DETAILS

  WHERE
    NOT EXISTS (
      SELECT 1
      FROM "**FixtureVariable2**" SQL_ACCOUNT_ITEM
      WHERE GG_SHEET_SERVICE_DETAILS.item_code = SQL_ACCOUNT_ITEM.code
    )

  ORDER BY
    GG_SHEET_SERVICE_DETAILS.__id

  LIMIT @__limit;

-- fixture postgresql-735d716dd1bf76803be1
SELECT NOW()::date - s.doc_date::timestamptz::date AS day
from __hss_sql_accounting_sqlaccounting_customerinvoice s
order by s.doc_date desc                                                                                                                                                                                          
limit 1;

-- fixture postgresql-73730716b92f3a955dda
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title

FROM 
  __hss_shopline_product_variants PRODUCT_VARIANT

WHERE LENGTH(variant_sku) > 40

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-7425273952d228487c15
SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.product_title

FROM 
  "**FixtureVariable1**" PRODUCT

WHERE LENGTH(product_title) > 100

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-75e79c93396394d8d5df
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_shopline_salesorder" s
left join "__hss_shopline_customer" t on t.email = s.email

-- fixture postgresql-778d534ef262839d2a46
select 
  s.__id as __from_id,
  s.__id,
  t.shopline_location_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sql_accounting_location_id = s.location

-- fixture postgresql-793ee81a8959c2b4fba6
SELECT
  ARRAY_TO_STRING(
      ARRAY [
          CASE WHEN so.__is_valid = false THEN 'fixture' END,
          CASE WHEN cu.__destination_id IS NULL THEN 'fixture' || COALESCE(cu.email, 'fixture') END,
          CASE 
              WHEN (CASE WHEN st.code IS NOT NULL THEN st.code ELSE 'fixture' END) = 'fixture' 
              THEN CONCAT('- ',  
              STRING_AGG(
                  CASE 
                      WHEN li.sku IS NULL THEN CONCAT('fixture', li.title)
                      WHEN st.code IS NULL THEN CONCAT('fixture', li.sku)
                  END, 
                  ', '
              )) 
          END,
          -- fixture
          CASE WHEN so.__destination_id = '{}' THEN 'fixture' END
      ],
      CONCAT(CHR(13), CHR(10))
  ) AS issues,
  so.id,
  so.order_name,
  so.email as customer_email,
  so.status,
  so.created_at,
  so.updated_at
FROM __hss_shopline_salesorder so
LEFT JOIN __hss_shopline_customer cu ON so.email = cu.email
LEFT JOIN __hss_shopline_salesorderline li ON so.order_name = li.order_name
LEFT JOIN __hss_sqlaccounting_stockitems st ON li.sku = st.code AND st.__destination_id IS DISTINCT FROM '{}'
WHERE (so.__destination_id IS NULL OR so.__destination_id = '{}') AND so.status IS DISTINCT FROM 'fixture'
GROUP BY so.id, so.order_name, so.status, so.email, so.created_at, so.updated_at, so.__is_valid, cu.email, cu.__destination_id, st.code, so.__destination_id, li.sku, li.title

-- fixture postgresql-7ac4295b0a7694716bd3
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone,
  CUSTOMER.default_address_zip,
  CUSTOMER.default_address_country,
  CUSTOMER.default_address_address1,
  CUSTOMER.default_address_address2,
  CUSTOMER.default_address_city,
  CUSTOMER.default_address_province_code,
  CUSTOMER.default_address_country_code,
  CUSTOMER.default_address_province
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.default_address_zip IS NULL
  OR CUSTOMER.default_address_country IS NULL
  OR CUSTOMER.default_address_address1 IS NULL
  OR CUSTOMER.default_address_address2 IS NULL
  OR CUSTOMER.default_address_city IS NULL
  OR CUSTOMER.default_address_province_code IS NULL
  OR CUSTOMER.default_address_country_code IS NULL
  OR CUSTOMER.default_address_province IS NULL

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-7bdd649ee59a2662085b
select 
  p.__id as __from_id,
  p.__id,
  t.__destination_id
from "__hss_shopline_sales_order_payments" p
left join "__hss_shopline_salesorder" s on p.order_name = s.order_name
left join "__hss_shopline_customer" t on s.email = t.email

-- fixture postgresql-7c3fbc92b88ed491d87a
SELECT
  order_id,
  order_name,
  pay_status,
  pay_amount,
  status as order_status,
  create_time
FROM __hss_shopline_sales_order_payments
WHERE pay_status = 'fixture' AND __destination_id IS DISTINCT FROM '{}'

-- fixture postgresql-809af60a3896a9335057
SELECT
  s.code as sql_acount_code,
  p.product_id as shopline_product_id,
  p.product_status as shopline_product_status,
  p.variant_id as shopline_variant_id,
  p.variant_sku as shopline_sku,
  p.variant_price as shopline_variant_price,
  s.ref_price as sql_account_item_price
FROM "__hss_shopline_product_variants" p
JOIN "__hss_sqlaccounting_stockitems" s on p.variant_sku = s.code AND s.__destination_id IS DISTINCT FROM '{}'
WHERE p.variant_sku IS NOT NULL AND ((p.variant_price::numeric) - (s.ref_price::numeric) > 0 OR (p.variant_price::numeric) - (s.ref_price::numeric) < 0 )

-- fixture postgresql-80df621e0f25f8525b82
SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.product_title

FROM 
  "__hss_shopline_products" PRODUCT

WHERE LENGTH(product_title) > 100

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-81d53726b271cb0d4ec4
update __hss_shopline_inventory_level_update
set __status = 1
from __hss_sqlaccounting_stock_adjustments_detail s
left join **FixtureVariable1** v on s.item_code = v.variant_sku
where __hss_shopline_inventory_level_update.inventory_item_id = v.variant_inventory_item_id
returning v.variant_inventory_item_id;

-- fixture postgresql-82b2ed72a434a328d2f8
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email

FROM "__hss_shopline_customer" CUSTOMER

WHERE
  CUSTOMER.email !~ 'fixture'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-82eb38edfb5af54a743d
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone

FROM "__hss_shopline_customer" CUSTOMER

WHERE LENGTH(nick_name) > 255

ORDER BY CUSTOMER.__id

LIMIT @__limit

-- fixture postgresql-83fa407d83764d7ed36d
select 
  s.order_name,
  t.email,
  t.__destination_id as customer_code
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" s on p.order_name = s.order_name
left join "**FixtureVariable3**" t on s.email = t.email
where p.__id = @__id

-- fixture postgresql-8439108ec77af9f00229
SELECT
    GG_SHEET_SERVICE.__id,
    
    GG_SHEET_SERVICE.service_code,
    GG_SHEET_SERVICE.service_name,
    GG_SHEET_SERVICE.service_price
    
  FROM "**FixtureVariable1**" GG_SHEET_SERVICE

  WHERE
    NOT EXISTS (
      SELECT 1
      FROM "**FixtureVariable2**" SHOPLINE_PRODUCT_VARIANT
      WHERE GG_SHEET_SERVICE.service_code = SHOPLINE_PRODUCT_VARIANT.variant_sku
    )

  ORDER BY
    GG_SHEET_SERVICE.__id

  LIMIT @__limit;

-- fixture postgresql-8804721b7085aa9f713a
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.phone

FROM "__hss_shopline_customer" CUSTOMER

WHERE
  CUSTOMER.email IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-8b340d48fec7dad10d05
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.variant_price,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title

FROM 
  __hss_shopline_product_variants PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_price IS NULL

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-8e22bbf90ec9ee0c1832
select 
  case
    when p.pay_status = 'fixture'
      then 'fixture'
    else 
      'fixture'
  end as payment_method_order_type,
  case
    when p.pay_status = 'fixture'
      then ''
    else 
      'fixture'
  end as payment_method_term
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" p on s.order_name = p.order_name
where s.__id = @__id

-- fixture postgresql-91d8b31be84d17ca68c2
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE LENGTH(nick_name) > 255

ORDER BY CUSTOMER.__id

LIMIT @__limit

-- fixture postgresql-92aad59d4b81f946a718
SELECT
  SHOPLINE_PRODUCT_VARIANT.__id,

  SHOPLINE_PRODUCT_VARIANT.variant_sku,
  SHOPLINE_PRODUCT_VARIANT.product_id,
  SHOPLINE_PRODUCT_VARIANT.variant_id,
  SHOPLINE_PRODUCT_VARIANT.product_status,
  SHOPLINE_PRODUCT_VARIANT.product_title,
  SHOPLINE_PRODUCT_VARIANT.variant_title

FROM "__hss_shopline_product_variants" SHOPLINE_PRODUCT_VARIANT
INNER JOIN "__hss_sqlaccounting_stockitems" SQL_ACCOUNTING_STOCK_ITEM ON SQL_ACCOUNTING_STOCK_ITEM.code = SHOPLINE_PRODUCT_VARIANT.variant_sku

WHERE
  SHOPLINE_PRODUCT_VARIANT.__id > UUID(@__id) 

ORDER BY
  SHOPLINE_PRODUCT_VARIANT.__id

LIMIT @__limit;

-- fixture postgresql-946f94dfce04f7bc2399
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.description,
  STOCK_ITEM.ref_price as price,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  **FixtureVariable1** STOCK_ITEM

WHERE
  STOCK_ITEM.ref_price IS NULL

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-94a7d42065aca3f4e567
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone

FROM "__hss_shopline_customer" CUSTOMER

WHERE LENGTH(email) > 255

ORDER BY CUSTOMER.__id

LIMIT @__limit

-- fixture postgresql-963a63c299ef8e45784e
select 
  c.__id as __from_id,
  c.__id,
  s.__destination_id,
  s.id as order_id,
  s.gateway
from "**FixtureVariable1**" c
left join "**FixtureVariable2**" s on c.doc_no = s.__destination_id

-- fixture postgresql-963c4e5fab58d52b0fbd
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.description,
  STOCK_ITEM.ref_price,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  **FixtureVariable1** STOCK_ITEM

WHERE
  STOCK_ITEM.ref_price::NUMERIC < 0

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-9ba479991a43aa9a0a0a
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

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable10**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable11**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable12**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable12**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable13**
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable14**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable15**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable16**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable17**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable18**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable19**
    WHERE (__status & 2) = 0
  )::TEXT AS value 
  
UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable20**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable21**)::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (SELECT COUNT(*) FROM **FixtureVariable22**)::TEXT AS value

-- fixture postgresql-9d6b00c3594284fbefc9
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  INVENTORY.inventory_item_id,
  INVENTORY.location_id,
  INVENTORY.available as available_quantity

FROM 
  **FixtureVariable1** PRODUCT_VARIANT
  LEFT JOIN **FixtureVariable2** INVENTORY ON INVENTORY.inventory_item_id = PRODUCT_VARIANT.variant_inventory_item_id

WHERE
  INVENTORY.available::NUMERIC = 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-9f157f741d3e2e7bd6fc
SELECT
  SQL_ACCOUNTING_STOCK_ITEM.__id,

  SQL_ACCOUNTING_STOCK_ITEM.code,
  SQL_ACCOUNTING_STOCK_ITEM.description
  
FROM "**FixtureVariable1**" SQL_ACCOUNTING_STOCK_ITEM

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "**FixtureVariable2**" SHOPLINE_PRODUCT_VARIANT
    WHERE SHOPLINE_PRODUCT_VARIANT.variant_sku = SQL_ACCOUNTING_STOCK_ITEM.code
  )

  AND (
    SQL_ACCOUNTING_STOCK_ITEM.__id > UUID(@__id) 
    AND (SQL_ACCOUNTING_STOCK_ITEM.__status & 2) = 0
  )

ORDER BY
  SQL_ACCOUNTING_STOCK_ITEM.__id

LIMIT @__limit;

-- fixture postgresql-9fc6569f0325dd555e8a
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.description,
  STOCK_ITEM.ref_price,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  __hss_sqlaccounting_stockitems STOCK_ITEM

WHERE
  STOCK_ITEM.ref_price::NUMERIC < 0

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

-- fixture postgresql-a06efa2c0f019d102ff8
SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.product_title,
  PRODUCT.product_body_html

FROM 
  "__hss_shopline_products" PRODUCT

WHERE LENGTH(product_body_html) < 100

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-a8bbfdb34139184eed64
SELECT
  SQL_ACCOUNTING_STOCK_ITEM.__id,

  SQL_ACCOUNTING_STOCK_ITEM.code,
  SQL_ACCOUNTING_STOCK_ITEM.description,
  SQL_ACCOUNTING_STOCK_ITEM.is_active,
  SQL_ACCOUNTING_STOCK_ITEM.creation_date,
  SQL_ACCOUNTING_STOCK_ITEM.lastmodified

FROM "__hss_sqlaccounting_stockitems" SQL_ACCOUNTING_STOCK_ITEM

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "__hss_shopline_product_variants" SHOPLINE_PRODUCT_VARIANT
    WHERE SQL_ACCOUNTING_STOCK_ITEM.code = SHOPLINE_PRODUCT_VARIANT.variant_sku
  )

ORDER BY
  SQL_ACCOUNTING_STOCK_ITEM.__id

LIMIT @__limit;

-- fixture postgresql-ac226989c78779b3ec50
select 
  c.__id as __from_id,
  c.__id,
  s.__destination_id,
  s.id as order_id,
  s.gateway
from "__hss_sql_accounting_sqlaccounting_customerinvoice" c
left join "__hss_shopline_salesorder" s on c.doc_no = s.__destination_id

-- fixture postgresql-adda55ab4a137c1ba989
select 
  t.__destination_id as customer_code,
  t.default_address_company as customer_default_address_company,
  t.first_name as customer_first_name,
  t.last_name as customer_last_name,
  t.currency  as customer_currency,
  tt.shopline_tax_rate as order_shopline_tax_rate,
  tt.sql_accounting_tax_rate as order_sql_account_tax_rate,
  tt.sql_accounting_tax_code as order_sql_account_tax_code
from "__hss_shopline_salesorder" s
left join "__hss_shopline_customer" t on t.email = s.email
left join "__hss_schema_tax_code" tt on tt.shopline_tax_code = s.shipping_address_country_code
where s.__id = @__id

-- fixture postgresql-aeab1f94016ad971d861
select 
  t.__destination_id as customer_code,
  t.default_address_company as customer_default_address_company,
  t.first_name as customer_first_name,
  t.last_name as customer_last_name,
  t.currency  as customer_currency,
  tt.shopline_tax_rate as order_shopline_tax_rate,
  tt.sql_accounting_tax_rate as order_sql_account_tax_rate,
  tt.sql_accounting_tax_code as order_sql_account_tax_code
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.email = s.email
left join "**FixtureVariable3**" tt on tt.shopline_tax_code = s.shipping_address_country_code
where s.__id = @__id

-- fixture postgresql-afb5c52ee44b9b115f89
SELECT
    GG_SHEET_SERVICE.__id,

    GG_SHEET_SERVICE.service_code,
    GG_SHEET_SERVICE.service_name,
    GG_SHEET_SERVICE.service_price

  FROM "__hss_gg_sheet_service_product" GG_SHEET_SERVICE

  WHERE
    NOT EXISTS (
      SELECT 1
      FROM "__hss_shopline_product_variants" SHOPLINE_PRODUCT_VARIANT
      WHERE GG_SHEET_SERVICE.service_code = SHOPLINE_PRODUCT_VARIANT.variant_sku
    )

  ORDER BY
    GG_SHEET_SERVICE.__id

  LIMIT @__limit;

-- fixture postgresql-b2262125aeb429088801
select s.service_code, p.variant_id, p.product_id
from **FixtureVariable1** s
left join **FixtureVariable2** p on s.service_code = p.variant_sku and p.__destination_id is distinct from '{}'
where s.service_code = @service_code
limit 1

-- fixture postgresql-b3828ca297f74b08bcc7
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.phone IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-b5f1c0ed2ab0959bd0ae
WITH valid_sales_orders AS (
  SELECT s.__id, s.order_name, s.shipping_address_country_code
  FROM __hss_shopline_salesorder s
  WHERE s.__id = @__id
),
line_items AS (
  SELECT
    s.__id AS hss_id,
    s.order_name,
    pv.product_tags,
    sp.uom,
    false as is_service_item,
    sp.service_code,
    l.price AS line_item_price,
    l.product_tax_price_presentment_money_amount::decimal as line_tax,
    l.product_tax_rate::decimal as line_tax_rate,
    CASE
      WHEN LOWER(pv.product_tags) LIKE 'fixture'
      THEN 0::decimal
      ELSE l.product_tax_price_presentment_money_amount::decimal
    END AS tax,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN 0::decimal ELSE l.product_tax_rate::decimal END AS tax_rate,
    l.discount_presentment_money_amount::decimal as line_discount,
    CASE
      WHEN LOWER(pv.product_tags) LIKE 'fixture'
      THEN 0::decimal
      ELSE l.discount_presentment_money_amount::decimal
    END AS discount,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN sp.item_code ELSE p.code END AS sku,
    CASE
      WHEN LOWER(pv.product_tags) LIKE 'fixture'
      THEN sp.unit_price::decimal ELSE l.price::decimal
    END AS unit_price,
    CASE
      WHEN LOWER(pv.product_tags) LIKE 'fixture'
      THEN ROUND(sp.quantity::decimal * sp.unit_price::decimal, 2)
      ELSE round(l.quantity::decimal * l.price::decimal, 2)
    END AS price,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN sp.quantity ELSE l.quantity END AS quantity
  FROM valid_sales_orders s
  LEFT JOIN __hss_shopline_salesorderline l ON s.order_name = l.order_name
  LEFT JOIN __hss_shopline_product_variants pv ON l.sku = pv.variant_sku AND pv.__destination_id IS DISTINCT FROM '{}'
  LEFT JOIN __hss_google_sheet_service_product_details sp ON l.sku = sp.service_code AND sp.per_customer_therapist_usage_unit IS NOT NULL AND pv.__destination_id IS DISTINCT FROM '{}'
  LEFT JOIN __hss_schema_tax_code tt ON tt.shopline_tax_code = s.shipping_address_country_code AND tt.allowed_sync = '1'
  LEFT JOIN __hss_sqlaccounting_stockitems p ON p.code = l.sku
),
grouped_service_items AS (
  SELECT
    order_name,
    service_code,
    MAX(line_tax) as line_tax,
    MAX(line_tax_rate) as line_tax_rate,
    MAX(line_item_price::decimal) AS original_price,
    MAX(coalesce(line_discount::decimal, 0)) as discount,
    SUM(round(unit_price::decimal, 3) * quantity::decimal) AS total_price
  FROM line_items
  WHERE service_code IS NOT NULL
  GROUP BY order_name, service_code
),
remaining_service_lines AS (
  SELECT
    null::uuid,
    g.order_name,
    'fixture' AS product_tags,
    '',
    true as is_service_item,
    g.service_code,
    g.original_price::text AS line_item_price,
    g.line_tax,
    g.line_tax_rate,
    g.line_tax as tax,
    ROUND(g.line_tax / ROUND((g.original_price + g.line_tax) - g.total_price, 3)::decimal, 3),
    g.discount::decimal,
    g.discount::decimal,
    'fixture' AS sku,
    (ROUND((g.original_price + g.line_tax) - g.total_price, 3) * 2 - ROUND((g.original_price + g.line_tax) - g.total_price, 2))::decimal AS unit_price,
    (ROUND((g.original_price + g.line_tax) - g.total_price, 3) * 2 - ROUND((g.original_price + g.line_tax) - g.total_price, 2))::decimal AS price,
    1::text AS quantity
  FROM grouped_service_items g
  WHERE ROUND((g.original_price + g.line_tax) - g.total_price, 3) >= 0.001 -- fixture
)
SELECT *
FROM line_items
UNION ALL
SELECT *
FROM remaining_service_lines
ORDER BY order_name ASC NULLS LAST, service_code asc nulls last;

-- fixture postgresql-b60a5733545a9ed95a55
SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.product_title

FROM 
  "**FixtureVariable1**" PRODUCT

WHERE
  PRODUCT.product_image IS NULL
  
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-b8e0997e1ad8e4b8bd5c
select s.service_code, p.variant_id, p.product_id
from __hss_gg_sheet_service_product s
left join __hss_shopline_product_variants p on s.service_code = p.variant_sku and p.__destination_id is distinct from '{}'
where s.service_code = @service_code
limit 1

-- fixture postgresql-c041a81b6586912b2da5
SELECT
  PRODUCT.__id,
  PRODUCT.product_id,
  PRODUCT.product_title,
  PRODUCT.product_status

FROM 
  "__hss_shopline_products" PRODUCT

WHERE
  PRODUCT.product_title ~ '{}'

  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-c089593811e22beec29d
select s.code, p.variant_id, p.product_id
from __hss_sqlaccounting_stockitems s
left join **FixtureVariable1** p on s.code = p.variant_sku and p.__destination_id is distinct from '{}'
where s.code = @code
limit 1

-- fixture postgresql-c09ff0ad8d42baa4676c
select 
  s.__id as __from_id,
  s.__id,
  t.item_code as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.item_code = s.item_code and t.allowed_sync = '1'

-- fixture postgresql-c2758889817b04acb44e
select 
  s.__id as __from_id,
  l.__id,
  CASE 
    WHEN LOWER(pv.product_tags) LIKE 'fixture' 
    THEN sp.item_code 
  ELSE p.code 
  END as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" l on s.order_name = l.order_name
left join "**FixtureVariable3**" pv on l.sku = pv.variant_sku and pv.__destination_id is distinct from '{}'
left join "**FixtureVariable4**" sp on l.sku = sp.service_code and sp.__destination_id is distinct from '{}' and sp.item_code is not null
left join "**FixtureVariable5**" p on l.sku = p.code and p.__destination_id is distinct from '{}'

-- fixture postgresql-c328477e0e7f9a0f174c
select
  s.__destination_id as invoice_no,
  p.order_name
from "__hss_shopline_sales_order_payments" p
left join "__hss_shopline_salesorder" s on p.order_name = s.order_name
where p.__id = @__id

-- fixture postgresql-c569f7f2f3b9533e9c00
select 
  s.order_name,
  t.email,
  t.__destination_id as customer_code
from "__hss_shopline_sales_order_payments" p
left join "__hss_shopline_salesorder" s on p.order_name = s.order_name
left join "__hss_shopline_customer" t on s.email = t.email
where p.__id = @__id

-- fixture postgresql-c62f37064281b858cfec
select a.sku,
    a.name,
    a.amount,
    a.dis_total_amount,
    a.total_tax_amount::numeric - b.total_tax::numeric as service_item_tax,
    a.price::numeric - (round(1.08 * (a.total_tax_amount::numeric - b.total_tax::numeric) / 0.08, 2) + a.dis_total_amount::numeric) as different,
    round((1.08 * (a.total_tax_amount::numeric - b.total_tax::numeric) / 0.08), 2) as service_fee,
    a.discount_presentment_money_amount as discount,
    case
        when a.discount_presentment_money_amount is not null then a.amount::numeric - a.discount_presentment_money_amount::numeric
        else a.amount::numeric
    end as total_amount
from (
        select t.discount_presentment_money_amount,
            t.price,
            t.sku,
            t.name,
            sum(ROUND(t.amount::numeric, 2)) as dis_total_amount, (t.price::numeric - sum(ROUND(t.amount::numeric, 2))) as amount,
            t.sql_accounting_tax_code,
            t.sql_accounting_tax_rate,
            t.total_tax_amount
        from (
                select l.sku,
                    l.name,
                    l.price,
                    l.discount_presentment_money_amount,
                    d.per_customer_therapist_usage as amount,
                    tt.sql_accounting_tax_code,
                    tt.sql_accounting_tax_rate,
                    l.product_tax_price_shop_money_amount as total_tax_amount
                from __hss_shopline_salesorder s
                    left join __hss_shopline_salesorderline l on s.order_name = l.order_name
                    left join __hss_google_sheet_service_product_details d on l.sku = d.service_code
                    left join __hss_schema_tax_code tt on tt.shopline_tax_code = s.shipping_address_country_code
                    and tt.allowed_sync = '1'
                where s.order_name = @order_name
                    and d.service_code is not null
                    and d.__destination_id is distinct
                from '{}'
            ) as t
        group by t.sku,
            t.name,
            t.price,
            t.sql_accounting_tax_code,
            t.sql_accounting_tax_rate,
            t.total_tax_amount,
            t.discount_presentment_money_amount
    ) as a
    left join (
        SELECT t.sku, SUM(t.item_tax_rate) AS total_tax
        FROM (
                SELECT sp.service_code AS code,
                    l.product_tax_price_shop_money_amount as total_tax_amount,
                    l.sku,
                    CAST(
                        (
                            (
                                sp.retail_price::numeric / sp.total_amount_line::numeric
                            ) / (1 + tt.shopline_tax_rate::numeric)
                        ) AS VARCHAR
                    ) AS sub_total,
                    ROUND(
                        (
                            (per_customer_therapist_usage::numeric) - (
                                sp.per_customer_therapist_usage::numeric / (1 + tt.shopline_tax_rate::numeric)
                            )
                        ),
                        2
                    ) AS item_tax_rate
                FROM __hss_shopline_salesorder s
                LEFT JOIN __hss_shopline_salesorderline l ON s.order_name = l.order_name
                LEFT JOIN __hss_shopline_product_variants pv ON l.sku = pv.variant_sku AND pv.__destination_id IS DISTINCT FROM '{}'
                LEFT JOIN __hss_google_sheet_service_product_details sp ON l.sku = sp.service_code AND sp.__destination_id IS DISTINCT FROM '{}' AND LOWER(pv.product_tags) LIKE 'fixture'
                LEFT JOIN __hss_schema_tax_code tt ON tt.shopline_tax_code = s.shipping_address_country_code AND tt.allowed_sync = '1'
                WHERE s.order_name = @order_name
            ) AS t
        group by t.sku
    ) as b on a.sku = b.sku


with valid_sales_orders as (
    select s.__id, s.order_name, s.shipping_address_country_code
    from __hss_shopline_salesorder s
    where not exists (
        select 1
        from __hss_shopline_salesorderline l
        LEFT JOIN __hss_shopline_product_variants pv ON l.sku = pv.variant_sku AND pv.__destination_id IS DISTINCT FROM '{}'
        left join __hss_google_sheet_service_product_details sp on l.sku = sp.service_code AND pv.__destination_id IS DISTINCT FROM '{}'
        where
            l.order_name = s.order_name
            and (l.name = 'fixture' or l.sku is null or (LOWER(pv.product_tags) LIKE 'fixture' and sp.service_code is null))
    )
      and s.order_name = '1'
      -- fixture
),
line_counts AS (
  SELECT
    s.__id,
    s.order_name,
    COUNT(l.*) AS line_item_count
  FROM valid_sales_orders s
  LEFT JOIN __hss_shopline_salesorderline l
    ON s.order_name = l.order_name
  GROUP BY s.__id, s.order_name
),
line_items as (
    select
        s.__id as hss_id,
        s.order_name,
        lc.line_item_count,
        l.sku, l.name as product_name, l.price, l.discount_presentment_money_amount as line_discount_price, l.product_tax_price_shop_money_amount as line_tax_price,
        sp.service_code, sp.per_customer_therapist_usage_unit as amount,
        CAST(((sp.retail_price::numeric / sp.total_amount_line::numeric) / (1 + tt.shopline_tax_rate::numeric)) AS VARCHAR) AS sub_total,
        ROUND(((sp.per_customer_therapist_usage_unit::numeric) - (sp.per_customer_therapist_usage_unit::numeric / (1 + tt.shopline_tax_rate::numeric))), 2) AS item_tax_rate,
        pv.product_tags,
        tt.sql_accounting_tax_code, tt.sql_accounting_tax_rate
    from valid_sales_orders s
    left join line_counts lc on lc.__id = s.__id
    left join __hss_shopline_salesorderline l on s.order_name = l.order_name
    LEFT JOIN __hss_shopline_product_variants pv ON l.sku = pv.variant_sku AND pv.__destination_id IS DISTINCT FROM '{}'
    left join __hss_google_sheet_service_product_details sp on l.sku = sp.service_code AND pv.__destination_id IS DISTINCT FROM '{}'
    left join __hss_schema_tax_code tt on tt.shopline_tax_code = s.shipping_address_country_code and tt.allowed_sync = '1'
-- fixture
)
select *
from line_items
order by line_items.order_name asc nulls last;


-- fixture

WITH valid_sales_orders AS (
  SELECT s.__id, s.order_name, s.shipping_address_country_code
  FROM __hss_shopline_salesorder s
  WHERE NOT EXISTS (
    SELECT 1
    FROM __hss_shopline_salesorderline l
    LEFT JOIN __hss_shopline_product_variants pv ON l.sku = pv.variant_sku AND pv.__destination_id IS DISTINCT FROM '{}'
    LEFT JOIN __hss_google_sheet_service_product_details sp ON l.sku = sp.service_code AND pv.__destination_id IS DISTINCT FROM '{}'
    LEFT JOIN __hss_sqlaccounting_stockitems p ON p.code = l.sku
    WHERE l.order_name = s.order_name
      AND (
        l.name = 'fixture'
        OR l.sku IS NULL
        OR (LOWER(pv.product_tags) LIKE 'fixture' AND sp.service_code IS NULL)
        OR (LOWER(pv.product_tags) NOT LIKE 'fixture' AND p.code IS NULL)
      )
  )
-- fixture
    and s.order_name in ('1', '1')
),
line_counts AS (
  SELECT
    s.__id,
    s.order_name,
    COUNT(l.*) AS line_item_count
  FROM valid_sales_orders s
  LEFT JOIN __hss_shopline_salesorderline l ON s.order_name = l.order_name
  GROUP BY s.__id, s.order_name
),
line_items AS (
  SELECT
    s.__id AS hss_id,
    s.order_name,
    lc.line_item_count,
    pv.product_tags,
    sp.uom,
    false as is_service_item,
    sp.service_code,
    l.price AS line_item_price,
    l.product_tax_price_presentment_money_amount::decimal as line_tax,
    l.product_tax_rate::decimal as line_tax_rate,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN 0::decimal ELSE l.product_tax_price_presentment_money_amount::decimal END AS tax,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN 0::decimal ELSE l.product_tax_rate::decimal END AS tax_rate,
    l.discount_presentment_money_amount::decimal as line_discount,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN 0::decimal ELSE l.discount_presentment_money_amount::decimal END AS discount,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN sp.item_code ELSE p.code END AS sku,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN sp.unit_price ELSE l.price END AS unit_price,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN ROUND(sp.per_customer_therapist_usage_unit::decimal * sp.unit_price::decimal, 3) ELSE round(l.quantity::decimal * l.price::decimal, 3) END AS price,
    CASE WHEN LOWER(pv.product_tags) LIKE 'fixture' THEN sp.per_customer_therapist_usage_unit ELSE l.quantity END AS quantity
  FROM valid_sales_orders s
  LEFT JOIN line_counts lc ON lc.__id = s.__id
  LEFT JOIN __hss_shopline_salesorderline l ON s.order_name = l.order_name
  LEFT JOIN __hss_shopline_product_variants pv ON l.sku = pv.variant_sku AND pv.__destination_id IS DISTINCT FROM '{}'
  LEFT JOIN __hss_google_sheet_service_product_details sp ON l.sku = sp.service_code AND sp.per_customer_therapist_usage_unit IS NOT NULL AND pv.__destination_id IS DISTINCT FROM '{}'
  LEFT JOIN __hss_schema_tax_code tt ON tt.shopline_tax_code = s.shipping_address_country_code AND tt.allowed_sync = '1'
  LEFT JOIN __hss_sqlaccounting_stockitems p ON p.code = l.sku
),
grouped_service_items AS (
  SELECT
    order_name,
    service_code,
    MAX(line_tax) as line_tax,
    MAX(line_tax_rate) as line_tax_rate,
    MAX(line_item_price::decimal) AS original_price,
    MAX(coalesce(line_discount::decimal, 0)) as discount,
    SUM(ROUND(unit_price::decimal, 3) * quantity::decimal) AS total_price
  FROM line_items
  WHERE service_code IS NOT NULL
  GROUP BY order_name, service_code
),
remaining_service_lines AS (
  SELECT
    null::uuid,
    g.order_name,
    1,
    'fixture' AS product_tags,
    '',
    true as is_service_item,
    g.service_code,
    g.original_price::text AS line_item_price,
    g.line_tax,
    g.line_tax_rate,
    g.line_tax as tax,
    ROUND(g.line_tax / ROUND(g.original_price - g.total_price, 3)::decimal, 3),
    g.discount::decimal,
    g.discount::decimal,
    'fixture' AS sku,
    ROUND(g.original_price - g.total_price, 3)::text AS unit_price,
    ROUND(g.original_price - g.total_price, 3)::decimal AS price,
    1::text AS quantity
  FROM grouped_service_items g
  WHERE ROUND(g.original_price - g.total_price, 3) > 0.005 -- fixture
)
SELECT *
FROM line_items
UNION ALL
SELECT *
FROM remaining_service_lines
ORDER BY order_name ASC NULLS LAST, service_code asc nulls last;

-- fixture

-- fixture postgresql-c63a86f5969bb1261162
SELECT
  PRODUCT.__id,
  PRODUCT.product_id

FROM 
  "**FixtureVariable1**" PRODUCT

WHERE
  PRODUCT.product_title IS NULL
  
  AND (
    PRODUCT.__id > UUID(@__id)
    AND (PRODUCT.__status & 2) = 0
  )

ORDER BY PRODUCT.__id

LIMIT @__limit

-- fixture postgresql-c877c16529805dbb67f6
select (now()::date - to_timestamp(s.lastmodified::int8)::timestamptz::date) AS day
from **FixtureVariable1** s
order by s.lastmodified desc
limit 1;

-- fixture postgresql-ca382bf7344cfc1228d0
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at_min
from __hss_shopline_customer p
order by p.updated_at desc
limit 1;

-- fixture postgresql-cc37b35f7149f4ee83af
select 
  p.__id as __from_id,
  p.__id,
  t.__destination_id
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" s on p.order_name = s.order_name
left join "**FixtureVariable3**" t on s.email = t.email

-- fixture postgresql-cd12a45376368f2f90a8
SELECT
  order_id,
  order_name,
  pay_status,
  pay_amount,
  create_time
FROM __hss_sql_accounting_sqlaccounting_customerinvoice i
LEFT JOIN __hss_shopline_salesorder s ON i.

-- fixture postgresql-cd7f41dc08c42f26e969
select 
  v.__id as __from_id,
  v.__id,
  s.sql_item_code as __destination_id
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" s on v.variant_sku = s.sql_item_code

-- fixture postgresql-cf85c00676682bdfbdf4
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.phone
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.phone !~ 'fixture' 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-d1d0c0f2527f79c2c8c1
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title,
  PRODUCT_VARIANT.variant_price

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  PRODUCT_VARIANT.variant_price::NUMERIC = 0

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-d470e82e10d4e429a11b
SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_shopline_product_variants
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_product_empty_sku)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_product_incor_sku_format)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_product_duplicate_sku)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_product_empty_price)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_product_zero_price)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_product_negative_price)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_shopline_inventory
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_empty_inventory)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_inventory_out_of_stock)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_negative_inventory)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_negative_inventory)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_shopline_customer
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_customer_empty_email)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_cust_incor_email_format)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_customer_empty_phone)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_cust_incor_phone_format)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopline_cust_incomlete_shipaddr)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_sqlaccounting_stockitems
    WHERE (__status & 2) = 0
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_inventory_exist_shopli_sqlacc)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_shopli_inventory_not_exist_sqlacc)::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (SELECT COUNT(*) FROM __hsr_sqlacc_inventory_not_exist_shopli)::TEXT AS value

-- fixture postgresql-d496e5caf7a7cf4dfd6b
SELECT
  s.code as sql_acount_code,
  p.product_id as shopline_product_id,
  p.product_status as shopline_product_status,
  p.variant_id as shopline_variant_id,
  p.variant_sku as shopline_sku,
  p.variant_price as shopline_variant_price,
  s.ref_price as sql_account_item_price
FROM "**FixtureVariable1**" p
JOIN "**FixtureVariable2**" s on p.variant_sku = s.code AND s.__destination_id IS DISTINCT FROM '{}'
WHERE p.variant_sku IS NOT NULL AND ((p.variant_price::numeric) - (s.ref_price::numeric) > 0 OR (p.variant_price::numeric) - (s.ref_price::numeric) < 0 )

-- fixture postgresql-d4ebd616d1dc13271f30
select (now()::date - to_timestamp(s.lastmodified::int8)::timestamptz::date) AS day
from __hss_sqlaccounting_stockitems s
order by s.lastmodified desc
limit 1;

-- fixture postgresql-d603611d77954ec6cea0
select s.item_code, p.variant_inventory_item_id
from __hss_sqlaccounting_stock_adjustments_detail s
left join __hss_shopline_push_to_pull_inventory p on s.item_code = p.variant_sku and p.__destination_id is distinct from '{}'
where s.item_code = @item_code and s.doc_no = @doc_no and s.location = @location
limit 1

-- fixture postgresql-d70a3dab22b2272d7ae8
SELECT
  SQL_ACCOUNTING_STOCK_ITEM.__id,
  
  SQL_ACCOUNTING_STOCK_ITEM.code,
  SQL_ACCOUNTING_STOCK_ITEM.description,
  SQL_ACCOUNTING_STOCK_ITEM.is_active,
  SQL_ACCOUNTING_STOCK_ITEM.creation_date,
  SQL_ACCOUNTING_STOCK_ITEM.lastmodified
  
FROM "**FixtureVariable1**" SQL_ACCOUNTING_STOCK_ITEM

WHERE
  NOT EXISTS (
    SELECT 1
    FROM "**FixtureVariable2**" SHOPLINE_PRODUCT_VARIANT
    WHERE SQL_ACCOUNTING_STOCK_ITEM.code = SHOPLINE_PRODUCT_VARIANT.variant_sku
  )

ORDER BY
  SQL_ACCOUNTING_STOCK_ITEM.__id

LIMIT @__limit;

-- fixture postgresql-dabfdd13d8e0a11f1812
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone,
  CUSTOMER.first_name,
  CUSTOMER.last_name,
  CUSTOMER.status

FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.last_name IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-e0211b5b41baa0b42bf1
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_sku = s.item_code

-- fixture postgresql-e198d80933123d874b6c
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.phone
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE
  CUSTOMER.email IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit
;

-- fixture postgresql-e25cb3080aa3b1977882
select 
  t.__id as __from_id,
  t.__id, 
  t.code, t.refprice, sum(t.amount::numeric) as amount,
  case
    when sum(t.amount::numeric) = t.refprice::numeric then t.code
    else t.code
  end as __destination_id
from (select i.__id, i.code, i.refprice, d.amount, d.itemcode
  from "**FixtureVariable1**" i 
  left join "**FixtureVariable2**" d on i.code = d.code) as t
group by t.__id, t.code, t.refprice

-- fixture postgresql-e42c1a3592e3e1ed52fd
WITH duplicated_skus AS (
    SELECT variant_sku
    FROM **FixtureVariable1**
    WHERE variant_sku IS NOT NULL
    GROUP BY variant_sku
    HAVING COUNT(*) > 1
  )
  SELECT 
    sp.variant_sku,
    sp.product_id,
    sp.variant_id,
    sp.product_status,
    sp.product_title,
    sp.variant_title
  FROM **FixtureVariable1** sp
  INNER JOIN duplicated_skus ds 
    ON sp.variant_sku = ds.variant_sku
  ORDER BY sp.variant_sku, sp.__id;

-- fixture postgresql-e7cfdeeef7b3fd5aff39
SELECT NOW()::date - s.doc_date::timestamptz::date AS day
from **FixtureVariable1** s
order by s.doc_date desc                                                                                                                                                                                          
limit 1;

-- fixture postgresql-f6af32076df90ba935d5
SELECT
  CUSTOMER.__id,

  CUSTOMER.id AS customer_id,
  CUSTOMER.nick_name,
  CUSTOMER.email,
  CUSTOMER.phone
  
FROM "**FixtureVariable1**" CUSTOMER

WHERE LENGTH(email) > 255

ORDER BY CUSTOMER.__id

LIMIT @__limit

-- fixture postgresql-f8d2167bed6460f07ddc
select 
  s.variant_inventory_item_id as shopline_inventory_item_id, 
  'fixture' as shopline_location_id,
  -- fixture
  s.variant_available_inventory_quantity as shopline_available,
  s.variant_id as shopline_variant_id,
  m.sql_item_code,
  m.sql_item_quantity,
  m.sql_location,
  cast((s.variant_available_inventory_quantity::numeric - m.sql_item_quantity::numeric) as varchar) as stock_delta
from __hss_shopline_variant_inventory_item s
left join __hss_sql_accounting_stock_item_mapper m on s.variant_sku = m.sql_item_code -- fixture
where s.variant_inventory_item_id = @variant_inventory_item_id
limit 1

-- fixture postgresql-fc74071485c167f3acc1
SELECT
  PRODUCT_VARIANT.__id,
  PRODUCT_VARIANT.product_id,
  PRODUCT_VARIANT.variant_id,
  PRODUCT_VARIANT.variant_sku,
  PRODUCT_VARIANT.product_title,
  PRODUCT_VARIANT.variant_title

FROM 
  **FixtureVariable1** PRODUCT_VARIANT

WHERE
  NOT EXISTS (
    SELECT 1
    FROM **FixtureVariable2** INVENTORY
    WHERE INVENTORY.inventory_item_id = PRODUCT_VARIANT.variant_inventory_item_id
  )

  AND (
    PRODUCT_VARIANT.__id > UUID(@__id)
    AND (PRODUCT_VARIANT.__status & 2) = 0
  )

ORDER BY PRODUCT_VARIANT.__id

LIMIT @__limit

-- fixture postgresql-ffecb216f4461fd400d5
SELECT
  STOCK_ITEM.__id,
  STOCK_ITEM.code,
  STOCK_ITEM.doc_key,
  STOCK_ITEM.bals_qty,
  STOCK_ITEM.description,
  STOCK_ITEM.creation_date,
  STOCK_ITEM.lastmodified

FROM 
  __hss_sqlaccounting_stockitems STOCK_ITEM

WHERE
  STOCK_ITEM.bals_qty::NUMERIC = 0

  AND (
    STOCK_ITEM.__id > UUID(@__id)
    AND (STOCK_ITEM.__status & 2) = 0
  )

ORDER BY STOCK_ITEM.__id

LIMIT @__limit

