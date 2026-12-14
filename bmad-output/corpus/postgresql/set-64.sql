-- fixture postgresql-0a9d110882e31fdd7166
select
  -- fixture
  -- fixture
  case when @product_role <> 'fixture'
        and lower(btrim(coalesce(si.value, ''))) = 'fixture'
        and (coalesce(p.title, '') <> @desired_title
             or upper(btrim(coalesce(p.status, ''))) <> @desired_status)
       then 'fixture' else 'fixture' end as product_update_needed,
  -- fixture
  -- fixture
  -- fixture
  case when @product_role <> 'fixture'
       and ((lower(btrim(coalesce(sp.value, ''))) = 'fixture'
             and @desired_price::numeric > 0
             and coalesce(nullif(btrim(coalesce(v.price, '')), ''), '1')::numeric <> @desired_price::numeric)
         or (lower(btrim(coalesce(si.value, ''))) = 'fixture'
             and btrim(@desired_barcode) <> ''
             and btrim(coalesce(v.barcode, '')) <> btrim(@desired_barcode)))
       then 'fixture' else 'fixture' end as variant_update_needed,
  -- fixture
  -- fixture
  case when @product_role <> 'fixture'
        and lower(btrim(coalesce(sp.value, ''))) = 'fixture'
        and @desired_price::numeric > 0
       then 'fixture' else 'fixture' end as send_price,
  case when @product_role <> 'fixture'
        and lower(btrim(coalesce(si.value, ''))) = 'fixture'
        and btrim(@desired_barcode) <> ''
       then 'fixture' else 'fixture' end as send_barcode
from "__hss_shp_product_variant" v
left join "__hss_shp_product" p
  on p.id::text = v.product_id::text
 and (p.__status & 2) = 0
left join "__hss_nhanh_shp_profile_settings" si
  on si.key = 'fixture'
 and (si.__status & 2) = 0
left join "__hss_nhanh_shp_profile_settings" sp
  on sp.key = 'fixture'
 and (sp.__status & 2) = 0
where v.id = @shopify_variant_id
  and (v.__status & 2) = 0
limit 1

-- fixture postgresql-128fce0e7c28c139d539
SELECT __id AS product_id 
FROM __hss_shp_product_header 
WHERE id = @product_id 
LIMIT 1;

-- fixture postgresql-1343e1c716da254697e6
SELECT
  COALESCE(
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    (
      SELECT wm.nhanh_depot_id
      FROM "__hss_shp_fulfillment_order" fo
      JOIN "__hss_nhanh_shp_warehouse_mappings" wm
        ON wm.shopify_location_id::text = fo.assigned_location_id::text
       AND (wm.__status & (2|4)) = 0
      WHERE fo.order_id::text = o.id::text
        AND COALESCE(fo.assigned_location_id, '') <> ''
        AND COALESCE(fo.status, '') <> 'fixture'
        AND (fo.__status & 2) = 0
      ORDER BY fo.created_at
      LIMIT 1
    ),
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    (
      SELECT wm.nhanh_depot_id
      FROM "__hss_shp_order_fulfillment" f
      JOIN "__hss_nhanh_shp_warehouse_mappings" wm
        ON wm.shopify_location_id::text = f.location_id::text
       AND (wm.__status & (2|4)) = 0
      WHERE f.order_id::text = o.id::text
        AND COALESCE(f.location_id, '') <> ''
        AND (f.__status & 2) = 0
      ORDER BY f.created_at
      LIMIT 1
    ),
    -- fixture
    -- fixture
    btrim(COALESCE(s_depot.value, ''))
  ) AS tf_nhanh_depot_id,
  btrim(COALESCE(s_type.value, '')) AS tf_nhanh_order_type,
  btrim(COALESCE(s_source.value, '')) AS tf_nhanh_order_source_name,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT CASE
             WHEN COUNT(*) = 0 THEN ''
             WHEN COUNT(*) = 1 AND MIN(d.value_type) = 'fixture' THEN 'fixture'
             ELSE 'fixture'
           END
    FROM "__hss_shp_order_discount" d
    WHERE d.order_id::text = o.id::text
      AND d.target_type = 'fixture'
      AND d.target_selection = 'fixture'
      AND (d.__status & 2) = 0
  ) AS tf_nhanh_discount_type,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT CASE
             WHEN COUNT(*) = 0 THEN 0
             WHEN COUNT(*) = 1 AND MIN(d.value_type) = 'fixture'
               THEN MAX(COALESCE(d.value_percentage, '1')::numeric)
             ELSE ROUND(SUM(CASE
                              WHEN d.value_type = 'fixture'
                                THEN COALESCE(d.value_amount, '1')::numeric
                              ELSE 0
                            END), 0)
           END
    FROM "__hss_shp_order_discount" d
    WHERE d.order_id::text = o.id::text
      AND d.target_type = 'fixture'
      AND d.target_selection = 'fixture'
      AND (d.__status & 2) = 0
  ) AS tf_nhanh_discount_amount,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  '1' AS tf_nhanh_price_vat_mode,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(o.total_shipping_price, '')), ''), '1')::numeric, 0)
    AS tf_nhanh_customer_ship_fee,
  lower(btrim(COALESCE(s_enabled.value, ''))) AS tf_order_sync_enabled
FROM "__hss_shp_order" o
LEFT JOIN "__hss_nhanh_shp_profile_settings" s_depot
  ON s_depot.key = 'fixture'
LEFT JOIN "__hss_nhanh_shp_profile_settings" s_type
  ON s_type.key = 'fixture'
LEFT JOIN "__hss_nhanh_shp_profile_settings" s_source
  ON s_source.key = 'fixture'
LEFT JOIN "__hss_nhanh_shp_profile_settings" s_enabled
  ON s_enabled.key = 'fixture'
WHERE o.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-1821eda270b8ab1830d7
SELECT TRIM(BOTH 'fixture' FROM TO_JSON(LEAST(COALESCE(p.updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz))::varchar) AS last_updated_at
FROM __hss_shp_customer_header p
ORDER BY p.updated_at desc
LIMIT 1;

-- fixture postgresql-19613262a5b966a5f9c4
SELECT __id
FROM __hss_shp_product_metafield 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND owner_id = @product_id;
SELECT __id
FROM __hss_shp_product_media 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND product_id = @product_id;
SELECT __id
FROM __hss_shp_product_option 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND product_id = @product_id;

-- fixture postgresql-1c28ab4263bdba8e1760
select count(*) as nhanh_duplicate_count
from "**FixtureVariable1**"
where lower(btrim(name)) = lower(btrim(@depot_name))
  and (__status & 2) = 0

-- fixture postgresql-1d41776d099715f2cd09
select lower(btrim(coalesce(value, ''))) as create_enabled
from "__hss_nhanh_shp_profile_settings"
where key = 'fixture'
  and (__status & 2) = 0
limit 1

-- fixture postgresql-21bfe168ab1065cda41e
SELECT
  pm.shopify_variant_id,
  pm.shopify_variant_admin_graphql_api_id AS shopify_variant_gid,
  pm.sku,
  li.name AS line_name,
  (COALESCE(li.quantity, '1')::numeric - COALESCE(li.return_quantity, '1')::numeric) AS quantity,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN btrim(COALESCE(li.price_vat_mode, '')) = '1'
      THEN COALESCE(
             NULLIF(btrim(COALESCE(li.price_after_vat, '')), '')::numeric,
             ROUND(COALESCE(li.price, '1')::numeric
                   * (1 + COALESCE(NULLIF(btrim(COALESCE(li.vat_percent, '')), ''), '1')::numeric
                          / 100), 0)
           )
    ELSE COALESCE(li.price, '1')::numeric
  END AS price,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(li.vat_percent, '')), ''), '1')::numeric / 100, 6)
    AS vat_rate,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN btrim(COALESCE(li.price_vat_mode, '')) = '1' THEN 0
    ELSE ROUND(
      GREATEST(COALESCE(li.price, '1')::numeric
               - COALESCE(li.discount, '1')::numeric, 0)
      * (COALESCE(li.quantity, '1')::numeric
         - COALESCE(li.return_quantity, '1')::numeric)
      * COALESCE(NULLIF(btrim(COALESCE(li.vat_percent, '')), ''), '1')::numeric / 100
    , 0)
  END AS vat_amount
FROM "**FixtureVariable1**" li
LEFT JOIN "**FixtureVariable2**" pm
  ON pm.nhanh_product_id::text = li.product_id::text
 AND (pm.__status & (2|4)) = 0
WHERE li.order_id::text = @order_id
  AND (COALESCE(li.quantity, '1')::numeric - COALESCE(li.return_quantity, '1')::numeric) > 0

