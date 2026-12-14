-- fixture postgresql-012413bcecdcb4d42778
SELECT product_id
FROM  "__hss_sapo_product_variants" 
WHERE barcode = @barcode
LIMIT 1

-- fixture postgresql-03a33fd3145dbeab8525
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from __hss_misa_amis_stock p
order by p.modified_date desc
limit 1;

-- fixture postgresql-05a79a1dce5aa072f176
SELECT
  sapo_lot_number,
  sapo_lot_id
FROM "__hss__product_lot_mappings"
WHERE inventory_item_code = @inventory_item_code
  AND misa_lot_number     = @misa_lot_no

-- fixture postgresql-05d5d10216e0b8ecaa51
SELECT
  CASE
    WHEN profile_setting.value IS NOT NULL
      AND LOWER(v.source_name) = ANY(string_to_array(LOWER(profile_setting.value), ','))
      THEN v.created_on
    ELSE MAX(t.packed_on)
  END AS packed_on
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" t
  ON v.id = t.order_id
  AND (t.__status & 2) = 0
  AND t.status != 'fixture'
LEFT JOIN "**FixtureVariable3**" profile_setting
  ON UPPER(profile_setting.key) = 'fixture'
  AND profile_setting.area = 'fixture'
  AND profile_setting.category = 'fixture'
  AND (profile_setting.__status & 2) = 0
WHERE v.__id = @__id
GROUP BY v.created_on, v.source_name, profile_setting.value

-- fixture postgresql-06d5354639b28b60d339
SELECT 
  v.inventory_item_id, 
  v.id as sapo_variant_id, 
  v.product_id as sapo_product_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** v on i.inventory_item_code = v.barcode
WHERE i.__id = @__id and v.inventory_management IS NOT NULL

-- fixture postgresql-0a070b4c97f1c4b81cf6
SELECT 
  v.inventory_item_id, 
  v.id as sapo_variant_id, 
  v.product_id as sapo_product_id
FROM __hss_misa_amis_inventories i
LEFT JOIN __hss_sapo_product_variants v on i.inventory_item_code = v.barcode
WHERE i.__id = @__id and v.inventory_management IS NOT NULL

-- fixture postgresql-0c70a7f9bbf5660f1028
SELECT inventory_item_id AS sapo_inventory_item_id
FROM "__hss_sapo_product_variants"
WHERE barcode = @inventory_item_code
and inventory_management IS NOT NULL
LIMIT 1

-- fixture postgresql-0f8efa7d00159f43627c
SELECT
  uuid_generate_v4() AS tf_order_discount_item_ref_id,
  p.inventory_item_code AS tf_discount_item_code,
  p.inventory_item_name AS tf_discount_item_name,
  p.inventory_item_id AS tf_discount_item_id,
  d.cart_discount_amount::numeric AS tf_discount_item_amount
FROM __hss_sapo_sales_orders d
LEFT JOIN __hss_misa_amis_products p on p.inventory_item_code = 'fixture'
where d.__id = @__id

-- fixture postgresql-0fd7b0de8e554dfcc4be
SELECT
  MAX(CASE WHEN LOWER(m.key) = 'fixture' THEN m.value END) AS expense_item_id,
  MAX(CASE WHEN LOWER(m.key) = 'fixture' THEN m.value END) AS expense_item_code
FROM **FixtureVariable1** m
WHERE (m.__status & 2) = 0
  AND UPPER(m.area) = 'fixture'
  AND UPPER(m.category) = 'fixture'

-- fixture postgresql-0fdea1e5ea229b84eab4
SELECT ''                   AS description,
       'fixture'            AS key,
       'fixture'             AS namespace,
       @order_id            AS owner_id,
       'fixture'              AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', ROUND(CAST(@phu_phi AS NUMERIC))
        )::TEXT)            AS value,
       'fixture'              AS value_type,
       @order_name          AS owner_name
UNION ALL
SELECT ''                     AS description,
       'fixture'            AS key,
       'fixture'               AS namespace,
       @order_id              AS owner_id,
       'fixture'                AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', ROUND(
            (
              ROUND(CAST(@subtotal_price AS NUMERIC)) - 
              ROUND(CAST(@phu_phi AS NUMERIC))
            )
          )
        )::TEXT)              AS value,
       'fixture'                AS value_type,
       @order_name              AS owner_name

-- fixture postgresql-125cbcdec6fa21328b4e
SELECT 
  m.key as account_name,
  m.value as account_number
FROM  **FixtureVariable1** m 
WHERE (m.__status & 2) = 0 and UPPER(m.area) = 'fixture' and UPPER(m.category) = 'fixture'

-- fixture postgresql-191facfc40a9fd68a846
SELECT
  customer.account_object_id AS employee_id,
  customer.account_object_code AS employee_code,
  customer.account_object_name AS employee_name
FROM **FixtureVariable1** d
LEFT JOIN **FixtureVariable2** mapping
  ON d.user_id = mapping.sapo_employee_id
  AND mapping.__status & 2 = 0
LEFT JOIN **FixtureVariable3** profile_setting
  ON UPPER(profile_setting.key) = 'fixture'
  AND UPPER(profile_setting.area) = 'fixture'
  AND UPPER(profile_setting.category) = 'fixture'
  AND profile_setting.__status & 2 = 0
  AND d.source_name = 'fixture'
  AND (d.user_id IS NULL OR d.user_id = '')
LEFT JOIN **FixtureVariable4** customer
  ON customer.account_object_code = COALESCE(mapping.misa_amis_employee_code, profile_setting.value)
WHERE d.__id = @__id

-- fixture postgresql-194b0d04dde0c93f6ca0
select floor(extract(epoch from (now()))) AS start_time;
select floor(extract(epoch from (now() - interval 'fixture'))) AS unset_time

-- fixture postgresql-1976eec5c6fa24468cd8
SELECT
  sales_order.__id as __from_id,
  sales_order.id as __id,
  misa_customer.account_object_id as __destination_id
FROM **FixtureVariable1** sales_order
LEFT JOIN **FixtureVariable2** source_customer_group_mapping
    on sales_order.source_name = source_customer_group_mapping.sapo_order_source 
    AND (source_customer_group_mapping.__status & 2) = 0
LEFT JOIN **FixtureVariable3** profile_setting
    on UPPER(source_customer_group_mapping.misa_amis_account_object_group_code) = UPPER(profile_setting.key) 
    AND profile_setting.area = 'fixture'
    AND (profile_setting.__status & 2) = 0
LEFT JOIN **FixtureVariable4** misa_customer
    on profile_setting.value = misa_customer.account_object_code

-- fixture postgresql-1987967a3d8f7d7a6a3d
SELECT
  sapo_location_id
FROM "__hss__warehouse_mappings"
WHERE misa_amis_stock_code = @misa_stock_code
AND __status & 2 = 0
LIMIT 1

-- fixture postgresql-1a2ee941e5722ef8959e
SELECT
  s.__id AS __from_id,
  CASE
    WHEN e.sapo_product_id IS NOT NULL THEN e.__id
    ELSE p.__id
  END,
  CASE
    WHEN e.sapo_product_id IS NOT NULL THEN e.sapo_product_id
    ELSE p.inventory_item_id
  END AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" i on s.id = i.order_id 
LEFT JOIN "**FixtureVariable3**" v on i.product_id = v.product_id and i.variant_id = v.id
LEFT JOIN **FixtureVariable4** p on p.inventory_item_code = v.barcode
LEFT JOIN "**FixtureVariable5**" e 
on e.sapo_product_id = v.product_id
and e.__status & 2 = 0

-- fixture postgresql-1dcc351264e4e0d5657d
SELECT
  sapo_lot_number,
  sapo_lot_id
FROM "**FixtureVariable1**"
WHERE inventory_item_code = @inventory_item_code
  AND misa_lot_number     = @misa_lot_no

-- fixture postgresql-21c98141027ea8fca83c
SELECT __id AS id
FROM __hss_shpe_sales_order
WHERE order_sn = @order_sn
LIMIT 1

-- fixture postgresql-21fd149d13731605cac3
SELECT @order_id AS id,
       order_sn AS source_order_id,
       regexp_replace(shipping_address, E'{}', ' ', 'fixture') AS shipping_address,
       regexp_replace(receiver_name, E'{}', ' ', 'fixture') AS receiver_name
