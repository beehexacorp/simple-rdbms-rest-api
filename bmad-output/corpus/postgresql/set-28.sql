-- fixture postgresql-07c3a7923546bfab2c3c
select to_char(to_timestamp(p.last_modified_date_time,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_products p
order by p.last_modified_date_time desc
limit 1;

-- fixture postgresql-0aaa09e4f78e373e0f3c
SELECT 
  v.__id as __from_id,
  a.__source_id,
  a.__destination_id,
  a.__id,
  COALESCE(v.sku,v.number) as sku,
  a.attribute_name,
  a.value,
  ROW_NUMBER() OVER(
                  PARTITION BY a.sku
                  ORDER BY  a.attribute_name
                ) as __rn
FROM __hss_bizcentral_shopify_variant_transformed v
LEFT JOIN __hss_bc_products_attributes a on v.number = a.sku and a.attribute_name <> 'fixture' and a.attribute_name <> 'fixture'
order by __rn

-- fixture postgresql-0d8f3c58168af26fed76
select 
  shopify_location_id
from location_mappings p
where p.bc_location_code = @code
limit 1;

-- fixture postgresql-0f579be601fa7f44917b
SELECT pt.cf_description
FROM __hss_bc_products p
LEFT JOIN __hss_bc_products_attributes ref on p.number = ref.sku AND ref.attribute_name = 'fixture'
LEFT JOIN __hss_bizcentral_rmh_product_transformed pt on COALESCE(ref.value, p.number) = pt.sku
WHERE p.number = @number

-- fixture postgresql-16c42c822b91fc13a4cb
SELECT o.__id as __from_id, l.__id, l.__destination_id as __destination_id, l.account_number, c.rnc_cedula FROM __hss_rmh_invoices o LEFT JOIN __hss_rmh_customers l ON o.customer_id = l.account_number LEFT JOIN __hss_bc_customers c ON l.__destination_id = c.customer_no

-- fixture postgresql-1b100523c0ccb0022455
select 
  v.__id as __from_id,
  p.__id,
  p.__source_id,
  p.__destination_id
from  "__hss_bc_products_attributes" v
left join __hss_bizcentral_shopify_variant_transformed p ON v.sku = p.number

-- fixture postgresql-2b0e8530f9a8f227e715
select worksheet_index
from __hss_rmh_product_worksheets p
order by worksheet_index desc
limit 1;

-- fixture postgresql-2ea24f33649c785ed44a
select 
  v.__id as __from_id,
  p.__id,
  p.__source_id,
  p.__destination_id
from  "__hss_bizcentral_shopify_variant_transformed" v
left join __hss_bc_products_attributes a ON v.number = a.sku and a.attribute_name = 'fixture'
left join "__hss_bizcentral_shopify_product_transformed" p on COALESCE(a.value,v.number) = p.sku

-- fixture postgresql-39fd2b8ecd10630c9f1e
SELECT 
  v.__id as __from_id,
  c.__source_id,
  c.__id,
  c.__destination_id,
  c.description as type
FROM __hss_bizcentral_shopify_product_transformed v
LEFT JOIN __hss_bc_products_categories c on v.type = c.code

-- fixture postgresql-3e94f051adc9253171bf
select 
  v.__id as __from_id,
  v.__id,
  v.__source_id,
  CASE WHEN v.parent is null THEN 'fixture' ELSE a.__destination_id END AS __destination_id
from  __hss_bc_products_categories v
left join __hss_bc_products_categories a ON v.parent = a.code

-- fixture postgresql-3f39ac587b19c3dceeec
SELECT 
  v.__id as __from_id,
  a.__source_id,
  a.__destination_id,
  a.__id,
  COALESCE(v.sku,v.number) as sku,
  a.attribute_name,
  a.value,
  ROW_NUMBER() OVER(
                  PARTITION BY a.sku
                  ORDER BY  a.attribute_name
                ) as __rn
FROM __hss_bizcentral_shopify_variant_transformed v
LEFT JOIN __hss_bc_products_attributes a on v.number = a.sku and a.attribute_name <> 'fixture' and a.attribute_name <> 'fixture' AND a.attribute_name <> 'fixture'
LEFT JOIN variant_option_order o ON o.option_name = a.attribute_name
order by o.option_order asc

-- fixture postgresql-491b444375d2986ca456
SELECT 
  v.__id as __from_id,
  c2.__source_id,
  c2.__id,
  c2.__destination_id,
  c2.description as type
FROM __hss_bizcentral_shopify_product_transformed v
LEFT JOIN __hss_bc_products_categories c1 on c1.code = v.type
LEFT JOIN __hss_bc_products_categories c2 on c2.code = c1.parent

-- fixture postgresql-4bd4234779811f567c2d
SELECT 
  v.__id as __from_id,
  a.__source_id,
  a.__id,
  a.__destination_id,
  a.value
FROM __hss_bizcentral_rmh_product_transformed v
LEFT JOIN __hss_bc_products_attributes a ON  v.sku = a.sku AND a.attribute_name <> 'fixture' AND a.attribute_name <> 'fixture'
INNER JOIN variant_option_order o ON o.option_name = a.attribute_name AND option_order::integer = 3

-- fixture postgresql-4c7b34f753206e71c8a2
select 
  v.__id as __from_id,
  s.__id,
  s.__source_id,
  s.__destination_id,
  s.is_active,
  s.unit_price
from  "__hss_bizcentral_shopify_variant_transformed" v
left join __hss_bc_products_sales_price s ON v.number = s.item_number

-- fixture postgresql-508b9d78b21b6567233c
select 
  v.__id as __from_id,
  p.__id,
  p.__source_id,
  p.__destination_id
from  "__hss_bizcentral_shopify_variant_transformed" v
left join __hss_bc_products_attributes a ON v.number = a.sku and a.attribute_name = 'fixture'
left join "__hss_bizcentral_rmh_product_transformed" p on COALESCE(a.value,v.number) = p.sku

-- fixture postgresql-532601a1673d1f2b3348
select 
  v.__id as __from_id,
  p.__id,
  p.__source_id,
  p.__destination_id
from  "__hss_shopify_customers" v
left join __hss_sp_so p ON v.id = p.customer_id

-- fixture postgresql-5a7fafb0d64438d66036
SELECT 
    p.id                                                          AS bc_product_id,
    COALESCE(p.display_name, p.display_name_2, '')                AS title,
    COALESCE(p.display_name, p.display_name_2, '')                AS description,
    COALESCE(p.type, '')                                          AS type,
    COALESCE(c.description, '')                                   AS tags,
    COALESCE(mar.value, '')                                       AS mar,
    COALESCE(ref.value, p.number, '')                             AS ref,
    CASE WHEN ref.value IS NOT NULL THEN 'fixture' ELSE 'fixture' end  AS is_nested_product,
    COALESCE(web.value, '')                                       AS web,
    @base64                                                       AS image,
    @note                                                         AS cf_description,
    COALESCE(p.vendor_number, '')                                 AS vendor,
    COALESCE(p.vat_prod_posting_group, '')                        AS vat_group,
    COALESCE(p.item_category_code, '')                            AS item_category_code,
    COALESCE(p.number, '')                                        AS sku,
    COALESCE(s.sku, '')                                           AS barcode,
    COALESCE(p.unit_price, '')                                    AS price,
    COALESCE(p.unit_cost, '')                                     AS cost,
    @unit                                                         AS unit,
    COALESCE(p.blocked, '')                                       AS blocked,
    '1'                                                           AS weight,
    'fixture'                                                        AS has_changes
FROM __hss_bc_products p
LEFT JOIN __hss_bc_products_categories c on p.item_category_code = c.code
LEFT JOIN __hss_bc_products_skus s on p.number = s.item_no
LEFT JOIN __hss_bc_products_attributes mar on p.number = mar.sku AND mar.attribute_name = 'fixture'
LEFT JOIN __hss_bc_products_attributes ref on p.number = ref.sku AND ref.attribute_name = 'fixture'
LEFT JOIN __hss_bc_products_attributes web on p.number = web.sku AND web.attribute_name = 'fixture'
WHERE number = @number

-- fixture postgresql-63701230906904358ae6
SELECT 
  p.*,
  COALESCE(s.sku,s.number) AS variant_sku,
  s.price,
  s.__destination_id,
  s.__source_id,
  s.__id,
  ROW_NUMBER() OVER(
                  PARTITION BY p.__from_id
                  ORDER BY  p.sku,p.attribute_name
                ) as __rn
FROM (
  SELECT DISTINCT
    t.__id as __from_id,
    p.number,
    s.sku,
    a.attribute_name,
    a.value,
    o.option_order
  FROM __hss_bizcentral_shopify_product_transformed t
  LEFT JOIN (
    SELECT
      s.sku,
      s.value
    FROM __hss_bizcentral_shopify_product_transformed t
    LEFT JOIN __hss_bc_products_attributes s ON s.value = t.sku and s.sku <> t.sku
  ) s ON s.value = t.sku
  LEFT JOIN __hss_bc_products p on p.number = s.sku
  LEFT JOIN __hss_bc_products_attributes a ON a.sku = s.sku
  LEFT JOIN variant_option_order o ON o.option_name = a.attribute_name
  WHERE a.attribute_name <> 'fixture' AND a.attribute_name <> 'fixture' AND a.attribute_name <> 'fixture'
) p
LEFT JOIN "__hss_bizcentral_shopify_variant_transformed" s on p.number = s.number
ORDER BY variant_sku, p.option_order asc

-- fixture postgresql-68a4ed204c4d5998c288
select to_char(to_timestamp(p.modified_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_products_sales_price p
order by p.modified_at desc
limit 1;

-- fixture postgresql-6ea6fde5d9eedf46881e
select 
  exists(
    select 1
    from __hss_bc_products_attributes a1 
    left join __hss_bc_products_attributes a2 on a1.value = a2.value and a2.value <> a2.sku and a1.attribute_name = 'fixture'
    left join __hss_bizcentral_shopify_product_inventory_transformed i on a2.sku = i.item_number
    where a1.sku = @item_number and a1.attribute_name = 'fixture' and i.stock::integer > 0
  )

-- fixture postgresql-75b57e6496b17313b377
SELECT i.__id as __from_id, p.__id, p.__destination_id FROM __hss_bizcentral_shopify_product_inventory_transformed i LEFT JOIN __hss_bizcentral_rmh_product_transformed p ON p.sku = i.item_number

-- fixture postgresql-7ce9e349b1cc89f37220
SELECT 
    COALESCE(p.display_name, p.display_name_2, '')                AS title,
    COALESCE(p.display_name, p.display_name_2, '')                AS description,
    COALESCE(c.code, '')                                          AS type,
    COALESCE(c.description, '')                                   AS tags,
    COALESCE(mar.value, '')                                       AS vendor,
    COALESCE(ref.value, p.number, '')                             AS sku,
    CASE WHEN ref.value IS NOT NULL THEN 'fixture' ELSE 'fixture' end  AS is_nested_product,
    COALESCE(web.value, '')                                       AS web,
    @base64                                                       AS image,
    @note                                                         AS cf_description,
    COALESCE(p.item_category_code, '')                            AS item_category_code
FROM __hss_bc_products p
LEFT JOIN __hss_bc_products_categories c on p.item_category_code = c.code
LEFT JOIN __hss_bc_products_attributes mar on p.number = mar.sku AND mar.attribute_name = 'fixture'
LEFT JOIN __hss_bc_products_attributes ref on p.number = ref.sku AND ref.attribute_name = 'fixture'
LEFT JOIN __hss_bc_products_attributes web on p.number = web.sku AND web.attribute_name = 'fixture'
WHERE number = @number

-- fixture postgresql-7f6d53ced29825c5c67b
select to_char(to_timestamp(p.modified_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_products_skus p
order by p.modified_at desc
limit 1;

-- fixture postgresql-80d4d404c5c5279c7672
SELECT pt.cf_description
FROM __hss_bc_products p
LEFT JOIN __hss_bc_products_attributes ref on p.number = ref.sku AND ref.attribute_name = 'fixture'
LEFT JOIN __hss_bizcentral_shopify_product_transformed pt on COALESCE(ref.value, p.number) = pt.sku
WHERE p.number = @number

-- fixture postgresql-8908034cada93707668e
SELECT 
    now() as date,
    p.sku,
    @worksheet_index::text as worksheet_index,
    l.rmh_store_id
FROM __hss_bizcentral_rmh_product_transformed p
CROSS JOIN location_mappings l 
WHERE p.has_changes = 'fixture' and p.__destination_id IS NOT NULL

-- fixture postgresql-89155380a3312ec59ef5
select to_char(to_timestamp(p.modified_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_products_categories p
order by p.modified_at desc
limit 1;

-- fixture postgresql-8957592d4d7f0755681a
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_shopify_customers p
order by p.updated_at desc
limit 1;

-- fixture postgresql-8ab50215832c21d7579e
select 
  v.__id as __from_id,
  p.__id,
  p.__source_id,
  p.__destination_id,
  p.price
from  "__hss_bc_products_sales_price" v
left join __hss_bizcentral_shopify_variant_transformed p ON v.item_number = p.number

-- fixture postgresql-946a845c79e6f6fc2c49
select 
    p.__id as __from_id,
    s.__destination_id,
    s.__id,
    s.__source_id,
    s.number as sku,
    s.vendor,
    s.price,
    s.weight
from  __hss_bizcentral_shopify_product_transformed p
inner join __hss_bc_products_attributes at on at.value = p.sku and at.attribute_name = 'fixture' and at.sku <> p.sku
inner join __hss_bizcentral_shopify_variant_transformed s on s.number = COALESCE(at.sku,p.sku)

-- fixture postgresql-a92a37b803fd35dddc7f
SELECT o.__id as __from_id, l.__id, l.__source_id, l.__destination_id as __destination_id FROM __hss_sp_so o LEFT JOIN __hss_bc_customers l ON o.email = l.email

-- fixture postgresql-ac1176203831429f79d7
SELECT 
  item_number                       AS item_number,
  SUM(CAST(qty AS DECIMAL))         AS stock,
  location_code
FROM __hss_bc_products_inventory p
GROUP BY item_number, location_code
HAVING item_number = @item_number AND location_code = @location_code

-- fixture postgresql-b5bb1eef71410dd692c2
SELECT *
FROM (SELECT COALESCE(o.id)                                       AS order_id,
            COALESCE(o.order_number,'')                           AS external_doc_no,
            COALESCE(o.total_tax,'')                              AS total_tax,
            COALESCE(o.total_shipping,'')                         AS total_shipping,
            SUBSTR(COALESCE(o.created_at), 0, 11)                 AS order_date,
            COALESCE(c.customer_no,'')                            AS customer_no,
            @bill_to_name                                         AS billing_address_name,
            COALESCE(o.billing_address_address1,'')               AS billing_address_address1,
            COALESCE(o.billing_address_address2,'')               AS billing_address_address2,
            COALESCE(o.billing_address_phone,'')                  AS billing_address_phone,
            COALESCE(o.billing_address_city,'')                   AS billing_address_city,
            COALESCE(o.billing_address_zip,'')                    AS billing_address_zip,
            COALESCE(o.billing_address_province,'')               AS billing_address_province,
            COALESCE(o.billing_address_country,'')                AS billing_address_country,
            COALESCE(o.billing_address_country_code,'')           AS billing_address_country_code,
            COALESCE(o.billing_address_province_code,'')          AS billing_address_province_code,
            @ship_to_name                                         AS shipping_address_name,
            COALESCE(o.shipping_address_address1,'')              AS shipping_address_address1,
            COALESCE(o.shipping_address_address2,'')              AS shipping_address_address2,
            COALESCE(o.shipping_address_phone,'')                 AS shipping_address_phone,
            COALESCE(o.shipping_address_city,'')                  AS shipping_address_city,
            COALESCE(o.shipping_address_zip,'')                   AS shipping_address_zip,
            COALESCE(o.shipping_address_province,'')              AS shipping_address_province,
            COALESCE(o.shipping_address_country,'')               AS shipping_address_country,
            COALESCE(o.shipping_address_country_code,'')          AS shipping_address_country_code,
            COALESCE(o.shipping_address_province_code,'')         AS shipping_address_province_code,
            COALESCE(o.discount_whole_across,'')                  AS discount_whole_across
      FROM __hss_sp_so o
            LEFT JOIN __hss_bc_customers c
                      ON o.email = c.email
      WHERE o.id = @order_id
      ORDER BY c.lastmodifieddatetime DESC
      LIMIT 1) AS res
WHERE res.customer_no IS NOT NULL

-- fixture postgresql-b73a10d3b0739c2462ae
select 
  v.__id as __from_id,
  p.__id,
  p.__source_id,
  p.__destination_id
from  "__hss_bc_products_skus" v
left join __hss_bizcentral_shopify_variant_transformed p ON v.item_no = p.number

-- fixture postgresql-bd6c7f46ff0985c67afb
UPDATE __hss_bizcentral_rmh_product_transformed
SET has_changes = 'fixture'
WHERE __id::text = @item_id;
SELECT __id FROM __hss_bizcentral_rmh_product_transformed
WHERE __id::text = @item_id

-- fixture postgresql-be80a1fb7bc5bfc5e28a
SELECT 
  p.id                                            AS bc_product_id,
  COALESCE(p.display_name, p.display_name_2, '')  AS title,
  COALESCE(p.display_name, p.display_name_2, '')  AS description,
  COALESCE(c.description, '')                            AS type,
  COALESCE(c.description, '')                     AS tags,
  COALESCE(p.number, '')                          AS number,
  COALESCE(s.sku, '')                             AS sku,
  COALESCE(p.gtin, '')                            AS barcode,
  COALESCE(p.unit_price, '')                      AS price,
  COALESCE(p.unit_cost, '')                       AS cost,
  COALESCE(web.value, '')                         AS web,
  COALESCE(mar.value, '')                         AS vendor,
  @base64                                         AS image,
  @note                                           AS note,
  '1'                                             AS weight
FROM __hss_bc_products p
LEFT JOIN __hss_bc_products_categories c on p.item_category_code = c.code
LEFT JOIN __hss_bc_products_skus s on p.number = s.item_no
LEFT JOIN __hss_bc_products_attributes web on p.number = web.sku AND web.attribute_name = 'fixture'
LEFT JOIN __hss_bc_products_attributes mar on p.number = mar.sku AND mar.attribute_name = 'fixture'
WHERE number = @number

-- fixture postgresql-be99e68c49244d154278
SELECT 
  v.__id as __from_id,
  a.__source_id,
  a.__id,
  a.__destination_id,
  a.value
FROM __hss_bizcentral_rmh_product_transformed v
LEFT JOIN __hss_bc_products_attributes a ON  v.sku = a.sku AND a.attribute_name <> 'fixture' AND a.attribute_name <> 'fixture'
INNER JOIN variant_option_order o ON o.option_name = a.attribute_name AND option_order::integer = 2

-- fixture postgresql-bea5e8ae45357c462518
SELECT o.__id as __from_id, l.__id, l.item_no as __destination_id, l.item_no, l.quantity, l.discount, l.price FROM __hss_so_transformed o LEFT JOIN __hss_so_lines_transformed l ON o.order_id = l.order_id

-- fixture postgresql-c0f1c672f11ea15359a2
select to_char(to_timestamp(p.modified_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_products_attributes p
order by p.modified_at desc
limit 1;

-- fixture postgresql-c4aa5a050708845f8540
select to_char(to_timestamp(p.modified_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_bc_products_inventory p
order by p.modified_at desc
limit 1;

-- fixture postgresql-cc81b16244472c20a40c
SELECT 
  v.__id as __from_id,
  c2.__source_id,
  c2.__id,
  c2.__destination_id,
  c2.description as type
FROM __hss_bizcentral_rmh_product_transformed v
LEFT JOIN __hss_bc_products_categories c1 on c1.code = v.item_category_code
LEFT JOIN __hss_bc_products_categories c2 on c2.code = c1.parent

-- fixture postgresql-d8b5d9cbaecac7729393
select 
  v.__id as __from_id,
  s.__id,
  s.__source_id,
  s.__destination_id,
  s.sku as barcode
from  "__hss_bizcentral_shopify_variant_transformed" v
left join __hss_bc_products_skus s ON v.number = s.item_no

-- fixture postgresql-e76706d2bce3c0003cda
select 
  v.__id as __from_id,
  s.__id,
  s.__source_id,
  s.__destination_id
from  "__hss_customer_transformed" v
left join __hss_sp_so s ON v.id = s.customer_id

-- fixture postgresql-e89e7df0320c3ac391bb
SELECT o.__id as __from_id, l.__id, l.item_id as __destination_id, l.item_id, l.quantity, l.sales_rep_id FROM __hss_rmh_invoices o LEFT JOIN __hss_rmh_invoice_lines l ON o.transaction_number = l.transaction_number

-- fixture postgresql-e9a223963330bc9781f7
SELECT COALESCE(l.order_id)           AS order_id,
      COALESCE(l.line_item_id)       AS lines_item_id,
      COALESCE(l.order_number)       AS external_doc_no,
      COALESCE(l.line_item_sku)      AS item_no,
      COALESCE(l.line_item_quantity) AS quantity,
      COALESCE(l.line_item_price)    AS price,
      COALESCE(l.line_item_total_discount)    AS discount
FROM __hss_sp_so_lines l
WHERE l.order_id = @order_id

-- fixture postgresql-e9e0cebe1f1d335ddb55
SELECT 
  v.__id as __from_id,
  c.__source_id,
  c.__id,
  c.__destination_id,
  c.description as type
FROM __hss_bizcentral_rmh_product_transformed v
LEFT JOIN __hss_bc_products_categories c on v.item_category_code = c.code

-- fixture postgresql-f0009e179cdbdcdfaee0
SELECT __id as item_id
FROM __hss_bizcentral_shopify_variant_transformed
WHERE number = @number
LIMIT 1

-- fixture postgresql-f085b62076d8469aa6fd
SELECT o.__id as __from_id, l.__id, l.__destination_id as __destination_id, l.number FROM __hss_rmh_invoices o LEFT JOIN __hss_rmh_cashiers l ON o.cashier_id = l.id

-- fixture postgresql-f1013d80d7c3d8f5f74e
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_sp_so p
order by p.updated_at desc
limit 1;

-- fixture postgresql-fb7fbecdaaf5acb5fd16
SELECT COALESCE(c.id)                      AS id,
      COALESCE(c.addresses_id)            AS addresses_id,
      COALESCE(c.first_name, c.last_name) AS display_name,
      COALESCE(c.default_address_address1)      AS address1,
      COALESCE(c.default_address_address2)      AS address2,
      COALESCE(c.default_address_city)          AS city,
      ''                                  AS state,
      COALESCE(c.default_address_country_code)  AS country,
      COALESCE(c.default_address_zip)           AS postal_code,
      COALESCE(c.default_address_phone)                   AS phone_number,
      COALESCE(c.email)                   AS email,
      COALESCE(c.currency)                AS currency_code,
      first_name,
      last_name
FROM __hss_shopify_customers c
WHERE c.email = @email

-- fixture postgresql-fcb2b1b14c796a80d303
SELECT 
  v.__id as __from_id,
  c.__source_id,
  c.__id,
  c.__destination_id,
  c.displayname as vendor_name
FROM __hss_bizcentral_rmh_product_transformed v
LEFT JOIN __hss_bc_products_suppliers c on v.vendor = c.number

-- fixture postgresql-fdfa9e5cb224528cb635
SELECT 
  v.__id as __from_id,
  a.__source_id,
  a.__id,
  a.__destination_id,
  a.value
FROM __hss_bizcentral_rmh_product_transformed v
LEFT JOIN __hss_bc_products_attributes a ON  v.sku = a.sku AND a.attribute_name <> 'fixture' AND a.attribute_name <> 'fixture'
INNER JOIN variant_option_order o ON o.option_name = a.attribute_name AND option_order::integer = 1

-- fixture postgresql-fea3d4d59bdf352f8ceb
select 
  v.__id as __from_id,
  p.__id,
  p.__source_id,
  p.__destination_id
from  "__hss_rmh_product_worksheets" v
left join "__hss_bizcentral_rmh_product_transformed" p on p.sku = v.sku