-- fixture postgresql-22a8a3fc952b62659dd3
SELECT __id
FROM __hss_shp_order
WHERE __status & 2 != 2
  AND id = @order_id;
SELECT __id
FROM __hss_shp_order_line_item
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_order_fulfillment
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_fulfillment_order
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_order_discount
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_order_transaction
WHERE __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-2826e8db9f85871d10e4
select
  coalesce(om.mapping_key, '')                 as mapping_key,
  coalesce(om.nhanh_order_id, '')              as nhanh_order_id,
  lower(btrim(coalesce(om.origin_system, '')))  as origin_system,
  coalesce(nho.status, '')                     as nhanh_status,
  coalesce(o.display_fulfillment_status, '')   as order_fulfillment_status,
  lower(btrim(coalesce(s.value, '')))          as status_sync_enabled
from "__hss_shp_order_fulfillment" f
left join "__hss_shp_order" o
  on o.id::text = f.order_id::text
left join "__hss_nhanh_shp_order_mappings" om
  on om.shopify_order_id::text = f.order_id::text
 and (om.__status & (2|4)) = 0
left join "__hss_nhanh_orders" nho
  on nho.order_id::text = om.nhanh_order_id::text
 and (nho.__status & (2|4)) = 0
left join "__hss_nhanh_shp_profile_settings" s
  on s.key = 'fixture'
where f.id = @fulfillment_id
limit 1

-- fixture postgresql-2d408c99bfe8f7ddc1fa
SELECT (((EXTRACT(hour from (now() at time zone 'fixture')) >= 22) OR (EXTRACT(hour from (now() at time zone 'fixture')) < 2)) AND NOW() > @next_full_pull::timestamptz)::varchar AS can_full_pull

-- fixture postgresql-2e7a8beabda4556ed4b1
SELECT __id
FROM __hss_shp_product_variant_metafield 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND owner_id = @variant_id;
SELECT __id
FROM __hss_shp_product_variant_media 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND variant_id = @variant_id;

-- fixture postgresql-34d05813b253e945e00d
SELECT (NOT EXISTS(SELECT 1 FROM __hss_shp_inventory_level LIMIT 1))::varchar AS is_full_pull

-- fixture postgresql-4392daee906e71dc7ee1
select product_id, code, name, barcode
from "**FixtureVariable1**"
where code = @shopify_sku
  and (__status & 2) = 0
limit 2

-- fixture postgresql-45bf931f0da14a0907be
SELECT
  o.__id AS __from_id,
  o.__id,
  NULL::text AS __destination_id
FROM "__hss_shp_order" o
WHERE COALESCE(
        NULLIF(btrim(COALESCE(o.shipping_address_name, '')), ''),
        NULLIF(btrim(COALESCE(o.customer_display_name, '')), ''),
        NULLIF(btrim(COALESCE(o.billing_address_name, '')), '')
      ) IS NOT NULL

-- fixture postgresql-4c396b8c4d25c3603348
SELECT
  i.__id AS __from_id,
  i.__id,
  wm.shopify_location_id AS __destination_id
FROM "__hss_nhanh_inventory_depots" i
LEFT JOIN "__hss_nhanh_shp_warehouse_mappings" wm
  ON wm.nhanh_depot_id::text = i.depot_id::text AND (wm.__status & (2|4)) = 0

-- fixture postgresql-51178a3fc398d73c03e0
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
WITH me AS (
  SELECT
    p.product_id,
    CASE WHEN btrim(COALESCE(p.parent_id, '')) ~ 'fixture'
         THEN btrim(p.parent_id)::bigint
         ELSE 0 END AS parent_ref
  FROM "__hss_nhanh_products" p
  WHERE p.product_id::text = @product_id
    AND (p.__status & (2|4)) = 0
  LIMIT 1
),
fam AS (
  SELECT
    CASE WHEN me.parent_ref > 0
         THEN me.parent_ref::text
         ELSE btrim(me.product_id) END AS family_id
  FROM me
),
children AS (
  SELECT c.*
  FROM "__hss_nhanh_products" c, fam
  WHERE btrim(COALESCE(c.parent_id, '')) ~ 'fixture'
    AND btrim(c.parent_id)::bigint > 0
    AND btrim(c.parent_id)::bigint::text = fam.family_id
    AND (c.__status & (2|4)) = 0
    AND btrim(COALESCE(c.code, '')) <> ''
),
child_attrs AS (
  SELECT
    ch.product_id,
    a.ord,
    btrim(COALESCE(a.elem->>'fixture', ''))  AS opt_name,
    btrim(COALESCE(a.elem->>'fixture', '')) AS opt_value
  FROM children ch
  CROSS JOIN LATERAL jsonb_array_elements(
    CASE WHEN btrim(COALESCE(ch.attributes, '')) LIKE '{}'
         THEN ch.attributes::jsonb
         ELSE '{}'::jsonb END
  ) WITH ORDINALITY AS a(elem, ord)
  WHERE a.ord <= 3
),
usable_attrs AS (
  SELECT * FROM child_attrs WHERE opt_name <> '' AND opt_value <> ''
),
common_options AS (
  SELECT ua.opt_name, MIN(ua.ord) AS pos
  FROM usable_attrs ua
  GROUP BY ua.opt_name
  HAVING COUNT(DISTINCT ua.product_id) = (SELECT COUNT(*) FROM children)
     AND (SELECT COUNT(*) FROM children) > 0
)
SELECT
  ch.product_id AS nhanh_product_id,
  ch.code       AS sku,
  COALESCE(NULLIF(btrim(COALESCE(ch.name, '')), ''), ch.code) AS variant_name,
  btrim(COALESCE(ch.barcode, '')) AS barcode,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  GREATEST(
    ROUND(
      CASE
        WHEN btrim(COALESCE(ch.price_vat_mode, '')) = '1'
         AND COALESCE(NULLIF(btrim(COALESCE(ch.price_retail_vat, '')), ''), '1')::numeric > 0
         AND COALESCE(NULLIF(btrim(COALESCE(ch.price_retail_vat, '')), ''), '1')::numeric <= 100
        THEN COALESCE(NULLIF(btrim(COALESCE(ch.price_retail, '')), ''), '1')::numeric
             * (1 + COALESCE(NULLIF(btrim(COALESCE(ch.price_retail_vat, '')), ''), '1')::numeric / 100)
        ELSE COALESCE(NULLIF(btrim(COALESCE(ch.price_retail, '')), ''), '1')::numeric
      END
    , 2)
  , 0)::text AS price,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN EXISTS (SELECT 1 FROM common_options)
    THEN (
      SELECT jsonb_agg(
               jsonb_build_object('fixture', ua.opt_name, 'fixture', ua.opt_value)
               ORDER BY co.pos
             )::text
      FROM usable_attrs ua
      JOIN common_options co ON co.opt_name = ua.opt_name
      WHERE ua.product_id = ch.product_id
    )
    ELSE jsonb_build_array(
           jsonb_build_object('fixture', 'fixture', 'fixture', ch.code)
         )::text
  END AS option_values_json
FROM children ch
ORDER BY ch.code

-- fixture postgresql-520fbb1bb528a83f4337
select
  om.mapping_key,
  om.origin_system,
  om.nhanh_order_id,
  coalesce(nho.status, '') as nhanh_status
from "**FixtureVariable1**" om
left join "**FixtureVariable2**" nho
  on nho.order_id::text = om.nhanh_order_id::text
 and (nho.__status & (2|4)) = 0
where om.shopify_order_id = @shopify_order_id
  and (om.__status & 2) = 0
limit 1

-- fixture postgresql-522085f21bc697f2ff46
select count(*) as nhanh_duplicate_count
from "__hss_nhanh_depots"
where lower(btrim(name)) = lower(btrim(@depot_name))
  and (__status & 2) = 0

-- fixture postgresql-548551d23489fa0085dc
SELECT CASE
         WHEN COUNT(*) = 0 THEN '1'
         ELSE LEAST(
                MAX(CASE WHEN btrim(COALESCE(p.updated_at, '')) ~ 'fixture'
                         THEN btrim(p.updated_at)::bigint END),
                NULLIF(btrim(COALESCE(@last_pull_time, '')), '')::bigint
              )::text
       END AS effective_from
FROM "__hss_nhanh_customers" p
WHERE (p.__status & 2) = 0

-- fixture postgresql-556d965ac9f0a3c7664f
SELECT
  pm.shopify_inventory_item_id AS tf_shopify_inventory_item_id,
  pm.shopify_variant_id AS tf_shopify_variant_id,
  pm.sku AS tf_sku
FROM "__hss_nhanh_inventory_depots" i
LEFT JOIN "__hss_nhanh_products" p
  ON p.product_id::text = i.product_id::text
LEFT JOIN "__hss_nhanh_shp_product_mappings" pm
  ON pm.sku = p.code AND (pm.__status & (2|4)) = 0
