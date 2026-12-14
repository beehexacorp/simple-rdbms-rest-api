-- fixture postgresql-01dc3a04a9fd8956b5f0
select 
  s.__id as __from_id,
  s.__id,
  t.test_customer_code as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.test_customer_code = s.code

-- fixture postgresql-027258a7401cb0e83e34
SELECT
  a.__id as __from_id,
  b.__id,
  b.__destination_id
FROM "__hss_sapo_omni_sales_orders_cancelled" a
LEFT JOIN "__hss_sapo_omni_sales_orders" b on a.id = b.id

-- fixture postgresql-035710f7a008b98dd5d4
SELECT 
  s.product_id                                                                  as sapo_product_id,
  s.id                                                                          as sapo_variant_id,
  s.sku                                                                         as sapo_sku,
  s.unit                                                                        as sapo_unit,
  p.ma_vt                                                                       as erp_ma_vt,
  p.dvt                                                                         as erp_dvt,
  p.ten_vt                                                                      as erp_ten_vt,
  p.ngay_tao                                                                    as created_at,
  p.ngay_sua                                                                    as updated_at,
  p.__pushed_notes                                                              as error_message,
  case when s.sku is null then 'fixture' else 'fixture' end                       as check_variant_existed,
  case when p.__destination_id is null then 'fixture' else
    case when p.__destination_id = '{}' then 'fixture' else
      'fixture' end end                                                as sync_status
  from "__hss_3s_products" p
  left join "__hss_sapo_omni_products" s on p.ma_vt = s.sku 
WHERE (s.id > @variant_id) AND (@created_at::text = '' AND @updated_at::text = '') AND p.__destination_id is null or (p.__destination_id is not null and p.__pushed_notes is not null)
ORDER BY s.id;

-- fixture postgresql-0497e179565e4d09b270
select 
  s.id as order_id,
  s.total,
  CAST((CAST(p.paid_amount AS FLOAT) - CAST(s.order_discount_amount AS FLOAT)) as varchar) as price_order,
  p.id,
  p.paid_amount,
  p.payment_method_id
from __hss_sapo_omni_sales_orders s
left join __hss_sapo_omni_sales_orders_prepayment p on s.id = p.order_id
where s.id = @order_id and p.payment_method_id != '1'

-- fixture postgresql-0562a41f840566e43d96
select count(*) as count
from "**FixtureVariable1**"
where 
  he_so::numeric = 1 and ma_vt = @ma_vt;

-- fixture postgresql-05cbc7b85c90dcac0ab0
select upper(translate(regexp_replace(@unit, 'fixture', '', 'fixture'),
  'fixture',
  'fixture')) as replacement_unit;

-- fixture postgresql-075de138b00560729318
select __destination_id
from "__hss_bravo_iteminventory"
where 
  id = @id and ma_khonhap = @ma_khonhap and ma_kho = @ma_kho

-- fixture postgresql-076d231246358b69bcab
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_bravo_item_request_receipt" s
left join "__hss_bravo_itemrequest" t on t.id = s.id

-- fixture postgresql-08180b380b3f50b2d663
select  
  hbir.__id as __from_id,
  hbird.__id,
  case when (hbp.lo_yn::numeric = 1) then  hbpld.__destination_id else hbird.ma_vt end as __destination_id
from 
"**FixtureVariable1**" hbir 
left join "**FixtureVariable2**" hbird on hbir.id = hbird.id 
left join "**FixtureVariable3**" hbp on hbp.ma_vt= hbird.ma_vt
left join "**FixtureVariable4**" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt  and (hbpld."__status" & (2|4)) = 0

-- fixture postgresql-089309ab676a0e0f33ce
select
  i.__id as id
from  "__hss_bravo_inventories" i
where i.__id = @inventory_id

-- fixture postgresql-08f594bdd37aa26b8753
select 
  i.__id as id  
from  "__hss_bravo_productsunit" i
where i.ma_vt = @ma_vt

-- fixture postgresql-090124b3fa12d5700049
select ma_lo from "**FixtureVariable1**" where ma_lo = @erp_lots_number  and ((ma_lo ~ '{}') or (POSITION('fixture' in ma_lo) > 0) or (POSITION('fixture' in ma_lo) > 0) or (LENGTH(ma_lo) > 30))

-- fixture postgresql-093925ff697f0c04d25e
select id
from "__hss_sapo_omni_stocktransfer"
where 
  code = @code
limit 1;

-- fixture postgresql-0948f1422d8723943afd
select * from (           
select  
  hbp2.ma_vt							as bravo_sku,
  hbi.so_luong						as bravo_qty,
  hbi.ma_kho							as bravo_location_id,
  hbp.ma_lo							as bravo_lots_number,
  hsold.lots_number					as sapo_lot_number,
  hbpu.dvt						    as bravo_unit,
  case when hsold.available is not null then  hsold.available else hsopi.on_hand end as sapo_qty,
  hsopi.unit						    as sapo_unit
from "__hss_bravo_inventories" hbi 
left join "__hss_bravo_products" hbp2 on hbp2.ma_vt = hbi.ma_vt 
left join "__hss_bravo_productsunit" hbpu on hbp2.ma_vt = hbpu.ma_vt and hbp2.dvt = hbpu.dvt 
left join "__hss_bravo_product_lotsdate" hbp on (hbi.ma_lo = hbp.ma_lo and hbi.ma_vt = hbp.ma_vt and  hbp."__status" != 33) or (hbi.ma_lo is null and hbi.ma_vt = hbp.ma_vt and  hbp."__status" != 33 )
left join "__hss_schema_lot_dates" hsld on hbi.ma_lo = hsld.erp_lots_number 
left join "__hss_schema_location" hsl on hbi.ma_kho = hsl.erp_location_id 
left join "__hss_sapo_omni_sapoomnilotsdatestock" hsold 
  on (hsold.location_id = hsl.sapo_omni_location_id) 
      and (hsold.variant_id = hbpu."__destination_id")
    and ((hsold.lots_number = hsld.trimmed_lots_number) or (hsold.lots_number = hbp.ma_lo))
left join "__hss_sapo_omni_products_inventory" hsopi on
      (hsopi.variant_id = hbpu."__destination_id") 
    and (hsl.sapo_omni_location_id = hsopi.location_id)) x
where x.sapo_qty != x.bravo_qty limit @limit

-- fixture postgresql-096ef4621de46362852f
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.ma_vt = s.ma_vt
and t.ma_kho = s.ma_kho
and (t.ma_lo = s.ma_lo or (t.ma_lo IS NULL and s.ma_lo IS NULL))
and (t.ngay_hh = s.ngay_hh or (t.ngay_hh IS NULL and s.ngay_hh IS NULL))

-- fixture postgresql-0a7b6a005d219eb68c01
select 
  s.__id as __from_id,
  s.__id,
  t.test_customer_code as __destination_id
from "__hss_sapo_omni_customers" s
join "__hss_schema_test_customers" t on t.test_customer_code = s.code

-- fixture postgresql-0b3a0f29657a532d7ecc
SELECT 
  v.__id as __from_id,
  p.__id,
  p.__destination_id as __destination_id
FROM __hss_bravo_product_lotsdate v
JOIN __hss_bravo_products p on v.ma_vt = p.ma_vt
WHERE p.lo_yn::numeric = 1

-- fixture postgresql-0c456f585773bf54135c
with sapo as (
  select
    s.id, s.code, s.__destination_id, s.__is_valid, s.__is_retry, s.location_id, ld.line_item_id, l.product_id, l.sku, l.unit, ld.lots_id,
    l.quantity::numeric * coalesce(l.pack_size_quantity::numeric,1) as ordered_qty, ld.lots_number as sapo_lots_number,
    ld.quantity::numeric as sapo_lots_qty,
    to_char(ld.expiration_date::timestamptz, 'fixture') as sapo_expired_date,
    sl.*
  from __hss_sapo_omni_salesorder s
  left join __hss_sapo_omni_salesorderline l on l.order_id = s.id and l.sku is not null  and (l.__destination_id is null or l.__destination_id != '{}')
  left join __hss_sapo_omni_salesorderlotsdate ld on ld.line_item_id = l.id
  left join __hss_schema_location sl ON s.location_id = sl.sapo_omni_location_id
  ),
  bravo as (
    select
      sl.sapo_omni_location_id as location_id, p.__destination_id as product_id,
      p.ma_vt as sku, p.dvt as unit, l.__destination_id as lots_id,
      l.ma_lo as bravo_lots_number,
      coalesce(i.so_luong::numeric, 0) as bravo_lots_qty,
      i.*
    from __hss_bravo_products p
    left join __hss_bravo_product_lotsdate l on l.ma_vt = p.ma_vt
    left join __hss_bravo_inventories i on i.ma_vt = p.ma_vt and i.ma_lo = l.ma_lo
    left join __hss_schema_location sl on sl.erp_location_id = i.ma_kho
  )
  select
    bravo_sku as sku,
    bravo_unit as unit,
    bravo_lots_number as lots_number,
    bravo_location_id as location_id,
    bravo_lots_qty::varchar as bravo_lots_qty,
    array_to_string(array[
        case when s.lech_ton then concat ('fixture', bravo_sku, 'fixture', sum(ordered_qty) - bravo_lots_qty, 'fixture') end,
        case when s.lech_kho then concat ('fixture', bravo_lots_number, 'fixture', sapo_expired_date , ')', 'fixture' , sum(ordered_qty), 'fixture',  bravo_sku, 'fixture') end
    ], E'fixture', null) as report_issues,
    sum(ordered_qty)::varchar as ordered_qty
from (
select
  sapo.*,
  sapo.ordered_qty > bravo.bravo_lots_qty as lech_ton,
  sapo.sapo_expired_date != bravo.ngay_hh as lech_kho,
  bravo.bravo_lots_number, bravo.unit as bravo_unit, bravo.sku as bravo_sku, bravo.bravo_lots_qty, bravo.ngay_hh as bravo_expired_date, bravo.ma_kho as bravo_location_id
from sapo
left join bravo on bravo.location_id = sapo.location_id
    and bravo.product_id = sapo.product_id
    and bravo.lots_id = sapo.lots_id
where
  sapo.__destination_id is null
  and sapo.__is_retry = true
  and sapo.__is_valid = true
  and (sapo.ordered_qty > bravo.bravo_lots_qty or sapo.sapo_expired_date != bravo.ngay_hh)
) as s
group by s.sku, s.unit, s.bravo_sku, s.bravo_unit, s.bravo_lots_number, s.bravo_lots_qty, s.bravo_location_id, s.lech_kho, s.lech_ton, s.sapo_expired_date
limit @__limit

-- fixture postgresql-0de00a1d186520e6403b
SELECT
  T0.__id as __from_id,
  T0.__id,
  T1.erp_location_id as __destination_id,
  T1.erp_location_id as source_location,
  T2.erp_location_id as destination_location,
  T0.total_quantity
FROM __hss_sapo_omni_stock_transfer T0
LEFT JOIN __hss_schema_location T1 on T0.source_location_id = T1.sapoomni_location_id
LEFT JOIN __hss_schema_location T2 on T0.destination_location_id = T2.sapoomni_location_id

-- fixture postgresql-0ed6040a78fe625abf95
SELECT 
          p.__destination_id              AS product_id,
          p.ten_vt                        AS ten_vt
        FROM **FixtureVariable1** v
        JOIN **FixtureVariable2** p on v.ma_vt = p.ma_vt
        where v.__id = @__id

-- fixture postgresql-0f70cc87a52aaa32b144
select 
  s.__id             as __from_id,
  s.__id,
  t.replacement_unit               as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.unit = s.dvt

-- fixture postgresql-0fa07112861715da0099
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_negativeinventory"
order by __updated_at desc
limit 1;

-- fixture postgresql-103c44b4c2eb71c38730
select 
  s.__id                  as __from_id,
  s.__id,
  t.sapo_omni_location_id as __destination_id
from "__hss_bravo_inventories" s
left join "__hss_schema_location" t on t.erp_location_id = s.ma_kho
where t.allowed_stock_sync = '1'

-- fixture postgresql-120976756352f33765d1
SELECT
  p.__id as __from_id,
  p.__id,
  p.loai_thuoc,
  c.sapo_category_id
FROM __hss_3s_products p
LEFT JOIN __hss_schema_product_categories c on p.loai_thuoc = c.erp_loai_thuoc

-- fixture postgresql-1231ba50d63e463fe717
select to_char(p.updated_at::timestampz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** p
order by p.updated_at desc
limit 1;

-- fixture postgresql-13065563c4e048caedd2
select
  case
    when (nullif(s.completed_on::text, '')::timestamptz at time zone 'fixture')::date
      < (now() at time zone 'fixture')::date
    then '1'
    else '1'
  end as is_outdated
from "__hss_sapo_omni_salesorder" s
where s.__source_id = @id
limit 1;

-- fixture postgresql-165e63489f9daf271b50
SELECT
    l.erp_location_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" l on s.location_id = l.sapo_omni_location_id
LEFT JOIN "**FixtureVariable3**" pc on pc.key = 'fixture'
WHERE l.allowed_order_sync::numeric = 1 and lower(l.type) = lower(pc.value) and s.__id = @__id

-- fixture postgresql-1872436b55d4589c372f
SELECT 
  v.ma_vt                         AS ma_vt,
  v.dvt                           AS dvt,
  v.ten_dvt                       AS ten_dvt,
  v.he_so                         AS he_so
FROM **FixtureVariable1** v
where exists (
  select 1 
  from **FixtureVariable2** c 
  where 
    c.ma_vt = v.ma_vt
    and c.dvt = v.dvt
    and c.__id = @__id
)

-- fixture postgresql-18ef4d8a04082dcd9378
select r.order_code as order_code
from __schema_resync_order r
where 
  r.order_code = @order_code
limit 1;

-- fixture postgresql-198ea62265aba4f98188
select 
    lot.lots_dates, 
    lot.quantity,
    lot.lo_yn,
    hsop.id                      as variant_id,
    hsop.product_id
  from "__hss_bravo_iteminventory" hbir 
  left join ( select 
      l.id, 
      l.ma_vt, 
      l.lo_yn,
      sum(l.so_luong::numeric) as quantity,
      json_agg(json_build_object('fixture', l.__destination_id, 'fixture', l.lots_number, 'fixture', l.so_luong)) as lots_dates 
    from 
      (select distinct 
        hbird.ma_vt, 
        hbird.ma_lo, 
        hbird.so_luong, 
        hbpld.__destination_id, 
        hbird.id,
        hbp.lo_yn,
        case when ldms.trimmed_lots_number is not null then ldms.trimmed_lots_number else hbpld.ma_lo end as lots_number
      from "__hss_bravo_iteminventorydetail" hbird 
      left join "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt 
      left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo  = hbpld.ma_lo
      left join "__hss_schema_lot_dates" ldms on ldms.erp_lots_number = hbpld.ma_lo ) l 
    group by l.ma_vt, l.id, l.lo_yn) lot on hbir.id = lot.id 
  left join "__hss_sapo_omni_products" hsop on hsop.sku = lot.ma_vt  and (hsop.__status & 2) = 0 and (hsop.__status & 4) = 0
  where hbir.__id = @__id

-- fixture postgresql-19f910fc96c23ec75de0
select
  hbi.__id as __from_id,
  hbi.__id,
  hbi.ma_vt as __destination_id
from "__hss_bravo_inventories" hbi 
where exists( select vs.ma_vt from __hsr_variantstock vs where vs.ma_vt = hbi.ma_vt and vs.ma_kho = hbi.ma_kho)

-- fixture postgresql-1ad0b377d9b86cd2119a
select 
  s.__id  as __from_id,
  t.__id,
  t.__destination_id
from "__hss_bravo_onlineorder" s
left join "__hss_sapoomni_onlineorders" t on s.so = t.code

-- fixture postgresql-1bb524e2e0a5028b55bc
select c.modified_on as modified_date 
  from "**FixtureVariable1**" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-1ca4b70752c207d8741d
select 
  s.__id                            as __from_id,
  t.__id,
  t.product_id                      as __destination_id
from "__hss_sapoomni_sapoomnivitualproductinventory" s
left join "__hss_spo_clean_error_online_inventories" t on t.variant_id = s.id and t.product_id = s.product_id

-- fixture postgresql-1d1a78f02248b7ec2f5c
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_variantstock"
order by __updated_at desc
limit 1;

-- fixture postgresql-1d9dc3208d5403f7144d
select trimmed_lots_number  from "__hss_schema_lot_dates" where erp_lots_number = @erp_lots_number

-- fixture postgresql-1e3cc7bf34bccb1c4393
select 
  s.__id  as __from_id,
  case when s.ma_lo is null and (p.lo_yn::numeric = 0) then p.__id else
    case when s.ma_lo is not null and (p.lo_yn::numeric = 1) then t.__id else  null end end as __id,
  case when s.ma_lo is null and (p.lo_yn::numeric = 0) then p.__destination_id else 
    case when s.ma_lo is not null and (p.lo_yn::numeric = 1) then t.__destination_id else null end end as __destination_id
from "__hss_bravo_inventories" s
left join "__hss_bravo_product_lotsdate" t on s.ma_lo = t.ma_lo and s.ngay_hh = t.ngay_hh and s.ma_vt = t.ma_vt
left join "__hss_bravo_products" p on s.ma_vt = p.ma_vt

-- fixture postgresql-1eb5689f30c1e7cb5d91
select
      s.__id,
      s.__id as __from_id,
      p.payment_method_id as __destination_id
    from __hss_sapo_omni_salesorder s
    left join __hss_sapo_omni_salesorderpayment p on s.id = p.order_id 
    left join __hss_schema_prepayment_method m on p.payment_method_id = m.sp_method_id

-- fixture postgresql-1ff1791a833d66b31420
SELECT
  s.__id as __from_id,
  s.__id,
  s.__destination_id,
  s.ma_vt,
  s.erp_ma_kho,
  p.lo_yn,
  s.erp_ma_lo
FROM __hss_stock_miss_matched s
LEFT JOIN __hss_3s_products p on s.ma_vt = p.ma_vt

-- fixture postgresql-205f9f9094573c39c61d
select 
  s.__id                  as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_bravo_onlinesalesorderupdatetrackings" s
left join "__hss_sapoomni_onlineorders" t on t.__source_id = s.__source_id

-- fixture postgresql-22d26b8aebb6cf89711b
select 
  s.__id as __from_id,
  s.__id,
  t.test_item_id as __destination_id
from "__hss_bravo_productsunit" s
join "__hss_schema_test_items" t on t.test_item_id = s.ma_vt

-- fixture postgresql-22f56b884ff32a11aa9e
select 
	u.ma_vt                           as ma_vt, 
	u.dvt                           as dvt,
  hsp.ten_vt                       as ten,
	u.he_so                           as he_so,
  u.ngay_sua                        as ngay_sua,
	(p.gia_1::numeric * u.he_so::numeric)::varchar as gia_de_xuat,
	pp.gia as gia_thuc_te
from 
	__hss_bravo_productsunit u left join 
(select 
	ma_vt, 
	dvt,
	gia,
	he_so,
	round(gia::numeric /he_so::numeric)  as gia_1 
from __hss_bravo_products_price) p on u.ma_vt = p.ma_vt
left join __hss_bravo_products_price pp on u.ma_vt = pp.ma_vt and u.dvt = pp.dvt
join "__hss_bravo_products" hsp on hsp.ma_vt = u.ma_vt
where pp.gia is null and p.gia_1 is null
and (u.ngay_sua >= @updated_at or @update_at = '') and u.ma_vt is not null 
order by u.ma_vt, u.ngay_sua

-- fixture postgresql-23ccabe0d656fcad6d65
select distinct
  s.__id as __from_id,
  s.__id,
  l.id as line_item_id,
  CASE
    WHEN POSITION('_' IN l.sku) > 0 THEN
      SUBSTRING(l.sku FROM 1 FOR POSITION('_' IN l.sku) - 1)
    ELSE
      l.sku
  END AS __destination_id,
  s.note,
  s.order_discount_amount,
  (s.total::numeric + s.order_discount_amount::numeric - coalesce(s.delivery_fee_fee::numeric, 0))::varchar as price_order,
  l.discount_rate::numeric/100 as discount_rate,
  l.discount_value::numeric * l.quantity ::numeric as discount_value,
  case when lmp.erp_lots_number is not null then lmp.erp_lots_number else 
  case when ld.lots_number = pld.ma_lo_ht then pld.ma_lo else  ld.lots_number end end as lots_number,
  s.code, 
  l.sku,
  ld.quantity as lots_quantity,
  to_date(ld.expiration_date, 'fixture')::varchar as expiration_date,
  l.quantity as line_quantity,
  coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) should_convert_unit,
  case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
          ld.quantity::numeric
      else 
        case
          when ld.quantity is null and l.pack_size_quantity is null then l.quantity::numeric
          when ld.quantity is null and l.pack_size_quantity is not null then l.quantity::numeric
          when ld.quantity is not null and l.pack_size_quantity is null then ld.quantity::numeric
          else ld.quantity::numeric / l.pack_size_quantity::numeric end
      end as sales_quantity,
  l.pack_size_quantity,
  l.line_amount,
  case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
        (l.price::numeric / l.pack_size_quantity::numeric)::varchar
      else
        l.price
      end as sales_unit_price,
    case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
      	(l.price::numeric * ld.quantity::numeric / l.pack_size_quantity::numeric)
      else
        case
          when ld.quantity is null and l.pack_size_quantity is null then l.quantity::numeric * l.price::numeric
          when ld.quantity is null and l.pack_size_quantity is not null then l.quantity::numeric * l.price::numeric
          when ld.quantity is not null and l.pack_size_quantity is null then ld.quantity::numeric * l.price::numeric
          else (ld.quantity::numeric / l.pack_size_quantity::numeric) * l.price::numeric end
      end as sales_price,
    case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
        bp.dvt
      else
        l.unit
      end as sales_unit
