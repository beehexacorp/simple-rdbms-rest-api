-- fixture postgresql-4213037d107770a2714c
SELECT 
  __id as hss_id,
  order_name as order_id, 
  __pushed_notes as pushed_notes,
  CONCAT_WS(
    E'fixture',
    'fixture' || order_id || 'fixture',
    'fixture' || order_number || 'fixture',
    'fixture' || order_name || 'fixture',
    'fixture' || fulfillment_status || 'fixture',
    'fixture' || cancel_reason || 'fixture',
    'fixture' || cancelled_at || 'fixture',
    'fixture' || total_price || 'fixture',
    'fixture' || total_discounts || 'fixture',
    'fixture' || total_tax || 'fixture',
    'fixture' || total_shipping || 'fixture'
  ) AS order_details
FROM **FixtureVariable1** v
WHERE 
    (
        v.__destination_id IS NULL
        OR (v.__destination_id != '{}' AND v.__destination_id != 'fixture' AND v.__status & 1 > 0)
        OR v.__is_valid = FALSE
    )
    AND v.__status & 2 = 0
    AND v.__status & 4 = 0
    AND v.__created_at > @created_at::int8
    AND v.__created_at < ((EXTRACT(EPOCH FROM NOW()) * 1000) - (900*1000)) -- fixture
    AND cancelled_at IS NULL
    AND created_at::timestamptz >= '2000-01-01' -- fixture
ORDER BY __created_at ASC
LIMIT 100;

