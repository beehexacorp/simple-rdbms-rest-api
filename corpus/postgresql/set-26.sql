-- fixture postgresql-01208f0f51c95ac1a631
SELECT
  CASE
    WHEN NULLIF(f.created_at, '') IS NOT NULL
      AND (
        (
          NULLIF(f.paid_covered_at, '') IS NOT NULL
          AND NULLIF(f.fulfilled_date, '') IS NOT NULL
          AND NULLIF(f.created_at, '')::timestamptz > NULLIF(f.paid_covered_at, '')::timestamptz
          AND NULLIF(f.created_at, '')::timestamptz > NULLIF(f.fulfilled_date, '')::timestamptz
        )
        OR (
          NULLIF(f.paid_covered_at, '') IS NULL
          AND NULLIF(f.fulfilled_date, '') IS NOT NULL
          AND NULLIF(f.created_at, '')::timestamptz > NULLIF(f.fulfilled_date, '')::timestamptz
        )
        OR (
          NULLIF(f.fulfilled_date, '') IS NULL
          AND NULLIF(f.paid_covered_at, '') IS NOT NULL
          AND NULLIF(f.created_at, '')::timestamptz > NULLIF(f.paid_covered_at, '')::timestamptz
        )
      )
      THEN FORMAT(f.created_at, 'fixture')
    WHEN LOWER(COALESCE(rule.payment_gateway_group, '')) = 'fixture'
      THEN FORMAT(f.paid_covered_at, 'fixture')
    ELSE FORMAT(f.fulfilled_date, 'fixture')
  END AS voucher_date
FROM **FixtureVariable1** f
LEFT JOIN **FixtureVariable2** rule
  ON LOWER(TRIM(COALESCE(rule.payment_gateway, ''))) = LOWER(TRIM(COALESCE(f.gateway, '')))
WHERE f.__id = @__id

-- fixture postgresql-01434db21b1199e2df07
SELECT 
  f.__id as __from_id,
  i.__id,
  p.__id as __destination_id
FROM __hss_spf_sales_order_fulfillment_orders f
LEFT JOIN __hss_spf_sales_order_fulfillment_order_items i 
  ON f.fulfillment_order_id = i.fulfillment_order_id 
LEFT JOIN __hss_misa_amis_products p 
  ON i.line_item_sku = p.inventory_item_code

-- fixture postgresql-021cd1595f3aedef13eb
select 
  s.__id as __from_id,
  t.__id,
  t.value as __destination_id
from "__hss_spf_bundle_variants" s
left join "__hss_spf_product_translations" t on t.product_id = s.product_id
where lower(t.key) = 'fixture'

-- fixture postgresql-04510cfd9d438a9347a7
SELECT
    inv.__id,
    inv.__destination_id,
    inv.refid,
    inv.created_date,
    cfg.cut_off_index,
    cfg.cut_off_time,
    cfg.is_auto_publish_inv
FROM "**FixtureVariable1**" inv
CROSS JOIN LATERAL (
    SELECT cut_off_index, cut_off_time, is_auto_publish_inv
    FROM "**FixtureVariable2**"
    WHERE cut_off_time::time <= (inv.created_date::timestamptz AT TIME ZONE 'fixture')::time
    ORDER BY cut_off_time DESC
    LIMIT 1
) cfg
WHERE inv.__id = @__id
  AND cfg.is_auto_publish_inv = 'fixture'

-- fixture postgresql-048592314210d044eff0
SELECT 
  gen_random_uuid() as ref_detail_id,
  i.fulfillment_line_item_quantity::numeric          as fulfill_quantity,
  i.fulfillment_line_item_original_total::numeric    as fulfill_original_total,
  i.fulfillment_line_item_discounted_total::numeric  as fulfill_discounted_total,
  f.line_item_discounted_unit_price_after_all_discounts_set::numeric  as discounted_unit_price,
  i.reverse_quantity::numeric,
  p.inventory_item_id,
  p.inventory_item_code,
  p.sale_description,
  p.unit_id,
  p.unit_name,
  li.list_item_id,
  li.list_item_code,
  li.list_item_name,
  e.expense_item_id,
  e.expense_item_code,
  e.expense_item_name
FROM  __hss_spf_fulfillment_order_returns r
LEFT JOIN __hss_spf_sales_order_return_items i 
  ON r.return_id = i.return_id 
INNER JOIN __hss_spf_sales_order_fulfillment_order_items f 
	ON r.fulfillment_order_id = f.fulfillment_order_id 
    AND i.fulfillment_line_item_sku = f.line_item_sku 
LEFT JOIN __hss_misa_amis_products p 
  ON i.fulfillment_line_item_sku = p.inventory_item_code 
LEFT JOIN __hss_misa_amis_list_items li 
	ON li.list_item_code = 
    CASE WHEN i.fulfillment_line_item_sku LIKE 'fixture' 
    THEN 'fixture' 
    ELSE 'fixture' 
  END 
LEFT JOIN __hss_misa_amis_expense_items e
  on e.expense_item_code = 
    case when i.fulfillment_line_item_sku like 'fixture' 
    then 'fixture' else 'fixture' 
  end 
WHERE r.__id = @__id

-- fixture postgresql-059f683fbd1ad5f26b47
SELECT 
  Max(case when v.key = 'fixture' then v.value end) as category_code,
  Max(case when v.key = 'fixture' then v.value end) as category_name,
  Max(case when v.key = 'fixture' then v.value end) as category_misa_code
FROM __hss__profile_settings v
where v.area = 'fixture' AND v.__status & 2 = 0

-- fixture postgresql-062358e0aab9dffeae07
SELECT
  u.unit_id as default_unit_id,
  COALESCE(u.unit_name, ps.value) AS default_unit_name
FROM **FixtureVariable1** ps
LEFT JOIN **FixtureVariable2** u
    ON (u.__status & 2) = 0
    AND UPPER(TRIM(u.unit_name)) = UPPER(TRIM(ps.value))
WHERE (ps.__status & 2) = 0
  AND UPPER(ps.area) = 'fixture'
  AND UPPER(ps.key) = 'fixture'
LIMIT 1

-- fixture postgresql-06e6d9a9af580fb07bd0
SELECT
  r.__id AS __from_id,
  fo.__id,
  fo.__destination_id
FROM "__hss_spf_sales_order_transactions" r
LEFT JOIN "__hss_spf_sales_order_fulfillment_orders" fo
  ON fo.order_id = r.order_id
  AND fo.created_at::timestamptz < r.created_at::timestamptz

-- fixture postgresql-0d47933f5e660f47b7e8
SELECT EXISTS (
  SELECT 1
  FROM __hss_spf_sales_order_fulfillment_order_items foi
  JOIN __hss_shopify_return_exchange_line_items ex
    ON ex.order_id = f.order_id
   AND (
        ex.line_item_id = foi.line_item_id
        OR (
          COALESCE(ex.line_item_sku, '') = COALESCE(foi.line_item_sku, '')
          AND COALESCE(ex.exchange_line_item_quantity::numeric, 0)
            <= COALESCE(foi.line_item_total_quantity::numeric, 0)
          AND NULLIF(ex.return_created_at, '') IS NOT NULL
          AND NULLIF(f.created_at, '') IS NOT NULL
          AND NULLIF(ex.return_created_at, '')::timestamptz
            <= NULLIF(f.created_at, '')::timestamptz
        )
      )
  WHERE foi.fulfillment_order_id = f.fulfillment_order_id
) AS is_exchange
FROM __hss_spf_sales_order_fulfillment_orders f
WHERE f.__id = @__id

-- fixture postgresql-142a8793f08a80e74dfe
SELECT
  s.__id AS __from_id,
  s.__id,
  CASE
    WHEN s.fulfillment_order_index::numeric = 1
        THEN s.fulfillment_order_id
    ELSE p.__destination_id
  END AS __destination_id,
  p.fulfillment_order_id,
  p.fulfillment_order_index
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable1**" p
  ON p.order_id = s.order_id
  AND p.fulfillment_order_index::numeric < s.fulfillment_order_index::numeric

-- fixture postgresql-153a99967b128df5405b
SELECT 
   m.key as account_name,
  m.value as account_number
FROM **FixtureVariable1** m
WHERE (m.__status & 2) = 0 
      and UPPER(m.area) = 'fixture'

-- fixture postgresql-195fddc6b36996e9abfb
SELECT 
  CASE 
    WHEN o.shipping_address_country IS NOT NULL
      AND o.shipping_address_country != 'fixture' THEN 'fixture'
    ELSE 'fixture'
  END AS is_international_order
FROM "**FixtureVariable1**" o
WHERE o.order_id = @order_id