from __hss_sapoomni_onlineorders s
left join __hss_sapo_omni_salesorderline l on l.order_id = s.id
  and l.sku is not null and (l.__destination_id is null or l.__destination_id != '{}')
left join __hss_sapo_omni_salesorderlotsdate ld on ld.line_item_id = l.id and l.product_type != 'fixture'
left join __hss_bravo_product_lotsdate pld on ld.lots_id = pld.__destination_id and  (pld."__status" & (2|4)) = 0 
left join __hss_schema_lot_dates lmp on ld.lots_number = lmp.trimmed_lots_number
left join __hss_bravo_products bp on pld.ma_vt = bp.ma_vt
LEFT JOIN __hss_schema_location sl ON s.location_id = sl.sapo_omni_location_id 
where s.__id = @__id

-- fixture postgresql-2495cf01417d900375ae
select id
from "**FixtureVariable1**"
where 
  code = @code
limit 1;

-- fixture postgresql-25e635c599fd1d0b5321
select 
      hbir.__id as __from_id,
      hbird.__id,
      hbp.__destination_id
    from "**FixtureVariable1**" hbir 
    left join  "**FixtureVariable2**" hbird on hbir.id = hbird.id and hbird.ma_kho = hbir.ma_kho and hbird.ma_khonhap = hbir.ma_khonhap
    left join  "**FixtureVariable3**" hbp on hbird.ma_vt = hbp.ma_vt 
    left join  "**FixtureVariable4**" sp on hbp.__destination_id = sp.product_id and (sp.__status & 2) = 0 and (sp.__status & 4) = 0

-- fixture postgresql-2660c36d90dbec0df9cc
SELECT 
  v.bravo_order_status                        
FROM "__hss_spo_bravo_status_mappings" v
where v.sapo_order_status = @status

-- fixture postgresql-280d2ea437509feee9ed
select 
      hbir.__id as __from_id,
      hbird.__id,
      hbp.__destination_id
    from "**FixtureVariable1**" hbir 
    left join  "**FixtureVariable2**" hbird on hbir.id = hbird.id and hbir.ma_kho = hbird.ma_kho
    left join  "**FixtureVariable3**" hbp on hbird.ma_vt = hbp.ma_vt 
    left join  "**FixtureVariable4**" sp on hbp.__destination_id = sp.product_id and (sp.__status & 2) = 0 and (sp.__status & 4) = 0

-- fixture postgresql-285615b95107ab0d2a3f
update __hss_3s_product_stocks_v2
set __status = 1
where ma_vt = @ma_vt and ma_kho = @ma_kho and ma_lo = @ma_lo
returning CONCAT(ma_vt, '_', ma_kho, '_', ma_lo);

-- fixture postgresql-28602f43a6d46f41e4c6
select 
  hbp.lo_yn,
  hbp.__destination_id as product_id,
  hbpu."__destination_id" as variant_id,
  hbi.so_luong   as quantity,
  hbpld.__destination_id as lots_id
  from "__hss_bravo_inventories"  hbi 
left join "__hss_bravo_products" hbp on hbi.ma_vt = hbp.ma_vt 
left join "__hss_bravo_productsunit" hbpu on (hbp.ma_vt = hbpu.ma_vt and hbp.dvt = hbpu.dvt)
left join "__hss_bravo_product_lotsdate" hbpld on hbi.ma_lo = hbpld.ma_lo 
where hbi.__id = @__id

-- fixture postgresql-28fb3480d4310acf1a98
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__source_id = s.__source_id
  and coalesce(t.__destination_id, '') <> '{}'

-- fixture postgresql-297785fa1a2d5ead1c74
select 
  s.__id as __from_id,
  s.__id,
  t.test_item_id as __destination_id
from "__hss_bravo_products" s
join "__hss_schema_test_items" t on t.test_item_id = s.ma_vt

-- fixture postgresql-29804271d9ff38694fcf
select 
    lot.lots_dates, 
    lot.quantity,
    lot.lo_yn,
    lot.variant_id,
    lot.product_id
  from "__hss_bravo_itemrequest" hbir 
  left join ( select 
      l.id, 
      l.ma_vt, 
      l.lo_yn,
      l.ma_kho,
      l.product_id,
      l.variant_id,
      sum(l.so_luong::numeric) as quantity,
      json_agg(json_build_object('fixture', l.lots_id, 'fixture', l.so_luong)) as lots_dates 
    from 
      (select distinct 
        hbird.ma_vt, 
        hbird.ma_lo,
        hbp.__destination_id as product_id,
        hbp2.__destination_id as variant_id,
        hbpld.__destination_id as lots_id, 
        hbird.id,
        hbp.lo_yn,
        hbird.ma_kho,
        (hbird.so_luong::numeric) as so_luong
      from "__hss_bravo_item_request_detail" hbird 
      left join "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt
      left join "__hss_bravo_productsunit" hbp2 on hbp.ma_vt = hbp2.ma_vt and hbird.dvt = hbp2.dvt
      left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo  = hbpld.ma_lo and  hbird.ma_vt = hbpld.ma_vt and hbpld.ngay_hh = hbird.ngay_hh) l 
    group by l.ma_vt, l.id, l.lo_yn, l.ma_kho, l.product_id, l.variant_id) lot on hbir.id = lot.id and hbir.ma_kho = lot.ma_kho
  where hbir.__id = @__id

-- fixture postgresql-2995cc75ecffa0e0616d
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from **FixtureVariable1** _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-2d20bae337b55c85d24c
select 
  s.id as order_id,
  s.total,
  CAST((CAST(s.total AS FLOAT) + CAST(s.order_discount_amount AS FLOAT)) as varchar) as price_order,
  p.id,
  CAST((CAST(p.paid_amount AS FLOAT) + CAST(s.order_discount_amount AS FLOAT)) as varchar) as paid_amount,
  p.payment_method_id,
  p.paid_amount
from __hss_sapo_omni_sales_orders s
left join __hss_sapo_omni_sales_orders_prepayment p on s.id = p.order_id
where s.id = @order_id and p.payment_method_id = '1'

-- fixture postgresql-2e339e8b5ae897efae44
select 
    s.__id as __from_id,
    s.__id,
    CASE
      WHEN POSITION('_' IN l.sku) > 0 THEN
        SUBSTRING(l.sku FROM 1 FOR POSITION('_' IN l.sku) - 1)
      ELSE
        l.sku
    END AS __destination_id,
    s.note,
    (s.total::numeric + s.order_discount_amount::numeric)::varchar as price_order,
    l.discount_rate::numeric/100 as discount_rate,
    l.discount_value::numeric * l.quantity ::numeric as discount_value,
    case when lmp.erp_lots_number is not null then lmp.erp_lots_number else  ld.lots_number end as lots_number,
    s.code, l.sku, l.product_name,
    coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) as should_convert_unit,
    ld.quantity as lots_quantity,
    to_date(ld.expiration_date, 'fixture') as expiration_date,
    l.quantity as line_quantity,
    l.pack_size_quantity,
    l.line_amount,
    case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
          ld.quantity::numeric
      else 
        case
          when ld.quantity is null and l.pack_size_quantity is null then l.quantity::numeric
          when ld.quantity is null and l.pack_size_quantity is not null then l.quantity::numeric
          when ld.quantity is not null and l.pack_size_quantity is null then ld.quantity::numeric
          else ld.quantity::numeric / l.pack_size_quantity::numeric end
      end as sales_quantity,
    case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
        p.gia
      else
        l.price
      end as sales_unit_price,
    case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
        p.gia::numeric * ld.quantity::numeric
      else
        case
          when ld.quantity is null and l.pack_size_quantity is null then l.quantity::numeric * l.price::numeric
          when ld.quantity is null and l.pack_size_quantity is not null then l.quantity::numeric * l.price::numeric
          when ld.quantity is not null and l.pack_size_quantity is null then l.quantity::numeric * l.price::numeric
          else (ld.quantity::numeric / l.pack_size_quantity::numeric) * l.price::numeric end
      end as sales_price,
    case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
        p.dvt
      else
        l.unit
      end as sales_unit,
      p.dvt,
    s.status, s.total, s.total_tax, s.total_discount, l.discount_amount, l.tax_amount
  from __hss_sapo_omni_salesorder s
  left join __hss_sapo_omni_salesorderline l on l.order_id = s.id
    and l.sku is not null and (l.__destination_id is null or l.__destination_id != '{}')
  left join __hss_sapo_omni_salesorderlotsdate ld on ld.line_item_id = l.id
  left join __hss_schema_lot_dates lmp on ld.lots_number = lmp.trimmed_lots_number
  left join (
    select ma_vt, dvt, gia, row_number() over (partition by ma_vt order by gia::numeric) as __rn
    from __hss_bravo_products_price pp
    where __is_valid and __destination_id is not null and __destination_id != '{}' and __destination_id is distinct from '{}' and __destination_id is distinct from '{}'-- fixture
    ) as p
    on p.ma_vt = replace(l.sku, concat('_', l.unit), '') and p.__rn = 1
  LEFT JOIN __hss_schema_location sl ON s.location_id = sl.sapo_omni_location_id  
  where s.__id = @__id 
  order by s.code, l.sku, ld.expiration_date

-- fixture postgresql-2e9544997781d63d802d
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from "__hss_bravo_itemrequest" _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-2edf84812a6135052182
select
  p.ngay_sua as updated_at
from __hss_bravo_salesorders p
order by p.ngay_sua desc
limit 1;

-- fixture postgresql-2f9eacb689b39d46a5e8
update __hss_3s_products_price
set __status = __status | 1
where __source_id = @erp_code

-- fixture postgresql-3088d272b86612810280
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sapo_omni_stock_transfer _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-30da21e1410d51593d26
SELECT
  s.__id as __from_id,
  s.__id,
  s.__destination_id,
  s.ma_vt,
  s.ma_kho,
  s.ton,
  p.lo_yn,
  s.ma_lo
FROM __hss_3s_product_stocks_v2 s
LEFT JOIN __hss_3s_products p on s.ma_vt = p.ma_vt

-- fixture postgresql-30e7d6963035591e9cf9
select  
  hbir.__id as __from_id,
  hbird.__id,
  case when (hbp.lo_yn::numeric = 1) then  hbpld.__destination_id else hbird.ma_vt end as __destination_id
from 
"__hss_bravo_iteminventory" hbir 
left join "__hss_bravo_iteminventorydetail" hbird on hbir.id = hbird.id and hbird.ma_kho = hbir.ma_kho and hbird.ma_khonhap = hbir.ma_khonhap
left join "__hss_bravo_products" hbp on hbp.ma_vt = hbird.ma_vt
left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt and (hbpld."__status" & (2|4)) = 0

-- fixture postgresql-311b16cc80c07ce5618a
with sapo as (
  select s.id, s.code, s.__destination_id, s.__is_valid, s.__is_retry, s.location_id, ld.line_item_id, l.product_id, l.sku, l.unit, ld.lots_id, 
    l.quantity::numeric * coalesce(l.pack_size_quantity::numeric,1) as ordered_qty, ld.lots_number as sapo_lots_number, 
    ld.quantity::numeric as sapo_lots_qty
  from __hss_sapo_omni_salesorder s
  left join __hss_sapo_omni_salesorderline l on l.order_id = s.id and l.sku is not null  and (l.__destination_id is null or l.__destination_id != '{}')
  left join __hss_sapo_omni_salesorderlotsdate ld on ld.line_item_id = l.id
  left join __hss_schema_location sl ON s.location_id = sl.sapo_omni_location_id 
),
bravo as (
  select sl.sapo_omni_location_id as location_id, p.__destination_id as product_id, 
  p.ma_vt as sku, p.dvt as unit, l.__destination_id as lots_id, l.ma_lo as bravo_lots_number,
  coalesce(i.so_luong::numeric, 0) as bravo_lots_qty, l.ngay_hh as expired_date,
  i.*
  from __hss_bravo_products p
  left join __hss_bravo_product_lotsdate l on l.ma_vt = p.ma_vt
  left join __hss_bravo_inventories i on ( i.ma_vt = p.ma_vt and i.ma_lo = l.ma_lo ) or (i.ma_vt = p.ma_vt and p.lo_yn::numeric = 0)
  left join __hss_schema_location sl on sl.erp_location_id = i.ma_kho
)
  select 
    sapo.code           as sapo_order_code,
    sapo.location_id    as sapo_location_id,
    sapo.unit           as sapo_unit,
    bravo.unit           as bravo_unit,
    sapo.line_item_id                 as sapo_line_item_id,
    sapo.sapo_lots_number             as sapo_lots_number,
    sapo.sapo_lots_qty::varchar       as sapo_lots_qty,
    bravo.bravo_lots_number           as bravo_lots_number, 
    bravo.bravo_lots_qty::varchar     as bravo_lots_qty, 
    bravo.expired_date  as expired_date,
    bravo.ma_vt         as bravo_sku,
    bravo.ma_kho              as bravo_location_id
  from sapo
  left join bravo on 
    bravo.location_id = sapo.location_id 
    and bravo.product_id = sapo.product_id
    and bravo.lots_id = sapo.lots_id
  where sapo.__destination_id is null and sapo.__is_retry = true and sapo.__is_valid = true
  and sapo.ordered_qty > bravo.bravo_lots_qty  limit @__limit

