-- fixture postgresql-60c23d96663c9b3251a2
SELECT __ID
FROM **FixtureVariable1**
WHERE __status & 2 = 0;

-- fixture postgresql-75a78b2470d02b3c6239
SELECT items.item_id, 
      items.item_sku, 
      items.update_time AS item_update_time, 
      items.item_status, 
      items.has_model,
      CASE WHEN models.model_id IS NOT NULL THEN models.model_id
          ELSE '1'
      END AS model_id,
      CASE WHEN models.model_id IS NOT NULL THEN models.model_sku
          ELSE items.item_sku
      END AS effective_sku,
      models.model_sku, models.model_status
FROM **FixtureVariable1** items
LEFT JOIN **FixtureVariable2** models
    ON items.item_id = models.item_id
WHERE items.__id = uuid(@id)

-- fixture postgresql-8edfbfee77b0e4b45c2a
SELECT items.item_id, items.item_sku, items.update_time AS item_update_time, items.item_status, items.has_model,
      CASE WHEN models.model_id IS NOT NULL THEN models.model_id
          ELSE '1'
      END AS model_id,
      CASE WHEN models.model_id IS NOT NULL THEN models.model_sku
          ELSE items.item_sku
      END AS effective_sku,
      models.model_sku, models.model_status
FROM **FixtureVariable1** items
LEFT JOIN **FixtureVariable2** models
    ON items.item_id = models.item_id
WHERE CAST(items.update_time AS INT4) > CAST({{ fixture_value }} AS INT4)

-- fixture postgresql-d4e420ab4e39951425a5
SELECT so.order_sn,
      @order_status AS order_status,
      so_package.package_number,
      @updated_at AS updated_at
FROM **FixtureVariable1** so
    INNER JOIN **FixtureVariable2** so_package 
        ON so.order_sn = so_package.order_sn
WHERE so.order_sn = @order_sn

-- fixture postgresql-e60a838444642a59abd2
SELECT __id
FROM **FixtureVariable1**WHERE __status & 2 != 2 AND item_id = @item_id;
SELECT __id
FROM **FixtureVariable2** WHERE __status & 2 != 2 AND item_id = @item_id;
SELECT __id
FROM **FixtureVariable3** WHERE __status & 2 != 2 AND item_id = @item_id;
SELECT __id
FROM **FixtureVariable4** WHERE __status & 2 != 2 AND item_id = @item_id;
SELECT __id
FROM **FixtureVariable5** WHERE __status & 2 != 2 AND item_id = @item_id;
SELECT __id
FROM **FixtureVariable6** WHERE __status & 2 != 2 AND item_id = @item_id;
SELECT __id
FROM **FixtureVariable7** WHERE __status & 2 != 2 AND item_id = @item_id;
SELECT __id
FROM **FixtureVariable8** WHERE __status & 2 != 2 AND item_id = @item_id;