-- fixture postgresql-19d22639f21eedaeacdd
select to_char(p.updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spf_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-1a3e91f54ffeaa8f63bb
select 
  f.fulfillment_order_id,
  case when s.total_shipping is not null and i.line_item_total_quantity::numeric > 0
  	then s.total_shipping::numeric/SUM(i.line_item_total_quantity::numeric)
  else 0 end as unit_shipping_price
from __hss_spf_sales_order_fulfillment_orders f
left join __hss_spf_sales_order_fulfillment_order_items i on f.fulfillment_order_id = i.fulfillment_order_id 
left join __hss_spf_sales_orders s on s.order_id = f.order_id
where i.line_item_total_quantity::numeric > 0 and f.__id = @__id
group by s.total_shipping, i.line_item_total_quantity, f.fulfillment_order_id

-- fixture postgresql-1c5bfe50bce0cd44e5e0
SELECT 
    f.__id AS __from_id,
    f.__id,
    e.account_object_id AS __destination_id
  FROM **FixtureVariable1** f
  LEFT JOIN **FixtureVariable2** s
    ON f.order_id = s.order_id
  LEFT JOIN **FixtureVariable3** c 
    ON f.order_id = c.order_id
  LEFT JOIN **FixtureVariable4** e
    ON e.account_object_code = 
    case when LOWER(c.email) = 'fixture' or LOWER(c.email) = 'fixture'
      then '1' 
      else s.staff_id
    end

-- fixture postgresql-1d235286bef93b57c29a
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS updated_at
FROM __hss_misa_amis_invoice_headers p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-1d745451f9ce141c05a3
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misamis_fe_sales_order_headers p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-1d88cc89d74977c6146e
SELECT
  CASE
    WHEN b.shopify_customer_tax_id IS NOT NULL THEN b.misa_amis_organization_unit_code
    ELSE NULL
  END AS b2b_organization_unit_code
FROM **FixtureVariable1** fo
LEFT JOIN **FixtureVariable2** soc
  ON soc.order_id = fo.order_id
  AND (soc.__status & 2) = 0
LEFT JOIN **FixtureVariable3** b
  ON UPPER(TRIM(b.shopify_customer_tax_id)) = UPPER(TRIM(soc.vat_tax_id))
  AND (b.__status & 2) = 0
WHERE fo.__id = @__id

-- fixture postgresql-1ef6c0ca49133603f95d
SELECT 
  trim(
    replace(
      CASE
        WHEN t.value IS NOT NULL
          THEN t.value || ' - ' || v.title
        ELSE
          v.display_name
      END,
      'fixture',
      ''
    )
  ) AS vietnamese_product_title
FROM __hss_spf_product_variants v
LEFT JOIN __hss_spf_product_translations t
  ON v.product_id = t.product_id
  AND t.key = 'fixture'
where v.__id = @__id

-- fixture postgresql-221d12075decebed09d7
SELECT 
  CASE
    WHEN COALESCE(SUM(i.fulfillment_line_item_discounted_total::numeric), 0)
       = COALESCE(SUM(f.line_item_discounted_unit_price_after_all_discounts_set::numeric), 0)
    THEN 0
    ELSE 1
  END AS discount_type
FROM  **FixtureVariable1** r
LEFT JOIN **FixtureVariable2** i 
  ON r.return_id = i.return_id 
INNER JOIN **FixtureVariable3** f 
	ON r.fulfillment_order_id = f.fulfillment_order_id 
  AND i.fulfillment_line_item_sku = f.line_item_sku 
where r.__id = @__id

-- fixture postgresql-23071ae85cbcee0a4d48
SELECT
  cfg.default_stock_code AS default_stock_code,
  w.stock_id AS default_stock_id,
  w.stock_name AS default_stock_name
FROM __hss_misa_amis_warehouses w
CROSS JOIN (
  SELECT MAX(NULLIF(TRIM(value), '')) AS default_stock_code
  FROM __hss__profile_settings
  WHERE (__status & 2) = 0
    AND UPPER(area) = 'fixture'
    AND UPPER(key) = 'fixture'
) cfg
WHERE (w.__status & 2) = 0
  AND UPPER(TRIM(w.stock_code)) = UPPER(TRIM(cfg.default_stock_code))
LIMIT 1

-- fixture postgresql-2591be72a125c37869a7
SELECT 
  v.value AS inventory_item_type
FROM __hss__profile_settings v
where v.key = 'fixture' and v.area = 'fixture' and (v.__status & 2) = 0

-- fixture postgresql-26c0dd663c8e7cccd51f
SELECT
  u.unit_id as metafield_unit_id,
  COALESCE(u.unit_name, m.misa_amis_unit_name) AS metafield_unit_name
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** vm
  ON vm.variant_id = v.variant_id
  AND (vm.__status & 2) = 0
  AND LOWER(vm.key) = 'fixture'
LEFT JOIN **FixtureVariable3** pm
  ON pm.product_id = v.product_id
  AND (pm.__status & 2) = 0
  AND LOWER(pm.key) = 'fixture'
LEFT JOIN **FixtureVariable4** m
  ON UPPER(TRIM(m.shopify_unit_name)) = UPPER(TRIM(
      COALESCE(NULLIF(TRIM(vm.value), ''), NULLIF(TRIM(pm.value), ''))
  ))
  AND (m.__status & 2) = 0
LEFT JOIN **FixtureVariable5** u
  ON UPPER(TRIM(u.unit_name)) = UPPER(TRIM(m.misa_amis_unit_name))
  AND (u.__status & 2) = 0
WHERE v.__id = @__id

-- fixture postgresql-270f3e1522e1ba63fc0f
select w.misa_amis_organization_code
from **FixtureVariable1** f
left join **FixtureVariable2** o on f.order_id = o.order_id  
left join **FixtureVariable3** w on o.location_id = w.shopify_location_id 
where f.__id = @__id

-- fixture postgresql-277848ac0332b97748b8
SELECT 
  e.account_object_id AS employee_id,
  e.account_object_code As employee_code,
  e.account_object_name AS employee_name
FROM **FixtureVariable1** f
LEFT JOIN **FixtureVariable2** s
  ON f.order_id = s.order_id
LEFT JOIN **FixtureVariable3** c
  ON s.order_id = c.order_id
LEFT JOIN **FixtureVariable4** e
  ON e.account_object_code = 
  case when LOWER(c.email) = 'fixture' or LOWER(c.email) = 'fixture'
    then '1' 
    else s.staff_id
  end
where f.__id = @__id

-- fixture postgresql-292aad009f4d3e514815
select 
  s.__id as __from_id,
  t.__id,
  t.value as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.product_id = s.product_id
where lower(t.key) = 'fixture'

-- fixture postgresql-3510386715f8a2c2b112
select w.misa_amis_organization_code
from __hss_spf_sales_order_fulfillment_orders f
left join __hss_spf_sales_orders o on f.order_id = o.order_id  
left join __hss_warehouse_mappings w on o.location_id = w.shopify_location_id 
where f.__id = @__id

-- fixture postgresql-354bfda507e8a0f9a198
SELECT TO_CHAR((LEAST(COALESCE(updated_at::timestamptz, '2000-01-01'::timestamptz), @last_pull_time::timestamptz)), 'fixture') AS updated_at
from __hss_shp_sales_order_header o
order by o.updated_at desc
limit 1;

-- fixture postgresql-35a2dfb6ea2c876db457
SELECT
  COALESCE(NULLIF(t.transaction_id, ''), t.__id::text) AS payment_transaction_id,
  NULLIF(t.processed_at, '')::timestamptz AS processed_at,
  CASE
    -- fixture
    WHEN UPPER(COALESCE(t.status, '')) = 'fixture' 
        AND UPPER(COALESCE(t.kind, '')) IN ('fixture', 'fixture')
      THEN COALESCE(NULLIF(t.amount, '')::numeric, 0)

    -- fixture
    WHEN UPPER(COALESCE(t.status, '')) = 'fixture' 
        AND UPPER(COALESCE(t.kind, '')) = 'fixture'
      THEN -COALESCE(NULLIF(t.amount, '')::numeric, 0)
    
    ELSE 0
  END AS net_amount
FROM "__hss_spf_sales_order_transactions" t
WHERE t.order_id = @order_id
  AND NULLIF(t.processed_at, '') IS NOT NULL
ORDER BY 
  processed_at ASC, 
  payment_transaction_id ASC;

-- fixture postgresql-3602574c39bd84e4e274
SELECT
  CASE
    WHEN b.shopify_customer_tax_id IS NOT NULL THEN b.misa_amis_organization_unit_code
    ELSE NULL
  END AS b2b_organization_unit_code
FROM __hss_spf_fulfillment_order_returns r
LEFT JOIN __hss_shopify_sales_order_vat soc
  ON soc.order_id = r.order_id
  AND (soc.__status & 2) = 0
LEFT JOIN __hss_spf_misa_amis_b2b_customers b
  ON UPPER(TRIM(b.shopify_customer_tax_id)) = UPPER(TRIM(soc.vat_tax_id))
  AND (b.__status & 2) = 0
WHERE r.__id = @__id

-- fixture postgresql-376d4181d56f8b1f8a19
SELECT account_object_id 
FROM "**FixtureVariable1**" 
WHERE account_object_code = @account_object_code AND (__status & 2) = 0
LIMIT 1

-- fixture postgresql-393f798efc7972e64c09
SELECT
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.refid           ELSE fo_inv.refid           END AS adjust_inv_refid,
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.inv_date        ELSE fo_inv.inv_date        END AS adjust_inv_date,
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.inv_no          ELSE fo_inv.inv_no          END AS adjust_inv_no,
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.inv_series      ELSE fo_inv.inv_series      END AS adjust_inv_series,
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.inv_template_no ELSE fo_inv.inv_template_no END AS adjust_inv_template_no
FROM **FixtureVariable1** r
-- fixture
-- fixture
-- fixture
LEFT JOIN **FixtureVariable2** m
  ON UPPER(m.key) = 'fixture'
  AND (m.__status & 2) = 0
LEFT JOIN **FixtureVariable3** setting_inv
  ON setting_inv.inv_no = NULLIF(m.value, '')
-- fixture
LEFT JOIN **FixtureVariable4** fo_return
  ON fo_return.fulfillment_order_return_name = r.refno_finance
LEFT JOIN **FixtureVariable3** fo_inv
  ON fo_inv.refno_finance = fo_return.misa_amis_sales_voucher_number
WHERE r.__id = @__id

-- fixture postgresql-3cf3de4875e6365f43ec
SELECT 
  warehouse.amis_warehouse_id,
  @last_pull_time                 AS last_pull_time
FROM "__hss__warehouse_puller_configs" warehouse
WHERE (warehouse.__status & 2) != 2

-- fixture postgresql-3eff006e1d00fc3cb647
SELECT b.__id as __from_id,
  b.__id as __id,
  p.__id as __destination_id
FROM **FixtureVariable1** b
INNER JOIN **FixtureVariable2** c on b.variant_id = c.variant_id
LEFT JOIN **FixtureVariable3** p on c.variant_component_sku = p.inventory_item_code

-- fixture postgresql-40f09bacd3ba9367ca45
SELECT 
  return_header.created_at, return_header.closed_at 
FROM  **FixtureVariable1** fulfill_return
left join **FixtureVariable2** return_header on fulfill_return.return_id = return_header.return_id 
where fulfill_return.__id = @__id

-- fixture postgresql-4407eb5dda1f8f5528d1
SELECT
  b.bank_account_id,
  b.bank_name,
  b.bank_account_number,
  b.bank_id AS bank_code
FROM  __hss__profile_settings ps
LEFT JOIN __hss_misa_amis_bank_accounts b
  ON (b.__status & 2) = 0
 AND TRIM(COALESCE(b.bank_account_number, '')) = TRIM(COALESCE(ps.value, ''))
WHERE (ps.__status & 2) = 0
 AND UPPER(ps.area) = 'fixture'
 AND UPPER(ps.key) = 'fixture'
 LIMIT 1

-- fixture postgresql-44243254fae5913f95fc
select s.source_name 
from **FixtureVariable1** f
left join **FixtureVariable2** s on f.order_id = s.order_id 
where f.__id = @__id

-- fixture postgresql-46d0a09ffa8934080430
select 
  return.return_id, 
  return.return_name, 
  return.order_id, 
  return.order_name,
  fulfill_item.fulfillment_id, 
  fo.fulfillment_order_id, 
  fo.fulfillment_order_index,
  return.status as return_status,
  ref.misa_amis_sales_voucher_number,
  case 
    when ref.misa_amis_sales_voucher_index::numeric = 1 then return.return_name
    else 
    (return.return_name || 'fixture' || ref.misa_amis_sales_voucher_index) 
  end as fulfillment_order_return_name
from __hss_spf_sales_order_return_headers return
left join __hss_spf_sales_order_return_items item on return.return_id = item.return_id 
left join __hss_spf_sales_order_fulfillment_items fulfill_item on item.fulfillment_line_item_id = fulfill_item.line_item_id 
left join __hss_spf_sales_order_fulfillments fulfill on fulfill_item.fulfillment_id = fulfill.fulfillment_id 
left join __hss_spf_sales_order_fulfillment_orders fo on position(fulfill.fulfillment_id  in fo.fulfillment_ids ) > 0
left join __hss_sales_order_reference ref on fo.fulfillment_order_id = ref.shopify_fulfillment_order_id 
where return.return_id = @return_id

-- fixture postgresql-48c404c912c3ae583c3c
-- fixture
-- fixture
WITH payment_transaction_base AS (
  SELECT
    t.order_id,
    COALESCE(NULLIF(t.transaction_id, ''), t.__id::text) AS payment_transaction_id,
    NULLIF(t.processed_at, '')::timestamptz AS processed_at,
    t.gateway,
    CASE
      -- fixture
      WHEN UPPER(COALESCE(t.status, '')) = 'fixture'
      AND UPPER(COALESCE(t.kind, '')) IN ('fixture', 'fixture')
        THEN COALESCE(NULLIF(t.amount, '')::numeric, 0)
      -- fixture
      WHEN UPPER(COALESCE(t.status, '')) = 'fixture'
      AND UPPER(COALESCE(t.kind, '')) = 'fixture'
        THEN -COALESCE(NULLIF(t.amount, '')::numeric, 0)
      ELSE 0
    END AS net_amount
  FROM "**FixtureVariable1**" t
  WHERE t.order_id = @order_id
    AND NULLIF(t.processed_at, '') IS NOT NULL
)
SELECT
  CASE
    WHEN COALESCE(NULLIF(@fulfillment_cum_amount, '')::numeric, 0) = 0
      THEN NULLIF(@fo_created_at, '')::timestamptz
    ELSE (
      SELECT processed_at
      FROM payment_transaction_base
      -- fixture
      WHERE net_amount > 0
      ORDER BY processed_at DESC, payment_transaction_id DESC
      LIMIT 1
    )
  END AS paid_covered_at,
  CASE
    WHEN COALESCE(NULLIF(@fulfillment_cum_amount, '')::numeric, 0) = 0
      THEN NULL
    ELSE (
      SELECT gateway
      FROM payment_transaction_base
      WHERE net_amount > 0
      ORDER BY processed_at DESC, payment_transaction_id DESC
      LIMIT 1
    )
  END AS gateway;

-- fixture postgresql-49c71ede1a9e14437f1f
select s.source_name 
from __hss_spf_sales_order_fulfillment_orders f
left join __hss_spf_sales_orders s on f.order_id = s.order_id 
where f.__id = @__id

-- fixture postgresql-4a8fca8b3f03a1f68222
WITH fo AS (
  SELECT *,
    CASE
      WHEN NULLIF(paid_covered_at, '') IS NULL
          AND NULLIF(fulfilled_date, '') IS NOT NULL
      THEN 'fixture'
      ELSE COALESCE(gateway, '')
    END AS normalized_gateway
  FROM "**FixtureVariable1**"
  WHERE __id = @__id
),
fo_qty AS (
  SELECT
    i.fulfillment_order_id,
    COALESCE(SUM(COALESCE(i.line_item_total_quantity::numeric, 0)), 0)
      AS total_quantity
  FROM "**FixtureVariable2**" i
  GROUP BY i.fulfillment_order_id
),
first_fo AS (
  SELECT
    CASE
      WHEN NULLIF(fx.paid_covered_at, '') IS NULL
          AND NULLIF(fx.fulfilled_date, '') IS NOT NULL
      THEN 'fixture'
      ELSE COALESCE(fx.gateway, '')
    END AS first_effective_gateway
  FROM "**FixtureVariable1**" fx
  JOIN fo ON fx.order_id = fo.order_id
  LEFT JOIN fo_qty fq
    ON fq.fulfillment_order_id = fx.fulfillment_order_id
  WHERE COALESCE(fq.total_quantity, 0) > 0
  ORDER BY
    COALESCE(NULLIF(fx.fulfillment_order_index, '')::int, 100000),
    NULLIF(fx.created_at, '')::timestamptz
  LIMIT 1
)
SELECT
  ma_c.account_object_id as misa_amis_customer_id,
  ma_c.account_object_code AS misa_amis_customer_code,
  ma_c.account_object_name AS misa_amis_customer_name,
  cm.misa_amis_customer_name AS default_customer_name,
  COALESCE(first_fo.first_effective_gateway, fo.gateway)
    AS effective_gateway
FROM fo
LEFT JOIN first_fo ON TRUE
LEFT JOIN "**FixtureVariable3**" so
    ON so.order_id = fo.order_id
LEFT JOIN LATERAL (
  SELECT
      m.misa_amis_customer_code,
      m.misa_amis_customer_name
  FROM "**FixtureVariable4**" m
  WHERE (m.__status & 2) = 0
    AND (
      m.shopify_order_source = 'fixture'
      OR LOWER(TRIM(m.shopify_order_source))
        = LOWER(TRIM(fo.order_source))
    )
    AND (
      m.shopify_payment_gateway = 'fixture'
      OR LOWER(TRIM(m.shopify_payment_gateway))
        = LOWER(TRIM(COALESCE(first_fo.first_effective_gateway, fo.normalized_gateway)))
    )
    AND (
      m.shopify_customer_email = 'fixture'
      OR LOWER(TRIM(m.shopify_customer_email))
        = LOWER(TRIM(so.email))
    )
  ORDER BY m.priority
  LIMIT 1
) cm ON TRUE
LEFT JOIN "**FixtureVariable5**" ma_c
  ON LOWER(TRIM(ma_c.account_object_code))
    = LOWER(TRIM(cm.misa_amis_customer_code))

-- fixture postgresql-4bdfe27c7ea8c3940a89
SELECT
  b.bank_account_id,
  b.bank_name,
  b.bank_account_number,
  b.bank_id AS bank_code
FROM  **FixtureVariable1** ps
LEFT JOIN **FixtureVariable2** b
  ON (b.__status & 2) = 0
 AND TRIM(COALESCE(b.bank_account_number, '')) = TRIM(COALESCE(ps.value, ''))
WHERE (ps.__status & 2) = 0
 AND UPPER(ps.area) = 'fixture'
 AND UPPER(ps.key) = 'fixture'
 LIMIT 1

-- fixture postgresql-4e9f1175f77a96cc6b8b
SELECT
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(key) = 'fixture'
    THEN NULLIF(value, '') END),
    'fixture') AS namespace,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    THEN NULLIF(key, '') END),
    'fixture') AS metaobject_type,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(note) = 'fixture'
    THEN key END),
    'fixture') AS tracking_number_field,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(note) = 'fixture'
    THEN key END),
    'fixture') AS delivery_status_field,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(note) = 'fixture'
    THEN key END),
    'fixture') AS delivery_updated_at_field,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(note) = 'fixture'
    THEN key END),
    'fixture') AS delivery_carrier_field
