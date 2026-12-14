# Dialect — MySQL

**Roadmap — not in this plan (Decision Z3, user, 2026-12-14).** Release 1 ships only the PostgreSQL (reference) and Firebird dialect packs. This design is kept for the Product Roadmap item [Further dialect adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters); MySQL is roadmap position 2 (order: SAP SQL Anywhere 1, MySQL 2, MariaDB 3, SQL Server 2012+ 4, SQL Server 2008 / 2008 R2 5; Oracle set aside). It binds no release-1 slice, and its sources, versions and decisions are rechecked before the pack returns to a plan. The `mysql` system store provider moved to the roadmap with this pack (spine AD-16).

**Answer first.** This file is the canonical detail design of the `mysql` dialect: how the gateway connects, analyzes the catalog, maps native types to the normalized snapshot (and from there to GraphQL SDL and OData CSDL), and compiles QueryIR reads and writes into MySQL SQL with parameters only. The dialect-neutral pipeline (QueryIR, validator, translators, base SQL generator, executor) is in [02](../02-query-ir-and-dialects.md) and [13](../13-core-pipeline-and-dialect-packs.md); this dialect supplies only its dialect pack (`IConnectionProvider`, `ISqlSyntax`, `ISchemaReader`, `ITypeMapper`, `IErrorMapper`; Decision P1). Plan slot 4 of Firebird (1) → SAP SQL Anywhere (2) → PostgreSQL (3) → MySQL (4) → MariaDB (5) → SQL Server 2012+ (6) → other Linux-installable engines in the PRD list (7, none today) → SQL Server 2008 / 2008 R2 (8); Oracle (9) ignored for now (Decision O1).

Status: **Refined 2026-12-14.** Every row was confirmed against the MySQL 8.4 reference, the MySQL 8.4 error reference and the MySqlConnector 3.0.0 documentation, source and a reflection probe; the evidence and claim IDs (`MY-n`) are in the [research digest](../../../research-data-gateway/digests/dialect-mysql.md). The [MariaDB pack](mariadb.md) reuses this pack and lists only its differences.

| Item | Value |
|---|---|
| Dialect id | `mysql` |
| Versions | MySQL 9.7 LTS first, then 8.4 LTS and Innovation releases (26.7, 26.10, calendar versions); 8.0.19 minimum (row-alias upsert) (MY-27) |
| Driver | MySqlConnector 3.0.0 (MIT, `net10.0`, published 2026-11-12); MySql.Data rejected (MY-D4) |
| Project | `gateway/src/Beehexa.Rdbms.Dialects.MySql` ([09](../09-structure-fsd-ddd.md)); MariaDB builds on it |
| `SyntaxFor(ServerInfo)` variants | One: `MySqlSyntax` serves every accepted version. 8.0.19 to 26.x do not differ in any syntax the pack emits |
| Connect story | [Connect to MySQL](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-connect-mysql.md) (Decision P1) |
| Delivery epic (dialect pack) | [epic-gw-dialect-mysql](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/epic-gw-dialect-mysql.md) |
| Research digest | [dialect-mysql](../../../research-data-gateway/digests/dialect-mysql.md) |

## Sources added 2026-12-14

