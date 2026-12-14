-- fixture postgresql-0c268bafc1ce99a82e2c
SELECT
  COALESCE(
    (
      SELECT to_char(
        to_timestamp(updated_at_line, 'fixture') - INTERVAL 'fixture',
        'fixture'
      )
      FROM "__hss_msdfo_shipments"
      WHERE updated_at_line IS NOT NULL AND updated_at_line <> ''
      ORDER BY updated_at_line DESC
      LIMIT 1
    ),
    (
      SELECT value
      FROM "__hss_profile_settings"
      WHERE key = 'fixture'
      LIMIT 1
    )
  ) AS last_updated_at

-- fixture postgresql-0d55845f6229f838ab03
SELECT 
  v.delivery_date        AS tf_shipment_date,
  v.tracking_url         AS tf_tracking_url
FROM **FixtureVariable1** v
where v.packing_slip_number = @packing_slip_id

-- fixture postgresql-102e6831d3953006e210
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.d365_sales_id = s.sales_order_number

-- fixture postgresql-11f8691b9ab9940142f4
select 
  s.__id                   as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.d365_sales_id = s.d365_sales_order

-- fixture postgresql-12f430fdf658a01e99b3
SELECT 
  v.delivery_date        AS tf_shipment_date,
  v.tracking_url         AS tf_tracking_url
FROM __hss_msdfo_tracking_infos v
where v.packing_slip_number = @packing_slip_id

-- fixture postgresql-246f460ee757f23b9bef
select 
  s.__id         as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_invoices" s
left join "__hss_msdfo_sales_orders" t on t.d365_sales_id = s.d365_sales_order

-- fixture postgresql-2890536a958cc8dce8aa
SELECT 
  v.value as simple_rdbms_connection_id
FROM **FixtureVariable1** v
WHERE v.key = 'fixture'
AND v.__status & (2|4) = 0

-- fixture postgresql-2af0ed79530669a41a59
SELECT 
  v.value as destination_table
FROM **FixtureVariable1** v
WHERE v.key = 'fixture'
AND v.__status & (2|4) = 0

-- fixture postgresql-30aaf7758023284ca1cb
SELECT
  COALESCE(
    (
      SELECT to_char(
              to_timestamp(updated_at_header, 'fixture') - INTERVAL 'fixture',
              'fixture'
            )
      FROM "**FixtureVariable1**"
      WHERE updated_at_header IS NOT NULL AND updated_at_header <> ''
      ORDER BY updated_at_header DESC
      LIMIT 1
    ),
    (
      SELECT value
      FROM "**FixtureVariable2**"
      WHERE key = 'fixture'
      LIMIT 1
    )
  ) AS last_updated_at

-- fixture postgresql-477c3da4e8939f82b618
SELECT
  COALESCE(
    (
      SELECT to_char(
              to_timestamp(delivery_date, 'fixture') - INTERVAL 'fixture',
              'fixture'
            )
      FROM "**FixtureVariable1**"
      WHERE delivery_date IS NOT NULL AND delivery_date <> ''
      ORDER BY delivery_date DESC
      LIMIT 1
    ),
    (
      SELECT value
      FROM "**FixtureVariable2**"
      WHERE key = 'fixture'
      LIMIT 1
    )
  ) AS delivery_date

-- fixture postgresql-64c2f0732e15121dfa67
SELECT 
  v.po_number           as tf_order_number
FROM **FixtureVariable1** v
where v.d365_sales_id = @d365_sales_order

-- fixture postgresql-687909978e63f00cad3a
select 
  s.__id                  as __from_id,
  t.__id,
  t.packing_slip_number   as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.packing_slip_number = s.packing_slip_id

-- fixture postgresql-74cef57d0a32bd6c41ab
SELECT 
  v.status       AS tf_order_status
FROM __hss_msdfo_order_headers v
where v.sales_order_number = @d365_sales_id

-- fixture postgresql-8854a45a8475796d735a
SELECT 
  v.value as simple_rdbms_connection_id
FROM __hss_profile_settings v
WHERE v.key = 'fixture'
AND v.__status & (2|4) = 0

-- fixture postgresql-97ee0ba5eb994dcad5b2
SELECT 
  value 
FROM "**FixtureVariable1**" 
WHERE __status & (2|4) = 0 AND key = 'fixture'

-- fixture postgresql-98bf19f01be9cd9ce25c
SELECT 
  value 
FROM "**FixtureVariable1**"
WHERE __status & (2|4) = 0 AND key = 'fixture'

-- fixture postgresql-9a3d546e179815cfb2d4
select 
  s.__id         as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.d365_sales_id = s.d365_sales_order

-- fixture postgresql-a11d5491aec17ab8fcd0
SELECT 
  v.status       AS tf_order_status
FROM **FixtureVariable1** v
where v.sales_order_number = @d365_sales_id

-- fixture postgresql-a253719c54d27bf05c46
select 
  s.__id                   as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_shipments" s
