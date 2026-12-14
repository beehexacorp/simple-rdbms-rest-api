-- fixture postgresql-06b6226fcface2d0a5bf
select modified_on
from __hss_sapo_fulfillments p
order by p.modified_on desc
limit 1;

-- fixture postgresql-10bd7fcbac2f758b27e3
select modified_on
from __hss_sapo_categories p
order by p.modified_on desc
limit 1;

-- fixture postgresql-259f74a2e0598c599f89
select modified_on
from __hss_sapo_warranty_claim_cards p
order by p.modified_on desc
limit 1;

-- fixture postgresql-52ff3557bc86166cafc1
select modified_on
from __hss_sapo_sales_orders p
order by p.modified_on desc
limit 1;

-- fixture postgresql-731e6770e94f8c0a4e6a
select modified_on
from __hss_sapo_warranty_cards p
order by p.modified_on desc
limit 1;

-- fixture postgresql-9d2b1b49333db29530da
select modified_on
from __hss_sapo_customers p
order by p.modified_on desc
limit 1;

-- fixture postgresql-a30889a3fc72c53828b5
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on
from __hss_sapo_shipping_collations p
where p.modified_on is not null and p.modified_on != ''
order by p.modified_on desc
limit 1;

-- fixture postgresql-a36eae73d5f47bb504b6
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on
from __hss_sapo_stock_transfers p
where p.modified_on is not null and p.modified_on != ''
order by p.modified_on desc
limit 1;

-- fixture postgresql-cfe7b877ab2a8f7c2d13
select modified_on
from __hss_sapo_products p
order by p.modified_on desc
limit 1;

-- fixture postgresql-edf32fd0659034ef4056
select modified_on
from __hss_sapo_coupon_promotions p
order by p.modified_on desc
limit 1;

-- fixture postgresql-efd2aec3640f9ac1760a
select modified_on
from __hss_sapo_shipments p
order by p.modified_on desc
limit 1;

