-- fixture postgresql-06565dd939504bd95260
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from "__hss_sp_sales_orders" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-088ec3d20d02e5cde58b
select 
  v.__id as __from_id,
  p.__id,
  p.__destination_id
from "__hss_kv_product_variant_stock" v
left join "__hss_kv_product" p on p.__source_id = v.__source_id

-- fixture postgresql-1687aaeabf969efd6119
SELECT 
  __id,
  variant_product_code                    	AS sku,
  description                               AS body_html,
  is_active                                 AS status,
  name                                      AS title,
  base_price                                AS price,
  unit                                      AS weight_unit
FROM "__hss_kv_product"
where __id = @__id

-- fixture postgresql-17a5157ea85ce4225389
SELECT 
  __id,
  variant_product_code                    	AS sku,
  description                               AS body_html,
  is_active                                 AS status,
  name                                      AS title,
  base_price                                AS price,
  unit                                      AS weight_unit
FROM "**FixtureVariable1**"
where __id = @__id

-- fixture postgresql-20f3bb3fc4c162caa7c8
SELECT 
  __id,
  variant_product_code                      AS sku,
  variant_product_reserved                  AS reserved,
  variant_product_on_hand          as on_hand
FROM "__hss_kv_product_variant_stock"
where __id = @__id

-- fixture postgresql-23b6fb7d06bd42632e0f
select 
  p.contact_number  as delivery_phone,
  p.address         as delivery_shipping_address,
  p.location_name   as delivery_location_name
from "__hss_kv_sales_order" v
left join "__hss_kv_sales_order_delivery" p on p.__source_id = v.__source_id
where v.__id = @__id

-- fixture postgresql-25cbe1531bba544c3571
select * from (
  select distinct
    kvp.__id as __from_id,
    a.__id,
    a.__destination_id,
    a.attribute_name,
    a.attribute_value,
    aa.attribute_values,
    case when aa.__rn is null then 0 else aa.__rn end as __rn
  from "**FixtureVariable1**" kvp
  left join "**FixtureVariable2**" a on a.__source_id = kvp.__source_id
  left join (
    select
      p.__source_id as product_id,
      a.attribute_name,
      json_agg(distinct a.attribute_value)::text as attribute_values,
      ROW_NUMBER() OVER(
        PARTITION BY p.__source_id
        ORDER BY p.__source_id, a.attribute_name
      ) as __rn
    from "**FixtureVariable1**" p 
    left join  "**FixtureVariable3**" v on v.master_product_id = p.__source_id
    left join "**FixtureVariable2**" a on a.product_id = v.variant_product_id
    group by p.__source_id, a.attribute_name
  ) aa on aa.product_id = kvp.id and aa.attribute_name = a.attribute_name
) s 
where s.__rn <= 3
order by s.__from_id, s.__rn

-- fixture postgresql-265be8726321b0e5e7c5
select 
  kos.__id as __from_id,
  ko.__id,
  case when so.__source_id is not null then so.__source_id else ko.__destination_id end as __destination_id
  from 
    "**FixtureVariable1**" kos
  left join "**FixtureVariable2**" ko on (ko.__source_id = kos.__source_id) 
  left join "**FixtureVariable3**" so on so.__destination_id = kos.__source_id

-- fixture postgresql-2c03c6a5211639aad452
select 
  shopify_payment_method
from  "__mapping_payment_method_kv_sp"
where kiotviet_payment_method = @payment_method
limit 1;

-- fixture postgresql-314e2f1b6443698ac4b7
SELECT 
  __id,
  customer_first_name                        AS first_name,
  customer_last_name                         AS last_name,
  case when customer_phone is not null then customer_phone else customer_default_address_phone end       AS phone,
  customer_email                             AS email,
  customer_default_address_address1          AS default_address_address1,
  customer_default_address_address2          AS default_address_address2
FROM "**FixtureVariable1**"
where __id = @__id

