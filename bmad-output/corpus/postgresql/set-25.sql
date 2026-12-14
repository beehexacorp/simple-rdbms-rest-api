-- fixture postgresql-0053a08c50882c7e5bbe
SELECT 
  SUM((l.line_item_quantity::numeric) * (l.line_item_price::numeric)) AS tf_total_price_ordered
FROM **FixtureVariable1** o
JOIN "**FixtureVariable2**" l ON o.order_id = l.order_id
WHERE o.order_id = @order_id

-- fixture postgresql-02cab69425cfe8483461
SELECT 
  v.param,
  v.value
FROM "__hss__azure_blob_storage_parameters" v

-- fixture postgresql-02e6432d11f0a167bc2d
select 
	total_quantity::varchar as fno_total_quantity, 
	sv.sku,
	sv.available::varchar   as shopify_available,
	case when s."__destination_id" is null then 'fixture' 
		when s.__destination_id = '{}' then 'fixture'
		else 'fixture' end as sync_status,
	hwm.shopify_warehouse_code as warehouse,
	case when (s.__status & 2) = 0 then 'fixture' else 'fixture' end as removed_from_fno
from  __hss_spf_inventory_levels sv
left join "__hss_warehouses_mapping" hwm on sv.location_legacy_resource_id  = hwm.shopify_warehouse_id  
left join (select 
	coalesce(sum(t.quantity::numeric), 0) as total_quantity,
	t.__destination_id,
	t.invent_location_id,
	t.__status,
	t.product_color_variant_id
	from __hss_msfo_stock_level t
	join "**FixtureVariable1**" ad on ad.fno_avail_value = t.avail_date and (ad.__status & (2|4)) = 0
	where (t.__status & 2) = 0
	group by t.invent_location_id, t.__destination_id, t.__status, t.product_color_variant_id
	) s 
	on s.product_color_variant_id = sv.sku 
	and hwm.fno_warehouse_id = s.invent_location_id
where sv.available::numeric != s.total_quantity::numeric

-- fixture postgresql-05701e977a9fddc59fa6
SELECT m.order_id, m.order_name
FROM "**FixtureVariable1**" s
LEFT JOIN  __hss_order_number_mapping m on s.order_id = m.order_id and m.allowed_sync = '1'
WHERE s.order_name = @order_name

-- fixture postgresql-066b6d9db9e80b3f0e8e
select
  c.company_id,
  c.company_email,
  c.company_name,
  c.line_disc,
  c.message_id
from __hss_hexasync_catalog_assignment_not_synced_notification n  
left join **FixtureVariable1** c on n.company_id = c.company_id
where n.__id = @__id

-- fixture postgresql-068c17ad336d390c1578
SELECT 
     v.__id                as __from_id,
     t.__id,
     t.order_id            as __destination_id
   FROM "__hss_anoapi_spf_cyber_source_request_ids" v
   LEFT JOIN "__hss_shopify_sales_order_payment" t ON v.order_number = t.trans_id

