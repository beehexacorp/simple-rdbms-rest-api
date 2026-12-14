-- fixture postgresql-0d30d782ef6391a5d326
select to_char(max(to_timestamp(updated_at, 'fixture')) - interval 'fixture', 'fixture') as updated_at
from "__hss_netsuite_items"
where updated_at is not null and updated_at <> '';

-- fixture postgresql-1b47d2ff0ef0d5bfc5b5
select to_char(max(to_timestamp(updated_at, 'fixture')) - interval 'fixture', 'fixture') as updated_at
from "__hss_netsuite_inventory"
where updated_at is not null and updated_at <> '';

-- fixture postgresql-3d0faf4c529336484bf5
select to_char(max(to_timestamp(updated_at, 'fixture')) - interval 'fixture', 'fixture') as updated_at
from "__hss_netsuite_customers"
where updated_at is not null and updated_at <> '';

-- fixture postgresql-3f50b3198b799c0c60d4
select to_char(max(to_timestamp(updated_at, 'fixture')) - interval 'fixture', 'fixture') as updated_at
from "__hss_netsuite_sales_order_lines"
where updated_at is not null and updated_at <> '';

-- fixture postgresql-ac4bbc6228996f161281
select to_char(max(to_timestamp(updated_at, 'fixture')) - interval 'fixture', 'fixture') as updated_at
from "__hss_netsuite_item_fulfillments"
where updated_at is not null and updated_at <> '';

-- fixture postgresql-c225683048c3e9feac64
select to_char(max(to_timestamp(updated_at, 'fixture')) - interval 'fixture', 'fixture') as updated_at
from "__hss_netsuite_sales_orders"
where updated_at is not null and updated_at <> '';

-- fixture postgresql-e9ca6b745d32c1ea965a
select to_char(max(to_timestamp(updated_at, 'fixture')) - interval 'fixture', 'fixture') as updated_at
from "__hss_netsuite_item_prices"
where updated_at is not null and updated_at <> '';

-- fixture postgresql-f7685ba4a2a5f0d5d239
select to_char(max(to_timestamp(updated_at, 'fixture')) - interval 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**"
where updated_at is not null and updated_at <> '';