WHERE i.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-59fde1138bd6b76db958
select
  om.mapping_key,
  om.origin_system,
  om.shopify_order_id,
  om.shopify_order_name,
  coalesce(so.cancelled_at, '') as shopify_cancelled_at
from "**FixtureVariable1**" om
left join "**FixtureVariable2**" so
  on so.id::text = om.shopify_order_id::text
 and (so.__status & (2|4)) = 0
where om.nhanh_order_id = @nhanh_order_id
  and (om.__status & 2) = 0
limit 1

-- fixture postgresql-5b59cc09bc7b9054379b
SELECT
  o.__id AS __from_id,
  li.__id,
  pm.nhanh_product_id AS __destination_id
FROM "__hss_shp_order" o
LEFT JOIN "__hss_shp_order_line_item" li
  ON li.order_id::text = o.id::text
 AND COALESCE(li.current_quantity, li.quantity)::numeric > 0
LEFT JOIN "__hss_nhanh_shp_product_mappings" pm
  ON pm.shopify_variant_id::text = li.variant_id::text
 AND (pm.__status & (2|4)) = 0

-- fixture postgresql-5d3b0c63ecbf035b5349
SELECT
  i.__id AS __from_id,
  i.__id,
  wm.shopify_location_id AS __destination_id
FROM "**FixtureVariable1**" i
LEFT JOIN "**FixtureVariable2**" wm
  ON wm.nhanh_depot_id::text = i.depot_id::text AND (wm.__status & (2|4)) = 0

-- fixture postgresql-5d93a275392852e068a6
SELECT
  o.__id AS __from_id,
  li.__id,
  pm.shopify_variant_id AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" li
  ON li.order_id::text = o.order_id::text
 AND (COALESCE(li.quantity, '1')::numeric - COALESCE(li.return_quantity, '1')::numeric) > 0
LEFT JOIN "**FixtureVariable3**" pm
  ON pm.nhanh_product_id::text = li.product_id::text
 AND (pm.__status & (2|4)) = 0

-- fixture postgresql-5f4d701db56c84cdc9ee
SELECT __id
FROM __hss_shp_order_line_item
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_order_fulfillment
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_fulfillment_order
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_order_discount
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_order_transaction
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-60210c2828acd9a32d54
select product_id, code, name, barcode
from "__hss_nhanh_products"
where code = @shopify_sku
  and (__status & 2) = 0
limit 2

-- fixture postgresql-65bd6bdc45285a8a8310
WITH me AS (
  SELECT
    p.product_id,
    p.code,
    p.name,
    p.status,
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    CASE WHEN btrim(COALESCE(p.parent_id, '')) ~ 'fixture'
         THEN btrim(p.parent_id)::bigint
         ELSE 0 END AS parent_ref
  FROM "__hss_nhanh_products" p
  WHERE p.__id = uuid(@__id)
  LIMIT 1
),
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
fam AS (
  SELECT
    CASE WHEN me.parent_ref > 0
         THEN me.parent_ref::text
         ELSE btrim(me.product_id) END AS family_id,
    me.*
  FROM me
),
-- fixture
-- fixture
-- fixture
children AS (
  SELECT c.product_id, c.code, c.attributes
  FROM "__hss_nhanh_products" c, fam
  WHERE btrim(COALESCE(c.parent_id, '')) ~ 'fixture'
    AND btrim(c.parent_id)::bigint > 0
    AND btrim(c.parent_id)::bigint::text = fam.family_id
    AND (c.__status & (2|4)) = 0
    AND btrim(COALESCE(c.code, '')) <> ''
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
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
existing_product AS (
  SELECT v.product_id, COUNT(DISTINCT v.sku) AS matched_skus
  FROM "__hss_shp_product_variant" v
  JOIN children ch ON ch.code = v.sku
  WHERE (v.__status & 2) = 0
    AND btrim(COALESCE(v.product_id, '')) <> ''
  GROUP BY v.product_id
),
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
child_attrs AS (
  SELECT
    ch.product_id,
    a.ord,
    btrim(COALESCE(a.elem->>'fixture', ''))  AS opt_name,
    btrim(COALESCE(a.elem->>'fixture', '')) AS opt_value
  FROM children ch
  CROSS JOIN LATERAL jsonb_array_elements(
    CASE WHEN btrim(COALESCE(ch.attributes, '')) LIKE '{}'
         THEN ch.attributes::jsonb
         ELSE '{}'::jsonb END
  ) WITH ORDINALITY AS a(elem, ord)
  WHERE a.ord <= 3
),
usable_attrs AS (
  SELECT * FROM child_attrs
  WHERE opt_name <> '' AND opt_value <> ''
),
-- fixture
-- fixture
-- fixture
-- fixture
common_options AS (
  SELECT ua.opt_name, MIN(ua.ord) AS pos
  FROM usable_attrs ua
  GROUP BY ua.opt_name
  HAVING COUNT(DISTINCT ua.product_id) = (SELECT COUNT(*) FROM children)
     AND (SELECT COUNT(*) FROM children) > 0
),
option_json AS (
  SELECT jsonb_agg(
           jsonb_build_object(
             'fixture', co.opt_name,
             'fixture', (
               SELECT jsonb_agg(DISTINCT jsonb_build_object('fixture', ua.opt_value))
               FROM usable_attrs ua
               WHERE ua.opt_name = co.opt_name
             )
           )
           ORDER BY co.pos
         ) AS options
  FROM common_options co
),
-- fixture
-- fixture
-- fixture
fallback_json AS (
  SELECT jsonb_build_array(
           jsonb_build_object(
             'fixture', 'fixture',
             'fixture', (
               SELECT jsonb_agg(jsonb_build_object('fixture', ch.code) ORDER BY ch.code)
               FROM children ch
             )
           )
         ) AS options
)
SELECT
  fam.family_id AS tf_family_product_id,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN fam.parent_ref > 0                    THEN 'fixture'
    WHEN (SELECT COUNT(*) FROM children) > 0   THEN 'fixture'
    ELSE 'fixture'
  END AS tf_product_role,
  (SELECT COUNT(*) FROM children)::text AS tf_child_count,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  COALESCE(
    NULLIF(btrim(COALESCE(pm.shopify_product_id, '')), ''),
    (SELECT e.product_id FROM existing_product e
      WHERE (SELECT COUNT(*) FROM existing_product) = 1),
    ''
  ) AS tf_family_shopify_product_id,
  -- fixture
  -- fixture
  -- fixture
  (SELECT COUNT(*) FROM existing_product)::text
    AS tf_family_existing_product_count,
  -- fixture
  -- fixture
  -- fixture
  COALESCE(NULLIF(btrim(COALESCE(fp.name, '')), ''), fp.code, '') AS tf_family_title,
  -- fixture
  -- fixture
  -- fixture
  COALESCE(btrim(COALESCE(fp.code, '')), '') AS tf_family_code,
  CASE WHEN btrim(COALESCE(fp.status, '')) = '1' THEN 'fixture' ELSE 'fixture' END
    AS tf_family_status,
  CASE
    WHEN (SELECT COUNT(*) FROM children) = 0 THEN ''
    WHEN (SELECT options FROM option_json) IS NOT NULL
      THEN (SELECT options FROM option_json)::text
    ELSE (SELECT options FROM fallback_json)::text
  END AS tf_shopify_product_options,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE WHEN (SELECT options FROM option_json) IS NOT NULL
       THEN 'fixture' ELSE 'fixture' END AS tf_option_scheme
FROM fam
LEFT JOIN "__hss_nhanh_products" fp
  ON fp.product_id::text = fam.family_id
 AND (fp.__status & (2|4)) = 0
LEFT JOIN "__hss_nhanh_shp_product_mappings" pm
  ON pm.nhanh_product_id::text = fam.family_id
 AND (pm.__status & (2|4)) = 0
LIMIT 1

-- fixture postgresql-678efb25c6322c463714
select
  coalesce(om.mapping_key, '')                 as mapping_key,
  coalesce(om.nhanh_order_id, '')              as nhanh_order_id,
  lower(btrim(coalesce(om.origin_system, '')))  as origin_system,
  coalesce(nho.status, '')                     as nhanh_status,
  coalesce(o.display_fulfillment_status, '')   as order_fulfillment_status,
  lower(btrim(coalesce(s.value, '')))          as status_sync_enabled
from "**FixtureVariable1**" f
left join "**FixtureVariable2**" o
  on o.id::text = f.order_id::text
left join "**FixtureVariable3**" om
  on om.shopify_order_id::text = f.order_id::text
 and (om.__status & (2|4)) = 0
left join "**FixtureVariable4**" nho
  on nho.order_id::text = om.nhanh_order_id::text
 and (nho.__status & (2|4)) = 0
left join "**FixtureVariable5**" s
  on s.key = '**FixtureVariable6**'
where f.id = @fulfillment_id
limit 1

-- fixture postgresql-6d58fb965032a53235f3
SELECT
  pm.nhanh_product_id,
  pm.nhanh_product_name,
  pm.sku,
  li.name AS line_name,
  COALESCE(li.current_quantity, li.quantity)::numeric AS quantity,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  COALESCE(li.original_unit_price, '1')::numeric AS price,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN COALESCE(li.quantity, '1')::numeric > 0
      THEN ROUND(
             COALESCE(li.total_discount, '1')::numeric
             * (COALESCE(li.current_quantity, li.quantity)::numeric
                / COALESCE(li.quantity, '1')::numeric),
             0)
    ELSE 0
  END AS discount,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(li.tax_rate_percentage, '')), ''), '1')::numeric, 2) AS vat