FROM **FixtureVariable1**
WHERE order_sn = @order_sn
  AND __status & 2 = 0

-- fixture postgresql-24c980c4bf3ac2985759
SELECT
  s.__id AS __from_id,
  CASE
    WHEN e.sapo_product_id IS NOT NULL THEN e.__id
    ELSE p.__id
  END,
  CASE
    WHEN e.sapo_product_id IS NOT NULL THEN e.sapo_product_id
    ELSE p.inventory_item_id
  END AS __destination_id
FROM "__hss_sapo_sales_orders" s
LEFT JOIN "__hss_sapo_sales_order_items" i on s.id = i.order_id 
LEFT JOIN "__hss_sapo_product_variants" v on i.product_id = v.product_id and i.variant_id = v.id
LEFT JOIN __hss_misa_amis_products p on p.inventory_item_code = v.barcode
LEFT JOIN "__hsr_exception_gift" e 
on e.sapo_product_id = v.product_id
and e.__status & 2 = 0

-- fixture postgresql-25a50c4870fe50a9e40f
SELECT __id 
FROM **FixtureVariable1** 
WHERE order_sn = @order_sn 
LIMIT 1

-- fixture postgresql-282f2eeb6bbf878ef9cb
SELECT @phu_phi_metafield_id        AS id,
       ''                   AS description,
       'fixture'            AS key,
       'fixture'             AS namespace,
       @order_id            AS owner_id,
       'fixture'              AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', ROUND(
            (
              CAST(original_total_product_price AS INT4) - 
              CAST(seller_discount AS INT4)
            ) * COALESCE(CAST(@surcharge_ratio AS FLOAT), 0) / 100
          )
        )::TEXT)            AS value,
       'fixture'              AS value_type,
       @order_id            AS owner_name
FROM **FixtureVariable1**
WHERE order_id = @tts_order_id
  AND __status & 2 = 0
UNION ALL
SELECT @tong_tien_metafield_id AS id,
       ''                     AS description,
       'fixture'            AS key,
       'fixture'               AS namespace,
       @order_id              AS owner_id,
       'fixture'                AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', ROUND(
            (
              CAST(original_total_product_price AS INT4) - 
              CAST(seller_discount AS INT4)
            ) * (1 - COALESCE(CAST(@surcharge_ratio AS FLOAT), 0) / 100)
          )
        )::TEXT)              AS value,
       'fixture'                AS value_type,
       @order_id              AS owner_name
FROM **FixtureVariable1**
WHERE order_id = @tts_order_id
  AND __status & 2 = 0

-- fixture postgresql-2b5e585e051e8bfae1f7
SELECT COALESCE((SELECT GREATEST(@last_pull_time::BIGINT, @unset_time::BIGINT)::TEXT
FROM __hss_shpe_sales_order_header LIMIT 1), @unset_time)

-- fixture postgresql-2e416d7a8dfbe5d5d98b
SELECT
  misa_amis_stock_id   AS misa_stock_id,
  misa_amis_stock_code AS misa_stock_code
FROM "**FixtureVariable1**"
WHERE sapo_location_id = @sapo_location_id
AND __status & 2 = 0

-- fixture postgresql-2f17717df477efebddb5
SELECT
    CASE
      WHEN LOWER(c.value) = 'fixture' THEN a.shipping_address_address1
      WHEN LOWER(c.value) = 'fixture' THEN 
        LTRIM(RTRIM(
          CONCAT_WS(', ',
            NULLIF(a.shipping_address_address1, ''),
            NULLIF(a.shipping_address_ward, ''),
            NULLIF(a.shipping_address_district, ''),
            NULLIF(a.shipping_address_city, ''),
            NULLIF(a.shipping_address_country, '')
          )
        ))
      ELSE 
        LTRIM(RTRIM(
          CONCAT_WS(', ',
            NULLIF(a.shipping_address_address1, ''),
            NULLIF(a.shipping_address_ward, ''),
            NULLIF(a.shipping_address_district, ''),
            NULLIF(a.shipping_address_city, ''),
            NULLIF(a.shipping_address_country, '')
          )
        ))
    END AS shipping_address
FROM __hss_sapo_sales_orders v
LEFT JOIN __hss_sapo_sales_order_addresses a
  ON v.id = a.order_id
LEFT JOIN __hss_profile_settings c
  ON LOWER(v.source_name) = LOWER(c.key)
  AND c.area = 'fixture'
  AND (c.__status & 2) = 0
WHERE v.__id = @__id

-- fixture postgresql-313006025b379d94f1fb
SELECT 
  m.misa_amis_account_object_group_name as misa_amis_channel
FROM __hss_sapo_sales_orders v
LEFT JOIN "__hss_order_source_customer_group_mapping" m ON v.source_name = m.sapo_order_source 
where v.__id = @__id

-- fixture postgresql-31474314a621cd305140
SELECT
  uuid_generate_v4()                                        AS ref_detail_id,
  p.inventory_item_code,
  p.inventory_item_id, 
  COALESCE(m.inventory_item_name, p.inventory_item_name)    AS inventory_item_name,
  u.unit_id,
  u.unit_name,
  coalesce(p.tax_rate::numeric, 0)                          AS tax_rate,
  COALESCE(lot.quantity::numeric, lines.quantity::numeric)  AS quantity,
  CASE
    WHEN price_source_setting.value IS NOT NULL
      AND LOWER(s.source_name) = ANY(string_to_array(LOWER(price_source_setting.value), ','))
    THEN v.price::numeric
    ELSE lines.price::numeric
  END                                                       AS original_unit_price,
  lines.discounted_unit_price::numeric                      AS discounted_unit_price,
  COALESCE(NULLIF(profile_setting.value, ''), p.cogs_account) AS cost_account,
  COALESCE(lot_mapping.sapo_lot_id, lot.id)                 AS lot_id,
  COALESCE(lot_mapping.misa_lot_number, '')     AS lot_no,
  to_char(
    lot.expiry_date::timestamptz AT TIME ZONE 'fixture',
    'fixture'
  )                                                         AS expiry_date
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** lines 
    on s.id = lines.order_id 
LEFT JOIN **FixtureVariable3** lot
  on lot.line_item_id = lines.id
LEFT JOIN **FixtureVariable4** v 
    on lines.product_id = v.product_id 
    and lines.variant_id = v.id
INNER JOIN **FixtureVariable5** p 
    on v.barcode = p.inventory_item_code
  LEFT JOIN **FixtureVariable6** lot_mapping
    on p.inventory_item_id = lot_mapping.inventory_item_id
    and lot.lot_number = lot_mapping.sapo_lot_number
LEFT JOIN **FixtureVariable7** profile_setting
    on UPPER(profile_setting.key) = CONCAT(
      LEFT(UPPER(p.inventory_item_code), 1),
      'fixture'
    )
    and (profile_setting.__status & 2) = 0
    and UPPER(profile_setting.area) = 'fixture'
    and UPPER(profile_setting.category) = 'fixture'
LEFT JOIN **FixtureVariable7** price_source_setting
    on UPPER(price_source_setting.key) = 'fixture'
    and (price_source_setting.__status & 2) = 0
    and UPPER(price_source_setting.area) = 'fixture'
    and UPPER(price_source_setting.category) = 'fixture'
LEFT JOIN **FixtureVariable8** m 
    on p.inventory_item_code = m.inventory_item_code and m.__status & 2 = 0
LEFT JOIN **FixtureVariable9** u
    on p.unit_name = u.unit_name and u.__status & 2 = 0
WHERE s.__id = @__id

-- fixture postgresql-34f8b1cba7f4ebe2b97d
SELECT orders.id AS order_id,
       phu_phi_mf.id AS phu_phi_metafield_id,
       tong_tien_mf.id AS tong_tien_metafield_id
FROM **FixtureVariable1** orders
    LEFT JOIN **FixtureVariable2** phu_phi_mf
        ON orders.id = phu_phi_mf.owner_id
        AND phu_phi_mf.key = 'fixture'
        AND phu_phi_mf.namespace = 'fixture'
        AND phu_phi_mf.owner_resource = 'fixture'
    LEFT JOIN **FixtureVariable2** tong_tien_mf
        ON orders.id = tong_tien_mf.owner_id
        AND tong_tien_mf.key = 'fixture'
        AND tong_tien_mf.namespace = 'fixture'
        AND tong_tien_mf.owner_resource = 'fixture'
