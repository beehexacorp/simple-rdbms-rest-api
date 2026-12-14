-- fixture postgresql-0c4254a7d906e025f9bb
SELECT kiotviet_product_id
FROM "**FixtureVariable1**"
WHERE misa_amis_inventory_item_code = @kiotviet_code
LIMIT 1

-- fixture postgresql-0e04ef494afdc0a6ec21
select to_char(p.modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as modified_date
from __hss_misa_amis_warehouses p
order by p.modified_date desc
limit 1;

-- fixture postgresql-181b9872a5b4ba21e4c0
SELECT kiotviet_product_id
FROM "__hss_misa_kv_product_ref"
WHERE misa_amis_inventory_item_code = @kiotviet_code
LIMIT 1

-- fixture postgresql-1c7361b22bbf04140391
SELECT 
    inventory_item_code AS misa_amis_inventory_item_code,
    inventory_item_name AS misa_amis_inventory_item_name,
    @item_id AS kiotviet_product_id,
    @item_code AS kiotviet_code,
    @item_name AS kiotviet_name
FROM "**FixtureVariable1**"
WHERE inventory_item_code = @item_code
LIMIT 1

-- fixture postgresql-428480f8fd42085eeb4b
SELECT id AS kiotviet_product_id
FROM "__hss_kv_products"
WHERE code = @kiotviet_code
LIMIT 1

-- fixture postgresql-4990d9525098c5bdf7e9
SELECT id AS kiotviet_product_id
FROM "**FixtureVariable1**"
WHERE code = @kiotviet_code
LIMIT 1

-- fixture postgresql-5c33d4c363db95994eda
SELECT 
    misa_amis_inventory_item_code,
    misa_amis_inventory_item_name,
    @item_id AS kiotviet_product_id,
    @item_code AS kiotviet_code,
    @item_name AS kiotviet_name
FROM "**FixtureVariable1**"
WHERE kiotviet_code = @item_code
LIMIT 1

-- fixture postgresql-8a26eaaad883c1c97ce0
SELECT 
    inventory_item_code AS misa_amis_inventory_item_code,
    inventory_item_name AS misa_amis_inventory_item_name,
    @item_id AS kiotviet_product_id,
    @item_code AS kiotviet_code,
    @item_name AS kiotviet_name
FROM "__hss_misa_amis_products"
WHERE inventory_item_code = @item_code
LIMIT 1

-- fixture postgresql-a2b1340bcf6c9b1b60bf
SELECT 
    misa_amis_inventory_item_code,
    misa_amis_inventory_item_name,
    @item_id AS kiotviet_product_id,
    @item_code AS kiotviet_code,
    @item_name AS kiotviet_name
FROM "__hss_misa_kv_product_ref"
WHERE kiotviet_code = @item_code
LIMIT 1

-- fixture postgresql-df154b38315324f9e94b
SELECT
    @kiotviet_product_id                  AS kiotviet_product_id,
    @kiotviet_code                        AS kiotviet_code,
    @kiotviet_name                        AS kiotviet_name,
    @misa_amis_inventory_item_id          AS misa_amis_inventory_item_id,
    @misa_amis_inventory_item_code        AS misa_amis_inventory_item_code,
    @misa_amis_inventory_item_name        AS misa_amis_inventory_item_name

