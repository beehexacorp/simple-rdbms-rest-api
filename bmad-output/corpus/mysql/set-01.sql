-- fixture mysql-57aa5c9129d7b2848742
SELECT d365_order_number FROM {{ fixture_value }} WHERE d365_order_number = @d365_order_number