FROM "__hss_shp_order_line_item" li
LEFT JOIN "__hss_nhanh_shp_product_mappings" pm
  ON pm.shopify_variant_id::text = li.variant_id::text
 AND (pm.__status & (2|4)) = 0
WHERE li.order_id::text = @id
  AND COALESCE(li.current_quantity, li.quantity)::numeric > 0

-- fixture postgresql-6f602ac1fb1b529364b7
SELECT __id AS customer_id 
FROM __hss_shp_customer_header 
WHERE id = @customer_id 
LIMIT 1;

-- fixture postgresql-73080c8e101e5a5576c9
select count(*) as shopify_duplicate_count
from "__hss_shp_product_variant"
where sku = @shopify_sku
  and (__status & 2) = 0

-- fixture postgresql-778df6ccdabcf5d894b3
select shopify_customer_id, shopify_customer_admin_graphql_api_id, link_origin
from "**FixtureVariable1**"
where nhanh_customer_id = @nhanh_customer_id
  and (__status & 2) = 0
limit 1

-- fixture postgresql-7884acaebd9786c7e52a
SELECT
  o.__id AS __from_id,
  li.__id,
  pm.shopify_variant_id AS __destination_id
FROM "__hss_nhanh_orders" o
LEFT JOIN "__hss_nhanh_order_items" li
  ON li.order_id::text = o.order_id::text
 AND (COALESCE(li.quantity, '1')::numeric - COALESCE(li.return_quantity, '1')::numeric) > 0
LEFT JOIN "__hss_nhanh_shp_product_mappings" pm
  ON pm.nhanh_product_id::text = li.product_id::text
 AND (pm.__status & (2|4)) = 0

-- fixture postgresql-7e898a562de58a21e328
SELECT __id
FROM __hss_shp_product_variant_header 
WHERE product_id = @product_id;

-- fixture postgresql-8101e68a91ce1a9e0fbd
SELECT
  pm.shopify_variant_id,
  pm.shopify_variant_admin_graphql_api_id AS shopify_variant_gid,
  pm.sku,
  li.name AS line_name,
  (COALESCE(li.quantity, '1')::numeric - COALESCE(li.return_quantity, '1')::numeric) AS quantity,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN btrim(COALESCE(li.price_vat_mode, '')) = '1'
      THEN COALESCE(
             NULLIF(btrim(COALESCE(li.price_after_vat, '')), '')::numeric,
             ROUND(COALESCE(li.price, '1')::numeric
                   * (1 + COALESCE(NULLIF(btrim(COALESCE(li.vat_percent, '')), ''), '1')::numeric
                          / 100), 0)
           )
    ELSE COALESCE(li.price, '1')::numeric
  END AS price,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(li.vat_percent, '')), ''), '1')::numeric / 100, 6)
    AS vat_rate,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN btrim(COALESCE(li.price_vat_mode, '')) = '1' THEN 0
    ELSE ROUND(
      GREATEST(COALESCE(li.price, '1')::numeric
               - COALESCE(li.discount, '1')::numeric, 0)
      * (COALESCE(li.quantity, '1')::numeric
         - COALESCE(li.return_quantity, '1')::numeric)
      * COALESCE(NULLIF(btrim(COALESCE(li.vat_percent, '')), ''), '1')::numeric / 100
    , 0)
  END AS vat_amount
FROM "__hss_nhanh_order_items" li
LEFT JOIN "__hss_nhanh_shp_product_mappings" pm
  ON pm.nhanh_product_id::text = li.product_id::text
 AND (pm.__status & (2|4)) = 0
WHERE li.order_id::text = @order_id
  AND (COALESCE(li.quantity, '1')::numeric - COALESCE(li.return_quantity, '1')::numeric) > 0

-- fixture postgresql-82ed4411ec24f882484b
SELECT TO_CHAR((LEAST(COALESCE(updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz)), 'fixture') AS updated_at
from __hss_shp_product_header p
order by p.updated_at desc
limit 1;

-- fixture postgresql-89649cdea9009a8f2d43
SELECT
  o.__id AS __from_id,
  o.__id,
  NULL::text AS __destination_id
FROM "**FixtureVariable1**" o
WHERE COALESCE(
        NULLIF(btrim(COALESCE(o.shipping_address_phone, '')), ''),
        NULLIF(btrim(COALESCE(o.phone, '')), ''),
        NULLIF(btrim(COALESCE(o.customer_phone, '')), '')
      ) IS NOT NULL

-- fixture postgresql-8acdcec19e70ef5d77c9
SELECT
  btrim(COALESCE(s_tag.value, '')) AS tf_shopify_order_tag,
  lower(btrim(COALESCE(s_enabled.value, ''))) AS tf_order_sync_enabled,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT CASE WHEN length(n.nat) >= 9 THEN '1' || n.nat ELSE '' END
    FROM (
      SELECT CASE
               WHEN d.dg LIKE 'fixture' THEN substring(d.dg from 3)
               WHEN d.dg LIKE 'fixture'  THEN substring(d.dg from 2)
               ELSE d.dg
             END AS nat
      FROM (
        SELECT regexp_replace(COALESCE(o.customer_mobile, ''), '{}', '', 'fixture') AS dg
      ) d
    ) n
  ) AS tf_customer_phone_e164,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT COALESCE(
             NULLIF(btrim(COALESCE(cm.shopify_customer_admin_graphql_api_id, '')), ''),
             'fixture' || btrim(cm.shopify_customer_id)
           )
    FROM "__hss_nhanh_shp_customer_mappings" cm
    WHERE cm.nhanh_customer_id::text = btrim(COALESCE(o.customer_id, ''))
      AND btrim(COALESCE(cm.shopify_customer_id, '')) <> ''
      AND (cm.__status & (2|4)) = 0
    LIMIT 1
  ) AS tf_shopify_customer_gid,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(o.discount_amount, '')), ''), '1')::numeric, 0)
    AS tf_shopify_discount_amount,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE WHEN btrim(COALESCE(o.coupon_code, '')) <> ''
       THEN btrim(o.coupon_code)
       ELSE 'fixture' END AS tf_shopify_discount_code,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(o.customer_ship_fee, '')), ''), '1')::numeric, 0)
    AS tf_shopify_shipping_fee,
  CASE WHEN btrim(COALESCE(o.carrier_name, '')) <> ''
       THEN btrim(o.carrier_name)
       ELSE 'fixture' END AS tf_shopify_shipping_title,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT string_agg(DISTINCT btrim(replace(t.value ->> 'fixture', ',', ' ')), ',')
    FROM jsonb_array_elements(
           CASE WHEN btrim(COALESCE(o.tags, '')) ~ 'fixture' 
                THEN o.tags::jsonb
                ELSE '{}'::jsonb END
         ) AS t(value)
    WHERE btrim(COALESCE(t.value ->> 'fixture', '')) <> ''
  ) AS tf_nhanh_order_tags
FROM "__hss_nhanh_orders" o
LEFT JOIN "__hss_nhanh_shp_profile_settings" s_tag
  ON s_tag.key = 'fixture'
LEFT JOIN "__hss_nhanh_shp_profile_settings" s_enabled
  ON s_enabled.key = 'fixture'
WHERE o.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-8d449ace3d0f09527267
SELECT
  pm.shopify_inventory_item_id AS tf_shopify_inventory_item_id,
  pm.shopify_variant_id AS tf_shopify_variant_id,
  pm.sku AS tf_sku
FROM "**FixtureVariable1**" i
LEFT JOIN "**FixtureVariable2**" p
  ON p.product_id::text = i.product_id::text
LEFT JOIN "**FixtureVariable3**" pm
  ON pm.sku = p.code AND (pm.__status & (2|4)) = 0
WHERE i.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-8d84323a9b3a603bda0a
SELECT
  o.__id AS __from_id,
  li.__id,
  pm.nhanh_product_id AS __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" li
  ON li.order_id::text = o.id::text
 AND COALESCE(li.current_quantity, li.quantity)::numeric > 0