FROM "__hss_profile_settings"
WHERE (__status & 2) = 0;

-- fixture postgresql-508a4c6bb2c21c0724d7
WITH fo AS (
  SELECT *,
    CASE
      WHEN NULLIF(paid_covered_at, '') IS NULL
          AND NULLIF(fulfilled_date, '') IS NOT NULL
      THEN 'fixture'
      ELSE COALESCE(gateway, '')
    END AS normalized_gateway
  FROM "__hss_spf_sales_order_fulfillment_orders"
  WHERE __id = @__id
),
fo_qty AS (
  SELECT
    i.fulfillment_order_id,
    COALESCE(SUM(COALESCE(i.line_item_total_quantity::numeric, 0)), 0)
      AS total_quantity
  FROM "__hss_spf_sales_order_fulfillment_order_items" i
  GROUP BY i.fulfillment_order_id
),
first_fo AS (
  SELECT
    CASE
      WHEN NULLIF(fx.paid_covered_at, '') IS NULL
          AND NULLIF(fx.fulfilled_date, '') IS NOT NULL
      THEN 'fixture'
      ELSE COALESCE(fx.gateway, '')
    END AS first_effective_gateway
  FROM "__hss_spf_sales_order_fulfillment_orders" fx
  JOIN fo ON fx.order_id = fo.order_id
  LEFT JOIN fo_qty fq
    ON fq.fulfillment_order_id = fx.fulfillment_order_id
  WHERE COALESCE(fq.total_quantity, 0) > 0
  ORDER BY
    COALESCE(NULLIF(fx.fulfillment_order_index, '')::int, 100000),
    NULLIF(fx.created_at, '')::timestamptz
  LIMIT 1
)
SELECT
  ma_c.account_object_id as misa_amis_customer_id,
  ma_c.account_object_code AS misa_amis_customer_code,
  ma_c.account_object_name AS misa_amis_customer_name,
  cm.misa_amis_customer_name AS default_customer_name,
  COALESCE(first_fo.first_effective_gateway, fo.gateway)
    AS effective_gateway
FROM fo
LEFT JOIN first_fo ON TRUE
LEFT JOIN "__hss_spf_sales_orders" so
    ON so.order_id = fo.order_id
LEFT JOIN LATERAL (
  SELECT
      m.misa_amis_customer_code,
      m.misa_amis_customer_name
  FROM "__hss_customer_mapping" m
  WHERE (m.__status & 2) = 0
    AND (
      m.shopify_order_source = 'fixture'
      OR LOWER(TRIM(m.shopify_order_source))
        = LOWER(TRIM(fo.order_source))
    )
    AND (
      m.shopify_payment_gateway = 'fixture'
      OR LOWER(TRIM(m.shopify_payment_gateway))
        = LOWER(TRIM(COALESCE(first_fo.first_effective_gateway, fo.normalized_gateway)))
    )
    AND (
      m.shopify_customer_email = 'fixture'
      OR LOWER(TRIM(m.shopify_customer_email))
        = LOWER(TRIM(so.email))
    )
  ORDER BY m.priority
  LIMIT 1
) cm ON TRUE
LEFT JOIN "__hss_misa_amis_customers" ma_c
  ON LOWER(TRIM(ma_c.account_object_code))
    = LOWER(TRIM(cm.misa_amis_customer_code))

-- fixture postgresql-50b7891ffbec80026968
SELECT 
  m.key as account_name,
  m.value as account_number
FROM  **FixtureVariable1** m 
WHERE (m.__status & 2) = 0 and UPPER(m.area) = 'fixture'

-- fixture postgresql-5199958fc8bd6031b133
SELECT 
  e.account_object_id AS employee_id,
  e.account_object_code As employee_code,
  e.account_object_name AS employee_name
FROM **FixtureVariable1** r
LEFT JOIN **FixtureVariable2** f
  ON r.fulfillment_order_id = f.fulfillment_order_id
LEFT JOIN **FixtureVariable3** s
  ON r.order_id = s.order_id
LEFT JOIN **FixtureVariable4** c 
  ON r.order_id = c.order_id
LEFT JOIN **FixtureVariable5** e
  ON e.account_object_code = 
  case when LOWER(c.email) = 'fixture' or LOWER(c.email) = 'fixture'
    then '1' 
    else s.staff_id
  end
where r.__id = @__id

-- fixture postgresql-55e7a56749b1ebc82235
SELECT 
  v.value as misa_amis_api_prefix
FROM __hss__profile_settings v
where v.key = 'fixture' and v.area = 'fixture' and (v.__status & 2) = 0

-- fixture postgresql-567e56fc34b9da203e2e
SELECT 
  e.expense_item_id,
  e.expense_item_code,
  e.expense_item_name
FROM __hss__profile_settings v
LEFT JOIN __hss_misa_amis_expense_items e on v.value = e.expense_item_code
where v.__status & 2 = 0 and v.area = 'fixture' and v.key = 'fixture'

-- fixture postgresql-56fe26f5dce780577bd0
select COALESCE(MAX(misa_amis_sales_voucher_index::numeric), 0) + 1 AS sa_voucher_index
from "__hss_sales_order_reference"
where shopify_sales_order_id = @order_id

-- fixture postgresql-57488355f0bba5ef0b6e
SELECT 
  gen_random_uuid() as ref_detail_id,
  i.fulfillment_line_item_quantity::numeric          as fulfill_quantity,
  i.fulfillment_line_item_original_total::numeric    as fulfill_original_total,
  i.fulfillment_line_item_discounted_total::numeric  as fulfill_discounted_total,
  f.line_item_discounted_unit_price_after_all_discounts_set::numeric  as discounted_unit_price,
  i.reverse_quantity::numeric,
  p.inventory_item_id,
  p.inventory_item_code,
  p.sale_description,
  p.unit_id,
  p.unit_name,
  li.list_item_id,
  li.list_item_code,
  li.list_item_name,
  e.expense_item_id,
  e.expense_item_code,
  e.expense_item_name
FROM  **FixtureVariable1** r
LEFT JOIN **FixtureVariable2** i 
  ON r.return_id = i.return_id 
INNER JOIN **FixtureVariable3** f 
	ON r.fulfillment_order_id = f.fulfillment_order_id 
    AND i.fulfillment_line_item_sku = f.line_item_sku 
LEFT JOIN **FixtureVariable4** p 
  ON i.fulfillment_line_item_sku = p.inventory_item_code 
LEFT JOIN **FixtureVariable5** li 
	ON li.list_item_code = 
    CASE WHEN i.fulfillment_line_item_sku LIKE 'fixture' 
    THEN 'fixture' 
    ELSE 'fixture' 
  END 
LEFT JOIN **FixtureVariable6** e
  on e.expense_item_code = 
    case when i.fulfillment_line_item_sku like 'fixture' 
    then 'fixture' else 'fixture' 
  end 
WHERE r.__id = @__id

-- fixture postgresql-5766ddd11ef3d5f7c5e7
select 
  f.fulfillment_order_id,
  case when s.total_shipping is not null and i.line_item_total_quantity::numeric > 0
  	then s.total_shipping::numeric/SUM(i.line_item_total_quantity::numeric)
  else 0 end as unit_shipping_price
from **FixtureVariable1** f
left join **FixtureVariable2** i on f.fulfillment_order_id = i.fulfillment_order_id 
left join **FixtureVariable3** s on s.order_id = f.order_id
where i.line_item_total_quantity::numeric > 0 and f.__id = @__id
group by s.total_shipping, i.line_item_total_quantity, f.fulfillment_order_id

-- fixture postgresql-5788f039105fd7ff858b
SELECT 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
FROM "__hss_spf_sales_order_fulfillment_orders" s
LEFT JOIN "__hss_spf_fulfillment_order_sync_eligible" t 
  ON t.fulfillment_order_id = s.fulfillment_order_id
WHERE LOWER(t.is_eligible_for_sync) = 'fixture'

-- fixture postgresql-5815796b4c7bc5873706
SELECT
  CASE
    WHEN b.shopify_customer_tax_id IS NOT NULL THEN b.misa_amis_organization_unit_code
    ELSE NULL
  END AS b2b_organization_unit_code
FROM __hss_spf_sales_order_fulfillment_orders fo
LEFT JOIN __hss_shopify_sales_order_vat soc
  ON soc.order_id = fo.order_id
  AND (soc.__status & 2) = 0
LEFT JOIN __hss_spf_misa_amis_b2b_customers b
  ON UPPER(TRIM(b.shopify_customer_tax_id)) = UPPER(TRIM(soc.vat_tax_id))
  AND (b.__status & 2) = 0
WHERE fo.__id = @__id

-- fixture postgresql-586246656db82a99759a
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misa_amis_warehouses p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-59713e6e442c12e9c3fc
SELECT 
  m.value as misa_amis_stock_code,
  w.stock_id as misa_amis_stock_id,
  w.stock_name as misa_amis_stock_name
FROM  **FixtureVariable1** m
LEFT JOIN **FixtureVariable2** w
  ON UPPER(w.stock_code) = UPPER(m.value) 
WHERE (m.__status & 2) = 0 
  and UPPER(m.area) = 'fixture' 
  and UPPER(m.key) = 'fixture'

-- fixture postgresql-59d03f477dad88fd71ab
select
  t.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "__hss_shp_sales_order_fulfillment_tracking" t
left join "__hss_profile_settings" s
  on UPPER(s.area) = 'fixture'
 and UPPER(TRIM(s.value)) = UPPER(TRIM(t.tracking_company))
 and (s.__status & 2) = 0

-- fixture postgresql-5bbb80c7949192867970
SELECT 
  v.__id as eligible_fulfillment_order_id
FROM __hss_spf_fulfillment_order_sync_eligible v
where v.fulfillment_order_id = @fulfillment_order_id

-- fixture postgresql-5bc3b47aeaff86d80016
SELECT
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.refid           ELSE fo_inv.refid           END AS adjust_inv_refid,
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.inv_date        ELSE fo_inv.inv_date        END AS adjust_inv_date,
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.inv_no          ELSE fo_inv.inv_no          END AS adjust_inv_no,
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.inv_series      ELSE fo_inv.inv_series      END AS adjust_inv_series,
  CASE WHEN setting_inv.__id IS NOT NULL THEN setting_inv.inv_template_no ELSE fo_inv.inv_template_no END AS adjust_inv_template_no
FROM __hss_misa_amis_sales_returns r
-- fixture
-- fixture
-- fixture
LEFT JOIN __hss__profile_settings m
  ON UPPER(m.key) = 'fixture'
  AND (m.__status & 2) = 0
LEFT JOIN __hss_misa_amis_invoices setting_inv
  ON setting_inv.inv_no = NULLIF(m.value, '')
-- fixture
LEFT JOIN __hss_spf_fulfillment_order_returns fo_return
  ON fo_return.fulfillment_order_return_name = r.refno_finance
LEFT JOIN __hss_misa_amis_invoices fo_inv
  ON fo_inv.refno_finance = fo_return.misa_amis_sales_voucher_number
