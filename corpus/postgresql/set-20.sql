-- fixture postgresql-035fa7bf502b8ed2e807
SELECT sapb1_doc_entry                          AS doc_entry,   
       sapb1_doc_num                            AS doc_num
FROM __hss_laz_sapb1_sales_order_mapping
WHERE lazada_order_id = @order_id

-- fixture postgresql-042dfdc6a97e42f35d50
select 
  from_key, 
  value, 
  to_key   
from __hsm_profile_settings  
where 
  __status & (2 | 4) = 0 
  and area = 'fixture'

-- fixture postgresql-05103db5d666c611d14c
SELECT items.item_id, items.item_sku, items.update_time AS item_update_time, items.item_status, items.has_model,
      CASE WHEN models.model_id IS NOT NULL THEN models.model_id
          ELSE '1'
      END AS model_id,
      CASE WHEN models.model_id IS NOT NULL THEN models.model_sku
          ELSE items.item_sku
      END AS effective_sku,
      models.model_sku, models.model_status
FROM __hss_shpe_product_item items
LEFT JOIN __hss_shpe_product_model models
    ON items.item_id = models.item_id
WHERE CAST(items.update_time AS INT4) > CAST(@item_update_time AS INT4)

-- fixture postgresql-081ce8869454ce3638b9
SELECT 
  LEAST(MAX(v.__created_at), MAX(v.__updated_at)) AS last_date
FROM __hss_sapb1_sales_order_header v
WHERE v.__destination_id IS NOT NULL
  AND LOWER(v.__destination_id) NOT IN ('{}', 'fixture', 'fixture')
  AND (v.__status & (2|4)) = 0

-- fixture postgresql-0c12874802b4626bc389
select p.item_update_time
from __hss_shpe_product_merged p
order by p.item_update_time desc
limit 1;

-- fixture postgresql-0c702c876f7a73c6eb21
SELECT __id FROM **FixtureVariable1** WHERE order_status = 'fixture'

-- fixture postgresql-0f50f7486c14efd25147
SELECT 
  __destination_id AS doc_entry
FROM __hss_sapb1_sales_order_mapping
WHERE __status & (2|4) = 0
  AND __destination_id IS NOT NULL
  AND LOWER(__destination_id) NOT IN ('{}', 'fixture', 'fixture')
  AND ( __created_at > @last_date::bigint OR __updated_at > @last_date::bigint )

-- fixture postgresql-115d096ba0e29eb127b4
SELECT item.order_sn                                               AS order_sn,
      item.line_index                                              AS order_line_index,
      product_mapping.sapb1_item_code                              AS item_code,
      quantity_purchased                                           AS quantity,
      sap_product.default_price                                    AS price,
      sap_product.default_price                                    AS unit_price,
      @order_line_warehouse_code                                   AS warehouse_code,
      @order_line_cogs_costing_code                                AS cogs_costing_code
FROM **FixtureVariable1** item
        LEFT JOIN **FixtureVariable2** product_mapping
            ON product_mapping.shopee_item_id = item.item_id
            AND product_mapping.shopee_model_id = item.model_id
            AND product_mapping.__status & 2 = 0
        LEFT JOIN **FixtureVariable3** sap_product
            ON product_mapping.sapb1_item_code = sap_product.item_code
            AND sap_product.__status & 2 = 0
WHERE item.order_sn = @order_sn
  AND item.__status & 2 = 0

-- fixture postgresql-13ca816dce3637161671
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
WHERE CAST(items.update_time AS INT4) > CAST(@item_update_time AS INT4)

-- fixture postgresql-14fc1f5ae53221dd8203
SELECT 
  line.item_code,
  line.quantity,
  line.price,
  line.unit_price,
  line.warehouse_code,
  line.cogs_costing_code
FROM __hss_sapb1_sales_order_mapping orders
LEFT JOIN __hss_sapb1_sales_order_line_mapping line
    ON orders.order_sn = line.order_sn
WHERE orders.__id = @__id

-- fixture postgresql-164aa91b45781b7a261d
SELECT __id
FROM **FixtureVariable1**
WHERE lazada_sku_id = @lazada_sku_id
  AND __status & 2 = 0;