-- fixture postgresql-31207edd903ec8cb2430
select 
    hbir.__destination_id as sapo_purchase_order_id,
    lot.lots_dates, 
    lot.item_quantity as accepted_quantity,
    lot.line_item_id,
    lot.item_product_type
  from "__hss_bravo_item_request_receipt"  hbirr 
  join "__hss_bravo_itemrequest" as hbir on hbir.__source_id = hbirr.__source_id and hbirr.ma_kho = hbir.ma_kho
  left join ( select 
      l.item_id as line_item_id,
      l.purchase_order_id,
      l.item_product_type,
      l.item_quantity,
      json_agg(json_build_object('fixture', l.lots_id, 'fixture', l.so_luong)) as lots_dates 
    from 
      (select distinct 
        hbird.item_id,
        hbird.item_product_type, 
        hbird.purchase_order_id,
        hbird.item_quantity,
        srld.lots_quantity    as so_luong, 
        srld.lots_id
      from "__hss_sapo_omni_purchaseorderline"  hbird 
      left join "__hss_sapo_omni_purchaseorder_lotsdate" srld on srld.item_id = hbird.item_id) l 
      group by l.purchase_order_id, l.item_id, l.item_quantity, l.item_product_type) lot on hbir.__destination_id = lot.purchase_order_id
  where hbirr.__id = @__id

-- fixture postgresql-313598ff3b5f9b307413
select 
  s.__id as __from_id,
  d.__id,
  t.test_item_id as __destination_id
from "__hss_bravo_itemissues" s
join  "__hss_bravo_item_issues_detail_" d on s.id = d.id 
left join "__hss_schema_test_items" t on t.test_item_id = d.ma_vt

-- fixture postgresql-3159c7b8bc6dca5235e6
select 
  s.__id as __from_id,
  d.__id,
  t.test_item_id as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" d on s.id = d.id 
left join "**FixtureVariable3**" t on t.test_item_id = d.ma_vt

-- fixture postgresql-31821022138159573b3b
SELECT 
  v.__id as __from_id,
  p.__id,
  u.__destination_id as __destination_id
FROM **FixtureVariable1** v
JOIN **FixtureVariable2** p on v.ma_vt = p.ma_vt
JOIN **FixtureVariable3** u on u.ma_vt = p.ma_vt and u.dvt = p.dvt
WHERE u.__destination_id != '{}'
AND  u.__destination_id != '{}'

-- fixture postgresql-3186fd4c9973f001d8d0
SELECT
  s.__id as __from_id,
  s.__id,
  e.erp_employee_id as __destination_id,
  e.erp_employee_id
FROM __hss_sapo_omni_sales_orders s
LEFT JOIN __hss_schema_employee e on s.location_id = e.sapo_location_id

-- fixture postgresql-318df2cb2800da1f7945
select 
  hbp.lo_yn,
  hbp.__destination_id as product_id,
  hbpu."__destination_id" as variant_id,
  hbi.so_luong as quantity,
  hbpld.__destination_id as lots_id,
  l.sapo_omni_location_id as location_id
  from "**FixtureVariable1**"  hbi 
left join "**FixtureVariable2**" hbp on hbi.ma_vt = hbp.ma_vt 
left join "**FixtureVariable3**" hbpu on (hbp.ma_vt = hbpu.ma_vt and hbp.dvt = hbpu.dvt)
left join "**FixtureVariable4**" hbpld on 
  (hbi.ma_lo = hbpld.ma_lo)
  and (hbp.ma_vt = hbpld.ma_vt)
  and (hbpld."__status" != 33)
  and (hbi.ngay_hh = hbpld.ngay_hh)
join "**FixtureVariable5**" l on hbi.ma_kho = l.erp_location_id
where hbi.__id = @__id

-- fixture postgresql-32ee6cd068dfca871111
SELECT
  r.ma_vt as id,
  r.ma_vt,
  r.erp_ton,
  r.erp_ma_lo,
  r.erp_ma_kho,
  r.sync_status,
  r.do_lech_ton,
  r.status
FROM __hss_report_inventory_lost_dates r
WHERE
  r.status = 'fixture'
LIMIT 100

-- fixture postgresql-332b0a13aba498d15761
select 
  sps.ma_vt,
  sps.ma_lo, 
  sps.ma_kho
from "**3SProductStocksTableName**" sps
join "**3SProductsTableName**" hsp on sps.ma_vt = hsp.ma_vt
join "**FixtureVariable1**" hsl on sps.ma_kho = hsl.erp_location_id 
join "**FixtureVariable2**" pv 
on  hsp."__destination_id"  = pv.product_id 
  and hsl.sapoomni_location_id = pv.location_id 
  and REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(pv.lots_number, 'fixture', '-'),'fixture',' '),'fixture','/'),'fixture','.'),'fixture','fixture') = sps.ma_lo
where (sps.ton::numeric - pv.available::numeric) != 0
limit {{ fixture_value }}

-- fixture postgresql-352994ca268691a76eaf
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from "__hss_bravo_itemissues" _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-35df9ff754a37b267758
select 
  o.id                             as sapo_order_id,
  o.code                           as sapo_order_code, 
  o.completed_on                   as sapo_completed_order,  
  o.status                         as sapo_order_status,
  o.erp_location_id                    as location_code,
  o.total                          as sapo_order_total,
  o.bravo_order_total::varchar              as bravo_order_total,
  o.deviation::varchar 				as deviation
  from 
(select 
    hsoso.id,
    hsoso.code, 
    hsoso.completed_on,  
    hsoso.status,
    l.erp_location_id,
    hsoso.total,
    bsl.bravo_order_total,
    hsoso.total::numeric - bsl.bravo_order_total as deviation
from "__hss_sapo_omni_salesorder" hsoso 
join "__hss_schema_location" l on hsoso.location_id = l.sapo_omni_location_id 
join "__hss_bravo_salesorders" b on hsoso.code = b.so_bill
join ( select bl.so_bill, sum(bl.tien::numeric + bl.tien_thue::numeric) as bravo_order_total  
from __hss_bravo_salesorderlines bl group by bl.so_bill) bsl on bsl.so_bill = hsoso.code)
o
where o.deviation != 0
and (@updated_at = '' or o.completed_on > @updated_at)
order by o.completed_on

-- fixture postgresql-37627d07aab95395e769
SELECT
  l.erp_location_id
FROM "__hss_spo_bravo_onlinesalesorderstatuses" s
LEFT JOIN "__hss_schema_location" l on s.location_id = l.sapo_omni_location_id
LEFT JOIN "schema_profile_config" pc on pc.key = 'fixture'
WHERE l.allowed_order_sync::numeric = 1 and lower(l.type) = lower(pc.value) and s.__id = @__id

-- fixture postgresql-3776cf057957e5d10bf3
select 
  s.__id as __from_id,
  s.__id,
  t.test_item_id as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.test_item_id = s.ma_vt

-- fixture postgresql-37a1c35a002cadc3ae2b
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_3s_product_stocks_v2 _
where _.ngay_sua is not null and _.ngay_sua != ''
order by _.ngay_sua desc
limit 1;

-- fixture postgresql-38842c259bb6665a1d35
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_bravo_online_sales_order_deliverings" s
left join "__hss_spo_bravo_onlinesalesorderupdatetrackings" t on t.__source_id = s.__source_id

-- fixture postgresql-38b34edd2ebb336d4157
INSERT INTO 
"__hss_schema_lot_dates" (erp_lots_number, trimmed_lots_number)
VALUES
  (@erp_lots_number, @trimmed_lots_number)
ON CONFLICT (erp_lots_number) DO NOTHING;
SELECT 1;

-- fixture postgresql-39b424989f070663591f
select 
  sop.product_id,
  sop.id,
  sop.sku,
  sop.price,
  sop.packsize_quantity,
  sop.packsize_root_id,
  case when p.__destination_id is not null then 'fixture' else 'fixture' end as status,
  p.__source_id as erp_product_code
from __hss_sapo_omni_products sop
left join __hss_3s_products p on REPLACE(REPLACE(REPLACE(sop.sku, 'fixture', ''), 'fixture', ''), 'fixture', '') = p.__source_id
where sop.packsize::boolean = false and (sop.sku LIKE 'fixture' or sop.sku LIKE 'fixture' or sop.sku LIKE 'fixture')

-- fixture postgresql-39cbe712d84b884b09fe
select sapo_completed_order
from "**FixtureVariable1**"
order by sapo_completed_order desc
limit 1;

-- fixture postgresql-3ba2cd465101eb48c106
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on
from "__hss_spo_order_sources" _
where _.modified_on is not null and _.modified_on != ''
order by _.modified_on desc
limit 1;

-- fixture postgresql-3d3647a0af5b0434a189
SELECT 
  v.__destination_id as tf_stock_adjustment_destination_id
FROM "__hss_bravo_inventories" v
where v.ma_vt = @ma_vt
and v.ma_kho = @ma_kho
and (v.ma_lo = @ma_lo or (v.ma_lo IS NULL and @ma_lo IS NULL))
and (v.ngay_hh = @ngay_hh or (v.ngay_hh IS NULL and @ngay_hh IS NULL))

-- fixture postgresql-3dbd6e44d3c7df2485dd
select 'fixture' as key, to_char(now(), 'fixture') as time_value

-- fixture postgresql-3e42a1e69354915efa3f
select 
  s.__id          as __from_id,
  s.__id,
  s.id            as __destination_id
from "**FixtureVariable1**" s
where not exists (select t.__destination_id from "**FixtureVariable2**" t where t.__destination_id = s.id)

-- fixture postgresql-3eaf89a248591382be06
SELECT
  sp.id as variant_id,
  sp.product_id
FROM __hss_sapo_omni_products sp WHERE sp.sku = @sku and (sp.__status & 2) = 0 and (sp.__status & 4) = 0

-- fixture postgresql-3f6e64eb262df72db3c9
select * ,
  case when rp_price.sapo_price_formatted::numeric = rp_price.erp_gia_formatted::numeric then 'fixture' else 'fixture' end   as price_compare
from (
  SELECT 
      s.product_id                                                                  as sapo_product_id,
      s.id                                                                          as sapo_variant_id,
      s.sku                                                                         as sapo_sku,
      s.unit                                                                        as sapo_unit,
      s.price                                                                       as sapo_price,
      p.__destination_id                                                            as erp_product_destination_id,
      pp.ma_vt                                                                      as erp_ma_vt,
      pp.dvt                                                                        as erp_dvt,
      pp.gia                                                                        as erp_gia,
      pp.ten_vt                                                                     as erp_ten_vt,
      pp.ty_le                                                                      as erp_ty_le,
      p.ngay_tao                                                                    as created_at,
      p.ngay_sua                                                                    as updated_at,
      pp.active                                                                     as erp_active,
      pp.ngay_kt                                                                    as erp_ngay_kt,
      Round(s.price::numeric)::text as sapo_price_formatted,
      Round(pp.gia::numeric)::text as erp_gia_formatted
      from "__hss_3s_products_price" pp
      left join "__hss_3s_products" p on pp.ma_vt = p.ma_vt
      left join "__hss_sapo_omni_products" s on p.__destination_id = s.product_id and pp.dvt = s.unit
      where pp.active = '1' and (pp.ngay_kt::timestamptz > now() or pp.ngay_kt is null) and pp.__status & 3 = 0
      order by pp.ngay_kt::timestamp asc nulls last) as rp_price 
WHERE rp_price.sapo_price_formatted::numeric != rp_price.erp_gia_formatted::numeric
ORDER BY rp_price.sapo_variant_id;

-- fixture postgresql-40dc6bfc0d224220522c
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from "__hss_bravo_iteminventory" _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-4296e962ea32511fd036
select 
  s.__id as __from_id,
  s.__id,
  CASE
    WHEN POSITION('_' IN l.sku) > 0 THEN
      SUBSTRING(l.sku FROM 1 FOR POSITION('_' IN l.sku) - 1)
    ELSE
      l.sku
  END AS __destination_id,
  s.note,
  (s.total::numeric + s.order_discount_amount::numeric)::varchar as price_order,
  case when CAST(l.discount_rate AS FLOAT) > 0 then CAST(l.discount_rate AS FLOAT) else
    case when CAST(l.price AS FLOAT) > 0 then CAST(l.discount_value AS FLOAT)/CAST(l.price AS FLOAT)*100 else 100 end end AS discount_rate,
  REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(ld.lots_number, 'fixture', '-'),'fixture',' '),'fixture','/'),'fixture','.'),'fixture','fixture'),'fixture',',') as lots_number,
  s.code, l.sku, l.product_name,
  coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) as should_convert_unit,
  ld.quantity as lots_quantity,
  l.quantity as line_quantity,
  l.pack_size_quantity,
  l.line_amount,
  case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
    then
        ld.quantity::numeric
    else 
      case
        when ld.quantity is null and l.pack_size_quantity is null then l.quantity::numeric
        when ld.quantity is null and l.pack_size_quantity is not null then l.quantity::numeric
        when ld.quantity is not null and l.pack_size_quantity is null then ld.quantity::numeric
        else ld.quantity::numeric / l.pack_size_quantity::numeric end
    end as sales_quantity,
  case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
    then
      p.gia
    else
      l.price
    end as sales_unit_price,
  case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
    then
      p.gia::numeric * ld.quantity::numeric
    else
      case
        when ld.quantity is null and l.pack_size_quantity is null then l.quantity::numeric * l.price::numeric
        when ld.quantity is null and l.pack_size_quantity is not null then l.quantity::numeric * l.price::numeric
        when ld.quantity is not null and l.pack_size_quantity is null then l.quantity::numeric * l.price::numeric
        else (ld.quantity::numeric / l.pack_size_quantity::numeric) * l.price::numeric end
    end as sales_price,
  case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
    then
      p.dvt
    else
      l.unit
    end as sales_unit,
    p.dvt,
  s.status, s.total, s.total_tax, s.total_discount, l.discount_amount, l.tax_amount
from __hss_sapo_omni_sales_orders s
left join __hss_sapo_omni_sales_orders_line l on l.order_id = s.id
  and l.sku is not null and (l.__destination_id is null or l.__destination_id != '{}')
left join __hss_sapo_omni_sales_orders_lots_date ld on ld.line_item_id = l.id
left join (
  select ma_vt, dvt, gia, row_number() over (partition by ma_vt order by gia::numeric) as __rn
  from __hss_3s_products_price pp
  where __is_valid and __destination_id is not null and __destination_id != '{}' and __destination_id is distinct from '{}' and __destination_id is distinct from '{}'
  and (ngay_kt::timestamptz > now() or ngay_kt is null) and active = '1' and __status != 3 and __status != 2
  ) as p
  on p.ma_vt = replace(l.sku, concat('_', l.unit), '') and p.__rn = 1
LEFT JOIN __hss_schema_location sl ON s.location_id = sl.sapoomni_location_id  
order by s.code, l.sku, ld.expiration_date

-- fixture postgresql-42d0c1eebeeebaeecd09
select
    p.amount,
    m.erp_method_id
  from __hss_sapo_omni_salesorder s
  left join __hss_sapo_omni_salesorderpayment p on s.id = p.order_id 
  left join __hss_schema_prepayment_method m on p.payment_method_id = m.sp_method_id
  where s.__id = @__id

-- fixture postgresql-490a13ada624e7827712
select  
  hbir.__id as __from_id,
  hbird.__id,
  case when (hbp.lo_yn::numeric = 1) then  hbpld.__destination_id else hbird.ma_vt end as __destination_id
from 
"__hss_bravo_itemissues" hbir 
left join "__hss_bravo_item_issues_detail_" hbird on hbir.id = hbird.id 
left join "__hss_bravo_products" hbp on hbp.ma_vt= hbird.ma_vt
left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt

-- fixture postgresql-4a1c375863881eb602f0
SELECT
  p.loai_thuoc as loai_thuoc,
  case when c.sapo_category_id is not null then c.sapo_category_id else '1' end as sapo_category_id
FROM **FixtureVariable1** p
LEFT JOIN __hss_schema_product_categories c on p.loai_thuoc = c.erp_loai_thuoc
WHERE p.__id = @__id

-- fixture postgresql-4be41f5644f57f205a2c
-- fixture
select ngay_sua
from "**FixtureVariable1**"
order by ngay_sua desc
limit 1;

-- fixture postgresql-4c2726daad90849f6463
SELECT
    l.erp_location_id
  FROM __hss_sapo_omni_salesorder s
  LEFT JOIN __hss_schema_location l on s.location_id = l.sapo_omni_location_id
  where s.__id = @__id

-- fixture postgresql-4ca49ba9f0a82028ed95
select 
  i.__id as id  
from  "__hss_bravo_spo_double_check_inventories" i
where i.ma_kho in (select erp_location_id from "__hss_schema_location" where allowed_stock_sync::numeric = 1)

-- fixture postgresql-4d044034b41514f4b540
select 
    i.ma_vt         as ma_vt,
    i.ten_vt        as ten_vt,
    i.ma_kho        as ma_kho,
    i.ma_lo         as ma_lo,
    i.ngay_hh      as ngay_hh,
    i.so_luong      as so_luong
  from __hss_bravo_inventories i 
  where i.so_luong::numeric < 0 limit @__limit

-- fixture postgresql-4dcc7d3767bbbddb78cf
INSERT INTO 
"**FixtureVariable1**" (erp_lots_number, trimmed_lots_number)
VALUES
  (@erp_lots_number, @trimmed_lots_number)
ON CONFLICT (erp_lots_number) DO NOTHING;
SELECT 1;

-- fixture postgresql-4e7d2fb49e92cfe7750c
select 
  s.__id as __from_id,
  d.__id,
  t.test_item_id as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" d on s.id = d.order_id
join "**FixtureVariable3**" u on u.__destination_id = d.variant_id
left join "**FixtureVariable4**" t on t.test_item_id = u.ma_vt