WHERE r.__id = @__id

-- fixture postgresql-5e18f33dc039e0629b53
select w.misa_amis_organization_code
from __hss_spf_fulfillment_order_returns f
left join __hss_spf_sales_orders o on f.order_id = o.order_id  
left join __hss_warehouse_mappings w on o.location_id = w.shopify_location_id 
where f.__id = @__id

-- fixture postgresql-5e68d9e33ca5911938ac
SELECT __id
FROM __hss_shp_sales_order_fulfillment_tracking
WHERE __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_sales_order_fulfillment
WHERE __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-6105bf84ef160454954f
SELECT r.__id as __from_id,
    COALESCE(setting_inv.__id, fo_inv.__id) as __id,
    COALESCE(setting_inv.inv_no, fo_inv.inv_no) as __destination_id
  FROM  **FixtureVariable1** r
  -- fixture
  -- fixture
  -- fixture
  LEFT JOIN **FixtureVariable2** m 
    ON UPPER(m.key) = 'fixture'
    AND (m.__status & 2) = 0
  LEFT JOIN **FixtureVariable3** setting_inv
    ON setting_inv.inv_no = NULLIF(m.value, '')
  -- fixture
  LEFT JOIN **FixtureVariable4** fo_return
    ON fo_return.fulfillment_order_return_name = r.refno_finance
  LEFT JOIN **FixtureVariable3** fo_inv
    ON fo_inv.refno_finance = fo_return.misa_amis_sales_voucher_number
  WHERE COALESCE(setting_inv.inv_no, fo_inv.inv_no) IS NOT NULL

-- fixture postgresql-616e02f4518ef95d157c
SELECT
        e.created_at AS fulfilled_date
FROM **FixtureVariable1** h
LEFT JOIN **FixtureVariable2** f
  ON h.order_id = f.order_id
  and position(f.fulfillment_id in h.fulfillment_ids) > 0 
LEFT JOIN **FixtureVariable3** e
  ON f.fulfillment_id = e.fulfillment_id 
  AND LOWER(e.status) = 'fixture'
WHERE h.__id = @__id

-- fixture postgresql-62f67ca4dc9591f0e5d2
SELECT 
  m.value::numeric as default_tax_rate
FROM  **FixtureVariable1** m 
WHERE (m.__status & 2) = 0 and UPPER(m.key) = 'fixture'

-- fixture postgresql-6575e2e89c1e73e01540
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misa_amis_customers p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-6623f5ec6df3335bc5b2
select 
  gen_random_uuid() as ref_detail_id,
  i.line_item_id,
  i.line_item_sku,
  i.line_item_total_quantity::numeric as line_item_total_quantity,
  i.line_item_quantity::numeric as line_item_quantity,
  i.line_item_original_unit_price_set::numeric as original_unit_price,
  i.line_item_discounted_unit_price_set::numeric as discounted_unit_price,
  i.line_item_discounted_unit_price_after_all_discounts_set::numeric as all_discounted_unit_price,
  p.inventory_item_id,
  p.inventory_item_code,
  p.sale_description,
  p.unit_id,
  p.unit_name,
  li.list_item_id,
  li.list_item_code,
  li.list_item_name,
  e.expense_item_id,
  e.expense_item_code,
  e.expense_item_name,
  SUM(
    CASE 
        WHEN d.discount_application_target_selection = 'fixture' THEN d.discount_allocated_present_money_amount::numeric
        ELSE 0
    END
    ) AS total_order_discount
from __hss_spf_sales_order_fulfillment_orders f
left join __hss_spf_sales_order_fulfillment_order_items i 
  on f.fulfillment_order_id = i.fulfillment_order_id 
left join __hss_spf_fulfillment_order_item_discounts d 
	on i.line_item_id = d.line_item_id 
left join __hss_misa_amis_products p 
  on i.line_item_sku = p.inventory_item_code 
left join __hss_misa_amis_list_items li 
	on li.list_item_code = 
    case when i.line_item_sku like 'fixture' 
    then 'fixture' else 'fixture' 
  end 
LEFT JOIN __hss_misa_amis_expense_items e
  on e.expense_item_code = 
    case when i.line_item_sku like 'fixture' 
    then 'fixture' else 'fixture' 
  end 
where i.line_item_total_quantity::numeric > 0 and f.__id = @__id
group by i.line_item_id, i.line_item_sku, i.line_item_total_quantity, i.line_item_quantity, i.line_item_original_unit_price_set,
	i.line_item_discounted_unit_price_after_all_discounts_set,p.inventory_item_id,i.line_item_discounted_unit_price_set,
  p.inventory_item_code,
  p.sale_description,
  p.unit_id,
  p.unit_name,
  li.list_item_id,
  li.list_item_code,
  li.list_item_name,
  e.expense_item_id,
  e.expense_item_code,
  e.expense_item_name

-- fixture postgresql-66d1f3473bc0c248e99c
select p.inventory_item_code, p.inventory_item_id, p.inventory_item_name, p.unit_id, p.unit_name, c.variant_component_quantity
from __hss_spf_bundle_variants b
left join __hss_spf_bundle_variant_components c on b.variant_id = c.variant_id
left join __hss_misa_amis_products p on c.variant_component_sku = p.inventory_item_code
where b.__id = @__id::uuid and c.product_updated_at = b.product_updated_at

-- fixture postgresql-6733252c2b342e6b3933
SELECT to_char(modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misa_amis_products
WHERE modified_date IS NOT NULL
ORDER BY modified_date DESC
LIMIT 1;

-- fixture postgresql-6a1c811af1f7ac2a1fac
-- fixture
-- fixture
WITH payment_transaction_base AS (
  SELECT
    t.order_id,
    COALESCE(NULLIF(t.transaction_id, ''), t.__id::text) AS payment_transaction_id,
    NULLIF(t.processed_at, '')::timestamptz AS processed_at,
    t.gateway,
    CASE
      -- fixture
      WHEN UPPER(COALESCE(t.status, '')) = 'fixture'
      AND UPPER(COALESCE(t.kind, '')) IN ('fixture', 'fixture')
        THEN COALESCE(NULLIF(t.amount, '')::numeric, 0)
      -- fixture
      WHEN UPPER(COALESCE(t.status, '')) = 'fixture'
      AND UPPER(COALESCE(t.kind, '')) = 'fixture'
        THEN -COALESCE(NULLIF(t.amount, '')::numeric, 0)
      ELSE 0
    END AS net_amount
  FROM "__hss_spf_sales_order_transactions" t
  WHERE t.order_id = @order_id
    AND NULLIF(t.processed_at, '') IS NOT NULL
)
SELECT
  CASE
    WHEN COALESCE(NULLIF(@fulfillment_cum_amount, '')::numeric, 0) = 0
      THEN NULLIF(@fo_created_at, '')::timestamptz
    ELSE (
      SELECT processed_at
      FROM payment_transaction_base
      -- fixture
      WHERE net_amount > 0
      ORDER BY processed_at DESC, payment_transaction_id DESC
      LIMIT 1
    )
  END AS paid_covered_at,
  CASE
    WHEN COALESCE(NULLIF(@fulfillment_cum_amount, '')::numeric, 0) = 0
      THEN NULL
    ELSE (
      SELECT gateway
      FROM payment_transaction_base
      WHERE net_amount > 0
      ORDER BY processed_at DESC, payment_transaction_id DESC
      LIMIT 1
    )
  END AS gateway;

-- fixture postgresql-6a54f86266096941966e
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misaamis_fe_sales_voucher_headers p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-6efdf8e1848c50577d83
SELECT
  t.gateway AS first_paid_gateway
FROM "**FixtureVariable1**" t
WHERE t.order_id = @order_id
  -- fixture
  AND UPPER(COALESCE(t.status, '')) = 'fixture'
  AND UPPER(COALESCE(t.kind, '')) IN ('fixture', 'fixture')
  AND NULLIF(t.processed_at, '') IS NOT NULL
-- fixture
ORDER BY
  NULLIF(t.processed_at, '')::timestamptz ASC,
  COALESCE(NULLIF(t.transaction_id, ''), t.__id::text) ASC
LIMIT 1;

-- fixture postgresql-6f5a86e2d9614b38199c
SELECT 
  Max(case when v.key = 'fixture' then v.value end) as category_code,
  Max(case when v.key = 'fixture' then v.value end) as category_name,
  Max(case when v.key = 'fixture' then v.value end) as category_misa_code
FROM **FixtureVariable1** v
where v.area = 'fixture' AND v.__status & 2 = 0

-- fixture postgresql-6fa8b8007cc651796060
SELECT 
  m.key as account_name,
  m.value as account_number
FROM  __hss__profile_settings m 
WHERE (m.__status & 2) = 0 and UPPER(m.area) = 'fixture'

-- fixture postgresql-70329fc89d322e4fb7b1
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS modified_date
FROM __hss_misa_amis_bank_accounts p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-70ab0fa7690661efeba1
SELECT
  CASE
    WHEN NULLIF(f.created_at, '') IS NOT NULL
      AND (
        (
          NULLIF(f.paid_covered_at, '') IS NOT NULL
          AND NULLIF(f.fulfilled_date, '') IS NOT NULL
          AND NULLIF(f.created_at, '')::timestamptz > NULLIF(f.paid_covered_at, '')::timestamptz
          AND NULLIF(f.created_at, '')::timestamptz > NULLIF(f.fulfilled_date, '')::timestamptz
        )
        OR (
          NULLIF(f.paid_covered_at, '') IS NULL
          AND NULLIF(f.fulfilled_date, '') IS NOT NULL
          AND NULLIF(f.created_at, '')::timestamptz > NULLIF(f.fulfilled_date, '')::timestamptz
        )
        OR (
          NULLIF(f.fulfilled_date, '') IS NULL
          AND NULLIF(f.paid_covered_at, '') IS NOT NULL
          AND NULLIF(f.created_at, '')::timestamptz > NULLIF(f.paid_covered_at, '')::timestamptz
        )
      )
      THEN FORMAT(f.created_at, 'fixture')
    WHEN LOWER(COALESCE(rule.payment_gateway_group, '')) = 'fixture'
      THEN FORMAT(f.paid_covered_at, 'fixture')
    ELSE FORMAT(f.fulfilled_date, 'fixture')
  END AS voucher_date
FROM __hss_spf_sales_order_fulfillment_orders f
LEFT JOIN __hss__payment_gateway_sync_rules rule
  ON LOWER(TRIM(COALESCE(rule.payment_gateway, ''))) = LOWER(TRIM(COALESCE(f.gateway, '')))
WHERE f.__id = @__id

-- fixture postgresql-729df3aec53568e66925
SELECT
  f.__id AS __from_id,
  f.__id,
  CASE
    WHEN LOWER(COALESCE(rule.payment_gateway_group, '')) = 'fixture'
    THEN NULLIF(f.paid_covered_at, '')
    ELSE NULLIF(f.fulfilled_date, '')
  END AS __destination_id
FROM "**FixtureVariable1**" f
LEFT JOIN "**FixtureVariable2**" rule
  ON LOWER(TRIM(COALESCE(rule.payment_gateway, ''))) = LOWER(TRIM(COALESCE(f.gateway, '')))

-- fixture postgresql-72cf67009c59e1231c8d
SELECT
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    THEN NULLIF(key, '') END),
    'fixture') AS metaobject_key,
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    THEN NULLIF(value, '') END),
    'fixture') AS metaobject_name
FROM "__hss_profile_settings"
WHERE (__status & 2) = 0;
SELECT 'fixture' AS has_next_page;

-- fixture postgresql-72e1e274aa18d6660c79
SELECT b.__id as __from_id,
  b.__id as __id,
  p.__id as __destination_id
FROM __hss_spf_bundle_variants b
INNER JOIN __hss_spf_bundle_variant_components c on b.variant_id = c.variant_id
LEFT JOIN __hss_misa_amis_products p on c.variant_component_sku = p.inventory_item_code

-- fixture postgresql-749d30eb34a0577b3754
SELECT 
  v.value as misa_amis_api_prefix
FROM **FixtureVariable1** v
where v.key = 'fixture' and v.area = 'fixture' and (v.__status & 2) = 0

-- fixture postgresql-74e3be39d601e1eb8fbe
SELECT EXISTS (
  SELECT 1
  FROM **FixtureVariable1** foi
  JOIN **FixtureVariable2** ex
    ON ex.order_id = f.order_id
   AND (
        ex.line_item_id = foi.line_item_id
        OR (
          COALESCE(ex.line_item_sku, '') = COALESCE(foi.line_item_sku, '')
          AND COALESCE(ex.exchange_line_item_quantity::numeric, 0)
            <= COALESCE(foi.line_item_total_quantity::numeric, 0)
          AND NULLIF(ex.return_created_at, '') IS NOT NULL
          AND NULLIF(f.created_at, '') IS NOT NULL
          AND NULLIF(ex.return_created_at, '')::timestamptz
            <= NULLIF(f.created_at, '')::timestamptz
        )
      )
  WHERE foi.fulfillment_order_id = f.fulfillment_order_id
) AS is_exchange
FROM **FixtureVariable3** f
WHERE f.__id = @__id