WHERE orders.name = @order_sn
  AND orders.__status & 2 = 0;

-- fixture postgresql-3553ef42290736ba8f16
SELECT
  misa_product.inventory_item_id   AS misa_inventory_item_id,
  misa_product.inventory_item_code AS misa_inventory_item_code
FROM "__hss_sapo_product_variants" variant
LEFT JOIN __hss_misa_amis_products misa_product
  ON variant.barcode = misa_product.inventory_item_code
WHERE variant.inventory_item_id = @inventory_item_id
LIMIT 1

-- fixture postgresql-362cacfc552c4d8f408f
SELECT on_hand AS sapo_on_hand,
       lot_id  AS sapo_lot_id
FROM "__hss_sapo_lot_inventory_levels"
WHERE inventory_item_id = @sapo_inventory_item_id
  AND location_id       = @sapo_location_id
  AND lot_number            = @sapo_lot_number
LIMIT 1

-- fixture postgresql-377358c0908f07660008
SELECT sapo_product_id as product_id
FROM  "__hss__product_mappings" 
WHERE misa_amis_inventory_item_id = @id
LIMIT 1

-- fixture postgresql-37b28f809bcc6df72c21
SELECT logistics_status
FROM **FixtureVariable1**
WHERE order_sn = @order_sn
  AND package_number = @package_number

-- fixture postgresql-38a9baac05d471c3f854
SELECT sapo_lot_number, sapo_lot_id
FROM "**FixtureVariable1**"
WHERE inventory_item_id = @inventory_item_id
  AND misa_lot_number = @misa_lot_number
LIMIT 1

-- fixture postgresql-3f89eba3bed5ed0b6405
SELECT 
  m.sapo_lot_id as sapo_lot_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** m
  ON v.inventory_item_id = m.inventory_item_id
  AND v.lot_no = m.misa_lot_number
WHERE v.__id = @__id

-- fixture postgresql-41499d93ba39975c3571
SELECT 
  s.__id AS __from_id,
  t.__id,
  CASE 
    WHEN profile_setting.value IS NOT NULL
      AND LOWER(s.source_name) = ANY(string_to_array(LOWER(profile_setting.value), ','))
      THEN '{}'
    WHEN (t.shipment_status = 'fixture' OR t.shipment_status = 'fixture')
      THEN t.id
    ELSE null END AS __destination_id
FROM "__hss_sapo_sales_orders" s
LEFT JOIN "__hss_sapo_sales_order_fulfillments" t 
  ON t.order_id = s.id
  AND t.status != 'fixture'
LEFT JOIN "__hss_profile_settings" profile_setting
  ON UPPER(profile_setting.key) = 'fixture'
  AND profile_setting.area = 'fixture'
  AND profile_setting.category = 'fixture'

-- fixture postgresql-41503e109effe3e42ee2
SELECT quantity_balance AS misa_quantity_balance
FROM "**FixtureVariable1**"
WHERE inventory_item_id = @misa_inventory_item_id
  AND COALESCE(lot_no, '') = @misa_lot_no
  AND stock_id          = @misa_stock_id
LIMIT 1

-- fixture postgresql-4387785537c8f5b4f535
SELECT
  s.__id AS __from_id,
  s.__id AS __id,
  CASE
    WHEN profile_setting.value IS NOT NULL
      AND LOWER(s.source_name) = ANY(string_to_array(LOWER(profile_setting.value), ','))
    THEN '{}'
    ELSE t.id
  END AS __destination_id
FROM "__hss_sapo_sales_orders" s
LEFT JOIN "__hss_sapo_sales_order_fulfillments" t
  ON t.order_id = s.id
  AND (t.__status & 2) = 0
  AND t.packed_on IS NOT NULL
  AND t.packed_on != ''
  AND t.status != 'fixture'
LEFT JOIN "__hss_profile_settings" profile_setting
  ON UPPER(profile_setting.key) = 'fixture'
  AND profile_setting.area = 'fixture'
  AND profile_setting.category = 'fixture'
  AND (profile_setting.__status & 2) = 0

-- fixture postgresql-43b1074782ff331b9710
SELECT @phu_phi_metafield_id AS id,
       ''                   AS description,
       'fixture'            AS key,
       'fixture'             AS namespace,
       @order_id            AS owner_id,
       'fixture'              AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', SUM(
              CAST(commission_fee AS INT4) +
              CAST(service_fee AS INT4) +
              CAST(credit_card_transaction_fee AS INT4) +
              CAST(order_ams_commission_fee AS INT4) 
            )
        )::TEXT)            AS value,
       'fixture'              AS value_type,
       @order_sn            AS owner_name
FROM __hss_shpe_order_income
WHERE order_sn = @order_sn
  AND __status & 2 = 0
UNION ALL
SELECT @tong_tien_metafield_id AS id,
       ''                     AS description,
       'fixture'            AS key,
       'fixture'               AS namespace,
       @order_id              AS owner_id,
       'fixture'                AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', SUM(
              CAST(original_price AS INT4) -
              CAST(seller_discount AS INT4) -
              CAST(commission_fee AS INT4) -
              CAST(service_fee AS INT4) -
              CAST(credit_card_transaction_fee AS INT4) -
              CAST(order_ams_commission_fee AS INT4)
            )
        )::TEXT)              AS value,
       'fixture'                AS value_type,
       @order_sn              AS owner_name
FROM __hss_shpe_order_income
WHERE order_sn = @order_sn
  AND __status & 2 = 0

-- fixture postgresql-469d63cc95d940712719
select to_char(p.modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on
from __hss_sapo_products p
order by p.modified_on desc
limit 1;

-- fixture postgresql-485c306529c0f218881b
SELECT @phu_phi_metafield_id AS id,
       ''                   AS description,
       'fixture'            AS key,
       'fixture'             AS namespace,
       @order_id            AS owner_id,
       'fixture'              AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', SUM(
              CAST(commission_fee AS INT4) +
              CAST(service_fee AS INT4) +
              CAST(credit_card_transaction_fee AS INT4) +
              CAST(order_ams_commission_fee AS INT4) 
            )
        )::TEXT)            AS value,
       'fixture'              AS value_type,
       @order_sn            AS owner_name
FROM **FixtureVariable1**
WHERE order_sn = @order_sn
  AND __status & 2 = 0
UNION ALL
SELECT @tong_tien_metafield_id AS id,
       ''                     AS description,
       'fixture'            AS key,
       'fixture'               AS namespace,
       @order_id              AS owner_id,
       'fixture'                AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', SUM(
              CAST(original_price AS INT4) -
              CAST(seller_discount AS INT4) -
              CAST(commission_fee AS INT4) -
              CAST(service_fee AS INT4) -
              CAST(credit_card_transaction_fee AS INT4) -
              CAST(order_ams_commission_fee AS INT4)
            )
        )::TEXT)              AS value,
       'fixture'                AS value_type,
       @order_sn              AS owner_name
FROM **FixtureVariable1**
WHERE order_sn = @order_sn
  AND __status & 2 = 0

-- fixture postgresql-4c2b70ed82e4021c1c7d
SELECT misa_lot_number       AS misa_lot_no
FROM "**FixtureVariable1**"
WHERE sapo_lot_id = @sapo_lot_id

-- fixture postgresql-4cbcb27ad967cfa42bd0
SELECT
  uuid_generate_v4() AS tf_order_discount_item_ref_id,
  p.inventory_item_code AS tf_discount_item_code,
  p.inventory_item_name AS tf_discount_item_name,
  p.inventory_item_id AS tf_discount_item_id,
  d.cart_discount_amount::numeric AS tf_discount_item_amount
FROM **FixtureVariable1** d
LEFT JOIN **FixtureVariable2** p on p.inventory_item_code = 'fixture'
where d.__id = @__id

-- fixture postgresql-4dfe38f8247736392623
SELECT @order_id AS id,
       @source_order_id AS source_order_id,
       regexp_replace(shipping_address, E'{}', ' ', 'fixture') AS shipping_address,
       regexp_replace(receiver_name, E'{}', ' ', 'fixture') AS receiver_name
