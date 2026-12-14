-- fixture postgresql-012992aa6eeebb115d50
SELECT replace(jsonb_pretty(jsonb_build_object('fixture', jsonb_agg(variant_id))), '    ', '  ') AS variant_ids
FROM (
    SELECT ceil((row_number() over ()) / 600.0)   AS group_id,
            variant_id                            AS variant_id
    FROM **FixtureVariable1**
    WHERE product_status IN ('fixture', 'fixture', 'fixture', 'fixture') -- fixture
      AND __status & 2 = 0
    ORDER BY variant_id
) a
GROUP BY group_id;

-- fixture postgresql-71c4c83ff5c91ecde4e9
SELECT __id
FROM **FixtureVariable1**
WHERE product_id = @product_id 
    AND product_update_time != @product_update_time
    AND __status & 2 = 0;
SELECT __id
FROM **FixtureVariable2**
WHERE product_id = @product_id 
    AND product_update_time != @product_update_time
    AND __status & 2 = 0;
SELECT __id
FROM **FixtureVariable3**
WHERE product_id = @product_id 
    AND product_update_time != @product_update_time
    AND __status & 2 = 0;
SELECT __id
FROM **FixtureVariable4**
WHERE product_id = @product_id 
    AND product_update_time != @product_update_time
    AND __status & 2 = 0;
SELECT __id
FROM **FixtureVariable5**
WHERE product_id = @product_id 
    AND product_update_time != @product_update_time
    AND __status & 2 = 0;

-- fixture postgresql-7cc8d1b5df3e3850148d
SELECT LEAST(COALESCE(p.update_time::INT, **FixtureVariable1**), @last_pull_time::INT) AS update_time
from **FixtureVariable2** p
where p.update_time is not null
order by p.update_time desc
limit 1;