LEFT JOIN "**FixtureVariable3**" pm
  ON pm.shopify_variant_id::text = li.variant_id::text
 AND (pm.__status & (2|4)) = 0

-- fixture postgresql-94473f89f6cdac6c5c47
select count(*) as shopify_duplicate_count
from "**FixtureVariable1**"
where lower(btrim(name)) = lower(btrim(@location_name))
  and (__status & 2) = 0

-- fixture postgresql-949da7b99d3cd06c6fbc
select depot_id, code, name, lower(btrim(name)) as match_name
from "**FixtureVariable1**"
where lower(btrim(name)) = lower(btrim(@location_name))
  and (__status & 2) = 0
limit 2

-- fixture postgresql-95fa13be9f1f59e6d357
SELECT __id
FROM __hss_shp_customer_metafield 
WHERE __status & 2 != 2
  AND owner_id = @customer_id;
SELECT __id
FROM __hss_shp_customer_address 
WHERE __status & 2 != 2
  AND customer_id = @customer_id;
SELECT __id
FROM __hss_shp_customer 
WHERE __status & 2 != 2
  AND customer_id = @customer_id;

-- fixture postgresql-96d76b7d13295c12f5cd
SELECT
  o.__id AS __from_id,
  o.__id,
  NULL::text AS __destination_id
FROM "__hss_shp_order" o
WHERE COALESCE(
        NULLIF(btrim(COALESCE(o.shipping_address_phone, '')), ''),
        NULLIF(btrim(COALESCE(o.phone, '')), ''),
        NULLIF(btrim(COALESCE(o.customer_phone, '')), '')
      ) IS NOT NULL

-- fixture postgresql-9df61b77375692712a47
SELECT __id
FROM __hss_shp_customer_metafield 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND owner_id = @customer_id;
SELECT __id
FROM __hss_shp_customer_address 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND customer_id = @customer_id;

-- fixture postgresql-9ec2995480dfb1754916
SELECT CASE
         WHEN COUNT(*) = 0
           THEN NULLIF(btrim(COALESCE(@lookback_floor, '')), '')
         ELSE LEAST(
                GREATEST(
                  MAX(CASE WHEN btrim(COALESCE(p.updated_at, '')) ~ 'fixture'
                           THEN btrim(p.updated_at)::bigint END),
                  NULLIF(btrim(COALESCE(@lookback_floor, '')), '')::bigint
                ),
                NULLIF(btrim(COALESCE(@last_pull_time, '')), '')::bigint
              )::text
       END AS effective_from
FROM "__hss_nhanh_orders" p
WHERE (p.__status & 2) = 0

-- fixture postgresql-a1234fb0838bba3de5fd
SELECT __id
FROM __hss_shp_product 
WHERE __status & 2 != 2
  AND id = @product_id;
SELECT __id
FROM __hss_shp_product_metafield 
WHERE __status & 2 != 2
  AND owner_id = @product_id;
SELECT __id
FROM __hss_shp_product_media 
WHERE __status & 2 != 2
  AND product_id = @product_id;
SELECT __id
FROM __hss_shp_product_option 
WHERE __status & 2 != 2
  AND product_id = @product_id;

-- fixture postgresql-a194aa5a86503e1b9bb8
select id, admin_graphql_api_id, name, lower(btrim(name)) as match_name
from "**FixtureVariable1**"
where lower(btrim(name)) = lower(btrim(@depot_name))
  and (__status & 2) = 0
limit 2

-- fixture postgresql-a343a051e15e2440b0bf
SELECT __id AS order_id
FROM __hss_shp_order_header
WHERE id = @order_id
LIMIT 1;

-- fixture postgresql-a38471ed9b89c1db1a11
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
WITH me AS (
  SELECT
    p.product_id,
    CASE WHEN btrim(COALESCE(p.parent_id, '')) ~ 'fixture'
         THEN btrim(p.parent_id)::bigint
         ELSE 0 END AS parent_ref
  FROM "**FixtureVariable1**" p
  WHERE p.product_id::text = @product_id
    AND (p.__status & (2|4)) = 0
  LIMIT 1
),
fam AS (
  SELECT
    CASE WHEN me.parent_ref > 0
         THEN me.parent_ref::text
         ELSE btrim(me.product_id) END AS family_id
  FROM me
),
children AS (
  SELECT c.*
  FROM "**FixtureVariable1**" c, fam
  WHERE btrim(COALESCE(c.parent_id, '')) ~ 'fixture'
    AND btrim(c.parent_id)::bigint > 0
    AND btrim(c.parent_id)::bigint::text = fam.family_id
    AND (c.__status & (2|4)) = 0
    AND btrim(COALESCE(c.code, '')) <> ''
),
child_attrs AS (
  SELECT
    ch.product_id,
    a.ord,
    btrim(COALESCE(a.elem->>'fixture', ''))  AS opt_name,
    btrim(COALESCE(a.elem->>'fixture', '')) AS opt_value
  FROM children ch
  CROSS JOIN LATERAL jsonb_array_elements(
    CASE WHEN btrim(COALESCE(ch.attributes, '')) LIKE '{}'
         THEN ch.attributes::jsonb
         ELSE '{}'::jsonb END
  ) WITH ORDINALITY AS a(elem, ord)
  WHERE a.ord <= 3
),
usable_attrs AS (
  SELECT * FROM child_attrs WHERE opt_name <> '' AND opt_value <> ''
),
common_options AS (
  SELECT ua.opt_name, MIN(ua.ord) AS pos
  FROM usable_attrs ua
  GROUP BY ua.opt_name
  HAVING COUNT(DISTINCT ua.product_id) = (SELECT COUNT(*) FROM children)
     AND (SELECT COUNT(*) FROM children) > 0
)
SELECT
  ch.product_id AS nhanh_product_id,
  ch.code       AS sku,
  COALESCE(NULLIF(btrim(COALESCE(ch.name, '')), ''), ch.code) AS variant_name,
  btrim(COALESCE(ch.barcode, '')) AS barcode,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  GREATEST(
    ROUND(
      CASE
        WHEN btrim(COALESCE(ch.price_vat_mode, '')) = '1'
         AND COALESCE(NULLIF(btrim(COALESCE(ch.price_retail_vat, '')), ''), '1')::numeric > 0
         AND COALESCE(NULLIF(btrim(COALESCE(ch.price_retail_vat, '')), ''), '1')::numeric <= 100
        THEN COALESCE(NULLIF(btrim(COALESCE(ch.price_retail, '')), ''), '1')::numeric
             * (1 + COALESCE(NULLIF(btrim(COALESCE(ch.price_retail_vat, '')), ''), '1')::numeric / 100)
        ELSE COALESCE(NULLIF(btrim(COALESCE(ch.price_retail, '')), ''), '1')::numeric
      END
    , 2)
  , 0)::text AS price,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN EXISTS (SELECT 1 FROM common_options)
    THEN (
      SELECT jsonb_agg(
               jsonb_build_object('fixture', ua.opt_name, 'fixture', ua.opt_value)
               ORDER BY co.pos
             )::text
      FROM usable_attrs ua
      JOIN common_options co ON co.opt_name = ua.opt_name
      WHERE ua.product_id = ch.product_id
    )
    ELSE jsonb_build_array(
           jsonb_build_object('fixture', 'fixture', 'fixture', ch.code)
         )::text
  END AS option_values_json
FROM children ch
ORDER BY ch.code

-- fixture postgresql-a53ce9d734ac328fc8c3
UPDATE __hss_shp_location_to_pull_inventory_level
SET last_pull_time = @last_pull_time
WHERE location_id = @location_id;
SELECT 1;

-- fixture postgresql-a7f939b28a8eabbe34a1
SELECT
  wm.shopify_location_id AS tf_shopify_location_id,
  wm.shopify_location_admin_graphql_api_id AS tf_shopify_location_gid,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN lower(btrim(COALESCE(s.value, ''))) = 'fixture' THEN i.remain
    ELSE i.available
  END AS tf_quantity
