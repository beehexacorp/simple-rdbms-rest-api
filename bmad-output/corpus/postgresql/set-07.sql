-- fixture postgresql-00b58b55b316b8a0da90
select
    o.__id as __from_id,
    l.__source_id,
    l.__id,
    pv.__source_id as __destination_id
from __hss_woo_so_location_mapping o
left join __hss_woo_so_lines l on l.order_id = o.id
LEFT JOIN __hss_sapo_products_variants pv 
LEFT JOIN __hss_sapo_products p ON pv.product_id = p.id
ON l.sku = pv.sku AND pv.status = 'fixture'
WHERE  pv.__destination_id is not null  
  AND (pv.__destination_id != 'fixture') 
  AND (pv.__destination_id != 'fixture')
  AND (p.__destination_id != '{}')

-- fixture postgresql-0179a45d6bb19b6bbd51
SELECT 
  sp.id    as sapo_product_id
FROM  __hss_sapo_products sp
WHERE EXISTS (SELECT 1 FROM __hss_woo_products_v2 wp WHERE sp.__destination_id = wp.id and wp.__id = @__id )

-- fixture postgresql-0367da3fa033bfc573ce
INSERT INTO __hss_sapo_locked_locations (
    sapo_location_id,
    sapo_location_name
  )
  VALUES (
    @location_id,
    @location_name
  );
  SELECT 1 as result;

-- fixture postgresql-0bca9c13b932bf893dcb
select
    o.__id as __from_id,
    p.__id,
    p.__destination_id as __destination_id
from __hss_woo_recover_stock_variants o
LEFT JOIN __hss_sapo_products p ON o.product_id = p.id
WHERE p.__destination_id <> 'fixture' AND p.__destination_id <> '{}'

-- fixture postgresql-11f710ab1e32479a6fa8
select p.modified_on as date_modified
from __hss_sapo_product_lots_date p
where p.modified_on is not null
order by p.modified_on desc
limit 1;
select s.value as full_pull_mode
from "__hss__profile_settings" s
where upper(s.area) = 'fixture'
  and upper(s.key) = 'fixture';

-- fixture postgresql-15ce19a98bed469caa87
select p.modified_on as date_modified
from __hss_sapo_products p
where p.modified_on is not null
order by p.modified_on desc
limit 1;

-- fixture postgresql-1e8336ddca4449e6263e
SELECT i.__id::text as __id
FROM __hss_sapo_cancelled_orders o
LEFT JOIN __hss_woo_so_lines l on o.code = concat('fixture',l.order_id)
LEFT JOIN __hss_sapo_products_variants v on l.sku = v.sku
INNER JOIN __hss_sapo_inventories_messages i on v.id = i.variant_id
WHERE o.code = @code

-- fixture postgresql-24588c42b8e462fcbcd2
select 
  p.__id as __from_id, 
  v.__id, 
  v.__destination_id, 
  v.product_id,
  v.name,
  v.position,
  v.values
from __hss_sapo_products p
left join __hss_sapo_products_options v on p.id = v.product_id

-- fixture postgresql-29d11dc569b9ea747304
select 
  p.__id as __from_id, 
  p.id as __source_id,
  v.__id, 
  v.__destination_id,
  p.billing_address_phone
from __hss_woo_sales_orders p
left join __hss_woo_customers v on p.billing_address_phone = v.billing_address_phone
where v.__destination_id <> 'fixture' and v.__destination_id <> 'fixture' and v.id = 'fixture' || p.id

-- fixture postgresql-2b1816a1469e3969ed21
select 
  p.__id as __from_id, 
  v.__id, 
  v.__destination_id,
  v.id as sapo_variant_id,
  v.product_id as sapo_product_id
from __hss_woo_variants p
left join __hss_sapo_products_variants v on p.id = v.__destination_id and v.status = 'fixture'

-- fixture postgresql-2caef54476a8bc9b304b
DELETE FROM __hss_sapo_inventories_messages i
WHERE i.__status & 32 > 0
AND EXISTS (
  SELECT 1
  FROM __hss_sapo_products p
  WHERE p.id = i.product_id
  AND p.__destination_id = '{}'
);
SELECT 1 AS result

-- fixture postgresql-2f49912781c4f13c83d9
SELECT array_to_string(array_agg(distinct sapoomni_location_id),',') AS locations
FROM "**FixtureVariable1**"
WHERE (__status & (2|4)) = 0

