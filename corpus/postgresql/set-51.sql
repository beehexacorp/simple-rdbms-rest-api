-- fixture postgresql-017d883355d97ac982f2
SELECT m.conversation_id
FROM __hss_freshchat_zalo_messages m
WHERE m.user_id = @freshchat_user_id
  AND COALESCE(m.conversation_id, '') <> ''
ORDER BY m.created_time DESC
LIMIT 1

-- fixture postgresql-0699950f9170907bbfed
SELECT 
  value AS tf_oa_id
FROM **FixtureVariable1** v
WHERE key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

-- fixture postgresql-0e835587935fe53946b2
SELECT
  value AS tf_oa_id
FROM **FixtureVariable1** v
WHERE key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

-- fixture postgresql-11a679419ff051e9294f
SELECT zalo_user_id, zalo_conversation_id FROM zalo_freshchat_anonymous_conversations WHERE freshchat_user_id = @freshchat_user_id AND __is_enabled ORDER BY __updated_at DESC LIMIT 1

-- fixture postgresql-148c4815e5bc1de8ce70
SELECT
  (SELECT m.zalo_user_id
     FROM __hss_zalo_fc_conversation_mappings m
    WHERE m.freshchat_user_id = @freshchat_user_id
      AND m.__status & (2 | 4) = 0
    ORDER BY m.__updated_at DESC
    LIMIT 1) AS follower_id,
  (SELECT a.zalo_user_id
     FROM zalo_freshchat_anonymous_conversations a
    WHERE a.freshchat_user_id = @freshchat_user_id
      AND a.__is_enabled
    ORDER BY a.__updated_at DESC
    LIMIT 1) AS anonymous_id

-- fixture postgresql-22c3871703c4a9381c74
SELECT
  (SELECT m.freshchat_user_id
     FROM **FixtureVariable1** m
    WHERE m.zalo_user_id = @zalo_user_id
      AND m.__status & (2 | 4) = 0
    ORDER BY m.__updated_at DESC
    LIMIT 1) AS mapped_id,
  (SELECT a.freshchat_user_id
     FROM zalo_freshchat_anonymous_conversations a
    WHERE a.zalo_user_id = @zalo_user_id
      AND a.__is_enabled
    ORDER BY a.__updated_at DESC
    LIMIT 1) AS anonymous_id

-- fixture postgresql-22cca611bea3adea26af
SELECT freshchat_user_id FROM **FixtureVariable1** WHERE zalo_user_id = @sender_id AND __status & (2 | 4) = 0 ORDER BY __updated_at DESC LIMIT 1

-- fixture postgresql-24299d4be46c300e46f1
SELECT
  MAX(v.value) AS tf_default_agent_id
FROM **FixtureVariable1** v
WHERE v.key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

-- fixture postgresql-27f33724f9707dd08e4c
SELECT
  value AS tf_oa_id
FROM __hss__profilesettings v
WHERE key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

-- fixture postgresql-2bf544245cb4a986b8bb
INSERT INTO zalo_freshchat_anonymous_conversations(zalo_user_id, zalo_conversation_id, freshchat_user_id, __is_enabled) VALUES (@zalo_user_id, @zalo_conversation_id, @freshchat_user_id, true)
ON CONFLICT (zalo_user_id, freshchat_user_id)
DO UPDATE SET __is_enabled = true;
SELECT 1;

-- fixture postgresql-2fccba671e6df1bd05f2
SELECT freshchat_user_id FROM zalo_freshchat_anonymous_conversations WHERE zalo_user_id = @sender_id AND __is_enabled ORDER BY __updated_at DESC LIMIT 1

-- fixture postgresql-38b1d1c8ead6db266ca7
SELECT
  MAX(v.value) AS tf_channel_id
FROM **FixtureVariable1** v
WHERE v.key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

-- fixture postgresql-4666915ef3e309480dbd
SELECT
  (SELECT m.freshchat_user_id
     FROM __hss_zalo_fc_conversation_mappings m
    WHERE m.zalo_user_id = @zalo_user_id
      AND m.__status & (2 | 4) = 0
    ORDER BY m.__updated_at DESC
    LIMIT 1) AS mapped_id,
  (SELECT a.freshchat_user_id
     FROM zalo_freshchat_anonymous_conversations a
    WHERE a.zalo_user_id = @zalo_user_id
      AND a.__is_enabled
    ORDER BY a.__updated_at DESC
    LIMIT 1) AS anonymous_id

-- fixture postgresql-495ac392b1b746d32861
ALTER TABLE __hss_zalo_freshchat_messages
  ADD COLUMN IF NOT EXISTS message_text text,
  ADD COLUMN IF NOT EXISTS message_images text,
  ADD COLUMN IF NOT EXISTS message_links text;
ALTER TABLE __hss_zalo_freshchat_oa_messages
  ADD COLUMN IF NOT EXISTS message_text text,
  ADD COLUMN IF NOT EXISTS message_images text,
  ADD COLUMN IF NOT EXISTS message_links text;

-- fixture postgresql-4c96ecece3b88f937752
SELECT  @message_id     AS message_id,
        @event_name     AS event_name,
        @message        AS message,
        @from_id        AS from_id,
        @to_id          AS to_id,
        @time           AS time,
        @type           AS type,
        @from_webhook   AS from_webhook

-- fixture postgresql-5cbda13055ec604c0f74
SELECT zalo_user_id FROM __hss_zalo_fc_conversation_mappings WHERE freshchat_user_id = @freshchat_user_id AND __status & (2 | 4) = 0 ORDER BY __updated_at DESC LIMIT 1