-- fixture postgresql-3c210f13869d4ed447bd
select 
  v.__id              as __from_id,
  p.__id,
  pv.__destination_id              as __destination_id,
  p.product_name      as title,
  p.quantity          as quantity,
  p.price             as price,
  p.discount          as discount
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" p on p.__source_id = v.__source_id
left join "**FixtureVariable3**" pv on pv.variant_product_code = p.product_code

-- fixture postgresql-42f7ac668151ec5a20a4
select 
  shopify_category_id as id 
from "__mapping_category_kv_sp"
where kiotviet_category_id = @category_id
limit 1;

-- fixture postgresql-4444170c5383b36576b2
select 
  soc.customer_id as shopify_customer_id
from 
  "**FixtureVariable1**" ko 
left join "**FixtureVariable2**" soc on ko.customer_id = soc.__destination_id
where ko.__id = @__id

-- fixture postgresql-4519cd68ca9bc1975e68
SELECT 
    t.__destination_id                        AS shopify_product_id
  FROM "__hss_kv_product_variant" v
  JOIN "__hss_kv_product" t ON t.__source_id = v.__source_id
  WHERE v.__id = @__id

-- fixture postgresql-4b97541cf86e679a4c87
select 
  kop.__id                 as __from_id,
  hkso.__id                as __id,
  hkso."__destination_id"  as __destination_id
from 
   "__hss_kv_sales_order_payment" kop 
left join "__hss_kv_sales_order" hkso on hkso.__source_id = kop.__source_id
where hkso."__destination_id" != '{}'

-- fixture postgresql-4f2bbedd5b06319d0903
SELECT 
  __id,
  variant_product_code                      AS sku,
  variant_product_name                      AS title,
  base_price                                AS price,
  unit                                      AS weight_unit,
  category_name                             AS product_type
FROM "__hss_kv_product_variant"
where __id = @__id

-- fixture postgresql-58197e4b3f2db5224f45
select 
  ko.__id as __from_id,
  soc.__id,
  soc.customer_id as __destination_id,
  ko.customer_name as last_name 
from 
  "__hss_kv_sales_order" ko 
left join "__hss_sp_sales_order_customers" soc on ko.customer_id = soc.__destination_id

-- fixture postgresql-593aa6af8131fbf772e4
select 
  v.__id            as __from_id,
  p.__id,
  p.__id            as __destination_id
from "__hss_kv_sales_order" v
left join "__hss_kv_sales_order_delivery" p on p.__source_id = v.__source_id

-- fixture postgresql-5c3813dd9b70bda09d0e
select 
  p.contact_number  as delivery_phone,
  p.address         as delivery_shipping_address,
  p.location_name   as delivery_location_name
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" p on p.__source_id = v.__source_id
where v.__id = @__id

-- fixture postgresql-5c4e235f44323150e172
select 
  v.__id as __from_id,
  p.__id,
  p.__destination_id
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" p on p.__source_id = v.__source_id

-- fixture postgresql-5e59dd70f44a88eb84a1
select 
  p.__destination_id as shopify_product_id
from "__hss_kv_product_variant_stock" v
join "__hss_kv_product" p on p.__source_id = v.__source_id
where v.__id = @__id

-- fixture postgresql-5fba4a82ed5aa5727d91
select * from (
  select distinct
    kvp.__id as __from_id,
    a.__id,
    a.__destination_id,
    a.attribute_name,
    a.attribute_value,
    aa.attribute_values,
    case when aa.__rn is null then 0 else aa.__rn end as __rn
  from "**FixtureVariable1**" kvp
  left join "**FixtureVariable2**" a on a.__source_id = kvp.variant_product_id
  left join (
    select 
      p.__source_id as product_id, 
      a.attribute_name, 
      json_agg(distinct a.attribute_value)::text as attribute_values,
      ROW_NUMBER() OVER(
        PARTITION BY p.__source_id
        ORDER BY p.__source_id, a.attribute_name
      ) as __rn
    from "**FixtureVariable3**" p 
    left join "**FixtureVariable1**" v on v.master_product_id = p.__source_id
    left join "**FixtureVariable2**" a on a.__source_id = v.variant_product_id
    group by p.__source_id , a.attribute_name
  ) aa on aa.product_id = kvp.master_product_id and aa.attribute_name = a.attribute_name
) s 
where s.__rn <= 3
order by s.__from_id, s.__rn