-- fixture postgresql-30dea010266acea0f59a
select
  case
    when exists (
      select 1
      from __hss_woo_products p
      where p.__status & 2 = 0
        and p.__destination_id is distinct from '{}'
        and p.variation_ids is null
    ) then '2000-01-01'
    else (
      select to_char(max(p.date_modified_gmt::timestamp) - interval 'fixture', 'fixture')
      from __hss_woo_products p
      where p.date_modified_gmt ~ 'fixture'
    )
  end as date_modified;

-- fixture postgresql-31be2cd2c474ea9ccb13
select o.__id                         as __from_id,
    lot2.__id,
    lot2.__source_id                 as __source_id,
    lot2.location_id                 as __destination_id,
    o.id,
    o.number,
    case when lmap.__destination_id = '{}' then lmap.__destination_id else lot2.location_id end as location_id,
    lot2.priority,
    loc.sapoomni_location_name,
    lmap.__pushed_notes             as mapping_pushed_note
from __hss_woo_sales_orders o
inner join __hss_woo_so_location_transformed lot2 on lot2.order_id = o.id and lot2.total::int = o.count_line_item::int
left join __hss_woo_so_location_mapping lmap on lmap.id = lot2.order_id
left join "__hss_sapo_selling_locations" loc on lot2.location_id = loc.sapoomni_location_id
group by o.__id, o.id, o.number, lot2.location_id, lot2.order_id, lot2.min_expiration_date, lot2.__source_id, lot2.priority, lot2.__id, lmap.__pushed_notes, lmap.__destination_id, loc.sapoomni_location_name
order by lot2.priority

-- fixture postgresql-34fecd0e9784de99dc8a
select 1 as message_is_late
from __hss_woo_product_stocks
where id = @woo_id
  and date_modified_gmt > @modified_gmt
limit 1

-- fixture postgresql-3616e0446dd5952090b2
select 
  t.__id as __from_id,
  p.__id, 
  p.__destination_id,
  p.__source_id
from "__hss_sapo_active_promo_variant" t
left join "__hss_sapo_products_variants" v on t.variant_id = v.id and v.status = 'fixture'
left join "__hss_sapo_products" p on p.id = v.product_id
WHERE p.__destination_id != '{}'
AND p.__status & (2|4) = 0

-- fixture postgresql-362dd625b76168270532
select 
  p.__id as __from_id,
  v.__id, 
  v.__destination_id,
  v.combine_promotions,
  v.name as promotion_name,
  v.discount_percent,
  v.discount_amount,
  v.status
from __hss_sapo_coupons_codes p
left join __hss_sapo_coupons v on p.coupon_promotion_id = v.id

-- fixture postgresql-3c4d02273ba968a5b1e8
select 1
from __hss_sapo_inventories_messages p
where 
  p.__id = @item_id::uuid
  and exists (
    select 1 
    from __hss_sapo_products v 
    where v.id = p.product_id and v.__destination_id is not null
  )

-- fixture postgresql-428914dd45adca9f4b1d
select 
  t.__id as __from_id,
  v.__id, 
  v.__source_id,
  v.__destination_id,
  v.__destination_id as product_id,
  v.sku,
  v.variant_retail_price,
  v.opt1,
  v.opt2,
  v.opt3
from "__hss_sapo_active_promo_variant" t
left join "__hss_sapo_products_variants" v on t.variant_id = v.id and v.status = 'fixture'
WHERE v.__status & (2|4) = 0

-- fixture postgresql-4713e6b53e3f7d39c8e6
SELECT
  v.name AS opt_name,
  v.position AS opt_position,
  v.values AS opt_values
FROM __hss_sapo_products p
LEFT JOIN __hss_sapo_products_options v ON p.id = v.product_id
WHERE p.__id = @__id
  AND v.id IS NOT NULL
  AND v.__destination_id IS DISTINCT FROM '{}'

-- fixture postgresql-47c0cee99713bba8cc72
select 
  t.__id as __from_id,
  p.__id, 
  p.__destination_id,
  p.__source_id
from "**FixtureVariable1**" t
left join "**FixtureVariable2**" v on t.variant_id = v.id and v.status = 'fixture'
left join "**FixtureVariable3**" p on p.id = v.product_id
WHERE p.__destination_id != '{}'
AND p.__status & (2|4) = 0