-- fixture postgresql-53f30e74abfea891e93c
SELECT 
  v.tax_number           as tf_customer_tax_number
FROM "**FixtureVariable1**" v
where v.id = @customer_id

-- fixture postgresql-5498479c86d5caf09662
select
  p.ngay_sua as updated_at
from __hss_bravo_onlineorder p
order by p.ngay_sua desc
limit 1;

-- fixture postgresql-5563935bb4399d7e4e84
select 
  ss.sync_at_completed_on
from __hss_sapo_omni_sales_orders s
left join __hss_schema_sourcee ss on s.source_id = ss.sapo_source_id
where s.id = @order_id

-- fixture postgresql-5618c2e6e34624a0b8a9
select
  case
    when (nullif(s.completed_on::text, '')::timestamptz at time zone 'fixture')::date
      < (now() at time zone 'fixture')::date
    then '1'
    else '1'
  end as is_outdated
from "**FixtureVariable1**" s
where s.__source_id = @id
limit 1;

-- fixture postgresql-568529d7c1b482b5ef54
SELECT
  sp.id as variant_id,
  sp.product_id
FROM __hss_sapo_omni_products sp WHERE sp.sku = @sku

-- fixture postgresql-56e9b9a664512868d458
SELECT
    l.erp_location_id
  FROM __hss_sapo_omni_salesorder s
  JOIN "**FixtureVariable1**" l on s.location_id = l.sapo_omni_location_id
  JOIN "**FixtureVariable2**" sl on sl.id = l.sapo_omni_location_id
  LEFT JOIN "**FixtureVariable3**" pc on pc.key = 'fixture'
  where s.__id = @__id
    and l.allowed_order_sync::numeric = 1
    and lower(l.type) = lower(pc.value)

-- fixture postgresql-57af74d95e827ec72dbe
SELECT
  s.__id as __from_id,
  s.__id,
  l.erp_location_id as __destination_id,
  s.location_id,
  l.erp_location_id
FROM __hss_sapo_omni_sales_orders s
LEFT JOIN __hss_schema_location l on s.location_id = l.sapoomni_location_id

-- fixture postgresql-5b9b86987185d738a30e
SELECT
    l.erp_location_id
  FROM __hss_sapo_omni_salesorder s
  JOIN "__hss_schema_location" l on s.location_id = l.sapo_omni_location_id
  JOIN "__hss_spo_locations" sl on sl.id = l.sapo_omni_location_id
  LEFT JOIN "schema_profile_config" pc on pc.key = 'fixture'
  where s.__id = @__id
    and l.allowed_order_sync::numeric = 1
    and lower(l.type) = lower(pc.value)

-- fixture postgresql-5bc7d57500b3882fb0e9
select 
  sop.product_id,
  sop.id,
  sop.sku,
  sop.packsize,
  p.__source_id as erp_code
from __hss_sapo_omni_products sop
left join __hss_3s_products p on REPLACE(REPLACE(REPLACE(sop.sku, 'fixture', ''), 'fixture', ''), 'fixture', '') = p.__source_id
where sop.packsize::boolean = false and (sop.sku LIKE 'fixture' or sop.sku LIKE 'fixture' or sop.sku LIKE 'fixture')

-- fixture postgresql-5d1df90b0d660a273d10
select 
  hbir.so_ct as so_ct,
  hbir.ma_kho as ma_kho,
  hbir.ngay_ct as ngay_ct,
  hbir.ngay_sua as ngay_sua,
  hbir.ngay_tao as ngay_tao,
  json_agg(json_build_object(
  'fixture', lot.ma_vt,
  'fixture', lot.lo_yn,
  'fixture', lot.ma_lo, 
  'fixture', lot.lots_id, 
  'fixture', lot.product_id, 
  'fixture', lot.variant_id 
  )) as fail_items 
  from __hss_bravo_itemrequest hbir
  join
  (select distinct 
    hbird.so_ct,
    hbird.ma_vt, 
    hbird.ma_lo,  
    hbird.ma_kho,
    hbp.lo_yn,
    hbp."__destination_id" as product_id,
    hbp2."__destination_id" as variant_id,
    hbpld."__destination_id" as lots_id
  from "__hss_bravo_item_request_detail" hbird 
  left join "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt 
  left join "__hss_bravo_productsunit" hbp2 on hbp.ma_vt = hbp2.ma_vt and hbird.dvt = hbp2.dvt
  left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo  = hbpld.ma_lo and  hbird.ma_vt = hbpld.ma_vt and hbpld."__status" != 33
  where hbp."__destination_id" is null 
  or hbp2."__destination_id" is null
  or hbpld."__destination_id" is null) lot on lot.so_ct = hbir.so_ct and lot.ma_kho = hbir.ma_kho
  where (@updated_at = '' or hbir.ngay_sua >= @updated_at) 
  group by hbir.so_ct , hbir.ma_kho, hbir.ngay_ct, hbir.ngay_sua, hbir.ngay_tao
  order by hbir.ngay_sua

-- fixture postgresql-5d48ab78bd85d814dbff
SELECT 
  p.__id as __from_id,
  pp.__id,
  pp.__destination_id
FROM "**FixtureVariable1**" p
LEFT JOIN "**FixtureVariable2**" pp ON p.ma_vt = pp.ma_vt and p.dvt = pp.dvt

-- fixture postgresql-5dd2f871573e22e4fc67
select 
  s.__id as __from_id,
  s.__id,
  t.test_item_id as __destination_id
from "__hss_bravo_product_lotsdate" s
join "__hss_schema_test_items" t on t.test_item_id = s.ma_vt

-- fixture postgresql-5de241583cde01b30687
select * ,
    case when rp_price.sapo_price_formatted::numeric = rp_price.erp_gia_formatted::numeric then 'fixture' else 'fixture' end   as price_compare
  from (
    SELECT 
      s.product_id                                                                  as sapo_product_id,
      s.id                                                                          as sapo_variant_id,
      s.sku                                                                         as sapo_sku,
      s.unit                                                                        as sapo_unit,
      s.price                                                                       as sapo_price,
      p.__destination_id                                                            as erp_product_destination_id,
      pp.ma_vt                                                                      as erp_ma_vt,
      pp.dvt                                                                        as erp_dvt,
      pp.gia                                                                        as erp_gia,
      pp.ten_vt                                                                     as erp_ten_vt,
      p.ngay_tao                                                                    as created_at,
      p.ngay_sua                                                                    as updated_at,
      Round(s.price::numeric)::text as sapo_price_formatted,
      Round(pp.gia::numeric)::text as erp_gia_formatted
      from "__hss_bravo_products_price" pp
      left join  "__hss_bravo_products" p on pp.ma_vt = p.ma_vt
      left join  "__hss_bravo_productsunit" u on pp.ma_vt = u.ma_vt and pp.dvt = u.dvt
      left join "__hss_sapo_omni_products" s on p.__destination_id = s.product_id and pp.dvt = s.unit ) as rp_price limit @limit

-- fixture postgresql-5f83813950b32fc5dedc
select * ,
    case when rp_price.sapo_price_formatted::numeric = rp_price.erp_gia_formatted::numeric then 'fixture' else 'fixture' end   as price_compare
  from (
    SELECT 
      s.product_id                                                                  as sapo_product_id,
      s.id                                                                          as sapo_variant_id,
      s.sku                                                                         as sapo_sku,
      s.unit                                                                        as sapo_unit,
      s.price                                                                       as sapo_price,
      p.__destination_id                                                            as erp_product_destination_id,
      pp.ma_vt                                                                      as erp_ma_vt,
      pp.dvt                                                                        as erp_dvt,
      pp.gia                                                                        as erp_gia,
      pp.ten_vt                                                                     as erp_ten_vt,
      p.ngay_tao                                                                    as created_at,
      p.ngay_sua                                                                    as updated_at,
      Round(s.price::numeric)::text as sapo_price_formatted,
      Round(pp.gia::numeric)::text as erp_gia_formatted
      from __hss_bravo_products_price pp
      left join  __hss_bravo_products p on pp.ma_vt = p.ma_vt
      left join  __hss_bravo_productsunit u on pp.ma_vt = u.ma_vt and pp.dvt = u.dvt
      left join __hss_schema_unit mu on mu.unit = u.dvt
      left join __hss_sapo_omni_products s on p.__destination_id = s.product_id and (pp.dvt = s.unit or mu.replacement_unit = s.unit) ) as rp_price
    where rp_price.sapo_price_formatted::numeric != rp_price.erp_gia_formatted::numeric limit @limit

-- fixture postgresql-61368307d64cf83f3f41
select sapoomni_location_id
from __hss_schema_location
where 
  erp_location_id = @location_id
  and allowed_sync = '1'
limit 1;

-- fixture postgresql-617703dc253259181b1b
select distinct
  s.__id as __from_id,
  s.__id,
  CASE
    WHEN POSITION('_' IN l.sku) > 0 THEN
      SUBSTRING(l.sku FROM 1 FOR POSITION('_' IN l.sku) - 1)
    ELSE
      l.sku
  END AS __destination_id,
  s.note,
  s.order_discount_amount,
  (s.total::numeric + s.order_discount_amount::numeric)::varchar as price_order,
  l.discount_rate::numeric/100 as discount_rate,
  l.discount_value as line_discount_value,
  l.discount_value::numeric * ld.quantity ::numeric as discount_value,
  case when lmp.erp_lots_number is not null then lmp.erp_lots_number else 
  case when ld.lots_number = pld.ma_lo_ht then pld.ma_lo else  ld.lots_number end end as lots_number,
  s.code, 
  l.sku,
  l.id,
  ld.quantity as lots_quantity,
  to_date(ld.expiration_date, 'fixture')::varchar as expiration_date,
  l.quantity as line_quantity,
  coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) should_convert_unit,
  case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
          ld.quantity::numeric
      else 
        case
          when ld.quantity is null and l.pack_size_quantity is null then l.quantity::numeric
          when ld.quantity is null and l.pack_size_quantity is not null then l.quantity::numeric
          when ld.quantity is not null and l.pack_size_quantity is null then ld.quantity::numeric
          else ld.quantity::numeric / l.pack_size_quantity::numeric end
      end as sales_quantity,
  l.pack_size_quantity,
  l.line_amount,
  case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
        (l.price::numeric / l.pack_size_quantity::numeric)::varchar
      else
        l.price
      end as sales_unit_price,
    case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
      	round(l.price::numeric * ld.quantity::numeric / l.pack_size_quantity::numeric)
      else
        case
          when ld.quantity is null and l.pack_size_quantity is null then round(l.quantity::numeric * l.price::numeric)
          when ld.quantity is null and l.pack_size_quantity is not null then round(l.quantity::numeric * l.price::numeric)
          when ld.quantity is not null and l.pack_size_quantity is null then round(ld.quantity::numeric * l.price::numeric)
          else round((ld.quantity::numeric / l.pack_size_quantity::numeric) * l.price::numeric) end
      end as sales_price,
    case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
      	l.discount_value::numeric * ld.quantity::numeric / l.pack_size_quantity::numeric
      else
        case
          when ld.quantity is null and l.pack_size_quantity is null then l.quantity::numeric * l.discount_value::numeric
          when ld.quantity is null and l.pack_size_quantity is not null then l.quantity::numeric * l.discount_value::numeric
          when ld.quantity is not null and l.pack_size_quantity is null then ld.quantity::numeric * l.discount_value::numeric
          else (ld.quantity::numeric / l.pack_size_quantity::numeric) * l.discount_value::numeric end
      end as sales_line_discount,
    case when coalesce((ld.quantity::numeric / l.pack_size_quantity::numeric) % 1 != 0, false) = true
      then
        bp.dvt
      else
        l.unit
      end as sales_unit
from __hss_sapo_omni_salesorder s
left join __hss_sapo_omni_salesorderline l on l.order_id = s.id
  and l.sku is not null and (l.__destination_id is null or l.__destination_id != '{}')
left join __hss_sapo_omni_salesorderlotsdate ld on ld.line_item_id = l.id
left join __hss_bravo_product_lotsdate pld on ld.lots_id = pld.__destination_id and  (pld."__status" & (2|4)) = 0 
left join __hss_schema_lot_dates lmp on ld.lots_number = lmp.trimmed_lots_number
left join __hss_bravo_products bp on pld.ma_vt = bp.ma_vt
LEFT JOIN __hss_schema_location sl ON s.location_id = sl.sapo_omni_location_id 
where s.__id = @__id

-- fixture postgresql-619c3841770680c32e6d
SELECT
  sp.id as variant_id,
  sp.product_id,
  sp.sku,
  p.dvt
FROM __hss_sapo_omni_products sp INNER JOIN "**FixtureVariable1**" p on p.ma_vt = sp.sku   WHERE sp.sku = @sku and (sp.__status & 2) = 0 and (sp.__status & 4) = 0

-- fixture postgresql-61cad38f0b1014e3c707
select distinct
  i.__id as id  
from  "**FixtureVariable1**" l
join "**FixtureVariable2**" v on v.__destination_id = l.variant_id
join "**FixtureVariable3**" i on i.ma_vt = v.ma_vt
where l.order_id = @order_id 
and i.ma_kho = (select erp_location_id from "**FixtureVariable4**" where sapo_omni_location_id = @location_id and allowed_stock_sync::numeric = 1)

-- fixture postgresql-63425c6585589f6cfbb2
select 
  hbir.__id as __from_id,
  hbir.__id,
  hsop.id as __destination_id,
  hbir.id,
  lot.ma_vt, 
  lot.lots_dates, 
  lot.quantity,
  lot.lo_yn,
  hsop.id as variant_id,
  hsop.product_id
from "**FixtureVariable1**" hbir 
left join ( select 
    l.id, 
    l.ma_vt, 
    l.lo_yn,
    sum(l.after_quantity::numeric) as quantity,
    json_agg(json_build_object('fixture', l.__destination_id, 'fixture', 'fixture','fixture', l.after_quantity)) as lots_dates 
  from 
    (select distinct 
      hbird.ma_vt, 
      hbird.ma_lo, 
      (hbi.so_luong::numeric) as after_quantity, 
      hbpld.__destination_id, 
      hbird.id,
      hbp.lo_yn
    from "**FixtureVariable2**" hbird 
    left join "**FixtureVariable3**" hbp on hbird.ma_vt = hbp.ma_vt 
    left join "**FixtureVariable4**" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt and hbpld.ngay_hh = hbird.ngay_hh
    left join "**FixtureVariable5**" hbi on hbi.ma_vt = hbird.ma_vt and hbi.ma_kho = hbird.ma_kho and ((hbi.ma_lo is null and hbird.ma_lo is null) or hbi.ma_lo = hbird.ma_lo)) l 
  group by l.ma_vt, l.id, l.lo_yn) lot on hbir.id = lot.id 
left join "**FixtureVariable6**" hsop on hsop.sku = lot.ma_vt and (hsop.__status & 2) = 0 and (hsop.__status & 4) = 0
where hbir.__id = @__id

-- fixture postgresql-637618cf99078adca39f
SELECT 
  p.__id as __from_id,
  pp.__id,
  pp.__destination_id
FROM "__hss_bravo_products" p
LEFT JOIN "__hss_bravo_productsunit" pp ON p.ma_vt = pp.ma_vt and p.dvt = pp.dvt

-- fixture postgresql-63fbba28da680c389993
SELECT 
  p.__id as __from_id,
  p.__id,
  p.__destination_id,
  p.ma_vt,
  p.ma_thuoc,
  cast(pp.gia as float) as gia,
  pp.thue_suat,
  pp.dvt,
  p.ma_thue_nhap,
  p.ma_thue_suat,
  pp.ngay_bd,
  pp.ngay_kt,
  t1.sapo_tax_code_id as input_vat_id,
  t2.sapo_tax_code_id as output_vat_id
FROM __hss_3s_products p
LEFT JOIN __hss_3s_products_price pp ON p.ma_vt = pp.ma_vt
LEFT JOIN __hss_schema_tax_code t1 on p.ma_thue_nhap = t1.erp_tax_code 
LEFT JOIN __hss_schema_tax_code t2 on p.ma_thue_suat = t2.erp_tax_code
WHERE pp.active = '1' and (pp.ngay_kt::timestamptz > now() or pp.ngay_kt is null) 
ORDER BY pp.gia::numeric asc nulls last, pp.loai_gia::numeric asc nulls last, pp.ngay_bd::timestamp asc nulls last, pp.ngay_kt::timestamp asc nulls last

-- fixture postgresql-6482ce516e26814f69a0
select c.modified_on as modified_date 
  from "__hss_sapo_omni_stocktransfer" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-6518899a31d4ff97cad6
select 
  s.__id                  as __from_id,
  s.__id,
  t.sapo_omni_location_id as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.erp_location_id = s.ma_kho 
where t.allowed_stock_sync = '1' and t.type = 'fixture'

-- fixture postgresql-658391b472310044bf9a
select 
  s.__id                    as __from_id,
  s.__id,
  t.sapo_omni_location_id   as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.erp_location_id = s.ma_kho
and t.allowed_stock_sync = '1'

-- fixture postgresql-66ddfe99726091a25c76
select 
  ma_vt as ma_vt, 
  ma_lo as ma_lo,
  ngay_sx as ngay_sx, 
  ngay_hh as ngay_hh, 
  ma_lo_ht as ma_lo_ht
from (select 
  ma_vt, ma_lo,ngay_sx, ngay_hh, ma_lo_ht,
  row_number() over (partition by ma_vt, ma_lo, ngay_hh) as __rn 
from "__hss_bravo_product_lotsdate" hbpl  ) l
where l.__rn > 1 order by __rn desc

-- fixture postgresql-681e183e09a2a7f114e6
select 
  s.__id                    as __from_id,
  s.__id,
  t.sapo_omni_location_id   as __destination_id
