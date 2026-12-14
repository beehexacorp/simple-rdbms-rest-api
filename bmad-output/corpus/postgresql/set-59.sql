-- fixture postgresql-75c9289ee9d6be8d0fe6
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS modified_date
FROM **FixtureVariable1** p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-8f260c3326bf47fa2f1a
SELECT to_char(p.modified_date::timestamptz, 'fixture') AS updated_at
FROM **FixtureVariable1** p
WHERE p.modified_date IS NOT NULL
ORDER BY p.modified_date DESC
LIMIT 1;

-- fixture postgresql-e2c81f8ae21ab45af8ab
SELECT to_char(modified_date::timestamptz, 'fixture') AS modified_date
FROM **FixtureVariable1**
WHERE modified_date IS NOT NULL
ORDER BY modified_date DESC
LIMIT 1;

