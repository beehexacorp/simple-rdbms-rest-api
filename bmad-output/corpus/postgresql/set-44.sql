-- fixture postgresql-90c547b2598ddbe50b49
select to_char(_.hs_last_modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from __hss_hp_gsg_companies _
order by _.hs_last_modified_date desc nulls last 
limit 1

-- fixture postgresql-aa78197c903654f78e42
SELECT TO_CHAR(_.last_modified_date::timestamptz - INTERVAL 'fixture', 'fixture') AS updated_at
FROM __hss_hp_gsg_contacts _
ORDER BY _.last_modified_date DESC NULLS LAST
LIMIT 1

-- fixture postgresql-d8119d6fcff231d7ffa1
SELECT TO_CHAR(_.last_modified_date::timestamptz - INTERVAL 'fixture', 'fixture') AS updated_at
FROM **FixtureVariable1** _
ORDER BY _.last_modified_date DESC NULLS LAST
LIMIT 1

-- fixture postgresql-ec4f8778e0c40738b825
select to_char(_.hs_last_modified_date::timestamptz - INTERVAL 'fixture', 'fixture') as updated_at
from **FixtureVariable1** _
order by _.hs_last_modified_date desc nulls last 
limit 1