FROM **FixtureVariable1**
WHERE order_id = @source_order_id
  AND __status & 2 = 0

-- fixture postgresql-4e184ec9aeeb9032c532
SELECT
  COALESCE(MAX(CASE WHEN key = 'fixture' THEN NULLIF(value, '') END), 'fixture') AS convert_to_image,
  COALESCE(MAX(CASE WHEN key = 'fixture' THEN NULLIF(value, '') END), '1') AS dpi,
  COALESCE(MAX(CASE WHEN key = 'fixture' THEN NULLIF(value, '') END), 'fixture') AS allowed_characters_regex
FROM __hss_profile_settings
WHERE key IN ('fixture', 'fixture', 'fixture')
  AND UPPER(area) = 'fixture'
  AND UPPER(category) IN ('fixture', 'fixture')
  AND __status & 2 = 0

-- fixture postgresql-50c116bb4cdca90f8c2f
SELECT orders.id AS order_id,
       phu_phi_mf.id AS phu_phi_metafield_id,
       tong_tien_mf.id AS tong_tien_metafield_id
FROM __hss_sapo_sales_order orders
    LEFT JOIN __hss_sapo_sales_order_metafield phu_phi_mf
        ON orders.id = phu_phi_mf.owner_id
        AND phu_phi_mf.key = 'fixture'
        AND phu_phi_mf.namespace = 'fixture'
        AND phu_phi_mf.owner_resource = 'fixture'
    LEFT JOIN __hss_sapo_sales_order_metafield tong_tien_mf
        ON orders.id = tong_tien_mf.owner_id
        AND tong_tien_mf.key = 'fixture'
        AND tong_tien_mf.namespace = 'fixture'
        AND tong_tien_mf.owner_resource = 'fixture'
WHERE orders.name = @order_id
  AND orders.__status & 2 = 0
;
SELECT value
FROM __hss_profile_settings
WHERE key = 'fixture'
  AND area = 'fixture'
  AND category = 'fixture'

-- fixture postgresql-52f739f724096056e014
SELECT
  s.__id AS __from_id,
  s.__id AS __id,
  CASE
    WHEN profile_setting.value IS NOT NULL
      AND LOWER(s.source_name) = ANY(string_to_array(LOWER(profile_setting.value), ','))
    THEN '{}'
    ELSE t.id
  END AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t
  ON t.order_id = s.id
  AND (t.__status & 2) = 0
  AND t.packed_on IS NOT NULL
  AND t.packed_on != ''
  AND t.status != 'fixture'
LEFT JOIN "**FixtureVariable3**" profile_setting
  ON UPPER(profile_setting.key) = 'fixture'
  AND profile_setting.area = 'fixture'
  AND profile_setting.category = 'fixture'
  AND (profile_setting.__status & 2) = 0

-- fixture postgresql-54d7dd9ae9fd550e6055
SELECT
  COALESCE(base.quantity_balance, '1') AS no_lot_quantity_balance
FROM __hss_misa_amis_inventories i
LEFT JOIN __hss_misa_amis_inventories base
  ON i.inventory_item_id = base.inventory_item_id
  AND i.stock_id = base.stock_id
  AND (base.lot_no IS NULL OR base.lot_no = '')
WHERE i.__id = @__id

-- fixture postgresql-566a9a0dada0c3141bca
SELECT product_id
FROM  "**FixtureVariable1**" 
WHERE barcode = @barcode
LIMIT 1

-- fixture postgresql-573e5de7e87474380ac2
SELECT logistics_status
FROM __hss_shpe_tracking_number_header
WHERE order_sn = @order_sn
  AND package_number = @package_number

-- fixture postgresql-5971f45190e26c50ef91
SELECT
  MAX(CASE WHEN key = 'fixture' THEN value END) AS source_name,
  MAX(CASE WHEN key = 'fixture' THEN value END) AS user_id,
  MAX(CASE WHEN key = 'fixture' THEN value END) AS group_id
FROM **FixtureVariable1**
WHERE key IN ('fixture', 'fixture', 'fixture')
  AND UPPER(area) = 'fixture'
  AND UPPER(category) = 'fixture'
  AND __status & 2 = 0

-- fixture postgresql-5d3f661454a520b7b40b
SELECT CASE
         WHEN COUNT(e.misa_order_note) = 0 THEN NULL
         ELSE 'fixture' || STRING_AGG(e.misa_order_note, 'fixture')
       END AS product_gift_note
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** i 
    on s.id = i.order_id 
LEFT JOIN **FixtureVariable3** v
  on i.product_id = v.product_id
  and i.variant_id = v.id
INNER JOIN **FixtureVariable4** e
  on v.product_id = e.sapo_product_id
  and e.__status & 2 = 0
LEFT JOIN **FixtureVariable5** p
  on p.inventory_item_code = v.barcode
  WHERE s.__id = @__id
  and p.inventory_item_id IS NULL

-- fixture postgresql-5d5c91ae27791a9c0d6d
SELECT
  misa_amis_stock_id   AS misa_stock_id,
  misa_amis_stock_code AS misa_stock_code
FROM "__hss__warehouse_mappings"
WHERE sapo_location_id = @sapo_location_id
AND __status & 2 = 0

-- fixture postgresql-665f25abe236ae784fc5
SELECT 
  s.stock_code            AS misa_amis_stock_code,
  s.stock_id              AS misa_amis_stock_id,
  s.stock_name            AS misa_amis_stock_name,
  s.inventory_account as misa_amis_inventory_account
FROM **FixtureVariable1** d
LEFT JOIN **FixtureVariable2** m on d.location_id = m.sapo_location_id
LEFT JOIN **FixtureVariable3** s on m.misa_amis_stock_code = s.stock_code
where d.__id = @__id and (m.__status & 2) = 0

-- fixture postgresql-666ec8ddb645c637b9ce
SELECT @order_id AS id,
       @source_order_id AS source_order_id,
       regexp_replace(shipping_address, E'{}', ' ', 'fixture') AS shipping_address,
       regexp_replace(receiver_name, E'{}', ' ', 'fixture') AS receiver_name
FROM __hss_tts_shipping_address
WHERE order_id = @source_order_id
  AND __status & 2 = 0

-- fixture postgresql-6ae17be8b930287962c7
SELECT
  s.__id AS __from_id,
  c.__id AS __id,
  CASE
    WHEN COALESCE(a.shipping_address_address1, '') NOT LIKE '%*%'
      AND COALESCE(c.address_first_name, '') NOT LIKE '%*%'
      AND COALESCE(c.address_last_name, '') NOT LIKE '%*%'
      THEN c.__id
    ELSE NULL
  END AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" c
  ON c.order_id = s.id
  AND (c.__status & 2) = 0
LEFT JOIN "**FixtureVariable3**" a
  ON a.order_id = s.id
  AND (a.__status & 2) = 0

-- fixture postgresql-6afd369758144b60e3f9
SELECT sapo_lot_number, sapo_lot_id
FROM "__hss__product_lot_mappings"
WHERE inventory_item_id = @inventory_item_id
  AND misa_lot_number = @misa_lot_number
LIMIT 1

-- fixture postgresql-6b8ef40239051c16fe39
SELECT
  customer.account_object_id AS employee_id,
  customer.account_object_code AS employee_code,
  customer.account_object_name AS employee_name
FROM __hss_sapo_sales_orders d
LEFT JOIN __hss_employee_mappings mapping
  ON d.user_id = mapping.sapo_employee_id
  AND mapping.__status & 2 = 0
LEFT JOIN __hss_profile_settings profile_setting
  ON UPPER(profile_setting.key) = 'fixture'
  AND UPPER(profile_setting.area) = 'fixture'
  AND UPPER(profile_setting.category) = 'fixture'
  AND profile_setting.__status & 2 = 0
  AND d.source_name = 'fixture'
  AND (d.user_id IS NULL OR d.user_id = '')
LEFT JOIN __hss_misa_amis_customers customer
  ON customer.account_object_code = COALESCE(mapping.misa_amis_employee_code, profile_setting.value)
WHERE d.__id = @__id

-- fixture postgresql-6bc347e4f417b585f3bc
SELECT LEAST(COALESCE(p.update_time::INT, 1000000000), @last_pull_time::INT) AS update_time
from __hss_tts_sales_order_header p
where p.update_time IS NOT NULL
  AND p.update_time != ''