left join "__hss_msdfo_sales_orders" t on t.d365_sales_id = s.d365_sales_order

-- fixture postgresql-b5379fed8c7005d428a0
select 
  s.__id                as __from_id,
  t.__id,
  t.sales_order_number  as __destination_id
from "__hss_msdfo_sales_orders" s
left join "__hss_msdfo_order_headers" t on t.sales_order_number = s.d365_sales_id

-- fixture postgresql-c0b009246662a6dc59ba
SELECT
  COALESCE(
    (
      SELECT to_char(
              to_timestamp(updated_at_header, 'fixture') - INTERVAL 'fixture',
              'fixture'
            )
      FROM "__hss_msdfo_invoices"
      WHERE updated_at_header IS NOT NULL AND updated_at_header <> ''
      ORDER BY updated_at_header DESC
      LIMIT 1
    ),
    (
      SELECT value
      FROM "__hss_profile_settings"
      WHERE key = 'fixture'
      LIMIT 1
    )
  ) AS last_updated_at

-- fixture postgresql-c2382e21a4294c699624
select 
  s.__id                  as __from_id,
  t.__id,
  t.packing_slip_number   as __destination_id
from "__hss_msdfo_shipments" s
left join "__hss_msdfo_tracking_infos" t on t.packing_slip_number = s.packing_slip_id

-- fixture postgresql-cd03794b27b3175c5c38
SELECT 
  value 
FROM "__hss_profile_settings"
WHERE __status & (2|4) = 0 AND key = 'fixture'

-- fixture postgresql-cd0993a36cdfeef4fb87
SELECT
  COALESCE(
    (
      SELECT to_char(
              to_timestamp(order_creation_date_time, 'fixture') - INTERVAL 'fixture',
              'fixture'
            )
      FROM "**FixtureVariable1**"
      WHERE order_creation_date_time IS NOT NULL AND order_creation_date_time <> ''
      ORDER BY order_creation_date_time DESC
      LIMIT 1
    ),
    (
      SELECT value
      FROM "**FixtureVariable2**"
      WHERE key = 'fixture'
      LIMIT 1
    )
  ) AS created_date

-- fixture postgresql-d4c32de0b35f4997e355
SELECT
  COALESCE(
    (
      SELECT to_char(
              to_timestamp(order_creation_date_time, 'fixture') - INTERVAL 'fixture',
              'fixture'
            )
      FROM "__hss_msdfo_order_headers"
      WHERE order_creation_date_time IS NOT NULL AND order_creation_date_time <> ''
      ORDER BY order_creation_date_time DESC
      LIMIT 1
    ),
    (
      SELECT value
      FROM "__hss_profile_settings"
      WHERE key = 'fixture'
      LIMIT 1
    )
  ) AS created_date

-- fixture postgresql-d4e3ab98b1490db8dc20
SELECT
  COALESCE(
    (
      SELECT to_char(
              to_timestamp(delivery_date, 'fixture') - INTERVAL 'fixture',
              'fixture'
            )
      FROM "__hss_msdfo_tracking_infos"
      WHERE delivery_date IS NOT NULL AND delivery_date <> ''
      ORDER BY delivery_date DESC
      LIMIT 1
    ),
    (
      SELECT value
      FROM "__hss_profile_settings"
      WHERE key = 'fixture'
      LIMIT 1
    )
  ) AS delivery_date

-- fixture postgresql-e40edeb52176c8058cf7
SELECT 
  value 
FROM "__hss_profile_settings" 
WHERE __status & (2|4) = 0 AND key = 'fixture'

-- fixture postgresql-e9374ffc2282c9a8c0f3
SELECT 
  v.value as destination_table
FROM __hss_profile_settings v
WHERE v.key = 'fixture'
AND v.__status & (2|4) = 0

-- fixture postgresql-ec2ecf54d91c3cf4b80d
SELECT
  COALESCE(
    (
      SELECT to_char(
        to_timestamp(updated_at_line, 'fixture') - INTERVAL 'fixture',
        'fixture'
      )
      FROM "**FixtureVariable1**"
      WHERE updated_at_line IS NOT NULL AND updated_at_line <> ''
      ORDER BY updated_at_line DESC
      LIMIT 1
    ),
    (
      SELECT value
      FROM "**FixtureVariable2**"
      WHERE key = 'fixture'
      LIMIT 1
    )
  ) AS last_updated_at

-- fixture postgresql-f047b443f3d2d4a63588
select 
  s.__id                as __from_id,
  t.__id,
  t.sales_order_number  as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sales_order_number = s.d365_sales_id

-- fixture postgresql-f4722f775e91ac103c0c
SELECT 
  v.po_number           as tf_order_number
FROM __hss_msdfo_sales_orders v
where v.d365_sales_id = @d365_sales_order

-- fixture postgresql-fcefee7124274301ceca
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "__hss_msdfo_order_headers" s
left join "__hss_msdfo_sales_orders" t on t.d365_sales_id = s.sales_order_number

