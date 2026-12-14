-- fixture postgresql-04d9cc61b73699d44d08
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
    FROM **FixtureVariable3**
    WHERE 
      __status = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value

-- fixture postgresql-088bb0ac86d209fbd4c8
WITH CTE_DATA AS (
  SELECT __id
  FROM __hss_zalo_oa_hubspot_messages
  WHERE TO_TIMESTAMP(__created_at / 1000) < CURRENT_TIMESTAMP - (@monthInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM __hss_zalo_oa_hubspot_messages TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-0c9d0fda2468b65bcc58
SELECT 
  *
FROM **FixtureVariable1** agent
LIMIT 1

-- fixture postgresql-14eeb64004338190cf69
SELECT 
  zalo_oa_user_id, 
  from_display_name, 
  zalo_oa_email

FROM **FixtureVariable1** USER_CACHING
INNER JOIN **FixtureVariable2** RECENT_USER 
  ON RECENT_USER.user_id = USER_CACHING.zalo_oa_user_id 
  AND RECENT_USER.zalo_oa_id = RECENT_USER.zalo_oa_id

WHERE 
  zalo_oa_user_id = @sender_id 
  AND USER_CACHING.zalo_oa_id = @zalo_oa_id

LIMIT 1

-- fixture postgresql-171000f17c99629f7d2a
UPDATE zalo_oa_user_caching 
SET hubspot_object_id = @hubspot_id
WHERE zalo_oa_email = @zalo_oa_email

-- fixture postgresql-1ab11096b4eb86ed2e4b
SELECT message_id
FROM **FixtureVariable1** WHERE from_id = @zalo_oa_user_id
ORDER BY time DESC
LIMIT 1

-- fixture postgresql-1bc7eae73e0570e7edf7
SELECT 
  *
FROM **FixtureVariable1** ms
WHERE 
  ms.__destination_id = @message_id 
LIMIT 1

-- fixture postgresql-1bf6b1041ea8cb58ad1c
SELECT zalo_oa_email FROM zalo_oa_user_caching WHERE zalo_oa_user_id = @sender_id AND zalo_oa_id = @zalo_oa_id

-- fixture postgresql-2120aa96008126defcf7
INSERT INTO zalo_oa_user_caching(zalo_oa_user_id, zalo_oa_id, zalo_oa_email) VALUES (@zalo_oa_user_id, @zalo_oa_id, @zalo_oa_email)
ON CONFLICT (zalo_oa_user_id, zalo_oa_id)
DO NOTHING;
SELECT 1;

-- fixture postgresql-2adbf51b10d8f0816826
SELECT __id FROM __hss_hubspot_zalo_oa_messagecontent WHERE message_id = @message_id AND __destination_id IS NULL LIMIT 1

-- fixture postgresql-2dcf3880353d8809eea7
WITH CTE_DATA AS (
  SELECT __id
  FROM **FixtureVariable1**
  WHERE TO_TIMESTAMP(__created_at / 1000) < CURRENT_TIMESTAMP - (@monthInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM **FixtureVariable1** TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-2e59756c351c1a07c3d9
SELECT zalo_oa_user_id FROM **FixtureVariable1** WHERE zalo_oa_email = @zalo_oa_email LIMIT 1

-- fixture postgresql-2fe9690385424a5e382d
SELECT zalo_oa_group_id FROM **FixtureVariable1** WHERE zalo_oa_email = @zalo_oa_email LIMIT 1

-- fixture postgresql-3df283a93e2e7f703f3f
SELECT message_id
FROM **FixtureVariable1** WHERE group_id = @zalo_oa_group_id
ORDER BY time DESC
LIMIT 1

-- fixture postgresql-436872f94c99ba895aa5
SELECT zalo_oa_user_id FROM zalo_oa_user_caching WHERE zalo_oa_email = @zalo_oa_email LIMIT 1

-- fixture postgresql-45a773f8a6f86e71f65d
SELECT 
  *
FROM __hss_zalo_oa_hubspot_agent_messages ms
WHERE 
  ms.__destination_id = @message_id 
LIMIT 1

-- fixture postgresql-46ea39e0f283c7244dc4
UPDATE **FixtureVariable1** 
SET hubspot_object_id = @hubspot_id
WHERE zalo_oa_email = @zalo_oa_email

-- fixture postgresql-595c9a9884ccaedf62b7
SELECT
  key,
  name,
  CURRENT_TIMESTAMP::TEXT AS timestamp
FROM "__hss_config_clean_up"

-- fixture postgresql-5f38af1df80b3e35b705
SELECT 
  *
FROM **FixtureVariable1** u
WHERE 
  u.zalo_oa_user_id = @user_id 
LIMIT 1

-- fixture postgresql-604eeb5843fad9e114a6
SELECT 
  *
FROM **FixtureVariable1** hm
WHERE 
  hm.__destination_id = @zalo_msg_id
LIMIT 1

-- fixture postgresql-650d3d0aea2e68896ebe
SELECT zalo_oa_group_id FROM zalo_oa_chatgroup_caching WHERE zalo_oa_email = @zalo_oa_email LIMIT 1

-- fixture postgresql-665b55166815c5308c1e
SELECT 
  *
FROM zalo_oa_user_caching u
WHERE 
  u.zalo_oa_user_id = @user_id 
LIMIT 1

-- fixture postgresql-6971ba36d2bd663a7bd5
SELECT message_id
FROM __hss_zalo_oa_hubspot_chatgroup_messages WHERE group_id = @zalo_oa_group_id
ORDER BY time DESC
LIMIT 1

-- fixture postgresql-72405d1cff8fd2b9240c
WITH CTE_DATA AS (
  SELECT __id
  FROM **FixtureVariable1**
  WHERE TO_TIMESTAMP(__created_at / 1000) < CURRENT_TIMESTAMP - (@dayInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM **FixtureVariable1** TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-7688891da018a0ce7690
WITH CTE_DATA AS (
  SELECT __id
  FROM **FixtureVariable1**
  WHERE TO_TIMESTAMP(__updated_at / 1000) < CURRENT_TIMESTAMP - (@dayInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM **FixtureVariable1** TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-82ab87433acd4566de9e
SELECT time FROM __hss_zalo_oa_recent_user ORDER BY CAST(time AS bigint) DESC LIMIT 1

-- fixture postgresql-8fc7622f7d1e65b224a3
SELECT 
  *
FROM hubspot_agent_metadata agent
LIMIT 1

-- fixture postgresql-946a175ce382b27c73d7
SELECT 
  '10000000-0000-0000-0000-100000000000' AS id,
  (
    SELECT COUNT(*) 
    FROM __hss_zalo_oa_hubspot_messages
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
    FROM __hss_zalo_oa_hubspot_messages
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
    FROM __hss_hubspot_zalo_oa_messages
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
    FROM __hss_hubspot_zalo_oa_messages
    WHERE 
      __status = 0
      AND __created_at >= (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW()))::BIGINT * 1000)
      AND __created_at < (EXTRACT(EPOCH FROM DATE_TRUNC('fixture', NOW() + INTERVAL 'fixture'))::BIGINT * 1000)
  )::TEXT AS value

-- fixture postgresql-a50915e356673aa1d0dc
SELECT message_id
FROM __hss_zalo_oa_hubspot_messages WHERE from_id = @zalo_oa_user_id
ORDER BY time DESC
LIMIT 1

-- fixture postgresql-aca673fd7dd04b04d0de
WITH CTE_DATA AS (
  SELECT __id
  FROM __hsr_long_hubspot_response_time
  WHERE TO_TIMESTAMP(__created_at / 1000) < CURRENT_TIMESTAMP - (@dayInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM __hsr_long_hubspot_response_time TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-ad86d767e8f0a8213b63
SELECT zalo_oa_email FROM **FixtureVariable1** WHERE zalo_oa_user_id = @sender_id AND zalo_oa_id = @zalo_oa_id

-- fixture postgresql-ae39af3581335e50ef18
SELECT __id FROM __hss_zalo_oa_recent_user WHERE user_id = @sender_id LIMIT 1

-- fixture postgresql-b165b918d5a9bab11adc
WITH CTE_DATA AS (
  SELECT __id
  FROM __hss_hubspot_zalo_oa_messages
  WHERE TO_TIMESTAMP(__created_at / 1000) < CURRENT_TIMESTAMP - (@monthInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM __hss_hubspot_zalo_oa_messages TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-bdb52db17044167c7056
SELECT 
  *
FROM __hss_hubspot_zalo_oa_messagecontent hm
WHERE 
  hm.__destination_id = @zalo_msg_id
LIMIT 1

-- fixture postgresql-d063cc0111236c388b0a
INSERT INTO **FixtureVariable1**(zalo_oa_user_id, zalo_oa_id, zalo_oa_email) VALUES (@zalo_oa_user_id, @zalo_oa_id, @zalo_oa_email)
ON CONFLICT (zalo_oa_user_id, zalo_oa_id)
DO NOTHING;
SELECT 1;

-- fixture postgresql-d23d2a01e339564861b5
SELECT __id FROM **FixtureVariable1** WHERE user_id = @sender_id LIMIT 1

-- fixture postgresql-d9e0728ac04b8ebdd096
SELECT 
  zalo_oa_user_id, 
  from_display_name, 
  zalo_oa_email

FROM zalo_oa_user_caching USER_CACHING
INNER JOIN __hss_zalo_oa_recent_user RECENT_USER 
  ON RECENT_USER.user_id = USER_CACHING.zalo_oa_user_id 
  AND RECENT_USER.zalo_oa_id = RECENT_USER.zalo_oa_id

WHERE 
  zalo_oa_user_id = @sender_id 
  AND USER_CACHING.zalo_oa_id = @zalo_oa_id

LIMIT 1

-- fixture postgresql-e50995297d14bf2cd6fe
SELECT
  key,
  name,
  CURRENT_TIMESTAMP::TEXT AS timestamp
FROM "**FixtureVariable1**"

-- fixture postgresql-e8a9e8f0f9cfe4f76224
SELECT key, value
FROM "**FixtureVariable1**"
WHERE key = @key

-- fixture postgresql-e90eceee7a01edf669e0
WITH CTE_DATA AS (
  SELECT __id
  FROM __hss_long_hubspot_resp_time_raw
  WHERE TO_TIMESTAMP(__updated_at / 1000) < CURRENT_TIMESTAMP - (@dayInterval::INT * INTERVAL 'fixture')
  ORDER BY __id DESC
  LIMIT 1000
)

DELETE FROM __hss_long_hubspot_resp_time_raw TBL
USING CTE_DATA
WHERE TBL.__id = CTE_DATA.__id
RETURNING TBL.__id;

-- fixture postgresql-ef7996926c7bc791f4e6
SELECT key, value
FROM "__hss_config_clean_up"
WHERE key = @key

-- fixture postgresql-fb456074084cee791a89
SELECT __id FROM **FixtureVariable1** WHERE message_id = @message_id AND __destination_id IS NULL LIMIT 1