FROM "**FixtureVariable1**" i
LEFT JOIN "**FixtureVariable2**" wm
  ON wm.nhanh_depot_id::text = i.depot_id::text AND (wm.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable3**" s
  ON s.key = '**FixtureVariable4**'
WHERE i.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-a92362dfddc1e18faa47
select id, admin_graphql_api_id, product_id, inventory_item_id, sku, title
from "__hss_shp_product_variant"
where sku = @nhanh_code
  and (__status & 2) = 0
limit 2

-- fixture postgresql-a95f15478d7b4ec7f063
WITH location_last_update AS (
  SELECT location_id, MAX(updated_at) AS updated_at 
  FROM __hss_shp_inventory_level
  WHERE (__status & 2) != 2
  GROUP BY location_id
)
SELECT location_to_pull.location_id AS location_id, 
       TO_CHAR(LEAST(COALESCE(location_last_update.updated_at::timestamptz, '2000-01-01'::timestamptz), location_to_pull.last_pull_time::timestamptz), 'fixture') AS updated_at,
       location_to_pull.admin_graphql_api_id AS admin_graphql_api_id
FROM __hss_shp_location_to_pull_inventory_level location_to_pull
LEFT JOIN location_last_update
    ON location_last_update.location_id = location_to_pull.location_id 
WHERE (location_to_pull.__status & 2) != 2
ORDER BY location_last_update.updated_at

-- fixture postgresql-a97ee4afd1ba57abe5aa
select count(*) as shopify_duplicate_count
from "**FixtureVariable1**"
where sku = @shopify_sku
  and (__status & 2) = 0

-- fixture postgresql-adee96068ea1ba7cf3ab
SELECT CASE
         WHEN COUNT(*) = 0 THEN '1'
         ELSE LEAST(
                MAX(CASE WHEN btrim(COALESCE(p.updated_at, '')) ~ 'fixture'
                         THEN btrim(p.updated_at)::bigint END),
                NULLIF(btrim(COALESCE(@last_pull_time, '')), '')::bigint
              )::text
       END AS effective_from
FROM "__hss_nhanh_products" p
WHERE (p.__status & 2) = 0

-- fixture postgresql-b0102e08e8b0803617c3
SELECT
  i.__id AS __from_id,
  i.__id,
  pm.shopify_inventory_item_id AS __destination_id
FROM "**FixtureVariable1**" i
LEFT JOIN "**FixtureVariable2**" p
  ON p.product_id::text = i.product_id::text
LEFT JOIN "**FixtureVariable3**" pm
  ON pm.sku = p.code AND (pm.__status & (2|4)) = 0

-- fixture postgresql-b2be2712b67ac08e6e47
select depot_id, code, name, lower(btrim(name)) as match_name
from "__hss_nhanh_depots"
where lower(btrim(name)) = lower(btrim(@location_name))
  and (__status & 2) = 0
limit 2

-- fixture postgresql-b2efb08eaebe2d7f3ac9
SELECT
  lower(btrim(COALESCE(s_enabled.value, ''))) AS tf_customer_sync_enabled,
  btrim(lower(COALESCE(c.email, ''))) AS tf_email,
  -- fixture
  -- fixture
  regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') AS tf_phone_digits,
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') LIKE 'fixture'
      THEN substring(regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') from 3)
    WHEN regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') LIKE 'fixture'
      THEN substring(regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') from 2)
    ELSE regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture')
  END AS tf_phone_national
FROM "**FixtureVariable1**" c
LEFT JOIN "**FixtureVariable2**" s_enabled
  ON s_enabled.key = '**FixtureVariable3**'
WHERE c.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-b426c1d57694a08ff451
SELECT
  o.__id AS __from_id,
  o.__id,
  NULL::text AS __destination_id
FROM "**FixtureVariable1**" o
WHERE COALESCE(
        NULLIF(btrim(COALESCE(o.shipping_address_name, '')), ''),
        NULLIF(btrim(COALESCE(o.customer_display_name, '')), ''),
        NULLIF(btrim(COALESCE(o.billing_address_name, '')), '')
      ) IS NOT NULL

-- fixture postgresql-b638c5f0f58fdf0bcce4
select
  om.mapping_key,
  om.origin_system,
  om.shopify_order_id,
  om.shopify_order_name,
  coalesce(so.cancelled_at, '') as shopify_cancelled_at
from "__hss_nhanh_shp_order_mappings" om
left join "__hss_shp_order" so
  on so.id::text = om.shopify_order_id::text
 and (so.__status & (2|4)) = 0
where om.nhanh_order_id = @nhanh_order_id
  and (om.__status & 2) = 0
limit 1

-- fixture postgresql-b895be8b00084a6db69a
SELECT TRIM(topic)                                                  AS topic,
       COALESCE(NULLIF(TRIM(format), ''), 'fixture')                    AS format,
       COALESCE(NULLIF(TRIM(metafield_namespaces), ''), '')          AS metafield_namespaces,
       CASE
          WHEN (__status & 2) = 0
            THEN 'fixture'
          ELSE 'fixture'
       END                                                          AS is_enable
FROM __hss_shp_webhook_subscription_ref
WHERE COALESCE(NULLIF(TRIM(topic), ''), '') <> ''

-- fixture postgresql-b97351a1b54eda7da275
SELECT __id
FROM __hss_shp_product_variant 
WHERE __status & 2 != 2
  AND id = @variant_id;
SELECT __id
FROM __hss_shp_product_variant_metafield 
WHERE __status & 2 != 2
  AND owner_id = @variant_id;
SELECT __id
FROM __hss_shp_product_variant_media 
WHERE __status & 2 != 2
  AND variant_id = @variant_id;

-- fixture postgresql-bb0657c3b3d07c7a2471
SELECT
  btrim(COALESCE(s_tag.value, '')) AS tf_shopify_order_tag,
  lower(btrim(COALESCE(s_enabled.value, ''))) AS tf_order_sync_enabled,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT CASE WHEN length(n.nat) >= 9 THEN '1' || n.nat ELSE '' END
    FROM (
      SELECT CASE
               WHEN d.dg LIKE 'fixture' THEN substring(d.dg from 3)
               WHEN d.dg LIKE 'fixture'  THEN substring(d.dg from 2)
               ELSE d.dg
             END AS nat
      FROM (
        SELECT regexp_replace(COALESCE(o.customer_mobile, ''), '{}', '', 'fixture') AS dg
      ) d
    ) n
  ) AS tf_customer_phone_e164,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT COALESCE(
             NULLIF(btrim(COALESCE(cm.shopify_customer_admin_graphql_api_id, '')), ''),
             'fixture' || btrim(cm.shopify_customer_id)
           )
    FROM "**FixtureVariable1**" cm
    WHERE cm.nhanh_customer_id::text = btrim(COALESCE(o.customer_id, ''))
      AND btrim(COALESCE(cm.shopify_customer_id, '')) <> ''
      AND (cm.__status & (2|4)) = 0
    LIMIT 1
  ) AS tf_shopify_customer_gid,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(o.discount_amount, '')), ''), '1')::numeric, 0)
    AS tf_shopify_discount_amount,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE WHEN btrim(COALESCE(o.coupon_code, '')) <> ''
       THEN btrim(o.coupon_code)
       ELSE 'fixture' END AS tf_shopify_discount_code,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(o.customer_ship_fee, '')), ''), '1')::numeric, 0)
    AS tf_shopify_shipping_fee,
  CASE WHEN btrim(COALESCE(o.carrier_name, '')) <> ''
       THEN btrim(o.carrier_name)
       ELSE 'fixture' END AS tf_shopify_shipping_title,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT string_agg(DISTINCT btrim(replace(t.value ->> 'fixture', ',', ' ')), ',')
    FROM jsonb_array_elements(
           CASE WHEN btrim(COALESCE(o.tags, '')) ~ 'fixture' 
                THEN o.tags::jsonb
                ELSE '{}'::jsonb END
         ) AS t(value)
    WHERE btrim(COALESCE(t.value ->> 'fixture', '')) <> ''
  ) AS tf_nhanh_order_tags
FROM "**FixtureVariable2**" o
LEFT JOIN "**FixtureVariable3**" s_tag
  ON s_tag.key = '**FixtureVariable4**'
LEFT JOIN "**FixtureVariable3**" s_enabled
  ON s_enabled.key = '**FixtureVariable4**'
WHERE o.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-bc0a51d19b67241f01ec
select
  om.mapping_key,
  om.origin_system,
  om.nhanh_order_id,
  coalesce(nho.status, '') as nhanh_status
from "__hss_nhanh_shp_order_mappings" om
left join "__hss_nhanh_orders" nho
  on nho.order_id::text = om.nhanh_order_id::text
 and (nho.__status & (2|4)) = 0
where om.shopify_order_id = @shopify_order_id
  and (om.__status & 2) = 0
limit 1

-- fixture postgresql-bc5d2cf1ffb122c371f6
SELECT TRIM(BOTH 'fixture' FROM to_json((date_trunc('fixture', now() at time zone 'fixture') + interval '1' hour) at time zone 'fixture')::varchar) AS tomorrow_10pm_gmt7

-- fixture postgresql-bd250242cacc8b808d8a
select count(*) as shopify_duplicate_count
from "__hss_shp_location"
where lower(btrim(name)) = lower(btrim(@location_name))
  and (__status & 2) = 0