from "__hss_bravo_itemrequest" s
join "__hss_schema_location" t on t.erp_location_id = s.ma_kho
and t.allowed_stock_sync = '1'

-- fixture postgresql-6a632cf0b9998aa7e4bc
select 
  s.__id as __from_id,
  s.__id,
  s.code as __destination_id
from "**FixtureVariable1**" s
where exists( select m.order_code from "**FixtureVariable2**" m where m.order_code = s.code )

-- fixture postgresql-6af79703ade4634cfd62
SELECT 
  v.__destination_id as tf_stock_adjustment_destination_id
FROM "**FixtureVariable1**" v
where v.ma_vt = @ma_vt
and v.ma_kho = @ma_kho
and (v.ma_lo = @ma_lo or (v.ma_lo IS NULL and @ma_lo IS NULL))
and (v.ngay_hh = @ngay_hh or (v.ngay_hh IS NULL and @ngay_hh IS NULL))

-- fixture postgresql-6c349aa8a8644c886e39
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on s.id = t.id and s.ma_kho = t.ma_kho and s.ma_khonhap = t.ma_khonhap

-- fixture postgresql-6e7ce09780d842e99eb9
SELECT
  sp.id as variant_id,
  sp.product_id,
  sp.sku,
  p.dvt
FROM __hss_sapo_omni_products sp INNER JOIN "__hss_bravo_products" p on p.ma_vt = sp.sku   WHERE sp.sku = @sku and (sp.__status & 2) = 0 and (sp.__status & 4) = 0

-- fixture postgresql-6e9e7d33c0cc7106f1f6
select 
  p.ma_vt              as bravo_sku,
  sp.unit,
  sp.sku               as sapo_sku,
  sp.product_id  as sapo_product_id,
  sp.id  as sapo_variant_id,
  sp.modified_on
from __hss_sapo_omni_products sp 
left join __hss_schema_unit u on sp.unit = u.unit or sp.unit = replacement_unit
join __hss_bravo_products p on sp.product_id = p.__destination_id 
where not exists(select ma_vt from  __hss_bravo_productsunit pu where pu.__destination_id = sp.id 
and (u.replacement_unit = sp.unit or u.unit = sp.unit)) and
  (@updated_at = '' or sp.modified_on > @updated_at)
limit @limit

-- fixture postgresql-6ec4accd2f2166935667
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from "**FixtureVariable1**" _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-6f964b49c9eb7e7cc253
select 
  hbp.lo_yn,
  hbp.__destination_id as product_id,
  hbpu."__destination_id" as variant_id,
  hbi.so_luong as quantity,
  hbpld.__destination_id as lots_id
  from "__hss_bravo_inventories"  hbi 
left join "__hss_bravo_products" hbp on hbi.ma_vt = hbp.ma_vt 
left join "__hss_bravo_productsunit" hbpu on (hbp.ma_vt = hbpu.ma_vt and hbp.dvt = hbpu.dvt )
left join "__hss_bravo_product_lotsdate" hbpld on 
hbi.ma_lo = hbpld.ma_lo 
and hbp.ma_vt = hbpld.ma_vt 
and (hbpld."__status" & (2|4)) = 0 
and hbi.ngay_hh = hbpld.ngay_hh
where hbi.__id = @__id

-- fixture postgresql-6fa58b223a8442ae3b5a
select 
  i.ma_vt, 
  i.ma_kho, 
  i.ma_lo,
  i.so_luong::varchar as so_luong_bravo, 
  hsopi.on_hand 		as so_luong_sapo
from 
  (select 
    hbi.ma_vt, 
    hbi.ma_kho, 
    sum(hbi.so_luong::numeric) as so_luong, 
    array_agg(hbi.ma_lo)::varchar as ma_lo 
  from __hss_bravo_inventories hbi 
  where hbi.__status != 2
  group by hbi.ma_vt, hbi.ma_kho) i 
left join "__hss_bravo_products" hbp2 on hbp2.ma_vt = i.ma_vt 
left join "__hss_bravo_productsunit" hbpu on hbp2.ma_vt = hbpu.ma_vt and hbp2.dvt = hbpu.dvt 
left join "__hss_schema_location" hsl on i.ma_kho = hsl.erp_location_id 
right join "__hss_sapo_omni_products_inventory" hsopi on
      (hsopi.variant_id = hbpu."__destination_id") 
    and (hsl.sapo_omni_location_id = hsopi.location_id)
where i.so_luong - hsopi.on_hand::numeric != 0
limit @limit

-- fixture postgresql-6fc34e41a6941ebb7aac
SELECT
    l.erp_location_id
FROM "__hss_spo_bravo_onlinesalesorderupdatetrackings" s
LEFT JOIN "__hss_schema_location" l on s.location_id = l.sapo_omni_location_id
LEFT JOIN "schema_profile_config" pc on pc.key = 'fixture'
WHERE l.allowed_order_sync::numeric = 1 and lower(l.type) = lower(pc.value) and s.__id = @__id

-- fixture postgresql-700d323debd777fab82b
select 
  s.__id          as __from_id,
  s.__id,
  s.id            as __destination_id
from "__hss_sapo_omni_products" s
where not exists (select t.__destination_id from "__hss_bravo_products_price" t where t.__destination_id = s.id)

-- fixture postgresql-70262d05a8da2b639454
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from "__hss_bravo_products_price" _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-704c6eb987fb35e497a8
select created_at, updated_at, sapo_variant_id
from "__hsr_report_sapoomni_products"
order by created_at desc, updated_at desc
limit 1;

-- fixture postgresql-712eae40eb3d9c615c51
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from "__hss_bravo_productsunit" _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-724dd8a53eec31cc588d
SELECT 
    v.value                       AS delivering_status
  FROM __hss_spo_bravo_profile_settings v
  where v.__status & (2|4) = 0 and v.key = 'fixture'

-- fixture postgresql-745d8fe55f27ac9ec45e
select 
    lot.lots_dates, 
    lot.quantity,
    lot.lo_yn,
    hsop.id                      as variant_id,
    hsop.product_id
  from "__hss_bravo_itemrequest" hbir 
  left join ( select 
      l.id, 
      l.ma_vt, 
      l.lo_yn,
      sum(l.so_luong::numeric) as quantity,
      json_agg(json_build_object('fixture', l.__destination_id, 'fixture', l.so_luong)) as lots_dates 
    from 
      (select distinct 
        hbird.ma_vt, 
        hbird.ma_lo, 
        hbird.so_luong, 
        hbpld.__destination_id, 
        hbird.id,
        hbp.lo_yn
      from "__hss_bravo_item_request_detail" hbird 
      left join "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt 
      left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo  = hbpld.ma_lo) l 
    group by l.ma_vt, l.id, l.lo_yn) lot on hbir.id = lot.id 
  left join "__hss_sapo_omni_products" hsop on hsop.sku = lot.ma_vt  and (hsop.__status & 2) = 0 and (hsop.__status & 4) = 0
  where hbir.__id = @__id

-- fixture postgresql-748b738dda39b417efdf
-- fixture
select __updated_at - (60*60*24*1000)
from "**FixtureVariable1**"
order by __updated_at desc
limit 1;

-- fixture postgresql-752bde70d0f854bbdcc2
select count(*) as count
from "__hss_bravo_productsunit"
where 
  he_so::numeric = 1 and ma_vt = @ma_vt;

-- fixture postgresql-75443358a041a923ca6f
select 
  s.__id                            as __from_id,
  t.__id,
  t.product_id                      as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.variant_id = s.id and t.product_id = s.product_id

-- fixture postgresql-76c2db49767eb85645c5
select 
  s.__id                    as __from_id,
  s.__id,
  s.ma_kho   as __destination_id
from "**FixtureVariable1**" s
where exists(select hsl.erp_location_id from "**FixtureVariable2**" hsl where hsl.erp_location_id = s.ma_khonhap and hsl.allowed_stock_sync = '1')

-- fixture postgresql-771a02aa33903ce5643c
select ma_lo from "__hss_bravo_product_lotsdate" where ma_lo = @erp_lots_number  and ((ma_lo ~ '{}') or (POSITION('fixture' in ma_lo) > 0) or (POSITION('fixture' in ma_lo) > 0) or (LENGTH(ma_lo) > 30))

-- fixture postgresql-784d7786c87af19e3d54
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_bravo_iteminventoryreceive" s
left join "__hss_bravo_itemiventoryship" t on s.id = t.id and s.ma_kho = t.ma_kho and s.ma_khonhap = t.ma_khonhap

-- fixture postgresql-7885f179696824b1fc19
select sapo_omni_location_id
from __hss_schema_location
where 
  erp_location_id = @location_id
limit 1;

-- fixture postgresql-78b29cc37392a93a475b
SELECT 
    t.name                        AS source_name
  FROM **FixtureVariable1** v
  LEFT JOIN "**FixtureVariable2**" t on v.source_id = t.id
  where v.__id = @__id

-- fixture postgresql-7a4c43301d9770cb1477
select 
  hbir.__id as __from_id,
  hbir.__id,
  hsop.id as __destination_id,
  hbir.id,
  lot.ma_vt, 
  lot.lots_dates, 
  lot.quantity,
  lot.lo_yn,
  hsop.id as variant_id,
  hsop.product_id
from "__hss_bravo_itemissues" hbir 
left join ( select 
    l.id, 
    l.ma_vt, 
    l.lo_yn,
    sum(l.after_quantity::numeric) as quantity,
    json_agg(json_build_object('fixture', l.__destination_id, 'fixture', 'fixture','fixture', l.after_quantity)) as lots_dates 
  from 
    (select distinct 
      hbird.ma_vt, 
      hbird.ma_lo, 
      (hbi.so_luong::numeric) as after_quantity, 
      hbpld.__destination_id, 
      hbird.id,
      hbp.lo_yn
    from "__hss_bravo_item_issues_detail_" hbird 
    left joi**" hbp on hbird.ma_vt = hbp.ma_vt 
    left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo = hbpld.ma_lo
    left join "__hss_bravo_inventories" hbi on hbi.ma_vt = hbird.ma_vt and hbi.ma_kho = hbird.ma_kho and ((hbi.ma_lo is null and hbird.ma_lo is null) or hbi.ma_lo = hbird.ma_lo)) l 
  group by l.ma_vt, l.id, l.lo_yn) lot on hbir.id = lot.id 
left join "__hss_sapo_omni_products"fixture

-- fixture postgresql-7a84d1b740be1bfe33bb
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "__hss_bravo_spo_double_check_inventories" s
left join "__hss_bravo_inventories" t on t.ma_vt = s.ma_vt
and t.ma_kho = s.ma_kho
and (t.ma_lo = s.ma_lo or (t.ma_lo IS NULL and s.ma_lo IS NULL))
and (t.ngay_hh = s.ngay_hh or (t.ngay_hh IS NULL and s.ngay_hh IS NULL))

-- fixture postgresql-7a8db1409d28f83b97ac
select 
  u.ma_vt,
  p.__destination_id as sapo_product_id,
  u.dvt
   from 
  __hss_bravo_productsunit u 
  join __hss_bravo_products p on u.ma_vt = p.ma_vt and u.dvt = p.dvt
  where u.__destination_id = '{}'
  limit 2000

-- fixture postgresql-7b536c60b00f73eac16b
select 
  hbp.lo_yn,
  hbp.__destination_id as product_id,
  hbpu."__destination_id" as variant_id,
  hbi.so_luong as quantity,
  hbpld.__destination_id as lots_id
  from "**FixtureVariable1**"  hbi 
left join "__hss_bravo_products" hbp on hbi.ma_vt = hbp.ma_vt 
left join "__hss_bravo_productsunit" hbpu on (hbp.ma_vt = hbpu.ma_vt and hbp.dvt = hbpu.dvt )
left join "__hss_bravo_product_lotsdate" hbpld on 
hbi.lo = hbpld.ten_lo 
and hbp.ma_vt = hbpld.ma_vt 
and (hbpld."__status" & (2|4)) = 0 
and hbpld.__destination_id is not null
and hbi.ngay_hh = hbpld.ngay_hh
where hbi.__id = @__id

-- fixture postgresql-7c2a70389e1414d9657a
select 
  c.__id as __from_id,
  o.__id,
  o.customer_id as __destination_id
  from 
  __hss_sapo_omni_customers c 
left join __hss_sapo_omni_salesorder o on c.id = o.customer_id

-- fixture postgresql-7ff13a3930091167722e
select 
    hbir.__destination_id as sapo_purchase_order_id,
    lot.lots_dates, 
    lot.item_quantity as accepted_quantity,
    lot.line_item_id,
    lot.item_product_type
  from "__hss_bravo_item_request_receipt"  hbirr 
  left join "__hss_bravo_itemrequest" as hbir on hbir.__source_id = hbirr.__source_id
  left join ( select 
      l.item_id as line_item_id,
      l.purchase_order_id,
      l.item_product_type,
      l.item_quantity,
      json_agg(json_build_object('fixture', l.lots_id, 'fixture', l.so_luong)) as lots_dates 
    from 
      (select distinct 
        hbird.item_id,
        hbird.item_product_type, 
        hbird.purchase_order_id,
        hbird.item_quantity,
        srld.lots_quantity    as so_luong, 
        srld.lots_id
      from "__hss_sapo_omni_receipt"  hbird 
      left join "__hss_sapo_omni_receiptlotsdate" srld on srld.item_id = hbird.item_id) l 
      group by l.purchase_order_id, l.item_id, l.item_quantity, l.item_product_type) lot on hbir.__destination_id = lot.purchase_order_id
  where hbirr.__id = @__id

-- fixture postgresql-8175b84e5c0127c9039f
select
      s.__id,
      s.__id as __from_id,
      p.payment_method_id as __destination_id
    from __hss_sapo_omni_salesorder s
    left join __hss_sapo_omni_salesorderpayment p on s.__source_id = p.__source_id 
    left join __hss_schema_prepayment_method m on p.payment_method_id = m.sp_method_id

-- fixture postgresql-817e7d19f4228a0e6b9b
SELECT 
  s.product_id                                                                  as sapo_product_id,
  s.id                                                                          as sapo_variant_id,
  s.sku                                                                         as sapo_sku,
  s.unit                                                                        as sapo_unit,
  p.ma_vt                                                                       as erp_ma_vt,
  p.dvt                                                                         as erp_dvt,
  p.ten_vt                                                                      as erp_ten_vt,
  p.ngay_tao                                                                    as created_at,
  p.ngay_sua                                                                    as updated_at,
  p.__pushed_notes                                                              as error_message,
  case when s.sku is null then 'fixture' else 'fixture' end                       as check_variant_existed,
  case when p.__destination_id is null then 'fixture' else
    case when p.__destination_id = '{}' then 'fixture' else
      'fixture' end end                                                as sync_status
  from "__hss_bravo_products" p
  left join "__hss_sapo_omni_products" s on p.ma_vt = s.sku 
WHERE p.__destination_id is null or (p.__destination_id is not null and p.__pushed_notes is not null) ORDER BY s.id limit @limit;

-- fixture postgresql-81bbb81f834f3eeb7c00
SELECT
  l.erp_location_id
FROM "__hss_spo_bravo_online_sales_order_deliverings" s
LEFT JOIN "__hss_schema_location" l on s.location_id = l.sapo_omni_location_id
LEFT JOIN "schema_profile_config" pc on pc.key = 'fixture'
WHERE l.allowed_order_sync::numeric = 1 and lower(l.type) = lower(pc.value) and s.__id = @__id

-- fixture postgresql-81d32cd65997909224bf
select 
  s.__id                    as __from_id,
  s.__id,
  s.ma_kho   as __destination_id
from "__hss_bravo_iteminventory" s
where exists(select hsl.erp_location_id from "__hss_schema_location" hsl where hsl.erp_location_id = s.ma_khonhap and hsl.allowed_stock_sync = '1')

-- fixture postgresql-82133015e3f31f902b63
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_bravo_iteminventoryreceive" s
left join "__hss_bravo_iteminventory" t on t.id = s.id and t.ma_kho = s.ma_kho and t.ma_khonhap = s.ma_khonhap

-- fixture postgresql-83924f734a3d0b076501
select 
  sps.ma_vt       as ma_vt,
  sps.ton         as erp_ton, 
  sps.ma_lo		as erp_ma_lo, 
  sps.ma_kho		as erp_ma_kho, 
  pv.available 	as sapo_ton, 
  pv.lots_number	as sapo_ma_lo,
  pv.location_id  as sapo_ma_kho,
  ABS(sps.ton::numeric - pv.available::numeric)::text as do_lech_ton,
  case when sps.__destination_id is not null then 'fixture'  else
    case when sps.__destination_id = '{}' then 'fixture'  else 
    'fixture' end end as sync_status,
  case when (sps.ton::numeric - pv.available::numeric) = 0 then 'fixture' else
  case when (sps.ton::numeric < 0) and (pv.available::numeric = 0) then 'fixture' 
       when pv.status = 'fixture' and (sps.ton::numeric = 0) then 'fixture'
       when sps.__status = 2 and (pv.available::numeric = 0) then 'fixture' else 'fixture' end end as status
from "__hss_3s_product_stocks_v2" sps
join "__hss_3s_products" hsp on sps.ma_vt = hsp.ma_vt
join "__hss_schema_location" hsl on sps.ma_kho = hsl.erp_location_id 
join "__hss_sapo_omni_lots_date" pv 
on  hsp."__destination_id"  = pv.product_id 
  and hsl.sapoomni_location_id = pv.location_id 
  and REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(pv.lots_number, 'fixture', '-'),'fixture',' '),'fixture','/'),'fixture','.'),'fixture','fixture') = sps.ma_lo
