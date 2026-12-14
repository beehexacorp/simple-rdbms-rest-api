# Dialect — PostgreSQL

**Answer first.** This file is the canonical detail design of the `postgresql` dialect pack (Decision P1, [13](../13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)). The pack connects through Npgsql 10.0.4. It reads the catalog from `pg_catalog` and maps each native type to a snapshot `ScalarType`. It gives the core base generator its syntax pieces: `"x"` quoting, `@p0` markers, `LIMIT n`, explicit `NULLS FIRST/LAST`, a row-value seek and `RETURNING`. Upsert is `INSERT … ON CONFLICT (pk) DO UPDATE`, a supplied `GENERATED ALWAYS` identity value gets `OVERRIDING SYSTEM VALUE` (Decision P3), and SQLSTATEs map to registry codes. One syntax variant serves PostgreSQL 12 to 19; 19 is the first acceptance target (Decision P3). The dialect-neutral pipeline is in [02](../02-query-ir-and-dialects.md) and [13](../13-core-pipeline-and-dialect-packs.md). Plan slot 3 of Firebird (1) → SAP SQL Anywhere (2) → PostgreSQL (3) → MySQL (4) → MariaDB (5) → SQL Server 2012+ (6) → other Linux-installable engines in the PRD list (7, none today) → SQL Server 2008 / 2008 R2 (8); Oracle (9) ignored for now (Decision O1).