-- fixture postgresql-17c0b88cb0790d67c891
select p.item_update_time
from **FixtureVariable1** p
order by p.item_update_time desc
limit 1;

-- fixture postgresql-1a74b160dc6ccd2fca08
select from_key, value, to_key   
from __hsm_profile_settings  
where 
  __status & (2 | 4) = 0 
  and area = 'fixture'

-- fixture postgresql-1f441c81c86cdff33e84
SELECT sapb1_doc_entry                          AS doc_entry,   
       sapb1_doc_num                            AS doc_num
FROM __hss_shpe_sapb1_sales_order_mapping
WHERE shopee_order_sn = @order_sn

-- fixture postgresql-1f4bff784343f00c7901
SELECT COALESCE((SELECT GREATEST(@last_pull_time::BIGINT, @unset_time::BIGINT)::TEXT FROM __hss_shpe_sales_order_header LIMIT 1),@unset_time)

-- fixture postgresql-252a408cc99297dc3ca9
SELECT __id
FROM __hss_sapb1_lazada_product_mapping
WHERE sapb1_item_code = @sapb1_item_code
  AND __status & 2 = 0;

-- fixture postgresql-33fe9fffbb072c63af7e
SELECT item.order_sn                                               AS order_sn,
      item.line_index                                              AS order_line_index,
      product_mapping.sapb1_item_code                              AS item_code,
      quantity_purchased                                           AS quantity,
      sap_product.default_price                                    AS price,
      sap_product.default_price                                    AS unit_price,
      @order_line_warehouse_code                                   AS warehouse_code,
      @order_line_cogs_costing_code                                AS cogs_costing_code
FROM __hss_shpe_order_income_item item
        LEFT JOIN __hss_sapb1_shpe_product_mapping product_mapping
            ON product_mapping.shopee_item_id = item.item_id
            AND product_mapping.shopee_model_id = item.model_id
            AND product_mapping.__status & 2 = 0
        LEFT JOIN __hss_sapb1_product sap_product
            ON product_mapping.sapb1_item_code = sap_product.item_code
            AND sap_product.__status & 2 = 0
WHERE item.order_sn = @order_sn
  AND item.__status & 2 = 0

-- fixture postgresql-34401581ec1b71c754cf
SELECT shpe_order.order_sn                                             AS order_sn,   
       {{ fixture_value }}
       income.escrow_amount                                            AS doc_total,
       (count(line.line_index) - 1)::TEXT                              AS after_line_number,
       'fixture' || shpe_order.order_sn                         AS line_text
FROM __hss_shpe_sales_order shpe_order
    LEFT JOIN __hss_shpe_sales_order_line line
      ON shpe_order.order_sn = line.order_sn
    LEFT JOIN __hss_shpe_order_income income
      ON shpe_order.order_sn = income.order_sn
WHERE shpe_order.order_sn = @order_sn
  AND shpe_order.__status & 2 = 0
GROUP BY shpe_order.order_sn, shpe_order.create_time, income.escrow_amount

-- fixture postgresql-35d22442f1dcc15c238b
SELECT __id
FROM **FixtureVariable1**
WHERE shopee_item_id = @shopee_item_id
  AND shopee_model_id = @shopee_model_id
  AND __status & 2 = 0;

-- fixture postgresql-35fe1c5d4ab7ceb61da7
SELECT lazada.item_id                  AS lazada_item_id,
      lazada.sku_id                    AS lazada_sku_id,
      lazada.seller_sku                AS lazada_seller_sku,
      sapb1.item_code                  AS sapb1_item_code
FROM __hss_laz_product_sku lazada
    INNER JOIN __hss_sapb1_product sapb1
        ON lazada.seller_sku = sapb1.item_code 
        AND sapb1.__status & 2 = 0
WHERE lazada.__id = uuid(@id) 
  AND lazada.__status & 2 = 0

-- fixture postgresql-455c2c028e90103cf548
SELECT shpe_order.order_sn                                             AS order_sn,   
       {{ fixture_value }}
       income.escrow_amount                                            AS doc_total,
       (count(line.line_index) - 1)::TEXT                              AS after_line_number,
       'fixture' || shpe_order.order_sn                         AS line_text