-- fixture postgresql-bf28368534196b68dc44
SELECT
  wm.shopify_location_id AS tf_shopify_location_id,
  wm.shopify_location_admin_graphql_api_id AS tf_shopify_location_gid,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN lower(btrim(COALESCE(s.value, ''))) = 'fixture' THEN i.remain
    ELSE i.available
  END AS tf_quantity
FROM "__hss_nhanh_inventory_depots" i
LEFT JOIN "__hss_nhanh_shp_warehouse_mappings" wm
  ON wm.nhanh_depot_id::text = i.depot_id::text AND (wm.__status & (2|4)) = 0
LEFT JOIN "__hss_nhanh_shp_profile_settings" s
  ON s.key = 'fixture'
WHERE i.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-c1562b541efd79084f6e
SELECT
  i.__id AS __from_id,
  i.__id,
  pm.shopify_inventory_item_id AS __destination_id
FROM "__hss_nhanh_inventory_depots" i
LEFT JOIN "__hss_nhanh_products" p
  ON p.product_id::text = i.product_id::text
LEFT JOIN "__hss_nhanh_shp_product_mappings" pm
  ON pm.sku = p.code AND (pm.__status & (2|4)) = 0

-- fixture postgresql-c22320e572d4ccb3135e
SELECT l.id                     AS location_id,
       l.admin_graphql_api_id   AS admin_graphql_api_id,
       COALESCE(sweep.last_pull_time, '2000-01-01') AS last_pull_time
FROM __hss_shp_location l
LEFT JOIN __hss_shp_location_to_pull_inventory_level sweep
       ON sweep.location_id = l.id
      AND (sweep.__status & 2) != 2
WHERE (l.__status & 2) != 2

-- fixture postgresql-c435644505080a38f668
SELECT CASE WHEN updated_at::timestamptz >= @__updated_at::timestamptz THEN 1 ELSE 0 END AS message_is_late,
      CASE WHEN __status & 1 != 0 THEN 1 ELSE 0 END                             AS inventory_disconnected
FROM __hss_shp_inventory_level
WHERE location_id = @__location_id
  AND inventory_item_id = @__inventory_item_id
LIMIT 1;
SELECT 1 AS pulled
FROM __hss_shp_inventory_level
WHERE location_id = @__location_id
LIMIT 1

-- fixture postgresql-cb911e8616a85fac7ea1
select count(*) as nhanh_duplicate_count
from "__hss_nhanh_products"
where code = @nhanh_code
  and (__status & 2) = 0

-- fixture postgresql-d0cff9137ab81471e667
SELECT
  pm.nhanh_product_id,
  pm.nhanh_product_name,
  pm.sku,
  li.name AS line_name,
  COALESCE(li.current_quantity, li.quantity)::numeric AS quantity,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  COALESCE(li.original_unit_price, '1')::numeric AS price,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN COALESCE(li.quantity, '1')::numeric > 0
      THEN ROUND(
             COALESCE(li.total_discount, '1')::numeric
             * (COALESCE(li.current_quantity, li.quantity)::numeric
                / COALESCE(li.quantity, '1')::numeric),
             0)
    ELSE 0
  END AS discount,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(li.tax_rate_percentage, '')), ''), '1')::numeric, 2) AS vat
FROM "**FixtureVariable1**" li
LEFT JOIN "**FixtureVariable2**" pm
  ON pm.shopify_variant_id::text = li.variant_id::text
 AND (pm.__status & (2|4)) = 0
WHERE li.order_id::text = @id
  AND COALESCE(li.current_quantity, li.quantity)::numeric > 0

-- fixture postgresql-d6b6835b0b4a6272dadc
SELECT
  COALESCE(
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    (
      SELECT wm.nhanh_depot_id
      FROM "**FixtureVariable1**" fo
      JOIN "**FixtureVariable2**" wm
        ON wm.shopify_location_id::text = fo.assigned_location_id::text
       AND (wm.__status & (2|4)) = 0
      WHERE fo.order_id::text = o.id::text
        AND COALESCE(fo.assigned_location_id, '') <> ''
        AND COALESCE(fo.status, '') <> 'fixture'
        AND (fo.__status & 2) = 0
      ORDER BY fo.created_at
      LIMIT 1
    ),
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    (
      SELECT wm.nhanh_depot_id
      FROM "**FixtureVariable3**" f
      JOIN "**FixtureVariable2**" wm
        ON wm.shopify_location_id::text = f.location_id::text
       AND (wm.__status & (2|4)) = 0
      WHERE f.order_id::text = o.id::text
        AND COALESCE(f.location_id, '') <> ''
        AND (f.__status & 2) = 0
      ORDER BY f.created_at
      LIMIT 1
    ),
    -- fixture
    -- fixture
    btrim(COALESCE(s_depot.value, ''))
  ) AS tf_nhanh_depot_id,
  btrim(COALESCE(s_type.value, '')) AS tf_nhanh_order_type,
  btrim(COALESCE(s_source.value, '')) AS tf_nhanh_order_source_name,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT CASE
             WHEN COUNT(*) = 0 THEN ''
             WHEN COUNT(*) = 1 AND MIN(d.value_type) = 'fixture' THEN 'fixture'
             ELSE 'fixture'
           END
    FROM "**FixtureVariable4**" d
    WHERE d.order_id::text = o.id::text
      AND d.target_type = 'fixture'
      AND d.target_selection = 'fixture'
      AND (d.__status & 2) = 0
  ) AS tf_nhanh_discount_type,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  (
    SELECT CASE
             WHEN COUNT(*) = 0 THEN 0
             WHEN COUNT(*) = 1 AND MIN(d.value_type) = 'fixture'
               THEN MAX(COALESCE(d.value_percentage, '1')::numeric)
             ELSE ROUND(SUM(CASE
                              WHEN d.value_type = 'fixture'
                                THEN COALESCE(d.value_amount, '1')::numeric
                              ELSE 0
                            END), 0)
           END
    FROM "**FixtureVariable4**" d
    WHERE d.order_id::text = o.id::text
      AND d.target_type = 'fixture'
      AND d.target_selection = 'fixture'
      AND (d.__status & 2) = 0
  ) AS tf_nhanh_discount_amount,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  '1' AS tf_nhanh_price_vat_mode,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  ROUND(COALESCE(NULLIF(btrim(COALESCE(o.total_shipping_price, '')), ''), '1')::numeric, 0)
    AS tf_nhanh_customer_ship_fee,
  lower(btrim(COALESCE(s_enabled.value, ''))) AS tf_order_sync_enabled
FROM "**FixtureVariable5**" o
LEFT JOIN "**FixtureVariable6**" s_depot
  ON s_depot.key = '**FixtureVariable7**'
LEFT JOIN "**FixtureVariable6**" s_type
  ON s_type.key = '**FixtureVariable7**'
LEFT JOIN "**FixtureVariable6**" s_source
  ON s_source.key = '**FixtureVariable7**'
LEFT JOIN "**FixtureVariable6**" s_enabled
  ON s_enabled.key = '**FixtureVariable7**'
WHERE o.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-d6fa24139cd7820701c3
select id, admin_graphql_api_id, product_id, inventory_item_id, sku, title
from "**FixtureVariable1**"
where sku = @nhanh_code
  and (__status & 2) = 0
limit 2

-- fixture postgresql-d844f56f1b21ac9fc93b
select shopify_customer_id, shopify_customer_admin_graphql_api_id, link_origin
from "__hss_nhanh_shp_customer_mappings"
where nhanh_customer_id = @nhanh_customer_id
  and (__status & 2) = 0
limit 1

