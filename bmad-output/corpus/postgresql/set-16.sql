-- fixture postgresql-0b7c17e7edb0724dd500
SELECT 
  zalo_user_id
FROM __hss_zalo_zendesk_conversations 
WHERE zendesk_ticket_id = @zendesk_ticket_id
LIMIT 1

-- fixture postgresql-1827d02b6b9d02462047
SELECT
  t.zalo_user_id AS tf_zalo_user_id,
  t.__id AS tf_mapping_item_id
FROM "__hss_zalo_zendesk_conversations" t
WHERE t.zendesk_ticket_id = @ticket_id

-- fixture postgresql-1cb5b2dde1b34583bfc8
SELECT
  t.zalo_user_id AS tf_zalo_user_id,
  t.__id AS tf_mapping_item_id
FROM "**FixtureVariable1**" t
WHERE t.zendesk_ticket_id = @ticket_id

-- fixture postgresql-24155a6df69070d2078d
select 
  s.__from_id,
  t.__id,
  t.__destination_id
from "__hss_zendesk_closed_tickets" s
left join "__hss_zalo_zendesk_conversations" t on t.zendesk_ticket_id = s.ticket_id

-- fixture postgresql-26d32e21f5d7393000a2
SELECT 
  from_key,
  to_key,
  value
FROM __hss_profile_settings v
WHERE v.area = 'fixture' 
  AND v.__status & (2 | 4) = 0 
  AND v.value IS NOT NULL

-- fixture postgresql-3e18b33a7e06d4de7021
SELECT
  __id AS id,
  zendesk_ticket_id,
  zendesk_user_id
FROM __hss_zalo_zendesk_conversations
WHERE zalo_user_id = @sender_id AND __status & (2|4) = 0
LIMIT 1

-- fixture postgresql-5bea9c91d0e4ee0abc36
SELECT 
  from_key,
  to_key,
  value
FROM **FixtureVariable1** v
WHERE v.area = 'fixture' 
  AND v.__status & (2 | 4) = 0 
  AND v.value IS NOT NULL

-- fixture postgresql-70c54b3896b9cf846cf6
SELECT 
  t.zendesk_ticket_id AS tf_zendesk_ticket_id,
  t.zendesk_user_id AS tf_zendesk_user_id
FROM __hss_zalo_zendesk_conversations t
WHERE t.zalo_user_id = @user_id
  AND t.__status & (2|4) = 0

-- fixture postgresql-98868ecd00d8bc912493
SELECT 
  zalo_user_id
FROM **FixtureVariable1** 
WHERE zendesk_ticket_id = @zendesk_ticket_id
LIMIT 1

-- fixture postgresql-a44f9480f20de4681806
SELECT 
  au.zalo_user_id                     AS allowed_user_id,
  (
      SELECT COUNT(c.*)
      FROM __hss_zalo_allowed_users c
      WHERE (c.__status & (2 | 4)) = 0
  ) as allowed_user_count
FROM __hss_zalo_zendesk_messages v
LEFT JOIN __hss_zalo_allowed_users au
  ON au.zalo_user_id = v.from_id AND (au.__status & (2 | 4)) = 0
where v.__id = @__id

-- fixture postgresql-b9f31023494d9fe0f383
SELECT 
  t.zendesk_ticket_id AS tf_zendesk_ticket_id,
  t.zendesk_user_id AS tf_zendesk_user_id
FROM **FixtureVariable1** t
WHERE t.zalo_user_id = @user_id
  AND t.__status & (2|4) = 0

-- fixture postgresql-e322e33ceb989ce9ff1f
SELECT
  __id AS id,
  zendesk_ticket_id,
  zendesk_user_id
FROM **FixtureVariable1**
WHERE zalo_user_id = @sender_id AND __status & (2|4) = 0
LIMIT 1

-- fixture postgresql-ea405905a975ae0f0e31
SELECT 
  au.zalo_user_id                     AS allowed_user_id,
  (
      SELECT COUNT(c.*)
      FROM **FixtureVariable1** c
      WHERE (c.__status & (2 | 4)) = 0
  ) as allowed_user_count
FROM **FixtureVariable2** v
LEFT JOIN **FixtureVariable1** au
  ON au.zalo_user_id = v.from_id AND (au.__status & (2 | 4)) = 0
where v.__id = @__id

-- fixture postgresql-f6e91c3fda54e5df2526
select 
  s.__from_id,
  t.__id,
  t.__destination_id
from "**FixtureVariable1**" s
left join "**FixtureVariable2**" t on t.zendesk_ticket_id = s.ticket_id

