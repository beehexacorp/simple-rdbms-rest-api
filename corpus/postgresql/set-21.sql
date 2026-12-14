-- fixture postgresql-0497ac080f05b0264865
select 
  s.__id as __from_id,
  t.__id,
  t.__source_id as __destination_id
from "__hss_backorder_item_estimated_dates_2" s
left join "__hss_backorder_shopify_product_variants" t on t.barcode = s.barcode

-- fixture postgresql-04f77ce8323d688d38b6
select
  'fixture' as key,
  now() as value

-- fixture postgresql-0f226164be3533613718
select
  e.__id as id
from "__hss_backorder_item_estimated_dates_2" e
where e.__status & (2|4) = 0
  and (
    case
      when trim(e.estimated_date) ~ 'fixture'
        then trim(e.estimated_date)::timestamptz
      when trim(e.estimated_date) ~ 'fixture'
        then to_timestamp(trim(e.estimated_date), 'fixture')
      when trim(e.estimated_date) ~ 'fixture'
        then to_timestamp(trim(e.estimated_date), 'fixture')
      else null
    end
  ) < now()

-- fixture postgresql-122f0b9a9e198aefc9e8
SELECT
  i.barcode
FROM "**FixtureVariable1**" i
WHERE i.__status & (2|4) = 0
  AND i.item_style_color = @item_style_color
LIMIT 1

-- fixture postgresql-13b51c65de4d738c4038
select __id as id
from "**FixtureVariable1**" i
where i.last_seen_time < @last_seen_time and i.__status & (2|4) = 0

-- fixture postgresql-5ff621c5e6d4b304e19b
SELECT
  m.metafield_key as tf_metafield_key,
  m.name_space    as tf_metafield_namespace,
  m.type          as tf_metafield_type
FROM "__hss_backorder_warehouse_metafields" m
WHERE m.__status & (2|4) = 0
  AND upper(trim(m.warehouse)) = upper(trim(@warehouse))
LIMIT 1

-- fixture postgresql-6569c20f06d26354166b
select
  s.__id as __from_id,
  t.__id,
  t.metafield_key as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t
  on upper(trim(t.warehouse)) = upper(trim(s.warehouse))
  and t.__status & (2|4) = 0
  and coalesce(trim(t.metafield_key), '') <> ''

-- fixture postgresql-6eef991c5d4639af3046
select __id as id
from "__hss_backorder_items" i
where i.last_seen_time < @last_seen_time and i.__status & (2|4) = 0

-- fixture postgresql-700a4d9bdd699e3928d9
select
  s.__id as __from_id,
  t.__id,
  t.__source_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.barcode = s.barcode

-- fixture postgresql-7173cdd7de1cf88e7629
SELECT
  i.estimated_date
FROM "**FixtureVariable1**" i
WHERE i.__status & (2|4) = 0
  AND i.item_style_color = @item_style_color
LIMIT 1

-- fixture postgresql-7c57e5217257823f4d0d
select
  s.__id as __from_id,
  t.__id,
  t.metafield_key as __destination_id
from "__hss_backorder_item_estimated_dates_2" s
left join "__hss_backorder_warehouse_metafields" t
  on upper(trim(t.warehouse)) = upper(trim(s.warehouse))
  and t.__status & (2|4) = 0
  and coalesce(trim(t.metafield_key), '') <> ''

-- fixture postgresql-8aeddd4adad0d0541385
SELECT
  key,
  value
FROM "__hss_backorder_profile_settings"
WHERE __status & (2|4) = 0

-- fixture postgresql-8ca06555b3b50f53b0bd
select 1 as done

-- fixture postgresql-945db316df682153e520
select __id as id
from "__hss_backorder_item_estimated_dates_2" i
where i.last_seen_time < @last_seen_time and i.__status & (2|4) = 0

-- fixture postgresql-b4c614c5b964abe318c1
select
  s.__id as __from_id,
  t.__id,
  t.__source_id as __destination_id
from "__hss_backorder_items" s
left join "__hss_backorder_shopify_product_variants" t on t.barcode = s.barcode

-- fixture postgresql-b5177e8675fba0701208
select
  e.__id as id
from "__hss_backorder_items" e
where e.__status & (2|4) = 0
  and (
    case
      when trim(e.estimated_date) ~ 'fixture'
        then trim(e.estimated_date)::timestamptz
      when trim(e.estimated_date) ~ 'fixture'
        then to_timestamp(trim(e.estimated_date), 'fixture')
      when trim(e.estimated_date) ~ 'fixture'
        then to_timestamp(trim(e.estimated_date), 'fixture')
      else null
    end
  ) < now()

-- fixture postgresql-c28878602d26886f970b
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.item_style_color = s.item_style_color

-- fixture postgresql-cbbc78a4f56f7d7a100c
select 
  s.__id as __from_id,
  t.__id,
  t.__source_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.barcode = s.barcode

-- fixture postgresql-d2caaf8efc6b0a15323e
select
  e.__id as id
from "**FixtureVariable1**" e
where e.__status & (2|4) = 0
  and (
    case
      when trim(e.estimated_date) ~ 'fixture'
        then trim(e.estimated_date)::timestamptz
      when trim(e.estimated_date) ~ 'fixture'
        then to_timestamp(trim(e.estimated_date), 'fixture')
      when trim(e.estimated_date) ~ 'fixture'
        then to_timestamp(trim(e.estimated_date), 'fixture')
      else null
    end
  ) < now()

-- fixture postgresql-dd7136d45242f01cd127
SELECT
  m.metafield_key as tf_metafield_key,
  m.name_space    as tf_metafield_namespace,
  m.type          as tf_metafield_type
FROM "**FixtureVariable1**" m
WHERE m.__status & (2|4) = 0
  AND upper(trim(m.warehouse)) = upper(trim(@warehouse))
LIMIT 1

-- fixture postgresql-e6d377360bd27cf166ec
SELECT
  key,
  value
FROM "__hss_backorder_excel_settings_2"
WHERE __status & (2|4) = 0
  AND area = 'fixture'

-- fixture postgresql-ebead633683c4cb4adad
select __id as id 
from "**FixtureVariable1**"
where item_style_color = @item_style_color

-- fixture postgresql-ece9d3be8a01d6772144
SELECT
  key,
  value
FROM "**FixtureVariable1**"
WHERE __status & (2|4) = 0
  AND area = 'fixture'

-- fixture postgresql-fa65c7118387bb39b61b
SELECT TO_CHAR(TO_TIMESTAMP(p.updated_at,'fixture') + INTERVAL '1' DAY, 'fixture') AS updated_at
FROM "__hss_backorder_shopify_product_variants" p
ORDER BY p.updated_at DESC
LIMIT 1;

-- fixture postgresql-fd84459da3c82490bb0e
SELECT
  key,
  value
FROM "**FixtureVariable1**"
WHERE __status & (2|4) = 0