-- fixture postgresql-4a1a13487659f3446bff
select s.__id                 as __from_id,
  t.__id,
  t.__source_id,
  t.__destination_id,
  t.discount_percent,
  t.discount_amount,
  l.code as coupon_code,
  t.combine_promotions
from "__hss_woo_sales_orders" s
left join "__hss_sapo_coupons_codes" l on lower(l.code) = s.coupon_code
left join "__hss_sapo_coupons" t on t.id = l.coupon_promotion_id

-- fixture postgresql-4aac97389f23cee59480
with candidates as (
  select p.id from __hss_woo_products p
  where p.__status & 2 = 0
    and p.__destination_id is distinct from '{}'
  union
  select w.product_id from __hss_woo_variants w
  where coalesce(w.__destination_id, '')
    not in ('{}', 'fixture', 'fixture')
)
select coalesce(string_agg(r.id, ',' order by r.id::bigint), '') as ids
from (
  select c.id
  from candidates c
  left join "__hss_woo_product_verifications" v
    on v.id = c.id
  where c.id ~ 'fixture'
  order by coalesce(v.__last_seen, 0), c.id::bigint
  limit (
    select coalesce(max(s.value::int), 500)
    from "__hss__profile_settings" s
    where upper(s.area) = 'fixture'
      and upper(s.key) = 'fixture' and s.value ~ 'fixture'
  )
) r;

-- fixture postgresql-4e2ea51c3c3940e44985
SELECT 
  ignored_category_ids AS ignored_category_id
FROM __hss_schema_ignored_category_ids

-- fixture postgresql-5135bb41894abeaa5f34
select coalesce(string_agg(s.id, ',' order by s.id::bigint), '') as ids
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" v
  on v.id = s.id
where s.id ~ 'fixture'
  and greatest(
    case when s.suspected_at ~ 'fixture'
      then s.suspected_at::bigint else 0 end,
    s.__updated_at
  ) > coalesce(v.__last_seen, 0);

-- fixture postgresql-59fca754223f0ea47351
select
  p.__id as __from_id,
  v.__id,
  v.__destination_id,
  v.opt1,
  v.opt2,
  v.opt3,
  w.id as woo_variation_id,
  w.sku as woo_sku
from __hss_sapo_inventories_messages p
left join __hss_sapo_products_variants v on p.variant_id = v.id
left join __hss_sapo_products sp on sp.id = v.product_id
left join __hss_woo_variants w
  on w.id = v.__destination_id
  and w.sku = v.sku
  and w.product_id = sp.__destination_id
  and coalesce(w.__destination_id, '')
    not in ('{}', 'fixture', 'fixture')

-- fixture postgresql-6514d098f65c4f5be8f1
SELECT array_to_string(array_agg(distinct sapoomni_location_id),',') AS locations
FROM "__hss_sapo_selling_locations"
WHERE (__status & (2|4)) = 0

-- fixture postgresql-652df13ccd016b050bcf
select p.modified_on as date_modified
from __hss_sapo_product_lots_date p
where p.modified_on is not null
order by p.modified_on desc
limit 1;
select s.value as full_pull_mode
from "**FixtureVariable1**" s
where upper(s.area) = 'fixture'
  and upper(s.key) = 'fixture';

-- fixture postgresql-677f678cea23d634454e
select woo_created_date, woo_modified_date
from __hsr_variant_mismatched
order by created_on desc, modified_on desc
limit 1;

-- fixture postgresql-68f4eaa058991f16c2d2
UPDATE __hss_sapo_products
SET 
  __destination_id = NULL,
  __status = 1
WHERE category_id = @ignored_category_id;
SELECT @ignored_category_id as ignored_category_id;

-- fixture postgresql-6923d0e0c5d955dd1138
SELECT v.id         AS variant_id,
      pv.discount_value      AS discount_value,
      pv.start_date          AS start_date, 
      pv.end_date            AS end_date, 
      v.variant_retail_price AS variant_retail_price,
      CASE
          WHEN pv.discount_value LIKE 'fixture' AND pv.discount_value IS NOT NULL THEN v.variant_retail_price::decimal -
                                                                              (v.variant_retail_price::decimal * replace(pv.discount_value, '%', '')::decimal / 100)
          ELSE CASE
                    WHEN pv.discount_value IS NOT NULL THEN v.variant_retail_price::decimal - pv.discount_value::decimal
                    ELSE v.variant_retail_price::decimal END END AS discount_price