-- fixture postgresql-614bfd29690946da6ade
select 
  ko.__id as __from_id,
  soc.__id,
  soc.customer_id as __destination_id,
  ko.customer_name as last_name 
from 
  "**FixtureVariable1**" ko 
left join "**FixtureVariable2**" soc on ko.customer_id = soc.__destination_id

-- fixture postgresql-62e0685337531676341b
select 
  v.__id as __from_id, 
  p.*,
  l.line_item_price,
  l.line_item_sku                      as line_item_product_code,
  l.line_item_quantity,
  l.line_item_title,
  case when r.refund_line_item_line_item_quantity is not null then r.refund_line_item_line_item_quantity else '1' end as line_item_refund_quantity
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" l on l.__source_id = v.__source_id
left join "**FixtureVariable3**" r on r.order_id = v.__source_id and r.refund_line_item_line_item_sku = l.line_item_sku
left join "**FixtureVariable4**" p on p.variant_product_code = l.line_item_sku
where l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)

-- fixture postgresql-6646ab5698dec8489256
select 
  v.__id as __from_id,
  p.__id,
  p.__destination_id
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" p on p.__source_id = v.__source_id and v.variant_product_id = p.variant_product_id

-- fixture postgresql-67264da5b9326312e5c3
select 
  p.__destination_id as shopify_product_id
from "**FixtureVariable1**" v
join "**FixtureVariable2**" p on p.__source_id = v.__source_id
where v.__id = @__id

-- fixture postgresql-6ff4b48020abaff14f43
select * from (
  select distinct
    kvp.__id as __from_id,
    a.__id,
    a.__destination_id,
    a.attribute_name,
    a.attribute_value,
    aa.attribute_values,
    case when aa.__rn is null then 0 else aa.__rn end as __rn
  from "__hss_kv_product_variant" kvp
  left join "__hss_kv_product_attrs" a on a.__source_id = kvp.variant_product_id
  left join (
    select 
      p.__source_id as product_id, 
      a.attribute_name, 
      json_agg(distinct a.attribute_value)::text as attribute_values,
      ROW_NUMBER() OVER(
        PARTITION BY p.__source_id
        ORDER BY p.__source_id, a.attribute_name
      ) as __rn
    from "__hss_kv_product" p 
    left join "__hss_kv_product_variant" v on v.master_product_id = p.__source_id
    left join "__hss_kv_product_attrs" a on a.__source_id = v.variant_product_id
    group by p.__source_id , a.attribute_name
  ) aa on aa.product_id = kvp.master_product_id and aa.attribute_name = a.attribute_name
) s 
where s.__rn <= 3
order by s.__from_id, s.__rn

-- fixture postgresql-70707e7b5c8c25c2f537
select 
  kop.__id                 as __from_id,
  hkso.__id                as __id,
  hkso."__destination_id"  as __destination_id
from 
   "**FixtureVariable1**" kop 
left join "**FixtureVariable2**" hkso on hkso.__source_id = kop.__source_id
where hkso."__destination_id" != '{}'

-- fixture postgresql-7275e95f9a47114baee1
select 
  pv.__destination_id              as  variant_id,
  p.product_name      as title,
  p.quantity          as quantity,
  p.price             as price,
  p.discount          as discount
from "__hss_kv_sales_order" v
left join "__hss_kv_sales_order_line" p on p.__source_id = v.__source_id
left join "__hss_kv_product_variant" pv on pv.variant_product_code = p.product_code
where v.__id = @__id

-- fixture postgresql-73c18f0b63dcf8c4c521
select 
  v.__id as __from_id,
  p.__id,
  p.__destination_id
from "__hss_kv_product_variant" v
left join "__hss_kv_product" p on p.__source_id = v.__source_id