-- fixture postgresql-64c6bf3999dfc52e4e29
SELECT 
  value AS tf_oa_id
FROM __hss__profilesettings v
WHERE key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

-- fixture postgresql-66386ac7cfd28e4d5e32
SELECT
  (SELECT m.zalo_user_id
     FROM **FixtureVariable1** m
    WHERE m.freshchat_user_id = @freshchat_user_id
      AND m.__status & (2 | 4) = 0
    ORDER BY m.__updated_at DESC
    LIMIT 1) AS follower_id,
  (SELECT a.zalo_user_id
     FROM zalo_freshchat_anonymous_conversations a
    WHERE a.freshchat_user_id = @freshchat_user_id
      AND a.__is_enabled
    ORDER BY a.__updated_at DESC
    LIMIT 1) AS anonymous_id

-- fixture postgresql-6df01e85fc6b4cc94749
SELECT
  MAX(v.value) AS tf_channel_id
FROM __hss__profilesettings v
WHERE v.key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

-- fixture postgresql-7ac27116124e1fded01f
INSERT INTO __hss__profilesettings (key, value, area, note)
VALUES ('fixture', 'fixture', 'fixture', 'fixture');

-- fixture postgresql-844e76f1fb6d1e0b7ef8
SELECT m.__id AS id
FROM **FixtureVariable1** m
WHERE m.__destination_id = @zalo_msg_id
LIMIT 1

-- fixture postgresql-91ba93a44a2cca0e8394
SELECT m.__id AS id
FROM __hss_freshchat_zalo_messages m
WHERE m.__destination_id = @zalo_msg_id
LIMIT 1

-- fixture postgresql-953a7a7330f619dfd773
SELECT
  MAX(v.value) AS tf_default_agent_id
FROM __hss__profilesettings v
WHERE v.key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

-- fixture postgresql-a5bfbeb3a555cb597b45
ALTER TABLE __hss_freshchat_zalo_messages
  ADD COLUMN IF NOT EXISTS message_text text,
  ADD COLUMN IF NOT EXISTS message_images text;

-- fixture postgresql-a9c9e51c0dc25007437f
SELECT
  value AS tf_tag_name
FROM __hss__profilesettings v
WHERE key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

-- fixture postgresql-a9ea9ddd1b58636baa4f
SELECT freshchat_user_id FROM __hss_zalo_fc_conversation_mappings WHERE zalo_user_id = @sender_id AND __status & (2 | 4) = 0 ORDER BY __updated_at DESC LIMIT 1

-- fixture postgresql-b7beaae863272728227d
SELECT  @id                 AS id,
        @action             AS action,
        @action_time        AS action_time,
        @actor_type         AS actor_type,
        @actor_id           AS actor_id,
        @app_id             AS app_id,
        @channel_id         AS channel_id,
        @conversation_id    AS conversation_id,
        @interaction_id     AS interaction_id,
        @status             AS status,
        @resolver           AS resolver,
        @resolver_id        AS resolver_id,
        @freshchat_user_id  AS freshchat_user_id,
        @zalo_user_id       AS zalo_user_id,
        @external_provider  AS external_provider

-- fixture postgresql-b8b9cba9088801030720
SELECT zalo_user_id FROM **FixtureVariable1** WHERE freshchat_user_id = @freshchat_user_id AND __status & (2 | 4) = 0 ORDER BY __updated_at DESC LIMIT 1

-- fixture postgresql-bb66185769c837c297c1
SELECT freshchat_user_id AS tf_freshchat_user_id
FROM __hss_zalo_fc_conversation_mappings WHERE zalo_user_id = @user_id AND __status & (2 | 4) = 0
ORDER BY __updated_at DESC LIMIT 1

-- fixture postgresql-cb39fd5e6f0b2e853e3c
SELECT m.conversation_id, MAX(m.__created_at) AS last_update
FROM __hss_freshchat_zalo_messages m
        INNER JOIN __hss_zalo_fc_conversation_mappings c
                    ON c.freshchat_user_id = m.user_id
                   AND c.__status & (2 | 4) = 0
WHERE m.__created_at > (EXTRACT(EPOCH FROM NOW()) - (3600 * 24)) * 1000
GROUP BY m.conversation_id

-- fixture postgresql-cecba589463fde2de6e7
SELECT m.conversation_id
FROM **FixtureVariable1** m
WHERE m.user_id = @freshchat_user_id
  AND COALESCE(m.conversation_id, '') <> ''
ORDER BY m.created_time DESC
LIMIT 1

-- fixture postgresql-d28426f232df2ed4be0f
UPDATE zalo_freshchat_anonymous_conversations SET __is_enabled = true WHERE NOT __is_enabled;

-- fixture postgresql-d2dd2a868c4347601006
SELECT m.conversation_id, MAX(m.__created_at) AS last_update
FROM **FixtureVariable1** m
        INNER JOIN **FixtureVariable2** c
                    ON c.freshchat_user_id = m.user_id
                   AND c.__status & (2 | 4) = 0
WHERE m.__created_at > (EXTRACT(EPOCH FROM NOW()) - (3600 * 24)) * 1000
GROUP BY m.conversation_id

-- fixture postgresql-dd71c2438667552aa3f9
SELECT freshchat_user_id AS tf_freshchat_user_id
FROM **FixtureVariable1** WHERE zalo_user_id = @user_id AND __status & (2 | 4) = 0
ORDER BY __updated_at DESC LIMIT 1

-- fixture postgresql-e92a925e08e5140b9035
SELECT
  value AS tf_tag_name
FROM **FixtureVariable1** v
WHERE key = 'fixture'
  AND v.area = 'fixture'
  AND v.__status & (2 | 4) = 0