FROM __hss_sapo_products_variants v
        LEFT JOIN __hss_sapo_promotions_variants pv
                  ON v.id = pv.variant_id AND
                      pv.status = 'fixture'
WHERE v.__destination_id IS NOT NULL AND v.status = 'fixture'
ORDER BY variant_id, pv.start_date DESC, pv.code DESC

-- fixture postgresql-694760551e6ca26e2f3f
select 
  p.__id as __from_id, 
  v.__id, 
  v.__destination_id,
  v.name,
  v.position
from __hss_sapo_inventories_messages p
left join __hss_sapo_products_options v on p.product_id = v.product_id
order by v.position

-- fixture postgresql-6eef032070962ea1827b
SELECT
      l.status  as order_status
  FROM __hss_woo_so_location_mapping o
  JOIN __hss_woo_sales_orders l             ON l.id = o.id
  WHERE o.__id = @__id

-- fixture postgresql-6f1de6ad74ca158fe317
select p.cancelled_on as date_modified
from __hss_sapo_cancelled_orders p
where p.cancelled_on is not null
order by p.cancelled_on desc
limit 1;

-- fixture postgresql-6ffd7bdbca91cc15d139
select 
  p.__id as __from_id, 
  v.__id, 
  v.__destination_id,
  v.sku,
  ROW_NUMBER() OVER (PARTITION BY p.__id, v.sku) AS index
from __hss_sapo_products p
left join __hss_sapo_products_variants v on p.id = v.product_id 
order by index

-- fixture postgresql-715c756c7b0746339b65
select
    o.__id as __from_id,
    p.__id,
    p.__destination_id as __destination_id
from __hss_woo_recover_stock_variants o
LEFT JOIN __hss_sapo_products_variants p ON o.id = p.id
WHERE p.__destination_id <> 'fixture' AND p.__destination_id <> '{}'

-- fixture postgresql-71cdf4681174f19f59b4
SELECT 
    array_to_string(
                array [
                            case when sv.id is null then '{}' end
                    ],
                    concat(chr(13), chr(10))
                )  as issues,
    wp.name                         AS woo_product_name,
    wv.product_id                   AS woo_product_id,
    wv.sku                          AS woo_sku,
    wv.id                           AS woo_variation_id,
    sv.id                           AS sapo_variant_id,
    sv.sku                          AS sapo_sku,
    wv.date_created                 AS woo_created_date,
    wv.date_modified                AS woo_modified_date,
    sv.created_on                   AS sapo_created_date,
    sv.modified_on                  AS sapo_modified_date
FROM __hss_woo_variants wv
LEFT JOIN __hss_sapo_products_variants sv ON wv.id = sv.__destination_id
INNER JOIN __hss_woo_products wp ON wv.product_id = wp.id
WHERE ((@created_on = '' and @modified_on = '') 
      or ( wv.date_created > @created_on) 
      or (wv.date_created = @created_on and wv.date_modified > @modified_on))  
ORDER BY wv.id
LIMIT @__limit;

-- fixture postgresql-774817abd7805419108d
SELECT 
  pv.__source_id as variant_id
FROM __hss_woo_so_lines l 
LEFT JOIN __hss_sapo_products_variants pv 
ON l.sku = pv.sku AND pv.status = 'fixture'
WHERE  pv.__destination_id is not null  
  AND (pv.__destination_id != 'fixture') 
  AND (pv.__destination_id != 'fixture') 
  AND l.id = @id
LIMIT 1;

-- fixture postgresql-77c0838465b6636f1e23
UPDATE  __hss_woo_products
SET __destination_id = '{}'
WHERE  product_id = @product_id;
SELECT id FROM __hss_woo_products WHERE product_id = @product_id

-- fixture postgresql-784b4b49e74bf37acddc
select 
  p.__id as __from_id,
  v.__id, 
  v.__destination_id
from __hss_sapo_products_variants p
left join __hss_sapo_products v on p.product_id = v.id 
where v.__destination_id not in ('fixture', 'fixture', 'fixture', '{}')

-- fixture postgresql-7d6e34f188acaa103f0c
UPDATE __hss_woo_variants
SET __destination_id = '{}'
WHERE product_id = @product_id::varchar
  AND NOT (id = ANY(string_to_array(@variation_ids::text, ',')))
  AND __destination_id IS DISTINCT FROM '{}'
  AND __destination_id IS DISTINCT FROM 'fixture'
  AND __destination_id IS DISTINCT FROM 'fixture';