-- fixture postgresql-746243d870f489dae1b4
SELECT 
  __id,
  delivery_code                    as tracking_number
FROM "__hss_kv_invoice_delivery"
where __id = @__id

-- fixture postgresql-75f2851016984013487b
SELECT 
  __id,
  variant_product_code                      AS sku,
  variant_product_name                      AS title,
  base_price                                AS price,
  unit                                      AS weight_unit,
  category_name                             AS product_type
FROM "**FixtureVariable1**"
where __id = @__id

-- fixture postgresql-77cfc69f2723664598e7
select to_char(to_timestamp(p.modified_date,'fixture') + interval '1' day, 'fixture') as modified_date 
from "__hss_kv_customer" p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-787a5a2d913968d0bb5e
select 
  case when so.__source_id is not null then so.__source_id else ko.__destination_id end as shopify_order_id
  from 
    "**FixtureVariable1**" kos
  left join "**FixtureVariable2**" ko on (ko.__source_id = kos.__source_id) 
  left join "**FixtureVariable3**" so on so.__destination_id = kos.__source_id
  where kos.__id = @__id

-- fixture postgresql-7e9769c588ad1c326f5c
select 
  id.__id as __from_id,
  case when spso.__id is not null then spso.__id else kvso.__id end as __id,
  case when spso.__source_id is not null then spso.__source_id else kvso.__destination_id end as __destination_id
from 
  "**FixtureVariable1**" id 
left join "**FixtureVariable2**" spso on spso.__destination_id = id.order_id
left join "**FixtureVariable3**" kvso on kvso.__source_id = id.order_id

-- fixture postgresql-814dc0559ab402cb8ae8
select 
  v.__id as __from_id,
  p.__id,
  p.__destination_id
from "__hss_kv_product_attrs" v
left join "__hss_kv_product" p on p.__source_id = v.__source_id

-- fixture postgresql-934fd8799430a49c2043
SELECT
  so.__id as __from_id,
  soc.__destination_id as __destination_id,
  soc.__id as __id,
  soc.customer_phone                            as contact_number,
  soc.customer_email                            as email,
  soc.customer_first_name                       as first_name,
  soc.customer_last_name                        as last_name
FROM
   "__hss_sp_sales_orders" so
LEFT JOIN "__hss_sp_sales_order_customers" soc  ON soc.__source_id = so.__source_id

-- fixture postgresql-9975da9a2d5e46edd3a0
select 
  case when spso.__source_id is not null then spso.__source_id else kvso.__destination_id end as shopify_order_id
from 
  "**FixtureVariable1**" kid 
left join "**FixtureVariable2**" spso on spso.__destination_id = kid.order_id
left join "**FixtureVariable3**" kvso on kvso.__source_id = kid.order_id
where kid.__id = @__id

-- fixture postgresql-9a0854be43a1032f023d
select 
  soc.customer_id as shopify_customer_id
from 
  "__hss_kv_sales_order" ko 
left join "__hss_sp_sales_order_customers" soc on ko.customer_id = soc.__destination_id
where ko.__id = @__id