order by p.update_time desc
limit 1;

-- fixture postgresql-6cb9d49719dd927f8247
SELECT
  CASE
    WHEN profile_setting.value IS NOT NULL
      AND LOWER(v.source_name) = ANY(string_to_array(LOWER(profile_setting.value), ','))
      THEN v.created_on
    ELSE MAX(t.packed_on)
  END AS packed_on
FROM "__hss_sapo_sales_orders" v
LEFT JOIN "__hss_sapo_sales_order_fulfillments" t
  ON v.id = t.order_id
  AND (t.__status & 2) = 0
  AND t.status != 'fixture'
LEFT JOIN "__hss_profile_settings" profile_setting
  ON UPPER(profile_setting.key) = 'fixture'
  AND profile_setting.area = 'fixture'
  AND profile_setting.category = 'fixture'
  AND (profile_setting.__status & 2) = 0
WHERE v.__id = @__id
GROUP BY v.created_on, v.source_name, profile_setting.value

-- fixture postgresql-6d89f29f6e09a71485b2
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.modified_date desc
limit 1;

-- fixture postgresql-6eaac324df73002d5e32
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from __hss_misa_amis_products p
order by p.modified_date desc
limit 1;

-- fixture postgresql-76759d2a6e6490b648ab
SELECT __id AS id
FROM __hss_tts_sales_order_detail
WHERE order_id = @order_id
LIMIT 1

-- fixture postgresql-776169c03ae0f20fa155
SELECT
  misa_customer.account_object_id as misa_amis_customer_id,
  misa_customer.account_object_code as misa_amis_customer_code,
  sales_order_customer.address_first_name as first_name,
  sales_order_customer.address_last_name as last_name
FROM __hss_sapo_sales_orders sales_order
LEFT JOIN __hss_sapo_sales_order_customers sales_order_customer 
    ON sales_order_customer.order_id = sales_order.id
LEFT JOIN __hss_order_source_customer_group_mapping source_customer_group_mapping
    on sales_order_customer.source_name = source_customer_group_mapping.sapo_order_source 
    AND (source_customer_group_mapping.__status & 2) = 0
LEFT JOIN __hss_profile_settings profile_setting
    on UPPER(source_customer_group_mapping.misa_amis_account_object_group_code) = UPPER(profile_setting.key) 
    AND profile_setting.area = 'fixture'
    AND (profile_setting.__status & 2) = 0
LEFT JOIN __hss_misa_amis_customers misa_customer
    on profile_setting.value = misa_customer.account_object_code
WHERE sales_order.__id = @__id

