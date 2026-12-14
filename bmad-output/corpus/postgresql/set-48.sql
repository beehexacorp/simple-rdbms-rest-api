-- fixture postgresql-063e2ef26c5064b200ae
SELECT *  FROM Customer  WHERE Id = '{{ fixture_value }}'

-- fixture postgresql-090d669c5dc96264237b
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.display_name,
  CUSTOMER.primary_email_addr_address
  
FROM
  **FixtureVariable1** CUSTOMER

WHERE
  CUSTOMER.primary_phone_free_form_number IS NULL 

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-3e440a804447d59d32c4
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id AS customer_id,
  CUSTOMER.fully_qualified_name AS name,
  CUSTOMER.bill_addr_line1,
  CUSTOMER.bill_addr_line2,
  CUSTOMER.bill_addr_city,
  CUSTOMER.bill_addr_country_sub_division_code,
  CUSTOMER.bill_addr_postal_code,
  CUSTOMER.bill_addr_country

FROM
  **FixtureVariable1** CUSTOMER

WHERE
  (
    (CUSTOMER.bill_addr_line1 IS NULL AND CUSTOMER.bill_addr_line2 IS NULL)
    OR CUSTOMER.bill_addr_city IS NULL 
    OR CUSTOMER.bill_addr_country_sub_division_code IS NULL 
    OR CUSTOMER.bill_addr_postal_code IS NULL
    OR CUSTOMER.bill_addr_country IS NULL
  )
    
  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-52db20c8c74b5d0c982d
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type

FROM
  **FixtureVariable1** ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM **FixtureVariable2**)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.unit_price::NUMERIC = 0

  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-5b5f104609bb9902dc2e
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id AS customer_id,
  CUSTOMER.fully_qualified_name AS name,
  CUSTOMER.ship_addr_line1,
  CUSTOMER.ship_addr_line2,
  CUSTOMER.ship_addr_city,
  CUSTOMER.ship_addr_country_sub_division_code,
  CUSTOMER.ship_addr_postal_code,
  CUSTOMER.ship_addr_country

FROM
  **FixtureVariable1** CUSTOMER
  
WHERE
  (
    (CUSTOMER.ship_addr_line1 IS NULL AND CUSTOMER.ship_addr_line2 IS NULL)
    OR CUSTOMER.ship_addr_city IS NULL 
    OR CUSTOMER.ship_addr_country_sub_division_code IS NULL 
    OR CUSTOMER.ship_addr_postal_code IS NULL
    OR CUSTOMER.ship_addr_country IS NULL
  )
    
  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit

-- fixture postgresql-6a67eedab129c25c99ec
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name

FROM
  **FixtureVariable1** ITEM

WHERE
  ITEM.type = 'fixture'
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.qty_on_hand::NUMERIC = 0 
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-76622a68e146bda10bee
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name

FROM
  **FixtureVariable1** ITEM

WHERE
  ITEM.type = 'fixture'
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.qty_on_hand::NUMERIC < 0 
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-7e739823a3c6d2a6ec02
SELECT *  FROM Item  WHERE Id = '{{ fixture_value }}'

-- fixture postgresql-872b2a206557760f25ac
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type

FROM
  **FixtureVariable1** ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM **FixtureVariable2**)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.sku !~ 'fixture'
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-b0101e0eadadcc1e8842
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type,
  ITEM.unit_price

FROM
  **FixtureVariable1** ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM **FixtureVariable2**)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.unit_price::NUMERIC < 0

  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-ba6f9e4a119edf279fea
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.display_name,
  CUSTOMER.primary_email_addr_address
  
FROM
  **FixtureVariable1** CUSTOMER

WHERE
  CUSTOMER.primary_phone_free_form_number !~ 'fixture'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-babf3faeef4e0af21270
select to_char(metadata_last_updated_time::timestamptz - INTERVAL 'fixture', 'fixture') as metadata_last_updated_time from **FixtureVariable1** _ where _.metadata_last_updated_time is not null and _.metadata_last_updated_time != '' order by _.metadata_last_updated_time desc limit 1;

-- fixture postgresql-c0879c21cce76d6ba870
select to_char(metadata_last_updated_time::timestamptz - INTERVAL 'fixture', 'fixture') as metadata_last_updated_time
from **FixtureVariable1** _
where _.metadata_last_updated_time is not null and _.metadata_last_updated_time != ''
order by _.metadata_last_updated_time desc
limit 1;

-- fixture postgresql-c752f5230f29fbdea6f8
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.display_name

FROM
  **FixtureVariable1** CUSTOMER

WHERE
  CUSTOMER.primary_email_addr_address IS NULL

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-d7b73af329bbb1a2ae25
SELECT
  CUSTOMER.__id,
  CUSTOMER.customer_id,
  CUSTOMER.display_name

FROM
  **FixtureVariable1** CUSTOMER

WHERE
  CUSTOMER.primary_email_addr_address  !~ 'fixture'

  AND (
    CUSTOMER.__id > UUID(@__id)
    AND (CUSTOMER.__status & 2) = 0
  )

ORDER BY CUSTOMER.__id

LIMIT @__limit;

-- fixture postgresql-e6076fe3dd5c19b6af30
UPDATE **FixtureVariable1**
SET
  __status = 3,
  metadata_last_updated_time = TO_CHAR(NOW()::TIMESTAMPTZ, 'fixture')
WHERE item_id = @item_id
;

-- fixture postgresql-e72b0c0b1b3520278b20
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type

FROM
  **FixtureVariable1** ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM **FixtureVariable2**)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.unit_price IS NULL

  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-f1b35ee6c49ceeb37ddb
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name

FROM
  **FixtureVariable1** ITEM

WHERE
  ITEM.type = 'fixture'
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.qty_on_hand IS NULL 
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-f58eb0e419098be6f7ce
WITH CTE AS (
  SELECT DISTINCT ITEM.sku

  FROM **FixtureVariable1** ITEM
  
  WHERE
    ITEM.type NOT IN (SELECT item_type FROM **FixtureVariable2**)
    AND ITEM.sku IS NOT NULL
    AND (ITEM.__status & 2) = 0
    AND EXISTS (
      SELECT 1 
      FROM **FixtureVariable1** ITEM_2 
      WHERE ITEM_2.sku = ITEM.sku AND ITEM_2.__id != ITEM.__id
    ) 
)

SELECT
  ITEM.__id,
  ITEM.item_id as item_id,
  ITEM.sku as sku,
  ITEM.name as name,
  ITEM.type as type

FROM **FixtureVariable1** ITEM
  
WHERE 
  EXISTS (SELECT 1 FROM CTE WHERE CTE.sku = ITEM.sku)
  AND ITEM.__id > UUID(@__id)

ORDER BY ITEM.__id

LIMIT @__limit

-- fixture postgresql-ff852fe75fe8207f7800
SELECT
  ITEM.__id,
  ITEM.item_id,
  ITEM.sku,
  ITEM.name,
  ITEM.type

FROM
  **FixtureVariable1** ITEM

WHERE
  ITEM.type NOT IN (SELECT item_type FROM **FixtureVariable2**)
  AND ITEM.active::BOOLEAN IS TRUE
  AND ITEM.sku IS NULL
  
  AND (
    ITEM.__id > UUID(@__id)
    AND (ITEM.__status & 2) = 0
  )

ORDER BY ITEM.__id

LIMIT @__limit