-- fixture postgresql-74f58b670a05398fc174
WITH fo AS (
  SELECT
    f.__id,
    f.order_id,
    f.order_source,
    f.customer_last_name,
    CASE
      WHEN NULLIF(f.paid_covered_at, '') IS NULL
          AND NULLIF(f.fulfilled_date, '') IS NOT NULL
        THEN 'fixture'
      ELSE COALESCE(f.gateway, '')
    END AS normalized_gateway
  FROM "**FixtureVariable1**" f
)
SELECT
  fo.__id AS __from_id,
  fo.__id,
  CASE WHEN l.vat_tax_id IS NOT NULL
    THEN l.__destination_id
  ELSE customer_by_gateway.account_object_code END AS __destination_id
FROM fo
LEFT JOIN "**FixtureVariable2**" so
      ON so.order_id = fo.order_id
LEFT JOIN **FixtureVariable3** l
  ON l.order_id = fo.order_id
LEFT JOIN LATERAL (
  SELECT c.account_object_code
  FROM "**FixtureVariable4**" cm
  INNER JOIN "**FixtureVariable5**" c
    ON LOWER(TRIM(COALESCE(c.account_object_code, ''))) =
      LOWER(TRIM(COALESCE(cm.misa_amis_customer_code, '')))
  WHERE (cm.__status & 2) = 0
    AND (
        cm.shopify_order_source = 'fixture'
        OR LOWER(TRIM(cm.shopify_order_source)) =
          LOWER(TRIM(fo.order_source))
      )
      AND (
        cm.shopify_payment_gateway = 'fixture'
        OR LOWER(TRIM(cm.shopify_payment_gateway)) =
          LOWER(TRIM(fo.normalized_gateway))
      )
      AND (
        cm.shopify_customer_email = 'fixture'
        OR LOWER(TRIM(cm.shopify_customer_email)) =
          LOWER(TRIM(so.email))
      )
  ORDER BY cm.priority
  LIMIT 1
) customer_by_gateway ON TRUE

-- fixture postgresql-7553185cbfa0db72e2b8
SELECT
  r.__id AS __from_id,
  fo.__id,
  fo.__destination_id
FROM "**FixtureVariable1**" r
LEFT JOIN "**FixtureVariable2**" fo
  ON fo.order_id = r.order_id
  AND fo.created_at::timestamptz < r.created_at::timestamptz

-- fixture postgresql-75b1f3e8254334a77b80
SELECT
  s.__id AS __from_id,
  s.__id,
  CASE
    WHEN s.fulfillment_order_index::numeric = 1
        THEN s.fulfillment_order_id
    ELSE p.__destination_id
  END AS __destination_id,
  p.fulfillment_order_id,
  p.fulfillment_order_index
FROM "__hss_spf_sales_order_fulfillment_orders" s
LEFT JOIN "__hss_spf_sales_order_fulfillment_orders" p
  ON p.order_id = s.order_id
  AND p.fulfillment_order_index::numeric < s.fulfillment_order_index::numeric

-- fixture postgresql-76eb90e1ac8c8517d6b1
WITH target_fo AS (
  SELECT
    fo.fulfillment_order_id
  FROM "__hss_spf_fulfillment_order_headers" fo
  WHERE fo.order_id = @order_id
    -- fixture
    -- fixture
    AND (
      (
        COALESCE(NULLIF(fo.created_at, '')::timestamptz, NULLIF(fo.fulfill_at, '')::timestamptz),
        COALESCE(NULLIF(fo.fulfillment_order_index, '')::int, 0)
      ) <= (
        @fo_created_at::timestamptz,
        COALESCE(NULLIF(@fo_idx, '')::int, 0)
      )
    )
)
SELECT
  -- fixture
  COALESCE(
    SUM(
      COALESCE(NULLIF(foi.line_item_discounted_unit_price_after_all_discounts_set, '')::numeric, 0)
      * COALESCE(NULLIF(foi.line_item_total_quantity, '')::numeric, 0)
    ),
    0
  ) AS fulfillment_cum_amount
FROM target_fo fo
LEFT JOIN "__hss_spf_sales_order_fulfillment_order_items" foi
  ON foi.fulfillment_order_id = fo.fulfillment_order_id
 AND COALESCE(NULLIF(foi.line_item_total_quantity, '')::numeric, 0) > 0;

-- fixture postgresql-77b99d232a9dd759a219
SELECT
  cfg.default_stock_code AS default_stock_code,
  w.stock_id AS default_stock_id,
  w.stock_name AS default_stock_name
FROM **FixtureVariable1** w
CROSS JOIN (
  SELECT MAX(NULLIF(TRIM(value), '')) AS default_stock_code
  FROM **FixtureVariable2**
  WHERE (__status & 2) = 0
    AND UPPER(area) = 'fixture'
    AND UPPER(key) = 'fixture'
) cfg
WHERE (w.__status & 2) = 0
  AND UPPER(TRIM(w.stock_code)) = UPPER(TRIM(cfg.default_stock_code))
LIMIT 1

-- fixture postgresql-7d4b62e2e41073e5330e
SELECT 
  v.value AS vendor
FROM **FixtureVariable1** v
where v.key = 'fixture' AND v.__status & 2 = 0

-- fixture postgresql-7eaed3fc6866e38fda22
SELECT __id
FROM **FixtureVariable1** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable2** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable3** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM **FixtureVariable4** 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-7ee3da6fd03cfa77e479
select 
  CONCAT(c.last_name, ' ', c.first_name) AS customer_full_name,
  CONCAT(c.default_address_first_name, ' ', c.default_address_last_name) AS customer_full_address_name,
  v.vat_company_address AS company_full_address
from __hss_spf_sales_order_fulfillment_orders f
left join __hss_spf_sales_order_customers c on c.order_id = f.order_id 
left join "__hss_shopify_sales_order_vat" v on v.order_id = f.order_id
where f.__id = @__id

-- fixture postgresql-7f54b219b6938cffbc72
select 
  CONCAT(c.last_name, ' ', c.first_name) AS customer_full_name,
  CONCAT(c.default_address_first_name, ' ', c.default_address_last_name) AS customer_full_address_name,
  v.vat_company_address AS company_full_address
from **FixtureVariable1** f
left join **FixtureVariable2** c on c.order_id = f.order_id 
left join "**FixtureVariable3**" v on v.order_id = f.order_id
where f.__id = @__id

-- fixture postgresql-83244794239f75e0c9bb
SELECT 
  return_header.created_at, return_header.closed_at 
FROM  __hss_spf_fulfillment_order_returns fulfill_return
left join __hss_spf_sales_order_return_headers return_header on fulfill_return.return_id = return_header.return_id 
where fulfill_return.__id = @__id

-- fixture postgresql-834d28befd1d2861da59
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS updated_at
FROM __hss_misa_amis_sales_return_headers p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-8418cbc3d3afbbc7353d
WITH fo AS (
  SELECT
    f.__id,
    f.order_id,
    f.order_source,
    f.customer_last_name,
    CASE
      WHEN NULLIF(f.paid_covered_at, '') IS NULL
          AND NULLIF(f.fulfilled_date, '') IS NOT NULL
        THEN 'fixture'
      ELSE COALESCE(f.gateway, '')
    END AS normalized_gateway
  FROM "__hss_spf_sales_order_fulfillment_orders" f
)
SELECT
  fo.__id AS __from_id,
  fo.__id,
  CASE WHEN l.vat_tax_id IS NOT NULL
    THEN l.__destination_id
  ELSE customer_by_gateway.account_object_code END AS __destination_id
FROM fo
LEFT JOIN "__hss_spf_sales_orders" so
      ON so.order_id = fo.order_id
LEFT JOIN __hss_shopify_sales_order_vat l
  ON l.order_id = fo.order_id
LEFT JOIN LATERAL (
  SELECT c.account_object_code
  FROM "__hss_customer_mapping" cm
  INNER JOIN "__hss_misa_amis_customers" c
    ON LOWER(TRIM(COALESCE(c.account_object_code, ''))) =
      LOWER(TRIM(COALESCE(cm.misa_amis_customer_code, '')))
  WHERE (cm.__status & 2) = 0
    AND (
        cm.shopify_order_source = 'fixture'
        OR LOWER(TRIM(cm.shopify_order_source)) =
          LOWER(TRIM(fo.order_source))
      )
      AND (
        cm.shopify_payment_gateway = 'fixture'
        OR LOWER(TRIM(cm.shopify_payment_gateway)) =
          LOWER(TRIM(fo.normalized_gateway))
      )
      AND (
        cm.shopify_customer_email = 'fixture'
        OR LOWER(TRIM(cm.shopify_customer_email)) =
          LOWER(TRIM(so.email))
      )
  ORDER BY cm.priority
  LIMIT 1
) customer_by_gateway ON TRUE

