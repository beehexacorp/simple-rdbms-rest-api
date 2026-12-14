-- fixture postgresql-e461e6b92f51a4ff3b56
select to_char(to_timestamp(c.cust28_modified_date_time,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from "**FixtureVariable1**" c
order by c.cust28_modified_date_time desc
limit 1;

-- fixture postgresql-0e163a61b52b03fa145d
select 
  s.__id          as __from_id,
  b.__id,
  b.barcode       as __destination_id
from "__hss_anoapi_msdfo_orders" s
left join "__hss_anoapi_order_items"  l on s.order_number = l.order_number and l.__status & (2|4) = 0
left join "__hss_msdfo_barcodes" b on l.line_item_product_id = b.barcode

-- fixture postgresql-18614c24b0c7dbcd49ab
SELECT 
  v.customer_account      as tf_reference_customer_account
FROM __hss_promostandards_customer_can_create_orders v
where v.customer_account = @trading_partner_account_number

-- fixture postgresql-19ef474366a44e85ceeb
select 
  s.__id                                        as __from_id,
  t.__id,
  t.customer_account                            as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.customer_account = s.trading_partner_account_number
where s.trading_partner_account_number in (
  select customer_account from "**FixtureVariable3**" where UPPER(allow_order_creation) = 'fixture'
)

-- fixture postgresql-26e4f1a5bd6a50f979ea
select 
  s.__id                  as __from_id,
  t.__id,
  t.fno_warehouse_id      as __destination_id
from "__hss_anoapi_msdfo_orders" s
left join "__hss_anoapi_msdfo_warehouse_mappings" t on t.promo_standards_fob_id = s.fob_id
where t.__status & (2|4) = 0

-- fixture postgresql-1f1043a3f9dcae3739c5
SELECT 
  c.cust28_web_cust_id              as tf_customer_id,
  c.primary_contact_email        as tf_customer_email,
  c.organization_name            as tf_customer_name,
  c.address_street               as tf_default_address_address1,
  ''                             as tf_default_address_address2,
  ''                             as tf_default_address_first_name,
  c.address_description          as tf_default_address_last_name,
  c.address_city                 as tf_default_address_city,
  c.address_zip_code             as tf_default_address_zip,
  c.address_country_region_id    as tf_default_address_country_code,
  ''                             as tf_default_address_company,
  c.primary_contact_phone        as tf_default_address_phone,
  c.primary_contact_email        as tf_default_address_email,
  c.address_state                as tf_default_address_state_code
FROM "__hss_msdfo_customers" c
WHERE c.customer_account = @trading_partner_account_number

-- fixture postgresql-4647d001650b065be6d5
SELECT  
  value            as tf_trello_card_id
FROM "**FixtureVariable1**" 
WHERE __status & (2|4) = 0 AND key = 'fixture'

-- fixture postgresql-5b8392553495405c4bea
select 
  s.__id                                 as __from_id,
  t.__id,
  t.fno_shipment_method                  as __destination_id
from "__hss_anoapi_msdfo_orders" s
left join "__hss_promo_msdfo_shipment_methods_mapping_v2" t 
  on lower(t.promo_standards_shipment_carrier) = lower(s.shipment_carrier) and lower(t.promo_standards_shipment_service) = lower(s.shipment_service)
where t.__status & (2|4) = 0

-- fixture postgresql-62f2cb8f1bdf100b4584
SELECT 
  v.fno_warehouse_id as tf_warehouse_id
FROM **FixtureVariable1** v
where v.promo_standards_fob_id = @fob_id and v.__status & (2|4) = 0

-- fixture postgresql-674d966c16b675236c23
select 
  s.__id                                        as __from_id,
  t.__id,
  t.customer_account                            as __destination_id
from "__hss_anoapi_msdfo_orders" s
left join "__hss_msdfo_customers" t on t.customer_account = s.trading_partner_account_number
where s.trading_partner_account_number in (
  select customer_account from "__hss_promostandards_customer_can_create_orders" where UPPER(allow_order_creation) = 'fixture'
)

-- fixture postgresql-71022065002b93ec4c7f
SELECT 
  COALESCE(sum(v.line_item_quantity_value::numeric), 0) AS total_quantities
FROM __hss_anoapi_order_items v
WHERE v.order_number = @order_number

-- fixture postgresql-752635e6d295ca380bae
SELECT 
  v.value as tf_order_category
FROM __hss_profile_settings v
where v.key = 'fixture' AND (v.__status & (2|4)) = 0

-- fixture postgresql-7941eeb2000e8f4799bd
SELECT 
  v.fno_warehouse_id as tf_warehouse_id
FROM __hss_anoapi_msdfo_warehouse_mappings v
where v.promo_standards_fob_id = @fob_id and v.__status & (2|4) = 0

-- fixture postgresql-7c868032aa1a1c3d3181
select 
  s.__id                                 as __from_id,
  t.__id,
  t.fno_shipment_method                  as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t 
  on lower(t.promo_standards_shipment_carrier) = lower(s.shipment_carrier) and lower(t.promo_standards_shipment_service) = lower(s.shipment_service)
where t.__status & (2|4) = 0

-- fixture postgresql-858856288a6b20d06ddd
select 
  s.__id                                        as __from_id,
  t.__id,
  t.customer_account                            as __destination_id
from "__hss_promostandard_order_customers" s
left join "__hss_msdfo_customers" t on t.customer_account = s.trading_partner_account_number

-- fixture postgresql-8b2a89a360a1ee97accb
select 
  s.__id                  as __from_id,
  t.__id,
  t.fno_warehouse_id      as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.promo_standards_fob_id = s.fob_id
where t.__status & (2|4) = 0

-- fixture postgresql-a051dfe2aafcf805429e
select 
  s.__id                    as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__destination_id = s.message_id

-- fixture postgresql-a3662cad10f4dfe0cd77
SELECT 
  COALESCE(sum(v.line_item_quantity_value::numeric), 0) AS total_quantities
FROM **FixtureVariable1** v
WHERE v.order_number = @order_number

-- fixture postgresql-b26faf1222be16390afe
SELECT 
  v.customer_account      as tf_reference_customer_account
FROM **FixtureVariable1** v
where v.customer_account = @trading_partner_account_number

-- fixture postgresql-06e1a8220d8e37395143
select to_char(to_timestamp(c.cust28_modified_date_time,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from "__hss_msdfo_customers" c
order by c.cust28_modified_date_time desc
limit 1;

-- fixture postgresql-b6defba8d8a64065955d
select 
  s.__id          as __from_id,
  b.__id,
  b.barcode       as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**"  l on s.order_number = l.order_number and l.__status & (2|4) = 0
left join "**FixtureVariable3**" b on l.line_item_product_id = b.barcode

-- fixture postgresql-badaa115c0be6122e6dc
SELECT  
  value            as tf_trello_card_id
FROM "__hss_profile_settings" 
WHERE __status & (2|4) = 0 AND key = 'fixture'

-- fixture postgresql-c102869e606358725db1
SELECT 
  v.fno_shipment_method                   AS tf_shipment_method
FROM "**FixtureVariable1**" o 
LEFT JOIN "**FixtureVariable2**" v 
  ON lower(v.promo_standards_shipment_carrier)  = lower(o.shipment_carrier)
    AND lower(v.promo_standards_shipment_service)  = lower(o.shipment_service)
    AND v.promo_standards_has_third_party_account::boolean =                       -- fixture
          (trim(coalesce(o.third_party_account_number, '')) <> '')
    AND v.promo_standards_has_third_party_address::boolean =                       -- fixture
      (
        trim(coalesce(o.third_party_country, ''))        <> '' OR
        trim(coalesce(o.third_party_postal_code, ''))    <> '' OR
        trim(coalesce(o.third_party_city, ''))           <> '' OR
        trim(coalesce(o.third_party_address2, ''))       <> '' OR
        trim(coalesce(o.third_party_address1, ''))       <> ''
      )
    AND v.__status & (2|4) = 0 
WHERE o.__id  = @__id

-- fixture postgresql-c2092a4971bc16183fd3
SELECT 
  v.fno_shipment_method                   AS tf_shipment_method
FROM "__hss_anoapi_msdfo_orders" o 
LEFT JOIN "__hss_promo_msdfo_shipment_methods_mapping_v2" v 
  ON lower(v.promo_standards_shipment_carrier)  = lower(o.shipment_carrier)
    AND lower(v.promo_standards_shipment_service)  = lower(o.shipment_service)
    AND v.promo_standards_has_third_party_account::boolean =                       -- fixture
          (trim(coalesce(o.third_party_account_number, '')) <> '')
    AND v.promo_standards_has_third_party_address::boolean =                       -- fixture
      (
        trim(coalesce(o.third_party_country, ''))        <> '' OR
        trim(coalesce(o.third_party_postal_code, ''))    <> '' OR
        trim(coalesce(o.third_party_city, ''))           <> '' OR
        trim(coalesce(o.third_party_address2, ''))       <> '' OR
        trim(coalesce(o.third_party_address1, ''))       <> ''
      )
    AND v.__status & (2|4) = 0 
WHERE o.__id  = @__id

-- fixture postgresql-cd60717e71ee5de82ea4
select 
  s.__id                                        as __from_id,
  t.__id,
  t.customer_account                            as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.customer_account = s.trading_partner_account_number

-- fixture postgresql-d19a5b157f1f09e31a10
SELECT 
  v.value as tf_order_category
FROM **FixtureVariable1** v
where v.key = 'fixture' AND (v.__status & (2|4)) = 0

-- fixture postgresql-d43c0f6808a03ed78233
SELECT
  '' AS row_weight,
  to_char(v.line_item_total::numeric, 'fixture') AS total_line,
  v.line_item_quantity_value AS ordered_quantity,
  to_char(v.line_item_unit_price::numeric, 'fixture') AS unit_price,
  v.line_item_product_id     AS sku
FROM "**FixtureVariable1**" v
WHERE v.order_number = @order_number
  AND v.__status & (2|4) = 0
ORDER BY v.line_item_line_number ASC

-- fixture postgresql-19f1698c50de45f9c738
SELECT 
  c.cust28_web_cust_id              as tf_customer_id,
  c.primary_contact_email        as tf_customer_email,
  c.organization_name            as tf_customer_name,
  c.address_street               as tf_default_address_address1,
  ''                             as tf_default_address_address2,
  ''                             as tf_default_address_first_name,
  c.address_description          as tf_default_address_last_name,
  c.address_city                 as tf_default_address_city,
  c.address_zip_code             as tf_default_address_zip,
  c.address_country_region_id    as tf_default_address_country_code,
  ''                             as tf_default_address_company,
  c.primary_contact_phone        as tf_default_address_phone,
  c.primary_contact_email        as tf_default_address_email,
  c.address_state                as tf_default_address_state_code
FROM "**FixtureVariable1**" c
WHERE c.customer_account = @trading_partner_account_number

-- fixture postgresql-dbf41f166a3a7861496d
SELECT 
  key, 
  value 
FROM "__hss_profile_settings" 
WHERE __status & (2|4) = 0

-- fixture postgresql-eb01454585c0a282c329
select 
  s.__id                    as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_order_error_notifications" s
left join "__hss_anoapi_msdfo_orders" t on t.__destination_id = s.message_id

-- fixture postgresql-f09e627253e37373a4ec
SELECT
  '' AS row_weight,
  to_char(v.line_item_total::numeric, 'fixture') AS total_line,
  v.line_item_quantity_value AS ordered_quantity,
  to_char(v.line_item_unit_price::numeric, 'fixture') AS unit_price,
  v.line_item_product_id     AS sku
FROM "__hss_anoapi_order_items" v
WHERE v.order_number = @order_number
  AND v.__status & (2|4) = 0
ORDER BY v.line_item_line_number ASC

-- fixture postgresql-f1c9e9a91166ecf39942
SELECT 
  key, 
  value 
FROM "**FixtureVariable1**" 
WHERE __status & (2|4) = 0

-- fixture postgresql-f584741eb257570a5c56
SELECT 
  v.fno_payment_method as tf_payment_method
FROM "**FixtureVariable1**" v
WHERE v.promostandards_account_number = @trading_partner_account_number AND (v.__status & (2|4)) = 0

-- fixture postgresql-fa66e0dd8c9c6d17b881
SELECT 
  v.fno_payment_method as tf_payment_method
FROM "__hss_payment_methods_mapping_by_account_numbers" v
WHERE v.promostandards_account_number = @trading_partner_account_number AND (v.__status & (2|4)) = 0