SELECT @product_id AS product_id

-- fixture postgresql-7de5d353b7bdf86ebc3c
select date_modified
from __hss_woo_sales_orders p
where p.date_created is not null
order by p.date_created desc
limit 1;

-- fixture postgresql-7e9ec261436545e49f1e
SELECT
      array_to_string(array_agg(distinct l.sapoomni_location_id), ',') AS selling_location_ids
  FROM __hss_sapo_products_variants v
  CROSS JOIN "**FixtureVariable1**" l
  WHERE v.__id = @__id
    AND (l.__status & (2|4)) = 0

-- fixture postgresql-7f5fda2306dabedb28fe
select 
  s.__id         as __from_id,
  t.__id,
  t.__destination_id
from __hss_woo_products_v2 s
left join __hss_sapo_products t on s.id = t.__destination_id

-- fixture postgresql-841b33b5bde6f8862f14
select 
  o.id,
  o.number,
  o.customer_id,
  c.billing_address_email,
  c.billing_address_last_name,
  o.date_created,
  o.date_completed,
  o.status,
  o.total,
  o.__pushed_notes as pushed_note,
  case when o."__pushed_notes" ~ 'fixture'  then 'fixture'
    when o."__pushed_notes" ~ 'fixture'	then 'fixture' 
    else '' end as handling_guide
from "__hss_woo_sales_orders" o
left join "__hss_woo_customers" c on o.customer_id = c.id
where o."__destination_id" is null and o."__destination_id" is distinct from '{}' and o.__status != 33 and o.__status != 32 limit @limit

-- fixture postgresql-896c806ee930e8765f75
select
    o.__id as __from_id,
    pv.__source_id,
    pv.__id,
    pv.__source_id as __destination_id
from __hss_woo_sales_orders o
left join __hss_woo_so_lines l on l.order_id = o.id
LEFT JOIN __hss_sapo_products_variants pv 
LEFT JOIN __hss_sapo_products p ON pv.product_id = p.id
ON l.sku = pv.sku AND pv.status = 'fixture'
WHERE  pv.__destination_id is not null  
  AND (pv.__destination_id != 'fixture') 
  AND (pv.__destination_id != 'fixture')
  AND (p.__destination_id != '{}')

-- fixture postgresql-8bcc46109cc6dfd75139
DELETE FROM __hss_woo_so_location_transformed
WHERE order_id = @order_id;
UPDATE __hss_woo_so_location_mapping
SET __destination_id = null
WHERE id = @order_id;
select 1 as result

-- fixture postgresql-9c5ba9252d90e2f18986
select date_modified
from __hss_woo_hidden_products p
where p.date_modified is not null
order by p.date_modified desc
limit 1;

-- fixture postgresql-a57a75f804bbe16539f4
select to_char(now(), 'fixture') as dt, to_char(now(), 'fixture') as ts

-- fixture postgresql-af70fe7071af3239eb70
select 
  p.__id as __from_id, 
  o.__id, 
  o.__destination_id,
  o.name,
  o.position
from "__hss_sapo_active_promo_variant" p
left join "__hss_sapo_products_variants" v on p.variant_id = v.id and v.status = 'fixture'
left join "__hss_sapo_products_options" o on o.product_id = v.product_id
order by o.position

-- fixture postgresql-b0048eb01ac3964534b8
select 
  p.__id as __from_id, 
  v.__id, 
  v.__destination_id,
  v.name,
  v.position
from __hss_sapo_products_variants p
left join __hss_sapo_products_options v on p.product_id = v.product_id
where p.status = 'fixture'
order by v.position

-- fixture postgresql-b7759f5fc662b88195ab
select 
  t.__id as __from_id,
  v.__id, 
  v.__source_id,
  v.__destination_id,
  v.__destination_id as product_id,
  v.sku,
  v.variant_retail_price,
  v.opt1,
  v.opt2,
  v.opt3
from "**FixtureVariable1**" t
left join "**FixtureVariable2**" v on t.variant_id = v.id and v.status = 'fixture'
WHERE v.__status & (2|4) = 0

-- fixture postgresql-b83f22ec799b93c393b7
select o.__id                         as __from_id,
    lot2.__id,
    lot2.__source_id                 as __source_id,
    lot2.location_id                 as __destination_id,
    o.id,
    o.number,
    case when lmap.__destination_id = '{}' then lmap.__destination_id else lot2.location_id end as location_id,
    lot2.priority,
    loc.sapoomni_location_name,
    lmap.__pushed_notes             as mapping_pushed_note