limit @limit

-- fixture postgresql-86cfdc222817d050ef98
select s.__id  as __from_id, case when s.lo is null and (p.lo_yn::numeric = 0) then p.__id else case when s.lo is not null and (p.lo_yn::numeric = 1) then t.__id else  null end end as __id, case when s.lo is null and (p.lo_yn::numeric = 0) then p.__destination_id else case when s.lo is not null and (p.lo_yn::numeric = 1) then t.__destination_id else null end end as __destination_id from "__hss_bravo_lot_with_0_inventory" s left join "__hss_bravo_product_lotsdate" t on s.lo = t.ten_lo and s.ma_vt = t.ma_vt and s.ngay_hh = t.ngay_hh and t.__destination_id is not null left join "__hss_bravo_products" p on s.ma_vt = p.ma_vt

-- fixture postgresql-87f24d229ecb25508d79
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "**FixtureVariable1**" _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-887e6390df0e92346954
select 
  s.__id as __from_id,
  s.__id,
  t.test_item_id as __destination_id
from "__hss_bravo_products_price" s
join "__hss_schema_test_items" t on t.test_item_id = s.ma_vt

-- fixture postgresql-89d16e600db4625edfe1
-- fixture
-- fixture
select 
 v1.product_id  as sapo_product_id,
 v1.variant_id  as sapo_variant_id,
 v1.lots_number  as sapo_lots_number,
 v1.lots_date_status       as sapo_lots_status,
 v1.created_on   as sapo_created_on
from __hss_sapo_omni_sapoomnilotsdate v1
left join __hss_schema_lot_dates v2 on v2.trimmed_lots_number = v1.lots_number or v2.erp_lots_number = v1.lots_number
left join  __hss_bravo_product_lotsdate v3 on v1.lots_number = v3.ma_lo or v2.erp_lots_number = v3.ma_lo and v3."__status" != 33
where 
  v3.__destination_id is null 
  -- fixture
  -- fixture

-- fixture postgresql-8a33ed2b049432449377
SELECT
  a.__id as __from_id,
  b.__id,
  b.__destination_id
FROM "**FixtureVariable1**" a
LEFT JOIN "**FixtureVariable2**" b on a.id = b.id

-- fixture postgresql-8b3032379d2e2a09904e
select 
  sps.ma_vt,
  sps.ma_lo, 
  sps.ma_kho
from "__hss_3s_product_stocks_v2" sps
join "__hss_3s_products" hsp on sps.ma_vt = hsp.ma_vt
join "__hss_schema_location" hsl on sps.ma_kho = hsl.erp_location_id 
join "__hss_sapo_omni_lots_date" pv 
on  hsp."__destination_id"  = pv.product_id 
  and hsl.sapoomni_location_id = pv.location_id 
  and REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(pv.lots_number, 'fixture', '-'),'fixture',' '),'fixture','/'),'fixture','.'),'fixture','fixture') = sps.ma_lo
where (sps.ton::numeric - pv.available::numeric) != 0
limit {{ fixture_value }}

-- fixture postgresql-8b4d2ba1d207388b3b6a
select 
  s.__id                    as __from_id,
  s.__id,
  t.sapo_omni_location_id   as __destination_id
from "__hss_bravo_itemissues" s
join "__hss_schema_location" t on t.erp_location_id = s.ma_kho
and t.allowed_stock_sync = '1'

-- fixture postgresql-8b9ec3f72080867aa9dd
select 
  hsoso.id                             as sapo_order_id,
  hsoso.code                           as sapo_order_code, 
  hsoso.completed_on                   as sapo_completed_order,  
  hsoso.status                         as sapo_order_status,
  l.erp_location_id                    as location_code,
  hsoso.total                          as sapo_order_total,
  case when  hsoso."__pushed_notes" is not null then hsoso."__pushed_notes" else 'fixture' end as error_message
from "__hss_sapo_omni_salesorder" hsoso 
join "__hss_schema_location" l on hsoso.location_id = l.sapo_omni_location_id 
left join "schema_profile_config" pc on pc.key = 'fixture'
where hsoso."__is_valid" = true  and hsoso.__destination_id is null and l.allowed_order_sync::numeric = 1
and lower(l.type) = lower(pc.value)
limit @__limit

-- fixture postgresql-8bc9d031492515ebf380
select 
  hbp.__id as __from_id,
  hbp2.__id,
  hbp2.__destination_id as __destination_id
from "__hss_bravo_productsunit" hbp 
left join "__hss_bravo_products" hbp2 on hbp.ma_vt = hbp2.ma_vt

-- fixture postgresql-8c2d2c3970aaaebf6592
select 
  s.__id  as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on s.so = t.code

-- fixture postgresql-8e073a15520bb9929e1c
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sapo_omni_products _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-8e11df5d26f46c0565eb
select 
      hbir.__id as __from_id,
      hbird.__id,
      hbp.__destination_id
    from "__hss_bravo_itemrequest" hbir 
    left join  "__hss_bravo_item_request_detail" hbird on hbir.id = hbird.id 
    left join  "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt 
    left join  "__hss_sapo_omni_products" sp on hbp.__destination_id = sp.product_id and (sp.__status & 2) = 0 and (sp.__status & 4) = 0

-- fixture postgresql-8e479a2d61a61b50ad9d
SELECT 
    t.name                        AS source_name
  FROM __hss_sapoomni_onlineorders v
  LEFT JOIN "__hss_spo_order_sources" t on v.source_id = t.id
  where v.__id = @__id

-- fixture postgresql-8e49fe344146b3ed782d
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.id and s.ma_kho = t.ma_kho

-- fixture postgresql-8f8f7f5079dcef7ffd3c
select 
  hbp.ma_vt    as ma_vt, 
  hbp.ten_vt   as ten_vt, 
  case when hbp.lo_yn::numeric = 1 then 'fixture' else 'fixture' end as bravo_loai_sp,
  case when hsop.product_type = 'fixture' then 'fixture' else 'fixture' end as sapo_loai_sp
from "__hss_bravo_products" hbp 
join "__hss_sapo_omni_products" hsop on hbp."__destination_id" = hsop.product_id 
where (hbp.lo_yn::numeric = 1 and hsop.product_type != 'fixture') or (hbp.lo_yn::numeric != 1 and hsop.product_type = 'fixture')
limit @__limit

-- fixture postgresql-90c6d548f02248b03e0d
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__source_id = s.__source_id

-- fixture postgresql-9116049fec41469b8811
select 
  s.__id as __from_id,
  v.__id,
  t.ma_vt as__destination_id
from "__hss_bravo_itemissues" s
left join "__hss_bravo_item_issues_detail_" v on s.id = v.id
left join "__hss_bravo_inventories" t on v.ma_vt = t.ma_vt and v.ma_kho = t.ma_kho

-- fixture postgresql-934d31e4a29928a52576
select 
  s.__id                    as __from_id,
  s.__id,
  t.erp_location_id   as __destination_id
from "__hss_sapo_omni_salesorder" s
left join "__hss_schema_location" t on t.sapo_omni_location_id = s.location_id
left join "schema_profile_config" pc on pc.key = 'fixture'
where t.allowed_order_sync::numeric = 1 and lower(t.type) = lower(pc.value)

-- fixture postgresql-939f85d3e07200a8a1c7
SELECT 
  hbp.__destination_id                        AS product_id,
  hbpu.__destination_id                       AS variant_id,
  hbpld.__destination_id                      as lots_id,
  msl.sapo_omni_location_id                   as location_id
FROM **FixtureVariable1** hbi
join "**FixtureVariable2**" hbp on hbi.ma_vt = hbp.ma_vt 
join "**FixtureVariable3**" hbpu on hbp.ma_vt = hbpu.ma_vt and hbp.dvt = hbpu.dvt
left join "**FixtureVariable4**" hbpld on hbi.ma_lo = hbpld.ma_lo and hbp.ma_vt = hbpld.ma_vt and hbpld."__status" != 33
join "**FixtureVariable5**" msl on hbi.ma_kho = msl.erp_location_id
where hbpu.__destination_id != '{}' and hbi.__id = @__id

-- fixture postgresql-94e1d8e47892a8c9b31e
select 
  s.__id as __from_id,
  d.__id,
  t.test_item_id as __destination_id
from "__hss_bravo_itemrequest" s
join  "__hss_bravo_item_request_detail" d on s.id = d.id 
left join "__hss_schema_test_items" t on t.test_item_id = d.ma_vt

-- fixture postgresql-954733115325d3fc88f3
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from "__hss_bravo_product_lotsdate" _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-9898740f59f33ff31a2d
SELECT 
    p.__destination_id                        AS product_id,
    u.__destination_id                        AS sapo_variant_id
  FROM **FixtureVariable1** v
  JOIN **FixtureVariable2** p on v.ma_vt = p.ma_vt
  JOIN **FixtureVariable3** u on u.ma_vt = p.ma_vt and u.dvt = p.dvt
  where v.__id = @__id
  limit 1

-- fixture postgresql-9963649c544a70efb6d6
select 
  hbp.lo_yn,
  hbp.__destination_id as product_id,
  hbpu."__destination_id" as variant_id,
  hbi.so_luong as quantity,
  hbpld.__destination_id as lots_id
  from "__hss_bravo_lot_with_0_inventory"  hbi 
left join "__hss_bravo_products" hbp on hbi.ma_vt = hbp.ma_vt 
left join "__hss_bravo_productsunit" hbpu on (hbp.ma_vt = hbpu.ma_vt and hbp.dvt = hbpu.dvt )
left join "__hss_bravo_product_lotsdate" hbpld on 
hbi.lo = hbpld.ten_lo 
and hbp.ma_vt = hbpld.ma_vt 
and (hbpld."__status" & (2|4)) = 0 
and hbpld.__destination_id is not null
and hbi.ngay_hh = hbpld.ngay_hh
where hbi.__id = @__id

-- fixture postgresql-9a0421e35ee1466d0213
SELECT  
  t.id as sapo_order_id
FROM **FixtureVariable1** v
JOIN   "**FixtureVariable2**" t ON v.so = t.code
where v.__id = @__id

-- fixture postgresql-9cc0e5cff8835fff974d
select to_char(to_timestamp(c.modified_on, 'fixture') - INTERVAL 'fixture', 'fixture')  as modified_date 
  from "**FixtureVariable1**" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-9d033e3dadfc870b37c5
select 
  s.__id as __from_id,
  d.__id,
  t.test_item_id as __destination_id
from "**FixtureVariable1**" s
join  "**FixtureVariable2**" d on s.id = d.id 
left join "**FixtureVariable3**" t on t.test_item_id = d.ma_vt

-- fixture postgresql-9da2d4a4b20a01d987df
update __hss_bravo_productsunit
set __status = __status | 1
where ma_vt = @erp_code

-- fixture postgresql-9db4ed74d3b2c17cb1cc
select 
  i.__id as id  
from  "**FixtureVariable1**" i
where i.ma_vt = @ma_vt

-- fixture postgresql-9dd3d62a2769f9126296
SELECT 
    p.__destination_id                        AS product_id,
    u.__destination_id                        AS variant_id
  FROM __hss_bravo_product_lotsdate v
  JOIN __hss_bravo_products p on v.ma_vt = p.ma_vt
  JOIN __hss_bravo_productsunit u on u.ma_vt = p.ma_vt and u.dvt = p.dvt
  where v.__id = @__id
  limit 1

-- fixture postgresql-9e70f8c8684751376a99
SELECT
  gia
FROM "__hss_bravo_products_price"  WHERE ngay_hieuluc::timestamptz <= now() and ma_vt = @ma_vt and dvt = @dvt ORDER BY ngay_hieuluc::timestamptz desc nulls last LIMIT 1

-- fixture postgresql-9fad44c4b20c346dd1a1
select 
  u.ma_vt as ma_vt,
  u.he_so as he_so,
  u.dvt::varchar   as dvt,
  u.ngay_tao as ngay_tao,
  u.ngay_sua  as ngay_sua
from (select 
  hbp.ma_vt, 
  hbp.he_so, 
  hbp.ngay_tao,
  hbp.ngay_sua,
  array_agg(hbp.dvt) as dvt,
  array_length(array_agg(hbp.dvt),1) as array_length
from  "__hss_bravo_productsunit" hbp 
where hbp.he_so::numeric = 1 
group by hbp.ma_vt, hbp.he_so, hbp.ngay_tao, hbp.ngay_sua) u 
where u.array_length > 1 
limit @__limit

-- fixture postgresql-a03f12a658f3c0afb665
select 
  s.__id as __from_id,
  d.__id,
  t.test_item_id as __destination_id
from "__hss_bravo_iteminventory" s
join  "__hss_bravo_iteminventorydetail" d on s.id = d.id 
left join "__hss_schema_test_items" t on t.test_item_id = d.ma_vt

-- fixture postgresql-a24edd535f75e957b7d7
-- fixture
select ngay_sua
from "__hsr_conflictproductunit"
order by ngay_sua desc
limit 1;

-- fixture postgresql-a25063597adeee420ee1
select s.__id  as __from_id, case when s.lo is null and (p.lo_yn::numeric = 0) then p.__id else case when s.lo is not null and (p.lo_yn::numeric = 1) then t.__id else  null end end as __id, case when s.lo is null and (p.lo_yn::numeric = 0) then p.__destination_id else case when s.lo is not null and (p.lo_yn::numeric = 1) then t.__destination_id else null end end as __destination_id from "**FixtureVariable1**" s left join "**FixtureVariable2**" t on s.lo = t.ten_lo and s.ma_vt = t.ma_vt and s.ngay_hh = t.ngay_hh and t.__destination_id is not null left join "**FixtureVariable3**" p on s.ma_vt = p.ma_vt

-- fixture postgresql-a3faaac512300844ccf4
SELECT 
  v.ma_vt                         AS ma_vt,
  v.dvt                           AS dvt,
  v.ten_dvt                       AS ten_dvt,
  v.he_so                         AS he_so
FROM __hss_bravo_productsunit v
where exists (
  select 1 
  from __hss_bravo_products c 
  where 
    c.ma_vt = v.ma_vt
    and c.dvt = v.dvt
    and c.__id = @__id
)

-- fixture postgresql-a46b26201215971579a6
select
  p.ngay_sua as updated_at
from **FixtureVariable1** p
order by p.ngay_sua desc
limit 1;

-- fixture postgresql-a47383d8c4d8a349b461
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_dupliatelots"
order by __updated_at desc
limit 1;

-- fixture postgresql-a7b883d7b463746d976c
select modified_on 
from "**FixtureVariable1**"
order by modified_on desc
limit 1;

-- fixture postgresql-a7d1d2f6acb2e0cc6092
select 
  hbir.__id as __from_id,
  hbir.__id,
  hsop.id as __destination_id,
  hbir.id,
  lot.ma_vt, 
  lot.lots_dates, 
  lot.quantity,
  lot.lo_yn,
  hsop.id as variant_id,
  hsop.product_id
from "__hss_bravo_itemissues" hbir 
left join ( select 
    l.id, 
    l.ma_vt, 
    l.lo_yn,
    sum(l.after_quantity::numeric) as quantity,
    json_agg(json_build_object('fixture', l.__destination_id, 'fixture', 'fixture','fixture', l.after_quantity)) as lots_dates 
  from 
    (select distinct 
      hbird.ma_vt, 
      hbird.ma_lo, 
      (hbi.so_luong::numeric) as after_quantity, 
      hbpld.__destination_id, 
      hbird.id,
      hbp.lo_yn
    from "__hss_bravo_item_issues_detail_" hbird 
    left join "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt 
    left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt and hbpld.ngay_hh = hbird.ngay_hh
    left join "__hss_bravo_inventories" hbi on hbi.ma_vt = hbird.ma_vt and hbi.ma_kho = hbird.ma_kho and ((hbi.ma_lo is null and hbird.ma_lo is null) or hbi.ma_lo = hbird.ma_lo)) l 
  group by l.ma_vt, l.id, l.lo_yn) lot on hbir.id = lot.id 
left join "__hss_sapo_omni_products" hsop on hsop.sku = lot.ma_vt and (hsop.__status & 2) = 0 and (hsop.__status & 4) = 0
where hbir.__id = @__id

-- fixture postgresql-a97ef280a3b29f05c743
select created_at, updated_at, sapo_variant_id
from "__hsr_report_products_price"
order by created_at desc, updated_at desc
limit 1;

-- fixture postgresql-a98b2951ab600f874da1
select  
  hbir.__id as __from_id,
  hbird.__id,
  case when (hbp.lo_yn::numeric = 1) then  hbpld.__destination_id else hbird.ma_vt end as __destination_id
from 
"**FixtureVariable1**" hbir 
left join "**FixtureVariable2**" hbird on hbir.id = hbird.id  and hbir.ma_kho = hbird.ma_kho
left join "**FixtureVariable3**" hbp on hbp.ma_vt= hbird.ma_vt
left join "**FixtureVariable4**" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt and (hbpld."__status" & (2|4)) = 0

-- fixture postgresql-aaf452c0ccec16b77425
select 
  i.__id as id  
from  "**FixtureVariable1**" i
where i.ma_kho in (select erp_location_id from "**FixtureVariable2**" where allowed_stock_sync::numeric = 1)

-- fixture postgresql-ab73055494f3f8d02021
select 
  s.__id  as __from_id,
  case when s.ma_lo is null and (p.lo_yn::numeric = 0) then p.__id else
    case when s.ma_lo is not null and (p.lo_yn::numeric = 1) then t.__id else  null end end as __id,
  case when s.ma_lo is null and (p.lo_yn::numeric = 0) then p.__destination_id else 
    case when s.ma_lo is not null and (p.lo_yn::numeric = 1) then t.__destination_id else null end end as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on s.ma_lo = t.ma_lo and s.ngay_hh = t.ngay_hh and s.ma_vt = t.ma_vt
