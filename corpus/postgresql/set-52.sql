-- fixture postgresql-1f07cd1c96c5a34941f3
SELECT __id FROM __hss_zalo_chat_group WHERE group_id = @group_id LIMIT 1

-- fixture postgresql-22d4574d9694283e254a
SELECT time
FROM __hss_zalo_recent_user 
ORDER BY CAST(time AS bigint) DESC 
LIMIT 1

-- fixture postgresql-28a94b0ce78a1a263969
SELECT zalo_user_id, from_display_name, zalo_email
FROM zalo_hubspot_conversations
        INNER JOIN __hss_zalo_recent_user ON __hss_zalo_recent_user.user_id = zalo_hubspot_conversations.zalo_user_id AND __hss_zalo_recent_user.zalo_oa_id = __hss_zalo_recent_user.zalo_oa_id
WHERE zalo_user_id = @sender_id AND zalo_hubspot_conversations.zalo_oa_id = @zalo_oa_id
LIMIT 1

-- fixture postgresql-65a5670c3c0ea8b0f0e9
INSERT INTO zalo_hubspot_group_conversations(zalo_user_id, zalo_oa_id, zalo_group_id, zalo_email) VALUES (@zalo_user_id, @zalo_oa_id, @zalo_group_id, @zalo_email)
ON CONFLICT ON CONSTRAINT zalo_hubspot_group_conversations_pk
DO NOTHING;
SELECT 1;

-- fixture postgresql-77844fb75848ace53e15
SELECT message_id
FROM __hss_zalo_hubspot_messages WHERE from_id = @zalo_user_id
ORDER BY time DESC
LIMIT 1

-- fixture postgresql-783dcc371f85d1529b36
SELECT zalo_group_id FROM zalo_hubspot_group_conversations WHERE zalo_email = @zalo_email LIMIT 1

-- fixture postgresql-823ec9a0fe6ba6f1d688
SELECT __id FROM __hss_hubspot_zalo_message_content WHERE message_id = @message_id AND __destination_id IS NULL LIMIT 1

-- fixture postgresql-8b2b224a66022d4fd54d
INSERT INTO zalo_hubspot_conversations(zalo_user_id, zalo_oa_id, zalo_email) VALUES (@zalo_user_id, @zalo_oa_id, @zalo_email)
ON CONFLICT ON CONSTRAINT zalo_hubspot_conversations_pk
DO NOTHING;
SELECT 1;

-- fixture postgresql-8c98902a2d456337e485
SELECT zalo_email FROM zalo_hubspot_conversations WHERE zalo_user_id = @sender_id AND zalo_oa_id = @zalo_oa_id

-- fixture postgresql-a3933e9c9435a571a5bf
SELECT zalo_email FROM zalo_hubspot_group_conversations WHERE zalo_group_id = @zalo_group_id AND zalo_oa_id = @zalo_oa_id

-- fixture postgresql-c175dab6f238faa65d1c
SELECT zalo_user_id FROM zalo_hubspot_conversations WHERE zalo_email = @zalo_email LIMIT 1

-- fixture postgresql-c41b509e62620ab04f9d
SELECT zalo_user_id, zalo_email
FROM zalo_hubspot_group_conversations
WHERE zalo_user_id = @sender_id AND zalo_group_id = @zalo_group_id
LIMIT 1

-- fixture postgresql-dcc52069f49feff630ef
SELECT message_id
FROM __hss_zalo_hubspot_group_messages WHERE group_id = @zalo_group_id
ORDER BY time DESC
LIMIT 1

