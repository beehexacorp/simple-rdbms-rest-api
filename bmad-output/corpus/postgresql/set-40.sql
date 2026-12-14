-- fixture postgresql-0419135bdc4ae31db9ab
select p.updated_at
from __hss_magento_it_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-06550ec5f33c912874b8
select "key"
from __hss_eurostock_features
group by "key"
order by "key";

-- fixture postgresql-0896d30cd52de07caab8
select p.updated_at
from __hss_magento_de_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-0acd3ef0bf9fada6fd0a
select p.updated_at
from __hss_magento_en_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-376f3b197c79351ba4ea
select "key"
from __hss_eurostock_sub_categories
where "parent" = 'fixture'
group by "key"
order by "key";

-- fixture postgresql-560efc8669a4414fc3ed
select "key"
from __hss_eurostock_product_types
group by "key"
order by "key";

-- fixture postgresql-62e82417a4145012a9a9
select distinct
  p.sku, 
  concat(sc.description, 'fixture', pt.description) as magento_product_type,
  'fixture' as type,
  f.key,
  case when f.key = 'fixture' then 'fixture' 
    when f.key = 'fixture' then 'fixture'
    when f.key = 'fixture' then 'fixture'
    when f.key = 'fixture' then 'fixture'
    else fv."key" end as value
from "__hss_eurostock_features" f
inner join "__hss_eurostock_feature_values" fv on fv.feature_key = f."key" 
inner join __hss_eurostock_product_types pt on pt.key = f.product_type_key
inner join "__hss_eurostock_sub_categories" sc on sc."key" = pt.sub_category_key 
inner join "__hss_eurostock_categories" c on c."key" = sc.parent 
inner join __hss_hexasync_eurostock_products p on p.eurostocks_product_type = pt."__destination_id" 
where f.is_mandatory = 'fixture' 
  and f.is_price_feature = 'fixture'
  and f.is_default_feature = 'fixture'
  and f.key != 'fixture'
  and f.key != 'fixture'
  and p.__id = '{{ fixture_value }}'

-- fixture postgresql-73e5dd21be3de54f8f8c
select sku, name, image_position, row_number() over (partition by sku order by name) as rn
from (
  select sku, name, image_position
  from __hss_magento_product_images
  group by sku, name, image_position
) s
where sku = '{{ fixture_value }}' and name = '{{ fixture_value }}'
order by image_position;

-- fixture postgresql-75c2cf48739c73c92870
select distinct
  p.sku, 
  concat(sc.description, 'fixture', pt.description) as magento_product_type, 
  'fixture' as type,
  f.key ,
  '' as value
from "__hss_eurostock_attributes" f
inner join __hss_eurostock_product_types pt on pt.key = f.product_type_key
inner join "__hss_eurostock_sub_categories" sc on sc."key" = pt.sub_category_key 
inner join "__hss_eurostock_categories" c on c."key" = sc.parent 
inner join __hss_hexasync_eurostock_products p on p.eurostocks_product_type = pt."__destination_id" 
where f.is_mandatory = 'fixture' 
  and f.is_price_attribute = 'fixture'
  and f.is_default_attribute = 'fixture'
  and f.is_multilingual_attribute = 'fixture'
  and p.__id = '{{ fixture_value }}'

-- fixture postgresql-7bd8fbdf4d86b62152ed
select "key"
from __hss_eurostock_categories
group by "key"
order by "key";

-- fixture postgresql-9b59a19e3915ede3a337
select p.updated_at
from __hss_magento_dk_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-9bdf08f50b49b8fec295
select p.updated_at
from __hss_magento_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-9ccf9158ba2032c7ba06
select p.updated_at
from __hss_magento_eurostock_product_images p
order by p.updated_at desc
limit 1;