left join "**FixtureVariable3**" p on s.ma_vt = p.ma_vt

-- fixture postgresql-ac2bb0eae355c88f984c
select 
      hbir.__id as __from_id,
      hbird.__id,
      hbp.__destination_id
    from "__hss_bravo_itemrequest" hbir 
    left join  "__hss_bravo_item_request_detail" hbird on hbir.id = hbird.id and hbir.ma_kho = hbird.ma_kho
    left join  "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt 
    left join  "__hss_sapo_omni_products" sp on hbp.__destination_id = sp.product_id and (sp.__status & 2) = 0 and (sp.__status & 4) = 0

-- fixture postgresql-ac81bf4252488e2bae03
select 
  s.__id                  as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.__source_id = s.__source_id

-- fixture postgresql-ad8626cca293448b3f74
select 
      hbir.__id as __from_id,
      hbird.__id,
      hbp.__destination_id
    from "__hss_bravo_iteminventory" hbir 
    left join  "__hss_bravo_iteminventorydetail" hbird on hbir.id = hbird.id and hbird.ma_kho = hbir.ma_kho and hbird.ma_khonhap = hbir.ma_khonhap
    left join  "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt 
    left join  "__hss_sapo_omni_products" sp on hbp.__destination_id = sp.product_id and (sp.__status & 2) = 0 and (sp.__status & 4) = 0

-- fixture postgresql-af49d7964ba34f314f14
SELECT 
  v.bravo_order_status                        
FROM "**FixtureVariable1**" v
where v.sapo_order_status = @status

-- fixture postgresql-b10523203765d3a373d4
select 
  ld.__id as __from_id, 
  pld.__id,
  pld.ma_lo as __destination_id
  from 
    __hss_bravo_product_lotsdate ld
  left join 
  (select  
  l.__id,
  l.ma_lo, 
  l.ma_vt,
  l.ngay_hh,
  row_number() over (partition by l.ma_lo, l.ma_vt order by l.ngay_hh) as __rn  
  from __hss_bravo_product_lotsdate l
  ) pld
  on ld.ma_lo = pld.ma_lo and ld.ma_vt = pld.ma_vt and ld.ngay_hh = pld.ngay_hh  
  where pld.__rn = 1

-- fixture postgresql-b286513e55da41162545
select  
  hbir.__id as __from_id,
  hbird.__id,
  case when (hbp.lo_yn::numeric = 1) then  hbpld.__destination_id else hbird.ma_vt end as __destination_id
from 
"__hss_bravo_itemrequest" hbir 
left join "__hss_bravo_item_request_detail" hbird on hbir.id = hbird.id 
left join "__hss_bravo_products" hbp on hbp.ma_vt= hbird.ma_vt
left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt

-- fixture postgresql-b2f4655f8e5a329a4251
select  
  hbir.__id as __from_id,
  hbird.__id,
  case when (hbp.lo_yn::numeric = 1) then  hbpld.__destination_id else hbird.ma_vt end as __destination_id
from 
"__hss_bravo_itemrequest" hbir 
left join "__hss_bravo_item_request_detail" hbird on hbir.id = hbird.id  and hbir.ma_kho = hbird.ma_kho
left join "__hss_bravo_products" hbp on hbp.ma_vt= hbird.ma_vt
left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt and (hbpld."__status" & (2|4)) = 0

-- fixture postgresql-b53e641fe08be67a7a88
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.id = s.id and t.ma_kho = s.ma_kho and t.ma_khonhap = s.ma_khonhap

-- fixture postgresql-b5e7643007fb65d5051b
select 
  sps.ma_vt       as ma_vt,
  sps.ton         as erp_ton, 
  sps.ma_lo		as erp_ma_lo, 
  sps.ma_kho		as erp_ma_kho, 
  pv.available 	as sapo_ton, 
  pv.lots_number	as sapo_ma_lo,
  pv.location_id  as sapo_ma_kho,
  ABS(sps.ton::numeric - pv.available::numeric)::text as do_lech_ton,
  case when sps.__destination_id is not null then 'fixture'  else
    case when sps.__destination_id = '{}' then 'fixture'  else 
    'fixture' end end as sync_status,
  case when (sps.ton::numeric - pv.available::numeric) = 0 then 'fixture' else
  case when (sps.ton::numeric < 0) and (pv.available::numeric = 0) then 'fixture' 
       when pv.status = 'fixture' and (sps.ton::numeric = 0) then 'fixture'
       when sps.__status = 2 and (pv.available::numeric = 0) then 'fixture' else 'fixture' end end as status
from "**3SProductStocksTableName**" sps
join "**3SProductsTableName**" hsp on sps.ma_vt = hsp.ma_vt
join "**FixtureVariable1**" hsl on sps.ma_kho = hsl.erp_location_id 
join "**FixtureVariable2**" pv 
on  hsp."__destination_id"  = pv.product_id 
  and hsl.sapoomni_location_id = pv.location_id 
  and REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(pv.lots_number, 'fixture', '-'),'fixture',' '),'fixture','/'),'fixture','.'),'fixture','fixture') = sps.ma_lo
limit @limit

-- fixture postgresql-b744bdddd21fe4747894
SELECT
  gia
FROM "**FixtureVariable1**"  WHERE ngay_hieuluc::timestamptz <= now() and ma_vt = @ma_vt and he_so = @he_so ORDER BY ngay_hieuluc::timestamptz desc nulls last LIMIT 1

-- fixture postgresql-b776c2ee28df02c6763d
select 
  hsoso.id                             as sapo_order_id,
  hsoso.code                           as sapo_order_code, 
  hsoso.completed_on                   as sapo_completed_order,  
  hsoso.status                         as sapo_order_status,
  l.erp_location_id                    as location_code,
  hsoso.total                          as sapo_order_total,
  case when  hsoso."__pushed_notes" is not null then hsoso."__pushed_notes" else 'fixture' end as error_message
from "**FixtureVariable1**" hsoso 
join "**FixtureVariable2**" l on hsoso.location_id = l.sapo_omni_location_id 
left join "**FixtureVariable3**" pc on pc.key = 'fixture'
where hsoso."__is_valid" = true  and hsoso.__destination_id is null and l.allowed_order_sync::numeric = 1
and lower(l.type) = lower(pc.value)
limit @__limit

-- fixture postgresql-b91165855eac55127cf2
select distinct 
  v1.product_id   as sapo_product_id,
  v1.variant_id   as sapo_variant_id,
  v1.id           as sapo_lots_id,
  v1.lots_number  as sapo_lots_number,
  v1.lots_date_status as sapo_lots_status,
  v1.created_on   as sapo_created_on,
  v4.location_id  as sapo_location_id,
  v4.available,
  l.erp_location_id as location_id
from __hss_sapo_omni_sapoomnilotsdate v1
join "__hss_sapo_omni_sapoomnilotsdatestock" v4 on v1.id = v4.id 
join __hss_schema_location l on v4.location_id = l.sapo_omni_location_id
where not exists( select v3.ma_lo from  __hss_bravo_product_lotsdate v3 where v3.__destination_id = v1.id and v3."__status" != 33 )  
and v4.available::numeric  > 0
and v1.id > '{{ fixture_value }}'
OR v1.id = '{{ fixture_value }}' and v4.location_id > '{{ fixture_value }}'
ORDER BY v1.id, v4.location_id

-- fixture postgresql-bc37c567a70967303be2
update __hss_3s_products_price
set __status = __status | 1
where ngay_bd::timestamp  < now() and ngay_kt::timestamp > now();

-- fixture postgresql-bd3652e79fb1ddd637d8
select id
from "__hss_sapo_omni_purchaseorder"
where 
  code = @code
limit 1;

-- fixture postgresql-bd4fc98e6d235559e42e
select created_at, updated_at, sapo_variant_id
from "**FixtureVariable1**"
order by created_at desc, updated_at desc
limit 1;

-- fixture postgresql-bf0ca611926122c3fb70
-- fixture
select __updated_at - (60*60*24*1000)
from "__hsr_productprice"
order by __updated_at desc
limit 1;

-- fixture postgresql-bf12d6ce07b935faaced
select
  s.__id,
  s.__id as __from_id,
  p.payment_method_id as __destination_id,
  s.code,
  s.total::numeric,
  p.id,
  p.amount,
  p.order_id,
  p.paid_amount::numeric,
  p.payment_method_id,
  m.method_name
from __hss_sapo_omni_sales_orders s
left join __hss_sapo_omni_sales_orders_prepayment p on s.id = p.order_id 
left join __hss_schema_prepayment_method m on p.payment_method_id = m.sp_method_id

-- fixture postgresql-bf1bb87dda0189135725
select
  i.__id as id
from  "**FixtureVariable1**" i
where i.__id = @inventory_id

-- fixture postgresql-bf4cb058708639d29b50
select 
  ma_vt          as ma_vt,
  ten_vt         as ten_vt,
  ma_kho         as ma_kho,
  ma_lo          as ma_lo,
  ngay_hh        as ngay_hh,
  so_luong       as bravo_so_luong,
  __pushed_notes as sapo_so_luong,
  case when ma_lo is null and so_luong is null then 'fixture' else 'fixture' end as loai_san_pham,
  (coalesce(__pushed_notes::numeric, 0) - so_luong::numeric)::varchar as do_lech,
  case when (so_luong::numeric < 0) and (__pushed_notes::numeric = 0) then 'fixture' else
  case when ma_kho = 'fixture' then 'fixture' else 'fixture' end end as status
from 
  __hss_bravo_inventorycompared 
   where (coalesce(__pushed_notes::numeric, 0) - so_luong::numeric) != 0
   and __destination_id != '{}'
   limit @limit

-- fixture postgresql-bfa4e1b182ba5d2d9857
SELECT 
    v.value                       AS delivering_status
  FROM **FixtureVariable1** v
  where v.__status & (2|4) = 0 and v.key = 'fixture'

-- fixture postgresql-c0ec5998660529bf5868
select 
  s.__id as __from_id,
  s.__id,
  t.test_item_id as __destination_id
from "__hss_bravo_inventories" s
join "__hss_schema_test_items" t on t.test_item_id = s.ma_vt

-- fixture postgresql-c1238d251685ece9f8f8
select  
  hbirr.__id          as __from_id,
  hbirr.__id,
  case when lower(hbird.item_product_type) = lower(pc.value) then hbird.item_id else srld.lots_id end as __destination_id
from "**FixtureVariable1**"  hbirr 
join "**FixtureVariable2**" as hbir on hbirr.__source_id = hbir.__source_id and hbirr.ma_kho = hbir.ma_kho
join "**FixtureVariable3**"  hbird on hbir.__destination_id = hbird.purchase_order_id
left join "**FixtureVariable4**" srld on srld.item_id = hbird.item_id
left join "**FixtureVariable5**" pc on pc.key = 'fixture'

-- fixture postgresql-c1b63ce69c3ad778cf0d
select
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_sapo_omni_order_cancelled" s
left join "__hss_sapo_omni_salesorder" t on t.__source_id = s.__source_id
  and coalesce(t.__destination_id, '') <> '{}'

-- fixture postgresql-c44795ef498889f524a2
-- fixture
select ngay_sua
from "__hsr_unitmisssingpricelist"
order by ngay_sua desc
limit 1;

-- fixture postgresql-c49395402d46480b76c4
select 
      hbir.__id as __from_id,
      hbird.__id,
      hbp.__destination_id
    from "__hss_bravo_iteminventory" hbir 
    left join  "__hss_bravo_iteminventorydetail" hbird on hbir.id = hbird.id 
    left join  "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt 
    left join  "__hss_sapo_omni_products" sp on hbp.__destination_id = sp.product_id and (sp.__status & 2) = 0 and (sp.__status & 4) = 0

-- fixture postgresql-c4ed66f1a22d4ae18e4e
select  
  hbir.__id as __from_id,
  hbird.__id,
  case when (hbp.lo_yn::numeric = 1) then  hbpld.__destination_id else hbird.ma_vt end as __destination_id
from 
"__hss_bravo_iteminventory" hbir 
left join "__hss_bravo_iteminventorydetail" hbird on hbir.id = hbird.id 
left join "__hss_bravo_products" hbp on hbp.ma_vt = hbird.ma_vt
left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt

-- fixture postgresql-c52f9ea0ce8e922019ee
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id as __destination_id
from "__hss_bravo_products_price" s
join "__hss_bravo_productsunit" t on t.ma_vt = s.ma_vt and t.he_so::numeric = s.he_so::numeric

-- fixture postgresql-c83b7fc0fb3084d647b6
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sapo_omni_sapoomnilotsdate _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-c9153974e82e4a11fe26
select  
  hbirr.__id          as __from_id,
  hbirr.__id,
  case when lower(hbird.item_product_type) = lower(pc.value) then hbird.item_id else srld.lots_id end as __destination_id
from "__hss_bravo_item_request_receipt"  hbirr 
join "__hss_bravo_itemrequest" as hbir on hbirr.__source_id = hbir.__source_id and hbirr.ma_kho = hbir.ma_kho
join "__hss_sapo_omni_purchaseorderline"  hbird on hbir.__destination_id = hbird.purchase_order_id
left join "__hss_sapo_omni_purchaseorder_lotsdate" srld on srld.item_id = hbird.item_id
left join "schema_profile_config" pc on pc.key = 'fixture'

-- fixture postgresql-c9302f68bb78695d2870
select 
  s.__id as __from_id,
  v.__id,
  t.ma_vt as__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" v on s.id = v.id
left join "**FixtureVariable3**" t on v.ma_vt = t.ma_vt and v.ma_kho = t.ma_kho

-- fixture postgresql-cc21696c346c298a6cae
select to_char(to_timestamp(c.modified_on, 'fixture') - INTERVAL 'fixture', 'fixture')  as modified_date 
  from "__hss_sapo_omni_purchaseorder" c
  where c.modified_on is not null
  order by c.modified_on desc
  limit 1;

-- fixture postgresql-cdb1ccaf868419d4c164
select trimmed_lots_number  from "**FixtureVariable1**" where erp_lots_number = @erp_lots_number

-- fixture postgresql-cf846ce132f2cd8b4571
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sapo_omni_sales_orders _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-cf97923a11139b26d9d3
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from "__hss_bravo_productsunit_factor" _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-cfd2737e4ec0e909d085
SELECT
  sp.id as variant_id,
  sp.product_id,
  sp.sku,
  sp.unit
FROM __hss_sapo_omni_products sp WHERE sp.sku = @sku

-- fixture postgresql-d0dd0a7e2ae25f86dfac
-- fixture
select modified_on
from "**FixtureVariable1**"
order by modified_on desc
limit 1;

-- fixture postgresql-d2a34b04bf13884d30af
select __destination_id
from "**FixtureVariable1**"
where 
  id = @id and ma_khonhap = @ma_khonhap and ma_kho = @ma_kho

-- fixture postgresql-d4316442e1d00c95ef18
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_bravo_item_request_receipt" s
left join "__hss_bravo_itemrequest" t on t.id = s.id and s.ma_kho = t.ma_kho

-- fixture postgresql-d444a1972f986a68ebde
select 
  s.__id                    as __from_id,
  s.__id,
  t.erp_location_id   as __destination_id
from "__hss_sapoomni_onlineorders" s
left join "__hss_schema_location" t on t.sapo_omni_location_id = s.location_id
left join "schema_profile_config" pc on pc.key = 'fixture'
where t.allowed_order_sync::numeric = 1 and lower(t.type) = lower(pc.value)

-- fixture postgresql-d5364c02aeae6f87c966
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" t on t.ma_vt = s.ma_vt and t.he_so::numeric = s.he_so::numeric

-- fixture postgresql-d77c84b43cb557ae21bd
select 
  hsop.sku            as bravo_sku,
  hsop.id             as sapo_product_id,
  hsop.unit           as sapo_unit,
  hsop.modified_on    as modified_on 
  from  "__hss_sapo_omni_products" hsop 
  where not exists (select 1 from __hss_bravo_productsunit hbp where  hsop.id = hbp."__destination_id" and hbp.dvt = hsop.unit)
  limit @__limit

-- fixture postgresql-d7aa861bd488fc962169
select 
  s.__id as __from_id,
  t.__id,
  t.__destination_id
from "__hss_bravo_itemiventoryship" s
left join "__hss_bravo_iteminventory" t on s.id = t.id and s.ma_kho = t.ma_kho and s.ma_khonhap = t.ma_khonhap

-- fixture postgresql-d9825e8324c993db9812
SELECT
  gia
FROM "__hss_bravo_products_price"  WHERE ngay_hieuluc::timestamptz <= now() and ma_vt = @ma_vt and he_so = @he_so ORDER BY ngay_hieuluc::timestamptz desc nulls last LIMIT 1

-- fixture postgresql-da98f04a221bfbd492ea
select 
  s.__id                  as __from_id,
  s.__id,
  t.sapo_omni_location_id as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.erp_location_id = s.ma_kho
where t.allowed_stock_sync = '1'

