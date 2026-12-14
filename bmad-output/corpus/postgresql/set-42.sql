-- fixture postgresql-1dc762f31da9c3cc484e
SELECT  @id                 AS id,
        @app_id             AS app_id,
        @actor_id           AS actor_id,
        @org_actor_id       AS org_actor_id,
        @channel_id         AS channel_id,
        @conversation_id    AS conversation_id,
        @interaction_id     AS interaction_id,
        @message_type       AS message_type,
        @actor_type         AS actor_type,
        @created_time       AS created_time,
        @user_id            AS user_id,
        @message            AS message
WHERE @actor_type = 'fixture'

-- fixture postgresql-4c966c03d7190039cef2
SELECT __hss_freshchat_zalo_messages.conversation_id, MAX(__created_at) AS last_update
FROM __hss_freshchat_zalo_messages
        INNER JOIN zalo_freshchat_conversations
                    ON zalo_freshchat_conversations.freshchat_user_id = __hss_freshchat_zalo_messages.user_id
WHERE __hss_freshchat_zalo_messages.__created_at > (EXTRACT(EPOCH FROM NOW()) - (3600 * 24)) * 1000
GROUP BY __hss_freshchat_zalo_messages.conversation_id

-- fixture postgresql-578da046c38da5cfcd35
SELECT freshchat_user_id FROM zalo_freshchat_conversations WHERE zalo_user_id = @sender_id

-- fixture postgresql-67e83a7e3ca774d9f6ec
SELECT time FROM __hss_zalo_freshchat_messages WHERE from_id = @sender_id ORDER BY from_webhook ASC, CAST(time AS bigint) DESC LIMIT 1

-- fixture postgresql-81a8880a03f3640341d2
INSERT INTO zalo_freshchat_conversations(zalo_user_id, freshchat_user_id) VALUES (@zalo_user_id, @freshchat_user_id)
ON CONFLICT ON CONSTRAINT zalo_freshchat_conversations_pk 
DO NOTHING;
SELECT 1;

-- fixture postgresql-b58077b4c0aed9f017d9
SELECT freshchat_user_id FROM zalo_freshchat_anonymous_conversations WHERE zalo_user_id = @sender_id

-- fixture postgresql-e0bc029dcb302b76e919
SELECT zalo_user_id, zalo_conversation_id FROM zalo_freshchat_anonymous_conversations WHERE freshchat_user_id = @freshchat_user_id LIMIT 1

-- fixture postgresql-e657e5434a538a3d7a2e
SELECT zalo_user_id FROM zalo_freshchat_conversations WHERE freshchat_user_id = @freshchat_user_id LIMIT 1

-- fixture postgresql-e8426251d710020f757f
INSERT INTO **FixtureVariable1** (channel_id, name, enabled)
VALUES (@channel_id, @name, @enabled)
ON CONFLICT (channel_id) DO UPDATE
SET
  name = excluded.name,
  enabled = excluded.enabled
;

INSERT INTO **FixtureVariable2** (channel_id, name, enabled)
VALUES (@channel_id, @name, @enabled)
ON CONFLICT (channel_id) DO UPDATE
SET
  name = excluded.name,
  enabled = excluded.enabled
;

SELECT 1;

-- fixture postgresql-e96ddd1d5cec6ba5c6c6
INSERT INTO zalo_freshchat_anonymous_conversations(zalo_user_id, zalo_conversation_id, freshchat_user_id) VALUES (@zalo_user_id, @zalo_conversation_id, @freshchat_user_id)
ON CONFLICT ON CONSTRAINT zalo_freshchat_anonymous_conversations_pk 
DO NOTHING;
SELECT 1;

-- fixture postgresql-f40429bfc9e14084d425
SELECT @bot_id AS bot_id;

