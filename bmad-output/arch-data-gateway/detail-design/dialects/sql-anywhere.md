# Dialect — SAP SQL Anywhere

**Roadmap — not in this plan (Decision Z3, user, 2026-12-14).** Release 1 ships only the PostgreSQL (reference) and Firebird dialect packs. This design is kept for the Product Roadmap item [Further dialect adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters); SAP SQL Anywhere is roadmap position 1 (order: SAP SQL Anywhere 1, MySQL 2, MariaDB 3, SQL Server 2012+ 4, SQL Server 2008 / 2008 R2 5; Oracle set aside). It binds no release-1 slice, and its sources, versions and decisions are rechecked before the pack returns to a plan.

**Answer first.** This file is the canonical detail design of the `sqlanywhere` dialect. It covers how the gateway:

- connects;
- analyzes the catalog;
- maps native types to the normalized snapshot, and from there to GraphQL SDL and OData CSDL;
- compiles QueryIR reads and writes into SAP SQL Anywhere SQL with parameters only.

The dialect-neutral pipeline (QueryIR, validator, translators, base SQL generator, executor) is in [02](../02-query-ir-and-dialects.md) and [13](../13-core-pipeline-and-dialect-packs.md). This dialect supplies only its dialect pack (`IConnectionProvider`, `ISqlSyntax`, `ISchemaReader`, `ITypeMapper`, `IErrorMapper`; Decision P1). Plan slot 2 of Firebird (1) → SAP SQL Anywhere (2) → PostgreSQL (3) → MySQL (4) → MariaDB (5) → SQL Server 2012+ (6) → other Linux-installable engines in the PRD list (7, none today) → SQL Server 2008 / 2008 R2 (8); Oracle (9) ignored for now (Decision O1).

