-- fixture postgresql-060a744a2ef48a836a5b
select to_char(to_timestamp(c.updated_at_line,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from "**FixtureVariable1**" c
order by c.updated_at_line desc
limit 1;

-- fixture postgresql-07bfc9e5aaf5f279b335
select 
  s.__id              as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_spf_prices" s
left join "__hss_msdfo_spf_line_discount_customer_groups" t ON s.line_disc_group = t.group_code

-- fixture postgresql-0ca2ea02cfd479eff40b
select 
  s.__id              as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t ON s.line_disc_group = t.group_code

-- fixture postgresql-12c2cdd3ef18b5d4e57c
SELECT DISTINCT
    g.__destination_id                          as price_list_gid, 
    split_part(g.__destination_id, '/', -1)     as price_list_id, 
    p.line_disc_group
FROM "__hss_msdfo_spf_custom_catalog_prices" p
LEFT JOIN "__hss_msdfo_spf_line_discount_customer_groups" g ON p.line_disc_group = g.group_code
WHERE p.__id = @__id

-- fixture postgresql-1459a736fedb322e89a0
SELECT TO_CHAR(TO_TIMESTAMP(p.updated_at,'fixture') + INTERVAL '1' DAY, 'fixture') AS updated_at
FROM "__hss_spf_product_variants" p
ORDER BY p.updated_at DESC
LIMIT 1;

-- fixture postgresql-14d91701728d8793740f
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
from "**FixtureVariable1**" h
left join "**FixtureVariable2**" s on h.packing_slip_id = s.packing_slip_id and h.track_number = s.track_number and s.qty_split is distinct from '1'
left join "**FixtureVariable3**" ss on s.order_id = ss.order_name
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "**FixtureVariable4**" l on ss.order_id = l.order_id and (regexp_replace(s.order_item_id, 'fixture', '') = regexp_replace(l.line_item_id, 'fixture', '') or s.order_item_id = l.line_item_variant_id) and l.line_item_fulfillable_quantity is distinct from '1'
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "**FixtureVariable5**" f on ss.order_id = f.order_id and regexp_replace(l.line_item_id, 'fixture', '') = f.line_item_id and f.__destination_id is distinct from '{}' and f.fulfillable_quantity is distinct from '1'
where h.packing_slip_id = @packing_slip_id and h.track_number = @track_number and s.order_item_id is not null and s.qty_split is distinct from '1' and l.line_item_fulfillable_quantity is distinct from '1' and f.id is not null
ORDER BY f.id

-- fixture postgresql-18a545c9d9d2beaad328
select 
  t.order_id                as shopify_sales_order_id
from "__hss_dynamicsfno_shipment" s
left join "__hss_shopify_sales_orders" t on t.order_name = s.order_id
where s.__id = @__id

-- fixture postgresql-25a7d11e7c06e6fdf021
select to_char(to_timestamp(c.updated_at_line,'fixture') - INTERVAL 'fixture', 'fixture') as last_updated_at
from "__hss_msdynamicsfo_shipment_line_item" c
order by c.updated_at_line desc
limit 1;

-- fixture postgresql-27cd33aee65cac7ec2f6
select 
  s.__id                        as  __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.sku = CONCAT_WS('_',s.item_id, s.size, s.color)
where t.product_status != 'fixture'

-- fixture postgresql-3a8fe7e2708a2147ea73
select 
  t.product_variant_id                 as shopify_variant_id
from "__hss_msdfo_spf_prices" s
join "__hss_spf_product_variants" t on t.sku = CONCAT_WS('_',s.item_id, s.size, s.color)
where t.product_status != 'fixture'
and s.__id = @__id

-- fixture postgresql-3b4e861aa44f485a2e32
SELECT TO_CHAR(LEAST(COALESCE(p.updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz) - INTERVAL 'fixture', 'fixture') AS updated_at
from "**FixtureVariable1**" p
where p.updated_at IS NOT NULL
  AND p.updated_at != ''
order by p.updated_at desc
limit 1;

-- fixture postgresql-3d43bf3599c50aaeed5a
select to_char(to_timestamp(c.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from "__hss_msdfo_price_validations" c
order by c.updated_at desc
limit 1;

-- fixture postgresql-42ee36d4c28b8142f2e4
select 
  t.order_id                as shopify_sales_order_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_name = s.order_id
where s.__id = @__id

-- fixture postgresql-48a76a1485fb78fa9beb
select 
  t.product_variant_id                 as shopify_variant_id
from "__hss_msdfo_spf_base_price" s
join "__hss_spf_product_variants" t on t.sku = CONCAT_WS('_',s.item_id, s.size, s.color)
where t.product_status != 'fixture'
and s.__id = @__id

-- fixture postgresql-4cc44b8075d95f001fd6
select 
  s.__id                        as  __from_id,
  t.__id,
  t.product_variant_id          as __destination_id
from "__hss_msdfo_spf_custom_catalog_prices" s
left join "__hss_spf_product_variants" t on t.sku = CONCAT_WS('_',s.item_id, s.size, s.color)
where t.product_status != 'fixture'

-- fixture postgresql-55c0d54e46b7274712cd
select 
  s.__id                        as  __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_spf_base_price" s
join "__hss_spf_product_variants" t on t.sku = CONCAT_WS('_',s.item_id, s.size, s.color)
where t.product_status != 'fixture'

-- fixture postgresql-5e6689721af70c971b1e
select 
  t.product_variant_id                 as shopify_variant_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.sku = CONCAT_WS('_',s.item_id, s.size, s.color)
where t.product_status != 'fixture'
and s.__id = @__id

-- fixture postgresql-6f28bb9e027ef565e5d8
SELECT
  line_disc_group,
  item_id,
  color,
  size,
  updated_at,
  case when COUNT(DISTINCT final_price) = 1 then true else false end as valid
FROM "__hss_msdfo_price_validations"
WHERE line_disc_group = @line_disc_group
  AND item_id = @item_id AND color = @color AND size = @size
  AND updated_at = (
    SELECT MAX(updated_at)
    FROM "__hss_msdfo_price_validations" 
    WHERE line_disc_group = @line_disc_group
      AND item_id = @item_id AND color = @color AND size = @size
)
GROUP BY line_disc_group, item_id, color, size, updated_at

-- fixture postgresql-750c28c745600c3d6738
select 
  s.__id                        as  __from_id,
  t.__id,
  t.product_variant_id          as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sku = CONCAT_WS('_',s.item_id, s.size, s.color)
where t.product_status != 'fixture'

-- fixture postgresql-7664e82f658cf503a3af
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_price_validations" s
left join "__hss_msdfo_spf_prices" t on t.variant_id = s.variant_id 
and t.line_disc_group = s.line_disc_group
and t.message_id = s.message_id

-- fixture postgresql-783c25cb47772b0c0dc8
SELECT
  line_disc_group,
  item_id,
  color,
  size,
  updated_at,
  case when COUNT(DISTINCT final_price) = 1 then true else false end as valid
FROM "**FixtureVariable1**"
WHERE line_disc_group = @line_disc_group
  AND item_id = @item_id AND color = @color AND size = @size
  AND updated_at = (
    SELECT MAX(updated_at)
    FROM "**FixtureVariable1**" 
    WHERE line_disc_group = @line_disc_group
      AND item_id = @item_id AND color = @color AND size = @size
)
GROUP BY line_disc_group, item_id, color, size, updated_at

-- fixture postgresql-7b65f13029c5edaccffc
WITH prioritized_prices AS (
  SELECT 
    vp.final_price AS price,
    ROW_NUMBER() OVER (
      ORDER BY 
        CASE WHEN vp.style LIKE 'fixture' THEN 0 ELSE 1 END,
        vp.updated_at DESC
    ) AS rn
  FROM "__hss_msdfo_spf_prices" vp
  WHERE 
    vp.line_disc_group = @line_disc_group
    AND vp.item_id = @item_id
    AND vp.color = @color
    AND vp.size = @size
)
SELECT price            as tf_catalog_price
FROM prioritized_prices
WHERE rn = 1

-- fixture postgresql-80217a571f591eff7f70
select 
case
  when MIN(cast(vp.price as float)) > 0 then MIN(cast(vp.price as float))
  else 0
  end AS price
from  __hss_msdfo_spf_prices vp 
where vp.price_group = @price_group 
   and vp.variant_color_id = @variant_color_id
   and vp.size = @size

-- fixture postgresql-80f6349f97e22d31e342
select to_char(to_timestamp(c.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**" c
order by c.updated_at desc
limit 1;

-- fixture postgresql-86ab1c8161246754739b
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
from "__hss_dynamicsfno_shipment" h
left join "__hss_msdynamicsfo_shipment_line_item" s on h.packing_slip_id = s.packing_slip_id and h.track_number = s.track_number and s.qty_split is distinct from '1'
left join "__hss_shopify_sales_orders" ss on s.order_id = ss.order_name
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "__hss_shopify_sales_order_lines" l on ss.order_id = l.order_id and (regexp_replace(s.order_item_id, 'fixture', '') = regexp_replace(l.line_item_id, 'fixture', '') or s.order_item_id = l.line_item_variant_id) and l.line_item_fulfillable_quantity is distinct from '1'
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
left join "__hss_spf_sales_order_fulfillments" f on ss.order_id = f.order_id and regexp_replace(l.line_item_id, 'fixture', '') = f.line_item_id and f.__destination_id is distinct from '{}' and f.fulfillable_quantity is distinct from '1'
where h.packing_slip_id = @packing_slip_id and h.track_number = @track_number and s.order_item_id is not null and s.qty_split is distinct from '1' and l.line_item_fulfillable_quantity is distinct from '1' and f.id is not null
ORDER BY f.id

-- fixture postgresql-8eb74ea01ac285cb4a8f
WITH prioritized_prices AS (
  SELECT 
    vp.final_price AS price,
    ROW_NUMBER() OVER (
      ORDER BY 
        CASE WHEN vp.style LIKE 'fixture' THEN 0 ELSE 1 END,
        vp.updated_at DESC
    ) AS rn
  FROM "**FixtureVariable1**" vp
  WHERE 
    vp.line_disc_group = @line_disc_group
    AND vp.item_id = @item_id
    AND vp.color = @color
    AND vp.size = @size
)
SELECT price            as tf_catalog_price
FROM prioritized_prices
WHERE rn = 1

-- fixture postgresql-a0020225392507ac729f
select 
  t.order_id                as shopify_sales_order_id
from "__hss_dynamicsfno_shipment_header" s
left join "__hss_shopify_sales_orders" t on t.order_name = s.order_id
where s.__id = @__id

-- fixture postgresql-b301a92aa655eb60c2ff
select 
  s.__id              as __from_id,
  t.__id,
  t.order_id                as __destination_id
from "__hss_dynamicsfno_shipment_header" s
left join "__hss_shopify_sales_orders" t on t.order_name = s.order_id

-- fixture postgresql-b4161eab80e0d1863c33
SELECT DISTINCT
    g.__destination_id                          as price_list_gid, 
    split_part(g.__destination_id, '/', -1)     as price_list_id, 
    p.line_disc_group
FROM "**FixtureVariable1**" p
LEFT JOIN "**FixtureVariable2**" g ON p.line_disc_group = g.group_code
WHERE p.__id = @__id

-- fixture postgresql-c1185353185425b69d5c
select 
  s.__id                        as  __from_id,
  t.__id,
  t.product_variant_id          as __destination_id
from "__hss_msdfo_spf_prices" s
left join "__hss_spf_product_variants" t on t.sku = CONCAT_WS('_',s.item_id, s.size, s.color)
where t.product_status != 'fixture'

-- fixture postgresql-c1917429d647ae2fea23
SELECT TO_CHAR(LEAST(COALESCE(p.updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz) - INTERVAL 'fixture', 'fixture') AS updated_at
from "__hss_shopify_sales_orders" p
where p.updated_at IS NOT NULL
  AND p.updated_at != ''
order by p.updated_at desc
limit 1;

-- fixture postgresql-c3ab6cf732592209f429
select 
  s.__id              as __from_id,
  t.__id,
  t.order_id                as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.order_name = s.order_id

-- fixture postgresql-c9f660bd63ebce267ae9
select 
  t.product_variant_id                 as shopify_variant_id
from "__hss_msdfo_spf_custom_catalog_prices" s
join "__hss_spf_product_variants" t on t.sku = CONCAT_WS('_',s.item_id, s.size, s.color)
where t.product_status != 'fixture'
and s.__id = @__id

-- fixture postgresql-ded061d69bde5be79acf
select 
  s.__id                 as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_id = s.variant_id 
and t.line_disc_group = s.line_disc_group
and t.message_id = s.message_id

-- fixture postgresql-e91e6440426a8aa6c0c1
select 
  s.__id              as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_spf_custom_catalog_prices" s
left join "__hss_msdfo_spf_line_discount_customer_groups" t ON s.line_disc_group = t.group_code

-- fixture postgresql-f13b9f2b3b6142507b50
select 
  s.__id              as __from_id,
  t.__id,
  t.order_id                as __destination_id
from "__hss_dynamicsfno_shipment" s
left join "__hss_shopify_sales_orders" t on t.order_name = s.order_id

-- fixture postgresql-f9d2fe9c7e2cac0f8bb3
SELECT DISTINCT
    g.__destination_id                          as price_list_gid, 
    split_part(g.__destination_id, '/', -1)     as price_list_id, 
    p.line_disc_group
FROM "__hss_msdfo_spf_prices" p
LEFT JOIN "__hss_msdfo_spf_line_discount_customer_groups" g ON p.line_disc_group = g.group_code
WHERE p.__id = @__id