from __hss_woo_sales_orders o
inner join __hss_woo_so_location_transformed lot2 on lot2.order_id = o.id and lot2.total::int = o.count_line_item::int
left join __hss_woo_so_location_mapping lmap on lmap.id = lot2.order_id
left join "**FixtureVariable1**" loc on lot2.location_id = loc.sapoomni_location_id
group by o.__id, o.id, o.number, lot2.location_id, lot2.order_id, lot2.min_expiration_date, lot2.__source_id, lot2.priority, lot2.__id, lmap.__pushed_notes, lmap.__destination_id, loc.sapoomni_location_name
order by lot2.priority

-- fixture postgresql-b8a51642f8b1192d97d9
DELETE FROM __hss_sapo_inventories_messages i
WHERE i.__updated_at < EXTRACT(EPOCH FROM(@dt::date - interval 'fixture'))* 1000
and i.__destination_id is not null;
SELECT 1 AS result

-- fixture postgresql-ba057d65e720fc8d9310
SELECT
      pv.status as order_status
  FROM __hss_woo_so_location_mapping o
  JOIN __hss_woo_so_lines l             ON l.order_id = o.id
  JOIN __hss_sapo_products_variants pv  ON l.sku = pv.sku
  JOIN __hss_sapo_products p            ON pv.product_id = p.id
  WHERE pv.status = 'fixture' and o.__id = @__id

-- fixture postgresql-ba322d99b40adc569fb6
select 
  p.__id as __from_id, 
  o.__id, 
  o.__destination_id,
  o.name,
  o.position
from "**FixtureVariable1**" p
left join "**FixtureVariable2**" v on p.variant_id = v.id and v.status = 'fixture'
left join "**FixtureVariable3**" o on o.product_id = v.product_id
order by o.position

-- fixture postgresql-bb3f5175d594c2d1d98d
with candidates as (
  select p.id from __hss_woo_products p
  where p.__status & 2 = 0
    and p.__destination_id is distinct from '{}'
  union
  select w.product_id from __hss_woo_variants w
  where coalesce(w.__destination_id, '')
    not in ('{}', 'fixture', 'fixture')
)
select coalesce(string_agg(r.id, ',' order by r.id::bigint), '') as ids
from (
  select c.id
  from candidates c
  left join "**FixtureVariable1**" v
    on v.id = c.id
  where c.id ~ 'fixture'
  order by coalesce(v.__last_seen, 0), c.id::bigint
  limit (
    select coalesce(max(s.value::int), 500)
    from "**FixtureVariable2**" s
    where upper(s.area) = 'fixture'
      and upper(s.key) = 'fixture' and s.value ~ 'fixture'
  )
) r;

-- fixture postgresql-bb73b1becf2f9f5b17de
DELETE FROM __hss_woo_so_location_transformed
WHERE order_id = @order_id AND location_id <> @location_id;
select 1 as result

-- fixture postgresql-bdd57ec68538ba1a0364
SELECT
      array_to_string(array_agg(distinct l.sapoomni_location_id), ',')                              AS selling_location_ids,
      max(case when l.sapoomni_location_id = p.location_id then '1' else '1' end)                   AS is_selling_location
  FROM __hss_sapo_inventories_messages p
  CROSS JOIN "__hss_sapo_selling_locations" l
  WHERE p.__id = @__id
    AND (l.__status & (2|4)) = 0

-- fixture postgresql-be21d6d21548d2df82eb
select 
  sv.id as sapo_variant_id, 
  sv."name" as sapo_variant_name, 
  sv.product_id as sapo_product_id, 
  sv.sku,
  sv.status,
  pv.discount_value,
  pv.start_date as discount_start,
  sv.variant_retail_price as sapo_price,
  wv.regular_price as woo_price,
  wv.id as woo_id,
  case when sv."__destination_id" is not null then 'fixture' else 'fixture' end as variant_status,
  case when wv.regular_price::numeric = sv.variant_retail_price::numeric  then 'fixture' else 'fixture' end as price_status
from  __hss_sapo_products_variants sv 
left join  __hss_woo_variants wv on sv.sku = wv.sku and sv.status = 'fixture'
left join __hss_sapo_active_promo_variant pv on pv.variant_id = sv.id
WHERE (sv.id > @sapo_variant_id)
ORDER BY sv.id  
LIMIT {{ fixture_value }}