-- fixture postgresql-a1d73f1d9d0050421643
select 
  p.__id as __from_id,
  pt."__id",
  pt."__destination_id",
  c."key" as main_cate_key,
  sc."key" as sub_cate_key,
  pt."key" as product_type_key,
  c.description as main_cate_description, 
  sc.description as sub_cate_description, 
  pt.description, 
  concat(sc.description, 'fixture', pt.description) as magento_product_type
from __hss_eurostock_product_types pt
inner join "__hss_eurostock_sub_categories" sc on sc."key" = pt.sub_category_key
inner join "__hss_eurostock_categories" c on c."key" = sc.parent
inner join "__hss_hexasync_eurostock_products" p on p.eurostocks_product_type = pt."__destination_id"
where p.__id = any(@Ids) and (pt.__status & 2) = 0
order by p.__id desc

-- fixture postgresql-a55503a8e07b23811b43
select p.updated_at
from __hss_magento_es_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-aa17216badf48d557186
select 
  p.id,
  p.name,
  p.description,
  p.short_description,
  p.extra_description,
  enp.name as en_name,
  enp.short_description as en_short_description,
  enp.description as en_description,
  enp.extra_description as en_extra_description,
  esp.name as es_name,
  esp.short_description as es_short_description,
  esp.description as es_description,
  esp.extra_description as es_extra_description,
  dep.name as de_name,
  dep.short_description as de_short_description,
  dep.description as de_description,
  dep.extra_description as de_extra_description,
  frp.name as fr_name,
  frp.short_description as fr_short_description,
  frp.description as fr_description,
  frp.extra_description as fr_extra_description,
  itp.name as it_name,
  itp.short_description as it_short_description,
  itp.description as it_description,
  itp.extra_description as it_extra_description,
  dkp.name as dk_name,
  dkp.short_description as dk_short_description,
  dkp.description as dk_description,
  dkp.extra_description as dk_extra_description,
  p.sku,
  p.status,
  case when p.base_price is not null then p.base_price else enp.base_price end as base_price,
  p.shipment_type,
  p.volvo_part_category,
  p.volvo_part_group,
  p.eurostocks_product_type,
  p.eurostocks_enable_product_sync,
  p.locatie,
  p.created_at,
  p.updated_at,
  p.weight,
  p.eancode,
  p.url_key,
  p.ktype,
  p.ktypetemp,
  p.condition,
  p.tax_class_id
from __hss_magento_products p 
left join __hss_magento_en_products enp on enp.sku = p.sku
left join __hss_magento_es_products esp on esp.sku = p.sku
left join __hss_magento_de_products dep on dep.sku = p.sku
left join __hss_magento_it_products itp on itp.sku = p.sku
left join __hss_magento_fr_products frp on frp.sku = p.sku
left join __hss_magento_dk_products dkp on dkp.sku = p.sku
where 
  p.id > '{{ fixture_value }}'
  and p.eurostocks_product_type is not null
order by p.id
limit {{ fixture_value }};

-- fixture postgresql-bd30f60c9fdb6dde2c9b
select p.updated_at
from __hss_magento_fr_products p
order by p.updated_at desc
limit 1;

-- fixture postgresql-be0f187db3247849d860
select p.updated_at
from __hss_magento_categories p
order by p.updated_at desc
limit 1;

-- fixture postgresql-cccc5d263b9919f17fac
select 
  p.__id as __from_id,
  pt."__id",
  pt."__destination_id",
  c."key" as main_cate_key,
  sc."key" as sub_cate_key,
  pt."key" as product_type_key,
  c.description as main_cate_description, 
  sc.description as sub_cate_description, 
  pt.description, 
  concat(sc.description, 'fixture', pt.description) as magento_product_type
from __hss_eurostock_product_types pt
inner join "__hss_eurostock_sub_categories" sc on sc."key" = pt.sub_category_key
inner join "__hss_eurostock_categories" c on c."key" = sc.parent
inner join "__hss_hexasync_eurostock_products" p on p.eurostocks_product_type = pt."__destination_id"
where p.__id = @__id and (pt.__status & 2) = 0
order by p.__id desc
offset 0
limit 1