FROM **FixtureVariable1** shpe_order
    LEFT JOIN **FixtureVariable2** line
      ON shpe_order.order_sn = line.order_sn
    LEFT JOIN **FixtureVariable3** income
      ON shpe_order.order_sn = income.order_sn
WHERE shpe_order.order_sn = @order_sn
  AND shpe_order.__status & 2 = 0
GROUP BY shpe_order.order_sn, shpe_order.create_time, income.escrow_amount

-- fixture postgresql-4656f202dc124bc0aed7
SELECT header.__id AS id
FROM **FixtureVariable1** header
  LEFT JOIN **FixtureVariable2** product
      ON header.item_id = product.item_id
WHERE product.__status & 2 = 2
  OR product.__status IS NULL;

-- fixture postgresql-483cb717d1dff957932d
SELECT jsonb_agg(seller_sku) AS sku_group
FROM (SELECT ceil((row_number() over (ORDER BY seller_sku DESC)) / 50.0) AS group_id, seller_sku FROM **FixtureVariable1** ORDER BY sku_id) a
GROUP BY group_id

-- fixture postgresql-4b52bd2ab64b1e3a1e9f
SELECT __id
FROM __hss_sapb1_shpe_product_mapping
WHERE sapb1_item_code = @sapb1_item_code
  AND __status & 2 = 0;

-- fixture postgresql-706dbc56eb011b04d4b7
SELECT items.item_id, items.item_sku, items.update_time AS item_update_time, items.item_status, items.has_model,
      CASE WHEN models.model_id IS NOT NULL THEN models.model_id
          ELSE '1'
      END AS model_id,
      CASE WHEN models.model_id IS NOT NULL THEN models.model_sku
          ELSE items.item_sku
      END AS effective_sku,
      models.model_sku, models.model_status
FROM __hss_shpe_product_item items
LEFT JOIN __hss_shpe_product_model models
    ON items.item_id = models.item_id
WHERE items.__id = uuid(@id)

-- fixture postgresql-7087f078aec8c6e167c8
SELECT (NOT EXISTS(SELECT 1 FROM __hss_laz_sales_order_header LIMIT 1))::varchar AS is_full_pull