-- fixture postgresql-bf9cf69ed040b1cfa5c0
UPDATE __hss_woo_variants
SET __destination_id = '{}'
WHERE id = @variation_id::varchar
  AND __destination_id IS DISTINCT FROM '{}'
  AND __destination_id IS DISTINCT FROM 'fixture'
  AND __destination_id IS DISTINCT FROM 'fixture';
SELECT @variation_id AS id

-- fixture postgresql-c128d49082e5a9e00aa0
SELECT
      array_to_string(array_agg(distinct l.sapoomni_location_id), ',')                              AS selling_location_ids,
      max(case when l.sapoomni_location_id = p.location_id then '1' else '1' end)                   AS is_selling_location
  FROM __hss_sapo_inventories_messages p
  CROSS JOIN "**FixtureVariable1**" l
  WHERE p.__id = @__id
    AND (l.__status & (2|4)) = 0

-- fixture postgresql-c2b94c3cb2d722a5154a
select *
from (
    select
        *,
        case
        when s.location_id = '1' then 0
        else row_number() over (partition by s.order_id order by s.min_expiration_date) end as priority
    from (
        select lot3.location_id,
          l2.order_id,
          min(lot3.expiration_date) as min_expiration_date,
          count(distinct l2.sku)    as total
        from __hss_sapo_product_lots_date_inventory lot3
        inner join (
            SELECT 
                l.order_id,
                l.sku,
                l.quantity,
                pv.__source_id as __destination_id
            FROM __hss_woo_so_lines l 
            LEFT JOIN __hss_sapo_products_variants pv 
            ON l.sku = pv.sku AND pv.status = 'fixture'
        ) l2 on l2.__destination_id = lot3.variant_id
        where (lot3.onhand::float8 >= l2.quantity::float8)
            and (lot3.available::float8 >= l2.quantity::float8)
            and exists (select 1 from "**FixtureVariable1**" m
            where m.sapoomni_location_id = lot3.location_id
            and (m.__status & (2|4)) = 0
            and not exists (
              select 1 
              from __hss_sapo_locked_locations l 
              where m.sapoomni_location_id = l.sapo_location_id
              ))
        group by lot3.location_id, l2.order_id) s

    ) s
where s.order_id = @order_id

-- fixture postgresql-c9e2b3a2a7a0032b2468
select 
  p.__id as __from_id,
  v.__id, 
  v.__source_id,
  v.__destination_id
from __hss_sapo_inventories_messages p
left join __hss_sapo_products v on p.product_id = v.id
where v.__destination_id != '{}'

-- fixture postgresql-d1386ba7573987acef2b
select 1 as message_is_late
from **FixtureVariable1**
where id = @woo_id
  and date_modified_gmt > @modified_gmt
limit 1

-- fixture postgresql-d2e6b29368a81a3c8868
select *
  from (
    select o.__id                     as __from_id,
      lot.lots_date_id,
      lot.variant_id,
      lot.location_id,
      lot.product_id,
      lot.available,
      lot.onhand,
      lot.expiration_date,
      l.sku,
      l.quantity,
      l.price,
      l.subtotal,
      pv.variant_retail_price,
      CASE WHEN (l.quantity::decimal > 0) THEN (((pv.variant_retail_price::decimal * l.quantity::decimal) - l.subtotal::decimal) / l.quantity::decimal) ELSE 0 END  AS discount_value,
      row_number() over (partition by o.__id, l.__id, lot.location_id order by lot.expiration_date) as __rn
    from __hss_woo_sales_orders o
    left join (
            SELECT 
                l.__id,
                l.__source_id,
                l.order_id,
                l.sku,
                l.quantity,
                l.price,
                l.subtotal,
                pv.__source_id as __destination_id
            FROM __hss_woo_so_lines l 
            LEFT JOIN __hss_sapo_products_variants pv 
            ON l.sku = pv.sku AND pv.status = 'fixture'
        ) l on l.__source_id = o.__source_id
    left join __hss_sapo_products_variants pv on l.__destination_id = pv.id and pv.status = 'fixture'
    left join __hss_sapo_product_lots_date_inventory lot on lot.variant_id = l.__destination_id
    where o.id = @id
      and lot.location_id = @location_id
      and lot.onhand::float8 >= l.quantity::float8
)
s where __rn = 1;

