-- fixture postgresql-0aef7848eb03e31ed643
SELECT freshchat_user_id FROM **FixtureVariable1** WHERE zalo_user_id = @sender_id

-- fixture postgresql-18b0a02a8b6a1a92c103
WITH CTE_DATA AS (
  SELECT __id
  FROM __hsr_long_freshchat_response_time
  WHERE TO_TIMESTAMP(__created_at / 1000) < CURRENT_TIMESTAMP - (@dayInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM __hsr_long_freshchat_response_time TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-1cc9ff9d69c6456e215a
SELECT
  TASK.__id,
  TASK.freshchat_conversation_id,
  TASK.freshchat_user_id,
  TASK.user_name,

  TO_CHAR(
    (TIMESTAMP 'fixture' + (TASK.zalo_oa_recent_message_at::BIGINT / 1000)  * INTERVAL 'fixture'),
    'fixture'
  ) AS formatted_zalo_oa_recent_message_at,

  TO_CHAR(
    TO_TIMESTAMP(TASK.freshchat_recent_message_at, 'fixture'),
    'fixture'
  ) AS formatted_freshchat_recent_message_at,

  EXTRACT(EPOCH FROM (
    CASE 
      WHEN (TASK.freshchat_recent_message_at IS NOT NULL) THEN
        TO_TIMESTAMP(TASK.freshchat_recent_message_at, 'fixture')
      ELSE
        CURRENT_TIMESTAMP
    END
      - (TIMESTAMP 'fixture' + (TASK.zalo_oa_recent_message_at::BIGINT / 1000) * INTERVAL 'fixture'))
  )::TEXT AS response_time,

  TO_CHAR(
    CASE 
      WHEN (TASK.freshchat_recent_message_at IS NOT NULL) THEN
        TO_TIMESTAMP(TASK.freshchat_recent_message_at, 'fixture')
      ELSE
        CURRENT_TIMESTAMP
    END
      - (TIMESTAMP 'fixture' + (TASK.zalo_oa_recent_message_at::BIGINT / 1000) * INTERVAL 'fixture'),
    'fixture'
  ) AS formatted_response_time
  
FROM **FixtureVariable1** TASK
WHERE TASK.__id > UUID(@__id)
ORDER BY TASK.__id
LIMIT @__limit

-- fixture postgresql-2a619e0484fae758cf2d
WITH CTE_DATA AS (
  SELECT __id
  FROM __hss_zalo_freshchat_messages
  WHERE TO_TIMESTAMP(__created_at / 1000) < CURRENT_TIMESTAMP - (@monthInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM __hss_zalo_freshchat_messages TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-2c0360f8e244834808ca
UPDATE __hss_long_freshchat_resp_time_raw
SET
  __updated_at = FLOOR(EXTRACT(EPOCH FROM NOW()) * 1000),
  freshchat_recent_message_at = @freshchat_recent_message_at
WHERE (freshchat_conversation_id, freshchat_user_id) = (@freshchat_conversation_id, @freshchat_user_id)
;

-- fixture postgresql-3c047a3ca6a8298969b6
SELECT * FROM (
  SELECT 
    @freshchat_conversation_id AS freshchat_conversation_id,
    @freshchat_user_id AS freshchat_user_id,
    @zalo_oa_recent_message_at AS zalo_oa_recent_message_at
)

LEFT JOIN (
  SELECT 
    from_display_name AS user_name
  FROM __hss_zalo_oa_recent_user
  WHERE user_id = @zalo_oa_user_id
) ON TRUE
;

-- fixture postgresql-4890f0443d3291a4e63c
UPDATE **FixtureVariable1**
SET
  __updated_at = FLOOR(EXTRACT(EPOCH FROM NOW()) * 1000),
  freshchat_recent_message_at = @freshchat_recent_message_at
WHERE (freshchat_conversation_id, freshchat_user_id) = (@freshchat_conversation_id, @freshchat_user_id)
;

-- fixture postgresql-5040f0f9d867356c955a
SELECT
  TASK.__id,
  TASK.freshchat_conversation_id,
  TASK.freshchat_user_id,
  TASK.user_name,

  TO_CHAR(
    (TIMESTAMP 'fixture' + (TASK.zalo_oa_recent_message_at::BIGINT / 1000)  * INTERVAL 'fixture'),
    'fixture'
  ) AS formatted_zalo_oa_recent_message_at,

  TO_CHAR(
    TO_TIMESTAMP(TASK.freshchat_recent_message_at, 'fixture'),
    'fixture'
  ) AS formatted_freshchat_recent_message_at,

  EXTRACT(EPOCH FROM (
    CASE 
      WHEN (TASK.freshchat_recent_message_at IS NOT NULL) THEN
        TO_TIMESTAMP(TASK.freshchat_recent_message_at, 'fixture')
      ELSE
        CURRENT_TIMESTAMP
    END
      - (TIMESTAMP 'fixture' + (TASK.zalo_oa_recent_message_at::BIGINT / 1000) * INTERVAL 'fixture'))
  )::TEXT AS response_time,

  TO_CHAR(
    CASE 
      WHEN (TASK.freshchat_recent_message_at IS NOT NULL) THEN
        TO_TIMESTAMP(TASK.freshchat_recent_message_at, 'fixture')
      ELSE
        CURRENT_TIMESTAMP
    END
      - (TIMESTAMP 'fixture' + (TASK.zalo_oa_recent_message_at::BIGINT / 1000) * INTERVAL 'fixture'),
    'fixture'
  ) AS formatted_response_time

  
FROM __hss_long_freshchat_resp_time_raw TASK
WHERE TASK.__id > UUID(@__id)
ORDER BY TASK.__id
LIMIT @__limit

-- fixture postgresql-5953e70fac7c6f2d34b1
INSERT INTO zalo_freshchat_anonymous_conversations (zalo_user_id, zalo_conversation_id, freshchat_user_id) 
VALUES (@zalo_user_id, @zalo_conversation_id, @freshchat_user_id)
ON CONFLICT (zalo_user_id, freshchat_user_id)
DO NOTHING;
SELECT 1;

-- fixture postgresql-5f3c9e7edd774f7a3542
SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable2**
    WHERE 
      (__status & 2) = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable2**
    WHERE 
      __status = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable3**
    WHERE 
      (__status & 2) = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable4**
    WHERE 
      (__status & 2) = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable4**
    WHERE 
      __status = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value 

UNION ALL

SELECT 
  '**FixtureVariable1**' AS id,
  (
    SELECT COUNT(*) 
    FROM **FixtureVariable5**
    WHERE response_time::FLOAT > 900
  )::TEXT AS value

-- fixture postgresql-63b6d1da288966803f91
INSERT INTO **FixtureVariable1** (zalo_user_id, freshchat_user_id) 
VALUES (@zalo_user_id, @freshchat_user_id)
ON CONFLICT (zalo_user_id, freshchat_user_id)
DO NOTHING;
SELECT 1;

-- fixture postgresql-688ad9445515d549d04a
WITH CTE_DATA AS (
  SELECT __id
  FROM __hss_freshchat_zalo_messages
  WHERE TO_TIMESTAMP(__created_at / 1000) < CURRENT_TIMESTAMP - (@monthInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM __hss_freshchat_zalo_messages TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-6ac2458a58fa0217d1c1
INSERT INTO freshchat_sel_webchat_topic_schema (channel_id, name, enabled)
VALUES (@channel_id, @name, @enabled)
ON CONFLICT (channel_id) DO UPDATE
SET
  name = excluded.name,
  enabled = excluded.enabled
;

INSERT INTO freshchat_sel_anon_webchat_topic_sch (channel_id, name, enabled)
VALUES (@channel_id, @name, @enabled)
ON CONFLICT (channel_id) DO UPDATE
SET
  name = excluded.name,
  enabled = excluded.enabled
;

SELECT 1;

-- fixture postgresql-7e698f0a317638dc64b7
SELECT * FROM (
  SELECT 
    @freshchat_conversation_id AS freshchat_conversation_id,
    @freshchat_user_id AS freshchat_user_id,
    @zalo_oa_recent_message_at AS zalo_oa_recent_message_at
)

LEFT JOIN (
  SELECT 
    from_display_name AS user_name
  FROM **FixtureVariable1**
  WHERE user_id = @zalo_oa_user_id
) ON TRUE
;

-- fixture postgresql-88a8fddc29340ca414b7
INSERT INTO **FixtureVariable1** (zalo_user_id, zalo_conversation_id, freshchat_user_id) 
VALUES (@zalo_user_id, @zalo_conversation_id, @freshchat_user_id)
ON CONFLICT (zalo_user_id, freshchat_user_id)
DO NOTHING;
SELECT 1;

-- fixture postgresql-92d4839943eae0fd46f7
INSERT INTO zalo_freshchat_conversations (zalo_user_id, freshchat_user_id) 
VALUES (@zalo_user_id, @freshchat_user_id)
ON CONFLICT (zalo_user_id, freshchat_user_id)
DO NOTHING;
SELECT 1;

-- fixture postgresql-99214e5ca5490f17f326
SELECT __hss_freshchat_zalo_messages.conversation_id, MAX(__hss_freshchat_zalo_messages.__created_at) AS last_update
FROM __hss_freshchat_zalo_messages
        INNER JOIN zalo_freshchat_conversations
                    ON zalo_freshchat_conversations.freshchat_user_id = __hss_freshchat_zalo_messages.user_id
WHERE __hss_freshchat_zalo_messages.__created_at > (EXTRACT(EPOCH FROM NOW()) - (3600 * 24)) * 1000
GROUP BY __hss_freshchat_zalo_messages.conversation_id

-- fixture postgresql-b72b1bb6894c56184cd2
SELECT * FROM (
  SELECT zalo_user_id, NULL AS zalo_conversation_id, 0 as user_type 
  FROM zalo_freshchat_conversations 
  WHERE freshchat_user_id = @freshchat_user_id
  
  UNION ALL 
  
  SELECT zalo_user_id, zalo_conversation_id, 1 as user_type 
  FROM zalo_freshchat_anonymous_conversations 
  WHERE freshchat_user_id = @freshchat_user_id
) _
ORDER BY _.user_type ASC NULLS LAST
LIMIT 1

-- fixture postgresql-b764f7c4b6c2224a0619
WITH CTE_DATA AS (
  SELECT __id
  FROM __hss_long_freshchat_resp_time_raw
  WHERE TO_TIMESTAMP(__updated_at / 1000) < CURRENT_TIMESTAMP - (@dayInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM __hss_long_freshchat_resp_time_raw TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-c1a567d05b02a2705452
SELECT COALESCE(
  (
    SELECT channel_id
    FROM {{ fixture_value }}
    WHERE __is_enabled IS TRUE
  ),
  @backwardCompatibleChannelId
)

-- fixture postgresql-e63ef491e6a65fd0adba
SELECT * FROM (
  SELECT zalo_user_id, NULL AS zalo_conversation_id, 0 as user_type 
  FROM **FixtureVariable1** 
  WHERE freshchat_user_id = @freshchat_user_id
  
  UNION ALL 
  
  SELECT zalo_user_id, zalo_conversation_id, 1 as user_type 
  FROM **FixtureVariable2** 
  WHERE freshchat_user_id = @freshchat_user_id
) _
ORDER BY _.user_type ASC NULLS LAST
LIMIT 1

-- fixture postgresql-e80271e72f8df3dc8373
SELECT __hss_freshchat_zalo_messages.conversation_id, MAX(__hss_freshchat_zalo_messages.__created_at) AS last_update
FROM __hss_freshchat_zalo_messages
        INNER JOIN **FixtureVariable1**
                    ON **FixtureVariable1**.freshchat_user_id = __hss_freshchat_zalo_messages.user_id
WHERE __hss_freshchat_zalo_messages.__created_at > (EXTRACT(EPOCH FROM NOW()) - (3600 * 24)) * 1000
GROUP BY __hss_freshchat_zalo_messages.conversation_id

-- fixture postgresql-f0af3dbdd58a954a3761
SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_zalo_freshchat_messages
    WHERE 
      (__status & 2) = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_zalo_freshchat_messages
    WHERE 
      __status = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_zalo_oa_followed_user
    WHERE 
      (__status & 2) = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_freshchat_zalo_messages
    WHERE 
      (__status & 2) = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_freshchat_zalo_messages
    WHERE 
      __status = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value 

UNION ALL

SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hsr_long_freshchat_response_time
    WHERE response_time::FLOAT > 900
  )::TEXT AS value