-- fixture postgresql-07bfaf2e1864bc0cd75b
select to_char(to_timestamp(c.updated_at_header,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from __hss_dynamicsfno_invoice c
order by c.updated_at_header desc
limit 1;

-- fixture postgresql-07c4a1c61c653d48802e
select 
	fno_cus.customer_account
from "__hss_shopify_company_to_fno_customer_v2" spf_cus
left join "__hss_msdynamicsfo_customers_header" fno_cus  on 
  lower(spf_cus.customer_email) = lower(fno_cus.primary_contact_email)
  or right(regexp_replace(spf_cus.phone_billing, '{}', '', 'fixture'),10) = right(regexp_replace(fno_cus.primary_contact_phone, '{}', '', 'fixture'),10)
  or lower(spf_cus.company_name) = lower(fno_cus.organization_name)
where spf_cus.__id = @__id::uuid and fno_cus.__status & (2|4) = 0
order by fno_cus.created_at asc
limit 1

-- fixture postgresql-07e97c74ddf1097e3225
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from  "__hss_spf_inventory_levels" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-0842ff8bb7cb36f76886
select il.__id as id
from "__hss_spf_inventory_levels" il
where UPPER(il.sku) = @product_color_variant_id
  and il.location_legacy_resource_id = @shopify_location_id
limit 1

-- fixture postgresql-0895c59ba1c62bd545ab
SELECT * 
FROM ( select ROW_NUMBER() OVER (ORDER BY o.line_item_id) AS product_number, 
  *
  from (
SELECT distinct on (li.order_id, li.line_item_id) li.order_id, li.line_item_sku,
    COALESCE(rp.style, ps.style) AS style,  
    COALESCE(rp.style_quantity, ps.quantity) AS quantity,  
    COALESCE(rp.item_bar_code, ps.item_bar_code) AS item_bar_code,
    m.fno_warehouse_id,
    ROUND((li.line_item_grams::numeric * li.line_item_quantity::numeric), 2) AS row_weight,
    cast((li.line_item_quantity::numeric) * (li.line_item_price::numeric) as varchar) AS total_line,
    li.line_item_variant_id,
    li.line_item_quantity, 
    case when li.line_item_price::numeric = 0 then '1'
    	else TO_CHAR(li.line_item_price::numeric, 'fixture') end AS line_item_price, 
    li.line_item_id
FROM "**FixtureVariable1**" s
left join __hss_shopify_sales_order_lines li on s.order_id = li.order_id
left join __hss_warehouses_mapping m on coalesce(nullif(li.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
left join (
    SELECT 
        pp.sku, pp.color, pp.style, pp.item_bar_code, pp.style_quantity, pp.priority, pp.fno_warehouse_id,
        ROW_NUMBER() OVER (PARTITION BY pp.sku, pp.fno_warehouse_id ORDER BY pp.priority) AS row_num
        from (
          SELECT 
              ps_style.sku, ps_style.color, ps_style.style, ps_style.item_bar_code, ps_style.quantity AS style_quantity, ps_style.priority, m.fno_warehouse_id, li.line_item_quantity, v.product_color_variant_id, v.quantity
          FROM "**FixtureVariable1**" s
          left join __hss_shopify_sales_order_lines li on s.order_id = li.order_id
          left join __hss_warehouses_mapping m on coalesce(nullif(li.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
          JOIN  __hss_dynamicsfno_product_style_priority ps_style ON ps_style.sku = li.line_item_sku
          left join __hss_msfo_stock_level v on ps_style.sku = v.product_color_variant_id
            and v.invent_location_id = ps_style.invent_location_id and v.invent_location_id = m.fno_warehouse_id
            and ps_style.item_bar_code = v.item_bar_code
          join "**FixtureVariable2**" ad on ad.fno_avail_value = v.avail_date and (ad.__status & (2|4)) = 0
          WHERE s.order_id = @order_id and v.invent_location_id = m.fno_warehouse_id and 
              v.quantity::numeric >= li.line_item_quantity::numeric ) pp
      ) rp ON li.line_item_sku = rp.sku and rp.fno_warehouse_id = m.fno_warehouse_id and rp.row_num = 1 and rp.sku is not null
left join __hss_msfo_stock_level ps on li.line_item_sku = ps.product_color_variant_id AND m.fno_warehouse_id = ps.invent_location_id
WHERE  s.order_id = @order_id
ORDER BY li.order_id, li.line_item_id
) AS o ) as e
WHERE e.product_number = '1'

-- fixture postgresql-0903c85ac7edbdf3abef
SELECT
  il.__id AS __from_id,
  il.__id AS __id,
  CASE
    WHEN COALESCE(NULLIF(il.available, ''), '1')::numeric <> 0
     AND NOT EXISTS (
       SELECT 1
       FROM "**FixtureVariable1**" o
       JOIN "**FixtureVariable2**" m
         ON m.fno_inventory_warehouse_id = o.invent_location_id
       WHERE o.product_color_variant_id = UPPER(il.sku)
         AND m.shopify_warehouse_id = il.location_legacy_resource_id
         AND (o.__status & 2) = 0
     )
    THEN il.__id
    ELSE NULL
  END AS __destination_id
FROM "**FixtureVariable3**" il

-- fixture postgresql-09670c229c6bd78333bf
select to_char(to_timestamp(p.updated_at,'fixture'), 'fixture') as updated_at
from __hss_shopify_variant_future_stock p
order by p.updated_at desc
limit 1;

-- fixture postgresql-09b087d4a90181c5e7a7
-- fixture
-- fixture
-- fixture
-- fixture
SELECT
    s.order_name,
    COALESCE((
        SELECT STRING_AGG(
                   DISTINCT 'fixture' || COALESCE(u.warehouse_code, 'fixture') || 'fixture',
                   E'fixture'
               )
        FROM (
            SELECT DISTINCT COALESCE(NULLIF(l.line_item_origin_location_id, ''), s.location) AS warehouse_code
            FROM __hss_shopify_sales_order_lines l
            WHERE l.order_id = s.order_id
        ) u
        WHERE NOT EXISTS (
            SELECT 1
            FROM __hss_warehouses_mapping wm
            WHERE wm.shopify_warehouse_code = u.warehouse_code
        )
    ), '') AS error_message_missing_location_mapping
FROM __hss_shopify_sales_orders s
where s.__id = @hss_id::uuid;

-- fixture postgresql-0a330bb8fa4c1f5d4fd4
select 
  g.__destination_id as synced_catalog_id,
  p.line_disc_group as fno_group_code,
  p.final_price as fno_price,
  CONCAT (p.item_id, '_', p.size, '_', p.color) fno_sku,
  c.title as shopify_catalog_name,
  c.id as shopify_catalog_id,
  cp.variant_price as shopify_price,
  cp.sku as shopify_sku,
  case 
    when g.__destination_id = c.id then 'fixture' else 'fixture' 
  end as catalog_sync_status,
  case 
    when CAST(p.final_price AS FLOAT) = CAST(cp.variant_price AS FLOAT) then 'fixture' else 'fixture' 
  end as variant_price_compare
from __hss_msdynamicsfo_product_color_variant_price p
left join **FixtureVariable1** g on p.line_disc_group = g.group_code
left join __hss_shopify_catalogs c on c.id = g.__destination_id
left join __hss_shopify_catalogs_price_list cp on c.price_list_id = cp.price_list_id and CONCAT (p.item_id, '_', p.size, '_', p.color) = cp.sku
where p.__status = 0

-- fixture postgresql-0a3dc237b191af2c7605
select to_char(to_timestamp(c.created_at,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from "**FixtureVariable1**" c
order by c.created_at desc
limit 1;

-- fixture postgresql-0ba6dd6fdcad88ee14d1
select 
  c.company_id
from __hss_msdynamicsfo_customers_header m
left join "**FixtureVariable1**" c on m.primary_contact_email = c.customer_email
where m.__id = @__id

-- fixture postgresql-0d27bbe5a671ddd242fd
select 
	fno_cus.customer_account
from "**FixtureVariable1**" spf_cus
left join "**FixtureVariable2**" fno_cus  on 
  lower(spf_cus.customer_email) = lower(fno_cus.primary_contact_email)
  or right(regexp_replace(spf_cus.phone_billing, '{}', '', 'fixture'),10) = right(regexp_replace(fno_cus.primary_contact_phone, '{}', '', 'fixture'),10)
  or lower(spf_cus.company_name) = lower(fno_cus.organization_name)
where spf_cus.__id = @__id::uuid and fno_cus.__status & (2|4) = 0
order by fno_cus.created_at asc
limit 1

-- fixture postgresql-0d9e32023fb128770f19
SELECT
  CASE
    WHEN (l.line_item_price::NUMERIC - p.final_price::NUMERIC) = 0 THEN 'fixture'
    ELSE 'fixture'
  END as status,
  s.order_id,
  l.line_item_price,
  p.final_price,
  l.line_item_sku,
  sc.company_id,
  c.catalog_id_assigned,
  d.group_code
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id
LEFT JOIN __hss_msdynamicsfo_products_color_variant v ON l.line_item_sku = v.product_master_variant_id
LEFT JOIN "__hss_shopify_sales_order_company" sc ON s.order_id = sc.order_id
LEFT JOIN "__hss_shopify_companies_v2" c on sc.company_id = c.company_id AND c.catalog_id_assigned is not null
LEFT JOIN __hss_msdynamicsfo_line_discount_customer_groups d on c.catalog_id_assigned = d.__destination_id
LEFT JOIN __hss_msdynamicsfo_product_color_variant_price p 
    on (d.group_code = p.line_disc_group OR (d.group_code = 'fixture' AND p.price_group = 'fixture'))
    AND v.product_variant_id = p.variant_color_id AND v.product_size_id = p.size
WHERE s.created_at::timestamptz > '2000-01-01'::timestamptz AND (l.line_item_price::NUMERIC - p.final_price::NUMERIC) <> 0

-- fixture postgresql-0e4cf25b94b53e3e55a0
SELECT 
  v.value          as enable_segment
FROM "__hss_pgdb_profile_settings" v
WHERE v.key = 'fixture'
AND (v.__status & (2|4)) = 0

-- fixture postgresql-100f9cfa0d477dfcbf3e
SELECT 
  case when (c.__is_valid = true or c.__destination_id is not null) then 'fixture' else 'fixture' end as valid,
 	c.created_at,
  c.updated_at,
  c.company_id                as shopify_company_id,
 	c.company_name 		          as shopify_company_name,
 	c.external_id               as shopify_external_id,
 	c.customer_email            as shopify_customer_email,
 	c.catalog_id_assigned       as shopify_catalog_id,
 	c.catalog_title_assigned    as shopify_catalog_title,
 	c.main_contact_factor_code  as shopify_main_contact_factor_code,
 	d.message_id                as d365_message_id,
 	d.company_name              as d365_company_name,
 	d.company_email             as d365_company_email,
 	d.company_id                as d365_company_id,
 	d.line_disc                 as d365_line_disc,
 	d.factor_code               as d365_factor_code,
 	m.d365_account_num          as d365_account_num,
 	CASE WHEN d.__destination_id is null THEN 'fixture' else
    CASE WHEN d.__destination_id = '{}' THEN 'fixture' else
      'fixture' END END                                                as sync_status,
  CASE WHEN g.group_code = d.line_disc THEN 'fixture' else 'fixture' END as catalog_compare,   
  CASE WHEN c.main_contact_factor_code = d.factor_code THEN 'fixture' else 'fixture' END as factor_code_compare,
  CASE WHEN c.external_id = m.d365_account_num THEN 'fixture' else 'fixture' END as d365_account_num_compare
 FROM "**FixtureVariable1**" c
 LEFT JOIN **FixtureVariable2** d ON c.customer_email = d.company_email AND d.line_disc is not null AND c.catalog_title_assigned = d.__destination_id
 LEFT JOIN __hss_msdynamicsfo_companies m ON c.__destination_id = m.message_id
 LEFT JOIN **FixtureVariable3** g ON d.line_disc = g.group_code AND c.catalog_id_assigned = g.__destination_id

-- fixture postgresql-11749a3a59b9ae5333af
SELECT 
  v.param,
  v.value
FROM "**FixtureVariable1**" v

-- fixture postgresql-1232ce2c85624fd3a58a
SELECT 
    product_number AS product_number,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS age_group,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS binding,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS brand,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS category,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS collar,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS fabric_content,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS fabric_platform,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS fit,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS gender,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS product_description,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS product_title,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS size_range,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS sleeve,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS thickness,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS thread_weight,
    MAX(CASE WHEN attribute_name = 'fixture' THEN text_value END) AS web_gender
FROM 
    __hss_msdynamicsfo_products_attributes
GROUP BY 
    product_number;

-- fixture postgresql-13ce22bc37286414d493
select
  n.variant_id,
  p.line_disc_group,
  v.__destination_id as variant_des_id
from __hss_catalog_price_not_synced_notification n
left join __hss_msdynamicsfo_product_color_variant_price p on n.variant_id = p.variant_id
left join __hss_msdynamicsfo_products_color_variant v on p.variant_color_id = v.product_variant_id AND p.size = v.product_size_id
where n.__id = @__id

-- fixture postgresql-147fad188c7d9e29b7c7
update __hss_msdynamicsfo_products_color_variant
set __status = 1
where product_variant_id = @variant_color_id and product_size_id = @size
returning product_master_variant_id;

-- fixture postgresql-15f5828a00d6c79686b4
select to_char(to_timestamp(c.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_msdynamicsfo_companies c
order by c.updated_at desc
limit 1;

-- fixture postgresql-17c71c855ebaa69ae8ab
SELECT  
  value            as tf_trello_card_id
FROM "__hss_pgdb_profile_settings" 
WHERE __status & (2|4) = 0 AND key = 'fixture'

-- fixture postgresql-1859e842d8d225d49ecb
select cast(count (*) as varchar) as c
from (
select 
  __destination_id, order_name
from __hss_shopify_sales_order_lines 
where order_name = @order_name and __destination_id is distinct from '' and __destination_id is distinct from '{}'
) as l group by l.order_name

-- fixture postgresql-19096edf8dc236f6e4ce
select 
  sum(t.quantity::numeric)  as total_quantity
from  __hss_msfo_stock_level t
join "**FixtureVariable1**" ad on ad.fno_avail_value = t.avail_date and (ad.__status & (2|4)) = 0
where t.product_color_variant_stock_id  = @product_color_variant_stock_id
and (t."__status" & 2) = 0

-- fixture postgresql-1c3440ad3c6b0e83b43d
SELECT
  s.__id AS hss_id,
  s.company_id,
  s.company_name,
  s.customer_email,
  s.customer_tag,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.company_name, '') || 'fixture',
    'fixture' || COALESCE(s.customer_name, '') || 'fixture',
    'fixture' || COALESCE(s.customer_id, '') || 'fixture',
    'fixture' || COALESCE(s.customer_email, '') || 'fixture',
    'fixture' || COALESCE(s.main_contact_id, '') || 'fixture',
    'fixture' || COALESCE(s.external_id, '') || 'fixture',
    'fixture' || COALESCE(s.catalog_id_assigned, '') || 'fixture',
    'fixture' || COALESCE(s.catalog_title_assigned, '') || 'fixture'
    'fixture' || COALESCE(s.customer_tag, '') || 'fixture'
  ], E'fixture') AS company_details
FROM "**FixtureVariable1**" s
WHERE
  (
    s.__destination_id IS NULL
    OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
    OR s.__is_valid = FALSE
  )
  AND s.__status & 2 = 0
  AND s.__status & 4 = 0
  AND s.__created_at > @created_at::int8
  AND s.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (1800 * 1000))
  AND s.created_at::timestamptz >= '2000-01-01'
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-1f2c57264bd974d3f791
select 
  c.customer_id as target_customer_id
from __hss_msdynamicsfo_update_customer_tags m
left join "__hss_shopify_companies_v2" c on m.company_email = c.customer_email
where m.__id = @__id

-- fixture postgresql-1f750bf590ed48b25e73
SELECT s.id, s.status, s.title
FROM __hss_sp_products_v1 s
LEFT JOIN "__hss_msdynamicsfo_products_color" f on f.__destination_id = s.id 
WHERE f.__destination_id IS NULL AND s.status = 'fixture';

-- fixture postgresql-1fd62bff79403d82b740
SELECT
  s.__id as __from_id,
  s.__id,
  case 
    when (s.payment_gateway_names is null and s.payment_terms_name in ('fixture', 'fixture')) 
      then 'fixture'
    when (s.payment_gateway_names is null and s.total_price::numeric = 0)
      then 'fixture'
  	    else ss.fno_shipment_code
  end as __destination_id,
  s.order_id
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_payment p on s.order_id = p.order_id AND p.status != 'fixture'
LEFT JOIN __hss_shipment_method_mapping ss ON p.gateway = ss.shopify_shipment_id

-- fixture postgresql-23421506f05992ee17e4
SELECT 
    c.phone                       AS customer_phone,
    c.default_address_phone       AS customer_default_address_phone
FROM __hss_shopify_customer c
WHERE c.customer_id = REPLACE(@customer_id, 'fixture', '') AND c.__status & (2|4) = 0

-- fixture postgresql-2379b8e95098a71e6f5c
SELECT 
  c.__id                  as __from_id,
  cp.__id,
  cp.company_id           as __destination_id
FROM "**FixtureVariable1**" c
LEFT JOIN "**FixtureVariable2**" cp 
  ON c.customer_id = REPLACE(cp.customer_id, 'fixture', '') 
WHERE cp.__status & (2|4) = 0
AND cp.__is_valid = TRUE

-- fixture postgresql-24a1e133491e2e75e542
select
  n.request_id,
  v.order_id
from __hss_hexasync_card_token_not_synced_notification n
left join __hss_cybersource_token p on n.request_id = p.request_id
left join __hss_shopify_sales_order_payment v on p.request_id = v.trans_id
where n.__id = @__id

-- fixture postgresql-24dfd35855aa9de92f6e
SELECT * 
FROM ( select ROW_NUMBER() OVER (ORDER BY o.line_item_id) AS product_number, 
  *
  from (
SELECT distinct on (li.order_id, li.line_item_id) li.order_id, li.line_item_sku,
    COALESCE(rp.style, ps.style) AS style,  
    COALESCE(rp.style_quantity, ps.quantity) AS quantity,  
    COALESCE(rp.item_bar_code, ps.item_bar_code) AS item_bar_code,
    m.fno_warehouse_id,
    ROUND((li.line_item_grams::numeric * li.line_item_quantity::numeric), 2) AS row_weight,
    cast((li.line_item_quantity::numeric) * (li.line_item_price::numeric) as varchar) AS total_line,
    li.line_item_variant_id, 
    li.line_item_quantity, 
    case when li.line_item_price::numeric = 0 then '1'
    	else TO_CHAR(li.line_item_price::numeric, 'fixture') end AS line_item_price, 
    li.line_item_id
FROM "**FixtureVariable1**" s
left join __hss_shopify_sales_order_lines li on s.order_id = li.order_id
left join __hss_warehouses_mapping m on coalesce(nullif(li.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
left join (
    SELECT 
        pp.sku, pp.color, pp.style, pp.item_bar_code, pp.style_quantity, pp.priority, pp.fno_warehouse_id,
        ROW_NUMBER() OVER (PARTITION BY pp.sku, pp.fno_warehouse_id ORDER BY pp.priority) AS row_num
        from (
          SELECT 
              ps_style.sku, ps_style.color, ps_style.style, ps_style.item_bar_code, ps_style.quantity AS style_quantity, ps_style.priority, m.fno_warehouse_id, li.line_item_quantity, v.product_color_variant_id, v.quantity
          FROM "**FixtureVariable1**" s
          left join __hss_shopify_sales_order_lines li on s.order_id = li.order_id
          left join __hss_warehouses_mapping m on coalesce(nullif(li.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
          JOIN  __hss_dynamicsfno_product_style_priority ps_style ON ps_style.sku = li.line_item_sku
          left join __hss_msfo_stock_level v on ps_style.sku = v.product_color_variant_id
            and v.invent_location_id = ps_style.invent_location_id and v.invent_location_id = m.fno_warehouse_id
            and ps_style.item_bar_code = v.item_bar_code
          join "**FixtureVariable2**" ad on ad.fno_avail_value = v.avail_date and (ad.__status & (2|4)) = 0
          WHERE s.order_id = @order_id and v.invent_location_id = m.fno_warehouse_id and 
              v.quantity::numeric >= li.line_item_quantity::numeric ) pp
      ) rp ON li.line_item_sku = rp.sku and rp.fno_warehouse_id = m.fno_warehouse_id and rp.row_num = 1 and rp.sku is not null
left join __hss_msfo_stock_level ps on li.line_item_sku = ps.product_color_variant_id AND m.fno_warehouse_id = ps.invent_location_id
WHERE  s.order_id = @order_id 
ORDER BY li.order_id, li.line_item_id
) AS o ) as e

-- fixture postgresql-26b95d6fd695a9a067be
SELECT
  s.__id AS hss_id,
  s.request_id,
  s.token_id,
  s.order_number,
  s.__pushed_notes AS pushed_notes
FROM __hss_cybersource_token s
WHERE
  (
    s.__destination_id IS NULL
    OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
    OR s.__is_valid = FALSE
  )
  AND s.__status & 2 = 0
  AND s.__status & 4 = 0
  AND s.__created_at > @created_at::int8
  AND s.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (1800 * 1000))
  AND to_timestamp(s.__created_at / 1000)::date >= DATE '2000-01-01'
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-28b54121b9514c584a89
SELECT 
    SUM(l.line_item_quantity::numeric) AS total_qty
FROM "**FixtureVariable1**" s 
LEFT JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id 
WHERE s.order_id = @order_id

-- fixture postgresql-2ae27ddefdb82a648dcc
select to_char(to_timestamp(c.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from "__hss_shopify_company_to_fno_customer_v2" c
order by c.updated_at desc
limit 1;

-- fixture postgresql-2b894e19064344829c3a
SELECT   
  product_master_number,
  product_variant_id,
  __destination_id as product_id,
  product_name,
  product_color_id
FROM 
  __hss_msdynamicsfo_products_color
WHERE __destination_id is not null

-- fixture postgresql-2c4875aa389cdb2289d4
SELECT 
    t.order_id as shopify_order_id
  FROM "**FixtureVariable1**" v
  LEFT JOIN "**FixtureVariable2**" t ON v.order_number = t.trans_id
  where v.__id = @__id

-- fixture postgresql-2e251dc13fff0cea3682
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_shopify_customer p
order by p.updated_at desc
limit 1;

-- fixture postgresql-2fad56d3141af60cf9fa
SELECT 
  g.__destination_id, c.line_discount_code
FROM __hss_msdynamicsfo_customers c
LEFT JOIN __hss_msdynamicsfo_line_discount_customer_groups g ON c.line_discount_code = g.group_code
WHERE c.line_discount_code = @line_discount_code

-- fixture postgresql-2fb5e6f83cc4ea1d3eb7
SELECT  
  ac.__id AS hss_id,
  ac.company_id,
  ac.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(ac.company_id, '') || 'fixture',
    'fixture' || COALESCE(ac.company_email, '') || 'fixture',
    'fixture' || COALESCE(ac.company_name, '') || 'fixture',
    'fixture' || COALESCE(ac.line_disc, '') || 'fixture',
    'fixture' || COALESCE(ac.message_id, '') || 'fixture'
  ], E'fixture') AS company_details
FROM **FixtureVariable1** ac
WHERE 
  (
    ac.__destination_id IS NULL
    OR (ac.__destination_id != '{}' AND ac.__destination_id != 'fixture' AND ac.__status & 1 > 0)
    OR ac.__is_valid = FALSE
  )
  AND ac.__status & 2 = 0
  AND ac.__status & 4 = 0
  AND ac.__created_at > @created_at::int8
  AND ac.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (1800 * 1000))
  AND ac.created_at::timestamptz >= '2000-01-01'
ORDER BY ac.__created_at ASC
LIMIT 100;

-- fixture postgresql-2fe17606beaa917985d7
select shopify_warehouse_id
from __hss_warehouses_mapping
where 
  fno_warehouse_id = @location_id
  and allowed_sync = '1'
limit 1;

-- fixture postgresql-3039e6cf018f7b927075
SELECT gateway_name
FROM "**FixtureVariable1**"
where __status = 0

-- fixture postgresql-30e2a3bc2f05ac6ff07b
SELECT 
  category_name
FROM "__hss_msdfo_mapping_retail_catalog_categories"  WHERE __status = 1

-- fixture postgresql-31eb6ae927597f7c9194
SELECT 
    error_data.order_name,
    STRING_AGG(error_message, E'fixture') AS error_message_missing_shipping_method
FROM (
    -- fixture
    SELECT 
        s.order_name,
        'fixture' || s.order_name || 'fixture' AS error_message
    FROM __hss_shopify_sales_orders s
    LEFT JOIN __hss_shopify_sales_order_addresses a ON s.order_id = a.order_id
    WHERE s.__id = @hss_id::uuid AND a.order_id IS NULL

    UNION ALL

    -- fixture
    SELECT 
        s.order_name,
        'fixture' || s.order_name || 'fixture' AS error_message
    FROM __hss_shopify_sales_orders s
    LEFT JOIN __hss_shopify_sales_order_addresses a ON s.order_id = a.order_id
    LEFT JOIN __hss_shopify_sales_order_shipping_metafield sm 
        ON a.order_id = sm.order_id AND sm.__destination_id IS DISTINCT FROM '{}'
    WHERE s.__id = @hss_id::uuid AND sm.order_id IS NULL

    UNION ALL

    -- fixture
    SELECT 
        s.order_name,
        'fixture' || s.order_name || 'fixture' || a.shipping_method || 'fixture' AS error_message
    FROM __hss_shopify_sales_orders s
    LEFT JOIN __hss_shopify_sales_order_addresses a ON s.order_id = a.order_id
    LEFT JOIN __hss_shipping_method_mapping ss 
        ON a.shipping_method = ss.shopify_method_code
    WHERE s.__id = @hss_id::uuid AND ss.shopify_method_code IS NULL

    UNION ALL

    -- fixture
    SELECT 
        s.order_name,
        'fixture' || s.order_name || 'fixture' || a.shipping_method || 'fixture' AS error_message
    FROM __hss_shopify_sales_orders s
    LEFT JOIN __hss_shopify_sales_order_addresses a ON s.order_id = a.order_id
    LEFT JOIN __hss_shopify_sales_order_shipping_metafield sm 
        ON a.order_id = sm.order_id AND sm.__destination_id IS DISTINCT FROM '{}'
    LEFT JOIN __hss_tp_shipping_method_mapping st 
        ON a.shipping_method = st.shopify_method_code 
        AND (st.thirdparty = sm.carrier OR st.thirdparty = sm.carrier_mycollect)
    WHERE 
        s.__id = @hss_id::uuid 
        AND (a.shipping_method = 'fixture' OR a.shipping_method = 'fixture')
        AND st.shopify_method_code IS NULL
) AS error_data
GROUP BY error_data.order_name;

-- fixture postgresql-33eb88f2d1c60f99532c
SELECT 
    error_data.order_name,
    STRING_AGG(error_message, E'fixture') AS error_message_missing_stock_level
FROM (
    -- fixture
    SELECT 
        s.order_name,
        'fixture' || s.order_name || 'fixture' AS error_message
    FROM __hss_shopify_sales_orders s
    LEFT JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id
    WHERE 
      s.__id = @hss_id::uuid
      and l.order_id IS NULL 
    
    UNION ALL

    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    SELECT
        s.order_name,
        'fixture' || l.line_item_sku || 'fixture' || COALESCE(m.fno_warehouse_id, 'fixture') || 'fixture' AS error_message_missing_stock_level
    FROM __hss_shopify_sales_orders s
    JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id
    LEFT JOIN __hss_warehouses_mapping m
      ON COALESCE(NULLIF(l.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
    LEFT JOIN __hss_msfo_stock_level v ON l.line_item_sku = v.product_color_variant_id
      AND m.fno_warehouse_id = v.invent_location_id
    WHERE
      s.__id = @hss_id::uuid
      and v.product_color_variant_id IS NULL

    UNION ALL

    -- fixture
    SELECT 
        s.order_name,
        'fixture' || l.line_item_sku || 'fixture' AS error_message_missing_stock_level
    FROM __hss_shopify_sales_orders s
    JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id
    LEFT JOIN __hss_warehouses_mapping m
      ON COALESCE(NULLIF(l.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
    JOIN __hss_msfo_stock_level v ON l.line_item_sku = v.product_color_variant_id
      AND m.fno_warehouse_id = v.invent_location_id
    LEFT JOIN __hss_msdynamicsfo_products_color_variant pv ON l.line_item_sku = pv.product_master_variant_id
    WHERE 
      s.__id = @hss_id::uuid
      and pv.product_master_variant_id IS NULL
) AS error_data
GROUP BY order_name;

-- fixture postgresql-34919b1fda915edf6d68
SELECT s.id, s.variant_id, s.variant_sku ,s.status, s.title
 FROM __hss_sp_product_variants_v1 s
 LEFT JOIN __hss_msdynamicsfo_products_color_variant f ON f.__destination_id = s.variant_id 
 WHERE (f.__destination_id IS null or f.__destination_id = '{}' 
   or f.__destination_id = '{}' 
   or f.__destination_id = 'fixture' 
   or f.__destination_id = '{}') 
   and s.status = 'fixture' and s.__status != 3;

-- fixture postgresql-36ca6f7cf38e23590155
select
  o.item_number as tf_fno_item_id,
  o.product_size_id as tf_fno_size,
  o.product_color_id as tf_fno_color,
  o.invent_location_id as tf_fno_warehouse_id
from "__hss_msdfo_spf_inventory_on_hands" o
join "__hss_warehouses_mapping" m
  on m.fno_inventory_warehouse_id = o.invent_location_id
where o.product_color_variant_id = @sku
  and m.shopify_warehouse_id = @location_legacy_resource_id
  and m.allowed_sync = '1'
limit 1

-- fixture postgresql-39f0f00607d3457d0af1
SELECT m.order_id, m.order_name
FROM "__hss_shopify_sales_orders" s
LEFT JOIN  __hss_order_number_mapping m on s.order_id = m.order_id and m.allowed_sync = '1'
WHERE s.order_name = @order_name

-- fixture postgresql-3dab410abc612a06043c
select greatest(coalesce(sum(nullif(t.quantity, '')::numeric), 0), 0)
         ::bigint as total_quantity
from "**FixtureVariable1**" t
where t.product_color_variant_id = @product_color_variant_id
  and t.invent_location_id = @invent_location_id
  and (t.__status & 2) = 0

-- fixture postgresql-406e015cd9929d8bda64
(select ad.fno_avail_value from "__hss_reference_avail_date_onhand_mapping" ad where (ad.__status & (2|4)) = 0)

-- fixture postgresql-407a9e7dc838702882b4
SELECT 
  v.value          as enable_sales_tax
FROM "__hss_pgdb_profile_settings" v
WHERE v.key = 'fixture'
AND (v.__status & (2|4)) = 0

-- fixture postgresql-418e8f39ccd8502b9c29
SELECT
  l.__id as __from_id,
  l.__id,
  s.__destination_id,
  s.order_id,
  s.order_number,
  ROW_NUMBER() OVER (ORDER BY l.line_item_id) AS product_number,
  l.line_item_price,
  l.line_item_quantity,
  s.location,
  l.line_item_origin_location_id,
  v.item_bar_code,
  cast((l.line_item_quantity::numeric) * (l.line_item_price::numeric) as varchar) AS total_line
FROM __hss_shopify_sales_order_lines l
LEFT JOIN __hss_shopify_sales_orders s ON l.order_id = s.order_id
LEFT JOIN __hss_warehouses_mapping m
  on coalesce(nullif(l.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
LEFT JOIN __hss_msfo_stock_level v on l.line_item_sku = v.product_color_variant_id
  and m.fno_warehouse_id = v.invent_location_id
LEFT JOIN __hss_msdynamicsfo_products_color_variant pv on l.line_item_sku = pv.product_master_variant_id

-- fixture postgresql-426a85a6d2f05f5e127e
select 
  p.__id as __from_id,
  p.__id,
  p.__destination_id,
  p.product_master_number,
  p.product_color_id,
  c.translated_color_name
from __hss_product_color_update_metafield p
left join __hss_msdynamicsfo_color_group c on p.product_color_id = c.product_color_id

-- fixture postgresql-42d8faceeeab46c6bb4a
select 
	fno_com.message_id
from "**FixtureVariable1**" spf_com
left join __hss_msdynamicsfo_companies fno_com  on 
  lower(spf_com.customer_email) = lower(fno_com.company_email)
  or right(regexp_replace(spf_com.phone_billing, '{}', '', 'fixture'),10) = right(regexp_replace(fno_com.phone, '{}', '', 'fixture'),10)
  or lower(spf_com.company_name) = lower(fno_com.company_name)
where spf_com.__id = @__id::uuid
order by fno_com.created_at asc
limit 1

-- fixture postgresql-43e5c9fc9b5e698ffd07
SELECT 
 COALESCE(
      r.fno_category,
      (
          SELECT v.value
          FROM "__hss_pgdb_profile_settings" v
          WHERE v.key = 'fixture'
            AND (v.__status & (2|4)) = 0
          LIMIT 1
      )
  ) AS tf_order_category
FROM
  "__hss_shopify_sales_order_company" c 
LEFT JOIN "__hss_reference_order_category" r ON c.company_id = r.shopify_company_id AND (r.__status & (2|4)) = 0
WHERE c.order_id = @order_id and (c.__status & (2|4)) = 0

-- fixture postgresql-46d9ae21e06266d83227
select 
  c.company_id
from __hss_msdynamicsfo_update_company_metafield m
left join "__hss_shopify_companies_v2" c on m.company_email = c.customer_email
where m.__id = @__id

-- fixture postgresql-480e2f013a5942432f22
SELECT 
  case when (c.__is_valid = true or c.__destination_id is not null) then 'fixture' else 'fixture' end as valid,
 	c.created_at,
  c.updated_at,
  c.company_id                as shopify_company_id,
 	c.company_name 		          as shopify_company_name,
 	c.external_id               as shopify_external_id,
 	c.customer_email            as shopify_customer_email,
 	c.catalog_id_assigned       as shopify_catalog_id,
 	c.catalog_title_assigned    as shopify_catalog_title,
 	c.main_contact_factor_code  as shopify_main_contact_factor_code,
 	d.message_id                as d365_message_id,
 	d.company_name              as d365_company_name,
 	d.company_email             as d365_company_email,
 	d.company_id                as d365_company_id,
 	d.line_disc                 as d365_line_disc,
 	d.factor_code               as d365_factor_code,
 	m.d365_account_num          as d365_account_num,
 	CASE WHEN d.__destination_id is null THEN 'fixture' else
    CASE WHEN d.__destination_id = '{}' THEN 'fixture' else
      'fixture' END END                                                as sync_status,
  CASE WHEN g.group_code = d.line_disc THEN 'fixture' else 'fixture' END as catalog_compare,   
  CASE WHEN c.main_contact_factor_code = d.factor_code THEN 'fixture' else 'fixture' END as factor_code_compare,
  CASE WHEN c.external_id = m.d365_account_num THEN 'fixture' else 'fixture' END as d365_account_num_compare
 FROM "__hss_shopify_companies_v2" c
 LEFT JOIN __hss_msdynamicsfo_assign_catalog_to_companies d ON c.customer_email = d.company_email AND d.line_disc is not null AND c.catalog_title_assigned = d.__destination_id
 LEFT JOIN __hss_msdynamicsfo_companies m ON c.__destination_id = m.message_id
 LEFT JOIN __hss_msdynamicsfo_line_discount_customer_groups g ON d.line_disc = g.group_code AND c.catalog_id_assigned = g.__destination_id

-- fixture postgresql-48182acde1068ded15d9
select
  case
    when ad.fno_avail_value is not null then 'fixture'
    when @avail_date ~ 'fixture' then 'fixture'
    else 'fixture'
  end as tf_stock_type
from (select 1) x
left join "**FixtureVariable1**" ad
  on ad.fno_avail_value = @avail_date
  and (ad.__status & (2|4)) = 0

-- fixture postgresql-4932e2363c89cb809526
select DISTINCT ON (f.id)
  h.packing_slip_id,
  s.track_number,
  s.total_qty,
  s.order_id,
  s.order_item_id,
  case 
    when (s.qty_split = '1' and s.track_number = 'fixture' and f.status != 'fixture') then f.fulfillable_quantity
    -- fixture
    -- fixture
    when s.qty_split::numeric > f.fulfillable_quantity::numeric then f.fulfillable_quantity
      else s.qty_split
  end as fulfill_qty,
  s.carrier_code,
  l.line_item_variant_id,
  f.fulfillment_order_id,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  MIN(f.fulfillment_order_id) OVER () AS fulfillment_order_id_min,
  MAX(f.fulfillment_order_id) OVER () AS fulfillment_order_id_max,
  f.quantity,
  l.line_item_quantity as s_qty,
  f.variant_id,
  f.id as fulfillment_order_line_items_id,
  l.line_item_price::numeric,
  SUM(s.qty_split::numeric * l.line_item_price::numeric) OVER (PARTITION BY h.packing_slip_id) AS total_order,
  case when s.qty_split = '1' then SUM(f.quantity::numeric * l.line_item_price::numeric) OVER (PARTITION BY h.packing_slip_id)
    else SUM(s.qty_split::numeric * l.line_item_price::numeric) OVER (PARTITION BY h.packing_slip_id)
  end as total_amount
from __hss_dynamicsfno_shipment h
left join __hss_msdynamicsfo_shipment_line_item s on h.packing_slip_id = s.packing_slip_id and h.track_number = s.track_number and s.qty_split is distinct from '1'
left join __hss_shopify_sales_orders ss on s.order_id = ss.order_name
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join __hss_shopify_sales_order_lines l on ss.order_id = l.order_id and (regexp_replace(s.order_item_id, 'fixture', '') = regexp_replace(l.line_item_id, 'fixture', '') or s.order_item_id = l.line_item_variant_id) and l.line_item_fulfillable_quantity is distinct from '1'
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join __hss_shopify_items_fulfillment f on ss.order_id = f.order_id and regexp_replace(l.line_item_id, 'fixture', '') = f.line_item_id and f.__destination_id is distinct from '{}' and f.fulfillable_quantity is distinct from '1'
where h.packing_slip_id = @packing_slip_id and h.track_number = @track_number and s.order_item_id is not null and s.qty_split is distinct from '1' and l.line_item_fulfillable_quantity is distinct from '1' and f.id is not null
ORDER BY f.id

-- fixture postgresql-4c61d7a9de2e2ae116cb
select
  v.__id as __from_id,
  v.__id,
  case
    when min(v.character_count) = 0 then ''
    else s_product_id
  end as __destination_id
from (SELECT h.__id, COALESCE(LENGTH(v.__destination_id), 0) AS character_count, v.product_variant_id, v.product_size_id, 
      c.__destination_id as s_product_id, v.__destination_id as s_variant_id
    FROM __hss_msdynamicsfo_products_header h
    left join __hss_msdynamicsfo_products_color c on h.product_variant_id = c.product_variant_id
    left join __hss_msdynamicsfo_products_color_variant v 
        ON c.product_variant_id = v.product_variant_id
        AND c.__destination_id IS NOT NULL
        AND c.__destination_id IS DISTINCT FROM '{}'
        AND v.__destination_id NOT IN ('{}', '{}', '{}', '{}', '{}', 'fixture')
    ) AS v
group by v.__id, s_product_id

-- fixture postgresql-4d4bc55f2c9bf778a735
select greatest(coalesce(sum(nullif(t.quantity, '')::numeric), 0), 0)
         ::bigint as total_quantity
from "__hss_msdfo_spf_inventory_on_hands" t
where t.product_color_variant_id = @product_color_variant_id
  and t.invent_location_id = @invent_location_id
  and (t.__status & 2) = 0

-- fixture postgresql-4e11a2f1283801a9fdb1
select l.line_item_sku, v.item_bar_code, cast((l.line_item_quantity::numeric) * (l.line_item_price::numeric) as varchar) AS total_line, l.line_item_quantity, l.line_item_price
from __hss_shopify_sales_order_lines l
left join __hss_msfo_stock_level v on l.line_item_sku = v.product_color_variant_id
where l.line_item_id = @line_item_id
limit 1

-- fixture postgresql-4e93cad1fa8b46e4db36
SELECT
  s.__id as __from_id,
  s.__id,
  m.shopify_warehouse_code as __destination_id
from __hss_shopify_sales_orders s
left join __hss_warehouses_mapping m on s.location = m.shopify_warehouse_code

-- fixture postgresql-5158d471efb370a5df78
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__destination_id = s.customer_account

-- fixture postgresql-530c15f9fd6f6acf45f2
select
  s.product_color_variant_id as fno_sku,
  s.avail_date as fno_avail_date,
  s.quantity as fno_quantity,
  s.invent_location_id as fno_loation,
  sf.sku as shopify_sku,
  sf.date as shopify_avail_date,
  sf.quantity as shopify_quantity,
  sf.location as shopify_location,
  case when ((sf.quantity::INTEGER) - sum(s.quantity::INTEGER)) = 0 then 'fixture' 
       when (s.__status = 2 and (sf.quantity is null or sf.quantity = '1')) then 'fixture'
  else 'fixture' 
  end as stock_compare,
  s.__status::varchar as hexasync_status,
  case when (sf.is_should_removed != '1' and s.__status = 2 and (sf.quantity is null or sf.quantity = '1')) then 'fixture' 
      when (sf.is_should_removed is null or sf.is_should_removed != '1') and s.__status = 2 then 'fixture'
      when (sf.is_should_removed != '1' and s.__status = 0 and sf.quantity is not null and sf.quantity = s.quantity) then 'fixture' else 'fixture' end as status
from __hss_msfo_stock_level s
left join __hss_warehouses_mapping m on s.invent_location_id = m.fno_warehouse_id
left join "**FixtureVariable1**" ad on ad.fno_avail_value = s.avail_date and (ad.__status & (2|4)) = 0
left join __hss_shopify_variant_metafield_future_stock_v sf on s.product_color_variant_id = sf.sku and s.avail_date = sf.date and m.warehouse_code = sf.location
where ad.fno_avail_value is null and s.avail_date ~ 'fixture'
group by s.product_color_variant_id, s.avail_date, s.quantity, s.invent_location_id, s.__destination_id, s.__status, sf.is_should_removed, sf.sku, sf.date, sf.quantity, sf.location

-- fixture postgresql-535e8fb48e372e283169
SELECT 
  v.value as default_price_group
FROM "__hss_pgdb_profile_settings" v
where v.__status & (2|4) = 0 and v.key = 'fixture'

-- fixture postgresql-54d0ae01b272e77e1a7d
SELECT 
  t.fno_customer_classification_group
FROM **FixtureVariable1** v
LEFT JOIN "**FixtureVariable2**" t on v.customer_classification_group = t.shopify_customer_classification_group
where t.__status = 0 and v.__id = @__id

-- fixture postgresql-5584b7a2262b64020def
SELECT 
    s.order_name,
    'fixture' || s.order_name || 'fixture' AS error_message_missing_card_token
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_payment g 
    ON s.order_id = g.order_id 
    AND g.__destination_id IS DISTINCT FROM '{}'
LEFT JOIN __hss_shopify_sales_order_shipping_metafield sm 
    ON s.order_id = sm.order_id
WHERE 
    s.__id = @hss_id::uuid
    -- fixture
    AND CASE
        WHEN g.gateway = 'fixture' AND sm.cybersource_token_id IS NOT NULL 
        THEN sm.cybersource_token_id
        WHEN g.gateway in ('fixture', 'fixture')
        THEN s.order_id
        WHEN (s.gateway IS NULL AND s.payment_terms_name IN ('fixture', 'fixture')) 
        THEN s.order_id
    END IS NULL;

-- fixture postgresql-5bb8ce33a2e812b3044c
select 
  p.__id as __from_id,
  p.__id,
  p.__destination_id,
  v.product_color_variant_id,
  p.product_master_variant_id,
  v.item_bar_code,
  v.quantity,
  v.invent_location_id
from __hss_msdynamicsfo_products_color_variant p
left join __hss_msfo_stock_level v on p.product_master_variant_id = v.product_color_variant_id

-- fixture postgresql-5cd0b00ae37640b79848
select 
  t.order_id    as shopify_order_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_name = s.order_id
where s.__id = @__id

-- fixture postgresql-5cf28e759e15fac891aa
SELECT 
  m.fno_release_override_state,
  m.fno_ship_complete
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" m 
  ON v.release_override_state = m.shopify_release_override_state
WHERE v.__id = @__id

-- fixture postgresql-5e01e713beef0eeb278c
select
  n.variant_sku,
  n.location_id,
  v.__destination_id as variant_des_id
from __hss_hexasync_stock_not_synced_notification n
left join __hss_msfo_stock_level p on n.variant_sku = p.product_color_variant_id and n.location_id = p.invent_location_id and n.avail_date = p.avail_date
left join __hss_msdynamicsfo_products_color_variant v on p.product_color_variant_id = v.product_master_variant_id
where n.__id = @__id

-- fixture postgresql-5e783918da00824950b7
SELECT
  l.__id as __from_id,
  l.__id,
  c.__destination_id,
  s.order_id,
  s.order_number,
  c.customer_id,
  c.email,
  c.last_name,
  c.first_name
FROM __hss_shopify_sales_order_lines l 
LEFT JOIN __hss_shopify_sales_orders s ON l.order_id = s.order_id
LEFT JOIN __hss_shopify_customers_v2 c on s.customer_id = c.customer_id

-- fixture postgresql-5e83a34617471525d5e2
select 
	fno_com.message_id
from "__hss_shopify_companies_v2" spf_com
left join __hss_msdynamicsfo_companies fno_com  on 
  lower(spf_com.customer_email) = lower(fno_com.company_email)
  or right(regexp_replace(spf_com.phone_billing, '{}', '', 'fixture'),10) = right(regexp_replace(fno_com.phone, '{}', '', 'fixture'),10)
  or lower(spf_com.company_name) = lower(fno_com.company_name)
where spf_com.__id = @__id::uuid
order by fno_com.created_at asc
limit 1

-- fixture postgresql-5f0ed83ca4c50b4792fb
select 
  g.__destination_id as synced_catalog_id,
  p.line_disc_group as fno_group_code,
  p.final_price as fno_price,
  CONCAT (p.item_id, '_', p.size, '_', p.color) fno_sku,
  c.title as shopify_catalog_name,
  c.id as shopify_catalog_id,
  cp.variant_price as shopify_price,
  cp.sku as shopify_sku,
  case 
    when g.__destination_id = c.id then 'fixture' else 'fixture' 
  end as catalog_sync_status,
  case 
    when CAST(p.final_price AS FLOAT) = CAST(cp.variant_price AS FLOAT) then 'fixture' else 'fixture' 
  end as variant_price_compare
from __hss_msdynamicsfo_product_color_variant_price p
left join __hss_msdynamicsfo_line_discount_customer_groups g on p.line_disc_group = g.group_code
left join __hss_shopify_catalogs c on c.id = g.__destination_id
left join __hss_shopify_catalogs_price_list cp on c.price_list_id = cp.price_list_id and CONCAT (p.item_id, '_', p.size, '_', p.color) = cp.sku
where p.__status = 0

-- fixture postgresql-5f8f292e7638db838398
SELECT
  l.__id as __from_id,
  l.__id,
  ss.fno_shipment_code as __destination_id,
  s.order_id
FROM __hss_shopify_sales_order_lines l  
LEFT JOIN __hss_shopify_sales_orders s ON l.order_id = s.order_id
LEFT JOIN __hss_shipment_method_mapping ss ON s.payment_gateway_names = ss.shopify_shipment_id

-- fixture postgresql-631baa93b2be102bbb74
select 
  case when (p.__status = 2 and p.__pushed_notes = '{}') then 'fixture' else 'fixture' end as is_archived_product
from __hss_msdynamicsfo_products_b2b_ecom as b
left join __hss_msdynamicsfo_products_color as p on b.product_variant_id = p.product_variant_id
where b.product_master_variant_id = @product_master_variant_id

-- fixture postgresql-64c340db20cf5a9e0900
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdynamicsfo_customers_header" s
left join "__hss_shopify_company_to_fno_customer_v2" t on t.__destination_id = s.customer_account

-- fixture postgresql-677b944773120f0427bf
SELECT
  s.__id as __from_id,
  s.__id,
  case when (s.payment_gateway_names is null and (s.payment_terms_name = 'fixture' or s.payment_terms_name = 'fixture')) then 'fixture'
  	else ss.fno_shipment_code
  end as __destination_id,
  s.order_id
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_payment p on s.order_id = p.order_id 
LEFT JOIN __hss_shopify_sales_order_payment_gateway g on s.order_id = g.order_id and p.gateway = g.payment_gateway_names and g.__destination_id is distinct from '{}'
LEFT JOIN __hss_shipment_method_mapping ss ON g.payment_gateway_names = ss.shopify_shipment_id

-- fixture postgresql-67a289b538cd6e110bfb
SELECT 
  v.value as default_price_group
FROM "**FixtureVariable1**" v
where v.__status & (2|4) = 0 and v.key = 'fixture'

-- fixture postgresql-68407d4eaeb7a32d245e
SELECT 
  v.value as default_line_discount_code
FROM "**FixtureVariable1**" v
where v.__status & (2|4) = 0 and v.key = 'fixture'

-- fixture postgresql-687d04bbc165470b459e
SELECT
  s.__id as __from_id,
  s.__id,
  s.order_id, s.payment_gateway_names, p.gateway,
  CASE
    WHEN s.payment_gateway_names = 'fixture' and (p.cc_exp_year is not null 
                                                        and p.cc_exp_month is not null 
                                                        and p.cc_number is not null 
                                                        and p.card_type is not null 
                                                        and p.trans_id is not null) THEN
      s.payment_gateway_names
    WHEN s.payment_gateway_names = 'fixture' THEN
      s.payment_gateway_names
    WHEN s.payment_gateway_names = 'fixture' THEN
      'fixture'
    WHEN (s.payment_gateway_names is null and s.payment_terms_name in ('fixture', 'fixture')) THEN
      s.payment_terms_name
    when (s.payment_gateway_names is null and s.total_price::numeric = 0)
      then 'fixture'
    ELSE
      p.gateway  
  END as __destination_id
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_payment p on s.order_id = p.order_id and p.__destination_id is distinct from '{}' AND p.status != 'fixture'
LEFT JOIN __hss_shopify_sales_order_payment_gateway g on s.order_id = g.order_id 
  and p.gateway = g.payment_gateway_names 
  and g.__destination_id is distinct from '{}'

-- fixture postgresql-69babc8d7fc722acd3bc
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_number, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(a.shipping_address_address1, '') || 'fixture' || COALESCE(a.shipping_address_address2, '') || 'fixture' || COALESCE(a.shipping_address_city, '') || 'fixture' || COALESCE(a.shipping_address_zip, '') || 'fixture' || COALESCE(a.shipping_address_province, '') || 'fixture' || COALESCE(a.shipping_address_country, '') || 'fixture' || COALESCE(a.shipping_address_company, '') || 'fixture' || COALESCE(a.shipping_address_phone, '') || 'fixture' || COALESCE(a.shipping_address_country_code, '') || 'fixture' || COALESCE(a.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.financial_status, '') || 'fixture' || COALESCE(s.fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture' || COALESCE(s.cancel_reason, '') || 'fixture' || COALESCE(s.cancelled_at, '') || 'fixture',
    'fixture' || E'fixture'  || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.line_item_sku, '') || 'fixture' || COALESCE(li.line_item_price, '') || 'fixture' || COALESCE(li.line_item_quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_lines li ON s.order_id = li.order_id
LEFT JOIN __hss_shopify_sales_order_addresses a ON a.order_id = s.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0 AND s.__destination_id IS NULL)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND s.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
    AND s.cancelled_at IS NULL
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at, a.shipping_address_address1, a.shipping_address_address2, a.shipping_address_city, a.shipping_address_zip, a.shipping_address_province, a.shipping_address_country, a.shipping_address_company, a.shipping_address_phone, a.shipping_address_country_code, a.shipping_address_province_code
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-6c5c443a624d6238d10c
SELECT 
  v.value as default_line_discount_code
FROM "__hss_pgdb_profile_settings" v
where v.__status & (2|4) = 0 and v.key = 'fixture'

-- fixture postgresql-6c79857c94e26b1d26b8
select 
  sum(t.quantity::numeric)  as total_quantity
from  __hss_msfo_stock_level t
join "__hss_reference_avail_date_onhand_mapping" ad on ad.fno_avail_value = t.avail_date and (ad.__status & (2|4)) = 0
where t.product_color_variant_stock_id  = @product_color_variant_stock_id
and (t."__status" & 2) = 0

-- fixture postgresql-6caf22aae466c6d2fda6
SELECT
  s.__id AS hss_id,
  s.product_color_variant_id as variant_sku,
  s.avail_date,
  s.invent_location_id as location_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.product_color_variant_id, '') || 'fixture',
    'fixture' || COALESCE(s.avail_date, '') || 'fixture',
    'fixture' || COALESCE(s.invent_location_id, '') || 'fixture',
    'fixture' || COALESCE(s.item_bar_code, '') || 'fixture',
    'fixture' || COALESCE(s.item_id, '') || 'fixture',
    'fixture' || COALESCE(s.size, '') || 'fixture',
    'fixture' || COALESCE(s.color, '') || 'fixture',
    'fixture' || COALESCE(s.quantity, '') || 'fixture'
    'fixture' || COALESCE(s.message_id, '') || 'fixture'
  ], E'fixture') AS stock_details
FROM __hss_msfo_stock_level s
WHERE
  (
    s.__destination_id IS NULL
    OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
    OR s.__is_valid = FALSE
  )
  AND s.__status & 2 = 0
  AND s.__status & 4 = 0
  AND s.__created_at > @created_at::int8
  AND s.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (1800 * 1000))
  AND to_timestamp(s.__created_at / 1000)::date >= DATE '2000-01-01'
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-6d043cade1ef42254d7d
SELECT DISTINCT
  g.__destination_id as price_list_gid, split_part(g.__destination_id, '/', -1) as price_list_id, p.line_disc_group
FROM __hss_msdynamicsfo_product_color_variant_price p
LEFT JOIN __hss_msdynamicsfo_line_discount_customer_groups g ON p.line_disc_group = g.group_code
WHERE p.line_disc_group = @line_disc_group

-- fixture postgresql-6d97186bb8763f3d1660
select 
  c.company_id
from __hss_msdynamicsfo_update_company_metafield m
left join "**FixtureVariable1**" c on m.company_email = c.customer_email
where m.__id = @__id

-- fixture postgresql-6dc8c32a3d3c593a8d88
SELECT
  c.__id as __from_id,
  c.__id,
  m.country_code as __destination_id
from "**FixtureVariable1**" c
left join __hss_msdynamicsfo_country m on c.country_code_billing = m.iso_code

-- fixture postgresql-7059909b0ae331dd312e
SELECT 
  c.__id as __from_id,
  g.__id,
  g.__destination_id
FROM __hss_msdynamicsfo_assign_catalog_to_companies c
LEFT JOIN __hss_msdynamicsfo_line_discount_customer_groups g ON c.line_disc = g.group_code

-- fixture postgresql-70b2433ee9d9017d9d09
SELECT
  o.__id AS __from_id,
  o.__id AS __id,
  CASE
    WHEN ((o.__status & 2) <> 0)
      OR COALESCE(NULLIF(o.quantity, ''), '1')::numeric <= 0
    THEN o.__source_id
    ELSE NULL
  END AS __destination_id
FROM "__hss_msdfo_spf_inventory_on_hands" o

-- fixture postgresql-71868bcd0dab874ca873
select 
  t.order_id    as shopify_order_id
from "__hss_dynamicsfno_invoice" s
left join "__hss_shopify_sales_orders" t on t.order_name = s.order_id
where s.__id = @__id

-- fixture postgresql-72801fb41c116dce9483
SELECT 
  v.value          as enable_sales_tax
FROM "**FixtureVariable1**" v
WHERE v.key = 'fixture'
AND (v.__status & (2|4)) = 0

-- fixture postgresql-7393fd68a3a85e9fd495
select 
  p.__id as __from_id,
  p.__id,
  p.__destination_id,
  p.product_master_number,
  p.product_color_id,
  c.translated_color_name
from __hss_msdynamicsfo_products_color p
left join __hss_msdynamicsfo_color_group c on p.product_color_id = c.product_color_id

-- fixture postgresql-776d9d9cea868f8c6e92
select 
  c.company_id
from __hss_msdynamicsfo_companies m
left join "**FixtureVariable1**" c on m.company_email = c.customer_email
where m.__id = @__id

-- fixture postgresql-79b43cacdd15fa98bd0c
SELECT gateway_name
FROM "__hsm_shopify_cybersource_gateway"
where __status = 0

-- fixture postgresql-7ac2784f72e4ab1accc4
SELECT * 
FROM ( select ROW_NUMBER() OVER (ORDER BY o.line_item_id) AS product_number, 
  *
  from (
SELECT distinct on (li.order_id, li.line_item_id) li.order_id, li.line_item_sku,
    COALESCE(rp.style, ps.style) AS style,  
    COALESCE(rp.style_quantity, ps.quantity) AS quantity,  
    COALESCE(rp.item_bar_code, ps.item_bar_code) AS item_bar_code,
    m.fno_warehouse_id,
    ROUND((li.line_item_grams::numeric * li.line_item_quantity::numeric), 2) AS row_weight,
    cast((li.line_item_quantity::numeric) * (li.line_item_price::numeric) as varchar) AS total_line,
    li.line_item_variant_id, 
    li.line_item_quantity, 
    case when li.line_item_price::numeric = 0 then '1'
    	else TO_CHAR(li.line_item_price::numeric, 'fixture') end AS line_item_price, 
    li.line_item_id
FROM "__hss_shopify_sales_orders" s
left join __hss_shopify_sales_order_lines li on s.order_id = li.order_id
left join __hss_warehouses_mapping m on coalesce(nullif(li.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
left join (
    SELECT 
        pp.sku, pp.color, pp.style, pp.item_bar_code, pp.style_quantity, pp.priority, pp.fno_warehouse_id,
        ROW_NUMBER() OVER (PARTITION BY pp.sku, pp.fno_warehouse_id ORDER BY pp.priority) AS row_num
        from (
          SELECT 
              ps_style.sku, ps_style.color, ps_style.style, ps_style.item_bar_code, ps_style.quantity AS style_quantity, ps_style.priority, m.fno_warehouse_id, li.line_item_quantity, v.product_color_variant_id, v.quantity
          FROM "__hss_shopify_sales_orders" s
          left join __hss_shopify_sales_order_lines li on s.order_id = li.order_id
          left join __hss_warehouses_mapping m on coalesce(nullif(li.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
          JOIN  __hss_dynamicsfno_product_style_priority ps_style ON ps_style.sku = li.line_item_sku
          left join __hss_msfo_stock_level v on ps_style.sku = v.product_color_variant_id
            and v.invent_location_id = ps_style.invent_location_id and v.invent_location_id = m.fno_warehouse_id
            and ps_style.item_bar_code = v.item_bar_code
          join "__hss_reference_avail_date_onhand_mapping" ad on ad.fno_avail_value = v.avail_date and (ad.__status & (2|4)) = 0
          WHERE s.order_id = @order_id and v.invent_location_id = m.fno_warehouse_id and 
              v.quantity::numeric >= li.line_item_quantity::numeric ) pp
      ) rp ON li.line_item_sku = rp.sku and rp.fno_warehouse_id = m.fno_warehouse_id and rp.row_num = 1 and rp.sku is not null
left join __hss_msfo_stock_level ps on li.line_item_sku = ps.product_color_variant_id AND m.fno_warehouse_id = ps.invent_location_id
WHERE  s.order_id = @order_id 
ORDER BY li.order_id, li.line_item_id
) AS o ) as e

-- fixture postgresql-7c2e80575164b86b9ebd
select 
  v.product_variant_id, v.product_size_id, 
  c.__destination_id as s_product_id, v.__destination_id as s_variant_id,
  ROW_NUMBER() OVER (ORDER BY p.position_code) AS position
FROM __hss_msdynamicsfo_products_header h   left join __hss_msdynamicsfo_products_color c on h.product_variant_id = c.product_variant_id left join __hss_msdynamicsfo_products_color_variant v on c.product_variant_id = v.product_variant_id 
  AND c.__destination_id is not null 
  AND c.__destination_id IS DISTINCT FROM '{}'
  AND v.__destination_id NOT IN ('{}', '{}', '{}', '{}', '{}', 'fixture')
  AND v.__status & (2|4) = 0
left join __hss_variant_position_mapping p on v.product_size_id = p.size_code	 WHERE h.product_variant_id  = @product_variant_id and v.__destination_id is not null

-- fixture postgresql-7d658376e3bf36d3786b
SELECT 
    c.phone                       AS customer_phone,
    c.default_address_phone       AS customer_default_address_phone
FROM **FixtureVariable1** c
WHERE c.customer_id = REPLACE(@customer_id, 'fixture', '') AND c.__status & (2|4) = 0

-- fixture postgresql-7e874aebfed70179b76d
SELECT 
  g.__destination_id as company_catalog_id
FROM **FixtureVariable1** g
WHERE EXISTS (
  SELECT 1
  FROM **FixtureVariable2** c
  WHERE c.__id = @__id AND c.line_disc = g.group_code
)

-- fixture postgresql-7f07e2c20b4140d686ba
SELECT json_agg(json_build_object('fixture', t.avail_date, 'fixture', t.quantity)) AS data
FROM __hss_msfo_stock_level t
LEFT JOIN "**FixtureVariable1**" ad on ad.fno_avail_value = t.avail_date and (ad.__status & (2|4)) = 0
WHERE
  t.avail_date ~ 'fixture'
  and ad.fno_avail_value is null
  and t.invent_location_id = @invent_location_id 
  and t.__source_id = @product_color_variant_stock_id 
  and t.quantity is not null 
  and t.message_status = 'fixture'
  and (t.__status & 2) = 0

-- fixture postgresql-7fb8c6ca7234b78fedf8
SELECT 
    t.order_id as shopify_order_id
  FROM "__hss_anoapi_spf_cyber_source_request_ids" v
  LEFT JOIN "__hss_shopify_sales_order_payment" t ON v.order_number = t.trans_id
  where v.__id = @__id

-- fixture postgresql-806821f49073960e20b3
SELECT
  s.__id as __from_id,
  s.__id,
  CASE
    WHEN a.shipping_method = 'fixture' or a.shipping_method = 'fixture' THEN
      st.fno_magento_method
    ELSE
      ss.fno_magento_method
  END as __destination_id,
  s.order_id,
  a.shipping_method,
  CASE
    WHEN a.shipping_method = 'fixture' or a.shipping_method = 'fixture' THEN
      st.mode_term
    ELSE
      ss.mode_term
  END as ship_desc
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_addresses a ON s.order_id = a.order_id
LEFT JOIN __hss_shopify_sales_order_shipping_metafield sm ON a.order_id = sm.order_id and sm.__destination_id is distinct from '{}'
LEFT JOIN __hss_shipping_method_mapping ss ON a.shipping_method = ss.shopify_method_code
LEFT JOIN __hss_tp_shipping_method_mapping st ON a.shipping_method = st.shopify_method_code and (st.thirdparty = sm.carrier or st.thirdparty = sm.carrier_mycollect) and ss.fno_magento_method = 'fixture'

-- fixture postgresql-80cb9fe3ec77a34523a6
SELECT
  l.__id as __from_id,
  l.__id,
  ss.fno_magento_method as __destination_id,
  s.order_id
FROM __hss_shopify_sales_order_lines l  
LEFT JOIN __hss_shopify_sales_orders s ON l.order_id = s.order_id
LEFT JOIN __hss_shopify_sales_order_addresses a ON s.order_id = a.order_id
LEFT JOIN __hss_shipping_method_mapping ss ON a.shipping_method = ss.shopify_method_code

-- fixture postgresql-8579ffb863d3ba24e678
select
  case
    when total_line_items.c = 1 then
      'fixture'
    when synced_line_items.c is null and (cast(total_line_items.c as numeric) - cast(synced_items_in_order.c as numeric)) = 1 then
      'fixture'
    when synced_line_items.c is null and synced_items_in_order.c is null and total_line_items.c = 2 then
      'fixture'
    when synced_line_items.c is null then
      'fixture'
    when (cast(total_line_items.c as numeric) - cast(synced_line_items.c as numeric)) = 1 and synced_items_in_order.c != 1 then
      'fixture'
    when (cast(total_line_items.c as numeric) - cast(synced_line_items.c as numeric)) = 1 and synced_items_in_order.c is null then
      'fixture'
    when (cast(total_line_items.c as numeric) - cast(synced_line_items.c as numeric)) = 2 then
      'fixture'
    else
      'fixture'
  end as is_last_record
from (select count (*) as c, l.order_number
  from (
  select
    __destination_id, order_number
  from __hss_shopify_sales_order_lines
  where order_number = @order_number and __destination_id is distinct from '{}'
  ) as l group by l.order_number ) as total_line_items
left join (select count (*) as c, l.order_number
  from (
  select
    __destination_id, order_number
  from __hss_shopify_sales_order_lines
  where order_number = @order_number and __destination_id is distinct from null and __destination_id is distinct from 'fixture' and __destination_id is distinct from '{}'
  ) as l group by l.order_number
  ) as synced_line_items on total_line_items.order_number = synced_line_items.order_number
left join (select count (*) as c, l.order_number
  from (
  select
    __destination_id, order_number
  from __hss_shopify_sales_order_lines
  where order_number = @order_number and __destination_id = 'fixture'
  ) as l group by l.order_number) as synced_items_in_order on total_line_items.order_number = synced_items_in_order.order_number

-- fixture postgresql-85fbf836163ed376931a
SELECT * 
FROM (SELECT ROW_NUMBER() OVER (ORDER BY l.line_item_id) AS product_number, l.line_item_id FROM __hss_shopify_sales_orders s LEFT JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id WHERE s.order_number = @order_number) AS o
WHERE o.line_item_id = @line_item_id

-- fixture postgresql-88fbfc55534814745575
SELECT order_id
FROM "__hss_shopify_sales_orders"
WHERE __source_id = @id
  AND created_at::timestamptz >= NOW() - INTERVAL 'fixture'
LIMIT 1

-- fixture postgresql-8a3c364dd7d1d492d782
SELECT 
  c.__id as __from_id,
  g.__id,
  g.__destination_id
FROM **FixtureVariable1** c
LEFT JOIN **FixtureVariable2** g ON c.line_disc = g.group_code

-- fixture postgresql-8c4ec64275e970433eb5
SELECT
  s.__id as __from_id,
  s.__id,
  case
    when count(*) filter (where m.shopify_warehouse_code is null) > 0 then null
    else string_agg(distinct m.shopify_warehouse_code, ',' order by m.shopify_warehouse_code)
  end as __destination_id
from __hss_shopify_sales_orders s
left join __hss_shopify_sales_order_lines l on s.order_id = l.order_id
left join __hss_warehouses_mapping m
  on coalesce(nullif(l.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
group by s.__id

-- fixture postgresql-8c782aed3e0c3197be4b
select
  s.product_color_variant_id as fno_sku,
  s.avail_date as fno_avail_date,
  s.quantity as fno_quantity,
  s.invent_location_id as fno_loation,
  sf.sku as shopify_sku,
  sf.date as shopify_avail_date,
  sf.quantity as shopify_quantity,
  sf.location as shopify_location,
  case when ((sf.quantity::INTEGER) - sum(s.quantity::INTEGER)) = 0 then 'fixture' 
       when (s.__status = 2 and (sf.quantity is null or sf.quantity = '1')) then 'fixture'
  else 'fixture' 
  end as stock_compare,
  s.__status::varchar as hexasync_status,
  case when (sf.is_should_removed != '1' and s.__status = 2 and (sf.quantity is null or sf.quantity = '1')) then 'fixture' 
      when (sf.is_should_removed is null or sf.is_should_removed != '1') and s.__status = 2 then 'fixture'
      when (sf.is_should_removed != '1' and s.__status = 0 and sf.quantity is not null and sf.quantity = s.quantity) then 'fixture' else 'fixture' end as status
from __hss_msfo_stock_level s
left join __hss_warehouses_mapping m on s.invent_location_id = m.fno_warehouse_id
left join "__hss_reference_avail_date_onhand_mapping" ad on ad.fno_avail_value = s.avail_date and (ad.__status & (2|4)) = 0
left join __hss_shopify_variant_metafield_future_stock_v sf on s.product_color_variant_id = sf.sku and s.avail_date = sf.date and m.warehouse_code = sf.location
where ad.fno_avail_value is null and s.avail_date ~ 'fixture'
group by s.product_color_variant_id, s.avail_date, s.quantity, s.invent_location_id, s.__destination_id, s.__status, sf.is_should_removed, sf.sku, sf.date, sf.quantity, sf.location

-- fixture postgresql-8f80092daad6bed68ee8
select to_char(to_date(avail_date, 'fixture'), 'fixture') as avail_date, cast(quantity as integer) as quantity  
from __hss_msfo_stock_level
where product_color_variant_stock_id = @product_color_variant_stock_id and avail_date = @avail_date and avail_date ~ 'fixture' and (__status & 2) = 0
limit 1;

-- fixture postgresql-920a4b67aaaadabd680f
SELECT
  c.__id as __from_id,
  c.__id,
  m.country_code as __destination_id
from "__hss_shopify_company_to_fno_customer_v2" c
left join __hss_msdynamicsfo_country m on c.country_code_billing = m.iso_code

-- fixture postgresql-92f0d8438791034f2c95
select
  case
    when ad.fno_avail_value is not null then 'fixture'
    when @avail_date ~ 'fixture' then 'fixture'
    else 'fixture'
  end as tf_stock_type
from (select 1) x
left join "__hss_reference_avail_date_onhand_mapping" ad
  on ad.fno_avail_value = @avail_date
  and (ad.__status & (2|4)) = 0

-- fixture postgresql-942e4fc040f756d5bbe0
update __hss_msdynamicsfo_products_color_variant
set __status = 1, __destination_id = NULL 
where product_master_variant_id = @product_master_variant_id
returning product_master_variant_id;

-- fixture postgresql-9659b934b815506e759c
select distinct shopify_warehouse_id
from "__hss_warehouses_mapping"
where allowed_sync = '1'
  and shopify_warehouse_id is not null
  and shopify_warehouse_id <> ''

-- fixture postgresql-970878034871bd7037b3
SELECT 
  m.fno_release_override_state,
  m.fno_ship_complete
FROM "__hss_shopify_sales_orders" v
LEFT JOIN "__hss__sales_order_release_override_mappings" m 
  ON v.release_override_state = m.shopify_release_override_state
WHERE v.__id = @__id

-- fixture postgresql-9a5ba53bff94f6944cc0
SELECT 
  s.__id AS hss_id,
  s.order_name AS order_id,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.order_id, '') || 'fixture' || COALESCE(s.order_number, '') || 'fixture' || COALESCE(s.order_name, '') || 'fixture',
    'fixture' || COALESCE(a.shipping_address_address1, '') || 'fixture' || COALESCE(a.shipping_address_address2, '') || 'fixture' || COALESCE(a.shipping_address_city, '') || 'fixture' || COALESCE(a.shipping_address_zip, '') || 'fixture' || COALESCE(a.shipping_address_province, '') || 'fixture' || COALESCE(a.shipping_address_country, '') || 'fixture' || COALESCE(a.shipping_address_company, '') || 'fixture' || COALESCE(a.shipping_address_phone, '') || 'fixture' || COALESCE(a.shipping_address_country_code, '') || 'fixture' || COALESCE(a.shipping_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.billing_address_address1, '') || 'fixture' || COALESCE(s.billing_address_address2, '') || 'fixture' || COALESCE(s.billing_address_city, '') || 'fixture' || COALESCE(s.billing_address_zip, '') || 'fixture' || COALESCE(s.billing_address_province, '') || 'fixture' || COALESCE(s.billing_address_country, '') || 'fixture' || COALESCE(s.billing_address_company, '') || 'fixture' || COALESCE(s.billing_address_phone, '') || 'fixture' || COALESCE(s.billing_address_country_code, '') || 'fixture' || COALESCE(s.billing_address_province_code, '') || 'fixture',
    'fixture' || COALESCE(s.payment_gateway_names, '') || 'fixture' || COALESCE(s.financial_status, '') || 'fixture' || COALESCE(s.fulfillment_status, '') || 'fixture' || COALESCE(s.processed_at, '') || 'fixture' || COALESCE(s.total_price, '') || 'fixture' || COALESCE(s.total_discounts, '') || 'fixture' || COALESCE(s.total_tax, '') || 'fixture' || COALESCE(s.total_shipping, '') || 'fixture' || COALESCE(s.currency, '') || 'fixture' || COALESCE(s.created_at, '') || 'fixture' || COALESCE(s.updated_at, '') || 'fixture' || COALESCE(s.cancel_reason, '') || 'fixture' || COALESCE(s.cancelled_at, '') || 'fixture',
    'fixture' || E'fixture'  || array_to_string(array_agg(
      'fixture' || COALESCE(li.line_item_id, '') || 'fixture' || COALESCE(li.line_item_sku, '') || 'fixture' || COALESCE(li.line_item_price, '') || 'fixture' || COALESCE(li.line_item_quantity, '') || 'fixture'
    ), E'fixture')
  ], E'fixture') AS order_details
FROM **FixtureVariable1** s
LEFT JOIN **FixtureVariable2** li ON s.order_id = li.order_id
LEFT JOIN __hss_shopify_sales_order_addresses a ON a.order_id = s.order_id
WHERE 
    (
        s.__destination_id IS NULL
        OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0 AND s.__destination_id IS NULL)
        OR s.__is_valid = FALSE
    )
    AND s.__status & 2 = 0
    AND s.__status & 4 = 0
    AND s.__created_at > @created_at::int8
    AND s.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    AND s.created_at::timestamptz >= '2000-01-01' -- fixture
    AND s.cancelled_at IS NULL
GROUP BY s.__id, s.order_name, s.__pushed_notes, s.__created_at, a.shipping_address_address1, a.shipping_address_address2, a.shipping_address_city, a.shipping_address_zip, a.shipping_address_province, a.shipping_address_country, a.shipping_address_company, a.shipping_address_phone, a.shipping_address_country_code, a.shipping_address_province_code
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-9bab29a7da5168fe1fcd
WITH latest_erp AS (
  SELECT *
  FROM (
    SELECT *,
          ROW_NUMBER() OVER (PARTITION BY company_email ORDER BY updated_at DESC) as rn
    FROM __hss_msdynamicsfo_assign_catalog_to_companies
  ) sub
  WHERE rn = 1
)

SELECT
  s.company_id             as shopify_company_id,
  s.company_name           as shopify_company_name,
  s.updated_at             as shopify_updated_at,
  s.created_at             as shopify_created_at,
  s.catalog_id_assigned    as shopify_catalog_id_assigned,
  s.catalog_title_assigned as shopify_catalog_title_assigned,

  l.group_code,
  l.group_name,

  m.message_id             as erp_message_id,
  m.company_email          as erp_company_email,
  m.line_disc              as erp_line_disc_group,
  m.updated_at             as erp_updated_at,
  m.created_at             as erp_created_at,

  CASE
    WHEN s.catalog_id_assigned = l.__destination_id AND m.line_disc = l.group_code THEN 'fixture'
    ELSE 'fixture'
  END                      as catalog_assigned

FROM latest_erp m
LEFT JOIN __hss_msdynamicsfo_line_discount_customer_groups l ON m.line_disc = l.group_code
LEFT JOIN "__hss_shopify_companies_v2" s ON s.customer_email = m.company_email
WHERE m.line_disc IS NOT NULL

-- fixture postgresql-9cc0b33f9d4d402e0fee
select 
  c.__id as id  
from  "**FixtureVariable1**" c
where REPLACE(c.customer_id, 'fixture', '') = @customer_id and  c.__status & (2|4) = 0

-- fixture postgresql-9cfe3e2775e9fc5eb5fd
SELECT 
     v.__id                as __from_id,
     t.__id,
     t.order_id            as __destination_id
   FROM "**FixtureVariable1**" v
   LEFT JOIN "**FixtureVariable2**" t ON v.order_number = t.trans_id

-- fixture postgresql-9fd404287ceac828e864
select p.account_number, p.account_number_3rdparty, p.city_3rdparty, p.company_address2_3rdparty, p.country_3rdparty, p.postal_code_3rdparty, p.company_address1_3rdparty, p.company_name_3rdparty, p.state_3rdparty, p.cybersource_token_id 
from "**FixtureVariable1**" s
left join __hss_shopify_sales_order_shipping_metafield p on s.order_id = p.order_id
where s.order_id = @order_id
limit 1

-- fixture postgresql-a05c447a509452131e51
select 
  s.__id                as __from_id,
  t.__id,
  t.__destination_id
from "__hss_dynamicsfno_invoice" s
left join "__hss_shopify_sales_orders" t on t.order_name = s.order_id

-- fixture postgresql-a0d09368b910a4b65c97
select to_char(to_timestamp(c.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_msdynamicsfo_product_color_variant_price c
order by c.updated_at desc
limit 1;

-- fixture postgresql-a114209338d55365f1da
select 
  c.customer_id as target_customer_id
from __hss_msdynamicsfo_update_customer_tags m
left join "**FixtureVariable1**" c on m.company_email = c.customer_email
where m.__id = @__id

-- fixture postgresql-a234e34f1787843bd9aa
select 
  s.__id                as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_name = s.order_id

-- fixture postgresql-a306577df3ae70092771
SELECT
  s.__id as __from_id,
  s.__id,
  m.warehouse_code as __destination_id,
  s.invent_location_id,
  m.warehouse_code
FROM __hss_msfo_stock_level s
LEFT JOIN __hss_location_mapping m on s.invent_location_id = m.fno_warehouse_id

-- fixture postgresql-a74b44d3938864dea5cd
SELECT order_id
FROM "**FixtureVariable1**"
WHERE __source_id = @id
  AND created_at::timestamptz >= NOW() - INTERVAL 'fixture'
LIMIT 1

-- fixture postgresql-a769de5313a59e364f15
select a.shipping_address_province_code as shipping_state_code, 
       c.country_code as shipping_country_code, 
       s.billing_address_province_code as billing_state_code, 
       d.country_code as billing_country_code
from __hss_shopify_sales_order_lines l
left join __hss_shopify_sales_orders s on l.order_id = s.order_id
left join __hss_shopify_sales_order_addresses a on l.order_id = a.order_id
left join __hss_msdynamicsfo_country c on a.shipping_address_country_code = c.iso_code
left join __hss_msdynamicsfo_country d on s.billing_address_country_code = d.iso_code
where l.order_id = @order_id

-- fixture postgresql-a862261fd40d3c282a18
select 
  c.company_id
from __hss_msdynamicsfo_companies m
left join "__hss_shopify_companies_v2" c on m.company_email = c.customer_email
where m.__id = @__id

-- fixture postgresql-a886be118bdc692feda7
select 
  vp.__id as __from_id,
  vp.__id,
  p.__destination_id,
  MIN(cast(vp.price as float)) AS price,  
  p.product_variant_id,
  p.product_size_id,
  vp.variant_color_id,
  vp.size,
  vp.price_group
from __hss_msdynamicsfo_product_color_variant_price vp
left join __hss_msdynamicsfo_products_color_variant p on vp.variant_color_id = p.product_variant_id and vp.size = p.product_size_id
GROUP BY vp.__id, p.__destination_id, vp.price, p.product_variant_id, p.product_size_id, vp.variant_color_id, vp.size, vp.price_group

-- fixture postgresql-a9f46eb6d1e8ba8f58bb
SELECT 
  g.__destination_id as company_catalog_id
FROM __hss_msdynamicsfo_line_discount_customer_groups g
WHERE EXISTS (
  SELECT 1
  FROM __hss_msdynamicsfo_assign_catalog_to_companies c
  WHERE c.__id = @__id AND c.line_disc = g.group_code
)

-- fixture postgresql-aaaf0d6914d8ea522e17
SELECT fno_avail_value
FROM "__hss_reference_avail_date_onhand_mapping"
WHERE (__status & (2|4)) = 0

-- fixture postgresql-ab2b3f6a0c0e76532552
select
  o.item_number as tf_fno_item_id,
  o.product_size_id as tf_fno_size,
  o.product_color_id as tf_fno_color,
  o.invent_location_id as tf_fno_warehouse_id
from "**FixtureVariable1**" o
join "**FixtureVariable2**" m
  on m.fno_inventory_warehouse_id = o.invent_location_id
where o.product_color_variant_id = @sku
  and m.shopify_warehouse_id = @location_legacy_resource_id
  and m.allowed_sync = '1'
limit 1

-- fixture postgresql-ae6f9a3d402b1b370cea
select a.shipping_address_province_code as shipping_state_code, 
       c.country_code as shipping_country_code, 
       s.billing_address_province_code as billing_state_code, 
       d.country_code as billing_country_code
from "**FixtureVariable1**" s
left join __hss_shopify_sales_order_addresses a on s.order_id = a.order_id
left join __hss_msdynamicsfo_country c on a.shipping_address_country_code = c.iso_code
left join __hss_msdynamicsfo_country d on s.billing_address_country_code = d.iso_code
where s.order_id = @order_id

-- fixture postgresql-b0331de0995626a87113
SELECT
  s.__id as __from_id,
  s.__id,
  l.line_item_sku as __destination_id,
  s.order_id,
  s.order_number,
  l.line_item_price,
  l.line_item_quantity,
  v.invent_location_id,
  l.line_item_origin_location_id,
  v.item_bar_code,
  cast((l.line_item_quantity::numeric) * (l.line_item_price::numeric) as varchar) AS total_line
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id
LEFT JOIN __hss_msfo_stock_level v on l.line_item_sku = v.product_color_variant_id
LEFT JOIN __hss_msdynamicsfo_products_color_variant pv on l.line_item_sku = pv.product_master_variant_id

-- fixture postgresql-b04fa06f5e1339003871
select case when b.product_master_variant_id is not null then 'fixture' else 'fixture' end as __is_existed
  from __hss_msdynamicsfo_products_color_variant v
  left join __hss_msdynamicsfo_products_b2b_ecom b on v.product_master_variant_id = b.product_master_variant_id
where v.product_master_variant_id = @product_master_variant_id

-- fixture postgresql-b19b9aab09b416099056
select 
	total_quantity::varchar as fno_total_quantity, 
	sv.sku,
	sv.available::varchar   as shopify_available,
	case when s."__destination_id" is null then 'fixture' 
		when s.__destination_id = '{}' then 'fixture'
		else 'fixture' end as sync_status,
	hwm.shopify_warehouse_code as warehouse,
	case when (s.__status & 2) = 0 then 'fixture' else 'fixture' end as removed_from_fno
from  __hss_spf_inventory_levels sv
left join "__hss_warehouses_mapping" hwm on sv.location_legacy_resource_id  = hwm.shopify_warehouse_id  
left join (select 
	coalesce(sum(t.quantity::numeric), 0) as total_quantity,
	t.__destination_id,
	t.invent_location_id,
	t.__status,
	t.product_color_variant_id
	from __hss_msfo_stock_level t
	join "__hss_reference_avail_date_onhand_mapping" ad on ad.fno_avail_value = t.avail_date and (ad.__status & (2|4)) = 0
	where (t.__status & 2) = 0
	group by t.invent_location_id, t.__destination_id, t.__status, t.product_color_variant_id
	) s 
	on s.product_color_variant_id = sv.sku 
	and hwm.fno_warehouse_id = s.invent_location_id
where sv.available::numeric != s.total_quantity::numeric

-- fixture postgresql-b1af99ddbf651a7890ca
select
  c.customer_id as target_customer_id
from __hss_msdynamicsfo_update_customer_metafield m
left join __hss_shopify_customer c on m.company_email = c.email
where m.__id = @__id

-- fixture postgresql-b1f9a61768f69da4ff66
SELECT
  s.__id as __from_id,
  s.__id,
  CASE
    WHEN lower(g.gateway) = 'fixture' or lower(g.gateway) = 'fixture' THEN
      sm.cybersource_token_id
    WHEN (ss.allowed_sync::numeric = 1) 
    	OR (s.gateway is null and (s.payment_terms_name = 'fixture' 
      OR s.payment_terms_name = 'fixture'))
      OR (s.gateway is null and s.total_price::numeric = 0)  then
      s.order_id
  END as __destination_id,
  s.order_id,
  sm.cybersource_token_id
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_payment g on s.order_id = g.order_id and g.__destination_id is distinct from '{}' AND g.status != 'fixture'
LEFT JOIN __hss_shopify_sales_order_shipping_metafield sm ON s.order_id = sm.order_id
LEFT JOIN __hss_shipment_method_mapping ss ON g.gateway = ss.shopify_shipment_id

-- fixture postgresql-b27c837cf94a95323862
SELECT
  il.__id AS __from_id,
  il.__id AS __id,
  CASE
    WHEN COALESCE(NULLIF(il.available, ''), '1')::numeric <> 0
     AND NOT EXISTS (
       SELECT 1
       FROM "__hss_msdfo_spf_inventory_on_hands" o
       JOIN "__hss_warehouses_mapping" m
         ON m.fno_inventory_warehouse_id = o.invent_location_id
       WHERE o.product_color_variant_id = UPPER(il.sku)
         AND m.shopify_warehouse_id = il.location_legacy_resource_id
         AND (o.__status & 2) = 0
     )
    THEN il.__id
    ELSE NULL
  END AS __destination_id
FROM "__hss_spf_inventory_levels" il

-- fixture postgresql-b28e16719bacc7abf737
SELECT 
  s.__id             as __from_id,
  s.__id           as __id,
  CASE
    WHEN s.release_override_state IS NULL THEN s.__id -- fixture
      WHEN 
        COALESCE((
          SELECT value 
          FROM "__hss_pgdb_profile_settings" 
          WHERE key = 'fixture')::numeric, 0) = 1 
      THEN s.__id  -- fixture
    ELSE NULL
  END               as __destination_id
FROM "__hss_shopify_sales_orders" s

-- fixture postgresql-b3a102b42c6a208ae468
SELECT
  o.__id AS __from_id,
  o.__id AS __id,
  CASE
    WHEN ((o.__status & 2) <> 0)
      OR COALESCE(NULLIF(o.quantity, ''), '1')::numeric <= 0
    THEN o.__source_id
    ELSE NULL
  END AS __destination_id
FROM "**FixtureVariable1**" o

-- fixture postgresql-b52b66240d61e795d6b7
select to_char(to_timestamp(c.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from "**FixtureVariable1**" c
order by c.updated_at desc
limit 1;

-- fixture postgresql-b59cc548609ce2bfa708
SELECT 
  s.__id             as __from_id,
  s.__id           as __id,
  CASE
    WHEN s.release_override_state IS NULL THEN s.__id -- fixture
      WHEN 
        COALESCE((
          SELECT value 
          FROM "**FixtureVariable1**" 
          WHERE key = 'fixture')::numeric, 0) = 1 
      THEN s.__id  -- fixture
    ELSE NULL
  END               as __destination_id
FROM "**FixtureVariable2**" s

-- fixture postgresql-b74563c0bfd1b1ece07f
SELECT 
    SUM(l.line_item_quantity::numeric) AS total_qty
FROM "__hss_shopify_sales_orders" s 
LEFT JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id 
WHERE s.order_id = @order_id

-- fixture postgresql-b77e3ef298286a7efc83
SELECT 
  v.value          as enable_segment
FROM "**FixtureVariable1**" v
WHERE v.key = 'fixture'
AND (v.__status & (2|4)) = 0

-- fixture postgresql-b8b82e19a9f9c74594a2
SELECT
  c.__id as __from_id,
  c.__id,
  m.country_code as __destination_id
from "__hss_shopify_companies_v2" c
left join __hss_msdynamicsfo_country m on c.country_code_billing = m.iso_code

-- fixture postgresql-b94b9b16d5069d9806a5
select to_char(to_timestamp(c.created_at,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from "__hss_msdynamicsfo_customers_header" c
order by c.created_at desc
limit 1;

-- fixture postgresql-bb08c1bd37d4dac5e581
select shopify_warehouse_id as tf_shopify_location_id
from "__hss_warehouses_mapping"
where fno_inventory_warehouse_id = @invent_location_id
  and allowed_sync = '1'
limit 1

-- fixture postgresql-bbcbb5150916d2eec347
update __hss_msdynamicsfo_products_color
set __status = 3
where product_variant_id = @product_variant_id
returning product_variant_id;

-- fixture postgresql-bc1151e43a41616e28fa
SELECT  
  ac.__id AS hss_id,
  ac.company_id,
  ac.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(ac.company_id, '') || 'fixture',
    'fixture' || COALESCE(ac.company_email, '') || 'fixture',
    'fixture' || COALESCE(ac.company_name, '') || 'fixture',
    'fixture' || COALESCE(ac.line_disc, '') || 'fixture',
    'fixture' || COALESCE(ac.message_id, '') || 'fixture'
  ], E'fixture') AS company_details
FROM __hss_msdynamicsfo_assign_catalog_to_companies ac
WHERE 
  (
    ac.__destination_id IS NULL
    OR (ac.__destination_id != '{}' AND ac.__destination_id != 'fixture' AND ac.__status & 1 > 0)
    OR ac.__is_valid = FALSE
  )
  AND ac.__status & 2 = 0
  AND ac.__status & 4 = 0
  AND ac.__created_at > @created_at::int8
  AND ac.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (1800 * 1000))
  AND ac.created_at::timestamptz >= '2000-01-01'
ORDER BY ac.__created_at ASC
LIMIT 100;

-- fixture postgresql-bca6284857794d731f69
SELECT TO_CHAR(LEAST(COALESCE(p.updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz), 'fixture') AS updated_at
from __hss_shopify_sales_orders p
where p.updated_at IS NOT NULL
  AND p.updated_at != ''
order by p.updated_at desc
limit 1;

-- fixture postgresql-c0ddc06178dd5873d6bb
select p.cc_exp_year, 
  p.cc_exp_month, 
  p.cc_number, 
  p.card_type, 
  p.cc_company, 
  ct.request_id as trans_id, 
  case 
    when c.card_type_name is not null then c.card_type_name
    when p.cc_company = 'fixture' then 'fixture'
    else p.cc_company 
  end as card_type_name
from "**FixtureVariable1**" s
left join __hss_shopify_sales_order_payment p on s.order_id = p.order_id and p.__destination_id is distinct from '{}' and p.status != 'fixture'
left join __hss_cybersource_token ct on p.trans_id = ct.order_number
left join __hss_payment_card_type_mapping c on p.card_type = c.card_type_num
where s.order_id = @order_id
limit 1

-- fixture postgresql-c4132cadfb1232bba577
select 
  p.__id as __from_id,
  p.__id,
  p.__destination_id,
  p.product_master_number,
  a.age_group,
  a.binding,
  a.brand,
  a.category,
  a.collar,
  a.fabric_content,
  a.fabric_platform,
  a.fit,
  a.gender,
  a.product_description,
  a.product_title,
  a.size_range,
  a.sleeve,
  a.thickness,
  a.thread_weight,
  a.web_gender
from __hss_msdynamicsfo_products_color p
left join __hss_product_attribute_transformer a on p.product_master_number = a.product_number

-- fixture postgresql-c62cd1dc99c73284f6cb
select il.__id as id
from "**FixtureVariable1**" il
where UPPER(il.sku) = @product_color_variant_id
  and il.location_legacy_resource_id = @shopify_location_id
limit 1

-- fixture postgresql-c839b78eb1fa88b9f4cc
select *  from (
  select 
    v.product_size_id,
    v.product_master_variant_id,
    m.position_code 
  from __hss_msdynamicsfo_products_color p
  left join __hss_msdynamicsfo_products_color_variant v on p.product_variant_id = v.product_variant_id and (v.__destination_id is distinct from '{}' and v.__destination_id is distinct from '{}')
  left join __hss_variant_position_mapping m on v.product_size_id = m.size_code
  left join __hss_msdynamicsfo_products_b2b_ecom b on p.product_variant_id = b.product_variant_id and v.product_master_variant_id = b.product_master_variant_id and b.product_master_variant_id is not null
where p.__source_id = @product_variant_id and b.product_master_variant_id is not null ) as a ORDER BY a.position_code LIMIT 1

-- fixture postgresql-ca185730a0aff0980125
select p.account_number, p.account_number_3rdparty, p.city_3rdparty, p.company_address2_3rdparty, p.country_3rdparty, p.postal_code_3rdparty, p.company_address1_3rdparty, p.company_name_3rdparty, p.state_3rdparty, p.cybersource_token_id 
from "__hss_shopify_sales_orders" s
left join __hss_shopify_sales_order_shipping_metafield p on s.order_id = p.order_id and p.__destination_id is distinct from '{}'
where s.order_id = @order_id
limit 1

-- fixture postgresql-cadaa60b40caf8683244
SELECT
  p.__id AS hss_id,
  p.variant_id,
  p.line_disc_group,
  p.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(p.variant_id, '') || 'fixture',
    'fixture' || COALESCE(p.line_disc_group, '') || 'fixture',
    'fixture' || COALESCE(p.final_price, '') || 'fixture',
    'fixture' || COALESCE(p.sku, '') || 'fixture',
    'fixture' || COALESCE(p.item_id, '') || 'fixture',
    'fixture' || COALESCE(p.size, '') || 'fixture',
    'fixture' || COALESCE(p.color, '') || 'fixture',
    'fixture' || COALESCE(p.message_id, '') || 'fixture'
  ], E'fixture') AS catalog_price_details
FROM __hss_msdynamicsfo_product_color_variant_price p
WHERE
  (
    p.__destination_id IS NULL
    OR (p.__destination_id != '{}' AND p.__destination_id != 'fixture' AND p.__status & 1 > 0)
    OR p.__is_valid = FALSE
  )
  AND p.__status & 2 = 0
  AND p.__status & 4 = 0
  AND p.__created_at > @created_at::int8
  AND p.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (1800 * 1000))
  AND p.created_at::timestamptz >= '2000-01-01'
ORDER BY p.__created_at ASC
LIMIT 100;

-- fixture postgresql-cb714b263410b9e2202e
SELECT * 
FROM ( select ROW_NUMBER() OVER (ORDER BY o.line_item_id) AS product_number, 
  *
  from (
SELECT distinct on (li.order_id, li.line_item_id) li.order_id, li.line_item_sku,
    COALESCE(rp.style, ps.style) AS style,  
    COALESCE(rp.style_quantity, ps.quantity) AS quantity,  
    COALESCE(rp.item_bar_code, ps.item_bar_code) AS item_bar_code,
    m.fno_warehouse_id,
    ROUND((li.line_item_grams::numeric * li.line_item_quantity::numeric), 2) AS row_weight,
    cast((li.line_item_quantity::numeric) * (li.line_item_price::numeric) as varchar) AS total_line,
    li.line_item_variant_id,
    li.line_item_quantity, 
    case when li.line_item_price::numeric = 0 then '1'
    	else TO_CHAR(li.line_item_price::numeric, 'fixture') end AS line_item_price, 
    li.line_item_id
FROM "__hss_shopify_sales_orders" s
left join __hss_shopify_sales_order_lines li on s.order_id = li.order_id
left join __hss_warehouses_mapping m on coalesce(nullif(li.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
left join (
    SELECT 
        pp.sku, pp.color, pp.style, pp.item_bar_code, pp.style_quantity, pp.priority, pp.fno_warehouse_id,
        ROW_NUMBER() OVER (PARTITION BY pp.sku, pp.fno_warehouse_id ORDER BY pp.priority) AS row_num
        from (
          SELECT 
              ps_style.sku, ps_style.color, ps_style.style, ps_style.item_bar_code, ps_style.quantity AS style_quantity, ps_style.priority, m.fno_warehouse_id, li.line_item_quantity, v.product_color_variant_id, v.quantity
          FROM "__hss_shopify_sales_orders" s
          left join __hss_shopify_sales_order_lines li on s.order_id = li.order_id
          left join __hss_warehouses_mapping m on coalesce(nullif(li.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
          JOIN  __hss_dynamicsfno_product_style_priority ps_style ON ps_style.sku = li.line_item_sku
          left join __hss_msfo_stock_level v on ps_style.sku = v.product_color_variant_id
            and v.invent_location_id = ps_style.invent_location_id and v.invent_location_id = m.fno_warehouse_id
            and ps_style.item_bar_code = v.item_bar_code
          join "__hss_reference_avail_date_onhand_mapping" ad on ad.fno_avail_value = v.avail_date and (ad.__status & (2|4)) = 0
          WHERE s.order_id = @order_id and v.invent_location_id = m.fno_warehouse_id and 
              v.quantity::numeric >= li.line_item_quantity::numeric ) pp
      ) rp ON li.line_item_sku = rp.sku and rp.fno_warehouse_id = m.fno_warehouse_id and rp.row_num = 1 and rp.sku is not null
left join __hss_msfo_stock_level ps on li.line_item_sku = ps.product_color_variant_id AND m.fno_warehouse_id = ps.invent_location_id
WHERE  s.order_id = @order_id
ORDER BY li.order_id, li.line_item_id
) AS o ) as e
WHERE e.product_number = '1'

-- fixture postgresql-cc1cf3f088fd795adf05
SELECT
  s.__id as __from_id,
  s.__id,
  m.warehouse_code as __destination_id,
  s.invent_location_id,
  m.warehouse_code
FROM __hss_msfo_stock_level_all_style s
LEFT JOIN __hss_warehouses_mapping m on s.invent_location_id = m.fno_warehouse_id

-- fixture postgresql-ccd32ee7c46b61175019
SELECT json_agg(json_build_object('fixture', t.avail_date, 'fixture', t.quantity)) AS data
FROM __hss_msfo_stock_level t
LEFT JOIN "__hss_reference_avail_date_onhand_mapping" ad on ad.fno_avail_value = t.avail_date and (ad.__status & (2|4)) = 0
WHERE
  t.avail_date ~ 'fixture'
  and ad.fno_avail_value is null
  and t.invent_location_id = @invent_location_id 
  and t.__source_id = @product_color_variant_stock_id 
  and t.quantity is not null 
  and t.message_status = 'fixture'
  and (t.__status & 2) = 0

-- fixture postgresql-ce04c47afa1cd24b4f33
SELECT 
  CONCAT(i.item_id, '_', i.size, '_', i.color, '_', i.invent_location_id) AS id,
  CONCAT(i.item_id, '_', i.size, '_', i.color) AS sku,
  i.item_id,
  i.size,
  i.color,
  i.invent_location_id,
  i.avail_date,
  i.quantity,
  ms.total_styles::varchar,
  i.item_bar_code,
  i.style
FROM 
  __hss_msfo_stock_level i
JOIN 
  (SELECT item_id, size, color, invent_location_id, avail_date, COUNT(DISTINCT style) AS total_styles
    FROM __hss_msfo_stock_level   
    GROUP BY item_id, size, color, avail_date, invent_location_id 
    HAVING 
      COUNT(DISTINCT style) > 1
  ) ms ON i.item_id = ms.item_id
      AND i.size = ms.size
      AND i.color = ms.color
      AND i.invent_location_id = ms.invent_location_id
      AND i.avail_date = ms.avail_date
    GROUP BY i.item_id, i.size, i.color, i.invent_location_id, i.quantity, i.avail_date, i.style, ms.total_styles, i.item_bar_code
  ORDER BY i.item_id, i.size, i.color, i.invent_location_id, i.avail_date

-- fixture postgresql-cef7f1f6f9a7584f2178
select p.cc_exp_year, 
  p.cc_exp_month, 
  p.cc_number, 
  p.card_type, 
  p.cc_company, 
  ct.request_id as trans_id, 
  case 
    when c.card_type_name is not null then c.card_type_name
    when p.cc_company = 'fixture' then 'fixture'
    else p.cc_company 
  end as card_type_name
from "__hss_shopify_sales_orders" s
left join __hss_shopify_sales_order_payment p on s.order_id = p.order_id and p.__destination_id is distinct from '{}' and p.status != 'fixture'
left join __hss_cybersource_token ct on p.trans_id = ct.order_number
left join __hss_payment_card_type_mapping c on p.card_type = c.card_type_num
where s.order_id = @order_id
limit 1

-- fixture postgresql-d052d40a6a9ec9ed7344
select distinct shopify_warehouse_id
from "**FixtureVariable1**"
where allowed_sync = '1'
  and shopify_warehouse_id is not null
  and shopify_warehouse_id <> ''

-- fixture postgresql-d09f29629a9abe5ad213
SELECT *
    FROM (SELECT product_master_number,
                product_variant_id,
                __destination_id as product_id,
                CONCAT('fixture', ARRAY_TO_STRING(
                ARRAY(
                    SELECT CASE
                            WHEN res.__destination_id IS NOT NULL and res.__destination_id is distinct from '{}' and (res.__status != 32 and res.__status != 33)
                            THEN CONCAT('fixture', res.__destination_id, 'fixture') END
                    FROM (SELECT c.__destination_id, c.__status
                        FROM __hss_msdynamicsfo_products_color c
                        WHERE c.product_master_number = p.product_master_number and (c.__status != 33 or c.__status != 32)
                        AND c.product_variant_id != p.product_variant_id
                        ORDER BY c.__destination_id) AS res
                ), ','
                            ), 'fixture') AS related_products
        FROM __hss_msdynamicsfo_products_color p
        WHERE EXISTS (SELECT 1
                        FROM __hss_msdynamicsfo_products_color c
                        WHERE c.product_master_number = p.product_master_number and (c.__status != 32 and c.__status != 33)
                        AND c.product_variant_id = p.product_variant_id and (c.__status != 33 or c.__status != 32))) AS res
    WHERE LENGTH(res.related_products) > 4

-- fixture postgresql-d1e54f5e810007bbcb3d
WITH latest_erp AS (
  SELECT *
  FROM (
    SELECT *,
          ROW_NUMBER() OVER (PARTITION BY company_email ORDER BY updated_at DESC) as rn
    FROM **FixtureVariable1**
  ) sub
  WHERE rn = 1
)

SELECT
  s.company_id             as shopify_company_id,
  s.company_name           as shopify_company_name,
  s.updated_at             as shopify_updated_at,
  s.created_at             as shopify_created_at,
  s.catalog_id_assigned    as shopify_catalog_id_assigned,
  s.catalog_title_assigned as shopify_catalog_title_assigned,

  l.group_code,
  l.group_name,

  m.message_id             as erp_message_id,
  m.company_email          as erp_company_email,
  m.line_disc              as erp_line_disc_group,
  m.updated_at             as erp_updated_at,
  m.created_at             as erp_created_at,

  CASE
    WHEN s.catalog_id_assigned = l.__destination_id AND m.line_disc = l.group_code THEN 'fixture'
    ELSE 'fixture'
  END                      as catalog_assigned

FROM latest_erp m
LEFT JOIN **FixtureVariable2** l ON m.line_disc = l.group_code
LEFT JOIN "**FixtureVariable3**" s ON s.customer_email = m.company_email
WHERE m.line_disc IS NOT NULL

-- fixture postgresql-d69f2790fbf9eb84bee6
SELECT
  CASE
    WHEN (l.line_item_price::NUMERIC - p.final_price::NUMERIC) = 0 THEN 'fixture'
    ELSE 'fixture'
  END as status,
  s.order_id,
  l.line_item_price,
  p.final_price,
  l.line_item_sku,
  sc.company_id,
  c.catalog_id_assigned,
  d.group_code
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id
LEFT JOIN __hss_msdynamicsfo_products_color_variant v ON l.line_item_sku = v.product_master_variant_id
LEFT JOIN "**FixtureVariable1**" sc ON s.order_id = sc.order_id
LEFT JOIN "**FixtureVariable2**" c on sc.company_id = c.company_id AND c.catalog_id_assigned is not null
LEFT JOIN **FixtureVariable3** d on c.catalog_id_assigned = d.__destination_id
LEFT JOIN __hss_msdynamicsfo_product_color_variant_price p 
    on (d.group_code = p.line_disc_group OR (d.group_code = 'fixture' AND p.price_group = 'fixture'))
    AND v.product_variant_id = p.variant_color_id AND v.product_size_id = p.size
WHERE s.created_at::timestamptz > '2000-01-01'::timestamptz AND (l.line_item_price::NUMERIC - p.final_price::NUMERIC) <> 0

-- fixture postgresql-d752bcb07e7e83282014
SELECT 
  c.__id                  as __from_id,
  cp.__id,
  cp.company_id           as __destination_id
FROM "__hss_shopify_customer" c
LEFT JOIN "__hss_shopify_company_to_fno_customer_v2" cp 
  ON c.customer_id = REPLACE(cp.customer_id, 'fixture', '') 
WHERE cp.__status & (2|4) = 0
AND cp.__is_valid = TRUE

-- fixture postgresql-d7db37f200dce625b972
select shopify_warehouse_id as tf_shopify_location_id
from "**FixtureVariable1**"
where fno_inventory_warehouse_id = @invent_location_id
  and allowed_sync = '1'
limit 1

-- fixture postgresql-d80b2f4adfe1c14d4fd8
SELECT 
    s.order_name,
    'fixture' || s.order_name || 'fixture' || p.gateway || 'fixture' || s.payment_gateway_names || 'fixture' || s.payment_terms_name || 'fixture' AS error_message
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_payment p 
    ON s.order_id = p.order_id 
    AND p.__destination_id IS DISTINCT FROM '{}'
WHERE 
    s.__id = @hss_id::uuid
    -- fixture
    AND CASE
        WHEN s.payment_gateway_names = 'fixture' 
            AND (p.cc_exp_year IS NOT NULL 
                AND p.cc_exp_month IS NOT NULL 
                AND p.cc_number IS NOT NULL 
                AND p.card_type IS NOT NULL 
                AND p.trans_id IS NOT NULL) 
        THEN s.payment_gateway_names
        WHEN s.payment_gateway_names in ('fixture', 'fixture')
        THEN 'fixture'
        WHEN (s.payment_gateway_names IS NULL 
              AND s.payment_terms_name IN ('fixture', 'fixture')) 
        THEN s.payment_terms_name
        ELSE p.gateway  
    END IS NULL;

-- fixture postgresql-d891a375de363c9898e5
select p.account_number, p.account_number_3rdparty, p.city_3rdparty, p.company_address2_3rdparty, p.country_3rdparty, p.postal_code_3rdparty, p.company_address1_3rdparty, p.company_name_3rdparty, p.state_3rdparty, p.cybersource_token_id 
from "**FixtureVariable1**" s
left join __hss_shopify_sales_order_shipping_metafield p on s.order_id = p.order_id and p.__destination_id is distinct from '{}'
where s.order_id = @order_id
limit 1

-- fixture postgresql-da8783bbdc3b73ad2bbe
SELECT 
  v.value          as enable_shipping_discount
FROM "**FixtureVariable1**" v
WHERE v.key = 'fixture'
AND (v.__status & (2|4)) = 0

-- fixture postgresql-dda69405df589a2597a3
SELECT
  s.__id AS hss_id,
  s.company_id,
  s.company_name,
  s.customer_email,
  s.customer_tag,
  s.__pushed_notes AS pushed_notes,
  array_to_string(array[
    'fixture' || COALESCE(s.company_name, '') || 'fixture',
    'fixture' || COALESCE(s.customer_name, '') || 'fixture',
    'fixture' || COALESCE(s.customer_id, '') || 'fixture',
    'fixture' || COALESCE(s.customer_email, '') || 'fixture',
    'fixture' || COALESCE(s.main_contact_id, '') || 'fixture',
    'fixture' || COALESCE(s.external_id, '') || 'fixture',
    'fixture' || COALESCE(s.catalog_id_assigned, '') || 'fixture',
    'fixture' || COALESCE(s.catalog_title_assigned, '') || 'fixture'
    'fixture' || COALESCE(s.customer_tag, '') || 'fixture'
  ], E'fixture') AS company_details
FROM "__hss_shopify_company_to_fno_customer_v2" s
WHERE
  (
    s.__destination_id IS NULL
    OR (s.__destination_id != '{}' AND s.__destination_id != 'fixture' AND s.__status & 1 > 0)
    OR s.__is_valid = FALSE
  )
  AND s.__status & 2 = 0
  AND s.__status & 4 = 0
  AND s.__created_at > @created_at::int8
  AND s.__first_updated_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (1800 * 1000))
  AND s.created_at::timestamptz >= '2000-01-01'
ORDER BY s.__created_at ASC
LIMIT 100;

-- fixture postgresql-de33f70a2a8d8bf92302
SELECT 
  SUM((l.line_item_quantity::numeric) * (l.line_item_price::numeric)) AS tf_total_price_ordered
FROM __hss_shopify_sales_orders o
JOIN "__hss_shopify_sales_order_lines" l ON o.order_id = l.order_id
WHERE o.order_id = @order_id

-- fixture postgresql-e165e7c7ef072b1cfaba
SELECT 
  category_name
FROM "**FixtureVariable1**"  WHERE __status = 1

-- fixture postgresql-e1b28f7f1acd55b2c600
SELECT fno_avail_value
FROM "**FixtureVariable1**"
WHERE (__status & (2|4)) = 0

-- fixture postgresql-e2ca9cc85803714245d0
select 
  p.__id as __from_id,
  p.__id,
  m.position_code as __destination_id,
  p.product_variant_id,
  p.product_size_id,
  m.position_code
from __hss_msdynamicsfo_products_color_variant p
left join __hss_variant_position_mapping m on p.product_size_id = m.size_code

-- fixture postgresql-e381693b467f17517290
SELECT
  s.__id AS __from_id,
  s.__id,
  COALESCE(st.fno_magento_method, ss.fno_magento_method) AS __destination_id,
  s.order_id,
  a.shipping_method,
  COALESCE(ss.mode_term, st.mode_term) AS ship_desc
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_addresses a
  ON s.order_id = a.order_id
LEFT JOIN __hss_shopify_sales_order_shipping_metafield sm
  ON a.order_id = sm.order_id
  AND sm.__destination_id IS DISTINCT FROM '{}'
LEFT JOIN __hss_shipping_method_mapping ss
  ON a.shipping_method = ss.shopify_method_code and ss.allowed_sync = '1'
LEFT JOIN __hss_tp_shipping_method_mapping st
  ON a.shipping_method = st.shopify_method_code
  and st.allowed_sync = '1'
  AND (st.thirdparty = sm.carrier OR st.thirdparty = sm.carrier_mycollect)

-- fixture postgresql-e3db81449d01cc4e5532
select
  c.company_id,
  c.company_email,
  c.company_name,
  c.line_disc,
  c.message_id
from __hss_hexasync_catalog_assignment_not_synced_notification n  
left join __hss_msdynamicsfo_assign_catalog_to_companies c on n.company_id = c.company_id
where n.__id = @__id

-- fixture postgresql-e6055b39bf760a8a208e
select 
  p.__id as __from_id,
  p.__id,
  p.__destination_id,
  v.product_variant_id,
  p.product_name,
  v.product_master_number,
  v.product_name,
  v.product_size_id,
  v.product_variant_number,
  v.product_master_variant_id
from __hss_msdynamicsfo_products_color p
left join __hss_msdynamicsfo_products_color_variant v on p.product_variant_id = v.product_variant_id

-- fixture postgresql-e7a934fd891c550ccf04
SELECT
  s.__id as __from_id,
  s.__id,
  m.warehouse_code as __destination_id,
  s.invent_location_id,
  m.warehouse_code
FROM __hss_msfo_stock_level s
LEFT JOIN __hss_warehouses_mapping m on s.invent_location_id = m.fno_warehouse_id

-- fixture postgresql-eaf7f90b86893e8439cd
select 
  c.__id as id  
from  "__hss_shopify_company_to_fno_customer_v2" c
where REPLACE(c.customer_id, 'fixture', '') = @customer_id and  c.__status & (2|4) = 0

-- fixture postgresql-eb0df38bc3864da21cef
select
  c.customer_id as target_customer_id
from __hss_msdynamicsfo_update_customer_metafield m
left join **FixtureVariable1** c on m.company_email = c.email
where m.__id = @__id

-- fixture postgresql-eb25edc8bf0c847e0308
update __hss_msdynamicsfo_products_color_variant
set __status = 3
where product_master_variant_id = @product_master_variant_id
returning product_master_variant_id;

-- fixture postgresql-ebe47bbe58feea0f76b2
select
  case when total_variant_removed.total = total_variant.total then 'fixture' else 'fixture' end as is_archived_product
from (select count(*) as total, product_variant_id	
from __hss_msdynamicsfo_products_b2b_ecom
where (__status = 2 or __status = 3)
group by product_variant_id) as total_variant_removed
left join (select count(*) as total, product_variant_id			
from __hss_msdynamicsfo_products_b2b_ecom
group by product_variant_id) as total_variant on total_variant_removed.product_variant_id = total_variant.product_variant_id
where total_variant.product_variant_id = @product_variant_id

-- fixture postgresql-ec4c36284bf395b7c5f2
SELECT json_agg(json_build_object('fixture', avail_date, 'fixture', quantity)) AS data
FROM __hss_msfo_stock_level
WHERE 
  avail_date is not null 
  and invent_location_id = @invent_location_id 
  and __source_id = @product_color_variant_stock_id 
  and quantity is not null 
  and avail_date is distinct from 'fixture'
  and message_status = 'fixture'
  and (__status & 2) = 0

-- fixture postgresql-ec640e41a370f310496b
select p.account_number, p.account_number_3rdparty, p.city_3rdparty, p.company_address2_3rdparty, p.country_3rdparty, p.postal_code_3rdparty, p.company_address1_3rdparty, p.company_name_3rdparty, p.state_3rdparty, p.cybersource_token_id 
from "__hss_shopify_sales_orders" s
left join __hss_shopify_sales_order_shipping_metafield p on s.order_id = p.order_id
where s.order_id = @order_id
limit 1

-- fixture postgresql-ecb9df74ecea16a34d9d
select a.shipping_address_province_code as shipping_state_code, 
       c.country_code as shipping_country_code, 
       s.billing_address_province_code as billing_state_code, 
       d.country_code as billing_country_code
from "__hss_shopify_sales_orders" s
left join __hss_shopify_sales_order_addresses a on s.order_id = a.order_id
left join __hss_msdynamicsfo_country c on a.shipping_address_country_code = c.iso_code
left join __hss_msdynamicsfo_country d on s.billing_address_country_code = d.iso_code
where s.order_id = @order_id

-- fixture postgresql-ed0c28dfeade377332c4
select 
  p.__id as __from_id,
  p.__id,
  b.product_variant_id as __destination_id,
  p.product_variant_id,
  p.item_status,
  b.product_variant_id as b_product_variant_id
from __hss_msdynamicsfo_products_color p
left join __hss_msdynamicsfo_products_b2b_ecom b on p.product_variant_id = b.product_variant_id 
where b.product_variant_id is not null

-- fixture postgresql-ede2d23db2d27a106afb
select to_char(to_timestamp(c.updated_at_line,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from __hss_msdynamicsfo_shipment_line_item c
order by c.updated_at_line desc
limit 1;

-- fixture postgresql-ef56d9a8540a6c1cb90c
SELECT 
    s.order_name,
    CASE 
        WHEN NOT EXISTS (
            SELECT 1 
            FROM __hss_shopify_sales_order_payment p
            LEFT JOIN __hss_shipment_method_mapping ss ON p.gateway = ss.shopify_shipment_id
            WHERE p.order_id = s.order_id 
              AND (
                (
                  s.payment_gateway_names is null 
                  and s.payment_terms_name in ('fixture', 'fixture')
                )
                or ss.fno_shipment_code IS NOT NULL
              )
        ) 
        THEN 'fixture' || s.order_name || 'fixture'
        ELSE ''
    END AS error_message_missing_shipment_code
FROM __hss_shopify_sales_orders s
WHERE s.__id = @hss_id::uuid;

-- fixture postgresql-f09d441b75d323dafb5f
SELECT
  s.__id as __from_id,
  s.__id,
  s.order_id, s.payment_gateway_names, p.gateway,
  CASE
    WHEN s.payment_gateway_names = 'fixture' and (p.cc_exp_year is not null and p.cc_exp_month is not null and p.cc_number is not null and p.card_type is not null and p.trans_id is not null) THEN
      s.payment_gateway_names
    WHEN s.payment_gateway_names = 'fixture' THEN
      s.payment_gateway_names
    WHEN s.payment_gateway_names = 'fixture' THEN
      'fixture'
    WHEN (s.payment_gateway_names is null and (s.payment_terms_name = 'fixture' or s.payment_terms_name = 'fixture')) THEN
      s.payment_terms_name
  END as __destination_id
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_payment p on s.order_id = p.order_id
LEFT JOIN __hss_shopify_sales_order_payment_gateway g on s.order_id = g.order_id and p.gateway = g.payment_gateway_names and g.__destination_id is distinct from '{}'

-- fixture postgresql-f171085eefee71ad910c
SELECT TO_CHAR(LEAST(COALESCE(p.updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz) - INTERVAL 'fixture', 'fixture') AS updated_at
from __hss_shopify_sales_orders p
where p.updated_at IS NOT NULL
  AND p.updated_at != ''
order by p.updated_at desc
limit 1;

-- fixture postgresql-f201fd5401a5c01fcec3
SELECT
    distinct
  s.__id as __from_id,
  s.__id,
  v.item_bar_code as __destination_id
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_lines l ON s.order_id = l.order_id
LEFT JOIN __hss_warehouses_mapping m
  on coalesce(nullif(l.line_item_origin_location_id, ''), s.location) = m.shopify_warehouse_code
LEFT JOIN __hss_msfo_stock_level v on
  l.line_item_sku = v.product_color_variant_id
  and m.fno_warehouse_id = v.invent_location_id

-- fixture postgresql-f3a8daf49ccbd025c850
SELECT 
  v.value          as enable_shipping_discount
FROM "__hss_pgdb_profile_settings" v
WHERE v.key = 'fixture'
AND (v.__status & (2|4)) = 0

-- fixture postgresql-f61f832c0e5f35bc4a5d
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-f62337d729360d43ee87
select 
  p.__id as __from_id,
  p.__id,
  p.__destination_id,
  p.product_master_number,
  c.product_number,
  C.product_category_name
from __hss_msdynamicsfo_products_color p
left join __hss_msdynamicsfo_product_category c on p.product_master_number = c.product_number

-- fixture postgresql-f69e4cb4f18146d20098
select * from (SELECT
  s.__id as __from_id,
  s.__id,
  CASE
    WHEN g.payment_gateway_names = 'fixture' and sm.cybersource_token_id is not null THEN
      sm.cybersource_token_id
    WHEN g.payment_gateway_names = 'fixture' THEN
      s.order_id
    WHEN g.payment_gateway_names = 'fixture' THEN
      s.order_id
    WHEN (s.payment_gateway_names is null and (s.payment_terms_name = 'fixture' or s.payment_terms_name = 'fixture')) then 
      s.order_id       
  END as __destination_id,
  s.order_id,
  sm.cybersource_token_id
FROM __hss_shopify_sales_orders s
LEFT JOIN __hss_shopify_sales_order_payment_gateway g on s.order_id = g.order_id and g.__destination_id is distinct from '{}'
LEFT JOIN __hss_shopify_sales_order_shipping_metafield sm ON s.order_id = sm.order_id) as t where t.__destination_id is not null

-- fixture postgresql-f83d68770e2fc60aa384
SELECT DISTINCT
  g.__destination_id as price_list_gid, split_part(g.__destination_id, '/', -1) as price_list_id, p.line_disc_group
FROM __hss_msdynamicsfo_product_color_variant_price p
LEFT JOIN **FixtureVariable1** g ON p.line_disc_group = g.group_code
WHERE p.line_disc_group = @line_disc_group

-- fixture postgresql-f8fa46557b0ff8004878
select to_char(to_timestamp(c.created_at,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from "__hss_msdfo_order_messages" c
order by c.created_at desc
limit 1;

-- fixture postgresql-fc05e015f662b63c2c40
select shopify_warehouse_id
from __hss_location_mapping
where 
  fno_warehouse_id = @location_id
  and allowed_sync = '1'
limit 1;

-- fixture postgresql-fce1d8d81b831cdf3531
SELECT 
 COALESCE(
      r.fno_category,
      (
          SELECT v.value
          FROM "**FixtureVariable1**" v
          WHERE v.key = 'fixture'
            AND (v.__status & (2|4)) = 0
          LIMIT 1
      )
  ) AS tf_order_category
FROM
  "**FixtureVariable2**" c 
LEFT JOIN "**FixtureVariable3**" r ON c.company_id = r.shopify_company_id AND (r.__status & (2|4)) = 0
WHERE c.order_id = @order_id and (c.__status & (2|4)) = 0

-- fixture postgresql-fdf564b4edeee7cea8de
update __hss_msdynamicsfo_product_color_variant_price
set __status = 1
where __status = 0
returning __status;