-- fixture postgresql-8704c2dbdeffa6b15d98
select to_char(p.order_updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_spf_sales_order_transactions p
order by p.order_updated_at desc
limit 1;

-- fixture postgresql-8777f50befd85cf67043
select
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "__hss_spf_product_variants" s
where not exists (
    select 1
    from "__hss_spf_bundle_variant_components" c
    where c.variant_id = s.id
  )

-- fixture postgresql-8810d8036b14e808e100
SELECT
        e.created_at AS fulfilled_date
FROM __hss_spf_fulfillment_order_headers h
LEFT JOIN __hss_spf_sales_order_fulfillments f
  ON h.order_id = f.order_id
  and position(f.fulfillment_id in h.fulfillment_ids) > 0 
LEFT JOIN __hss_spf_fulfillment_events e
  ON f.fulfillment_id = e.fulfillment_id 
  AND LOWER(e.status) = 'fixture'
WHERE h.__id = @__id

-- fixture postgresql-88d9273e4c9c82fd7e25
select
  s.__id as __from_id,
  h.__id,
  h.__id as __destination_id
from "__hss_ghtk_shipment" s
left join "__hss_shp_sales_order_fulfillment_tracking" t
  on t.tracking_number = s.label_id
 and t.__status & 2 = 0
left join "__hss_shp_sales_order_header" h
  on h.id = t.order_id
 and h.__status & 2 = 0

-- fixture postgresql-8f25a9f169a0737aaf1b
SELECT COALESCE(
  TO_CHAR(
    GREATEST(
      (NULLIF(@modified, '')::timestamp AT TIME ZONE 'fixture'),
      NULLIF(@webhook_action_time, '')::timestamptz
    ) AT TIME ZONE 'fixture',
    'fixture'
  ),
  ''
) AS delivery_updated_at;

-- fixture postgresql-8f4f6b02e5b884fd3d69
SELECT substring(
    note
    FROM 'fixture'
) as mkp_order_name
from **FixtureVariable1** r
left join **FixtureVariable2** s on r.order_id = s.order_id
left join **FixtureVariable3** c on s.order_id = c.order_id 
where (last_name = 'fixture' or last_name = 'fixture')
  and r.__id = @__id

-- fixture postgresql-92e01b463c0cc93bc26d
SELECT 
  v.organization_unit_code,
  v.organization_unit_name,
  v.organization_unit_id 
FROM "**FixtureVariable1**" v
WHERE v.organization_unit_code = @organization_unit_code
LIMIT 1

-- fixture postgresql-96f83eb4c6a5a6a977ff
SELECT
  COALESCE(
    SUM(COALESCE(NULLIF(ri.fulfillment_line_item_discounted_total, '')::numeric, 0)),
    0
  ) AS return_cum_amount
FROM "__hss_spf_sales_order_return_headers" rh
JOIN "__hss_spf_sales_order_return_items" ri
  ON ri.return_id = rh.return_id
WHERE rh.order_id = @order_id
  -- fixture
  AND UPPER(COALESCE(rh.status, '')) != 'fixture'
  -- fixture
  AND NULLIF(rh.created_at, '')::timestamptz <= @fo_created_at::timestamptz;

-- fixture postgresql-978fd2744378f9414d15
SELECT
  COALESCE(
    NULLIF(TRIM(CONCAT(c.last_name, ' ', c.first_name)), ''),
    NULLIF(TRIM(CONCAT(c.default_address_last_name, ' ', c.default_address_first_name)), ''),
    NULLIF(TRIM(v.vat_company_name), '')
  ) AS contact_name
FROM "**FixtureVariable1**" v
LEFT JOIN "**FixtureVariable2**" c
  ON c.order_id = v.order_id
WHERE v.__id = @__id

-- fixture postgresql-993908431d0982e62e29
SELECT
  u.unit_id as metafield_unit_id,
  COALESCE(u.unit_name, m.misa_amis_unit_name) AS metafield_unit_name
FROM __hss_spf_product_variants v
LEFT JOIN __hss_spf_product_variant_metafields vm
  ON vm.variant_id = v.id
  AND (vm.__status & 2) = 0
  AND LOWER(vm.key) = 'fixture'
LEFT JOIN __hss_spf_product_metafields pm
  ON pm.product_id = v.product_id
  AND (pm.__status & 2) = 0
  AND LOWER(pm.key) = 'fixture'
LEFT JOIN __hss_spf_misa_amis_product_unit_mappings m
  ON UPPER(TRIM(m.shopify_unit_name)) = UPPER(TRIM(
      COALESCE(NULLIF(TRIM(vm.value), ''), NULLIF(TRIM(pm.value), ''))
  ))
  AND (m.__status & 2) = 0
LEFT JOIN __hss_misaamis_fe_units u
  ON UPPER(TRIM(u.unit_name)) = UPPER(TRIM(m.misa_amis_unit_name))
  AND (u.__status & 2) = 0
WHERE v.__id = @__id

-- fixture postgresql-9b7dce794920c41698f6
SELECT __id
FROM __hss_shp_sales_order_fulfillment_tracking
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_shp_sales_order_fulfillment
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-9cf706f5dfd027b756b7
SELECT 
  return.__id AS __from_id,
  return.__id,
  fo.__destination_id 
FROM __hss_spf_sales_order_return_headers return
LEFT JOIN __hss_spf_sales_order_return_items item 
  ON return.return_id = item.return_id 
LEFT JOIN __hss_spf_sales_order_fulfillment_items fulfill_item 
  ON item.fulfillment_line_item_id = fulfill_item.line_item_id 
LEFT JOIN __hss_spf_sales_order_fulfillments fulfill 
  ON fulfill_item.fulfillment_id = fulfill.fulfillment_id 
LEFT JOIN __hss_spf_sales_order_fulfillment_orders fo 
  ON position(fulfill.fulfillment_id  in fo.fulfillment_ids ) > 0

-- fixture postgresql-9e0bc7583994e57f13df
SELECT 
  r.__id as __from_id,
  i.__id,
  p.__id as __destination_id
FROM  **FixtureVariable1** r
left join **FixtureVariable2** i on r.return_id = i.return_id 
left join **FixtureVariable3** p on i.fulfillment_line_item_sku = p.inventory_item_code

-- fixture postgresql-9ec0716642c331be4729
SELECT 
  s.__id as __from_id,
  t.__id,
  t.__id as __destination_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" t 
  ON t.fulfillment_order_id = s.fulfillment_order_id
WHERE LOWER(t.is_eligible_for_sync) = 'fixture'

-- fixture postgresql-a06e8a001c5b24d4883c
SELECT 
  m.value as misa_amis_stock_code,
  w.stock_id as misa_amis_stock_id,
  w.stock_name as misa_amis_stock_name
FROM  __hss__profile_settings m
LEFT JOIN __hss_misa_amis_warehouses w
  ON UPPER(w.stock_code) = UPPER(m.value) 
WHERE (m.__status & 2) = 0 
  and UPPER(m.area) = 'fixture' 
  and UPPER(m.key) = 'fixture'

-- fixture postgresql-a27ee162b2895490e91e
select 
  gen_random_uuid() as ref_detail_id,
  i.line_item_id,
  i.line_item_sku,
  i.line_item_total_quantity::numeric as line_item_total_quantity,
  i.line_item_quantity::numeric as line_item_quantity,
  i.line_item_original_unit_price_set::numeric as original_unit_price,
  i.line_item_discounted_unit_price_set::numeric as discounted_unit_price,
  i.line_item_discounted_unit_price_after_all_discounts_set::numeric as all_discounted_unit_price,
  p.inventory_item_id,
  p.inventory_item_code,
  p.sale_description,
  p.unit_id,
  p.unit_name,
  li.list_item_id,
  li.list_item_code,
  li.list_item_name,
  e.expense_item_id,
  e.expense_item_code,
  e.expense_item_name,
  SUM(
    CASE 
        WHEN d.discount_application_target_selection = 'fixture' THEN d.discount_allocated_present_money_amount::numeric
        ELSE 0
    END
    ) AS total_order_discount
from **FixtureVariable1** f
left join **FixtureVariable2** i 
  on f.fulfillment_order_id = i.fulfillment_order_id 
left join __hss_spf_fulfillment_order_item_discounts d 
	on i.line_item_id = d.line_item_id 
left join **FixtureVariable3** p 
  on i.line_item_sku = p.inventory_item_code 
left join **FixtureVariable4** li 
	on li.list_item_code = 
    case when i.line_item_sku like 'fixture' 
    then 'fixture' else 'fixture' 
  end 
LEFT JOIN **FixtureVariable5** e
  on e.expense_item_code = 
    case when i.line_item_sku like 'fixture' 
    then 'fixture' else 'fixture' 
  end 
where i.line_item_total_quantity::numeric > 0 and f.__id = @__id
group by i.line_item_id, i.line_item_sku, i.line_item_total_quantity, i.line_item_quantity, i.line_item_original_unit_price_set,
	i.line_item_discounted_unit_price_after_all_discounts_set,p.inventory_item_id,i.line_item_discounted_unit_price_set,
  p.inventory_item_code,
  p.sale_description,
  p.unit_id,
  p.unit_name,
  li.list_item_id,
  li.list_item_code,
  li.list_item_name,
  e.expense_item_id,
  e.expense_item_code,
  e.expense_item_name

-- fixture postgresql-a297ba7b797133f91d21
SELECT substring(
    note
    FROM 'fixture'
) as mkp_order_name
from __hss_spf_sales_order_fulfillment_orders f
left join __hss_spf_sales_orders s on f.order_id = s.order_id
left join __hss_spf_sales_order_customers c on s.order_id = c.order_id 
where (last_name = 'fixture' or last_name = 'fixture')
  and f.__id = @__id

-- fixture postgresql-a54eff135ccdbb34d4ae
SELECT 
  o.__id as __from_id,
  s.__id,
  s.__id as __destination_id
FROM "**FixtureVariable1**" o
LEFT JOIN "**FixtureVariable2**" s ON o.order_id = s.order_id
WHERE s.tags is null or 
  (position('fixture' in LOWER(s.tags)) = 0
  AND position('fixture' in LOWER(s.tags)) = 0
  AND position('fixture' in LOWER(s.tags)) = 0)

-- fixture postgresql-a6b88ecf89430f9bd9db
SELECT i.refid as adjust_inv_refid,
  i.inv_date as adjust_inv_date, 
  i.inv_no as adjust_inv_no, 
  i.inv_series as adjust_inv_series, 
  i.inv_template_no as adjust_inv_template_no 
FROM  **FixtureVariable1** m 
LEFT JOIN **FixtureVariable2** i
  on m.value = i.inv_no
WHERE (m.__status & 2) = 0 and UPPER(m.key) = 'fixture'

-- fixture postgresql-a8381c37d6e7ecc4b65e
select p.inventory_item_code, p.inventory_item_id, p.inventory_item_name, p.unit_id, p.unit_name, c.variant_component_quantity
from **FixtureVariable1** b
left join **FixtureVariable2** c on b.variant_id = c.variant_id
left join **FixtureVariable3** p on c.variant_component_sku = p.inventory_item_code
where b.__id = @__id::uuid and c.product_updated_at = b.product_updated_at

-- fixture postgresql-a899ce940601cd19c790
SELECT substring(
    note
    FROM 'fixture'
) as mkp_order_name
from __hss_spf_fulfillment_order_returns r
left join __hss_spf_sales_orders s on r.order_id = s.order_id
left join __hss_spf_sales_order_customers c on s.order_id = c.order_id 
where (last_name = 'fixture' or last_name = 'fixture')
  and r.__id = @__id

-- fixture postgresql-abe86b0e6305d8cff798
SELECT account_object_id 
FROM "__hss_misa_amis_customers" 
WHERE account_object_code = @account_object_code
LIMIT 1

-- fixture postgresql-ad40b1119be259936587
SELECT
  CASE
    WHEN b.shopify_customer_tax_id IS NOT NULL THEN b.misa_amis_organization_unit_code
    ELSE NULL
  END AS b2b_organization_unit_code
FROM **FixtureVariable1** r
LEFT JOIN **FixtureVariable2** soc
  ON soc.order_id = r.order_id
  AND (soc.__status & 2) = 0
LEFT JOIN **FixtureVariable3** b
  ON UPPER(TRIM(b.shopify_customer_tax_id)) = UPPER(TRIM(soc.vat_tax_id))
  AND (b.__status & 2) = 0
WHERE r.__id = @__id

-- fixture postgresql-aec2cc94119a34ec8a17
SELECT __id
FROM __hss_spf_sales_order_fulfillments 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_spf_sales_order_fulfillment_items 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_spf_sales_order_fulfillment_orders 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;
SELECT __id
FROM __hss_spf_sales_order_fulfillment_order_items 
WHERE header_updated_at != @header_updated_at
  AND __status & 2 != 2
  AND order_id = @order_id;

-- fixture postgresql-aede10e80b4b3faa7414
select misa_amis_sales_voucher_number
from "__hss_sales_order_reference"
where shopify_fulfillment_order_id = @fulfillment_order_id;
select misa_amis_sales_voucher_index
from "__hss_sales_order_reference"
where shopify_fulfillment_order_id = @fulfillment_order_id

-- fixture postgresql-af860967d12240c2c46c
SELECT
  f.__id AS __from_id,
  f.__id,
  CASE
    WHEN LOWER(COALESCE(rule.payment_gateway_group, '')) = 'fixture'
    THEN NULLIF(f.paid_covered_at, '')
    ELSE NULLIF(f.fulfilled_date, '')
  END AS __destination_id
FROM "__hss_spf_sales_order_fulfillment_orders" f
LEFT JOIN "__hss__payment_gateway_sync_rules" rule
  ON LOWER(TRIM(COALESCE(rule.payment_gateway, ''))) = LOWER(TRIM(COALESCE(f.gateway, '')))

-- fixture postgresql-b0731cfef3f1d5e97f57
SELECT r.__id as __from_id,
    COALESCE(setting_inv.__id, fo_inv.__id) as __id,
    COALESCE(setting_inv.inv_no, fo_inv.inv_no) as __destination_id
  FROM  __hss_misa_amis_sales_returns r
  -- fixture
  -- fixture
  -- fixture
  LEFT JOIN __hss__profile_settings m 
    ON UPPER(m.key) = 'fixture'
    AND (m.__status & 2) = 0
  LEFT JOIN __hss_misa_amis_invoices setting_inv
    ON setting_inv.inv_no = NULLIF(m.value, '')
  -- fixture
  LEFT JOIN __hss_spf_fulfillment_order_returns fo_return
    ON fo_return.fulfillment_order_return_name = r.refno_finance
  LEFT JOIN __hss_misa_amis_invoices fo_inv
    ON fo_inv.refno_finance = fo_return.misa_amis_sales_voucher_number
  WHERE COALESCE(setting_inv.inv_no, fo_inv.inv_no) IS NOT NULL

-- fixture postgresql-b5ff73ce955931f6df12
SELECT
  ma_c.account_object_id  as misa_amis_company_id,
  ma_c.account_object_code AS misa_amis_company_code,
  ma_c.account_object_name AS misa_amis_company_name,
  ma_c.company_tax_code AS misa_amis_company_tax_code,
  ma_c.address as misa_amis_company_address            
FROM "__hss_spf_sales_order_fulfillment_orders" fo
JOIN "__hss_shopify_sales_order_vat" l
  ON l.order_id = fo.order_id
LEFT JOIN "__hss_misa_amis_customers" ma_c
  ON LOWER(TRIM(ma_c.company_tax_code)) =
    LOWER(TRIM(l.vat_tax_id))
WHERE fo.__id = @__id

-- fixture postgresql-b695705b6bfd40c6a7fb
SELECT 
  v.value AS inventory_item_type
FROM **FixtureVariable1** v
where v.key = 'fixture' and v.area = 'fixture' and (v.__status & 2) = 0

-- fixture postgresql-b79cd30e2255d4d49646
SELECT
  u.unit_id as default_unit_id,
  COALESCE(u.unit_name, ps.value) AS default_unit_name
FROM __hss__profile_settings ps
LEFT JOIN __hss_misaamis_fe_units u
    ON (u.__status & 2) = 0
    AND UPPER(TRIM(u.unit_name)) = UPPER(TRIM(ps.value))
WHERE (ps.__status & 2) = 0
  AND UPPER(ps.area) = 'fixture'
  AND UPPER(ps.key) = 'fixture'
LIMIT 1

-- fixture postgresql-b8a9decf3f17699dd6ec
WITH fo AS (
  SELECT *
  FROM **FixtureVariable1**
  WHERE __id = @__id
),
fo_qty AS (
  SELECT
    i.fulfillment_order_id,
    COALESCE(SUM(COALESCE(i.line_item_total_quantity::numeric, 0)), 0)
      AS total_quantity
  FROM **FixtureVariable2** i
  GROUP BY i.fulfillment_order_id
),
first_fo AS (
  SELECT fx.gateway
  FROM **FixtureVariable1** fx
  JOIN fo ON fx.order_id = fo.order_id
  LEFT JOIN fo_qty fq
    ON fq.fulfillment_order_id = fx.fulfillment_order_id
  WHERE COALESCE(fq.total_quantity, 0) > 0
  ORDER BY
    COALESCE(NULLIF(fx.fulfillment_order_index, '')::int, 100000),
    NULLIF(fx.created_at, '')::timestamptz
  LIMIT 1
)
SELECT
  COALESCE(rule_first.misa_payment_option, rule_current.misa_payment_option)
    AS misa_payment_option
FROM fo
LEFT JOIN first_fo ON TRUE
LEFT JOIN **FixtureVariable3** rule_first
  ON LOWER(TRIM(COALESCE(rule_first.payment_gateway, '')))
    = LOWER(TRIM(COALESCE(first_fo.gateway, '')))
LEFT JOIN **FixtureVariable3** rule_current
  ON LOWER(TRIM(COALESCE(rule_current.payment_gateway, '')))
    = LOWER(TRIM(COALESCE(fo.gateway, '')))

-- fixture postgresql-bcab31605e50a096a72f
select
  s.__id as __from_id,
  m.__id,
  m.__destination_id
from "__hss_ghtk_shipment" s
left join "__hss_shp_delivery_metaobject_settings" m
  on (m.__status & 2) = 0

-- fixture postgresql-bd3f20b3c2f2edbc11bc
SELECT 
  v.__id as eligible_fulfillment_order_id
FROM **FixtureVariable1** v
where v.fulfillment_order_id = @fulfillment_order_id

-- fixture postgresql-c24c9e3bcaff60c50efe
SELECT 
  trim(
    replace(
      CASE
        WHEN t.value IS NOT NULL
          THEN t.value || ' - ' || v.title
        ELSE
          v.display_name
      END,
      'fixture',
      ''
    )
  ) AS vietnamese_product_title
FROM __hss_spf_bundle_variants v
LEFT JOIN __hss_spf_product_translations t
  ON v.product_id = t.product_id
  AND t.key = 'fixture'
where v.__id = @__id

-- fixture postgresql-c9bb462ea5dcb7e4cb5f
select s.source_name 
from __hss_spf_fulfillment_order_returns f
left join __hss_spf_sales_orders s on f.order_id = s.order_id 
where f.__id = @__id

-- fixture postgresql-cad1f8c76b6db34462da
SELECT 
	fo.fulfillment_order_id,
	fo.__destination_id as misa_amis_sa_voucher_id,
  fo.gateway
FROM  **FixtureVariable1** r 
left join **FixtureVariable2** fo on r.fulfillment_order_id = fo.fulfillment_order_id
WHERE r.__id = @__id

-- fixture postgresql-cafa3310d2da084643be
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from __hss_spf_sales_orders p
order by p.updated_at desc
limit 1;

-- fixture postgresql-cb2475aa6519c2c885e9
SELECT 
  m.value::numeric as default_tax_rate
FROM  __hss__profile_settings m 
WHERE (m.__status & 2) = 0 and UPPER(m.key) = 'fixture'

-- fixture postgresql-cbc186b0008dcc6b9cc9
SELECT 
   m.key as account_name,
  m.value as account_number
FROM __hss__profile_settings m
WHERE (m.__status & 2) = 0 
      and UPPER(m.area) = 'fixture'

-- fixture postgresql-cbe4423056f27df592e1
SELECT substring(
    note
    FROM 'fixture'
) as mkp_order_name
from **FixtureVariable1** f
left join **FixtureVariable2** s on f.order_id = s.order_id
left join **FixtureVariable3** c on s.order_id = c.order_id 
where (last_name = 'fixture' or last_name = 'fixture')
  and f.__id = @__id

-- fixture postgresql-cc66477088b5d101171a
select detail.*
from __hss_misa_amis_sales_returns return
left join __hss_misa_amis_sales_return_details detail on return.refid = detail.refid 
where return.__id = @__id

-- fixture postgresql-cd1e761d8031ef647414
SELECT 
  o.__id as __from_id,
  s.__id,
  s.__id as __destination_id
FROM "__hss_spf_sales_orders_header" o
LEFT JOIN "__hss_spf_sales_orders" s ON o.order_id = s.order_id
WHERE s.tags is null or 
  (position('fixture' in LOWER(s.tags)) = 0
  AND position('fixture' in LOWER(s.tags)) = 0
  AND position('fixture' in LOWER(s.tags)) = 0)

-- fixture postgresql-d059b1e38938cac6336b
select detail.*
from **FixtureVariable1** return
left join **FixtureVariable2** detail on return.refid = detail.refid 
where return.__id = @__id

-- fixture postgresql-d2c4ea8a82c5ab217b5c
SELECT
  m.key AS metafield_key,
  m.value AS metafield_name
FROM "__hss_profile_settings" m
WHERE (m.__status & 2) = 0
  AND UPPER(m.area) = 'fixture'

-- fixture postgresql-d317be80eea60bb20ffb
SELECT 
  CASE
    WHEN COALESCE(SUM(i.fulfillment_line_item_discounted_total::numeric), 0)
       = COALESCE(SUM(f.line_item_discounted_unit_price_after_all_discounts_set::numeric), 0)
    THEN 0
    ELSE 1
  END AS discount_type
FROM  __hss_spf_fulfillment_order_returns r
LEFT JOIN __hss_spf_sales_order_return_items i 
  ON r.return_id = i.return_id 
INNER JOIN __hss_spf_sales_order_fulfillment_order_items f 
	ON r.fulfillment_order_id = f.fulfillment_order_id 
  AND i.fulfillment_line_item_sku = f.line_item_sku 
where r.__id = @__id

-- fixture postgresql-d4f6fa98b12f9c72adf2
SELECT 
    f.__id AS __from_id,
    f.__id,
    e.account_object_id AS __destination_id
  FROM __hss_spf_sales_order_fulfillment_orders f
  LEFT JOIN __hss_spf_sales_orders s
    ON f.order_id = s.order_id
  LEFT JOIN __hss_spf_sales_order_customers c 
    ON f.order_id = c.order_id
  LEFT JOIN __hss_misa_amis_employees e
    ON e.account_object_code = 
    case when LOWER(c.email) = 'fixture' or LOWER(c.email) = 'fixture'
      then '1' 
      else s.staff_id
    end

-- fixture postgresql-d6343f254f79d426cab4
SELECT 
  e.expense_item_id,
  e.expense_item_code,
  e.expense_item_name
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** e on v.value = e.expense_item_code
where v.__status & 2 = 0 and v.area = 'fixture' and v.key = 'fixture'

-- fixture postgresql-d6ddd58bf2fb9fc0c21f
select misa_amis_sales_voucher_number
from "**FixtureVariable1**"
where shopify_fulfillment_order_id = @fulfillment_order_id;
select misa_amis_sales_voucher_index
from "**FixtureVariable1**"
where shopify_fulfillment_order_id = @fulfillment_order_id

-- fixture postgresql-d81bc2cd1a8b4ab6c71d
SELECT
    inv.__id,
    inv.__destination_id,
    inv.refid,
    inv.created_date,
    cfg.cut_off_index,
    cfg.cut_off_time,
    cfg.is_auto_publish_inv
FROM "__hss_misa_amis_invoices" inv
CROSS JOIN LATERAL (
    SELECT cut_off_index, cut_off_time, is_auto_publish_inv
    FROM "__hss_spf_fulfillment_order_sync_cut_off_configurations"
    WHERE cut_off_time::time <= (inv.created_date::timestamptz AT TIME ZONE 'fixture')::time
    ORDER BY cut_off_time DESC
    LIMIT 1
) cfg
WHERE inv.__id = @__id
  AND cfg.is_auto_publish_inv = 'fixture'

-- fixture postgresql-db2227f21877a762bb9d
SELECT
  ma_c.account_object_id  as misa_amis_company_id,
  ma_c.account_object_code AS misa_amis_company_code,
  ma_c.account_object_name AS misa_amis_company_name,
  ma_c.company_tax_code AS misa_amis_company_tax_code,
  ma_c.address as misa_amis_company_address            
FROM "**FixtureVariable1**" fo
JOIN "**FixtureVariable2**" l
  ON l.order_id = fo.order_id
LEFT JOIN "**FixtureVariable3**" ma_c
  ON LOWER(TRIM(ma_c.company_tax_code)) =
    LOWER(TRIM(l.vat_tax_id))
WHERE fo.__id = @__id

-- fixture postgresql-dd7df358176df079b6fb
SELECT
  COALESCE(
    SUM(COALESCE(NULLIF(ri.fulfillment_line_item_discounted_total, '')::numeric, 0)),
    0
  ) AS return_cum_amount
FROM "**FixtureVariable1**" rh
JOIN "**FixtureVariable2**" ri
  ON ri.return_id = rh.return_id
WHERE rh.order_id = @order_id
  -- fixture
  AND UPPER(COALESCE(rh.status, '')) != 'fixture'
  -- fixture
  AND NULLIF(rh.created_at, '')::timestamptz <= @fo_created_at::timestamptz;

-- fixture postgresql-e14cde0963ad16d087bc
SELECT TO_CHAR(NOW()::timestamptz, 'fixture')

-- fixture postgresql-e16d2fd2fd6421e6da2a
SELECT 
  v.value AS vendor
FROM __hss__profile_settings v
where v.key = 'fixture' AND v.__status & 2 = 0

-- fixture postgresql-e23b585b058318480908
SELECT 
  e.account_object_id AS employee_id,
  e.account_object_code As employee_code,
  e.account_object_name AS employee_name
FROM __hss_spf_fulfillment_order_returns r
LEFT JOIN __hss_spf_sales_order_fulfillment_orders f
  ON r.fulfillment_order_id = f.fulfillment_order_id
LEFT JOIN __hss_spf_sales_orders s
  ON r.order_id = s.order_id
LEFT JOIN __hss_spf_sales_order_customers c 
  ON r.order_id = c.order_id
LEFT JOIN __hss_misa_amis_employees e
  ON e.account_object_code = 
  case when LOWER(c.email) = 'fixture' or LOWER(c.email) = 'fixture'
    then '1' 
    else s.staff_id
  end
where r.__id = @__id

-- fixture postgresql-e27d94d65eb1b4476898
SELECT
  COALESCE(
    NULLIF(TRIM(CONCAT(c.last_name, ' ', c.first_name)), ''),
    NULLIF(TRIM(CONCAT(c.default_address_last_name, ' ', c.default_address_first_name)), ''),
    NULLIF(TRIM(v.vat_company_name), '')
  ) AS contact_name
FROM "__hss_shopify_sales_order_vat" v
LEFT JOIN "__hss_spf_sales_order_customers" c
  ON c.order_id = v.order_id
WHERE v.__id = @__id

-- fixture postgresql-e300c7444813a584d6ee
SELECT
  t.gateway
FROM "**FixtureVariable1**" t
WHERE t.order_id = @order_id
  AND COALESCE(NULLIF(t.transaction_id, ''), t.__id::text) = @paid_transaction_id
LIMIT 1;

-- fixture postgresql-e37a3b772f034cdb5e87
SELECT 
  trim(
    replace(
      CASE
        WHEN t.value IS NOT NULL
          THEN t.value || ' - ' || v.title
        ELSE
          v.display_name
      END,
      'fixture',
      ''
    )
  ) AS vietnamese_product_title
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** t
  ON v.product_id = t.product_id
  AND t.key = 'fixture'
where v.__id = @__id

-- fixture postgresql-e5b02b41e91ed6899239
SELECT
  COALESCE(MAX(CASE WHEN UPPER(area) = 'fixture'
    AND UPPER(key) = 'fixture'
    THEN NULLIF(value, '') END),
    'fixture') AS namespace
FROM "__hss_profile_settings"
WHERE (__status & 2) = 0;
SELECT
  lower(key) AS field_key,
  COALESCE(NULLIF(value, ''), key) AS field_name
FROM "__hss_profile_settings"
WHERE (__status & 2) = 0
  AND UPPER(area) = 'fixture'
  AND UPPER(key) <> 'fixture'
  AND NULLIF(key, '') IS NOT NULL
ORDER BY key;

-- fixture postgresql-e6071bf8dbb9ebc7f366
SELECT 
  warehouse.amis_warehouse_id,
  warehouse.last_pull_time
FROM "__hss__warehouse_puller_configs" warehouse
WHERE (warehouse.__status & 2) != 2

-- fixture postgresql-e7684d024c8f29a6be3d
select to_char(p.order_updated_at::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.order_updated_at desc
limit 1;

-- fixture postgresql-e8c2788bcb2321e0bde0
select 
  s.__id as __from_id,
  t.__id,
  t.value as __destination_id
from "__hss_spf_product_variants" s
left join "__hss_spf_product_translations" t on t.product_id = s.product_id
where lower(t.key) = 'fixture'

-- fixture postgresql-e8e1e260fc97e9094c11
SELECT
  t.gateway
FROM "__hss_spf_sales_order_transactions" t
WHERE t.order_id = @order_id
  AND COALESCE(NULLIF(t.transaction_id, ''), t.__id::text) = @paid_transaction_id
LIMIT 1;

-- fixture postgresql-ef515f28da9fb62b652d
WITH fo AS (
  SELECT *
  FROM __hss_spf_sales_order_fulfillment_orders
  WHERE __id = @__id
),
fo_qty AS (
  SELECT
    i.fulfillment_order_id,
    COALESCE(SUM(COALESCE(i.line_item_total_quantity::numeric, 0)), 0)
      AS total_quantity
  FROM __hss_spf_sales_order_fulfillment_order_items i
  GROUP BY i.fulfillment_order_id
),
first_fo AS (
  SELECT fx.gateway
  FROM __hss_spf_sales_order_fulfillment_orders fx
  JOIN fo ON fx.order_id = fo.order_id
  LEFT JOIN fo_qty fq
    ON fq.fulfillment_order_id = fx.fulfillment_order_id
  WHERE COALESCE(fq.total_quantity, 0) > 0
  ORDER BY
    COALESCE(NULLIF(fx.fulfillment_order_index, '')::int, 100000),
    NULLIF(fx.created_at, '')::timestamptz
  LIMIT 1
)
SELECT
  COALESCE(rule_first.misa_payment_option, rule_current.misa_payment_option)
    AS misa_payment_option
FROM fo
LEFT JOIN first_fo ON TRUE
LEFT JOIN __hss__payment_gateway_sync_rules rule_first
  ON LOWER(TRIM(COALESCE(rule_first.payment_gateway, '')))
    = LOWER(TRIM(COALESCE(first_fo.gateway, '')))
LEFT JOIN __hss__payment_gateway_sync_rules rule_current
  ON LOWER(TRIM(COALESCE(rule_current.payment_gateway, '')))
    = LOWER(TRIM(COALESCE(fo.gateway, '')))

-- fixture postgresql-f1cc2ec9acd05edbe9c5
SELECT 
  return.__id AS __from_id,
  return.__id,
  fo.__destination_id 
FROM **FixtureVariable1** return
LEFT JOIN **FixtureVariable2** item 
  ON return.return_id = item.return_id 
LEFT JOIN **FixtureVariable3** fulfill_item 
  ON item.fulfillment_line_item_id = fulfill_item.line_item_id 
LEFT JOIN **FixtureVariable4** fulfill 
  ON fulfill_item.fulfillment_id = fulfill.fulfillment_id 
LEFT JOIN **FixtureVariable5** fo 
  ON position(fulfill.fulfillment_id  in fo.fulfillment_ids ) > 0

-- fixture postgresql-f2d4e1c220b03c873e6d
SELECT account_object_id 
FROM "__hss_misa_amis_customers" 
WHERE account_object_code = @account_object_code AND (__status & 2) = 0
LIMIT 1

-- fixture postgresql-f2dd9da35bd433fecd1d
SELECT
  CASE
    WHEN COALESCE(SUM(d.discount_allocated_present_money_amount::numeric), 0) > 0
    THEN 1
    ELSE 0
  END AS discount_type
FROM __hss_spf_sales_order_fulfillment_orders v
LEFT JOIN __hss_spf_sales_order_fulfillment_order_items fi
  ON v.fulfillment_order_id = fi.fulfillment_order_id
LEFT JOIN __hss_spf_fulfillment_order_item_discounts d 
	on fi.line_item_id = d.line_item_id
WHERE v.__id = @__id and d.discount_application_target_selection = 'fixture'

-- fixture postgresql-f3b3b82d765b022cb9d7
SELECT
  u.unit_id as metafield_unit_id,
  COALESCE(u.unit_name, m.misa_amis_unit_name) AS metafield_unit_name
FROM **FixtureVariable1** v
LEFT JOIN **FixtureVariable2** vm
  ON vm.variant_id = v.id
  AND (vm.__status & 2) = 0
  AND LOWER(vm.key) = 'fixture'
LEFT JOIN **FixtureVariable3** pm
  ON pm.product_id = v.product_id
  AND (pm.__status & 2) = 0
  AND LOWER(pm.key) = 'fixture'
LEFT JOIN **FixtureVariable4** m
  ON UPPER(TRIM(m.shopify_unit_name)) = UPPER(TRIM(
      COALESCE(NULLIF(TRIM(vm.value), ''), NULLIF(TRIM(pm.value), ''))
  ))
  AND (m.__status & 2) = 0
LEFT JOIN **FixtureVariable5** u
  ON UPPER(TRIM(u.unit_name)) = UPPER(TRIM(m.misa_amis_unit_name))
  AND (u.__status & 2) = 0
WHERE v.__id = @__id

-- fixture postgresql-f3d9be2faf0226c173c1
SELECT 
  CASE 
    WHEN o.shipping_address_country IS NOT NULL
      AND o.shipping_address_country != 'fixture' THEN 'fixture'
    ELSE 'fixture'
  END AS is_international_order
FROM "__hss_spf_sales_orders" o
WHERE o.order_id = @order_id

-- fixture postgresql-f51681ba79c448aaa726
SELECT 
  r.__id as __from_id,
  i.__id,
  p.__id as __destination_id
FROM  __hss_spf_fulfillment_order_returns r
left join __hss_spf_sales_order_return_items i on r.return_id = i.return_id 
left join __hss_misa_amis_products p on i.fulfillment_line_item_sku = p.inventory_item_code

-- fixture postgresql-f6762913910d8bd74a91
SELECT account_object_id 
FROM "**FixtureVariable1**" 
WHERE account_object_code = @account_object_code
LIMIT 1

-- fixture postgresql-f89ced5296ca8cd5a3fb
SELECT
  h.id AS order_id,
  h.admin_graphql_api_id AS order_admin_graphql_api_id,
  h.name AS order_name
FROM "__hss_ghtk_shipment" d
LEFT JOIN "__hss_shp_sales_order_fulfillment_tracking" t
  ON t.tracking_number = d.label_id 
  and t.__status & 2 = 0
LEFT JOIN "__hss_shp_sales_order_header" h
  on t.order_id = h.id
WHERE (h.__status & 2) = 0
  AND d.__id = @__id
LIMIT 1

-- fixture postgresql-f8fbf6d8b4cdc2c7941e
SELECT 
	fo.fulfillment_order_id,
	fo.__destination_id as misa_amis_sa_voucher_id,
  fo.gateway
FROM  __hss_spf_fulfillment_order_returns r 
left join __hss_spf_sales_order_fulfillment_orders fo on r.fulfillment_order_id = fo.fulfillment_order_id
WHERE r.__id = @__id

-- fixture postgresql-f997437c42a7e7c868f5
WITH fulfillment AS (
  SELECT
      f.*,
      f.created_at::timestamptz AT TIME ZONE 'fixture' AS created_local
  FROM __hss_spf_fulfillment_order_sync_eligible f
  WHERE f.is_eligible_for_sync::boolean != True 
)
  
SELECT
  f.fulfillment_order_id,
  f.order_id,
  f.order_name,
  f.created_at,
  F.updated_at,
  f.status,
  f.fulfillment_order_index,
  -- fixture
  (
      COALESCE(today.cut_off, tomorrow.cut_off)
      AT TIME ZONE 'fixture'
  ) AS cut_off_time,
  -- fixture
  (
      now() >= (
          COALESCE(today.cut_off, tomorrow.cut_off)
          AT TIME ZONE 'fixture'
      )
  ) AS is_eligible_for_sync,
  coalesce(today.is_auto_publish_inv, tomorrow.is_auto_publish_inv) as is_auto_publish_inv
FROM fulfillment f

-- fixture
LEFT JOIN LATERAL (
  SELECT
      date(f.created_local) + c.cut_off_time::time AS cut_off,
      c.is_auto_publish_inv
  FROM __hss_spf_fulfillment_order_sync_cut_off_configurations c
  WHERE c.cut_off_time::time >= f.created_local::time
  ORDER BY c.cut_off_time::time
  LIMIT 1
) today ON TRUE

-- fixture
LEFT JOIN LATERAL (
  SELECT
      date(f.created_local)
      + interval 'fixture'
      + MIN(c.cut_off_time::time) AS cut_off,
      c.is_auto_publish_inv
  FROM __hss_spf_fulfillment_order_sync_cut_off_configurations c
  GROUP BY c.is_auto_publish_inv
) tomorrow ON TRUE;

-- fixture postgresql-fa4a10fce87edfca0993
select
  s.__id as __from_id,
  s.__id,
  s.__id as __destination_id
from "**FixtureVariable1**" s
where not exists (
    select 1
    from "**FixtureVariable2**" c
    where c.variant_id = s.id
  )

-- fixture postgresql-fa796fb47f85c8e1ede6
SELECT 
  v.organization_unit_code,
  v.organization_unit_name,
  v.organization_unit_id 
FROM "__hss_misa_amis_organization_unit" v
WHERE v.organization_unit_code = @organization_unit_code
LIMIT 1

-- fixture postgresql-fbc8f15e8846d08da281
SELECT
  COALESCE(NULLIF(t.transaction_id, ''), t.__id::text) AS payment_transaction_id,
  NULLIF(t.processed_at, '')::timestamptz AS processed_at,
  CASE
    -- fixture
    WHEN UPPER(COALESCE(t.status, '')) = 'fixture' 
        AND UPPER(COALESCE(t.kind, '')) IN ('fixture', 'fixture')
      THEN COALESCE(NULLIF(t.amount, '')::numeric, 0)

    -- fixture
    WHEN UPPER(COALESCE(t.status, '')) = 'fixture' 
        AND UPPER(COALESCE(t.kind, '')) = 'fixture'
      THEN -COALESCE(NULLIF(t.amount, '')::numeric, 0)
    
    ELSE 0
  END AS net_amount
FROM "**FixtureVariable1**" t
WHERE t.order_id = @order_id
  AND NULLIF(t.processed_at, '') IS NOT NULL
ORDER BY 
  processed_at ASC, 
  payment_transaction_id ASC;

-- fixture postgresql-fc8d274d6f451dce9806
SELECT 
  f.__id as __from_id,
  i.__id,
  p.__id as __destination_id
FROM **FixtureVariable1** f
LEFT JOIN **FixtureVariable2** i 
  ON f.fulfillment_order_id = i.fulfillment_order_id 
LEFT JOIN **FixtureVariable3** p 
  ON i.line_item_sku = p.inventory_item_code

-- fixture postgresql-fcd8721fd148b8c833ea
SELECT
  u.unit_id as metafield_unit_id,
  COALESCE(u.unit_name, m.misa_amis_unit_name) AS metafield_unit_name
FROM __hss_spf_bundle_variants v
LEFT JOIN __hss_spf_product_variant_metafields vm
  ON vm.variant_id = v.variant_id
  AND (vm.__status & 2) = 0
  AND LOWER(vm.key) = 'fixture'
LEFT JOIN __hss_spf_product_metafields pm
  ON pm.product_id = v.product_id
  AND (pm.__status & 2) = 0
  AND LOWER(pm.key) = 'fixture'
LEFT JOIN __hss_spf_misa_amis_product_unit_mappings m
  ON UPPER(TRIM(m.shopify_unit_name)) = UPPER(TRIM(
      COALESCE(NULLIF(TRIM(vm.value), ''), NULLIF(TRIM(pm.value), ''))
  ))
  AND (m.__status & 2) = 0
LEFT JOIN __hss_misaamis_fe_units u
  ON UPPER(TRIM(u.unit_name)) = UPPER(TRIM(m.misa_amis_unit_name))
  AND (u.__status & 2) = 0
WHERE v.__id = @__id

-- fixture postgresql-fd41bd7c3f91c431f295
WITH target_fo AS (
  SELECT
    fo.fulfillment_order_id
  FROM "**FixtureVariable1**" fo
  WHERE fo.order_id = @order_id
    -- fixture
    -- fixture
    AND (
      (
        COALESCE(NULLIF(fo.created_at, '')::timestamptz, NULLIF(fo.fulfill_at, '')::timestamptz),
        COALESCE(NULLIF(fo.fulfillment_order_index, '')::int, 0)
      ) <= (
        @fo_created_at::timestamptz,
        COALESCE(NULLIF(@fo_idx, '')::int, 0)
      )
    )
)
SELECT
  -- fixture
  COALESCE(
    SUM(
      COALESCE(NULLIF(foi.line_item_discounted_unit_price_after_all_discounts_set, '')::numeric, 0)
      * COALESCE(NULLIF(foi.line_item_total_quantity, '')::numeric, 0)
    ),
    0
  ) AS fulfillment_cum_amount
FROM target_fo fo
LEFT JOIN "**FixtureVariable2**" foi
  ON foi.fulfillment_order_id = fo.fulfillment_order_id
 AND COALESCE(NULLIF(foi.line_item_total_quantity, '')::numeric, 0) > 0;

-- fixture postgresql-fe409b17fdd7c5b29a59
SELECT 
  e.account_object_id AS employee_id,
  e.account_object_code As employee_code,
  e.account_object_name AS employee_name
FROM __hss_spf_sales_order_fulfillment_orders f
LEFT JOIN __hss_spf_sales_orders s
  ON f.order_id = s.order_id
LEFT JOIN __hss_spf_sales_order_customers c
  ON s.order_id = c.order_id
LEFT JOIN __hss_misa_amis_employees e
  ON e.account_object_code = 
  case when LOWER(c.email) = 'fixture' or LOWER(c.email) = 'fixture'
    then '1' 
    else s.staff_id
  end
where f.__id = @__id

-- fixture postgresql-fe82cfae085b56cef00f
select COALESCE(MAX(misa_amis_sales_voucher_index::numeric), 0) + 1 AS sa_voucher_index
from "**FixtureVariable1**"
where shopify_sales_order_id = @order_id