Status: **Refined 2026-12-14.** Every row below is checked against the SAP SQL Anywhere 17 manuals; the claim IDs (`SA-…`) and page numbers are in the [research digest](../../../research-data-gateway/digests/dialect-sql-anywhere.md). Rows marked *Assumption* still need a designated real-DB test ([Real-DB claims](#real-db-claims)).

| Item | Value |
|---|---|
| Dialect id | `sqlanywhere` |
| Versions | SAP SQL Anywhere 17 (major below 17 → `server-version-unsupported`) |
| `SyntaxFor(ServerInfo)` variants | One: `SqlAnywhere17Syntax` for every major ≥ 17 (older versions in a later plan) |
| Driver | Windows: SAP .NET Core provider `Sap.Data.SQLAnywhere.Core.v2.1` from the SAP client install (SA-D1). Linux: SQL Anywhere 17 ODBC driver `libdbodbc17_r.so` through `System.Data.Odbc` (SA-D1). Neither is on NuGet; SAP binaries are never redistributed |
| Connect story | [Connect to SAP SQL Anywhere](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-connect-sql-anywhere.md) (Decision P1) |
| Delivery epic (dialect pack) | [epic-gw-dialect-sql-anywhere](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md) |
| Research digest | [dialect-sql-anywhere](../../../research-data-gateway/digests/dialect-sql-anywhere.md) |

## Sources read

- S1 SAP SQL Anywhere 17.0.01 SQL Reference (help.sap.com PDF): identifiers, string literals, search conditions, LIKE, `@@identity`, data types, `HASH`, `STRING`, `SELECT`, `INSERT`, `MERGE`, FROM clause (`dml-derived-table`), system views.
- S2 SAP SQL Anywhere 17 .NET API Reference: `SACommand`, `SAParameter`, `SAException`, `SAConnectionStringBuilder`, `SADbType`.
- S3 SAP SQL Anywhere 17.0.01 Programming: .NET Core provider, ODBC on UNIX/Linux.
- S4 SQL Anywhere 12.0.1 error lists by SQLCODE and SQLSTATE (the 17 pages are offline).
- S5 SQL Anywhere 12.0.0 SQL Usage, "The IDENTITY or AUTOINCREMENT default" (<https://infocenter.sybase.com/help/topic/com.sybase.help.sqlanywhere.12.0.0/dbusage/intdai.html>, accessed 2026-12-14): "On an INSERT, if a value is not specified for the AUTOINCREMENT column, a unique value larger than any other value in the column is generated"; "If an INSERT specifies a value for the column that is larger than the current maximum value for the column, the value is used as a starting point for subsequent inserts." No SQL Anywhere 17 page states it; SA-RDB-9 confirms it on 17.
- [sap-engine-r4-1 digest](../../../research-sql-safety/digests/sap-engine-r4-1.md).

## Connect

| Item | Value | Claim |
|---|---|---|
| Driver mode | `RDBMS_SQLANYWHERE_CLIENT_DIR=<dir>` → provider mode: load `<dir>/Sap.Data.SQLAnywhere.Core.v2.1.dll` and use `Sap.Data.SQLAnywhere.SAFactory.Instance` as `IConnectionProvider.Factory`. `RDBMS_SQLANYWHERE_CLIENT_DIR=odbc` → `System.Data.Odbc.OdbcFactory.Instance` with driver `SQL Anywhere 17`. Unset, or the load throws (`FileNotFoundException`, `DllNotFoundException`, `BadImageFormatException`, `TypeLoadException`) → 422 `driver-not-installed`; other dialects unaffected. On Linux only `odbc` is documented | SA-D1 |
| Driver packages | ODBC mode uses `System.Data.Odbc` 8.0.1 with `Driver=SQL Anywhere 17` (`libdbodbc17_r.so` on Linux, from the SAP client install). The deprecated NuGet package `Sap.Data.SQLAnywhere` 17.0.7.3399 targets .NET Framework only and is not used; `Sap.Data.SQLAnywhere.Core.v2.1.dll` ships inside the SQL Anywhere 17 client install. SAP binaries are never redistributed or committed | SA-D1, digest S6 |
| Console | The Connect sheet's dialect picker enables `sqlanywhere` with the example connection string `Host=db.example:2638;DatabaseName=sales;UserID=app;Password=…` and field hints ([08 Connections](../08-bff-and-client.md#connections)) | — |
| Builder | `DbConnectionStringBuilder` from the factory (`SAConnectionStringBuilder` or `OdbcConnectionStringBuilder`); keys compared case-insensitively, with SQL Anywhere short names folded to long names (`UID`→`UserID`, `PWD`→`Password`, `DBN`→`DatabaseName`, `ENG`/`ServerName`) | SA-D3 |
| Required | `Host` or `ServerName`; `DatabaseName`; `UserID` | |
| Allowlist | `Host`, `ServerName`, `DatabaseName`, `UserID`, `Password`, `Encryption`, `Charset`, `Compress`, `LivenessTimeout`, `IdleTimeout`, `Pooling`, `Max Pool Size`, `Min Pool Size` (`Driver` is forced in ODBC mode, never taken from the user) | SA-D3 |
| Never allowed (`connection-string-key-not-allowed`) | `InitString` (runs SQL on connect), `StartLine`, `DatabaseFile`, `DatabaseSwitches`, `AutoStart`, `AutoStop`, `ForceStart`, `DataSourceName`, `FileDataSourceName` (load hidden parameters), `Integrated`, `Kerberos`, `Elevate`, `LogFile`, `DatabaseKey`, `EncryptedPassword`, `NewPassword`, `Driver` (forced), `LINKS` (use `Host`) | SA-D3 |
| Pool | `ClearPool(DbConnection)`: `SAConnection.ClearPool` (provider mode), `OdbcConnection.ReleaseObjectPool()` (ODBC mode) | SA-D3 |
| Forced | `AppInfo=beehexa.rdbms.gateway`, `ConnectionName=beehexa.rdbms.gateway`; provider mode `Connection Timeout=10`; ODBC mode `Driver=SQL Anywhere 17` and the R3 connect token as the 10 s bound (Assumption: no documented ODBC login-timeout key) | SA-D3 |
| Redaction | `Password` (`PWD`) → `***` | |
| Version | `SELECT PROPERTY('ProductVersion')` → `17.0.11.7058`; major < 17 → `server-version-unsupported` | S1 p.489 |
| Capabilities | `LimitStyle=Top`, `SeekStyle=OrExpanded`, `SupportsReturning=false`, `ReturningRows=None`, `ReturningOn=[]`, `SupportsOutputClause=false`, `SupportsNullsOrdering=false`, `NullsSortLow=true`, `SupportsOffsetFetch=false`, `SupportsMerge=true`, `SupportsSequences=true`, `IdentifierQuote="\"\""`, `ParameterPrefix="?"`, `BindByName=false`, `MaxParameters=2100` (Assumption), `UpsertMatchesAnyUniqueKey=false`, `IdentityOverride=None` (an explicit `AUTOINCREMENT` value is accepted as written, S5), `MaxLikePatternBytes=126`, `ServerGeneration="17"` (every 17.x version) | SA-L1, SA-K1, SA-N1, SA-Q1, SA-P1, SA-U1, SA-E1 |
| Error info | `SqlAnywhereErrorInfo.From(Exception)` (a `DbException`, or the provider's `SAException` reached through `IErrorMapper.MapOther` if it does not derive from `DbException`, SA-RDB-2): `OdbcException` → `Errors[0].NativeError`, `Errors[0].SQLState`; provider mode → the public `NativeError` property and `Errors[0].SqlState`, read through cached reflection (the pack has no compile-time reference to the SAP assembly) | SA-D2 |

## Analyze — catalog queries

`ISchemaReader.ReadAsync(c, server, scope, ct)` runs four static queries; `FingerprintAsync(c, server, scope, ct)` runs one. `ServerInfo` is not needed: the catalog SQL is the same on every 17.x build. Every query binds the five system owners as parameters, in this order: `SYS`, `rs_systabgroup`, `SA_DEBUG`, `diagnostics`, `ml_server` (`SqlAnywhereCatalogSql.SystemOwners`; Assumption: the owner list). The reader then applies two filters in C#: `dbo` is dropped unless `SchemaScope.Include` names it, and the core `SchemaScopeMatcher` applies the include/exclude patterns and `SchemaScope.IncludeViews` (views and materialized views are dropped when it is false), as analyze and drift do ([12](../12-background-jobs.md#cheap-queries-per-dialect)). The `IsDefaultSchema` owner is `CURRENT USER`. Literal integers in catalog SQL are catalog constants, never request values (INV-4 covers generated SQL).

| Item | Catalog source |
|---|---|
| Tables, views | `SYS.SYSTAB` (`table_type` 1 base, 2 materialized view → `View`, 21 view; `server_type = 1` local only) + `SYS.SYSUSER` (owner) |
| Columns | `SYS.SYSTABCOL` + `SYS.SYSDOMAIN`; `base_type_str` as display |
| PK, unique | `SYS.SYSIDX` (`index_category = 1`, or `3` with `"unique" IN (1, 2, 5)`) + `SYS.SYSIDXCOL` + `SYS.SYSTABCOL` |
| FK | `SYS.SYSFKEY` + `SYS.SYSIDX` (foreign index name) + `SYS.SYSIDXCOL` (`primary_column_id`) |
| Identity / computed | `SYSTABCOL."default"` = `autoincrement` or starting `global autoincrement` (Assumption: stored text) → `IsIdentity`; `IdentityAlways` is always false (SQL Anywhere has no `GENERATED ALWAYS`); computed `column_type = 'C'` |
| Comments | `SYS.SYSREMARK` by `object_id` → `RawTable.Comment`, `RawColumn.Comment` |
| Row estimate | `SYS.SYSTAB."count"` → `RawTable.RowEstimate` (null for views) |

**Q1 tables** (`SqlAnywhereCatalogSql.Tables`)

```sql
SELECT t.table_id, u.user_name, t.table_name, t.table_type, t."count", CASE WHEN u.user_name = CURRENT USER THEN 1 ELSE 0 END AS is_default_owner, r.remarks FROM SYS.SYSTAB t JOIN SYS.SYSUSER u ON u.user_id = t.creator LEFT OUTER JOIN SYS.SYSREMARK r ON r.object_id = t.object_id WHERE t.table_type IN (1, 2, 21) AND t.server_type = 1 AND u.user_name NOT IN (?, ?, ?, ?, ?) ORDER BY t.table_id
```

**Q2 columns** (`SqlAnywhereCatalogSql.Columns`)

```sql
SELECT c.table_id, c.column_id, c.column_name, d.domain_name, c.width, c.scale, c.nulls, c.column_type, c."default", c.base_type_str, r.remarks FROM SYS.SYSTABCOL c JOIN SYS.SYSTAB t ON t.table_id = c.table_id JOIN SYS.SYSUSER u ON u.user_id = t.creator JOIN SYS.SYSDOMAIN d ON d.domain_id = c.domain_id LEFT OUTER JOIN SYS.SYSREMARK r ON r.object_id = c.object_id WHERE t.table_type IN (1, 2, 21) AND t.server_type = 1 AND u.user_name NOT IN (?, ?, ?, ?, ?) ORDER BY c.table_id, c.column_id
```

**Q3 primary and unique keys** (`SqlAnywhereCatalogSql.Keys`)

```sql
SELECT i.table_id, i.index_id, i.index_name, i.index_category, ic.sequence, c.column_name FROM SYS.SYSIDX i JOIN SYS.SYSIDXCOL ic ON ic.table_id = i.table_id AND ic.index_id = i.index_id JOIN SYS.SYSTABCOL c ON c.table_id = ic.table_id AND c.column_id = ic.column_id JOIN SYS.SYSTAB t ON t.table_id = i.table_id JOIN SYS.SYSUSER u ON u.user_id = t.creator WHERE (i.index_category = 1 OR (i.index_category = 3 AND i."unique" IN (1, 2, 5))) AND t.table_type IN (1, 2, 21) AND t.server_type = 1 AND u.user_name NOT IN (?, ?, ?, ?, ?) ORDER BY i.table_id, i.index_id, ic.sequence
```

**Q4 foreign keys** (`SqlAnywhereCatalogSql.ForeignKeys`)

```sql
SELECT f.foreign_table_id, f.foreign_index_id, i.index_name, ic.sequence, c.column_name, pu.user_name AS ref_owner, pt.table_name AS ref_table, pc.column_name AS ref_column FROM SYS.SYSFKEY f JOIN SYS.SYSIDX i ON i.table_id = f.foreign_table_id AND i.index_id = f.foreign_index_id JOIN SYS.SYSIDXCOL ic ON ic.table_id = f.foreign_table_id AND ic.index_id = f.foreign_index_id JOIN SYS.SYSTABCOL c ON c.table_id = ic.table_id AND c.column_id = ic.column_id JOIN SYS.SYSTAB pt ON pt.table_id = f.primary_table_id JOIN SYS.SYSUSER pu ON pu.user_id = pt.creator JOIN SYS.SYSTABCOL pc ON pc.table_id = f.primary_table_id AND pc.column_id = ic.primary_column_id JOIN SYS.SYSTAB t ON t.table_id = f.foreign_table_id JOIN SYS.SYSUSER u ON u.user_id = t.creator WHERE t.table_type IN (1, 2, 21) AND t.server_type = 1 AND u.user_name NOT IN (?, ?, ?, ?, ?) ORDER BY f.foreign_table_id, f.foreign_index_id, ic.sequence
```

| Check | Query |
|---|---|
| Health check (after open) | `SELECT 1`, the core `ISchemaReader.HealthCheckSql` default (a `SELECT` without `FROM` is documented, S1 p.1365) |
| Drift fingerprint rows (`SqlAnywhereCatalogSql.Fingerprint`) | `SELECT u.user_name, t.table_name, t.table_type, HASH(STRING(c.column_id, '\|', c.column_name, '\|', d.domain_name, '\|', c.width, '\|', c.scale, '\|', c.nulls, '\|', c.column_type, '\|', c."default"), 'SHA256') AS row_hash FROM SYS.SYSTAB t JOIN SYS.SYSUSER u ON u.user_id = t.creator JOIN SYS.SYSTABCOL c ON c.table_id = t.table_id JOIN SYS.SYSDOMAIN d ON d.domain_id = c.domain_id WHERE t.table_type IN (1, 2, 21) AND t.server_type = 1 AND u.user_name NOT IN (?, ?, ?, ?, ?) ORDER BY CAST(u.user_name AS BINARY(128)), CAST(t.table_name AS BINARY(128)), c.column_id` |

The fingerprint has one row per column, ordered by binary owner and table name and then by `column_id`. `FingerprintAsync` drops rows outside the snapshot scope with `SchemaScopeMatcher` (`table_type` 2 and 21 are views), turns each remaining row into the line `owner.table|table_type|row_hash` (`row_hash` as lower-case hex) and returns the core `CatalogFingerprint.Fold(lines)` ([12](../12-background-jobs.md#cheap-queries-per-dialect)). The owner and table names are in the line, so a rename changes the value. The `\|` above is a literal `|` in the SQL (escaped for the table). A catalog permission error (-121) ends the run with `introspection-permission-denied`.

**Row mapping** (moved from the Analyze story, 2026-12-14). Rows become `RawTable` and `RawColumn` values as follows:

- `Schema` = owner; `IsDefaultSchema` = `is_default_owner = 1` (owner is `CURRENT USER`); `Kind` = `Table` for `table_type` 1, `View` for 2 (materialized view) and 21;
- `Ordinal` = `column_id`; `Nullable` = `nulls = 'Y'`; `IsComputed` = `column_type = 'C'`; `IsIdentity` = trimmed `"default"` equals `autoincrement` or starts with `global autoincrement` (ordinal case-insensitive); `IdentityAlways` = false (SQL Anywhere has no `GENERATED ALWAYS`);
- `Native` = `NativeColumnType(Name: lower-case domain_name, Length: width for the char, nchar, binary and varbinary families else null, Precision: width for numeric and decimal else null, Scale: scale for numeric and decimal else null, Display: as the type map below, IsLob: true for long varchar, long nvarchar, long binary, xml and their domains)`;
- `PrimaryKey` = Q3 rows with `index_category = 1`, by `sequence`; `UniqueIndexes` = the other Q3 indexes (name and columns by `sequence`);
- `ForeignKeys` = Q4 rows grouped by foreign table and index, columns and referenced columns by `sequence`;
- `RawTable.Comment` and `RawColumn.Comment` = `SYSREMARK.remarks`; `RawTable.RowEstimate` = `SYSTAB."count"` (null for views);
- tables and columns keep the Q1 and Q2 order (`table_id`, `column_id`).

A catalog `DbException` other than -121 propagates unchanged to R4, which maps it.

## Type map — native type → snapshot type → GraphQL → EDM

`NativeColumnType.Name` is the lower-case `SYSDOMAIN.domain_name`; `Length`/`Precision` come from `SYSTABCOL.width`, `Scale` from `scale`; `Display` is `base_type_str`; when it is null the fallback is built from the domain: `name(width)` for `char`, `varchar`, `nchar`, `nvarchar`, `binary` and `varbinary`; `name(width,scale)` for `numeric` and `decimal`; `name` alone for every other type, whose `width` is a byte size (for example `integer`, not `integer(4)`). `ITypeMapper.Supports` returns false for the unmapped types below; the column is marked `unsupported`, hidden from projections and reported by analyze. `IsLob` is true for `long varchar`, `long nvarchar`, `long binary`, `xml` and their domains, so they are never order or cursor columns. GraphQL and EDM columns follow from `ScalarType` in neutral code (02).

| Native type (`domain_name`) | Snapshot `ScalarType` | GraphQL scalar (SDL) | EDM type (CSDL) | Read conversion (pack `Read`) |
|---|---|---|---|---|
| `char`, `varchar`, `long varchar`, `nchar`, `nvarchar`, `long nvarchar` (incl. domains `text`, `ntext`, `uniqueidentifierstr`, `sysname`) | String | String | Edm.String | — |
| `tinyint` (unsigned 0–255) | Int16 | Int | Edm.Int16 | `byte` → `short` |
| `smallint` | Int16 | Int | Edm.Int16 | — |
| `unsigned smallint` | Int32 | Int | Edm.Int32 | `ushort` → `int` |
| `integer` | Int32 | Int | Edm.Int32 | — |
| `unsigned int` | Int64 | BigInt (custom scalar) | Edm.Int64 | `uint` → `long` |
| `bigint` | Int64 | BigInt (custom scalar) | Edm.Int64 | — |
| `unsigned bigint` | Decimal | Decimal (string) | Edm.Decimal | `ulong` → `decimal` |
| `numeric`, `decimal` with precision ≤ 28 (incl. domains `money` = numeric(19,4), `smallmoney` = numeric(10,4)) | Decimal | Decimal (string) | Edm.Decimal | — |
| `numeric`, `decimal` with precision 29–127 | BigDecimal | Decimal (string) | Edm.Decimal | `Read` override: `GetValue` → invariant string; `ProjectColumn` cast fallback (see open items) |
| `float`, `real` (single precision) | Single | Float | Edm.Single | — |
| `double` | Double | Float | Edm.Double | — |
| `bit` | Boolean | Boolean | Edm.Boolean | — |
| `date` | Date | Date | Edm.Date | `DateTime` → `DateOnly` |
| `time` | Time | String (ISO `HH:mm:ss.ffffff`) | Edm.TimeOfDay | `TimeSpan` → `TimeOnly` |
| `timestamp` (incl. `datetime`, `smalldatetime`) | DateTime | DateTime (no offset) | Edm.DateTimeOffset (offset `Z`, value not converted) | Kind Unspecified |
| `timestamp with time zone` (incl. `datetimeoffset`) | DateTimeOffset | DateTime | Edm.DateTimeOffset | ODBC mode: string → `DateTimeOffset` (Assumption) |
| `uniqueidentifier` | Guid | ID | Edm.Guid | — |
| `binary`, `varbinary`, `long binary` (incl. domain `image`) | Binary | Base64 | Edm.Binary | — |
| `xml` | Xml | String | Edm.String | — |
| `varbit`, `long varbit`, `st_geometry`, any other name | unsupported | — | — | — |

Binding (`ITypeMapper.ToDbType` and `Bind`, [02 binding rules](../02-query-ir-and-dialects.md#binding-rules-decision-2026-12-12)): `char`/`varchar`/`long varchar` → `DbType.AnsiString` (SADbType VarChar, Unicode-capable, keeps index use); `nchar`/`nvarchar`/`long nvarchar` → `DbType.String`. Integers bind as the signed `DbType` of their `ScalarType`, so an out-of-range value fails on the server (-158 → `type-mismatch`) instead of in the binder. `Decimal` and `BigDecimal` → `DbType.Decimal` with precision and scale from the native type (`BigDecimal` value as invariant string, SA-T1). `Date` → `DbType.Date` (`DateOnly` → `DateTime`). `Time` → `DbType.Time` (`TimeOnly` → `TimeSpan`). `DateTime` → `DbType.DateTime`. `DateTimeOffset` → `DbType.DateTimeOffset` in provider mode; in ODBC mode, `DbType.AnsiString` with `yyyy-MM-dd HH:mm:ss.ffffffzzz`, because `OdbcParameter` has no `DateTimeOffset` mapping (SA-D4). `Guid` → `DbType.Guid`, `Binary` → `DbType.Binary`, `Boolean` → `DbType.Boolean`, `Xml` → `DbType.String`. A null value → `DBNull.Value`.

Reading (`ITypeMapper.Read`, moved from the Read SQL story, 2026-12-14): `DBNull` → `null`; the conversions of the type map's last column; and a `decimal` read for an `Int64` column → `long` (the `SELECT @@identity` key capture of the Write SQL story). Everything else uses the core default.

## Syntax per area

| Area | SAP SQL Anywhere 17 (`SqlAnywhere17Syntax`) | Claim |
|---|---|---|
| Quote | `"x"`; a name containing `"` throws `InvalidOperationException` (a snapshot bug, since SQL Anywhere forbids `"` in identifiers) | SA-Q1 |
| Param | `ParameterName(i)` = `?`, `ParameterStyle.Positional` (core names parameters `p0`, `p1`, … in text order) | SA-P1 |
| Seek predicate | OR-expanded + leading bound (base generator; `SeekStyle.OrExpanded`) | SA-K1 |
| Limit | `LimitClause(n)` = `TOP n`, `LimitPlacement.AfterSelectKeyword` (`START AT` never used) | SA-L1 |
| NULL order | `NullsOrdering` returns `null` → base generator `CASE WHEN c IS NULL THEN 1 ELSE 0 END[ DESC], c[ DESC]` | SA-N1 |
| LIKE escape | `LikeEscape('\\', "ESCAPE '\\\\'", "\\%_[")`: SQL text `ESCAPE '\\'` (one backslash); escaped characters `\ % _ [`; `]` is never escaped, because the escape may precede only `%`, `_`, `[` or itself (a pack choice). The escaped pattern is limited to 126 bytes (`MaxLikePatternBytes`); a longer one returns 400 `query-too-complex` from the core generator | SA-E1, SA-E2 |
| StartsWith, count, projection | core defaults: `LIKE ? ESCAPE '\\'`, `COUNT(*)`, the quoted name | — |
| Insert | One `WriteStatement` per row: `INSERT INTO t (c1, …) VALUES (?, …)`; `GeneratedKeyQuery` = `SELECT @@identity` when `KeyIsGenerated` (the key is omitted), else null. A supplied `AUTOINCREMENT` key is written as given, with nothing extra (Decision P3, S5); the base generator then reads back by the supplied key | SA-W1, S5 |
| Update | `UPDATE t SET c = ?, … WHERE …` | — |
| Delete | `DELETE FROM t WHERE …` | — |
| Returning | `ReadStrategy.ReselectByKey` when `Returning` is not empty, else `None` (base generator adds capture, read-before and read-back statements in the same transaction) | SA-W1 |
| Upsert | `INSERT INTO t (cols) ON EXISTING UPDATE VALUES (?, …)` (matches on PK); `UpdateColumns = []` → `ON EXISTING SKIP` | SA-U1 |
| Returned row after upsert | re-select by PK (`ReselectByKey`) | SA-W2 |
| Never emitted | `START AT`, `LIMIT`/`OFFSET`, `NULLS FIRST/LAST`, row-value comparisons, multi-row `VALUES`, `REFERENCING ( … )`, `MERGE` | — |
| Offset | never | — |
| Statement timeout | `SACommand.CommandTimeout` is ignored by the provider, and the core executor treats `CommandTimeout` as advisory; the budget token cancels the command (`SACommand.Cancel` → -299) | SA-X1 |
| Schema-drift errors → 409 `schema-drift` | -141 (42W33), -143 (52003) | SA-R1 |

## Error map

`IErrorMapper.Map` (connect phase, story 6) and `MapExecution` (statements, story 8) key on the native SQLCODE, falling back to the SQLSTATE when the SQLCODE is 0 or absent. Messages, SQL and values are never copied (INV-2); every mapped error carries `providerErrorNumber` = SQLCODE and `sqlState`. A `null` from `MapExecution` lets the core executor return `database-error`. If the provider's `SAException` does not derive from `DbException` (SA-RDB-2), the executor passes it to `IErrorMapper.MapOther(e, phase)`, which applies the same tables through `SqlAnywhereErrorInfo.From(Exception)`; any other exception type returns null (→ `connect-driver-error` or `database-error`). Statement timeout: `SACommand.CommandTimeout` is ignored by the provider, so the executor's budget token cancels the command and the executor classifies the cancelled token first (SA-X1).

| Phase | SQLCODE (SQLSTATE) | Code |
|---|---|---|
| Connect | -103 (28000) | `connect-auth-failed` |
| Connect | -100 (08W01), -85 (08W12), -832 (08W60) | `connect-network-unreachable` |
| Connect | -829 (08W59) | `connect-tls-failed` |
| Connect | -83 (08W10), -84 (08W11) | `connect-database-not-found` |
| Connect | anything else, incl. -102 (08W03) | `connect-driver-error` |
| Execution | -141 (42W33), -143 (52003) | `schema-drift` |
| Execution | -193 (23W01), -196 (23505) | `unique-violation` |
| Execution | -194 (23503), -198 (23W05) | `foreign-key-violation` |
| Execution | -195 (23502) | `not-null-violation` |
| Execution | -209 (23506), -1091 (23508) | `check-violation` |
| Execution | -299 (57014) | `statement-timeout` (the executor checks its tokens first) |
| Execution | -157 (53018), -158 (22003), -638 (22001) | `type-mismatch` |
| Execution | anything else | `null` → `database-error` |

## Pack contracts

Moved verbatim from the four pack stories on 2026-12-14 (Refined Story standard: contracts live in the design, the stories keep the verification). The pack implements the core contracts of [13](../13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code); `SqlAnywherePack.Parts` grows story by story.

### Connect part (story 6)

```csharp
// Beehexa.Rdbms.Dialects.SqlAnywhere (project gateway/src/Beehexa.Rdbms.Dialects.SqlAnywhere)
public enum SqlAnywhereDriverMode { Provider, Odbc }
public sealed record SqlAnywhereDriverOptions(string? ClientDir)       // from RDBMS_SQLANYWHERE_CLIENT_DIR
{ public SqlAnywhereDriverMode? Mode => ClientDir switch { null or "" => null, "odbc" => SqlAnywhereDriverMode.Odbc, _ => SqlAnywhereDriverMode.Provider }; }
public interface ISqlAnywhereDriverLoader { DbProviderFactory Load(SqlAnywhereDriverOptions options); } // throws GatewayException(driver-not-installed)
public sealed class SqlAnywhereDriverLoader : ISqlAnywhereDriverLoader;   // AssemblyLoadContext.LoadFromAssemblyPath + "Sap.Data.SQLAnywhere.SAFactory".Instance; or OdbcFactory.Instance
public sealed class SqlAnywherePack(SqlAnywhereDriverOptions options, ISqlAnywhereDriverLoader loader) : IDialectPack
{   // Id = DialectId.SqlAnywhere; Parts grows per story: Connect (6) | Analyze (1) | Read (7) | Write (8)
    public SqlAnywhereDriverMode Mode { get; }
}
public sealed class SqlAnywhereConnectionProvider : IConnectionProvider
{
    public DbProviderFactory Factory { get; }                             // lazy; driver-not-installed
    public ParsedConnectionString Parse(string raw);
    public Task<ServerInfo> DetectAsync(DbConnection c, CancellationToken ct);
    public void ClearPool(DbConnection c);                               // overrides the core IConnectionProvider.ClearPool default
    public static readonly IReadOnlySet<string> AllowedKeys, RejectedKeys;  // OrdinalIgnoreCase
    public static Capabilities Capabilities17 { get; }
}
public readonly record struct SqlAnywhereErrorInfo(int SqlCode, string? SqlState)
{ public static SqlAnywhereErrorInfo? From(Exception e); }             // null when no SQLCODE; OdbcException: Errors[0].NativeError / SQLState; SAException: NativeError, Errors[0].SqlState (cached reflection)
public sealed class SqlAnywhereErrorMapper : IErrorMapper
{ public GatewayError Map(DbException e); public GatewayError? MapOther(Exception e, ErrorPhase phase); } // MapExecution added by story 8
```

### Analyze part (story 1)

```csharp
// Beehexa.Rdbms.Dialects.SqlAnywhere
public static class SqlAnywhereCatalogSql
{
    public static readonly IReadOnlyList<string> SystemOwners = ["SYS", "rs_systabgroup", "SA_DEBUG", "diagnostics", "ml_server"];
    public const string Tables = "…";        // Q1 of the dialect design, byte for byte
    public const string Columns = "…";       // Q2
    public const string Keys = "…";          // Q3
    public const string ForeignKeys = "…";   // Q4
    public const string Fingerprint = "…";   // fingerprint rows query
    public const string HealthCheck = "SELECT 1";
}
public sealed record SqlAnywhereTableRow(int TableId, string Owner, string Name, int TableType, long RowEstimate, bool IsDefaultOwner, string? Comment);
public sealed record SqlAnywhereColumnRow(int TableId, int ColumnId, string Name, string DomainName, int Width, short Scale,
    char Nulls, char ColumnType, string? Default, string? BaseTypeStr, string? Comment);
public sealed record SqlAnywhereKeyRow(int TableId, int IndexId, string IndexName, int Category, int Sequence, string Column);
public sealed record SqlAnywhereForeignKeyRow(int TableId, int IndexId, string Name, int Sequence, string Column,
    string RefOwner, string RefTable, string RefColumn);
public static class SqlAnywhereScope
{
    public static bool Includes(SchemaScope scope, string owner, string table, TableKind kind); // dbo rule, then core SchemaScopeMatcher.Includes
}
public sealed class SqlAnywhereSchemaReader : ISchemaReader
{
    public Task<RawCatalog> ReadAsync(DbConnection c, ServerInfo server, SchemaScope scope, CancellationToken ct);
    public Task<string> FingerprintAsync(DbConnection c, ServerInfo server, SchemaScope scope, CancellationToken ct);
    public static RawCatalog Assemble(IReadOnlyList<SqlAnywhereTableRow> tables, IReadOnlyList<SqlAnywhereColumnRow> columns,
        IReadOnlyList<SqlAnywhereKeyRow> keys, IReadOnlyList<SqlAnywhereForeignKeyRow> fks, SchemaScope scope); // pure; unit-tested
    public static string FingerprintLine(string owner, string table, int tableType, string rowHash); // "owner.table|type|hash"; folded by CatalogFingerprint.Fold
}
public sealed partial class SqlAnywhereTypeMapper(SqlAnywhereDriverMode mode) : ITypeMapper
{
    public bool Supports(NativeColumnType t);                          // core ITypeMapper.Supports
    public ScalarType ToScalar(NativeColumnType t);                    // only called when Supports is true
    // ToDbType, Bind, Read: story 7
}
```

### Read part (story 7)

```csharp
// Beehexa.Rdbms.Dialects.SqlAnywhere
public sealed partial class SqlAnywhere17Syntax : ISqlSyntax
{
    public static readonly SqlAnywhere17Syntax Instance;
    public string QuoteIdentifier(string name);
    public string ParameterName(int index);                        // "?"
    public ParameterStyle ParameterStyle => ParameterStyle.Positional;
    public string LimitClause(int n, out LimitPlacement placement); // "TOP {n}", AfterSelectKeyword
    public string? NullsOrdering(SortDir dir, NullsOrder nulls);   // always null
    public LikeEscape LikeEscape { get; }                          // ('\\', "ESCAPE '\\\\'", "\\%_[")
    // Insert, Update, Delete, Upsert: story 8
}
public sealed partial class SqlAnywherePack { public ISqlSyntax SyntaxFor(ServerInfo server); } // SqlAnywhere17Syntax.Instance
public sealed partial class SqlAnywhereTypeMapper
{
    public DbType ToDbType(ScalarType t, NativeColumnType native);
    public void Bind(DbParameter parameter, SqlParameterValue value);
    public object? Read(DbDataReader reader, int ordinal, ColumnRef column);
}
```

### Write and errors part (story 8)

```csharp
// Beehexa.Rdbms.Dialects.SqlAnywhere
public sealed partial class SqlAnywhere17Syntax
{
    public const string GeneratedKeyQuery = "SELECT @@identity";
    public WriteForm Insert(InsertShape s);    // one WriteStatement per row
    public WriteForm Update(UpdateShape s);
    public WriteForm Delete(DeleteShape s);
    public WriteForm Upsert(UpsertShape s);    // ON EXISTING UPDATE, or ON EXISTING SKIP when UpdateColumns is empty
}
public sealed partial class SqlAnywhereErrorMapper
{
    public GatewayError? MapExecution(DbException e);
    public GatewayError? MapOther(Exception e, ErrorPhase phase);              // story 6 connect table, or the execution table below
    public static readonly IReadOnlyDictionary<int, string> ExecutionCodes;      // SQLCODE → registry code
    public static readonly IReadOnlyDictionary<string, string> ExecutionStates;  // SQLSTATE fallback
}
// SqlAnywherePack.Parts = Connect | Analyze | Read | Write once this story ships
```

The mapper returns the core `ErrorCodes` constants (`SchemaDrift`, `UniqueViolation`, `ForeignKeyViolation`, `NotNullViolation`, `CheckViolation`, `StatementTimeout`, `TypeMismatch`), which match the registry strings of [10](../10-minimal-api-catalog.md).

## Generated SQL examples

The shared `orders` input of [02](../02-query-ir-and-dialects.md#generated-sql-examples): select `id, status, total, created_at`, filter `status in (open, hold) and (total > 100 or customer_id is null)`, order `created_at, id`, after `('2026-12-01T00:00:00Z', 42)`, page size 50:

```sql
SELECT TOP 51 "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (?, ?) AND ("total" > ? OR "customer_id" IS NULL)) AND "created_at" >= ? AND ("created_at" > ? OR ("created_at" = ? AND "id" > ?)) ORDER BY "created_at", "id"
```

Parameters in order: `p0` `open`, `p1` `hold` (varchar(20)), `p2` `100` (numeric(12,2)), `p3`–`p5` `2026-12-01T00:00:00+00:00` (timestamp with time zone), `p6` `42` (bigint).

Nullable order column `shipped_at ASC`, then `total DESC, id`:

```sql
SELECT TOP 11 "id", "total", "shipped_at" FROM "sales"."orders" WHERE (("shipped_at" > ? OR "shipped_at" IS NULL) OR ("shipped_at" = ? AND "total" < ?) OR ("shipped_at" = ? AND "total" = ? AND "id" > ?)) ORDER BY CASE WHEN "shipped_at" IS NULL THEN 1 ELSE 0 END, "shipped_at", "total" DESC, "id"
```

Create with returned row (generated `id`): `INSERT INTO "sales"."orders" ("customer_id", "status", "total", "created_at") VALUES (?, ?, ?, ?)`, then `SELECT @@identity`, then `SELECT "id", "customer_id", "status", "total", "created_at", "shipped_at" FROM "sales"."orders" WHERE "id" = ?`, all in one transaction. Upsert: `INSERT INTO "sales"."orders" ("id", "customer_id", "status", "total", "created_at", "shipped_at") ON EXISTING UPDATE VALUES (?, ?, ?, ?, ?, ?)`, then the read-back by `id`. Every golden is listed in the [Read SQL](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-read-sql-sql-anywhere.md) and [Write SQL and errors](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-write-sql-sql-anywhere.md) stories.

## Decisions and open items

- Decision (judgment call, 2026-12-14): keep `ReselectByKey` for every write. The documented `SELECT … FROM ( INSERT | UPDATE | DELETE … ) REFERENCING ( FINAL | OLD AS t )` form (SA-W2) would return trigger-final rows in one statement. However, `INSERT … ON EXISTING UPDATE` cannot return its updated rows, so upsert needs the re-select anyway, and the core `ReselectByKey` path is already specified (core story 6). Open item (non-blocking): adopt `REFERENCING` for insert, update and delete after a designated real-DB test confirms it through both drivers. That would also cover keys generated by defaults other than `AUTOINCREMENT` (for example `NEWID()`), which `ReselectByKey` cannot read back.
- Decision (judgment call, 2026-12-14): one `INSERT` per row, because multi-row `VALUES` rejects host variables (SA-W1).
- Decision (judgment call, 2026-12-14): Linux uses ODBC mode; the provider mode is documented for Windows only (SA-D1).
- Decision: 2026-12-14 (P1 consolidation). LIKE patterns are documented up to 126 bytes (SA-E1): `Capabilities.MaxLikePatternBytes = 126`, and the core generator returns 400 `query-too-complex` for a longer escaped pattern instead of sending it.
- Decision: 2026-12-14 (P1 consolidation). `BigDecimal` reads of `numeric(p > 28)`: the `Read` override reads `GetValue` and writes the invariant string. If SA-RDB-8 shows that either driver overflows `decimal`, the fallback is `ISqlSyntax.ProjectColumn` returning `CAST(col AS VARCHAR(130))` for those columns (127 digits, sign and point), which changes the read goldens that project such a column; `PrepareCommand` is not needed.
- Open item: `dbo` is treated as a system owner unless included explicitly, because it owns the Transact-SQL compatibility views; a database whose application tables are owned by `dbo` must include `dbo.*`.

## Real-DB claims

Run only on a DevOps-provided SAP SQL Anywhere 17 database that the user designates (`[Trait("Category","RealDb")]`); every object the test created is dropped and the removal is reported. The same list is in each story's Verification.

| # | Claim | Story |
|---|---|---|
| SA-RDB-1 | Connection keys and forced settings accepted by both drivers; `PROPERTY('ProductVersion')` returns `17.x`; wrong password → -103; `quoted_identifier` is On for both drivers; a statement with 2,100 parameters is accepted (`MaxParameters`) | 6 |
| SA-RDB-2 | The Core v2.1 provider loads from the client directory on Windows; `SAException` derives from `DbException`; ODBC mode works on Linux with `libdbodbc17_r.so` | 6 |
| SA-RDB-3 | Q1–Q4 and the fingerprint query run as written; `SYSDOMAIN.domain_name` values match the type map; identity text in `"default"`; the system-owner list; `HASH(…, 'SHA256')` stable across runs | 1 |
| SA-RDB-4 | Positional `?` binding in collection order; NULL sorts first in ASC; `TOP n` with `CASE` keys pages without duplicates; `ESCAPE '\\'` escapes `%`, `_`, `[` | 7 |
| SA-RDB-5 | Behaviour of a LIKE pattern over 126 bytes | 7 |
| SA-RDB-6 | `INSERT` per row + `SELECT @@identity` inside one transaction, and the .NET type `@@identity` returns; `ON EXISTING UPDATE` and `ON EXISTING SKIP`; SQLCODEs -193, -196, -194, -198, -195, -209, -1091, -141, -143, -157, -158, -638 through both drivers | 8 |
| SA-RDB-7 | Cancelling the command through the token returns -299 within the 30 s budget; `CommandTimeout` is ignored | 8 |
| SA-RDB-8 | `BigDecimal` read path (`GetValue` on `numeric(38,6)` and `numeric(127,0)` through both drivers; decides the `ProjectColumn` fallback) and ODBC `timestamp with time zone` binding and reading | 7 |
| SA-RDB-9 | An insert without the `AUTOINCREMENT` key generates it and `SELECT @@identity` returns it; an insert that supplies the key stores that value, and the next generated value is larger (S5, Decision P3) | 8 |

## Testing

The CI gate is golden tests from QueryIR, through the base SQL generator with this dialect pack, to the exact SAP SQL Anywhere SQL and parameters, plus tests with mocked drivers. Protocol → QueryIR is tested once in the core translators ([13](../13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), Decision P1). A designated real-DB test checks the [claims above](#real-db-claims) and the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md). It is opt-in (`[Trait("Category","RealDb")]`) and runs only when the user provides a DevOps environment and designates the test. Every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards, and the removal is reported ([testing policy](../../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).

### Golden files and runner

Moved from the four pack stories on 2026-12-14. Golden root `gateway/tests/goldens/sqlanywhere/` (golden `snapshot` paths are relative to `gateway/tests/goldens/`, [13 Notes](../13-core-pipeline-and-dialect-packs.md#notes)):

| Folder | Content | Story |
|---|---|---|
| `catalog/` | `tables.sql`, `columns.sql`, `keys.sql`, `foreign-keys.sql`, `fingerprint.sql`: byte-equal to Q1–Q4 and the fingerprint query | 1 |
| `fixtures/` | `sales-catalog.json` (mocked rows of Q1–Q4 and the fingerprint query), `sales-raw-catalog.json` (expected `RawCatalog`, canonical JSON), `sales-snapshot.json` (snapshot R4 builds from it), `fingerprint.txt` (expected `sha256:…`) | 1 |
| `types/` | `native-to-scalar.json`: every row of the type map | 1 |
| `sdl/`, `csdl/` | `sales.graphql`, `sales.csdl.xml`: the R4 fragments for the fixture snapshot | 1 |
| `read/` | RS and RP cases in the core golden format | 7 |
| `write/` | WS and WP cases in the core golden format | 8 |
| `errors/` | `execution-codes.json`: SQLCODE and SQLSTATE → registry code | 8 |

The pipeline goldens run through `SqlAnywhereGoldens : GoldenSuite<SqlAnywhereGoldenPack>` (`Folder => "sqlanywhere"`); `SqlAnywhereGoldenPack` is `SqlAnywherePack` in provider mode with a fake driver loader. Each case uses `server.productVersion = "17.0.11.7058"`, `Capabilities17` and `fixtures/sales-snapshot.json`. Drivers are mocked with the core scripted ADO.NET doubles (`FakeDbConnection`, `FakeDbDataReader`, `FakeDbParameter`, `FakeTargetConnectionFactory`, `FakeTimeProvider`), with `OdbcException`-shaped and `SAException`-shaped exception doubles. Real-DB tests (`[Trait("Category","RealDb")]`) are skipped unless `RDBMS_SQLANYWHERE_REALDB` holds the designated connection string.

### Analyze fixture

SQL Anywhere 17 native names (lower-case `domain_name`), moved from the Analyze story on 2026-12-14:

| Owner.table | Kind | Columns (native, nullability) | Keys |
|---|---|---|---|
| `sales.orders` | table, comment "Customer orders", `count` 1200 | `id` bigint identity (`default` = `autoincrement`), `customer_id` bigint null, `status` varchar(20), `total` numeric(12,2), `created_at` timestamp with time zone, `shipped_at` timestamp with time zone null | PK `id` |
| `sales.order_lines` | table | `order_id` bigint, `line_no` integer, `qty` integer, `amount` numeric(12,2) computed (`column_type = 'C'`) | PK (`order_id`, `line_no`); FK `fk_lines_order` (`order_id`) → `sales.orders(id)` |
| `sales.order_tags` | table | `order_id` bigint, `tag` varchar(20) | PK (`order_id`, `tag`) |
| `sales.customers` | table, no PK | `id` bigint, `email` varchar(200), `full name` nvarchar(100) null (column comment "Display name") | unique index `ux_customers_email` (`email`, `"unique" = 2`) |
| `sales.documents` | table | `id` integer (`default` = `global autoincrement (1000000)`), `body` long varchar null, `file` long binary null | PK `id` |
| `sales.all_types` | table | `c_integer` integer, then one nullable column per other mapped domain of the type map named `c_` + the domain name with spaces as `_` (for example `c_tinyint`, `c_unsigned_bigint`, `c_timestamp_with_time_zone`, `c_long_binary`), plus `c_numeric_40` numeric(40,1), `c_varbit` varbit and `c_geom` st_geometry | PK `c_integer` |
| `sales.open_orders` | view (`table_type` 21) | `id` bigint, `status` varchar(20) | none |
| `dbo.legacy_items` | table | `id` integer | PK `id` |
| `sales.tmp_import` | table | `id` integer | none |

The analyze scope is `Include = ["sales.*"]`, `Exclude = ["*.tmp_*"]`, so `dbo.legacy_items` and `sales.tmp_import` are dropped.

## Notes

- Decision: 2026-12-14 (P1 consolidation). Aligned with the consolidated core contract ([core story 1](../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md)): `ITypeMapper.Supports`, `IsLob`, comments and row estimate, `ServerInfo` for the schema reader, the `HealthCheckSql` default, `SchemaScopeMatcher` with `IncludeViews`, `CatalogFingerprint.Fold`, `MaxLikePatternBytes`, `IErrorMapper.MapOther`, the `LiteralGuard` escape allowance, advisory `CommandTimeout`, and the `ProjectColumn` fallback for `numeric(p > 28)`.
- Decision: 2026-12-14 (Decision P3). `DEFAULT AUTOINCREMENT` keys: omitted → generated and read through `SELECT @@identity`; supplied → written as given. `IdentityOverride = None` (S5, SA-RDB-9).
- Decision: 2026-12-14 (Decision Y11, architect; SAA-5). The `Display` fallback for a null `base_type_str` is confirmed for sized types (`varchar` width 20 → `varchar(20)`, as the Analyze story case SAA-5 expects) and corrected for fixed-size types, which show the domain name only.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). SAP SQL Anywhere moved to the product roadmap (Decision Z3) at position 1; a roadmap banner was added under the title. The design content is unchanged and binds no release-1 slice.
