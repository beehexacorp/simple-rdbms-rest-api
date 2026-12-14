-- fixture postgresql-04018823ee89b0766236
SELECT DISTINCT
  sp.product_id     as shopify_product_id,
  sp.id             as shopify_image_id,
  sp.position       as shopify_image_position,
  sp.src            as shopify_image_src,
  sp.__destination_id as sapo_image_id,
  case when sp.__destination_id is null then 'fixture' else 
    case when spw.id is null then 'fixture' end end as status
FROM  "**FixtureVariable1**" sp
LEFT JOIN "**FixtureVariable2**" spw on sp.__destination_id = spw.id
WHERE (sp."__destination_id" is null or spw.id is null)
AND (sp.id > @shopify_image_id) AND (@created_at::text = '' and @updated_at::text = '') 
ORDER BY sp.id
LIMIT @__limit;

-- fixture postgresql-041dc684a4d3c0093dfd
select to_char(to_timestamp(p.updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from "__hss_sp_products" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-076e0dd2e8cb2294b8c5
SELECT 
  sc.__id as __from_id,
  scr.__destination_id as __destination_id,
  scr.__id as __id,
  scr.rules_column,
  scr.rules_relation,
  scr.rules_condition 
FROM
  "**FixtureVariable1**" sc
JOIN "**FixtureVariable2**" scr ON sc.__source_id = scr.__source_id

-- fixture postgresql-0cfb9b9a2eebeff6c166
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from "__hss_sp_custom_collections" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-0f2f3fe3ac746aa9501e
SELECT * FROM  "**FixtureVariable1**" where id = @variant_id and image_id IS NOT NULL

-- fixture postgresql-1555a9c75236e0bee5db
SELECT
  spv.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM
   "**FixtureVariable1**" spv
LEFT JOIN "**FixtureVariable2**" sp  ON sp.__source_id = spv.__source_id

-- fixture postgresql-1a6bfa6b1a2b5379a79c
UPDATE "**FixtureVariable1**"
SET __destination_id = @destination_id
WHERE id = @id;
SELECT 1;

-- fixture postgresql-1ebfbbc80aff516db98f
SELECT
  spi.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "**FixtureVariable1**" spi
JOIN  "**FixtureVariable2**" sp  ON sp.__source_id = spi.__source_id

-- fixture postgresql-20335bda58825c67ed78
select 
  sp.__id           as __from_id,
  spv.__id,
  spv.sku           as __destination_id
FROM "__hss_sp_products" sp 
LEFT JOIN "__hss_sp_product_variants" spv ON sp.__source_id = spv.__source_id

-- fixture postgresql-2199178e329d45a42eb4
SELECT 
  sp.__id as __from_id,
  spo.__destination_id as __destination_id,
  spo.__id as __id,
  spo.name,
  spo.values    
FROM
  "**FixtureVariable1**" sp 
LEFT JOIN "**FixtureVariable2**" spo ON sp.__source_id = spo.__source_id WHERE spo.__destination_id is null

-- fixture postgresql-281747d6c7a3a08c9aee
SELECT
  swosl.code,
  swosl.price,
  swosl.title
FROM "__hss_sw_orders" swo
JOIN  "__hss_sw_order_shipping_lines" swosl  ON swosl.__source_id = swo.__source_id
where swo.__id = @__id

-- fixture postgresql-29530a7ed50b0225e4ba
select 
  sp.__id           as __from_id,
  spv.__id,
  spv.sku           as __destination_id
FROM "**FixtureVariable1**" sp 
LEFT JOIN "**FixtureVariable2**" spv ON sp.__source_id = spv.__source_id

-- fixture postgresql-29fc7a1f07704092b7af
SELECT 
  spc.id                      as shopify_collection_id,
  spc.title                    as shopify_collection_name,
  spc.handle                  as shopify_collection_handle,
  swc.id                      as sapo_collection_id, 
  swc.name                    as sapo_collection_name,
  swc.alias                   as sapo_collection_alias, 
  case when spc.handle = swc.alias  then 'fixture' else 'fixture' end as matched
FROM  "**FixtureVariable1**" spc 
FULL OUTER JOIN "**FixtureVariable2**" swc ON spc.handle = swc.alias
WHERE (spc.id > @shopify_collection_id) AND (@created_at::text = '' and @updated_at::text = '') 
ORDER BY spc.id
LIMIT @__limit;

-- fixture postgresql-2fc9c6b89fe40db10921
SELECT
  swo.__id                  as __from_id,
  swoc.__id,
  case 
  	when swo.customer_id is not null then swoc.__destination_id
  else 
  	'fixture'
  end as __destination_id,
  swoc.customer_email,
  swoc.customer_phone,
  swoc.customer_first_name,
  swoc.customer_last_name
FROM "**FixtureVariable1**" swo
LEFT JOIN  "**FixtureVariable2**" swoc  ON swoc.__source_id = swo.__source_id

-- fixture postgresql-300975b399f18482d24b
select __created_at, __updated_at, shopify_collection_id
from "__hss_reports_smart_collection_mismatches"
order by __created_at desc, __updated_at desc
limit 1;

-- fixture postgresql-32c478bb5a08dd7892f8
SELECT
  spi.__id as __from_id,
  sv.__destination_id as __destination_id,
  sv.__id as __id
FROM "__hss_sp_variant_has_images" spi
JOIN  "__hss_sp_product_images"  sv  ON sv.__source_id = spi.__source_id AND spi.image_id = sv.id

-- fixture postgresql-32e1780f372bbaaaf0a4
select 
  s.__id                  as __from_id,
  scr.__id,
  t.shopify_relation   as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" scr ON s.__source_id = scr.__source_id
left join "**FixtureVariable3**" t on t.shopify_relation = scr.rules_relation

-- fixture postgresql-3436713fba01d735c964
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from **FixtureVariable1** p where p.modified_on is not null and p.modified_on != '' order by p.modified_on desc limit 1;

-- fixture postgresql-3609851ef69a312ee9cf
SELECT
  spi.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "**FixtureVariable1**" spi
JOIN  "**FixtureVariable2**"  sp  ON sp.id = spi.id

-- fixture postgresql-3823a094cfe09cb8dab7
SELECT 
  p.__destination_id     as sapo_product_id,
  scc.__destination_id   as sapo_collection_id 
FROM
  "__hss_sp_product_collections" sc
LEFT JOIN "__hss_sp_products" p ON sc.product_id = p.__source_id
LEFT JOIN "__hss_sp_custom_collections" scc ON sc.collection_id = scc.__source_id
WHERE sc.__id = @__id

-- fixture postgresql-3da4d6d671cd927962b5
SELECT 
  sc.__id as __from_id,
  scr.__destination_id as __destination_id,
  scr.__id as __id,
  scr.rules_column,
  scr.rules_relation,
  scr.rules_condition 
FROM
  "__hss_sp_smart_collections" sc
JOIN "__hss_sp_smart_collection_rules" scr ON sc.__source_id = scr.__source_id

-- fixture postgresql-3fcd621d604b20a0d3d8
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sw_orders p where p.modified_on is not null and p.modified_on != '' order by p.modified_on desc limit 1;

-- fixture postgresql-42846cb8742aad9169b1
select __created_at, __updated_at, shopify_variant_id
from "**FixtureVariable1**"
order by __created_at desc, __updated_at desc
limit 1;

-- fixture postgresql-44cdd1206e5c86e77589
SELECT 
  sc.__id as __from_id,
  scc.__destination_id as __destination_id,
  scc.__id as __id
FROM
  "__hss_sp_product_collections" sc
JOIN "__hss_sp_custom_collections" scc ON sc.collection_id = scc.__source_id

-- fixture postgresql-461436dc396c68f48a42
select 
  sapo_collect.id as collect_id
from "__hss_sp_product_collections" shopify_collect
left join "__hss_sp_products" shopify_product on shopify_collect.product_id = shopify_product.id 
left join "__hss_sp_custom_collections" custom_collection on shopify_collect.collection_id = custom_collection.id 
left join "__hss_sw_collects" sapo_collect on custom_collection.__destination_id = sapo_collect.collection_id 
  and shopify_product.__destination_id = sapo_collect.product_id  
where shopify_collect.collection_id = @collection_id and shopify_collect.product_id = @product_id
limit 1;

-- fixture postgresql-46cd369dadc7174ab50a
select __created_at, __updated_at, shopify_image_id
from "**FixtureVariable1**"
order by __created_at desc, __updated_at desc
limit 1;

-- fixture postgresql-4e7b06d2144df95fb236
SELECT
  swo.__id                as __from_id,
  spv.__destination_id,
  spv.id                  as variant_id,
  swol.__id,
  swol.quantity,
  swol.title,
  swol.price,
  (swol.original_total::numeric - swol.discounted_total::numeric + swol.total_discount::numeric)     as item_discount_amount,
  swol.discount_code      as item_discount_code
FROM "**FixtureVariable1**" swo
LEFT JOIN  "**FixtureVariable2**" swol  ON swo.__source_id = swol.__source_id
LEFT JOIN  "**FixtureVariable3**" spv  ON spv.__destination_id = swol.variant_id

-- fixture postgresql-5130467529d24e51e88f
SELECT 
  sc.__id as __from_id,
  p.__destination_id as __destination_id,
  p.__id as __id
FROM
  "__hss_sp_product_collections" sc
JOIN "__hss_sp_products" p ON sc.product_id = p.__source_id

-- fixture postgresql-5282f08abcb756096000
SELECT 
  lower(scr.rules_column)      as rules_column,
  lower(scr.rules_relation)    as rules_relation,
  scr.rules_condition 
FROM
  "**FixtureVariable1**" sc
LEFT JOIN "**FixtureVariable2**" scr ON sc.__source_id = scr.__source_id
WHERE sc.__id = @__id

-- fixture postgresql-552278b1211e345ade7e
SELECT * FROM  "__hss_sp_product_variants" where id = @variant_id and image_id IS NOT NULL

-- fixture postgresql-5726e90725695d3c19c3
SELECT 
  spv.product_id             as shopify_product_id,
  spv.id                     as shopify_variant_id,
  spv.title                  as shopify_product_name,
  spv.price                  as shopify_product_price,
  spv.sku                    as shopify_sku,
  swv.product_id             as sapo_product_id, 
  swv.id                     as sapo_variant_id,
  swv.sku                    as sapo_sku, 
  swv.price                  as sapo_product_price,
  swv.title           as sapo_product_name,
  case when spv.sku = swv.sku  then 'fixture' else 'fixture' end as matched
FROM  "**FixtureVariable1**" spv 
FULL OUTER JOIN "**FixtureVariable2**" swv ON spv.sku = swv.sku
WHERE (spv.id > @shopify_variant_id) AND (@created_at::text = '' and @updated_at::text = '') 
ORDER BY spv.id
LIMIT @__limit;

-- fixture postgresql-5836207a622c1e7140c6
SELECT
  spe.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "__hss_sp_product_images" spe
JOIN  "__hss_sp_products" sp  ON sp.__source_id = spe.__source_id

-- fixture postgresql-5b853b8be84e22bdf330
SELECT
  spe.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "__hss_sw_product_images_push_fail" spe
JOIN  "__hss_sp_products" sp  ON sp.__source_id = spe.__source_id

-- fixture postgresql-5bf2b48cd848e3b3d2b0
select __created_at, __updated_at, shopify_collection_id
from "**FixtureVariable1**"
order by __created_at desc, __updated_at desc
limit 1;

-- fixture postgresql-5c8748b686a230c58759
SELECT
  spi.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "__hss_sp_variant_has_images" spi
JOIN  "__hss_sp_products" sp  ON sp.__source_id = spi.__source_id

-- fixture postgresql-5d3f9c9001e36756f8d5
select 
  s.__id                  as __from_id,
  scr.__id,
  t.shopify_relation   as __destination_id
from "__hss_sp_smart_collections" s
join "__hss_sp_smart_collection_rules" scr ON s.__source_id = scr.__source_id
left join "__hss__mapping_smart_collection_rule_relations" t on t.shopify_relation = scr.rules_relation

-- fixture postgresql-6029a3116135285cb404
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "__hss_sw_smart_collections" p where p.modified_on is not null and p.modified_on != '' order by p.modified_on desc limit 1;

-- fixture postgresql-61c9048ee884b9300c01
SELECT 
  sc.__id as __from_id,
  scc.__destination_id as __destination_id,
  scc.__id as __id
FROM
  "__hss_sp_product_collections" sc
LEFT JOIN "__hss_sp_custom_collections" scc ON sc.collection_id = scc.__source_id

-- fixture postgresql-64d0a3a14044a1b1e7e1
select 
  s.__id                  as __from_id,
  scr.__id,
  t.shopify_rule_column   as __destination_id
from "__hss_sp_smart_collections" s
join "__hss_sp_smart_collection_rules" scr ON s.__source_id = scr.__source_id
left join "__hss__mapping_smart_collection_rules_columns" t on t.shopify_rule_column = scr.rules_column

-- fixture postgresql-66a5bb9503ed729196c2
SELECT sp.*
FROM  "**FixtureVariable1**" sp
LEFT JOIN "**FixtureVariable2**" spw on sp.__destination_id = spw.id
WHERE sp.id > '{{ fixture_value }}' AND (sp."__destination_id" is null or spw.id is null)
ORDER BY sp.id
LIMIT {{ fixture_value }}

-- fixture postgresql-67886a10b495fe5b7427
select __created_at, __updated_at, shopify_image_id
from "__hss_reports_image_mismatches"
order by __created_at desc, __updated_at desc
limit 1;

-- fixture postgresql-6bcb851f8a4bd5685415
SELECT 
  sc.__id as __from_id,
  p.__destination_id as __destination_id,
  p.__id as __id
FROM
  "__hss_sp_product_collections" sc
LEFT JOIN "__hss_sp_products" p ON sc.product_id = p.__source_id

-- fixture postgresql-71084587bb5bce931639
SELECT
  sp.__destination_id as sapo_product_id
FROM "**FixtureVariable1**" spe
LEFT JOIN  "**FixtureVariable2**" sp  ON sp.__source_id = spe.__source_id
WHERE spe.__id = @__id

-- fixture postgresql-72da6543843165d40e44
UPDATE "__hss_sp_product_images"
SET __destination_id = @destination_id
WHERE id = @id;
SELECT 1;

-- fixture postgresql-760dfeeb8415c2dc033d
SELECT
  swo.__id                  as __from_id,
  swoc.__id,
  case 
  	when swo.customer_id is not null then swoc.__destination_id
  else 
  	'fixture'
  end as __destination_id,
  swoc.customer_email,
  swoc.customer_phone,
  swoc.customer_first_name,
  swoc.customer_last_name
FROM "__hss_sw_orders" swo
LEFT JOIN  "__hss_sw_order_customers" swoc  ON swoc.__source_id = swo.__source_id

-- fixture postgresql-76bde9e1b23379fcf659
SELECT 
    spv.product_id             as shopify_product_id,
    spv.id                     as shopify_variant_id,
    spv.title                  as shopify_product_name,
    spv.price                  as shopify_product_price,
    spv.sku                    as shopify_sku
  FROM  "**FixtureVariable1**" spv 
  WHERE NOT EXISTS (SELECT 1 FROM "**FixtureVariable2**" swv WHERE spv.sku = swv.sku)
  LIMIT @__limit;

-- fixture postgresql-796616aeedd02b6c1cf9
SELECT sp.*
FROM  "__hss_sp_product_images" sp
LEFT JOIN "__hss_sw_product_images" spw on sp.__destination_id = spw.id
WHERE sp.id > '{{ fixture_value }}' AND (sp."__destination_id" is null or spw.id is null)
ORDER BY sp.id
LIMIT {{ fixture_value }}

-- fixture postgresql-7d05b25574cf021402f4
select 
  sapo_collect.id    as collect_id
from  "**FixtureVariable1**" sapo_collect  
where sapo_collect.collection_id = @collection_id and sapo_collect.product_id = @product_id
limit 1;

-- fixture postgresql-811e83d080ff9a06a064
SELECT 
  spv.title       as variant_title,
  spv.option1,
  spv.option2,
  spv.option3,
  spv.price,
  spv.sku
FROM "__hss_sp_products" sp 
JOIN "__hss_sp_product_variants" spv ON sp.__source_id = spv.__source_id
WHERE sp.__id = @__id
  AND (sp.__status & 2) = 0
ORDER BY spv.position asc
LIMIT 1

-- fixture postgresql-819192affe1fe48c13b2
select __created_at, __updated_at, shopify_variant_id
from "__hss_reports_sku_mismatches"
order by __created_at desc, __updated_at desc
limit 1;

-- fixture postgresql-857c85a0e536bf24bf8e
select __created_at, __updated_at, shopify_collection_id
from "__hss_reports_custom_collection_mismatches"
order by __created_at desc, __updated_at desc
limit 1;

-- fixture postgresql-869d7f55cd91e93b7a30
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-87c2f032ba7a4a669db9
SELECT 
  sc.__id as __from_id,
  scc.__destination_id as __destination_id,
  scc.__id as __id
FROM
  "**FixtureVariable1**" sc
LEFT JOIN "**FixtureVariable2**" scc ON sc.collection_id = scc.__source_id

-- fixture postgresql-87ea024f3b7216e91649
SELECT
  sp.__destination_id as sapo_product_id,
  spi.__destination_id as image_id,
  spv.__destination_id as sapo_variant_id
FROM "__hss_sp_variant_has_images" svhi
LEFT JOIN  "__hss_sp_products" sp  ON sp.__source_id = svhi.__source_id
LEFT JOIN  "__hss_sp_product_images"  spi  ON spi.__source_id = svhi.__source_id AND svhi.image_id = spi.id
LEFT JOIN  "__hss_sp_product_variants"  spv  ON spv.id = svhi.id
WHERE svhi.__id = @__id

-- fixture postgresql-8e6cc8b6b6a283b019ed
SELECT 
  sc.__id as __from_id,
  scc.__destination_id as __destination_id,
  scc.__id as __id
FROM
  "**FixtureVariable1**" sc
JOIN "**FixtureVariable2**" scc ON sc.collection_id = scc.__source_id

-- fixture postgresql-91693546c4749e08a249
select 
  s.__id                  as __from_id,
  scr.__id,
  t.shopify_rule_column   as __destination_id
from "**FixtureVariable1**" s
join "**FixtureVariable2**" scr ON s.__source_id = scr.__source_id
left join "**FixtureVariable3**" t on t.shopify_rule_column = scr.rules_column

-- fixture postgresql-93484aac13417e7bd25f
SELECT DISTINCT 
  swv.product_id as product_id
FROM "**FixtureVariable1**" sp 
JOIN "**FixtureVariable2**" spv ON sp.__source_id = spv.__source_id
JOIN "**FixtureVariable3**" swv ON swv.sku  = spv.sku
WHERE sp.id = '{{ fixture_value }}' 
LIMIT 1

-- fixture postgresql-93ba2d6e8813e9f43a96
SELECT 
  sp.__id as __from_id,
  spo.__destination_id as __destination_id,
  spo.__id as __id,
  spo.name,
  spo.values    
FROM
  "__hss_sp_products" sp 
LEFT JOIN "__hss_sp_product_options" spo ON sp.__source_id = spo.__source_id WHERE spo.__destination_id is null

-- fixture postgresql-9676d08a53bf4f180662
SELECT 
  sp.__id as __from_id,
  spv.__destination_id as __destination_id,
  spv.__id as __id,
  spv.title,
  spv.option1,
  spv.option2,
  spv.option3,
  spv.price,
  spv.sku
FROM "__hss_sp_products" sp 
JOIN "__hss_sp_product_variants" spv ON sp.__source_id = spv.__source_id

-- fixture postgresql-97d35640b21819128e7a
SELECT 
  spc.id                      as shopify_collection_id,
  spc.title                    as shopify_collection_name,
  spc.handle                  as shopify_collection_handle,
  swc.id                      as sapo_collection_id, 
  swc.name                    as sapo_collection_name,
  swc.alias                   as sapo_collection_alias, 
  case when spc.handle = swc.alias  then 'fixture' else 'fixture' end as matched
FROM  "__hss_sp_smart_collections" spc 
FULL OUTER JOIN "__hss_sw_smart_collections" swc ON spc.handle = swc.alias
WHERE (spc.id > @shopify_collection_id) AND (@created_at::text = '' and @updated_at::text = '') 
ORDER BY spc.id
LIMIT @__limit;

-- fixture postgresql-9d5e1074ab9649b2c119
SELECT
  sp.__destination_id as sapo_product_id,
  spi.__destination_id as image_id,
  spv.__destination_id as sapo_variant_id
FROM "**FixtureVariable1**" svhi
LEFT JOIN  "**FixtureVariable2**" sp  ON sp.__source_id = svhi.__source_id
LEFT JOIN  "**FixtureVariable3**"  spi  ON spi.__source_id = svhi.__source_id AND svhi.image_id = spi.id
LEFT JOIN  "**FixtureVariable4**"  spv  ON spv.id = svhi.id
WHERE svhi.__id = @__id

-- fixture postgresql-9e31026a4f1cbe659f9a
SELECT 
  spv.title       as variant_title,
  spv.option1,
  spv.option2,
  spv.option3,
  spv.price,
  spv.sku
FROM "**FixtureVariable1**" sp 
JOIN "**FixtureVariable2**" spv ON sp.__source_id = spv.__source_id
WHERE sp.__id = @__id
  AND (sp.__status & 2) = 0
ORDER BY spv.position asc
LIMIT 1

-- fixture postgresql-a0748232e0f454a94df2
SELECT 
  spc.id                      as shopify_collection_id,
  spc.title                    as shopify_collection_name,
  spc.handle                  as shopify_collection_handle,
  swc.id                      as sapo_collection_id, 
  swc.name                    as sapo_collection_name,
  swc.alias                   as sapo_collection_alias, 
  case when spc.handle = swc.alias  then 'fixture' else 'fixture' end as matched
FROM  "__hss_sp_custom_collections" spc 
FULL OUTER JOIN "__hss_sw_custom_collections" swc ON spc.handle = swc.alias
WHERE (spc.id > @shopify_collection_id) AND (@created_at::text = '' and @updated_at::text = '') 
ORDER BY spc.id
LIMIT @__limit;

-- fixture postgresql-a0da50bb78bf3bbf6094
SELECT 
  spo.name,
  spo.values    
FROM
  "**FixtureVariable1**" sp 
LEFT JOIN "**FixtureVariable2**" spo ON sp.__source_id = spo.__source_id 
WHERE spo.__destination_id is null  
  AND (spo.__status & 2) = 0
  AND sp.__id = @__id

-- fixture postgresql-a3bab630fecac68b66b8
SELECT
  sp.__destination_id as sapo_product_id
FROM "__hss_sp_product_images" spe
LEFT JOIN  "__hss_sp_products" sp  ON sp.__source_id = spe.__source_id
WHERE spe.__id = @__id

-- fixture postgresql-a3f577f7681d217d3b5b
SELECT
  spi.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "__hss_sp_variant_has_images" spi
JOIN  "__hss_sp_product_variants"  sp  ON sp.id = spi.id

-- fixture postgresql-a5fcbaf7ca682b88848d
select 
  sapo_collect.id    as collect_id
from  "__hss_sw_collects" sapo_collect  
where sapo_collect.collection_id = @collection_id and sapo_collect.product_id = @product_id
limit 1;

-- fixture postgresql-a6aeb14af2c829c10eeb
SELECT
  sp.__destination_id as sapo_product_id
FROM
  "__hss_sp_product_variants" spv
LEFT JOIN "__hss_sp_products" sp  ON sp.__source_id = spv.__source_id
WHERE spv.__id = @__id

-- fixture postgresql-aa90fe53f0c7a933524e
SELECT
  spv.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM
   "__hss_sp_product_variants" spv
LEFT JOIN "__hss_sp_products" sp  ON sp.__source_id = spv.__source_id

-- fixture postgresql-abef542123b7c1c1639b
SELECT 
  sp.__id as __from_id,
  spv.__destination_id as __destination_id,
  spv.__id as __id,
  spv.title,
  spv.option1,
  spv.option2,
  spv.option3,
  spv.price,
  spv.sku
FROM "**FixtureVariable1**" sp 
JOIN "**FixtureVariable2**" spv ON sp.__source_id = spv.__source_id

-- fixture postgresql-ad74fd170edf30694725
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "__hss_sw_custom_collections" p where p.modified_on is not null and p.modified_on != '' order by p.modified_on desc limit 1;

-- fixture postgresql-ae1e3184d254f54abbda
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from __hss_sw_products p where p.modified_on is not null and p.modified_on != '' order by p.modified_on desc limit 1;

-- fixture postgresql-b156bac4985ff769f770
SELECT
  spe.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "**FixtureVariable1**" spe
LEFT JOIN  "**FixtureVariable2**" sp  ON sp.__source_id = spe.__source_id
WHERE (sp.__status & 2) = 0

-- fixture postgresql-b7872d520d28aa03ded0
SELECT
  spv.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM
   "**FixtureVariable1**" spv
LEFT JOIN "**FixtureVariable2**" sp  ON sp.__source_id = spv.__source_id
WHERE (sp.__status & 2) = 0

-- fixture postgresql-b7d68315c0f66a106528
select to_char(to_timestamp(p.updated_at,'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from  "__hss_sp_customers" p
order by p.updated_at desc
limit 1;

-- fixture postgresql-b988c16812fcfe61692e
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "**FixtureVariable1**" p where p.modified_on is not null and p.modified_on != '' order by p.modified_on desc limit 1;

-- fixture postgresql-bbc791334e74d7ee6112
SELECT 
  sc.__id as __from_id,
  p.__destination_id as __destination_id,
  p.__id as __id
FROM
  "**FixtureVariable1**" sc
LEFT JOIN "**FixtureVariable2**" p ON sc.product_id = p.__source_id

-- fixture postgresql-be68c4a220d96f786cb2
SELECT
  spi.__id as __from_id,
  sv.__destination_id as __destination_id,
  sv.__id as __id
FROM "__hss_sp_variant_has_images" spi
LEFT JOIN  "__hss_sp_product_images"  sv  ON sv.__source_id = spi.__source_id AND spi.image_id = sv.id

-- fixture postgresql-bea79df92ecb590cb42c
SELECT
  swosl.code,
  swosl.price,
  swosl.title
FROM "**FixtureVariable1**" swo
JOIN  "**FixtureVariable2**" swosl  ON swosl.__source_id = swo.__source_id
where swo.__id = @__id

-- fixture postgresql-c0ea421fc173be94e18e
SELECT
  swo.__id                  as __from_id,
  swod.__id,
  swod.__destination_id,
  swod.code,  
  swod.value_type,
  swod.value,
  case 
  	when swod.value_type = 'fixture' then swod.value::numeric
  	else (swod.value::numeric)*(swo.current_discounted_total::numeric)/100
  end as amount
FROM "__hss_sw_orders" swo
JOIN  "__hss_sw_order_discount_applications" swod  ON swod.__source_id = swo.__source_id
where swod.discount_class = 'fixture'

-- fixture postgresql-c857a0d50bc9a10d3327
SELECT
  spi.__id as __from_id,
  sv.__destination_id as __destination_id,
  sv.__id as __id
FROM "**FixtureVariable1**" spi
LEFT JOIN  "**FixtureVariable2**"  sv  ON sv.__source_id = spi.__source_id AND spi.image_id = sv.id

-- fixture postgresql-cbf29653849ed120d9ce
SELECT 
  lower(scr.rules_column)      as rules_column,
  lower(scr.rules_relation)    as rules_relation,
  scr.rules_condition 
FROM
  "__hss_sp_smart_collections" sc
LEFT JOIN "__hss_sp_smart_collection_rules" scr ON sc.__source_id = scr.__source_id
WHERE sc.__id = @__id

-- fixture postgresql-cf8e267e6faa0ae1a0a5
SELECT 
  spo.name,
  spo.values    
FROM
  "__hss_sp_products" sp 
LEFT JOIN "__hss_sp_product_options" spo ON sp.__source_id = spo.__source_id 
WHERE spo.__destination_id is null  
  AND (spo.__status & 2) = 0
  AND sp.__id = @__id

-- fixture postgresql-cfeff9d52d6222e36d26
SELECT
  spv.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM
   "__hss_sp_product_variants" spv
LEFT JOIN "__hss_sp_products" sp  ON sp.__source_id = spv.__source_id
WHERE (sp.__status & 2) = 0

-- fixture postgresql-d4b6c8f2dd777d4a1561
SELECT DISTINCT
  sp.product_id     as shopify_product_id,
  sp.id             as shopify_image_id,
  sp.position       as shopify_image_position,
  sp.src            as shopify_image_src,
  sp.__destination_id as sapo_image_id,
  case when sp.__destination_id is null then 'fixture' else 
    case when spw.id is null then 'fixture' end end as status
FROM  "__hss_sp_product_images" sp
LEFT JOIN "__hss_sw_product_images" spw on sp.__destination_id = spw.id
WHERE (sp."__destination_id" is null or spw.id is null)
AND (sp.id > @shopify_image_id) AND (@created_at::text = '' and @updated_at::text = '') 
ORDER BY sp.id
LIMIT @__limit;

-- fixture postgresql-d4fd54df0e3029c4e5cf
SELECT
  spi.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "__hss_sp_variant_has_images" spi
LEFT JOIN  "__hss_sp_products" sp  ON sp.__source_id = spi.__source_id

-- fixture postgresql-d616545494669aaba694
SELECT 
  p.__destination_id     as sapo_product_id,
  scc.__destination_id   as sapo_collection_id 
FROM
  "**FixtureVariable1**" sc
LEFT JOIN "**FixtureVariable2**" p ON sc.product_id = p.__source_id
LEFT JOIN "**FixtureVariable3**" scc ON sc.collection_id = scc.__source_id
WHERE sc.__id = @__id

-- fixture postgresql-d85919ddf3b93c3e56d8
SELECT 
  sc.__id as __from_id,
  p.__destination_id as __destination_id,
  p.__id as __id
FROM
  "**FixtureVariable1**" sc
JOIN "**FixtureVariable2**" p ON sc.product_id = p.__source_id

-- fixture postgresql-dbf10a2b55c66b25e7aa
SELECT
  spi.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "__hss_sp_variant_has_images" spi
LEFT JOIN  "__hss_sp_product_variants"  sp  ON sp.id = spi.id

-- fixture postgresql-dca1e0a873672f4b2f48
SELECT
  sp.__destination_id as sapo_product_id
FROM
  "**FixtureVariable1**" spv
LEFT JOIN "**FixtureVariable2**" sp  ON sp.__source_id = spv.__source_id
WHERE spv.__id = @__id

-- fixture postgresql-ddd46b51ad94aaa3aec5
SELECT
  spe.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "**FixtureVariable1**" spe
JOIN  "**FixtureVariable2**" sp  ON sp.__source_id = spe.__source_id

-- fixture postgresql-e0bae0ffe71705edd41f
SELECT DISTINCT 
  swv.product_id as product_id
FROM "__hss_sp_products" sp 
JOIN "__hss_sp_product_variants" spv ON sp.__source_id = spv.__source_id
JOIN "__hss_sw_product_variants" swv ON swv.sku  = spv.sku
WHERE sp.id = '{{ fixture_value }}' 
LIMIT 1

-- fixture postgresql-e253072e709154742f86
SELECT
  swo.__id                as __from_id,
  spv.__destination_id,
  spv.id                  as variant_id,
  swol.__id,
  swol.quantity,
  swol.title,
  swol.price,
  (swol.original_total::numeric - swol.discounted_total::numeric + swol.total_discount::numeric)     as item_discount_amount,
  swol.discount_code      as item_discount_code
FROM "__hss_sw_orders" swo
LEFT JOIN  "__hss_sw_order_lines" swol  ON swo.__source_id = swol.__source_id
LEFT JOIN  "__hss_sp_product_variants" spv  ON spv.__destination_id = swol.variant_id

-- fixture postgresql-e4e11bab5edb95fb6a07
SELECT 
  spv.product_id             as shopify_product_id,
  spv.id                     as shopify_variant_id,
  spv.title                  as shopify_product_name,
  spv.price                  as shopify_product_price,
  spv.sku                    as shopify_sku,
  swv.product_id             as sapo_product_id, 
  swv.id                     as sapo_variant_id,
  swv.sku                    as sapo_sku, 
  swv.price                  as sapo_product_price,
  swv.title           as sapo_product_name,
  case when spv.sku = swv.sku  then 'fixture' else 'fixture' end as matched
FROM  "__hss_sp_product_variants" spv 
FULL OUTER JOIN "__hss_sw_product_variants" swv ON spv.sku = swv.sku
WHERE (spv.id > @shopify_variant_id) AND (@created_at::text = '' and @updated_at::text = '') 
ORDER BY spv.id
LIMIT @__limit;

-- fixture postgresql-e65b5d3c77f8606165e5
SELECT
  spi.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "**FixtureVariable1**" spi
LEFT JOIN  "**FixtureVariable2**" sp  ON sp.__source_id = spi.__source_id

-- fixture postgresql-ed52a2cccb7eadc81e4e
select to_char(to_timestamp(modified_on, 'fixture') - INTERVAL 'fixture', 'fixture') as modified_on from "__hss_sw_collects" p where p.modified_on is not null and p.modified_on != '' order by p.modified_on desc limit 1;

-- fixture postgresql-f2d76da5a5363305a673
SELECT
  spi.__id as __from_id,
  sv.__destination_id as __destination_id,
  sv.__id as __id
FROM "**FixtureVariable1**" spi
JOIN  "**FixtureVariable2**"  sv  ON sv.__source_id = spi.__source_id AND spi.image_id = sv.id

-- fixture postgresql-fb6611fb5cfca2aed066
SELECT
  spi.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "**FixtureVariable1**" spi
LEFT JOIN  "**FixtureVariable2**"  sp  ON sp.id = spi.id

-- fixture postgresql-fc3ad214553f98dd9a9f
SELECT
  spe.__id as __from_id,
  sp.__destination_id as __destination_id,
  sp.__id as __id
FROM "__hss_sp_product_images" spe
LEFT JOIN  "__hss_sp_products" sp  ON sp.__source_id = spe.__source_id
WHERE (sp.__status & 2) = 0

-- fixture postgresql-fd2ead7cfe25606dcb4b
select to_char(to_timestamp(p.updated_at, 'fixture') - INTERVAL 'fixture', 'fixture') as updated_at
from "**FixtureVariable1**" p
order by p.updated_at desc
limit 1;