-- fixture postgresql-78524f66ff3f80219a41
select to_char(p.modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on
from **FixtureVariable1** p
order by p.modified_on desc
limit 1;

-- fixture postgresql-793b946260eba2133755
select to_char(p.modified_on::timestamptz - INTERVAL 'fixture', 'fixture') as modified_on
from __hss_sapo_sales_orders p
order by p.modified_on desc
limit 1;

-- fixture postgresql-7a8ca2ced0f4fd4d3355
SELECT
  i.__id as __from_id,
  i.__id,
  w.misa_amis_stock_code as __destination_id
FROM __hss_sapo_lot_inventory_levels i
LEFT JOIN __hss__warehouse_mappings w on i.location_id = w.sapo_location_id
WHERE (w.__status & 2) = 0

-- fixture postgresql-7f375c7cd5236f30e01c
SELECT
  CAST(
    COALESCE(
      ROUND(o.subtotal_price::NUMERIC * ps.value::NUMERIC / 100),
      0
    ) AS text
  ) AS tf_phu_phi
FROM **FixtureVariable1** o
LEFT JOIN **FixtureVariable2** ps
  ON o.source_name = ps.key
  AND UPPER(ps.area) = 'fixture'
  AND UPPER(ps.category) = 'fixture'
  AND ps.__status & 2 = 0
WHERE o.__id = @__id

-- fixture postgresql-7f8fd0ac3a0e9cce6f6b
SELECT 
  i.__id as __from_id,
  i.__id,
  w.sapo_location_id as __destination_id
FROM __hss_misa_amis_inventories i
LEFT JOIN __hss__warehouse_mappings w on i.stock_code = w.misa_amis_stock_code
WHERE (w.__status & 2) = 0

-- fixture postgresql-808067ee4929687216d0
SELECT __id AS id
FROM **FixtureVariable1**
WHERE order_sn = @order_sn
LIMIT 1

-- fixture postgresql-854183bd6153df6f22e9
SELECT
  COALESCE(base.quantity_balance, '1') AS no_lot_quantity_balance
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable1** base
  ON i.inventory_item_id = base.inventory_item_id
  AND i.stock_id = base.stock_id
  AND (base.lot_no IS NULL OR base.lot_no = '')
WHERE i.__id = @__id

-- fixture postgresql-864af57a091f8d7e57b7
SELECT 
  s.stock_code            AS misa_amis_stock_code,
  s.stock_id              AS misa_amis_stock_id,
  s.stock_name            AS misa_amis_stock_name,
  s.inventory_account as misa_amis_inventory_account
FROM __hss_sapo_sales_orders d
LEFT JOIN __hss__warehouse_mappings m on d.location_id = m.sapo_location_id
LEFT JOIN __hss_misa_amis_stock s on m.misa_amis_stock_code = s.stock_code
where d.__id = @__id and (m.__status & 2) = 0

-- fixture postgresql-8e719146f599bbc625c5
SELECT inventory_item_id AS sapo_inventory_item_id
FROM "**FixtureVariable1**"
WHERE barcode = @inventory_item_code
and inventory_management IS NOT NULL
LIMIT 1

-- fixture postgresql-8fd4409ad1ae1dd61ad2
SELECT 
  w.sapo_location_id
FROM **FixtureVariable1** i
left join **FixtureVariable2** w on i.stock_code = w.misa_amis_stock_code
where i.__id = @__id and (w.__status & 2) = 0

-- fixture postgresql-92350373c7cd06f77b72
SELECT FLOOR(EXTRACT(EPOCH FROM NOW()))

-- fixture postgresql-954f89c4582c95eef7e5
SELECT 
  s.__id AS __from_id,
  w.__id,
  w.stock_code AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" m on s.location_id = m.sapo_location_id
LEFT JOIN "**FixtureVariable3**" w on m.misa_amis_stock_code = w.stock_code
WHERE (m.__status & 2) = 0

-- fixture postgresql-95780c52b77e85c9e987
SELECT __id 
FROM __hss_shpe_tracking_number_header 
WHERE order_sn = @order_sn 
LIMIT 1

-- fixture postgresql-97cfa46051c3734b1f11
SELECT
    CASE
      WHEN LOWER(c.value) = 'fixture' THEN a.shipping_address_address1
      WHEN LOWER(c.value) = 'fixture' THEN 
        LTRIM(RTRIM(
          CONCAT_WS(', ',
            NULLIF(a.shipping_address_address1, ''),
            NULLIF(a.shipping_address_ward, ''),
            NULLIF(a.shipping_address_district, ''),
            NULLIF(a.shipping_address_city, ''),
            NULLIF(a.shipping_address_country, '')
          )
        ))
      ELSE 
        LTRIM(RTRIM(
          CONCAT_WS(', ',
            NULLIF(a.shipping_address_address1, ''),
            NULLIF(a.shipping_address_ward, ''),
            NULLIF(a.shipping_address_district, ''),
            NULLIF(a.shipping_address_city, ''),
            NULLIF(a.shipping_address_country, '')
          )
        ))
    END AS shipping_address
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** a
  ON v.id = a.order_id
LEFT JOIN **FixtureVariable3** c
  ON LOWER(v.source_name) = LOWER(c.key)
  AND c.area = 'fixture'
  AND (c.__status & 2) = 0
WHERE v.__id = @__id

-- fixture postgresql-98f8c01e401d70fa1f8c
SELECT 
  i.__id as __from_id,
  i.__id,
  w.sapo_location_id as __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** w on i.stock_code = w.misa_amis_stock_code
WHERE (w.__status & 2) = 0

-- fixture postgresql-9a1ece25a0251dc2701f
SELECT 
  i.__id as __from_id,
  i.__id,
  CASE 
    WHEN i.lot_no IS NULL OR i.lot_no = ''
      THEN v.inventory_item_id
    ELSE lot.sapo_lot_id
  END AS __destination_id
FROM __hss_misa_amis_inventories i
LEFT JOIN __hss_sapo_product_variants v on i.inventory_item_code = v.barcode
LEFT JOIN __hss__product_lot_mappings lot on i.inventory_item_id = lot.inventory_item_id and i.lot_no = lot.misa_lot_number
WHERE v.inventory_management IS NOT NULL

-- fixture postgresql-9a27ae7a7b4dd3ce8785
select to_char(p.last_sync_time::timestamptz - INTERVAL 'fixture', 'fixture') as last_sync_time
from **FixtureVariable1** p
order by p.last_sync_time desc
limit 1;

-- fixture postgresql-9b7e29e1264a644bc326
SELECT
  uuid_generate_v4() AS order_discount_item_ref_id,
  p.inventory_item_code AS discount_item_code,
  p.inventory_item_name AS discount_item_name,
  p.inventory_item_id AS discount_item_id
FROM __hss_misa_amis_products p
LEFT JOIN __hss_profile_settings s on p.inventory_item_code = s.value
where s.key = 'fixture' AND s.area = 'fixture' and (s.__status & 2) = 0

-- fixture postgresql-a1944fff8f3859561aef
SELECT orders.id AS order_id,
       phu_phi_mf.id AS phu_phi_metafield_id,
       tong_tien_mf.id AS tong_tien_metafield_id
FROM **FixtureVariable1** orders
    LEFT JOIN **FixtureVariable2** phu_phi_mf
        ON orders.id = phu_phi_mf.owner_id
        AND phu_phi_mf.key = 'fixture'
        AND phu_phi_mf.namespace = 'fixture'
        AND phu_phi_mf.owner_resource = 'fixture'
    LEFT JOIN **FixtureVariable2** tong_tien_mf
        ON orders.id = tong_tien_mf.owner_id
        AND tong_tien_mf.key = 'fixture'
        AND tong_tien_mf.namespace = 'fixture'
        AND tong_tien_mf.owner_resource = 'fixture'
WHERE orders.name = @order_id
  AND orders.__status & 2 = 0
;
SELECT value
FROM **FixtureVariable3**
WHERE key = 'fixture'
  AND area = 'fixture'
  AND category = 'fixture'

-- fixture postgresql-a48df21992460588a19e
SELECT 
  CASE WHEN v.address_phone IS NULL OR regexp_replace(v.address_phone, '{}', '', 'fixture')  ~ 'fixture' != true 
    THEN c.account_object_id
  ELSE null END as retail_customer_id
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** s on v.source_name = s.sapo_order_source AND (s.__status & 2) = 0
LEFT JOIN **FixtureVariable3** p on UPPER(s.misa_amis_account_object_group_code) = UPPER(p.key) AND p.area = 'fixture'
LEFT JOIN **FixtureVariable4** c on p.value = c.account_object_code
WHERE v.__id = @__id

-- fixture postgresql-a5530cc3e3a960e150c2
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_misa_amis_customers p
order by p.modified_date desc
limit 1;

-- fixture postgresql-a7c4d316706eda170480
SELECT
  COALESCE(MAX(CASE WHEN key = 'fixture' THEN NULLIF(value, '') END), 'fixture') AS convert_to_image,
  COALESCE(MAX(CASE WHEN key = 'fixture' THEN NULLIF(value, '') END), '1') AS dpi,
  COALESCE(MAX(CASE WHEN key = 'fixture' THEN NULLIF(value, '') END), 'fixture') AS allowed_characters_regex
FROM **FixtureVariable1**
WHERE key IN ('fixture', 'fixture', 'fixture')
  AND UPPER(area) = 'fixture'
  AND UPPER(category) IN ('fixture', 'fixture')
  AND __status & 2 = 0

-- fixture postgresql-aa47def082a7ba493904
SELECT quantity_balance AS misa_quantity_balance
FROM "__hss_misa_amis_inventories"
WHERE inventory_item_id = @misa_inventory_item_id
  AND COALESCE(lot_no, '') = @misa_lot_no
  AND stock_id          = @misa_stock_id
LIMIT 1

-- fixture postgresql-aac43414ab910715f092
SELECT
  sales_order.__id as __from_id,
  sales_order.id as __id,
  misa_customer.account_object_id as __destination_id
FROM __hss_sapo_sales_orders sales_order
LEFT JOIN __hss_order_source_customer_group_mapping source_customer_group_mapping
    on sales_order.source_name = source_customer_group_mapping.sapo_order_source 
    AND (source_customer_group_mapping.__status & 2) = 0
LEFT JOIN __hss_profile_settings profile_setting
    on UPPER(source_customer_group_mapping.misa_amis_account_object_group_code) = UPPER(profile_setting.key) 
    AND profile_setting.area = 'fixture'
    AND (profile_setting.__status & 2) = 0
LEFT JOIN __hss_misa_amis_customers misa_customer
    on profile_setting.value = misa_customer.account_object_code

-- fixture postgresql-ae3fe96614e4670fb443
SELECT
  inventory.__id AS __from_id,
  inventory.__id,
  misa_product.inventory_item_id AS __destination_id
FROM __hss_sapo_lot_inventory_levels inventory
LEFT JOIN "__hss_sapo_product_variants" variant
  on inventory.inventory_item_id = variant.inventory_item_id 
LEFT JOIN __hss_misa_amis_products misa_product
  ON variant.barcode = misa_product.inventory_item_code
WHERE (misa_product.__status & 2) = 0

-- fixture postgresql-aefa78c6e5b9f1e36d00
SELECT on_hand AS sapo_on_hand,
       lot_id  AS sapo_lot_id
FROM "**FixtureVariable1**"
WHERE inventory_item_id = @sapo_inventory_item_id
  AND location_id       = @sapo_location_id
  AND lot_number            = @sapo_lot_number
LIMIT 1

-- fixture postgresql-b0ee240b9f39b5cebcfc
SELECT 
  m.misa_amis_account_object_group_id AS account_object_group_id,
  m.misa_amis_account_object_group_code AS account_object_group_code,
  m.misa_amis_account_object_group_name AS account_object_group_name
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** m
  ON v.source_name = m.sapo_order_source
where v.__id = @__id and m.__status & 2 = 0

-- fixture postgresql-b34d0b1034810391313d
SELECT misa_lot_number       AS misa_lot_no
FROM "__hss__product_lot_mappings"
WHERE sapo_lot_id = @sapo_lot_id

-- fixture postgresql-b3d5a1a150cf96dbad9b
SELECT
  MAX(CASE WHEN LOWER(m.key) = 'fixture' THEN m.value END) AS expense_item_id,
  MAX(CASE WHEN LOWER(m.key) = 'fixture' THEN m.value END) AS expense_item_code
FROM __hss_profile_settings m
WHERE (m.__status & 2) = 0
  AND UPPER(m.area) = 'fixture'
  AND UPPER(m.category) = 'fixture'

-- fixture postgresql-b43d7040b1bda063e21c
SELECT 
  i.__id as __from_id,
  i.__id,
  CASE 
    WHEN i.lot_no IS NULL OR i.lot_no = ''
      THEN v.inventory_item_id
    ELSE lot.sapo_lot_id
  END AS __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** v on i.inventory_item_code = v.barcode
LEFT JOIN **FixtureVariable3** lot on i.inventory_item_id = lot.inventory_item_id and i.lot_no = lot.misa_lot_number
WHERE v.inventory_management IS NOT NULL

-- fixture postgresql-b4419c7d3e0776935fbc
SELECT 
  m.misa_amis_account_object_group_name as misa_amis_channel
FROM **FixtureVariable1** v
LEFT JOIN "**FixtureVariable2**" m ON v.source_name = m.sapo_order_source 
where v.__id = @__id

-- fixture postgresql-b5729be3a549d838a263
SELECT 
  m.key as account_name,
  m.value as account_number
FROM  __hss_profile_settings m 
WHERE (m.__status & 2) = 0 and UPPER(m.area) = 'fixture' and UPPER(m.category) = 'fixture'

-- fixture postgresql-b75e8de8f35979876bac
SELECT
  CAST(
    COALESCE(
      ROUND(o.subtotal_price::NUMERIC * ps.value::NUMERIC / 100),
      0
    ) AS text
  ) AS tf_phu_phi
FROM __hss_sapo_sales_orders o
LEFT JOIN __hss_profile_settings ps
  ON o.source_name = ps.key
  AND UPPER(ps.area) = 'fixture'
  AND UPPER(ps.category) = 'fixture'
  AND ps.__status & 2 = 0
WHERE o.__id = @__id

-- fixture postgresql-b81398337cb42017618e
SELECT
  misa_product.inventory_item_id   AS misa_inventory_item_id,
  misa_product.inventory_item_code AS misa_inventory_item_code
FROM "**FixtureVariable1**" variant
LEFT JOIN **FixtureVariable2** misa_product
  ON variant.barcode = misa_product.inventory_item_code
WHERE variant.inventory_item_id = @inventory_item_id
LIMIT 1

-- fixture postgresql-ba248a16e69cf7034308
SELECT
  sapo_location_id
FROM "**FixtureVariable1**"
WHERE misa_amis_stock_code = @misa_stock_code
AND __status & 2 = 0
LIMIT 1

-- fixture postgresql-bee919aa55a80b301873
SELECT 
  s.__id AS __from_id,
  t.__id,
  CASE 
    WHEN profile_setting.value IS NOT NULL
      AND LOWER(s.source_name) = ANY(string_to_array(LOWER(profile_setting.value), ','))
      THEN '{}'
    WHEN (t.shipment_status = 'fixture' OR t.shipment_status = 'fixture')
      THEN t.id
    ELSE null END AS __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t 
  ON t.order_id = s.id
  AND t.status != 'fixture'
LEFT JOIN "**FixtureVariable3**" profile_setting
  ON UPPER(profile_setting.key) = 'fixture'
  AND profile_setting.area = 'fixture'
  AND profile_setting.category = 'fixture'

-- fixture postgresql-c0b382b0db0ada60e145
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-c1f6dafc91791135b4b0
SELECT
  i.__id as __from_id,
  i.__id,
  w.misa_amis_stock_code as __destination_id
FROM **FixtureVariable1** i
LEFT JOIN **FixtureVariable2** w on i.location_id = w.sapo_location_id
WHERE (w.__status & 2) = 0

-- fixture postgresql-c46933dd3570a0f374b0
SELECT
  uuid_generate_v4() AS order_discount_item_ref_id,
  p.inventory_item_code AS discount_item_code,
  p.inventory_item_name AS discount_item_name,
  p.inventory_item_id AS discount_item_id
FROM **FixtureVariable1** p
LEFT JOIN **FixtureVariable2** s on p.inventory_item_code = s.value
where s.key = 'fixture' AND s.area = 'fixture' and (s.__status & 2) = 0

-- fixture postgresql-c4fff9cb14270d63fee4
select to_char(p.updated_on::timestamptz - INTERVAL 'fixture', 'fixture') as updated_on
from **FixtureVariable1** p
order by p.updated_on desc
limit 1;

-- fixture postgresql-c518fa8b5de26cba3ac7
select to_char(p.last_sync_time::timestamptz - INTERVAL 'fixture', 'fixture') as last_sync_time
from __hss_misa_amis_inventories p
order by p.last_sync_time desc
limit 1;

-- fixture postgresql-c6ac1e788fda21bb103d
SELECT
  s.__id AS __from_id,
  c.__id AS __id,
  CASE
    WHEN COALESCE(a.shipping_address_address1, '') NOT LIKE '%*%'
      AND COALESCE(c.address_first_name, '') NOT LIKE '%*%'
      AND COALESCE(c.address_last_name, '') NOT LIKE '%*%'
      THEN c.__id
    ELSE NULL
  END AS __destination_id
FROM "__hss_sapo_sales_orders" s
LEFT JOIN "__hss_sapo_sales_order_customers" c
  ON c.order_id = s.id
  AND (c.__status & 2) = 0
LEFT JOIN "__hss_sapo_sales_order_addresses" a
  ON a.order_id = s.id
  AND (a.__status & 2) = 0

-- fixture postgresql-ce526098c0b12024b16b
SELECT @phu_phi_metafield_id        AS id,
       ''                   AS description,
       'fixture'            AS key,
       'fixture'             AS namespace,
       @order_id            AS owner_id,
       'fixture'              AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', ROUND(
            (
              CAST(original_total_product_price AS INT4) - 
              CAST(seller_discount AS INT4)
            ) * COALESCE(CAST(@surcharge_ratio AS FLOAT), 0) / 100
          )
        )::TEXT)            AS value,
       'fixture'              AS value_type,
       @order_id            AS owner_name