-- fixture postgresql-d3df56a87b5ef5cd6bfc
select *
from (
    select
        *,
        case
        when s.location_id = '1' then 0
        else row_number() over (partition by s.order_id order by s.min_expiration_date) end as priority
    from (
        select lot3.location_id,
          l2.order_id,
          min(lot3.expiration_date) as min_expiration_date,
          count(distinct l2.sku)    as total
        from __hss_sapo_product_lots_date_inventory lot3
        inner join (
            SELECT 
                l.order_id,
                l.sku,
                l.quantity,
                pv.__source_id as __destination_id
            FROM __hss_woo_so_lines l 
            LEFT JOIN __hss_sapo_products_variants pv 
            ON l.sku = pv.sku AND pv.status = 'fixture'
        ) l2 on l2.__destination_id = lot3.variant_id
        where (lot3.onhand::float8 >= l2.quantity::float8)
            and (lot3.available::float8 >= l2.quantity::float8)
            and exists (select 1 from "__hss_sapo_selling_locations" m
            where m.sapoomni_location_id = lot3.location_id
            and (m.__status & (2|4)) = 0
            and not exists (
              select 1 
              from __hss_sapo_locked_locations l 
              where m.sapoomni_location_id = l.sapo_location_id
              ))
        group by lot3.location_id, l2.order_id) s

    ) s
where s.order_id = @order_id

-- fixture postgresql-d7586cf9844629f0d5b5
SELECT
      array_to_string(array_agg(distinct l.sapoomni_location_id), ',') AS selling_location_ids
  FROM __hss_sapo_products_variants v
  CROSS JOIN "__hss_sapo_selling_locations" l
  WHERE v.__id = @__id
    AND (l.__status & (2|4)) = 0

-- fixture postgresql-dc96c8ddef60a8df2dc5
select coalesce(string_agg(s.id, ',' order by s.id::bigint), '') as ids
from "__hss_woo_product_suspects" s
left join "__hss_woo_product_verifications" v
  on v.id = s.id
where s.id ~ 'fixture'
  and greatest(
    case when s.suspected_at ~ 'fixture'
      then s.suspected_at::bigint else 0 end,
    s.__updated_at
  ) > coalesce(v.__last_seen, 0);

-- fixture postgresql-e7c335d4d2b85e4c3a28
UPDATE __hss_sapo_products
SET 
  __destination_id = '{}',
  __status = 4
WHERE category_id = @ignored_category_id;
SELECT @ignored_category_id as ignored_category_id;

-- fixture postgresql-f4c894302d3f469c042a
SELECT __destination_id
FROM __hss_sapo_products WHERE id = @sapo_id
LIMIT 1

-- fixture postgresql-fc554f93c4a6de4ed440
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture

-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
-- fixture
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
ALTER TABLE __hss_woo_products
  ADD COLUMN IF NOT EXISTS variation_ids text;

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

-- fixture postgresql-fd89cf9097cbefb61ef1
UPDATE __hss_woo_variants
SET __destination_id = '{}'
WHERE product_id = @product_id::varchar
  AND @is_present::text IN ('1', '1')
  AND (
    @is_present::text = '1'
    OR NOT (id = ANY(string_to_array(trim(both '{}' from @variation_ids::text), ',')))
  )
  AND __destination_id IS DISTINCT FROM '{}'
  AND __destination_id IS DISTINCT FROM 'fixture'
  AND __destination_id IS DISTINCT FROM 'fixture';
UPDATE __hss_woo_products
SET __destination_id = '{}'
WHERE id = @product_id::varchar
  AND @is_present::text = '1'
  AND __destination_id IS DISTINCT FROM '{}';
SELECT @product_id AS product_id

-- fixture postgresql-fefde26b7a673ac948c6
SELECT 
    COALESCE((
      SELECT 
          v.product_id
      FROM __hss_woo_variants v
      INNER JOIN __hss_woo_products p 
      ON  p.id = v.product_id AND 
          (p.__destination_id IS DISTINCT FROM '{}' AND p.__status & 2 = 0)
      WHERE v.sku = @sku AND v.__destination_id IS DISTINCT FROM '{}' AND v.__status & 2 = 0
      LIMIT 1),'') AS id,
    @dependencies_size AS dependencies_size,
    (@index::INTEGER + 1) AS index;