-- fixture postgresql-710d675830390e0af4a1
SELECT TRIM(BOTH 'fixture' FROM
    to_json(LEAST(COALESCE(p.updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz))::varchar) as updated_at
FROM __hss_laz_sales_order_header p
ORDER BY p.updated_at desc
LIMIT 1;

-- fixture postgresql-715e538ab0e397770ac0
SELECT lazada.item_id                  AS lazada_item_id,
      lazada.sku_id                    AS lazada_sku_id,
      lazada.seller_sku                AS lazada_seller_sku,
      sapb1.item_code                  AS sapb1_item_code
FROM __hss_sapb1_product sapb1
    LEFT JOIN __hss_laz_product_sku lazada
        ON lazada.seller_sku = sapb1.item_code
        AND lazada.__status & 2 = 0
WHERE sapb1.__id = uuid(@id) 
  AND sapb1.__status & 2 = 0

-- fixture postgresql-71715c84b0f814acdc48
SELECT __id FROM __hss_shpe_sales_order_header WHERE order_status = 'fixture'

-- fixture postgresql-74b1263a06f8291ab902
select from_key, value, to_key   
from **FixtureVariable1**  
where 
  __status & (2 | 4) = 0 
  and area = 'fixture'

-- fixture postgresql-75e3b4fec39cdda70233
SELECT __id
FROM **FixtureVariable1**
WHERE sapb1_item_code = @sapb1_item_code
  AND __status & 2 = 0;

-- fixture postgresql-7a07bf9c85f9fbc59bd9
SELECT @lazada_order_id                  AS lazada_order_id,
       @sapb1_doc_entry                  AS sapb1_doc_entry,
       @sapb1_doc_num                    AS sapb1_doc_num

-- fixture postgresql-8058f7dd474ccd6c50da
SELECT FLOOR(EXTRACT(EPOCH FROM NOW()) * 1000);

-- fixture postgresql-86c750ca1de9a170c414
SELECT __id FROM **FixtureVariable1** WHERE order_sn = @order_sn LIMIT 1

-- fixture postgresql-8b39be3bfe67bb5a3012
SELECT TRIM(BOTH 'fixture' FROM to_json(NOW())::varchar)

-- fixture postgresql-8f22a4ee684525394a36
SELECT sapb1_doc_entry AS sapb1_doc_entry
FROM __hss_shpe_sapb1_sales_order_mapping
WHERE shopee_order_sn = @order_sn
  AND __status & 2 = 0

-- fixture postgresql-9371f6ff1ab8b8d64baa
SELECT shopee.item_id                  AS shopee_item_id,
      shopee.model_id                  AS shopee_model_id,
      shopee.effective_sku             AS shopee_sku,
      sapb1.item_code                  AS sapb1_item_code
FROM __hss_shpe_product_merged shopee
    INNER JOIN __hss_sapb1_product sapb1
        ON shopee.effective_sku = sapb1.item_code 
        AND sapb1.__status & 2 = 0
WHERE shopee.__id = uuid(@id)
  AND shopee.__status & 2 = 0
  AND shopee.item_status != 'fixture'
  AND shopee.item_status != 'fixture';

-- fixture postgresql-93dbe8a8cb7845f06a28
SELECT hss_last_created_pull
from __hss_laz_product_sku_header
order by hss_last_created_pull desc
limit 1;

-- fixture postgresql-98447e7646e7b2d36036
SELECT __id
FROM __hss_shpe_product_header
WHERE __status & 2 != 2

-- fixture postgresql-a069286878d2e661a71a
SELECT TRIM(BOTH 'fixture' FROM
    to_json(LEAST(COALESCE(p.updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz))::varchar) as updated_at
FROM **FixtureVariable1** p
ORDER BY p.updated_at desc
LIMIT 1;

-- fixture postgresql-a1353191ce3bfd6990d6
SELECT @begin;
SELECT @end;
SELECT TO_CHAR(TO_TIMESTAMP(@begin :: BIGINT / 1000), 'fixture');
SELECT TO_CHAR(TO_TIMESTAMP(@end :: BIGINT / 1000), 'fixture');

-- fixture postgresql-a31ca152a70d4f30b1ba
SELECT hss_last_created_pull
from **FixtureVariable1**
order by hss_last_created_pull desc
limit 1;

-- fixture postgresql-a3ce3da023f3deb57905
SELECT __id
FROM __hss_sapb1_shpe_product_mapping
WHERE shopee_item_id = @shopee_item_id
  AND shopee_model_id = @shopee_model_id
  AND __status & 2 = 0;

-- fixture postgresql-a70eadad2da9bb13fbed
SELECT shopee.item_id                  AS shopee_item_id,
      shopee.model_id                    AS shopee_model_id,
      shopee.effective_sku                AS shopee_sku,
      sapb1.item_code                  AS sapb1_item_code
FROM __hss_sapb1_product sapb1
    LEFT JOIN __hss_shpe_product_merged shopee
        ON shopee.effective_sku = sapb1.item_code
        AND shopee.__status & 2 = 0
        AND shopee.item_status != 'fixture'
        AND shopee.item_status != 'fixture'
WHERE sapb1.__id = uuid(@id) 
  AND sapb1.__status & 2 = 0

-- fixture postgresql-a87d1764805e2b7c8478
SELECT @begin;
SELECT CEIL(((@begin :: BIGINT) + (@end :: BIGINT)) / 2);
SELECT TO_CHAR(TO_TIMESTAMP(@begin :: BIGINT / 1000), 'fixture');
SELECT TO_CHAR(TO_TIMESTAMP(CEIL(((@begin :: BIGINT) + (@end :: BIGINT)) / 2) / 1000), 'fixture');

-- fixture postgresql-b1f2cf74a985541fd330
SELECT @has_next_page AS has_next_page,
       @sku_group_index AS sku_group_index,
       @group_size AS group_size

-- fixture postgresql-b36c8ea8e099b20c5616
SELECT @shopee_order_sn                  AS shopee_order_sn,
       @sapb1_doc_entry                  AS sapb1_doc_entry,
       @sapb1_doc_num                    AS sapb1_doc_num

-- fixture postgresql-b42abebbb5f4c0906730
SELECT 
  line.item_code,
  line.quantity,
  line.price,
  line.unit_price,
  line.warehouse_code,
  line.cogs_costing_code
FROM **FixtureVariable1** orders
LEFT JOIN **FixtureVariable2** line
    ON orders.order_id = line.order_id
WHERE orders.__id = @__id

-- fixture postgresql-b64dbdddfc86863e8f38
SELECT 
  line.item_code,
  line.quantity,
  line.price,
  line.unit_price,
  line.warehouse_code,
  line.cogs_costing_code
FROM __hss_sapb1_sales_order_mapping orders
LEFT JOIN __hss_sapb1_sales_order_line_mapping line
    ON orders.order_id = line.order_id
WHERE orders.__id = @__id

-- fixture postgresql-bfc78fcd7c266804e508
SELECT 
  from_key, 
  value, 
  to_key   
FROM **FixtureVariable1**  
WHERE 
  __status & (2 | 4) = 0 
  AND area = 'fixture'

-- fixture postgresql-c3e8b8497da4d6d91df4
SELECT 
  line.item_code,
  line.quantity,
  line.price,
  line.unit_price,
  line.warehouse_code,
  line.cogs_costing_code
FROM **FixtureVariable1** orders
LEFT JOIN **FixtureVariable2** line
    ON orders.order_sn = line.order_sn
WHERE orders.__id = @__id

-- fixture postgresql-c988a5a629efbdd0f7b0
SELECT lazada.item_id                  AS lazada_item_id,
      lazada.sku_id                    AS lazada_sku_id,
      lazada.seller_sku                AS lazada_seller_sku,
      sapb1.item_code                  AS sapb1_item_code
FROM **FixtureVariable1** sapb1
    LEFT JOIN **FixtureVariable2** lazada
        ON lazada.seller_sku = sapb1.item_code
        AND lazada.__status & 2 = 0
WHERE sapb1.__id = uuid(@id) 
  AND sapb1.__status & 2 = 0

-- fixture postgresql-c992f877fd03e8a2d840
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
WHERE items.__id = uuid(@id)

-- fixture postgresql-caf4fc1dbf6b9aafb26e
SELECT lazada.item_id                  AS lazada_item_id,
      lazada.sku_id                    AS lazada_sku_id,
      lazada.seller_sku                AS lazada_seller_sku,
      sapb1.item_code                  AS sapb1_item_code
FROM **FixtureVariable1** lazada
    INNER JOIN **FixtureVariable2** sapb1
        ON lazada.seller_sku = sapb1.item_code 
        AND sapb1.__status & 2 = 0
WHERE lazada.__id = uuid(@id) 
  AND lazada.__status & 2 = 0

-- fixture postgresql-cb5b8544ffbaf2c03cd4
SELECT __id FROM __hss_shpe_sales_order WHERE order_sn = @order_sn LIMIT 1

-- fixture postgresql-d3a07ea34370b14a5fe2
SELECT jsonb_agg(seller_sku) AS sku_group
FROM (SELECT ceil((row_number() over (ORDER BY seller_sku DESC)) / 50.0) AS group_id, seller_sku FROM __hss_laz_product_sku_header ORDER BY sku_id) a
GROUP BY group_id

-- fixture postgresql-e123dbb2b1c1e281a021
SELECT 
  __destination_id AS doc_entry
FROM **FixtureVariable1**
WHERE __status & (2|4) = 0
  AND __destination_id IS NOT NULL
  AND LOWER(__destination_id) NOT IN ('{}', 'fixture', 'fixture')
  AND ( __created_at > @last_date::bigint OR __updated_at > @last_date::bigint )

-- fixture postgresql-e555ad0ae566770a4be2
SELECT header.__id AS id
FROM __hss_laz_product_sku_header header
  LEFT JOIN __hss_laz_product product
      ON header.item_id = product.item_id
WHERE product.__status & 2 = 2
  OR product.__status IS NULL;

-- fixture postgresql-e8f14f2cbaa6e7281d98
SELECT 
  LEAST(MAX(v.__created_at), MAX(v.__updated_at)) AS last_date
FROM **FixtureVariable1** v
WHERE v.__destination_id IS NOT NULL
  AND LOWER(v.__destination_id) NOT IN ('{}', 'fixture', 'fixture')
  AND (v.__status & (2|4)) = 0

-- fixture postgresql-e999e4fbcf7761438932
SELECT item.order_id                                               AS order_id,
      order_id || '_' || sku_id                                    AS order_line_id,  
      product_mapping.sapb1_item_code                              AS item_code,
      count(product_mapping.sapb1_item_code)                       AS quantity,
      sap_product.default_price                                    AS price,
      sap_product.default_price                                    AS unit_price,
      @order_line_warehouse_code                                   AS warehouse_code,
      @order_line_cogs_costing_code                                AS cogs_costing_code
FROM __hss_laz_sales_order_item item
        LEFT JOIN __hss_sapb1_lazada_product_mapping product_mapping
            ON product_mapping.lazada_sku_id = item.sku_id
        LEFT JOIN __hss_sapb1_product sap_product
            ON sap_product.item_code = product_mapping.sapb1_item_code
            AND sap_product.__status & 2 = 0
WHERE item.order_id = @order_id
  AND item.__status & 2 = 0
GROUP BY item.order_id,
        product_mapping.sapb1_item_code,
        sap_product.default_price,
        item.sku_id

-- fixture postgresql-ea6ea4edeeee7e70cf43
SELECT __id
FROM **FixtureVariable1**
WHERE __status & 2 != 2

-- fixture postgresql-ea71447edfc11b51c67e
SELECT COALESCE((SELECT GREATEST(@last_pull_time::BIGINT, @unset_time::BIGINT)::TEXT FROM **FixtureVariable1** LIMIT 1),@unset_time)

-- fixture postgresql-eebc15a4581d8dd85e3b
SELECT (NOT EXISTS(SELECT 1 FROM **FixtureVariable1** LIMIT 1))::varchar AS is_full_pull

-- fixture postgresql-f0a4a35289705a1888ac
SELECT shopee.item_id                  AS shopee_item_id,
      shopee.model_id                    AS shopee_model_id,
      shopee.effective_sku                AS shopee_sku,
      sapb1.item_code                  AS sapb1_item_code
FROM **FixtureVariable1** sapb1
    LEFT JOIN **FixtureVariable2** shopee
        ON shopee.effective_sku = sapb1.item_code
        AND shopee.__status & 2 = 0
        AND shopee.item_status != 'fixture'
        AND shopee.item_status != 'fixture'
WHERE sapb1.__id = uuid(@id) 
  AND sapb1.__status & 2 = 0

-- fixture postgresql-f41cf723588f007612a3
SELECT shopee.item_id                  AS shopee_item_id,
      shopee.model_id                  AS shopee_model_id,
      shopee.effective_sku             AS shopee_sku,
      sapb1.item_code                  AS sapb1_item_code
FROM **FixtureVariable1** shopee
    INNER JOIN **FixtureVariable2** sapb1
        ON shopee.effective_sku = sapb1.item_code 
        AND sapb1.__status & 2 = 0
WHERE shopee.__id = uuid(@id)
  AND shopee.__status & 2 = 0
  AND shopee.item_status != 'fixture'
  AND shopee.item_status != 'fixture';

-- fixture postgresql-f9c00831a7f1f53a922b
SELECT __id
FROM __hss_sapb1_lazada_product_mapping
WHERE lazada_sku_id = @lazada_sku_id
  AND __status & 2 = 0;

-- fixture postgresql-faccd2dfbda3a0ed8687
SELECT item.order_id                                               AS order_id,
      order_id || '_' || sku_id                                    AS order_line_id,  
      product_mapping.sapb1_item_code                              AS item_code,
      count(product_mapping.sapb1_item_code)                       AS quantity,
      sap_product.default_price                                    AS price,
      sap_product.default_price                                    AS unit_price,
      @order_line_warehouse_code                                   AS warehouse_code,
      @order_line_cogs_costing_code                                AS cogs_costing_code
FROM **FixtureVariable1** item
        LEFT JOIN **FixtureVariable2** product_mapping
            ON product_mapping.lazada_sku_id = item.sku_id
        LEFT JOIN **FixtureVariable3** sap_product
            ON sap_product.item_code = product_mapping.sapb1_item_code
            AND sap_product.__status & 2 = 0
WHERE item.order_id = @order_id
  AND item.__status & 2 = 0
GROUP BY item.order_id,
        product_mapping.sapb1_item_code,
        sap_product.default_price,
        item.sku_id