- S6 MySqlConnector connection options (<https://mysqlconnector.net/connection-options/>, accessed 2026-12-14): "No Backslash Escapes, NoBackslashEscapes", default `false`: "If `true`, backslashes are not escaped in string parameters. Set this to `true` if the server's SQL mode includes `NO_BACKSLASH_ESCAPES`." MySqlConnector source (`src/MySqlConnector/Core/ConnectionSettings.cs` and `MySqlParameter.cs`, branch `master`, read 2026-12-14): the escaping reads only `ConnectionSettings.NoBackslashEscapes`, built from the connection string; the server status flag `ServerStatus.NoBackslashEscapes` (0x200) is declared but does not change the escaping, so the driver does not detect the mode.
- S7 MySQL 8.4 Reference Manual, "Using AUTO_INCREMENT" (<https://dev.mysql.com/doc/refman/8.4/en/example-auto-increment.html>, accessed 2026-12-14): "No value was specified for the AUTO_INCREMENT column, so MySQL assigned sequence numbers automatically. You can also explicitly assign 0 to the column to generate sequence numbers, unless the NO_AUTO_VALUE_ON_ZERO SQL mode is enabled." "If the column is declared NOT NULL, it is also possible to assign NULL to the column to generate sequence numbers." "When you insert any other value into an AUTO_INCREMENT column, the column is set to that value and the sequence is reset so that the next automatically generated value follows sequentially from the largest column value." `LAST_INSERT_ID()` is connection-specific.
- S8 MySQL 8.4 Reference Manual, "Flow Control Functions" (<https://dev.mysql.com/doc/refman/8.4/en/flow-control-functions.html>): `IF(expr1, expr2, expr3)` returns `expr2` when `expr1` is TRUE (`expr1 <> 0` and not NULL), otherwise `expr3`; and "Information Functions" (<https://dev.mysql.com/doc/refman/8.4/en/information-functions.html>): `LAST_INSERT_ID()` returns the first value automatically generated for an `AUTO_INCREMENT` column by the most recent `INSERT` on the connection and is unchanged by an insert that supplies an explicit non-zero value. Cited for Decision P5 item 2 (`SuppliedKeyQuery`); the Write SQL story confirms the wording, and RDB-MY-5 checks it on a real server.

## Pack members

| Contract (core story 1) | MySQL class | Story |
|---|---|---|
| `IDialectPack` | `MySqlDialectPack` (`Id = mysql`, `Parts` grows story by story) | all |
| `IConnectionProvider` | `MySqlConnectionProvider` (`Factory = MySqlConnectorFactory.Instance`) | Connect |
| `IErrorMapper` | `MySqlErrorMapper` (`Map` connect phase; `MapExecution` data plane) | Connect, Write SQL and errors |
| `ISchemaReader` | `MySqlSchemaReader` | Analyze |
| `ITypeMapper` | `MySqlTypeMapper` (`ToScalar`, `ToDbType`, `Read` override) | Analyze, Read SQL |
| `ISqlSyntax` | `MySqlSyntax` (read members, then write members) | Read SQL, Write SQL and errors |

## Connect — parse, forced settings and detection

| Step | Rule | Evidence |
|---|---|---|
| Parse | Split the raw string with the generic `DbConnectionStringBuilder` (failure → `connection-string-invalid`), check every key against the allowlist (others → `connection-string-key-not-allowed`, key names only), then build `MySqlConnectionStringBuilder`. The typed builder alone would reject an unknown key such as `Logging` as a parse error | MY-31 |
| Allowlist (synonyms accepted) | `Server`, `Port`, `Database`, `User ID`, `Password`, `SslMode`, `TlsVersion`, `TlsCipherSuites`, `AllowPublicKeyRetrieval`, `Pooling`, `Minimum Pool Size`, `Maximum Pool Size`, `Connection Lifetime`, `Connection Idle Timeout`, `Keepalive`, `Use Compression`, `Load Balance`, `DNS Check Interval`, `Default Command Timeout`, `Cancellation Timeout`, plus the forced keys below (accepted, then overwritten; `No Backslash Escapes` is one of them). Everything else is refused, including local-file and host-access keys (`Pipe Name`, `Connection Protocol`, `Certificate File`, `SslCa`, `SslCert`, `SslKey`, `Server RSA Public Key File`) and keys that change type reading (`Old Guids`, `Character Set`) | MY-31; [01 parsing](../01-connections.md#parsing-and-redaction-per-driver) |
| Forced settings | `AllowUserVariables=false`, `AllowLoadLocalInfile=false`, `ConnectionTimeout=10`, `ApplicationName=beehexa.rdbms.gateway`, `GuidFormat=None`, `TreatTinyAsBoolean=true`, `UseAffectedRows=false`, `ConnectionReset=true`, `AllowZeroDateTime=false`, `ConvertZeroDateTime=false`, `DateTimeKind=Unspecified`; `NoBackslashEscapes` = the detected `sql_mode` (see the `sql_mode` check) | MY-28, MY-31, S6 |
| Why `GuidFormat=None` | The driver default reads every `CHAR(36)` column as `Guid` and fails on non-GUID text; the snapshot maps `char(36)` to String | MY-D3 |
| Redaction | `Password` (synonym `pwd`) → `***` | 01 |
| Detection | `SELECT VERSION(), @@SESSION.sql_mode`. A `MariaDB` marker (ordinal, case-insensitive) → `server-dialect-mismatch`. The version is the leading `\d+\.\d+\.\d+`; unparsable or below 8.0.19 → `server-version-unsupported` | MY-15, MY-27 |
| `sql_mode` check | Decision M4: the pack owns the MySqlConnector option `No Backslash Escapes`. It must be `true` exactly when the session `sql_mode` contains `NO_BACKSLASH_ESCAPES`, because MySqlConnector escapes string parameters on the client from that option alone and does not detect the mode (S6); a mismatch stores a backslash doubled or turns `\n` into a newline. `DetectAsync` reads `@@SESSION.sql_mode`, and `IConnectionProvider.Complete(parsed, c, server)` returns the canonical string re-rendered through `MySqlConnectionStringBuilder` with `NoBackslashEscapes` set to the detected value, which R3 stores and pools. The user never sets the key. `ANSI_QUOTES` needs nothing (backticks and single-quoted literals work in every mode) | MY-2, MY-4, MY-30, S6 |

`Capabilities` returned by `DetectAsync` (core story 1 record; JSON camelCase in `connections.capabilities`):

| Field | Value | Evidence |
|---|---|---|
| `LimitStyle` | `Limit` | MY-5 |
| `SeekStyle` | `OrExpanded` | MY-8 |
| `SupportsReturning`, `ReturningRows`, `ReturningOn` | `false`, `None`, `[]` | MY-13 |
| `SupportsOutputClause`, `SupportsMerge`, `SupportsOffsetFetch`, `SupportsSequences` | `false` | select.html |
| `SupportsNullsOrdering`, `NullsSortLow` | `false`, `true` | MY-6, MY-7 |
| `IdentityOverride` | `None`: an explicit `AUTO_INCREMENT` value is written as given (Decision P3, S7) | S7 |
| `MaxLikePatternBytes` | `null` (no documented limit) | — |
| `IdentifierQuote`, `ParameterPrefix` | two backticks (open and close character, as `"[]"` for SQL Server), `"@"` | MY-1 |
| `MaxParameters` | 65,535 (`ER_PS_MANY_PARAM`; the client-side interpolation of MySqlConnector has no lower limit) | MY-26 |
| `ServerGeneration`, `ServerNotice` | `null`, `null` | — |
| `DisallowedFunctions`, `BindByName` | `[]`, `null` | — |
| `UpsertMatchesAnyUniqueKey` | `true` | MY-11 |

## Analyze — catalog queries

`MySqlSchemaReader.ReadAsync(c, server, scope, ct)` runs four static statements in order on the open connection, each with `CommandTimeout = 30` (advisory: MySqlConnector also honours the executor's token) and the single parameter `@schema` bound to `DbConnection.Database` (the connection's database is the only schema analyzed; every table gets `IsDefaultSchema = true`, so entity names are unqualified while the SQL qualifies `` `schema`.`table` ``). `SchemaScope` is applied in code after reading with the core `SchemaScopeMatcher.Includes(scope, schema, table, kind)`, which also drops views when `IncludeViews` is false. `server` is not read: the catalog SQL is the same on every accepted version. The golden text of each statement is in `gateway/tests/Beehexa.Rdbms.Dialects.MySql.Tests/Goldens/catalog/`.

| Item | Statement (golden file) |
|---|---|
| Tables, views, row estimate, table comment, transactional storage | `tables.sql`: ``SELECT t.TABLE_SCHEMA, t.TABLE_NAME, t.TABLE_TYPE, t.TABLE_ROWS, t.TABLE_COMMENT, e.TRANSACTIONS FROM information_schema.TABLES t LEFT JOIN information_schema.ENGINES e ON e.ENGINE = t.ENGINE WHERE t.TABLE_SCHEMA = @schema AND t.TABLE_TYPE IN ('BASE TABLE', 'VIEW') ORDER BY t.TABLE_NAME`` |
| Columns, types, nullability, identity, computed, comments | `columns.sql`: ``SELECT c.TABLE_NAME, c.COLUMN_NAME, c.ORDINAL_POSITION, c.DATA_TYPE, c.COLUMN_TYPE, c.CHARACTER_MAXIMUM_LENGTH, c.NUMERIC_PRECISION, c.NUMERIC_SCALE, c.DATETIME_PRECISION, c.IS_NULLABLE, c.EXTRA, c.GENERATION_EXPRESSION, c.COLUMN_COMMENT FROM information_schema.COLUMNS c WHERE c.TABLE_SCHEMA = @schema ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION`` |
| PK and unique keys | `unique-keys.sql`: ``SELECT s.TABLE_NAME, s.INDEX_NAME, s.SEQ_IN_INDEX, s.COLUMN_NAME FROM information_schema.STATISTICS s WHERE s.TABLE_SCHEMA = @schema AND s.NON_UNIQUE = 0 ORDER BY s.TABLE_NAME, s.INDEX_NAME, s.SEQ_IN_INDEX`` |
| FK | `foreign-keys.sql`: ``SELECT k.TABLE_NAME, k.CONSTRAINT_NAME, k.ORDINAL_POSITION, k.COLUMN_NAME, k.REFERENCED_TABLE_SCHEMA, k.REFERENCED_TABLE_NAME, k.REFERENCED_COLUMN_NAME FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA = @schema AND k.REFERENCED_TABLE_NAME IS NOT NULL ORDER BY k.TABLE_NAME, k.CONSTRAINT_NAME, k.ORDINAL_POSITION`` |

Row rules, applied in code:

| Rule | Detail | Evidence |
|---|---|---|
| Kind | `BASE TABLE` → `Table`; `VIEW` → `View`; `SYSTEM VIEW` never appears for a user schema | MY-17 |
| Identity | `EXTRA` contains `auto_increment` (ordinal, case-insensitive); `IdentityAlways` is always false (MySQL has no `GENERATED ALWAYS` identity) | MY-18, S7 |
| Computed | `EXTRA` contains `VIRTUAL GENERATED` or `STORED GENERATED`; `DEFAULT_GENERATED` is not computed | MY-18 |
| Primary key | Index `PRIMARY` in `SEQ_IN_INDEX` order | MY-19 |
| Unique keys | Every other `NON_UNIQUE = 0` index. An index with a functional key part (`COLUMN_NAME` NULL) is reported with an empty column list: it still makes `ON DUPLICATE KEY UPDATE` ambiguous, but it can never be a keyset tie-breaker. A prefix unique index is reported with its full columns (a unique prefix implies unique values) | MY-11, MY-19 |
| Native type | `NativeColumnType(Name, Length, Precision, Scale, Display)`: `Name` = `DATA_TYPE` in lower case, plus ` unsigned` when `COLUMN_TYPE` contains `unsigned`, except a signed `COLUMN_TYPE` of exactly `tinyint(1)` → `Name = "tinyint(1)"`; `Length` = `CHARACTER_MAXIMUM_LENGTH` (null above `int.MaxValue`, e.g. `longtext`), or the bit count for `bit`; `Precision` = `NUMERIC_PRECISION` for `decimal`, `DATETIME_PRECISION` for temporal types; `Scale` = `NUMERIC_SCALE` for `decimal`; `Display` = `COLUMN_TYPE` | MY-18, MY-23 |
| Transactional writes (Decision Y18) | `RawTable.TransactionalWrites` = `e.TRANSACTIONS = 'YES'` for a table (InnoDB, NDB); false for `NO` or NULL (MyISAM, MEMORY, ARCHIVE, CSV, MERGE, BLACKHOLE, FEDERATED, or an engine not loaded); views keep the default true (they are read-only anyway). `ENGINES.TRANSACTIONS` is "Whether the storage engine supports transactions" (MySQL 8.4 §28.3.13), and §15.3.1 says "Changes to transaction-safe tables are rolled back, but not changes to nontransaction-safe tables", so validator V3 refuses writes to such a table | MySQL 8.4 §15.3.1, §28.3.13, §28.3.38 |
| Comments and row estimate | `TABLE_COMMENT` (empty or `VIEW` → null) → `RawTable.Comment`; `COLUMN_COMMENT` (empty → null) → `RawColumn.Comment`; `TABLE_ROWS` (estimate; null for a view) → `RawTable.RowEstimate` | MY-17, MY-21 |
| LOB | `NativeColumnType.IsLob` is true for `tinytext`, `text`, `mediumtext`, `longtext`, `tinyblob`, `blob`, `mediumblob`, `longblob` and `json`, so an order or cursor on them returns `cursor-column-type` | core story 1 |
| Privileges | `information_schema` hides objects the user cannot access (MY-16), so a partial snapshot is not an error. A `MySqlException` 1044, 1142, 1143 or 1227 during the catalog read throws `GatewayException(introspection-permission-denied)` | MY-16, MY-26 |

| Check | Query (golden file) |
|---|---|
| Health check (after open) | `health.sql`: `SELECT 1`, the core `ISchemaReader.HealthCheckSql` default (not overridden) |
| Drift fingerprint rows | `fingerprint.sql`: ``SELECT f.table_name, f.table_type, f.row_hash FROM (SELECT c.TABLE_NAME AS table_name, (SELECT t.TABLE_TYPE FROM information_schema.TABLES t WHERE t.TABLE_SCHEMA = c.TABLE_SCHEMA AND t.TABLE_NAME = c.TABLE_NAME) AS table_type, 0 AS part, '' AS key_name, c.ORDINAL_POSITION AS pos, SHA2(CONCAT_WS('\|', c.COLUMN_NAME, c.COLUMN_TYPE, c.IS_NULLABLE, c.EXTRA), 256) AS row_hash FROM information_schema.COLUMNS c WHERE c.TABLE_SCHEMA = @schema UNION ALL SELECT s.TABLE_NAME, 'BASE TABLE', 1, s.INDEX_NAME, s.SEQ_IN_INDEX, SHA2(CONCAT_WS('\|', s.INDEX_NAME, COALESCE(s.COLUMN_NAME, '')), 256) FROM information_schema.STATISTICS s WHERE s.TABLE_SCHEMA = @schema AND s.NON_UNIQUE = 0) f ORDER BY CAST(f.table_name AS BINARY), f.part, CAST(f.key_name AS BINARY), f.pos`` — one hash per column row and per unique-key column row, byte-ordered without `COLLATE utf8mb4_bin` (error 1253 on utf8mb3 metadata, MY-22). Unique keys are included because a new unique index changes upsert safety. `FingerprintAsync` drops rows for which `SchemaScopeMatcher.Includes(scope, database, table_name, kind)` is false (`kind` from `table_type` through the reader's `KindOf`: `VIEW` → `View`, `BASE TABLE` → `Table`, any other type → row dropped; index rows carry `BASE TABLE`) and returns `CatalogFingerprint.Fold` of the lines `table_name + "\|" + row_hash` in query order ([12](../12-background-jobs.md#cheap-queries-per-dialect)) |

## Type map — native type → snapshot type → GraphQL → EDM

`MySqlTypeMapper.ToScalar` keys on `NativeColumnType.Name` (and `Precision` for `decimal`, `Length` for `bit`). GraphQL and EDM come from the `ScalarType` through the neutral table in [02](../02-query-ir-and-dialects.md#type-map-normalized-snapshot-types). Unmapped native types → `ITypeMapper.Supports` (core member) returns false → column `unsupported`, hidden from projections, reported by analyze; the core never calls `ToScalar` for them.

| Native `Name` | Snapshot `ScalarType` | GraphQL scalar (SDL) | EDM type (CSDL) | `ToDbType` | `Read` (driver value → canonical CLR) |
|---|---|---|---|---|---|
| `tinyint(1)` | Boolean | Boolean | Edm.Boolean | Boolean | `bool` as is (`TreatTinyAsBoolean=true`) |
| `tinyint`, `tinyint unsigned`, `smallint`, `year` | Int16 | Int | Edm.Int16 | Int16 | `sbyte`/`byte`/`short`/`int` → `short` |
| `smallint unsigned`, `mediumint`, `mediumint unsigned`, `int` | Int32 | Int | Edm.Int32 | Int32 | `ushort`/`int` → `int` |
| `int unsigned`, `bigint` | Int64 | BigInt (custom scalar) | Edm.Int64 | Int64 | `uint`/`long` → `long` |
| `bigint unsigned` | Decimal | Decimal (string) | Edm.Decimal | Decimal | `ulong` → `decimal` |
| `decimal` with precision ≤ 28 | Decimal | Decimal (string) | Edm.Decimal | Decimal | `decimal` |
| `decimal` with precision 29–65 | BigDecimal | Decimal (string) | Edm.Decimal | String | `GetMySqlDecimal(i).ToString()` (MY-34) |
| `float` | Single | Float | Edm.Single | Single | `float` |
| `double` | Double | Float | Edm.Double | Double | `double` |
| `bit` with `Length` 1 | Boolean | Boolean | Edm.Boolean | Boolean | `ulong` → `value != 0` |
| `bit` with `Length` 2–63 | Int64 | BigInt | Edm.Int64 | Int64 | `ulong` → `long` |
| `date` | Date | Date | Edm.Date | Date | `GetDateOnly` |
| `time` | String | String | Edm.String | String | `TimeSpan` → invariant `[-]HH:mm:ss[.ffffff]` (hours may exceed 23, MY-24) |
| `datetime` | DateTime | DateTime (no offset) | Edm.DateTimeOffset (offset `Z`, value not converted) | DateTime | `DateTime` (Kind Unspecified) |
| `timestamp` | DateTime | DateTime (no offset) | Edm.DateTimeOffset (offset `Z`, value not converted) | DateTime | session-zone clock time, not converted (MY-25) |
| `char`, `varchar`, `tinytext`, `text`, `mediumtext`, `longtext`, `enum`, `set` | String | String | Edm.String | String | `string` (`char(36)` stays a string: `GuidFormat=None`) |
| `binary`, `varbinary`, `tinyblob`, `blob`, `mediumblob`, `longblob` | Binary | Base64 | Edm.Binary | Binary | `byte[]` |
| `json` | Json | String | Edm.String | String | `string` |
| `bit` with `Length` 64, `geometry`, `point`, `linestring`, `polygon`, `multipoint`, `multilinestring`, `multipolygon`, `geomcollection`, `geometrycollection`, `vector`, anything else | — unsupported | — | — | — | — |

Binding: `ITypeMapper.Bind` keeps the core default (sets the `DbType` property, never the `MySqlParameter(string, object)` constructor, MY-33); `Native.Display` is kept for logs only. A `DateTime` value binds unchanged (`DateTimeKind=Unspecified`).

## Syntax per area

| Area | MySQL | Evidence |
|---|---|---|
| Quote | `` `x` ``; an embedded `` ` `` is doubled; an empty name or a name with U+0000 throws `ArgumentException` (pack bug: names come from the snapshot) | MY-1 |
| Param | `@p0` (`ParameterStyle.Named`; `AllowUserVariables=false` makes an unknown `@name` a driver error) | MY-31 |
| Seek predicate | OR-expanded + leading bound (base generator; `SeekStyle.OrExpanded`) | MY-8 |
| Limit | `LIMIT n`, `LimitPlacement.End`; `n` is `FetchRows` | MY-5 |
| NULL order | lowest; `NullsOrdering` returns `null`, so the base generator emits `CASE WHEN col IS NULL THEN 1 ELSE 0 END[ DESC], col[ DESC]` | MY-6, MY-7 |
| LIKE escape | `LikeEscape('\|', "ESCAPE '\|'", "\|%_")`; a backslash in the user text is an ordinary character. The core `LiteralGuard` accepts this declared `EscapeClause` | MY-9 |
| StartsWith, count, projection | core defaults: `LIKE @p ESCAPE '\|'`, `COUNT(*)`, the quoted name | — |
| Returning | none → `ReselectByKey` (key capture, read-before and read-back statements from the base generator) | MY-13 |
| Never emitted | `OFFSET`, `VALUES()` in upserts (deprecated), `INSERT IGNORE`, `REPLACE` | MY-10 |
| Offset | never | 02 |
| Upsert | ``INSERT INTO t (cols) VALUES (vals) AS `new` ON DUPLICATE KEY UPDATE `c` = `new`.`c`, …``; when the table itself is named `new` (case-insensitive) the alias is `` `new_` ``; a row holding only the PK updates the first key column to itself; refused before generation with `upsert-ambiguous-key` when another unique key exists | MY-10, MY-11 |
| Returned row after upsert | re-select by PK; for a single-column `AUTO_INCREMENT` PK, `CaptureKeys` = `SELECT IF(@p0, @p0, LAST_INSERT_ID())` bound to the supplied key, then a `KeyBound` read-back, so a supplied `0` returns the generated key (Decision P5 item 2) | MY-13, S7, S8 |
| Insert with returned rows and a generated key (key omitted) | one `INSERT` per row, each followed by `CaptureKeys` = `SELECT LAST_INSERT_ID()`; one `KeyBound` read-back per captured id | MY-14, S7 |
| Insert with a supplied `AUTO_INCREMENT` key | written as given, no clause (`IdentityOverride = None`, Decision P3). With returned rows: one `INSERT` per row, each followed by `CaptureKeys` = `SELECT IF(@p0, @p0, LAST_INSERT_ID())` bound to that row's supplied key, then one `KeyBound` read-back; a supplied `0` follows the server's native behaviour (a new key unless `sql_mode` has `NO_AUTO_VALUE_ON_ZERO`) and the generated key is returned (Decision P4 item 3; `SuppliedKeyQuery` by Decision P5 item 2; `NO_AUTO_VALUE_ON_ZERO` is Real-DB claim RDB-MY-7). Without returned rows: one multi-row `INSERT` | S7, S8 |
| Insert otherwise | one multi-row `INSERT … VALUES (…), (…)` | — |
| Schema-drift errors → 409 `schema-drift` | 1146 (table does not exist) / 1054 (unknown column) | MY-26 |

## Write forms and returned rows

`MySqlSyntax` write members return these `WriteForm`s; the base generator adds the `ReselectByKey` statements ([core story 6](../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md)).

| Shape | Condition | Statements | `ReturnStrategy` | `GeneratedKeyQuery` / `SuppliedKeyQuery` |
|---|---|---|---|---|
| Insert | `Returning` empty | one multi-row `INSERT INTO t (cols) VALUES (…), (…)` | `None` | null |
| Insert | `Returning` set, `KeyIsGenerated` | one `INSERT … VALUES (…)` per row | `ReselectByKey` | `SELECT LAST_INSERT_ID()` |
| Insert | `Returning` set, single-column identity key supplied | one `INSERT … VALUES (…)` per row | `ReselectByKey` | `SuppliedKeyQuery` = `SELECT IF(@p0, @p0, LAST_INSERT_ID())` |
| Insert | `Returning` set, other supplied key (composite or not identity) | one multi-row `INSERT` | `ReselectByKey` | null |
| Update | — | `UPDATE t SET c = p, … WHERE where` | `ReselectByKey` when `Returning` is set, else `None` | null |
| Delete | — | `DELETE FROM t WHERE where` | `ReselectByKey` when `Returning` is set, else `None` | null |
| Upsert | — | the upsert form above | `ReselectByKey` when `Returning` is set, else `None` | `SuppliedKeyQuery` = `SELECT IF(@p0, @p0, LAST_INSERT_ID())` when the PK is one identity column, else null |

Affected rows: an `UPDATE` counts matched rows (`UseAffectedRows=false`, MY-28); an upsert counts 1 for an insert and 2 for an update, and 0 when the row is unchanged (MY-12). The core executor normalizes the upsert count to 1 per row (P1 consolidation).

## Error map

`MySqlErrorMapper` maps only `MySqlException`; any other `DbException` gives `connect-driver-error` (connect phase) or `null` (data plane → `database-error`). `MapOther` keeps the core default (null): MySqlConnector raises only `MySqlException`, a `DbException`. `SqlStateOf` keeps the core default (`MySqlException.SqlState`). The core executor classifies a statement-phase `OperationCanceledException` (budget token cancelled, request token not) as `statement-timeout` before the mapper runs. Golden file `Goldens/errors.json`.

| Phase | Signal | Code | Evidence |
|---|---|---|---|
| Connect (`Map`) | `Number` 1045 | `connect-auth-failed` | MY-26 |
| Connect | 1044, 1049 | `connect-database-not-found` | MY-26 |
| Connect | 1042 with message `Connect Timeout expired.` (prefix) | `connect-timeout` | MY-29 |
| Connect | 1042 with an inner `AuthenticationException`, or message `Server does not support SSL` | `connect-tls-failed` | MY-29 |
| Connect | 1042 otherwise (inner `SocketException`, unresolved host) | `connect-network-unreachable` | MY-29 |
| Connect | any other number | `connect-driver-error` (number kept, message sanitized) | 01 |
| Data plane (`MapExecution`) | 1062, 1586, 1022 | `unique-violation` | MY-26 |
| Data plane | 1451, 1452, 1216, 1217 | `foreign-key-violation` | MY-26 |
| Data plane | 1048, 1364 | `not-null-violation` | MY-26 |
| Data plane | 3819 | `check-violation` | MY-26 |
| Data plane | 1146, 1054 | `schema-drift` | MY-26 |
| Data plane | 3024; `ErrorCode = CommandTimeoutExpired` (−1) | `statement-timeout` | MY-26, MY-32 |
| Data plane | anything else (1205, 1213, 1317, 1406, 4025 …) | `null` → `database-error` with `sqlState` | core story 7 |

## Generated SQL examples

The shared `orders` input of [02](../02-query-ir-and-dialects.md#generated-sql-examples) over the MySQL fixture (`sales.orders`: `created_at datetime(6)` NOT NULL, `id bigint` PK), after `(2026-12-01T00:00:00, 42)`, page size 50:

```sql
SELECT `id`, `status`, `total`, `created_at` FROM `sales`.`orders` WHERE (`status` IN (@p0, @p1) AND (`total` > @p2 OR `customer_id` IS NULL)) AND `created_at` >= @p3 AND (`created_at` > @p4 OR (`created_at` = @p5 AND `id` > @p6)) ORDER BY `created_at`, `id` LIMIT 51
```

Nullable DESC cursor column (`customer_id DESC, id ASC`, after `(7, 41)`, page size 10):

```sql
SELECT `id`, `customer_id` FROM `sales`.`orders` WHERE `customer_id` <= @p0 AND (`customer_id` < @p1 OR (`customer_id` = @p2 AND `id` > @p3)) ORDER BY CASE WHEN `customer_id` IS NULL THEN 1 ELSE 0 END DESC, `customer_id` DESC, `id` LIMIT 11
```

Upsert of one `orders` row (re-selected afterwards by `id`):

```sql
INSERT INTO `sales`.`orders` (`id`, `customer_id`, `status`, `total`, `created_at`, `shipped_at`) VALUES (@p0, @p1, @p2, @p3, @p4, @p5) AS `new` ON DUPLICATE KEY UPDATE `customer_id` = `new`.`customer_id`, `status` = `new`.`status`, `total` = `new`.`total`, `created_at` = `new`.`created_at`, `shipped_at` = `new`.`shipped_at`
```

The full golden set is owned by the [Read SQL](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-read-sql-mysql.md) and [Write SQL and errors](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md) stories.

## Open questions

All questions of the skeleton are answered in the [digest](../../../research-data-gateway/digests/dialect-mysql.md#answers-to-the-open-questions). The changes this pack requested outside itself are all resolved; the connect seam of M4 is the core `IConnectionProvider.Complete` (row below), and the Save step stores the completed string (Decision Y9).

| Request | Status |
|---|---|
| `LiteralGuard` exception for the pack's `ESCAPE '\|'` | Resolved 2026-12-14 (P1 consolidation): the core `LiteralGuard` accepts the declared `LikeEscape.EscapeClause` |
| `ITypeMapper.Supports` with default `true` | Resolved 2026-12-14 (P1 consolidation): `ITypeMapper.Supports` |
| Comments and row estimate in the raw catalog | Resolved 2026-12-14 (P1 consolidation): `RawTable.Comment`, `RawTable.RowEstimate`, `RawColumn.Comment` |
| `sql_mode` disagreeing with `NoBackslashEscapes` | Decision M4 (2026-12-14): the pack sets the option itself from the detected mode (S6). It needs one connect seam outside the pack: `IConnectionProvider.Complete(ParsedConnectionString parsed, DbConnection c, ServerInfo server)`, default `parsed`, called by R3 after `DetectAsync` on the same open connection and before the string is encrypted, stored and pooled; the MySQL provider uses the `sql_mode` that `DetectAsync` read on `c`. Resolved 2026-12-14 (P1 consolidation): the core contract now has `Complete` ([core story 1](../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md)), so no `server-sql-mode-unsupported` code is added; R3 story 1 calls it after `DetectAsync` (done 2026-12-14). A server whose mode changes after the connection is saved is re-detected on the next connect test and stored when the connection is saved again (Decision Y9) |
| Upsert affected rows reported as 2 or 0 | Resolved 2026-12-14 (P1 consolidation): the core executor reports 1 per upserted row |
| Health-check member | Resolved 2026-12-14 (P1 consolidation): `ISchemaReader.HealthCheckSql`, default `SELECT 1`, not overridden |
| Shared fold and scope matcher | Resolved 2026-12-14 (P1 consolidation): `CatalogFingerprint.Fold`, `SchemaScopeMatcher` with `IncludeViews` |
| `GoldenCase.snapshot` base folder | Resolved 2026-12-14 (P1 consolidation): snapshot paths are relative to `gateway/tests/goldens/`, so `fixtures/mysql-sales-snapshot.json` stays |
| `GoldenSuite.Folder` sub-paths | Resolved 2026-12-14 (P1 consolidation): `Folder` may be a sub-path, so MariaDB runs `mysql/sql-read` and `mysql/protocol-read` |
| `KeysetOrderResolver` and a unique key with no columns | Resolved 2026-12-14 (P1 consolidation): the resolver skips it |

## Testing

Golden tests from QueryIR through the base SQL generator with this dialect pack to the exact MySQL SQL and parameters, with mocked drivers, are the CI gate; protocol → QueryIR is tested once in the core translators ([13](../13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), Decision P1). Pipeline goldens live in `gateway/tests/goldens/mysql/` and run through `MySqlGoldens : GoldenSuite<MySqlDialectPack>`; they include a supplied-zero case (finding 9): a two-row insert with returned rows on `sales.orders` that supplies `id = 0` in both rows, and an upsert that supplies `id = 0`, each expecting one `CaptureKeys` statement `SELECT IF(@p0, @p0, LAST_INSERT_ID())` per row, bound to that row's supplied `0`, before its `KeyBound` read-back; catalog SQL, type-map and error-map goldens live in `gateway/tests/Beehexa.Rdbms.Dialects.MySql.Tests/Goldens/`. The pipeline goldens run over `gateway/tests/goldens/fixtures/mysql-sales-snapshot.json`: the core fixture tables of `sales` with MySQL natives (`id bigint` identity, `customer_id bigint` null, `status varchar(20)`, `total decimal(12,2)`, `created_at datetime(6)` → DateTime, `shipped_at datetime(6)` null, `internal_note text` hidden), plus `sales.new` (a table named like the upsert alias) and `sales.tags` (PK and a functional unique index). A designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test) checks the claims RDB-MY-1 … RDB-MY-4 of the [digest](../../../research-data-gateway/digests/dialect-mysql.md#real-database-claims), plus RDB-MY-5 (an insert without the `AUTO_INCREMENT` key returns the generated key through `LAST_INSERT_ID()`; an insert with a supplied key stores it, returns it and a later generated key is larger; an insert or upsert supplying `0` stores a generated key under the default `sql_mode` and returns that key through `SELECT IF(@p0, @p0, LAST_INSERT_ID())`, S7, S8, Decision P5 item 2), RDB-MY-7 (below) and RDB-MY-6 (on a server whose `sql_mode` has `NO_BACKSLASH_ESCAPES`, a value `a\b` written and read back through the pack is unchanged, S6), which feed the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md); every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported ([testing policy](../../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).

**Real-DB claim RDB-MY-7 (`NO_AUTO_VALUE_ON_ZERO`, finding 9).** On a server whose `sql_mode` has `NO_AUTO_VALUE_ON_ZERO`, an insert or upsert that supplies `0` stores `0` (S7). `LAST_INSERT_ID()` is not changed by that row, so `SELECT IF(@p0, @p0, LAST_INSERT_ID())` returns the key generated earlier in the session (for example, by a previous row of the same request), and the read-back returns the wrong row. The designated test checks this with a two-row insert and an upsert that supply `0`. If the test confirms it, the pack changes `SuppliedKeyQuery` to `SELECT IF(@p0 IS NOT NULL AND (@p0 <> 0 OR FIND_IN_SET('NO_AUTO_VALUE_ON_ZERO', @@SESSION.sql_mode) > 0), @p0, LAST_INSERT_ID())` and updates the supplied-zero golden. The claim joins the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) through the MySQL Write SQL and errors story; it never blocks a story.

**Cleanup evidence (HARD RULE).** Every designated MySQL or MariaDB run reports the claims-list query Q-MY-TAB: `SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw|_rdb|_<runId>|_%' ESCAPE '|'` returning 0. The `|` escape works with and without `NO_BACKSLASH_ESCAPES`, while a backslash pattern does not escape under that mode. A `NO_BACKSLASH_ESCAPES` case runs only on a server whose mode DevOps configured; the test never changes `sql_mode`.

## Pack contracts and test layout (moved from the stories, 2026-12-14)

Moved verbatim from the four MySQL stories when they were reduced to verification contracts (Refined Story standard). The stories keep their acceptance tables; the [MariaDB design](mariadb.md#pack-contracts-and-test-layout-moved-from-the-stories-2026-12-14) derives from these members.

### Connect contract

```csharp
// gateway/src/Beehexa.Rdbms.Dialects.MySql
public class MySqlDialectPack : IDialectPack {                  // Id = DialectId.MySql; Parts grows: Connect (this story) | Analyze | Read | Write
    public virtual ISqlSyntax SyntaxFor(ServerInfo server);       // one variant: MySqlSyntax (story 7)
}
public class MySqlConnectionProvider : IConnectionProvider {
    public DbProviderFactory Factory => MySqlConnectorFactory.Instance;
    public static readonly IReadOnlySet<string> AllowedKeys;        // canonical MySqlConnector key names
    public virtual ParsedConnectionString Parse(string raw);       // throws GatewayException(connection-string-invalid | connection-string-key-not-allowed)
    public virtual Task<ServerInfo> DetectAsync(DbConnection c, CancellationToken ct);  // keeps the sql_mode it read per connection (ConditionalWeakTable)
    public virtual ParsedConnectionString Complete(ParsedConnectionString parsed, DbConnection c, ServerInfo server); // core seam (P1 consolidation): NoBackslashEscapes = detected mode
    public void ClearPool(DbConnection c);                         // core member: MySqlConnection.ClearPool
    protected virtual void CheckIdentity(string version);          // MySQL: no "MariaDB" marker
    protected virtual Version MinimumVersion => new(8, 0, 19);
    protected virtual Capabilities CapabilitiesFor(Version v);
    public const string DetectSql = "SELECT VERSION(), @@SESSION.sql_mode";
}
public class MySqlErrorMapper : IErrorMapper {
    public GatewayError Map(DbException e);                         // connect phase (this story)
    public virtual GatewayError? MapExecution(DbException e);      // data plane (story 8)
}
```

The 12 forced settings of `Parse` are the 11 of [Forced settings](#connect--parse-forced-settings-and-detection) plus `No Backslash Escapes=False` until `Complete` sets it from the detected mode. `UseAffectedRows=false` keeps found-rows counting, which the R6 OData key writes rely on for `key-not-found`; MariaDB inherits it unchanged.

### Analyze contract

```csharp
// gateway/src/Beehexa.Rdbms.Dialects.MySql
public static class MySqlCatalogSql {                                   // golden-tested text
    public const string Tables, Columns, UniqueKeys, ForeignKeys, Fingerprint, Health;
}
public class MySqlSchemaReader : ISchemaReader {
    // HealthCheckSql: core default "SELECT 1", not overridden
    public virtual Task<RawCatalog> ReadAsync(DbConnection c, ServerInfo server, SchemaScope scope, CancellationToken ct);
    public virtual Task<string> FingerprintAsync(DbConnection c, ServerInfo server, SchemaScope scope, CancellationToken ct); // CatalogFingerprint.Fold
    protected virtual string TablesSql => MySqlCatalogSql.Tables;      // MariaDB overrides
    protected virtual string ColumnsSql => MySqlCatalogSql.Columns;    // MariaDB overrides
    protected virtual bool IsComputed(IDataRecord columnRow);           // MariaDB: IS_GENERATED = 'ALWAYS'
    protected virtual TableKind? KindOf(string tableType);              // BASE TABLE → Table, VIEW → View, else null (row dropped); MariaDB adds SYSTEM VERSIONED
    protected virtual Task<RawCatalog> CompleteAsync(DbConnection c, string schema, RawCatalog catalog, CancellationToken ct)
        => Task.FromResult(catalog);                                    // MariaDB: JSON columns from CHECK_CONSTRAINTS
    protected internal static NativeColumnType NativeOf(IDataRecord columnRow);
}
public class MySqlTypeMapper : ITypeMapper {
    public virtual bool Supports(NativeColumnType native);              // core ITypeMapper.Supports (default true)
    public virtual ScalarType ToScalar(NativeColumnType native);        // only called when Supports is true
    public virtual DbType ToDbType(ScalarType type, NativeColumnType native);
    // Bind (core default) and Read: story 7
}
```

### Read contract

```csharp
// gateway/src/Beehexa.Rdbms.Dialects.MySql
public class MySqlSyntax : ISqlSyntax {
    public static readonly MySqlSyntax Instance;
    public string QuoteIdentifier(string name);
    public string ParameterName(int index);                                  // "@p" + index
    public string LimitClause(int n, out LimitPlacement placement);          // "LIMIT n", End
    public string? NullsOrdering(SortDir dir, NullsOrder nulls) => null;
    public LikeEscape LikeEscape { get; } = new('|', "ESCAPE '|'", "|%_");
    // Insert, Update, Delete, Upsert: story 8
}
public class MySqlDialectPack {                                               // Parts |= Read
    public virtual ISqlSyntax SyntaxFor(ServerInfo server) => MySqlSyntax.Instance;
}
public class MySqlTypeMapper {
    public virtual void Bind(DbParameter parameter, SqlParameterValue value)  // core default; virtual so MariaDB can bind uuid
        => CoreTypeBinding.Bind(this, parameter, value);
    public virtual object? Read(DbDataReader reader, int ordinal, ColumnRef column);
    public static string FormatTime(TimeSpan value, int? precision);        // "-838:59:59", "01:30:00.000001"
}
```

### Write contract

```csharp
// gateway/src/Beehexa.Rdbms.Dialects.MySql
public class MySqlSyntax {                                       // write members added to story 7
    public const string LastInsertIdSql = "SELECT LAST_INSERT_ID()";
    public const string SuppliedKeySql = "SELECT IF(@p0, @p0, LAST_INSERT_ID())";   // Decision P5 item 2 (implementing P4 item 3): the stored key of a supplied AUTO_INCREMENT value (0 → generated)
    public virtual WriteForm Insert(InsertShape s);
    public virtual WriteForm Update(UpdateShape s);
    public virtual WriteForm Delete(DeleteShape s);
    public virtual WriteForm Upsert(UpsertShape s);
    protected static string UpsertAlias(string unquotedTable);    // "new" or "new_"
}
public class MySqlErrorMapper {
    public virtual GatewayError? MapExecution(DbException e);
    protected internal static string? CodeFor(int number, MySqlErrorCode errorCode);   // pure; golden-tested; MariaDB overrides the table
}
```

### Analyze fixture schema

The Analyze cases run the reader on scripted rows of `FakeDbConnection` ([core story 7](../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md)), one script per statement, with `Database = "sales"`. MySQL fixture schema (database `sales`):

- `orders`: `id bigint auto_increment` PK, `customer_id bigint` null (FK `fk_orders_customer` → `customers_pk(id)`), `status varchar(20)`, `total decimal(12,2)`, `created_at datetime(6)`, `shipped_at datetime(6)` null, `internal_note text` null; comment `Customer orders`.
- `order_lines`: `order_id bigint`, `line_no int`, `qty int`; PK `(order_id, line_no)`; FK `fk_lines_order(order_id)` → `orders(id)`.
- `customers`: `id bigint`, `email varchar(120)`; no PK; unique `uq_email(email)`.
- `customers_pk`: `id bigint` PK; `email varchar(120)`, unique `uq_cust_email(email)`.
- `documents`: `id bigint` PK, `body blob` null.
- `open_orders`: a view with `id`, `status`.
- `type_zoo` (36 columns): `id bigint auto_increment` PK; `c_bool tinyint(1)`, `c_tiny tinyint`, `c_utiny tinyint unsigned`, `c_small smallint`, `c_year year`, `c_usmall smallint unsigned`, `c_medium mediumint`, `c_umedium mediumint unsigned`, `c_int int`, `c_uint int unsigned`, `c_ubig bigint unsigned`, `c_dec decimal(28,4)`, `c_bigdec decimal(65,30)`, `c_float float`, `c_double double`, `c_bit1 bit(1)`, `c_bit8 bit(8)`, `c_date date`, `c_time time(6)`, `c_dt datetime(3)`, `c_ts timestamp`, `c_char char(36)`, `c_varchar varchar(40)`, `c_text text`, `c_longtext longtext`, `c_enum enum('a','b')`, `c_set set('x','y')`, `c_binary binary(16)`, `c_varbinary varbinary(64)`, `c_blob blob`, `c_json json`, `c_total decimal(14,2) GENERATED ALWAYS AS (…) STORED`, and the unsupported `c_bit64 bit(64)`, `c_point point`, `c_vector vector(3)`; functional unique index `uq_zoo_lower((lower(c_varchar)))`; `c_dt` has `DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` (`EXTRA` = `DEFAULT_GENERATED on update CURRENT_TIMESTAMP(3)`).
- `tmp_scratch`: `x int`; excluded by the scope `Exclude ["sales.tmp_*"]` in AN-2 and AN-8.

Analyze goldens live in `gateway/tests/Beehexa.Rdbms.Dialects.MySql.Tests/Goldens/` (outside the `GoldenSuite` folder, because they are not pipeline cases): `catalog/{tables,columns,unique-keys,foreign-keys,fingerprint,health}.sql`, and `analyze/fixture-rawcatalog.json`, `analyze/native-to-scalar.json` (50 entries), `analyze/fingerprint.txt`, `analyze/fixture.graphql`, `analyze/fixture.csdl.xml`. Connect and error goldens: `Goldens/capabilities.json`, `Goldens/errors.json`.

### Pipeline golden layout

Read goldens: `gateway/tests/goldens/mysql/sql-read/` (QueryIR input) and `gateway/tests/goldens/mysql/protocol-read/` (through the translators). Write goldens: `gateway/tests/goldens/mysql/sql-write/` and `gateway/tests/goldens/mysql/protocol-write/`. Every case is a core story 8 golden file run by `MySqlGoldens : GoldenSuite<MySqlDialectPack>` (`Folder = "mysql"`) over `"snapshot": "fixtures/mysql-sales-snapshot.json"`; the case `server` is `{"productVersion":"9.7.2","version":"9.7.2","capabilities": <CM-4 capabilities>}` unless stated. Parameters are listed as values; their names are `@p0…` in order and their types and natives come from the fixture columns.

### Test plan

| Story | Seam | File | Method |
|---|---|---|---|
| Analyze | Catalog SQL text | `gateway/tests/Beehexa.Rdbms.Dialects.MySql.Tests/Analyze/CatalogSqlTests.cs` | `GoldenAssert` against `Goldens/catalog/*.sql` |
| Analyze | Reader and fingerprint | `…/Analyze/SchemaReaderTests.cs` | `FakeDbConnection` scripts per statement; `MySqlException` built by the test helper `MySqlErrors.Create(number, sqlState, message, inner)` (reflection over the non-public constructor, digest MY-35) |
| Analyze | Native types and type map | `…/Analyze/TypeMapperTests.cs` | `[Theory]` over `native-to-scalar.json` and the AN-3 rows |
| Analyze | SDL / CSDL fragments | `…/Analyze/ProjectionGoldenTests.cs` | R4 builder and generators, when those stories have shipped |
| Read | Goldens | `gateway/tests/Beehexa.Rdbms.Dialects.MySql.Tests/Goldens/MySqlGoldens.cs`; data `gateway/tests/goldens/mysql/sql-read/*.json`, `…/protocol-read/*.json`; fixture `gateway/tests/goldens/fixtures/mysql-sales-snapshot.json` | `GoldenSuite<MySqlDialectPack>` (core story 8), dry run, `GoldenAssert` + `LiteralGuard` |
| Read | Syntax members | `…/Read/MySqlSyntaxTests.cs` | xUnit facts |
| Read | Binding and reading | `…/Read/TypeMapperBindReadTests.cs` | `new MySqlParameter()` without a connection; core scripted reader |
| Read | Paging | `…/Read/PagingTests.cs` (in `Beehexa.Rdbms.Pipeline.Tests` if the translators are needed) | Core story 7 doubles |
| Write | Goldens | `MySqlGoldens.cs` (story 7); data `gateway/tests/goldens/mysql/sql-write/*.json`, `…/protocol-write/*.json` | `GoldenSuite<MySqlDialectPack>`, dry run |
| Write | Write members | `gateway/tests/Beehexa.Rdbms.Dialects.MySql.Tests/Write/MySqlWriteSyntaxTests.cs` | xUnit facts (WM-1, WM-2) |
| Write | Error map | `…/Write/ErrorMapperTests.cs` | `[Theory]` over `Goldens/errors.json`; `MySqlErrors.Create` reflection helper (digest MY-35) |
| Write | Pipeline writes | `…/Write/WritePipelineTests.cs` | Core story 7 scripted doubles (`FakeDbTransaction` records commit and rollback) |

## Notes

- Decision: 2026-12-14 (P1 consolidation). Aligned with the consolidated core contract ([core story 1](../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md)): `ITypeMapper.Supports`, `NativeColumnType.IsLob`, comments and row estimate, `ServerInfo` passed to the schema reader, the `HealthCheckSql` default, `SchemaScopeMatcher` with `IncludeViews` (the fingerprint query now returns `table_type`), `CatalogFingerprint.Fold` over `table_name|row_hash` lines, the `LiteralGuard` escape allowance, advisory `CommandTimeout`, upsert affected rows normalized to 1 by the executor, golden paths relative to `gateway/tests/goldens/`.
- Decision: 2026-12-14 (Decision P3). `Capabilities.IdentityOverride = None`. An omitted `AUTO_INCREMENT` key is generated and read back through `SELECT LAST_INSERT_ID()` after each single-row `INSERT`; a supplied key is written as given and read back by that key (S7). A supplied `0` or `NULL` still generates a value unless `NO_AUTO_VALUE_ON_ZERO` is set (S7), so the read-back by that key would find no row. The refusal of a supplied `0` was reverted by Decision P4 (see below).
- Decision: 2026-12-14 (Decision M4). `No Backslash Escapes` is set by the pack from the detected `sql_mode` (S6); see Open questions for the connect seam it needs.
- Decision: 2026-12-14 (Decision P4, user). The identity-zero capability flag and the validator refusal of a supplied `0` are removed. A caller normally omits the key; a supplied `0` follows the server's native behaviour (S7) and the generated key is returned: inserts and upserts with returned rows on a single-column `AUTO_INCREMENT` PK capture the stored key with `SuppliedKeyQuery` (Decision P5 item 2, see below) and read back by the captured key. The gateway still never changes `sql_mode` on pooled connections.
- Decision: 2026-12-14 (Decision P5 item 2, user). `WriteForm.SuppliedKeyQuery` `SELECT IF(@p0, @p0, LAST_INSERT_ID())` is accepted (S8, [core story 6](../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md) W15). The `NO_AUTO_VALUE_ON_ZERO` case has a golden and Real-DB claim RDB-MY-7 (see Testing).
- Decision: 2026-12-14 (Decision Y18, architect R&D; PR review finding 6). The tables statement joins `information_schema.ENGINES` and sets `RawTable.TransactionalWrites`; a MyISAM or other non-transactional table is analyzed and readable, but every write to it is refused by validator V3 (`table-read-only`, or `upsert-not-supported` for an upsert) before any SQL, because the P5 write-limit rollback and the failure rollback cannot undo its changes. Residual: an engine change after analyze is seen at the next analyze.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). MySQL moved to the product roadmap (Decision Z3) at position 2; a roadmap banner was added under the title. The design content is unchanged and binds no release-1 slice. The `mysql` system store provider moved to the roadmap with it.