FROM __hss_tts_sales_order_payment
WHERE order_id = @tts_order_id
  AND __status & 2 = 0
UNION ALL
SELECT @tong_tien_metafield_id AS id,
       ''                     AS description,
       'fixture'            AS key,
       'fixture'               AS namespace,
       @order_id              AS owner_id,
       'fixture'                AS owner_resource,
       to_json(json_build_object(
          'fixture', 'fixture',
          'fixture', ROUND(
            (
              CAST(original_total_product_price AS INT4) - 
              CAST(seller_discount AS INT4)
            ) * (1 - COALESCE(CAST(@surcharge_ratio AS FLOAT), 0) / 100)
          )
        )::TEXT)              AS value,
       'fixture'                AS value_type,
       @order_id              AS owner_name
FROM __hss_tts_sales_order_payment
WHERE order_id = @tts_order_id
  AND __status & 2 = 0

-- fixture postgresql-ced94bff2e1ca9b0b8d8
SELECT COALESCE((SELECT GREATEST(@last_pull_time::BIGINT, @unset_time::BIGINT)::TEXT
FROM **FixtureVariable1** LIMIT 1), @unset_time)

-- fixture postgresql-d0ca55dd05d9d073a608
SELECT @order_id AS id,
       order_sn AS source_order_id,
       regexp_replace(shipping_address, E'{}', ' ', 'fixture') AS shipping_address,
       regexp_replace(receiver_name, E'{}', ' ', 'fixture') AS receiver_name
FROM __hss_shpe_shipping_address
WHERE order_sn = @order_sn
  AND __status & 2 = 0

-- fixture postgresql-d73d654eaebb8b3960d4
SELECT
  uuid_generate_v4()                                        AS ref_detail_id,
  p.inventory_item_code,
  p.inventory_item_id, 
  COALESCE(m.inventory_item_name, p.inventory_item_name)    AS inventory_item_name,
  u.unit_id,
  u.unit_name,
  coalesce(p.tax_rate::numeric, 0)                          AS tax_rate,
  COALESCE(lot.quantity::numeric, lines.quantity::numeric)  AS quantity,
  CASE
    WHEN price_source_setting.value IS NOT NULL
      AND LOWER(s.source_name) = ANY(string_to_array(LOWER(price_source_setting.value), ','))
    THEN v.price::numeric
    ELSE lines.price::numeric
  END                                                       AS original_unit_price,
  lines.discounted_unit_price::numeric                      AS discounted_unit_price,
  COALESCE(NULLIF(profile_setting.value, ''), p.cogs_account) AS cost_account,
  COALESCE(lot_mapping.sapo_lot_id, lot.id)                 AS lot_id,
  COALESCE(lot_mapping.misa_lot_number, '')     AS lot_no,
  to_char(
    lot.expiry_date::timestamptz AT TIME ZONE 'fixture',
    'fixture'
  )                                                         AS expiry_date
FROM __hss_sapo_sales_orders s
LEFT JOIN __hss_sapo_sales_order_items lines 
    on s.id = lines.order_id 
LEFT JOIN __hss_sapo_fulfillment_line_item_lots lot
  on lot.line_item_id = lines.id
LEFT JOIN __hss_sapo_product_variants v 
    on lines.product_id = v.product_id 
    and lines.variant_id = v.id
INNER JOIN __hss_misa_amis_products p 
    on v.barcode = p.inventory_item_code
  LEFT JOIN __hss__product_lot_mappings lot_mapping
    on p.inventory_item_id = lot_mapping.inventory_item_id
    and lot.lot_number = lot_mapping.sapo_lot_number
