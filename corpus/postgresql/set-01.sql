-- fixture postgresql-3c47c1b3b12f00073e99
SELECT time FROM __hss_zalo_recent_user ORDER BY CAST(time AS bigint) DESC LIMIT 1

-- fixture postgresql-55570c4ca3fdf814f724
SELECT __id FROM __hss_zalo_recent_user WHERE user_id = @sender_id LIMIT 1

-- fixture postgresql-5ba128b9e034e3b626ec
SELECT zalo_user_id FROM zalo_crm_conversations WHERE conversation_id = @conversation_id LIMIT 1

-- fixture postgresql-64ccf191c82324f5beb2
WITH CTE AS (
  SELECT __id,
        ROW_NUMBER() OVER (PARTITION BY conversation_id ORDER BY __updated_at desc) AS rowNumber
  FROM __hss_crm_watermark
  WHERE __status = 0
)     
DELETE FROM __hss_crm_watermark
WHERE EXISTS (
    SELECT 1
    FROM CTE
    WHERE __hss_crm_watermark.__id = CTE.__id
      AND CTE.rowNumber > 1
);

-- fixture postgresql-69a9312be743270c7cc7
SELECT __id FROM __hss_zalo_message_working_hours WHERE message_id = @message_id LIMIT 1

-- fixture postgresql-7f9522409a8f04b8b8b3
SELECT
(NOW() AT TIME ZONE 'fixture' AT TIME ZONE '1')::time >= @start_time::time AND
(NOW() AT TIME ZONE 'fixture' AT TIME ZONE '1')::time < @end_time::time AND
NOT EXISTS (
  SELECT 1
  FROM schema_sync_date_off_config od
  WHERE od.date = TO_CHAR((NOW() AT TIME ZONE 'fixture' AT TIME ZONE '1')::date, 'fixture')
) AS is_working_time;

-- fixture postgresql-86f38fa30b16c1050c53
select (EXTRACT(EPOCH FROM NOW())::BIGINT - (p.__updated_at::BIGINT)/1000)/60 AS time_difference
from __hss_crm_agent_message p
where p.conversation_id LIKE @conversation_id
order by p.__updated_at desc
limit 1;

-- fixture postgresql-8bb1ca3e258e53bfbd0e
SELECT crm_user_id FROM zalo_crm_conversations WHERE zalo_user_id = @sender_id

-- fixture postgresql-9b172b54d1ef4b3ce4f0
select (EXTRACT(EPOCH FROM NOW())::BIGINT - (p.__updated_at::BIGINT)/1000)/60 AS time_difference
from __hss_zalo_message_working_hours p
where p.__destination_id LIKE @conversation_id
order by p.__updated_at desc
limit 1;

-- fixture postgresql-ae2864604e1c367bab5f
INSERT INTO zalo_crm_conversations(zalo_user_id, crm_user_id, user_name, conversation_id)
VALUES (@zalo_user_id, @crm_user_id, @user_name, @conversation_id)
ON CONFLICT (zalo_user_id)
DO UPDATE SET 
    user_name = excluded.user_name,
    conversation_id = excluded.conversation_id
RETURNING 1;

-- fixture postgresql-b23630c0210444dd7cde
SELECT
    @conversation_id as conversation_id,
    @watermark as watermark,
    (EXTRACT(EPOCH FROM NOW()) * 10000)::BIGINT + @random::BIGINT as timestamp

-- fixture postgresql-b8e511dae59f256b230c
SELECT *
FROM __hss_sync_time_config c
LIMIT 1

-- fixture postgresql-f3687a2ec3325d52136a
SELECT crm_user_id, user_name, conversation_id FROM zalo_crm_conversations WHERE zalo_user_id = @sender_id