-- fixture postgresql-db4fcb8f1b68309c82dc
WITH me AS (
  SELECT
    p.product_id,
    p.code,
    p.name,
    p.status,
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    -- fixture
    CASE WHEN btrim(COALESCE(p.parent_id, '')) ~ 'fixture'
         THEN btrim(p.parent_id)::bigint
         ELSE 0 END AS parent_ref
  FROM "**FixtureVariable1**" p
  WHERE p.__id = uuid(@__id)
  LIMIT 1
),
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
fam AS (
  SELECT
    CASE WHEN me.parent_ref > 0
         THEN me.parent_ref::text
         ELSE btrim(me.product_id) END AS family_id,
    me.*
  FROM me
),
-- fixture
-- fixture
-- fixture
children AS (
  SELECT c.product_id, c.code, c.attributes
  FROM "**FixtureVariable1**" c, fam
  WHERE btrim(COALESCE(c.parent_id, '')) ~ 'fixture'
    AND btrim(c.parent_id)::bigint > 0
    AND btrim(c.parent_id)::bigint::text = fam.family_id
    AND (c.__status & (2|4)) = 0
    AND btrim(COALESCE(c.code, '')) <> ''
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
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
existing_product AS (
  SELECT v.product_id, COUNT(DISTINCT v.sku) AS matched_skus
  FROM "**FixtureVariable2**" v
  JOIN children ch ON ch.code = v.sku
  WHERE (v.__status & 2) = 0
    AND btrim(COALESCE(v.product_id, '')) <> ''
  GROUP BY v.product_id
),
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
child_attrs AS (
  SELECT
    ch.product_id,
    a.ord,
    btrim(COALESCE(a.elem->>'fixture', ''))  AS opt_name,
    btrim(COALESCE(a.elem->>'fixture', '')) AS opt_value
  FROM children ch
  CROSS JOIN LATERAL jsonb_array_elements(
    CASE WHEN btrim(COALESCE(ch.attributes, '')) LIKE '{}'
         THEN ch.attributes::jsonb
         ELSE '{}'::jsonb END
  ) WITH ORDINALITY AS a(elem, ord)
  WHERE a.ord <= 3
),
usable_attrs AS (
  SELECT * FROM child_attrs
  WHERE opt_name <> '' AND opt_value <> ''
),
-- fixture
-- fixture
-- fixture
-- fixture
common_options AS (
  SELECT ua.opt_name, MIN(ua.ord) AS pos
  FROM usable_attrs ua
  GROUP BY ua.opt_name
  HAVING COUNT(DISTINCT ua.product_id) = (SELECT COUNT(*) FROM children)
     AND (SELECT COUNT(*) FROM children) > 0
),
option_json AS (
  SELECT jsonb_agg(
           jsonb_build_object(
             'fixture', co.opt_name,
             'fixture', (
               SELECT jsonb_agg(DISTINCT jsonb_build_object('fixture', ua.opt_value))
               FROM usable_attrs ua
               WHERE ua.opt_name = co.opt_name
             )
           )
           ORDER BY co.pos
         ) AS options
  FROM common_options co
),
-- fixture
-- fixture
-- fixture
fallback_json AS (
  SELECT jsonb_build_array(
           jsonb_build_object(
             'fixture', 'fixture',
             'fixture', (
               SELECT jsonb_agg(jsonb_build_object('fixture', ch.code) ORDER BY ch.code)
               FROM children ch
             )
           )
         ) AS options
)
SELECT
  fam.family_id AS tf_family_product_id,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN fam.parent_ref > 0                    THEN 'fixture'
    WHEN (SELECT COUNT(*) FROM children) > 0   THEN 'fixture'
    ELSE 'fixture'
  END AS tf_product_role,
  (SELECT COUNT(*) FROM children)::text AS tf_child_count,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  COALESCE(
    NULLIF(btrim(COALESCE(pm.shopify_product_id, '')), ''),
    (SELECT e.product_id FROM existing_product e
      WHERE (SELECT COUNT(*) FROM existing_product) = 1),
    ''
  ) AS tf_family_shopify_product_id,
  -- fixture
  -- fixture
  -- fixture
  (SELECT COUNT(*) FROM existing_product)::text
    AS tf_family_existing_product_count,
  -- fixture
  -- fixture
  -- fixture
  COALESCE(NULLIF(btrim(COALESCE(fp.name, '')), ''), fp.code, '') AS tf_family_title,
  -- fixture
  -- fixture
  -- fixture
  COALESCE(btrim(COALESCE(fp.code, '')), '') AS tf_family_code,
  CASE WHEN btrim(COALESCE(fp.status, '')) = '1' THEN 'fixture' ELSE 'fixture' END
    AS tf_family_status,
  CASE
    WHEN (SELECT COUNT(*) FROM children) = 0 THEN ''
    WHEN (SELECT options FROM option_json) IS NOT NULL
      THEN (SELECT options FROM option_json)::text
    ELSE (SELECT options FROM fallback_json)::text
  END AS tf_shopify_product_options,
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  -- fixture
  CASE WHEN (SELECT options FROM option_json) IS NOT NULL
       THEN 'fixture' ELSE 'fixture' END AS tf_option_scheme
FROM fam
LEFT JOIN "**FixtureVariable1**" fp
  ON fp.product_id::text = fam.family_id
 AND (fp.__status & (2|4)) = 0
LEFT JOIN "**FixtureVariable3**" pm
  ON pm.nhanh_product_id::text = fam.family_id
 AND (pm.__status & (2|4)) = 0
LIMIT 1

-- fixture postgresql-dcf6db880afa918cb43c
SELECT TO_CHAR((LEAST(COALESCE(updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz)), 'fixture') AS updated_at
from __hss_shp_product_variant_header p
order by p.updated_at desc
limit 1;

-- fixture postgresql-e0a0cca0fa53c5243b0c
SELECT
  lower(btrim(COALESCE(s_enabled.value, ''))) AS tf_customer_sync_enabled,
  btrim(lower(COALESCE(c.email, ''))) AS tf_email,
  -- fixture
  -- fixture
  regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') AS tf_phone_digits,
  -- fixture
  -- fixture
  -- fixture
  CASE
    WHEN regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') LIKE 'fixture'
      THEN substring(regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') from 3)
    WHEN regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') LIKE 'fixture'
      THEN substring(regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture') from 2)
    ELSE regexp_replace(COALESCE(c.mobile, ''), '{}', '', 'fixture')
  END AS tf_phone_national
FROM "__hss_nhanh_customers" c
LEFT JOIN "__hss_nhanh_shp_profile_settings" s_enabled
  ON s_enabled.key = 'fixture'
WHERE c.__id = uuid(@__id)
LIMIT 1

-- fixture postgresql-e822b15f2a8b02432131
select id, admin_graphql_api_id, name, lower(btrim(name)) as match_name
from "__hss_shp_location"
where lower(btrim(name)) = lower(btrim(@depot_name))
  and (__status & 2) = 0
limit 2

-- fixture postgresql-e9ba37f58af3748f509a
SELECT TO_CHAR((LEAST(COALESCE(updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz)), 'fixture') AS updated_at
from __hss_shp_order_header o
order by o.updated_at desc
limit 1;

-- fixture postgresql-f800073352745b6609bf
select lower(btrim(coalesce(value, ''))) as create_enabled
from "**FixtureVariable1**"
where key = '**FixtureVariable2**'
  and (__status & 2) = 0
limit 1

-- fixture postgresql-f8b15e4f61ab2710f16a
UPDATE __hss_shp_location_to_pull_inventory_level
SET last_pull_time = @last_pull_time
WHERE (__status & 2) != 2;
SELECT 1;

-- fixture postgresql-fd2c21497afd4eb0ec8e
SELECT __id
FROM __hss_shp_location_metafield 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND owner_id = @location_id;

-- fixture postgresql-fe42021eeb9b5f8608a0
select
  -- fixture
  -- fixture
  case when @product_role <> 'fixture'
        and lower(btrim(coalesce(si.value, ''))) = 'fixture'
        and (coalesce(p.title, '') <> @desired_title
             or upper(btrim(coalesce(p.status, ''))) <> @desired_status)
       then 'fixture' else 'fixture' end as product_update_needed,
  -- fixture
  -- fixture
  -- fixture
  case when @product_role <> 'fixture'
       and ((lower(btrim(coalesce(sp.value, ''))) = 'fixture'
             and @desired_price::numeric > 0
             and coalesce(nullif(btrim(coalesce(v.price, '')), ''), '1')::numeric <> @desired_price::numeric)
         or (lower(btrim(coalesce(si.value, ''))) = 'fixture'
             and btrim(@desired_barcode) <> ''
             and btrim(coalesce(v.barcode, '')) <> btrim(@desired_barcode)))
       then 'fixture' else 'fixture' end as variant_update_needed,
  -- fixture
  -- fixture
  case when @product_role <> 'fixture'
        and lower(btrim(coalesce(sp.value, ''))) = 'fixture'
        and @desired_price::numeric > 0
       then 'fixture' else 'fixture' end as send_price,
  case when @product_role <> 'fixture'
        and lower(btrim(coalesce(si.value, ''))) = 'fixture'
        and btrim(@desired_barcode) <> ''
       then 'fixture' else 'fixture' end as send_barcode
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" p
  on p.id::text = v.product_id::text
 and (p.__status & 2) = 0
left join "**FixtureVariable3**" si
  on si.key = '**FixtureVariable4**'
 and (si.__status & 2) = 0
left join "**FixtureVariable3**" sp
  on sp.key = '**FixtureVariable4**'
 and (sp.__status & 2) = 0
where v.id = @shopify_variant_id
  and (v.__status & 2) = 0
limit 1

-- fixture postgresql-ff1d8955a7977a042813
select count(*) as nhanh_duplicate_count
from "**FixtureVariable1**"
where code = @nhanh_code
  and (__status & 2) = 0