-- fixture postgresql-dae9f2aa787a6c299d06
with 
  sapo as (select  
      slds.id   as lots_id,
      sl.erp_location_id,
      slds.available,
      sl.location_code,
      slds.product_id,
      slds.variant_id,
      slds.lots_number
    from  __hss_sapo_omni_sapoomnilotsdatestock slds
    join __hss_schema_location sl on slds.location_id = sl.sapo_omni_location_id),
  bravo as (
    select i.ma_kho as erp_location_id, 
    pld.__destination_id as lots_id
    from 
    __hss_bravo_inventories i 
    join __hss_bravo_product_lotsdate pld 
    on i.ma_vt = pld.ma_vt and i.ma_lo = pld.ma_lo and i.ngay_hh = pld.ngay_hh )
    select 
      sapo.lots_id         as sapo_lots_id, 
      sapo.erp_location_id as bravo_location_id,
      sapo.available       as sapo_available,
      sapo.location_code   as sapo_location_name,
      sapo.product_id      as sapo_product_id,
      sapo.variant_id      as sapo_variant_id,
      sapo.lots_number     as sapo_lots_number
    from sapo 
    left join bravo on bravo.lots_id = sapo.lots_id and sapo.erp_location_id = bravo.erp_location_id
    where bravo.lots_id is null  and sapo.available::numeric  > 0
limit @__limit

-- fixture postgresql-db9123da267435eb7693
select 
  l.ma_vt                    as ma_vt,
  l.ma_lo                    as ma_lo,
  pp.ten_vt                  as ten,
  l.ngay_sua                 as ngay_sua,
  l.ngay_hh                  as ngay_hh,
  case when l.__destination_id is not null  
  then 'fixture' else 'fixture' end as __notes
from  __hss_bravo_product_lotsdate l
left join __hss_bravo_products pp on pp.ma_vt = l.ma_vt
where (l.ngay_sua > @updated_at or @update_at = '') and pp.ma_vt is null
order by l.ngay_sua

-- fixture postgresql-dc06adf1900304af329c
select 
  lot.lots_dates, 
  lot.quantity,
  lot.lo_yn,
  lot.variant_id,
  lot.product_id
from "__hss_bravo_iteminventory" hbir 
left join ( select 
    l.id, 
    l.ma_vt, 
    l.lo_yn,
    l.ma_kho,
    l.ma_khonhap,
    l.product_id,
    l.variant_id,
    sum(l.so_luong::numeric) as quantity,
    json_agg(json_build_object('fixture', l.lots_id, 'fixture', l.lots_number, 'fixture', l.so_luong)) as lots_dates 
  from 
    (select distinct 
      hbird.ma_vt, 
      hbird.ma_lo, 
      (hbird.so_luong::numeric) as so_luong, 
      hbpld.__destination_id as lots_id, 
      hbp2.__destination_id  as variant_id,
      hbp.__destination_id   as product_id,
      hbird.id,
      hbp.lo_yn,
      hbird.ma_kho,
      hbird.ma_khonhap,
      case when ldms.trimmed_lots_number is not null then ldms.trimmed_lots_number                    
      else hsold.lots_number end as lots_number
    from "__hss_bravo_iteminventorydetail" hbird 
    left join "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt 
    left join "__hss_bravo_productsunit" hbp2 on hbird.ma_vt = hbp2.ma_vt and hbird.dvt = hbp2.dvt
    left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo  = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt and hbpld.ngay_hh = hbird.ngay_hh
    left join "__hss_sapo_omni_sapoomnilotsdate" hsold on hbpld.__destination_id = hsold.id
    left join "__hss_schema_lot_dates" ldms on ldms.erp_lots_number = hbpld.ma_lo ) l 
  group by l.ma_vt, l.id, l.lo_yn, l.ma_kho, l.ma_khonhap, l.product_id, l.variant_id) lot on hbir.id = lot.id 
  and hbir.ma_kho = lot.ma_kho and hbir.ma_khonhap = lot.ma_khonhap

-- fixture postgresql-dd3e92214bebe29e4272
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "__hss_sapo_omni_salesorder" _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-dd469490c0d1d41df7c1
select distinct
  i.__id as id  
from  "__hss_sapo_omni_salesorderline" l
join "__hss_bravo_productsunit" v on v.__destination_id = l.variant_id
join "__hss_bravo_inventories" i on i.ma_vt = v.ma_vt
where l.order_id = @order_id 
and i.ma_kho = (select erp_location_id from "__hss_schema_location" where sapo_omni_location_id = @location_id and allowed_stock_sync::numeric = 1)

-- fixture postgresql-df664b3741b7d70b6b11
select 
  s.__id                    as __from_id,
  s.__id,
  t.erp_location_id   as __destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.sapo_omni_location_id = s.location_id
left join "**FixtureVariable3**" pc on pc.key = 'fixture'
where t.allowed_order_sync::numeric = 1 and lower(t.type) = lower(pc.value)

-- fixture postgresql-e03367b0135dcff0de50
select 
  o.id                  as sapo_order_id,
  o.code                as sapo_order_code,
  o.created_on          as sapo_order_created_on,
  o.status              as sapo_order_status,
  o.total               as sapo_order_total,
  o.total_discount      as sapo_order_total_discount,
  o.channel             as sapo_channel,
  o.location_id         as sapo_location_id
from 
  __hss_sapoomni_onlineorders o
where o.__destination_id is not null and o.__destination_id != '{}' 
limit @__limit

-- fixture postgresql-e03526c2681280ffbfae
select 
    p.ma_vt                as bravo_sku, 
    sapo.id                as sapo_variant_id, 
    sapo.unit			   as sapo_current_unit, 
    sapo.sku			   as sapo_sku,
    sapo.product_id		as sapo_product_id,
    case when u.replacement_unit is not null then 'fixture' else 'fixture' end as source_system,
    case when p.__destination_id is not null then 'fixture' else 'fixture' end as bravo_unit_sync_status
  from 
    (select 
      op.id, 
      op.unit, 
      op.sku, 
      op.product_id 
    from "**FixtureVariable1**" op 
  where not exists (select 1 from "**FixtureVariable2**" u where u.replacement_unit = op.unit or u.unit = op.unit )) sapo
left join "**FixtureVariable3**" p on sapo.product_id = p.__destination_id
left join "**FixtureVariable2**" u on sapo.unit = u.unit 
limit @limit

-- fixture postgresql-e13643c6c9b02c9f7815
select 
  l.location_id,
  l.product_id,
  l.variant_id,
  l.id as lots_id,
  l.lots_number,
  l.available,
  s.ma_kho,
  s.ma_vt,
  s.ma_lo
from __hss_sapo_omni_lots_date l
left join __hss_schema_location m on l.location_id = m.sapoomni_location_id
left join __hss_3s_products p on l.product_id = p.__destination_id
left join __hss_3s_product_stocks_v2 s on p.ma_vt = s.ma_vt and m.erp_location_id = s.ma_kho and l.lots_number = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(l.lots_number, 'fixture', '-'),'fixture',' '),'fixture','/'),'fixture','.'),'fixture','fixture')
where l.lots_number = @lots_number and l.product_id = @product_id and l.location_id = @location_id

-- fixture postgresql-e2dc77dd00b6dff53de6
SELECT
  gia
FROM __hss_3s_products_price  WHERE (ngay_kt::timestamptz > now() or ngay_kt is null) and ma_vt = @ma_vt and dvt = @dvt and active = '1' and __status != 3 and __status != 2 ORDER BY loai_gia::numeric asc nulls last, ngay_bd::timestamp asc nulls last, ngay_kt::timestamp asc nulls last limit 1

-- fixture postgresql-e40bbfbb397d00b2063b
select sapo_omni_location_id
from __hss_schema_location
where 
  erp_location_id = @location_id
  and allowed_sync = '1'
limit 1;

-- fixture postgresql-e613b9377b758b80decc
SELECT 
    p.__destination_id                        AS product_id,
    u.__destination_id                        AS sapo_variant_id
  FROM __hss_bravo_product_lotsdate v
  JOIN __hss_bravo_products p on v.ma_vt = p.ma_vt
  JOIN __hss_bravo_productsunit u on u.ma_vt = p.ma_vt and u.dvt = p.dvt
  where v.__id = @__id
  limit 1

-- fixture postgresql-e61e74612bc8480a04d2
SELECT
  l.erp_location_id
FROM "**FixtureVariable1**" s
LEFT JOIN "**FixtureVariable2**" l on s.location_id = l.sapo_omni_location_id
LEFT JOIN "**FixtureVariable3**" pc on pc.key = 'fixture'
WHERE l.allowed_order_sync::numeric = 1 and lower(l.type) = lower(pc.value) and s.__id = @__id

-- fixture postgresql-e7137f1f122913ef6b93
select 
  hbir.__id as __from_id,
  hbird.__id,
  hbp.__destination_id
from "**FixtureVariable1**" hbir 
left join  "**FixtureVariable2**" hbird on hbir.id = hbird.id 
left join  "**FixtureVariable3**" hbp on hbird.ma_vt = hbp.ma_vt

-- fixture postgresql-e71aada467087593d1b6
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on
from "**FixtureVariable1**" _
where _.modified_on is not null and _.modified_on != ''
order by _.modified_on desc
limit 1;

-- fixture postgresql-e7e0870cc059a47aaa30
select 
  s.__id               as __from_id,
  t.__id,
  t.__destination_id
from "__hss_spo_bravo_onlinesalesorderstatuses" s
left join "__hss_sapoomni_onlineorders" t on t.__source_id = s.__source_id

-- fixture postgresql-e82c1c7c1d4972cd6e37
select 
  s.__id as __from_id,
  s.__id,
  pp.ma_vt as __destination_id,
  ep.ma_vt as erp_id,
  sp.product_id,
  l.variant_id,
  sp.sku,
  l.quantity,
  l.stock_transfer_id,
  ld.lots_number,
  ld.quantity as lots_date_quantity,
  pp.dvt,
  pp.ma_vt,
  pp.ty_le,
  CAST((CAST(pp.ty_le AS FLOAT) * CAST(ld.quantity AS FLOAT)) as varchar) as erp_quantity
from __hss_sapo_omni_stock_transfer s
left join __hss_sapo_omni_stock_transfer_line_items l on l.stock_transfer_id = s.id
left join __hss_sapo_omni_stock_transfer_lots_date ld on l.id = ld.line_item_id
left join __hss_sapo_omni_products sp on sp.product_id = l.product_id and sp.id = l.variant_id and sp.__destination_id is distinct from '{}'
left join __hss_3s_products ep on sp.sku = ep.ma_vt and ep.__destination_id is distinct from '{}'
left join __hss_3s_products_price pp on l.variant_id = pp.__destination_id

-- fixture postgresql-e98ba899cb7c33cee183
SELECT 
  v.__id as __from_id,
  p.__id,
  u.__destination_id as __destination_id
FROM __hss_bravo_product_lotsdate v
JOIN __hss_bravo_products p on v.ma_vt = p.ma_vt
JOIN __hss_bravo_productsunit u on u.ma_vt = p.ma_vt and u.dvt = p.dvt
WHERE u.__destination_id != '{}'
AND  u.__destination_id != '{}'

-- fixture postgresql-ea55b25eb94ed4943b29
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from __hss_3s_products _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-ea5dc6268b0ff4e2801d
select 
  hbir.__id as __from_id,
  hbird.__id,
  hbp.__destination_id
from "__hss_bravo_itemissues" hbir 
left join  "__hss_bravo_item_issues_detail_" hbird on hbir.id = hbird.id 
left join  "__hss_bravo_products" hbp on hbird.ma_vt = hbp.ma_vt

-- fixture postgresql-eaa4e93b7c7a0675d633
select 
  s.__id as __from_id,
  d.__id,
  t.test_item_id as __destination_id
from "__hss_sapo_omni_salesorder" s
join  "__hss_sapo_omni_salesorderline" d on s.id = d.order_id
join  "__hss_bravo_productsunit" u on u.__destination_id = d.variant_id
left join "__hss_schema_test_items" t on t.test_item_id = u.ma_vt

-- fixture postgresql-eac2b0e4a0f8d7dd43cf
SELECT
  p.loai_thuoc as loai_thuoc,
  case when c.sapo_category_id is not null then c.sapo_category_id else '1' end as sapo_category_id
FROM __hss_bravo_products p
LEFT JOIN __hss_schema_product_categories c on p.loai_thuoc = c.erp_loai_thuoc
WHERE p.__id = @__id

-- fixture postgresql-ecdcabb4059a6c5e0f44
SELECT 
  v.tax_number           as tf_customer_tax_number
FROM "__hss_sapo_omni_customers" v
where v.id = @customer_id

-- fixture postgresql-ef96cee50c217292d62a
select c.modified_on as modified_date 
from __hss_sapo_omni_customers c
where c.modified_on is not null
order by c.modified_on desc
limit 1;

-- fixture postgresql-f05859efdac679daa304
select
    p.amount,
    m.erp_method_id
  from __hss_sapoomni_onlineorders s
  left join __hss_sapo_omni_salesorderpayment p on s.id = p.order_id 
  left join __hss_schema_prepayment_method m on p.payment_method_id = m.sp_method_id
  where s.__id = @__id

-- fixture postgresql-f0ed377e4040968a7e55
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sapo_omni_lots_date _ where _.modified_on is not null and _.modified_on != '' order by _.modified_on desc limit 1;

-- fixture postgresql-f1567aec5c8eb60d75ac
select  
  hbir.__id as __from_id,
  hbird.__id,
  case when (hbp.lo_yn::numeric = 1) then  hbpld.__destination_id else hbird.ma_vt end as __destination_id
from 
"__hss_bravo_itemissues" hbir 
left join "__hss_bravo_item_issues_detail_" hbird on hbir.id = hbird.id 
left join "__hss_bravo_products" hbp on hbp.ma_vt= hbird.ma_vt
left join "__hss_bravo_product_lotsdate" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt  and (hbpld."__status" & (2|4)) = 0

-- fixture postgresql-f160ec32f32da0801398
select 
  p.ma_vt              as bravo_sku,
  sp.unit,
  sp.sku               as sapo_sku,
  sp.product_id  as sapo_product_id,
  sp.id  as sapo_variant_id,
  sp.modified_on as modified_on,
  case when p.__destination_id is not null then 'fixture' else 'fixture' end as __notes,
  case when l.variant_id is not null then 'fixture' else 'fixture' end as hint
from __hss_sapo_omni_products sp 
left join __hss_schema_unit u on sp.unit = u.unit or sp.unit = replacement_unit
left join __hss_bravo_products p on sp.product_id = p.__destination_id 
left join __hss_sapo_omni_salesorderline l on sp.id = l.variant_id
where not exists(select ma_vt from  __hss_bravo_productsunit pu where pu.__destination_id = sp.id)
and (@updated_at = '' or sp.modified_on > @updated_at)

-- fixture postgresql-f4f7556ed3a3f72bdbcc
update __hss_3s_product_stocks_v2
set __status = __status | 1
where ma_vt = @ma_vt and ma_kho = @ma_kho and (ma_lo = @ma_lo)

-- fixture postgresql-f55376be41d8e78d55e5
select 
    hbir.__destination_id as sapo_purchase_order_id,
    lot.lots_dates, 
    lot.item_quantity as accepted_quantity,
    lot.line_item_id,
    lot.item_product_type
  from "**FixtureVariable1**"  hbirr 
  join "**FixtureVariable2**" as hbir on hbir.__source_id = hbirr.__source_id and hbirr.ma_kho = hbir.ma_kho
  left join ( select 
      l.item_id as line_item_id,
      l.purchase_order_id,
      l.item_product_type,
      l.item_quantity,
      json_agg(json_build_object('fixture', l.lots_id, 'fixture', l.so_luong)) as lots_dates 
    from 
      (select distinct 
        hbird.item_id,
        hbird.item_product_type, 
        hbird.purchase_order_id,
        hbird.item_quantity,
        srld.lots_quantity    as so_luong, 
        srld.lots_id
      from "**FixtureVariable3**"  hbird 
      left join "**FixtureVariable4**" srld on srld.item_id = hbird.item_id) l 
      group by l.purchase_order_id, l.item_id, l.item_quantity, l.item_product_type) lot on hbir.__destination_id = lot.purchase_order_id
  where hbirr.__id = @__id

-- fixture postgresql-f703e17971b74f1597fe
SELECT 
          p.__destination_id              AS product_id,
          p.ten_vt                        AS ten_vt
        FROM __hss_bravo_productsunit v
        JOIN __hss_bravo_products p on v.ma_vt = p.ma_vt
        where v.__id = @__id

-- fixture postgresql-fbbb260f63889a60578b
SELECT 
  v.__id as __from_id,
  p.__id,
  p.__destination_id as __destination_id
FROM **FixtureVariable1** v
JOIN **FixtureVariable2** p on v.ma_vt = p.ma_vt
WHERE p.lo_yn::numeric = 1

-- fixture postgresql-fc6f8676138ce3abc664
select to_char(to_timestamp(ngay_sua, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at from "__hss_bravo_products" _ where _.ngay_sua is not null and _.ngay_sua != '' order by _.ngay_sua desc limit 1;

-- fixture postgresql-fccbde9128b6aa7b2654
select  
  hbir.__id as __from_id,
  hbird.__id,
  case when (hbp.lo_yn::numeric = 1) then  hbpld.__destination_id else hbird.ma_vt end as __destination_id
from 
"**FixtureVariable1**" hbir 
left join "**FixtureVariable2**" hbird on hbir.id = hbird.id and hbird.ma_kho = hbir.ma_kho and hbird.ma_khonhap = hbir.ma_khonhap
left join "**FixtureVariable3**" hbp on hbp.ma_vt = hbird.ma_vt
left join "**FixtureVariable4**" hbpld on hbird.ma_lo = hbpld.ma_lo and hbird.ma_vt = hbpld.ma_vt and (hbpld."__status" & (2|4)) = 0

-- fixture postgresql-fefe5b95f362f12d05de
select 
  hbp.__id as __from_id,
  hbp2.__id,
  hbp2.__destination_id as __destination_id
from "**FixtureVariable1**" hbp 
left join "**FixtureVariable2**" hbp2 on hbp.ma_vt = hbp2.ma_vt