Plan position: **the reference dialect pack of release 1** (Decision Z3, user, 2026-12-14; supersedes the slot-3 position of Decision O1). It is first in every UI-visible slice (Decision Z4): Connect in U3, Analyze in U4, Read SQL in U5 (dry run) and U6 (real reads and pages), Write SQL and errors in U7. It waits on no other dialect pack; the core pipeline parts it needs are built in the same slices. Firebird, the second release-1 pack, follows each part in U9. Slice list: [spine delivery slices](../../arch-data-gateway.md#delivery-slices).

Status: **Refined 2026-12-14** against the PostgreSQL 12–18 documentation and Npgsql 10.0.4 (evidence in the [research digest](../../../research-data-gateway/digests/dialect-postgresql.md), claim IDs `PG-nn` and `NP-nn`), and rechecked against the PostgreSQL 19 release notes and `INSERT` reference (accessed 2026-12-14). The core changes this design needed are provided by the core pipeline (Decision: 2026-12-14, P1 consolidation; see [Open items](#open-items)).

| Item | Value |
|---|---|
| Dialect id | `postgresql` |
| Versions | PostgreSQL 19 is the first acceptance target (released 2026-11-19; Decision P3); 18 and 12 remain supported variants; 12 stays the minimum (01; Decision P3). 12, 13 and 14 are end of life upstream (PG-16; [versioning policy](https://www.postgresql.org/support/versioning/), accessed 2026-12-14: 14 EOL 2026-11-12) |
| Driver | Npgsql 10.0.4 (2026-11-20; net10.0). Npgsql 11.0.0 is not used: the EF Core 10 store provider depends on Npgsql 10.x and one Npgsql runs per process (NP-10) |
| Project | `gateway/src/Beehexa.Rdbms.Dialects.PostgreSql` ([09](../09-structure-fsd-ddd.md)) |
| Pack classes | `PostgreSqlDialectPack : IDialectPack`, `PostgreSqlConnectionProvider`, `PostgreSqlSyntax`, `PostgreSqlSchemaReader`, `PostgreSqlTypeMapper`, `PostgreSqlErrorMapper`, `PostgreSqlCatalogSql` (static SQL text) |
| `Parts` | `Connect` (story 6), `+ Analyze` (story 1), `+ Read` (story 7), `+ Write` (story 8) |
| Delivery epic (dialect pack) | [epic-gw-dialect-postgresql](../../../initiative-data-gateway/tickets/epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md) |
| Connect story | [Connect to PostgreSQL](../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) |
| Research digest | [dialect-postgresql](../../../research-data-gateway/digests/dialect-postgresql.md) |

## Sources to read

- PostgreSQL 18 documentation (12 to 18 compared where a feature changed): lexical structure, `SELECT`, `INSERT … ON CONFLICT`, `MERGE`, `LIKE`, row constructor comparison, `pg_class`, `pg_attribute`, error codes, collations, versioning policy
- Npgsql 10 documentation (basic usage, type mapping, date and time, enums) and the v10.0.4 source
- [dab-and-keyset-r3-1 digest](../../../research-data-gateway/digests/dab-and-keyset-r3-1.md) K1
- [web-r2-1 digest](../../../research-data-gateway/digests/web-r2-1.md) C17

## Connect — parse, forced settings and detection

Moved 2026-12-14 from the [Connect to PostgreSQL](../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) story (content unchanged); this section is canonical. `PostgreSqlConnectionProvider` implements `IConnectionProvider.Factory`, `Parse`, `DetectAsync` and `ClearPool`, and `PostgreSqlErrorMapper.Map` classifies connect failures ([Errors](#errors)), behind the neutral `/api/v1/connect` endpoint of R3 ([01](../01-connections.md#parsing-and-redaction-per-driver)). `Parse` and `DetectAsync` report failures by throwing `GatewayException` with a registry code. `/api/v1/connect` saves nothing and starts nothing.

| Step | Rule | Evidence |
|---|---|---|
| Allowlist first | `Parse` splits the raw string with the generic `DbConnectionStringBuilder` and checks every key against the allowlist before building `NpgsqlConnectionStringBuilder`, because the Npgsql builder throws `ArgumentException` for an unknown key and would hide it as `connection-string-invalid`. An unparsable string → 400 `connection-string-invalid`; a key outside the allowlist → 400 `connection-string-key-not-allowed` (key names only) | NP-11 |
| Allowed keys (with their Npgsql synonyms) | `Host`, `Port`, `Database`, `Username`, `Password`, `SSL Mode`, `Timeout`, `Command Timeout`, `Search Path`, `Pooling`, `Minimum Pool Size`, `Maximum Pool Size`, `Connection Idle Lifetime`, `Keepalive`, `Target Session Attributes`, `Load Balance Hosts`, `Application Name`, `Include Error Detail`, `Persist Security Info` | NP-11 |
| Refused keys | Any other key, including `Log Parameters` (would log parameter values), `Options`, `Passfile`, `Root Certificate`, `SSL Certificate`, `SSL Key`, `SSL Password`, `Integrated Security`, `Kerberos Service Name` and `Server Compatibility Mode` | — |
| Builder | `NpgsqlConnectionStringBuilder` (Npgsql 10.0.4); requires `Host`, `Database` and `Username`; a missing required key → `connection-string-invalid` | C17 (web-r2-1) |
| Forced settings | `Timeout=10`, `Persist Security Info=false`, `Include Error Detail=false`, `Application Name=beehexa.rdbms.gateway`; a user value for any of them is overridden | C17 (web-r2-1) |
| Canonical string and redaction | The canonical string is rebuilt with the keys in ordinal order (the builder keeps the input order) and is the pool key; `Password` is redacted as `***` in `Redacted`, which `ToString()` returns | NP-11 |
| Version | `DetectAsync` runs `SHOW server_version` and reads the leading `major[.minor]` digits, ignoring a distribution suffix such as `18.1 (Debian 18.1-1.pgdg13+1)`. A major version below 12, or a text with no leading digits → `GatewayException(server-version-unsupported)` (422); 12 is the minimum (Decision P3 U2) | PG-16 |
| Pool clear | `ClearPool` = `NpgsqlConnection.ClearPool(connection)` (core default no-op); R3 calls it after a connect-category failure and retries once | NP-09 |

Capabilities returned for every accepted version (12 and later, including 19):

| Capability | Value |
|---|---|
| `limitStyle`, `seekStyle` | `limit`, `row-value` |
| `supportsReturning`, `returningRows`, `returningOn`, `supportsOutputClause` | `true`, `multiple`, `["insert","update","delete"]`, `false` |
| `supportsNullsOrdering`, `nullsSortLow` | `true`, `false` |
| `supportsOffsetFetch`, `supportsSequences` | `true`, `true` |
| `supportsMerge` | `major ≥ 15` (informational; upsert never uses `MERGE`) |
| `identifierQuote`, `parameterPrefix`, `maxParameters` | `""` (the open and close pair, as `[]` for SQL Server in 01), `@`, `65535` (NP-06; the default 2,100 would refuse valid PostgreSQL statements) |
| `upsertMatchesAnyUniqueKey`, `serverGeneration` | `false`, `null` |
| `identityOverride`, `maxLikePatternBytes` | `OverridingSystemValue` (Decision P3), `null` |

## Version variants (`SyntaxFor(ServerInfo)`)

`SyntaxFor` returns the single `PostgreSqlSyntax` instance for every accepted server. No construct the pack emits changed between 12 and 19. The version differences below affect only the schema reader or are not used.

| Version | Difference | Pack decision |
|---|---|---|
| 12 | `attgenerated` (stored generated columns) appears | `IsComputed = attgenerated <> ''` on every version |
| 14 | `reltuples = -1` means "never analyzed"; before 14 it is `0` | `RowEstimate = null` when `reltuples < 0` |
| 15 | `MERGE`; numeric scale may be negative or larger than the precision | `MERGE` not used (`supportsMerge` informational); scale decoded with sign (see [Type map](#type-map--native-type--snapshot-type--graphql--edm)) |
| 17 | `MERGE … RETURNING` | Not used |
| 18 | `RETURNING OLD/NEW`; virtual generated columns (`attgenerated = 'v'`) | Not used; `v` counts as computed |
| 19 | Released 2026-11-19 (first acceptance target, Decision P3). The release notes list no change to `ON CONFLICT … DO UPDATE`, `RETURNING`, `OVERRIDING`, `LIKE`, `LIMIT`, `NULLS FIRST/LAST`, row-value comparison or the catalog columns read here; they add `INSERT … ON CONFLICT DO SELECT … RETURNING` | Same syntax; `DO SELECT` not used, because one variant serves 12–19 (real-DB claim) |

## Syntax per area

| Area | PostgreSQL (`PostgreSqlSyntax`) | Evidence |
|---|---|---|
| Quote | `QuoteIdentifier(n)` = `"` + `n` with each `"` doubled + `"`; a NUL or empty name throws `ArgumentException` (names come only from the snapshot) | PG-01 |
| Param | `ParameterName(i)` = `@p{i}`; `ParameterStyle.Named`. Npgsql rewrites named markers to `$n`; `$n` is not used because Npgsql treats only unnamed parameters as positional and the core executor always names them | NP-01, NP-06 |
| Max parameters | 65,535 per statement (`Capabilities.MaxParameters`) | NP-06 |
| Seek predicate | Row value `("a", "id") > (@p0, @p1)` (`<` for all DESC) when every key column is NOT NULL and all directions are equal; otherwise the core OR-expanded form with its leading bound. Chosen by the core base generator from `Capabilities.SeekStyle = RowValue` | PG-06, K1 |
| Limit | `LimitClause(n)` = `LIMIT n`, `LimitPlacement.End` | PG-03 |
| NULL order | `NullsOrdering(dir, nulls)` = `NULLS FIRST` or `NULLS LAST` (always text; the core asks only for nullable columns) | PG-04 |
| LIKE | `LikeEscape('\\', "", "\\%_")`: backslash is PostgreSQL's default escape, so no `ESCAPE` clause and no string literal is written; the core renders nothing after the LIKE parameter when `EscapeClause` is empty (core story 5) | PG-05 |
| Returning | `RETURNING` on insert, update, delete and upsert; `ReadStrategy.Returning` | PG-09 |
| Count | `COUNT(*)` (core default `CountExpression`; `count` returns `bigint`) | — |
| Starts with, projection | `StartsWith` and `ProjectColumn` keep their core defaults (`LIKE`, the quoted name) | — |
| Supplied identity value (Decision P3) | `Capabilities.IdentityOverride = OverridingSystemValue`. When the shape's `SuppliedIdentityAlways` is true (a `GENERATED ALWAYS` identity column is in the column list), `Insert` and `Upsert` write `OVERRIDING SYSTEM VALUE` between the column list and `VALUES`. A `GENERATED BY DEFAULT` column needs nothing; an omitted key is generated by the sequence and returned by `RETURNING` | PostgreSQL 19 `INSERT` reference |
| Never emitted | `OFFSET`, `MERGE`, `RETURNING OLD/NEW`, `ON CONFLICT DO SELECT`, `OVERRIDING USER VALUE`, string or numeric literals other than the `LIMIT` row count | — |
| Offset | never | — |
| Upsert | `INSERT INTO t (cols) VALUES (…) ON CONFLICT (pk) DO UPDATE SET "c" = EXCLUDED."c", … RETURNING …`; with no update column: `… ON CONFLICT (pk) DO NOTHING` | PG-07, PG-09 |
| Returned row after upsert | `RETURNING` (`Returning`); for `DO NOTHING`, `ReselectByKey` so an existing row is still returned | PG-09 |
| Schema-drift errors → 409 `schema-drift` | SQLSTATE `42P01` (undefined table) / `42703` (undefined column) | PG-12 |

### Write forms

`ParameterOrder` lists shape indexes in text order. The PostgreSQL forms reference each shape parameter once, in shape order, so every `ParameterOrder` is `[0, 1, …, n-1]`.

| Shape | `WriteForm` (one statement) | `ReturnStrategy` |
|---|---|---|
| `InsertShape` | `INSERT INTO {t} ({cols})[ OVERRIDING SYSTEM VALUE] VALUES ({row0}), ({row1}) …[ RETURNING {ret}]` | `Returning`, or `None` when `Returning` is empty |
| `UpdateShape` | `UPDATE {t} SET {c} = {p}, … WHERE {where}[ RETURNING {ret}]` | same |
| `DeleteShape` | `DELETE FROM {t} WHERE {where}[ RETURNING {ret}]` | same |
| `UpsertShape`, `UpdateColumns` not empty | `INSERT INTO {t} ({cols})[ OVERRIDING SYSTEM VALUE] VALUES ({vals}) ON CONFLICT ({keys}) DO UPDATE SET {u} = EXCLUDED.{u}, …[ RETURNING {ret}]` | same |
| `UpsertShape`, `UpdateColumns` empty | `INSERT INTO {t} ({cols})[ OVERRIDING SYSTEM VALUE] VALUES ({vals}) ON CONFLICT ({keys}) DO NOTHING` | `ReselectByKey` (core adds the read-back), or `None` when `Returning` is empty |

`[ OVERRIDING SYSTEM VALUE]` is written only when the shape's `SuppliedIdentityAlways` is true (Decision P3). `GeneratedKeyQuery` is always null: every PostgreSQL form returns rows natively. A multi-row insert is one statement on every version. A supplied identity value does not move the identity sequence (real-DB claim RDB-PG-ID), so a later generated value can collide with it and return `unique-violation`; this is the accepted consequence of Decision P3.

## Analyze — catalog queries

`ReadAsync` and `FingerprintAsync` receive `ServerInfo` (core story 1); the PostgreSQL catalog SQL is the same text on 12–19, so the reader does not branch on it. All catalog SQL is static text in `PostgreSqlCatalogSql`; the only parameter is `@schemas` (`text[]`, or DBNull for "all schemas"). Every query reads `pg_catalog` with schema-qualified functions, so a hostile `search_path` cannot redirect it. Each query runs with `CommandTimeout = policy.timeoutSeconds` (at most 30 s, INV-7).

| Item | Catalog source | Query |
|---|---|---|
| Tables, views | `pg_class` (`relkind` `r`, `p`, `f` → Table; `v`, `m` → View; partitions excluded), `pg_namespace` | `Relations` |
| Columns | `pg_attribute`, `pg_type` (domains resolved one level to their base type) | `Columns` |
| PK, unique | `pg_index` (`indisprimary`; `indisunique` without predicate or expression, valid, key columns only) | `Keys` |
| FK | `pg_constraint` (`contype = 'f'`, not inherited from a parent constraint) | `ForeignKeys` |
| Identity / computed | `pg_attribute.attidentity` (`a` = `GENERATED ALWAYS` → `IdentityAlways`, `d` = `BY DEFAULT`), `attgenerated` (`s`, `v`) | `Columns` |
| Comments | `obj_description(oid, 'pg_class')`, `col_description(oid, attnum)` → `RawTable.Comment`, `RawColumn.Comment` | `Relations`, `Columns` |
| Row estimate | `pg_class.reltuples` (null when negative) → `RawTable.RowEstimate` | `Relations` |
| Privileges | Tables with `has_any_column_privilege(oid, 'SELECT')`; columns with `has_column_privilege(oid, attnum, 'SELECT')` | all |
| Default schema | `public` (`TableInfo.IsDefaultSchema`, core story 1 assumption) | `Relations` |

`@schemas` is derived from `SchemaScope.Include`: when every include pattern has a literal schema part (no `*` or `?`), it holds those distinct schema names; otherwise, and when `Include` is empty, it is DBNull. `Exclude`, table patterns and `SchemaScope.IncludeViews` are applied afterwards in code by the core `SchemaScopeMatcher`.

`Relations`:

```sql
SELECT n.nspname AS table_schema, c.relname AS table_name, c.relkind AS relkind,
       n.nspname = 'public' AS is_default_schema,
       CASE WHEN c.reltuples < 0 THEN NULL ELSE c.reltuples::bigint END AS row_estimate,
       pg_catalog.obj_description(c.oid, 'pg_class') AS table_comment
FROM pg_catalog.pg_class c
JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind IN ('r', 'p', 'v', 'm', 'f') AND NOT c.relispartition
  AND n.nspname <> 'information_schema' AND left(n.nspname, 3) <> 'pg_'
  AND (@schemas::text[] IS NULL OR n.nspname = ANY (@schemas::text[]))
  AND pg_catalog.has_any_column_privilege(c.oid, 'SELECT')
ORDER BY n.nspname COLLATE "C", c.relname COLLATE "C"
```

`Columns`:

```sql
SELECT n.nspname AS table_schema, c.relname AS table_name, a.attname AS column_name, a.attnum AS ordinal,
       NOT a.attnotnull AS is_nullable, a.attidentity <> '' AS is_identity, a.attidentity = 'a' AS identity_always,
       a.attgenerated <> '' AS is_computed,
       bn.nspname AS base_type_schema, bt.typname AS base_type_name, bt.typtype AS base_type_kind,
       bt.typcategory AS base_type_category,
       CASE WHEN t.typtype = 'd' THEN t.typtypmod ELSE a.atttypmod END AS type_mod,
       pg_catalog.format_type(a.atttypid, a.atttypmod) AS display_type,
       pg_catalog.col_description(c.oid, a.attnum) AS column_comment
FROM pg_catalog.pg_attribute a
JOIN pg_catalog.pg_class c ON c.oid = a.attrelid
JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
JOIN pg_catalog.pg_type t ON t.oid = a.atttypid
JOIN pg_catalog.pg_type bt ON bt.oid = CASE WHEN t.typtype = 'd' THEN t.typbasetype ELSE t.oid END
JOIN pg_catalog.pg_namespace bn ON bn.oid = bt.typnamespace
WHERE a.attnum > 0 AND NOT a.attisdropped
  AND c.relkind IN ('r', 'p', 'v', 'm', 'f') AND NOT c.relispartition
  AND n.nspname <> 'information_schema' AND left(n.nspname, 3) <> 'pg_'
  AND (@schemas::text[] IS NULL OR n.nspname = ANY (@schemas::text[]))
  AND pg_catalog.has_column_privilege(c.oid, a.attnum, 'SELECT')
ORDER BY n.nspname COLLATE "C", c.relname COLLATE "C", a.attnum
```

`Keys` (primary key and unique keys, one row per key column):

```sql
SELECT n.nspname AS table_schema, c.relname AS table_name, i.relname AS key_name,
       x.indisprimary AS is_primary, k.ord AS key_ordinal, a.attname AS column_name
FROM pg_catalog.pg_index x
JOIN pg_catalog.pg_class c ON c.oid = x.indrelid
JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
JOIN pg_catalog.pg_class i ON i.oid = x.indexrelid
CROSS JOIN LATERAL unnest(x.indkey::int2[]) WITH ORDINALITY AS k(attnum, ord)
JOIN pg_catalog.pg_attribute a ON a.attrelid = c.oid AND a.attnum = k.attnum
WHERE x.indisunique AND x.indisvalid AND x.indpred IS NULL AND x.indexprs IS NULL
  AND k.ord <= x.indnkeyatts
  AND c.relkind IN ('r', 'p', 'm', 'f') AND NOT c.relispartition
  AND n.nspname <> 'information_schema' AND left(n.nspname, 3) <> 'pg_'
  AND (@schemas::text[] IS NULL OR n.nspname = ANY (@schemas::text[]))
ORDER BY n.nspname COLLATE "C", c.relname COLLATE "C", i.relname COLLATE "C", k.ord
```

`ForeignKeys` (one row per column pair):

```sql
SELECT n.nspname AS table_schema, c.relname AS table_name, f.conname AS fk_name, k.ord AS key_ordinal,
       a.attname AS column_name, rn.nspname AS ref_schema, rc.relname AS ref_table, ra.attname AS ref_column
FROM pg_catalog.pg_constraint f
JOIN pg_catalog.pg_class c ON c.oid = f.conrelid
JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
JOIN pg_catalog.pg_class rc ON rc.oid = f.confrelid
JOIN pg_catalog.pg_namespace rn ON rn.oid = rc.relnamespace
CROSS JOIN LATERAL unnest(f.conkey, f.confkey) WITH ORDINALITY AS k(attnum, ref_attnum, ord)
JOIN pg_catalog.pg_attribute a ON a.attrelid = f.conrelid AND a.attnum = k.attnum
JOIN pg_catalog.pg_attribute ra ON ra.attrelid = f.confrelid AND ra.attnum = k.ref_attnum
WHERE f.contype = 'f' AND f.conparentid = 0
  AND c.relkind IN ('r', 'p', 'f') AND NOT c.relispartition
  AND n.nspname <> 'information_schema' AND left(n.nspname, 3) <> 'pg_'
  AND (@schemas::text[] IS NULL OR n.nspname = ANY (@schemas::text[]))
ORDER BY n.nspname COLLATE "C", c.relname COLLATE "C", f.conname COLLATE "C", k.ord
```

Mapping to `RawCatalog` (core story 1):

| `RawCatalog` field | From |
|---|---|
| `RawTable.Schema`, `Name`, `IsDefaultSchema` | `table_schema`, `table_name`, `is_default_schema` |
| `RawTable.Comment`, `RowEstimate` | `table_comment`, `row_estimate` |
| `RawTable.Kind` | `relkind` `r`, `p`, `f` → `Table`; `v`, `m` → `View` |
| `RawTable.Columns` | `Columns` rows of the table, in `attnum` order |
| `RawTable.PrimaryKey` | `Keys` rows with `is_primary`, in `key_ordinal` order |
| `RawTable.UniqueIndexes` | `Keys` rows without `is_primary`, grouped by `key_name` |
| `RawTable.ForeignKeys` | `ForeignKeys` rows grouped by `fk_name` |
| `RawColumn.Name`, `Ordinal`, `Nullable`, `IsIdentity`, `IdentityAlways`, `IsComputed`, `Comment` | `column_name`, `ordinal`, `is_nullable`, `is_identity`, `identity_always`, `is_computed`, `column_comment` |
| `RawColumn.Native` | `NativeColumnType(Name, Length, Precision, Scale, Display)` as in the [type map](#type-map--native-type--snapshot-type--graphql--edm); `IsLob` is false for every PostgreSQL type (`text` and `varchar` are orderable; `bytea`, `json`, `jsonb` and `xml` are already refused as order columns by their `ScalarType`) |

A `PostgresException` with SQLSTATE `42501` during `ReadAsync` or `FingerprintAsync` throws `GatewayException(introspection-permission-denied)`; any other exception propagates to the analyze run (R4 story 3).

| Check | Query |
|---|---|
| Health check (after open) | `SELECT 1` (core default `ISchemaReader.HealthCheckSql`) |
| Drift fingerprint rows | `Fingerprint` below: one row per visible column with `table_schema`, `table_name`, `relkind` and a SHA-256 `row_hash`, ordered with `COLLATE "C"` (byte order, independent of the database collation, PG-15) |

`Fingerprint`:

```sql
SELECT n.nspname AS table_schema, c.relname AS table_name, c.relkind AS relkind,
       encode(sha256(convert_to(concat_ws('|', n.nspname, c.relname, a.attname,
              pg_catalog.format_type(a.atttypid, a.atttypmod), a.attnotnull::text), 'UTF8')), 'hex') AS row_hash
FROM pg_catalog.pg_attribute a
JOIN pg_catalog.pg_class c ON c.oid = a.attrelid
JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
WHERE a.attnum > 0 AND NOT a.attisdropped
  AND c.relkind IN ('r', 'p', 'v', 'm', 'f') AND NOT c.relispartition
  AND n.nspname <> 'information_schema' AND left(n.nspname, 3) <> 'pg_'
  AND (@schemas::text[] IS NULL OR n.nspname = ANY (@schemas::text[]))
  AND pg_catalog.has_column_privilege(c.oid, a.attnum, 'SELECT')
ORDER BY n.nspname COLLATE "C", c.relname COLLATE "C", a.attnum
```

`FingerprintAsync` drops rows outside the scope with the core `SchemaScopeMatcher` and returns `CatalogFingerprint.Fold` of the remaining `row_hash` values, in row order ([12](../12-background-jobs.md#cheap-queries-per-dialect); the pack folds and R4 only compares, core story 1). `sha256` replaces `md5` because FIPS-mode builds can refuse `md5`.

## Type map — native type → snapshot type → GraphQL → EDM

`NativeColumnType` for PostgreSQL:

- `Name` is the base type name: `typname` for a `pg_catalog` type (`int4`, `numeric`, `timestamptz`, `_int4` for an array), `citext` for the extension type in any schema, `enum:<schema>.<typname>` for an enum, and `<schema>.<typname>` for any other user type (unsupported).
- `Display` is `format_type(atttypid, atttypmod)`, so a domain column shows the domain name.
- `Length` (`varchar`, `bpchar`) is `type_mod - 4` when `type_mod > 0`.
- `Precision` and `Scale` (`numeric`) are `((type_mod - 4) >> 16) & 0xFFFF` and `(((type_mod - 4) & 0x7FF) ^ 1024) - 1024` (sign-extended for the PostgreSQL 15+ negative scale); both are null when `type_mod = -1`.
- `Precision` for `time`, `timestamp` and `timestamptz` is `type_mod` when `type_mod >= 0`.

A domain maps through its base type, one level deep; a domain over a domain is unsupported. `PostgreSqlTypeMapper.Supports(NativeColumnType)` (core default `true`, overridden here) returns false for unmapped native types; R4 marks the column `unsupported`, hides it from projections and reports it in the analyze summary.

| Native type (`Name`) | Snapshot `ScalarType` | GraphQL scalar (SDL) | EDM type (CSDL) | Bind (`NpgsqlDbType` / `DataTypeName`) | Read |
|---|---|---|---|---|---|
| `text`, `varchar`, `bpchar`, `name` | String | String | Edm.String | `Text`, `Varchar`, `Char`, `Name` | `GetFieldValue<string>` |
| `citext` | String | String | Edm.String | `Citext` (keeps case-insensitive comparison) | string |
| `enum:<schema>.<name>` | String | String | Edm.String | `DataTypeName = "<schema>.<name>"` (NP-04) | string |
| `int2` | Int16 | Int | Edm.Int16 | `Smallint` | `short` |
| `int4` | Int32 | Int | Edm.Int32 | `Integer` | `int` |
| `int8` | Int64 | BigInt (custom scalar) | Edm.Int64 | `Bigint` | `long` |
| `numeric(p,s)` with 1 ≤ p ≤ 28 | Decimal | Decimal (string) | Edm.Decimal | `Numeric` | `decimal` |
| `numeric(p>28)` or unconstrained `numeric` | BigDecimal | Decimal (string) | Edm.Decimal | `Unknown` with the validated numeric string (PostgreSQL infers `numeric`, NP-05) | text-format string through `PrepareCommand` |
| `money` | Decimal | Decimal (string) | Edm.Decimal | `Money` | `decimal` |
| `float4` | Single | Float | Edm.Single | `Real` | `float` |
| `float8` | Double | Float | Edm.Double | `Double` | `double` |
| `bool` | Boolean | Boolean | Edm.Boolean | `Boolean` | `bool` |
| `date` | Date | Date | Edm.Date | `Date` with `DateOnly` | `DateOnly` (Npgsql 10 default, NP-03) |
| `time` | Time | String (ISO `HH:mm:ss.fffffff`) | Edm.TimeOfDay | `Time` with `TimeOnly` | `TimeOnly` |
| `timestamp` (without time zone) | DateTime | DateTime (no offset) | Edm.DateTimeOffset (offset `Z`, value not converted) | `Timestamp` with `DateTime` Kind Unspecified | `DateTime` Unspecified |
| `timestamptz` | DateTimeOffset | DateTime | Edm.DateTimeOffset | `TimestampTz` with `value.ToUniversalTime()` (offset 0 required, NP-03) | `GetFieldValue<DateTimeOffset>` (offset 0) |
| `uuid` | Guid | ID | Edm.Guid | `Uuid` | `Guid` |
| `bytea` | Binary | Base64 | Edm.Binary | `Bytea` | `byte[]` |
| `json`, `jsonb` | Json | String | Edm.String | `Json`, `Jsonb` | string |
| `xml` | Xml | String | Edm.String | `Xml` | string |
| Unsupported: `timetz`, `interval`, arrays (`_…`, category `A`), ranges and multiranges, composites, `inet`, `cidr`, `macaddr`, `macaddr8`, `bit`, `varbit`, `tsvector`, `tsquery`, geometric types, `pg_lsn`, `oid` and `reg*` types, `xid`, `"char"`, `hstore` and every other user type | — | — | — | — | — |

`ITypeMapper.ToDbType` returns the `DbType` of the same row (String, Int16, Int32, Int64, Decimal, Single, Double, Boolean, Date, Time, DateTime2, DateTimeOffset, Guid, Binary); `BigDecimal` returns `DbType.String`. `Bind` sets `NpgsqlDbType` or `DataTypeName` when the parameter is an `NpgsqlParameter` and falls back to the core default (`DbType`) for test doubles. A null value is bound as `DBNull.Value` with the same type, so `NULL` is typed.

## Binding rules

| Rule | Detail |
|---|---|
| `timestamp` vs `timestamptz` | `timestamptz` binds the canonical `DateTimeOffset` converted to UTC (`NpgsqlDbType.TimestampTz`); `timestamp` binds the canonical Unspecified `DateTime` (`Timestamp`). The core converter already rejects an offset other than 0 for a `DateTime` column with `type-mismatch` |
| Decimals beyond .NET `decimal` | Filter and write values bind as `NpgsqlDbType.Unknown` strings; PostgreSQL resolves them to `numeric` from the column context, so no `CAST` is rendered. Reads need text-format results: `PostgreSqlTypeMapper.PrepareCommand` (core `ITypeMapper.PrepareCommand`, called by the executor after binding) sets `NpgsqlCommand.UnknownResultTypeList[i] = true` for each `BigDecimal` result column. `ISqlSyntax.ProjectColumn` is not needed |
| Enums | Bind by `DataTypeName = "<schema>.<enum>"`; a `Like` filter on an enum column fails in PostgreSQL (`42883`, no `~~` operator) and returns `database-error` |
| Parameter names | `@p0` in SQL; Npgsql strips the `@` (NP-06) |

## Errors

| Phase | Driver signal | Gateway code |
|---|---|---|
| Connect (`Map`, story 6) | `PostgresException` `28P01`, `28000` | `connect-auth-failed` |
| Connect | `PostgresException` `3D000` | `connect-database-not-found` |
| Connect | `NpgsqlException` with inner `SocketException` | `connect-network-unreachable` |
| Connect | `NpgsqlException` with inner `TimeoutException` | `connect-timeout` |
| Connect | `NpgsqlException` with inner `AuthenticationException`, or message "Exception while performing SSL handshake" | `connect-tls-failed` |
| Connect | any other `DbException` | `connect-driver-error` |
| Execute (`MapExecution`, story 8) | `PostgresException` `42P01`, `42703`, `42804` | `schema-drift` (409) |
| Execute | `PostgresException` `23505` | `unique-violation` (409) |
| Execute | `PostgresException` `23503` | `foreign-key-violation` (409) |
| Execute | `PostgresException` `23502` | `not-null-violation` (400) |
| Execute | `PostgresException` `23514` | `check-violation` (400) |
| Execute | `PostgresException` `57014`; `NpgsqlException` with inner `TimeoutException` | `statement-timeout` (504) |
| Execute | anything else (for example `23P01`, `40001`, `40P01`, `42501`, `42883`, `428C9`, `22P02`, `55P03`) | `null` → core `database-error` (502) with extension `sqlState` |

Each mapped execution error carries a fixed safe message and the extension `sqlState`. Messages are fixed safe texts; no driver message, `Detail`, constraint name, value or SQL text is copied (INV-19). `Include Error Detail=false` is forced at connect time, so PostgreSQL row details stay redacted in the driver too.

## Generated SQL examples

Shared input of [02](../02-query-ir-and-dialects.md#generated-sql-examples) (core fixture, table `sales.orders`, row-value seek, page size 50):

```sql
SELECT "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (@p0, @p1) AND ("total" > @p2 OR "customer_id" IS NULL)) AND ("created_at", "id") > (@p3, @p4) ORDER BY "created_at", "id" LIMIT 51
```

Parameters: `@p0 "open"`, `@p1 "hold"` (`Varchar`), `@p2 "100"` (`Numeric`), `@p3 2026-12-01T00:00:00+00:00` (`TimestampTz`), `@p4 42` (`Bigint`).

Writes:

```sql
INSERT INTO "sales"."orders" ("customer_id", "status", "total", "created_at") VALUES (@p0, @p1, @p2, @p3) RETURNING "id", "customer_id", "status", "total", "created_at", "shipped_at"
UPDATE "sales"."orders" SET "status" = @p0 WHERE "id" = @p1 RETURNING "id", "customer_id", "status", "total", "created_at", "shipped_at"
DELETE FROM "sales"."orders" WHERE "id" = @p0 RETURNING "id", "customer_id", "status", "total", "created_at", "shipped_at"
INSERT INTO "sales"."orders" ("id", "customer_id", "status", "total", "created_at", "shipped_at") VALUES (@p0, @p1, @p2, @p3, @p4, @p5) ON CONFLICT ("id") DO UPDATE SET "customer_id" = EXCLUDED."customer_id", "status" = EXCLUDED."status", "total" = EXCLUDED."total", "created_at" = EXCLUDED."created_at", "shipped_at" = EXCLUDED."shipped_at" RETURNING "id", "customer_id", "status", "total", "created_at", "shipped_at"
```

With a `GENERATED ALWAYS` identity `id` supplied by the caller (Decision P3):

```sql
INSERT INTO "sales"."orders" ("id", "customer_id", "status", "total", "created_at") OVERRIDING SYSTEM VALUE VALUES (@p0, @p1, @p2, @p3, @p4) RETURNING "id", "customer_id", "status", "total", "created_at", "shipped_at"
```

The complete golden sets are in the [Read SQL](../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-read-sql-postgresql.md) and [Write SQL and errors](../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-write-sql-postgresql.md) stories.

## Open questions

All four questions of the skeleton are answered; the evidence is in the [digest](../../../research-data-gateway/digests/dialect-postgresql.md#open-questions).

| Question | Answer |
|---|---|
| Unconstrained `numeric` and `numeric(p>28)` read path | Npgsql 10 has no `string` reader for `numeric`; text-format results through `UnknownResultTypeList`, set in `ITypeMapper.PrepareCommand` |
| `jsonb` filters limited to `isNull` | Yes, by core validator rule V6 |
| Row-value seek only for NOT NULL same-direction keys; fallback golden | Yes; Read SQL goldens R5, R9, R10 |
| Fingerprint collation `"C"` on non-default database collations | Byte order, always available; real-DB claim on an ICU database |

## Open items

| Item | Owner | Effect until resolved |
|---|---|---|
| Upsert on a table whose primary key is `DEFERRABLE` fails (PG-08) | [Write SQL and errors — PostgreSQL](../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-write-sql-postgresql.md) | `database-error` |
| `42883` (undefined function or operator) is not mapped to `schema-drift`: besides a changed column type, it is also the answer to a `Like` filter on an enum column, which is not drift | — | `database-error` |

Resolved 2026-12-14 (P1 consolidation): the core now provides an empty `EscapeClause` with no trailing space (core story 5), `ITypeMapper.PrepareCommand` (core stories 1 and 7), `ITypeMapper.Supports` (core story 1, R4 story 3), `RawTable.Comment`, `RawTable.RowEstimate` and `RawColumn.Comment`, `ServerInfo` in `ISchemaReader`, `SchemaScopeMatcher`, `CatalogFingerprint.Fold` and the `ErrorCodes` constants. `42804` (datatype mismatch: the column type changed under the snapshot) maps to `schema-drift`, following the registry decision that a column type change is drift and analyze is the remedy ([10](../10-minimal-api-catalog.md#error-code-registry)).

Resolved 2026-12-14 (Decision P3): the `GENERATED ALWAYS` identity primary key case (`428C9`) is closed. A supplied value is written with `OVERRIDING SYSTEM VALUE`; an omitted value is generated. `428C9` can no longer come from a generated statement and stays unmapped (`database-error`) if it ever does.

## Testing

Golden tests from QueryIR through the base SQL generator with this dialect pack to the exact PostgreSQL SQL and parameters, with mocked drivers, are the CI gate; protocol → QueryIR is tested once in the core translators ([13](../13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), Decision P1). Goldens live in `gateway/tests/goldens/postgresql/` and run through `PostgreSqlGoldens : GoldenSuite<PostgreSqlDialectPack>` (core story 8); golden `snapshot` paths are relative to `gateway/tests/goldens/`. The golden `server` is PostgreSQL 19.0, with 18.7 and 12.22 variant goldens (Decision P3). Real-DB claims run on PostgreSQL 19 first, then on 18 and 12 when provided (Decision P3). A designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test) checks the claims listed in each story and in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md); every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported ([testing policy](../../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).

### Golden-file layout and test doubles

Moved 2026-12-14 from the four PostgreSQL pack stories (content unchanged). Paths are relative to `gateway/tests/goldens/postgresql/`. `PostgreSqlGoldens : GoldenSuite<PostgreSqlDialectPack>` (`Folder = "postgresql"`) runs every golden of kind `queryir` over the core fixture snapshot (`sales.orders`, default schema `sales`) with a dry run, `GoldenAssert` and `LiteralGuard`.

| Folder or file | Holds | Story |
|---|---|---|
| `analyze/catalog/*.sql` | The catalog SQL texts of `PostgreSqlCatalogSql` (`Relations`, `Columns`, `Keys`, `ForeignKeys`, `Fingerprint`, `Health`) | Analyze (1) |
| `analyze/fixture-rawcatalog.json`, `analyze/native-to-scalar.json`, `analyze/fingerprint.txt` | Fixture `RawCatalog`, native-type map, fingerprint value | Analyze (1) |
| `analyze/fixture.graphql`, `analyze/fixture.csdl.xml` | SDL and CSDL fragments of the fixture snapshot | Analyze (1) |
| `sql-read/*.json` | Read goldens R1–R18 | Read SQL (7) |
| `protocol/*.json` | GraphQL and OData read pairs P1–P7; mutation pairs PW1–PW4 (two files per pair) | Read SQL (7), Write SQL (8) |
| `sql-write/*.json` | Write goldens W1–W14 | Write SQL (8) |
| `fixtures/identity-always-snapshot.json` | The core fixture snapshot with `sales.orders.id` `IdentityAlways = true` (W12–W14) | Write SQL (8) |
| `errors/map-execution.json` | Error-mapper goldens E1–E10 | Write SQL (8) |

Test doubles: the schema reader runs on core story 7 `FakeDbConnection` scripts, one per catalog query; driver failures use the public `PostgresException` and `NpgsqlException` constructors (NP-11); binding and reading use `new NpgsqlParameter()` and `new NpgsqlCommand()` without a connection (NP-09); executor cases use the core story 7 scripted ADO.NET doubles, `FakeTimeProvider` and `FakeLogger`. The SDL and CSDL fragment goldens use the R4 snapshot builder and generators.

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). PostgreSQL is the reference dialect pack of release 1 (Decision Z3), first in every slice: Connect in U3, Analyze in U4, Read SQL in U5–U6, Write SQL and errors in U7 (Decision Z4). The plan-position line was added; the pack design, goldens, version targets (19 first, 12 minimum, Decision P3) and claims are unchanged. Its stories no longer wait on another pack's same part (the former `after` on the SAP SQL Anywhere pack, E10, is dropped by the product owner).