LEFT JOIN __hss_profile_settings profile_setting
    on UPPER(profile_setting.key) = CONCAT(
      LEFT(UPPER(p.inventory_item_code), 1),
      'fixture'
    )
    and (profile_setting.__status & 2) = 0
    and UPPER(profile_setting.area) = 'fixture'
    and UPPER(profile_setting.category) = 'fixture'
LEFT JOIN __hss_profile_settings price_source_setting
    on UPPER(price_source_setting.key) = 'fixture'
    and (price_source_setting.__status & 2) = 0
    and UPPER(price_source_setting.area) = 'fixture'
    and UPPER(price_source_setting.category) = 'fixture'
LEFT JOIN __hss_product_title_mapping m 
    on p.inventory_item_code = m.inventory_item_code and m.__status & 2 = 0
LEFT JOIN __hss_misa_amis_units u
    on p.unit_name = u.unit_name and u.__status & 2 = 0
WHERE s.__id = @__id

-- fixture postgresql-d85fc46d693e2d46fd5d
SELECT 
  s.__id AS __from_id,
  w.__id,
  w.stock_code AS __destination_id
FROM "__hss_sapo_sales_orders" s
LEFT JOIN "__hss__warehouse_mappings" m on s.location_id = m.sapo_location_id
LEFT JOIN "__hss_misa_amis_stock" w on m.misa_amis_stock_code = w.stock_code
WHERE (m.__status & 2) = 0

-- fixture postgresql-d8e7f4fe4edf9e9207db
SELECT 
  i.purchaser_detail_tax_code as customer_tax_code
FROM __hss_sapo_sales_orders v
LEFT JOIN  __hss_sapo_sales_order_invoices i on v.id = i.order_id 
where v.__id = @__id

-- fixture postgresql-da1ac622fe99289a972f
SELECT __id AS id
FROM **FixtureVariable1**
WHERE order_id = @order_id
LIMIT 1

-- fixture postgresql-db34748708d784d55eeb
select 
  to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_sapo_sales_order_header
where modified_on is not null and modified_on != '' 
order by modified_on desc limit 1

-- fixture postgresql-dca778914e38b22e9faa
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_sapo_inventory_levels p
order by p.updated_at desc
limit 1;

-- fixture postgresql-dd4aa17621402b57f434
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from **FixtureVariable1** p
order by p.modified_date desc
limit 1;

-- fixture postgresql-dfbe2a452f92de946514
SELECT
  misa_customer.account_object_id as misa_amis_customer_id,
  misa_customer.account_object_code as misa_amis_customer_code,
  sales_order_customer.address_first_name as first_name,
  sales_order_customer.address_last_name as last_name
FROM **FixtureVariable1** sales_order
LEFT JOIN **FixtureVariable2** sales_order_customer 
    ON sales_order_customer.order_id = sales_order.id
LEFT JOIN **FixtureVariable3** source_customer_group_mapping
    on sales_order_customer.source_name = source_customer_group_mapping.sapo_order_source 
    AND (source_customer_group_mapping.__status & 2) = 0
LEFT JOIN **FixtureVariable4** profile_setting
    on UPPER(source_customer_group_mapping.misa_amis_account_object_group_code) = UPPER(profile_setting.key) 
    AND profile_setting.area = 'fixture'
    AND (profile_setting.__status & 2) = 0
LEFT JOIN **FixtureVariable5** misa_customer
    on profile_setting.value = misa_customer.account_object_code
WHERE sales_order.__id = @__id

-- fixture postgresql-e3d0f52efa438986abbb
SELECT 
  i.purchaser_detail_tax_code as customer_tax_code
FROM **FixtureVariable1** v
LEFT JOIN  **FixtureVariable2** i on v.id = i.order_id 
where v.__id = @__id

-- fixture postgresql-e4ab20ef7dc4f4f19e58
SELECT @begin;
SELECT to_char(
  to_timestamp(
    (extract(epoch from @begin :: timestamptz) + extract(epoch from @end :: timestamptz)) / 2
  ) at time zone 'fixture',
  'fixture'
);

-- fixture postgresql-ead2047b8984f3aeb8bb
SELECT CASE
         WHEN COUNT(e.misa_order_note) = 0 THEN NULL
         ELSE 'fixture' || STRING_AGG(e.misa_order_note, 'fixture')
       END AS product_gift_note
FROM __hss_sapo_sales_orders s
LEFT JOIN __hss_sapo_sales_order_items i 
    on s.id = i.order_id 
LEFT JOIN __hss_sapo_product_variants v
  on i.product_id = v.product_id
  and i.variant_id = v.id
INNER JOIN __hsr_exception_gift e
  on v.product_id = e.sapo_product_id
  and e.__status & 2 = 0
LEFT JOIN __hss_misa_amis_products p
  on p.inventory_item_code = v.barcode
  WHERE s.__id = @__id
  and p.inventory_item_id IS NULL

-- fixture postgresql-eb641465fbd670be5e83
SELECT sapo_product_id as product_id
FROM  "**FixtureVariable1**" 
WHERE misa_amis_inventory_item_id = @id
LIMIT 1

-- fixture postgresql-ec002a34a2b6021f2234
SELECT
  inventory.__id AS __from_id,
  inventory.__id,
  misa_product.inventory_item_id AS __destination_id
FROM **FixtureVariable1** inventory
LEFT JOIN "**FixtureVariable2**" variant
  on inventory.inventory_item_id = variant.inventory_item_id 
LEFT JOIN **FixtureVariable3** misa_product
  ON variant.barcode = misa_product.inventory_item_code
WHERE (misa_product.__status & 2) = 0

-- fixture postgresql-ed72b92475800b85e708
select 
  to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1**
where modified_on is not null and modified_on != '' 
order by modified_on desc limit 1

-- fixture postgresql-ef3c8d93d6fecce13511
SELECT orders.id AS order_id,
       phu_phi_mf.id AS phu_phi_metafield_id,
       tong_tien_mf.id AS tong_tien_metafield_id
FROM __hss_sapo_sales_order orders
    LEFT JOIN __hss_sapo_sales_order_metafield phu_phi_mf
        ON orders.id = phu_phi_mf.owner_id
        AND phu_phi_mf.key = 'fixture'
        AND phu_phi_mf.namespace = 'fixture'
        AND phu_phi_mf.owner_resource = 'fixture'
    LEFT JOIN __hss_sapo_sales_order_metafield tong_tien_mf
        ON orders.id = tong_tien_mf.owner_id
        AND tong_tien_mf.key = 'fixture'
        AND tong_tien_mf.namespace = 'fixture'
        AND tong_tien_mf.owner_resource = 'fixture'
WHERE orders.name = @order_sn
  AND orders.__status & 2 = 0;

-- fixture postgresql-eff2b0e6a7c98f26ff46
SELECT
  MAX(CASE WHEN key = 'fixture' THEN value END) AS source_name,
  MAX(CASE WHEN key = 'fixture' THEN value END) AS user_id,
  MAX(CASE WHEN key = 'fixture' THEN value END) AS group_id
FROM __hss_profile_settings
WHERE key IN ('fixture', 'fixture', 'fixture')
  AND UPPER(area) = 'fixture'
  AND UPPER(category) = 'fixture'
  AND __status & 2 = 0

-- fixture postgresql-f0384918f7291239fba6
SELECT LEAST(COALESCE(p.update_time::INT, **FixtureVariable1**), @last_pull_time::INT) AS update_time
from **FixtureVariable2** p
where p.update_time IS NOT NULL
  AND p.update_time != ''
order by p.update_time desc
limit 1;

-- fixture postgresql-f7e14b653ffaa785e07e
SELECT 
  m.sapo_lot_id as sapo_lot_id
FROM __hss_misa_amis_inventories v
LEFT JOIN __hss__product_lot_mappings m
  ON v.inventory_item_id = m.inventory_item_id
  AND v.lot_no = m.misa_lot_number
WHERE v.__id = @__id

-- fixture postgresql-f7fef890d17b9d6b432c
SELECT 
  w.sapo_location_id
FROM __hss_misa_amis_inventories i
left join __hss__warehouse_mappings w on i.stock_code = w.misa_amis_stock_code
where i.__id = @__id and (w.__status & 2) = 0

