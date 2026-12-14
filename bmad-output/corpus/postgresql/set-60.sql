-- fixture postgresql-128c0b27bb400f92529e
SELECT to_char (transaction_date ::timestamp at time zone 'fixture', 'fixture') 
FROM **FixtureVariable1**
ORDER BY to_char (transaction_date ::timestamp at time zone 'fixture', 'fixture') DESC  
LIMIT 1

-- fixture postgresql-6e90fd8bce0b98db19d6
WITH tmp AS (SELECT trace.*
  FROM **FixtureVariable1** trace
    INNER JOIN (SELECT fulfillment_package_id, MAX(status_update_time) AS status_update_time
      FROM **FixtureVariable1**
      WHERE order_id = @order_id
      GROUP BY fulfillment_package_id) latest_status_time
    ON trace.fulfillment_package_id = latest_status_time.fulfillment_package_id 
    AND trace.status_update_time = latest_status_time.status_update_time
    WHERE order_id = @order_id)
SELECT COALESCE ((json_object_agg(fulfillment_package_id, status)),'{}') FROM tmp

-- fixture postgresql-c4122cfadda3304004a9
SELECT jsonb_agg(seller_sku) AS sku_group
FROM (
  SELECT ceil((row_number() over ()) / 50.0) AS group_id, seller_sku 
  FROM **FixtureVariable1** ORDER BY sku_id
) a
GROUP BY group_id