-- fixture postgresql-a1084247121a1d764cf8
select to_char(p.updated_at::timestamptz - interval 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-a5aae5dbf48d31ef9cb9
select to_char(to_timestamp(p.modified_date,'fixture') + interval '1' day, 'fixture') as modified_date 
from "__hss_kv_invoices" p
where p.modified_date is not null
order by p.modified_date desc
limit 1;

-- fixture postgresql-ac45e63fe5cc78d197e7
select 
  v.__id as __from_id,
  p.__id,
  p.__destination_id
from "__hss_kv_product_variant_stock" v
left join "__hss_kv_product_variant" p on p.__source_id = v.__source_id and v.variant_product_id = p.variant_product_id

-- fixture postgresql-b2d7cdae414cc610d3a1
select 
  pv.__destination_id              as  variant_id,
  p.product_name      as title,
  p.quantity          as quantity,
  p.price             as price,
  p.discount          as discount
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" p on p.__source_id = v.__source_id
left join "**FixtureVariable3**" pv on pv.variant_product_code = p.product_code
where v.__id = @__id

-- fixture postgresql-b3ebb6bf081e36da7101
select 
  v.__id              as __from_id,
  p.__id,
  pv.__destination_id              as __destination_id,
  p.product_name      as title,
  p.quantity          as quantity,
  p.price             as price,
  p.discount          as discount
from "__hss_kv_sales_order" v
left join "__hss_kv_sales_order_line" p on p.__source_id = v.__source_id
left join "__hss_kv_product_variant" pv on pv.variant_product_code = p.product_code

-- fixture postgresql-b707edfbd927f3f1952f
select 
  case when spso.__source_id is not null then spso.__source_id else kvso.__destination_id end as shopify_order_id
from 
  "__hss_kv_invoice_delivery" kid 
left join "__hss_sp_sales_orders" spso on spso.__destination_id = kid.order_id
left join "__hss_kv_sales_order" kvso on kvso.__source_id = kid.order_id
where kid.__id = @__id

-- fixture postgresql-b80e1941af260b3f1f5e
select * from (
  select distinct
    kvp.__id as __from_id,
    a.__id,
    a.__destination_id,
    a.attribute_name,
    a.attribute_value,
    aa.attribute_values,
    case when aa.__rn is null then 0 else aa.__rn end as __rn
  from "__hss_kv_product" kvp
  left join "__hss_kv_product_attrs" a on a.__source_id = kvp.__source_id
  left join (
    select
      p.__source_id as product_id,
      a.attribute_name,
      json_agg(distinct a.attribute_value)::text as attribute_values,
      ROW_NUMBER() OVER(
        PARTITION BY p.__source_id
        ORDER BY p.__source_id, a.attribute_name
      ) as __rn
    from "__hss_kv_product" p 
    left join  "__hss_kv_product_variant" v on v.master_product_id = p.__source_id
    left join "__hss_kv_product_attrs" a on a.product_id = v.variant_product_id
    group by p.__source_id, a.attribute_name
  ) aa on aa.product_id = kvp.id and aa.attribute_name = a.attribute_name
) s 
where s.__rn <= 3
order by s.__from_id, s.__rn

-- fixture postgresql-bb3896784f68cb4b7e2d
select 
  hkso.__destination_id  as shopify_order_id
from 
  "__hss_kv_sales_order_payment" kop 
join "__hss_kv_sales_order" hkso on hkso.__source_id = kop.__source_id
where hkso."__destination_id" != '{}'
and kop.__id = @__id

-- fixture postgresql-c382758f9d1703bbcb47
select 
  v.__id as __from_id, 
  p.*,
  l.line_item_price,
  l.line_item_sku                      as line_item_product_code,
  l.line_item_quantity,
  l.line_item_title,
  case when r.refund_line_item_line_item_quantity is not null then r.refund_line_item_line_item_quantity else '1' end as line_item_refund_quantity
from "__hss_sp_sales_orders" v
left join "__hss_sp_sales_order_lines" l on l.__source_id = v.__source_id
left join "__hss_sp_sales_order_refund_items" r on r.order_id = v.__source_id and r.refund_line_item_line_item_sku = l.line_item_sku
left join "__hss_kv_product_variant" p on p.variant_product_code = l.line_item_sku
where l.line_item_quantity::INTEGER > COALESCE (r.refund_line_item_line_item_quantity::INTEGER, 0)

-- fixture postgresql-cb589774a2dfccaf64c8
SELECT 
    t.__destination_id                        AS shopify_product_id
  FROM "**FixtureVariable1**" v
  JOIN "**FixtureVariable2**" t ON t.__source_id = v.__source_id
  WHERE v.__id = @__id

-- fixture postgresql-cb80239f6e971b3069bd
SELECT 
  __id,
  total_discounts                                 AS discount,
  shipping_address_province                       AS province,
  shipping_address_country                        AS country
FROM "__hss_sp_sales_orders"
where __id = @__id

-- fixture postgresql-cf191113884f75fa4ba9
select 
  case when so.__source_id is not null then so.__source_id else ko.__destination_id end as shopify_order_id
  from 
    "__hss_kv_sales_order_status" kos
  left join "__hss_kv_sales_order" ko on (ko.__source_id = kos.__source_id) 
  left join "__hss_sp_sales_orders" so on so.__destination_id = kos.__source_id
  where kos.__id = @__id

-- fixture postgresql-d41dc78a1bce32f0f26c
SELECT 
  __id,
  delivery_code                    as tracking_number
FROM "**FixtureVariable1**"
where __id = @__id

-- fixture postgresql-d6daee3ce3c885d6cbad
SELECT 
  __id,
  total_discounts                                 AS discount,
  shipping_address_province                       AS province,
  shipping_address_country                        AS country
FROM "**FixtureVariable1**"
where __id = @__id

-- fixture postgresql-dbe9bd4ddeb6eaf6dfbc
select 
  v.__id            as __from_id,
  p.__id,
  p.__id            as __destination_id
from "**FixtureVariable1**" v
left join "**FixtureVariable2**" p on p.__source_id = v.__source_id

-- fixture postgresql-e1d2b84108c228138f6f
SELECT 
  __id,
  variant_product_code                      AS sku,
  variant_product_reserved                  AS reserved,
  variant_product_on_hand          as on_hand
FROM "**FixtureVariable1**"
where __id = @__id

-- fixture postgresql-e81a0861f28863f86dc7
select 
  shopify_payment_method
from  "**FixtureVariable1**"
where kiotviet_payment_method = @payment_method
limit 1;

-- fixture postgresql-ebbd80b58b5ab34da89e
select 
  kos.__id as __from_id,
  ko.__id,
  case when so.__source_id is not null then so.__source_id else ko.__destination_id end as __destination_id
  from 
    "__hss_kv_sales_order_status" kos
  left join "__hss_kv_sales_order" ko on (ko.__source_id = kos.__source_id) 
  left join "__hss_sp_sales_orders" so on so.__destination_id = kos.__source_id

-- fixture postgresql-ed731111a7497898cba0
select 
  hkso.__destination_id  as shopify_order_id
from 
  "**FixtureVariable1**" kop 
join "**FixtureVariable2**" hkso on hkso.__source_id = kop.__source_id
where hkso."__destination_id" != '{}'
and kop.__id = @__id

-- fixture postgresql-ef0dc06f8a14c10d1376
select 
  id.__id as __from_id,
  case when spso.__id is not null then spso.__id else kvso.__id end as __id,
  case when spso.__source_id is not null then spso.__source_id else kvso.__destination_id end as __destination_id
from 
  "__hss_kv_invoice_delivery" id 
left join "__hss_sp_sales_orders" spso on spso.__destination_id = id.order_id
left join "__hss_kv_sales_order" kvso on kvso.__source_id = id.order_id

-- fixture postgresql-f331468fd5dd8b4ac593
select 
  shopify_category_id as id 
from "**FixtureVariable1**"
where kiotviet_category_id = @category_id
limit 1;

-- fixture postgresql-f50d42caa9bdad1cf170
SELECT 
  __id,
  customer_first_name                        AS first_name,
  customer_last_name                         AS last_name,
  case when customer_phone is not null then customer_phone else customer_default_address_phone end       AS phone,
  customer_email                             AS email,
  customer_default_address_address1          AS default_address_address1,
  customer_default_address_address2          AS default_address_address2
FROM "__hss_sp_sales_order_customers"
where __id = @__id

-- fixture postgresql-f5c981d7a5bd8fb7d1f7
SELECT
  so.__id as __from_id,
  soc.__destination_id as __destination_id,
  soc.__id as __id,
  soc.customer_phone                            as contact_number,
  soc.customer_email                            as email,
  soc.customer_first_name                       as first_name,
  soc.customer_last_name                        as last_name
FROM
   "**FixtureVariable1**" so
LEFT JOIN "**FixtureVariable2**" soc  ON soc.__source_id = so.__source_id

