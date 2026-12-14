# Dialect — MariaDB

**Roadmap — not in this plan (Decision Z3, user, 2026-12-14).** Release 1 ships only the PostgreSQL (reference) and Firebird dialect packs. This design is kept for the Product Roadmap item [Further dialect adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters); MariaDB is roadmap position 3 (order: SAP SQL Anywhere 1, MySQL 2, MariaDB 3, SQL Server 2012+ 4, SQL Server 2008 / 2008 R2 5; Oracle set aside). It binds no release-1 slice, and its sources, versions and decisions are rechecked before the pack returns to a plan. The `mariadb` system store provider moved to the roadmap with this pack (spine AD-16).

**Answer first.** This file is the canonical detail design of the `mariadb` dialect: how the gateway connects, analyzes the catalog, maps native types to the normalized snapshot (and from there to GraphQL SDL and OData CSDL), and compiles QueryIR reads and writes into MariaDB SQL with parameters only. The dialect-neutral pipeline (QueryIR, validator, translators, base SQL generator, executor) is in [02](../02-query-ir-and-dialects.md) and [13](../13-core-pipeline-and-dialect-packs.md); this dialect supplies only its dialect pack (`IConnectionProvider`, `ISqlSyntax`, `ISchemaReader`, `ITypeMapper`, `IErrorMapper`; Decision P1). Plan slot 5 of Firebird (1) → SAP SQL Anywhere (2) → PostgreSQL (3) → MySQL (4) → MariaDB (5) → SQL Server 2012+ (6) → other Linux-installable engines in the PRD list (7, none today) → SQL Server 2008 / 2008 R2 (8); Oracle (9) ignored for now (Decision O1).

Status: **Refined 2026-12-14.** The MariaDB pack **builds on the [MySQL pack](mysql.md)**: every rule of the MySQL design applies unless this file states a difference. Evidence and claim IDs (`MA-n`) are in the [research digest](../../../research-data-gateway/digests/dialect-mariadb.md); shared driver facts are `MY-n` in the [MySQL digest](../../../research-data-gateway/digests/dialect-mysql.md).

| Item | Value |
|---|---|
| Dialect id | `mariadb` |
| Versions | MariaDB 12.3 LTS first (GA 2026-05-28), then 11.8 LTS, 11.4 LTS, 10.11 LTS and rolling 13.x; 10.5 minimum (`INSERT … RETURNING`) although 10.5 left community support on 2025-06-24 (MA-18) |
| Driver | MySqlConnector 3.0.0 (shared with MySQL, MY-D4) |
| Project | `gateway/src/Beehexa.Rdbms.Dialects.MariaDb`, referencing `Beehexa.Rdbms.Dialects.MySql` |
| `SyntaxFor(ServerInfo)` variants | Two: `MariaDbSyntax` (10.5 to 12.x: `RETURNING` on insert and delete) and `MariaDbSyntax` with update returning (13.0+, `Capabilities.ReturningOn` contains `update`) (MA-3) |
| Connect story | [Connect to MariaDB](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-connect-mariadb.md) (Decision P1) |
| Delivery epic (dialect pack) | [epic-gw-dialect-mariadb](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md) |
| Research digest | [dialect-mariadb](../../../research-data-gateway/digests/dialect-mariadb.md) |

## Sources added 2026-12-14

- S1 MariaDB Server documentation, "AUTO_INCREMENT" (<https://mariadb.com/docs/server/reference/data-types/auto_increment>, accessed 2026-12-14): a column whose value is `NULL` or `DEFAULT` on insert is "automatically … incremented. This also applies to 0, unless the NO_AUTO_VALUE_ON_ZERO SQL_MODE is enabled." Section "Setting Explicit Values": "It is possible to specify a value for an AUTO_INCREMENT column. If the key is primary or unique, the value must not already exist in the key. If the new value is higher than the current maximum value, the AUTO_INCREMENT value is updated, so the next value will be higher."

## Pack members

| Contract | MariaDB class | Relation to MySQL |
|---|---|---|
| `IDialectPack` | `MariaDbDialectPack` (`Id = mariadb`) | own |
| `IConnectionProvider` | `MariaDbConnectionProvider : MySqlConnectionProvider` | overrides the identity check, version floor and capabilities only; inherits `Parse` with the MySQL allowlist and forced settings (including `UseAffectedRows=false`, the found-rows count the R6 OData key writes rely on), `ClearPool` and the `sql_mode` handling of Decision M4 (`Complete` sets `No Backslash Escapes` from the detected mode) |
| `IErrorMapper` | `MariaDbErrorMapper : MySqlErrorMapper` | same `Map`; `MapExecution` swaps 3819 → 4025 and 3024 → 1969 |
| `ISchemaReader` | `MariaDbSchemaReader : MySqlSchemaReader` | overrides the tables and columns statements, adds the `json_valid` check statement; inherits `ReadAsync(c, server, scope, ct)`, `FingerprintAsync`, the core `HealthCheckSql` default and `SchemaScopeMatcher` |
| `ITypeMapper` | `MariaDbTypeMapper : MySqlTypeMapper` | adds `json` (from the check), `uuid`; reads `uuid` as `Guid`; `Supports` false for the MariaDB-only unsupported types |
| `ISqlSyntax` | `MariaDbSyntax : MySqlSyntax` | same read members; overrides `Insert`, `Delete`, `Upsert`, and `Update` on 13.0+ |

## Analyze — catalog queries

Same as MySQL, except the statements below. Goldens in `gateway/tests/Beehexa.Rdbms.Dialects.MariaDb.Tests/Goldens/catalog/`; `unique-keys.sql`, `foreign-keys.sql`, `fingerprint.sql` and `health.sql` are the MySQL golden files, referenced, not copied.

| Item | Catalog source |
|---|---|
| Tables, views | `tables.sql`: ``SELECT t.TABLE_SCHEMA, t.TABLE_NAME, t.TABLE_TYPE, t.TABLE_ROWS, t.TABLE_COMMENT, e.TRANSACTIONS FROM information_schema.TABLES t LEFT JOIN information_schema.ENGINES e ON e.ENGINE = t.ENGINE WHERE t.TABLE_SCHEMA = @schema AND t.TABLE_TYPE IN ('BASE TABLE', 'SYSTEM VERSIONED', 'VIEW') ORDER BY t.TABLE_NAME``: `SYSTEM VERSIONED` is a table; `SEQUENCE` and `TEMPORARY` rows are skipped (MA-11). `RawTable.TransactionalWrites` follows the MySQL rule (`TRANSACTIONS = 'YES'`, Decision Y18): InnoDB is true; Aria is false even with `TRANSACTIONAL=1` ("the table does not actually support transactions … transactional just means crash-safe", MariaDB Aria storage engine page), as are MyISAM and MEMORY |
| Columns | `columns.sql`: the MySQL statement with `c.IS_GENERATED` added after `c.GENERATION_EXPRESSION`. Computed = `IS_GENERATED = 'ALWAYS'` (MA-12) |
| PK, unique | Same as MySQL (`STATISTICS`; MariaDB has no functional key parts, so every row has a column) |
| FK | Same as MySQL |
| JSON columns | `json-checks.sql`: ``SELECT cc.TABLE_NAME, cc.CONSTRAINT_NAME, cc.CHECK_CLAUSE FROM information_schema.CHECK_CONSTRAINTS cc WHERE cc.CONSTRAINT_SCHEMA = @schema ORDER BY cc.TABLE_NAME, cc.CONSTRAINT_NAME``. A `longtext` column whose table has a check clause equal (whitespace removed, case-insensitive) to ``json_valid(`col`)`` gets `NativeColumnType.Name = "json"` (MA-8, MA-10) |
| Identity / computed | Identity as MySQL (`EXTRA` has `auto_increment`; `IdentityAlways` always false); a column whose default takes `NEXT VALUE FOR` a sequence is a plain column (the gateway never emits `NEXT VALUE FOR`) |
| Comments, row estimate, LOB | Same as MySQL: `RawTable.Comment`, `RawTable.RowEstimate`, `RawColumn.Comment`; `IsLob` for the `text` and `blob` families and `json` |

| Check | Query |
|---|---|
| Health check (after open) | `SELECT 1` |
| Drift fingerprint rows | Same as MySQL (`CAST(… AS BINARY)` ordering, no collation name, MY-22; `table_type` `SYSTEM VERSIONED` counts as a table for `SchemaScopeMatcher`; `CatalogFingerprint.Fold` of `table_name\|row_hash` lines) |

## Type map — native type → snapshot type → GraphQL → EDM

The MySQL type map applies, with these differences. Unmapped native types → column `unsupported`, hidden from projections, reported by analyze.

| Native `Name` | Snapshot `ScalarType` | GraphQL scalar (SDL) | EDM type (CSDL) | `ToDbType` | `Read` |
|---|---|---|---|---|---|
| `json` (a `longtext` with the `json_valid` check) | Json | String | Edm.String | String | `string` |
| `longtext` without that check | String | String | Edm.String | String | `string` |
| `uuid` (10.7+) | Guid | ID | Edm.Guid | String (bound as the `D` format text) | RFC 4122 string → `Guid` (MA-9) |
| `inet4`, `inet6`, `vector`, geometry types | — unsupported | — | — | — | — |

`boolean` is an alias that reports as `tinyint(1)` (Boolean, as MySQL). `datetime` and `timestamp` are DateTime as on MySQL.

## Syntax per area

| Area | MariaDB |
|---|---|
| Quote | `` `x` `` (as MySQL) |
| Param | `@p0` |
| Seek predicate | OR-expanded + leading bound |
| Limit | `LIMIT n` |
| NULL order | lowest; `IS NULL` sort key (`CASE`), as MySQL (MA-13) |
| LIKE escape | `ESCAPE '\|'`, as MySQL (MA-14) |
| Returning | `INSERT … RETURNING` and `DELETE … RETURNING` (10.5+, several rows); `UPDATE` → re-select by PK on 10.5–12.x, `UPDATE … RETURNING` on 13.0+ |
| Never emitted | `OFFSET`, `NEXT VALUE FOR`, the MySQL row alias `AS new` (MA-7), `RETURNING` on an upsert |
| Offset | never |
| Upsert | ``INSERT INTO `t` (…) VALUES (…) ON DUPLICATE KEY UPDATE `c` = VALUE(`c`), …``; a row holding only the PK updates the first key column to ``VALUE(`k`)``; refused with `upsert-ambiguous-key` when the table has a unique key other than the PK (MA-5, MA-6) |
| Returned row after upsert | re-select by PK (the `RETURNING` page documents inserted rows only, MA-1); for a single-column `AUTO_INCREMENT` PK, `CaptureKeys` = `SELECT IF(@p0, @p0, LAST_INSERT_ID())` bound to the supplied key, then a `KeyBound` read-back, so a supplied `0` returns the generated key (Decision P5 item 2, as MySQL) |
| Schema-drift errors → 409 `schema-drift` | error 1146 (table does not exist) / 1054 (unknown column) |

## Differences from MySQL (moved from 02)

MariaDB is its own dialect (`mariadb`) on the same MySqlConnector driver. Detection reads `SELECT VERSION(), @@SESSION.sql_mode`; a `MariaDB` marker selects MariaDB, and choosing the wrong one of the two returns 422 `server-dialect-mismatch` ([01](../01-connections.md#capabilities-detection)).

| Area | MariaDB | MySQL | Effect on the gateway |
|---|---|---|---|
| `RETURNING` | `INSERT … RETURNING` and `DELETE … RETURNING` (10.5+); `UPDATE … RETURNING` from 13.0 | none | MariaDB returns inserted and deleted rows directly (`returningOn=["insert","delete"]`, plus `"update"` on 13.0+); MySQL and MariaDB 10.5–12.x re-select updated rows by PK |
| Sequences | `CREATE SEQUENCE`, `NEXT VALUE FOR` (10.3+); `TABLE_TYPE = 'SEQUENCE'` rows | none (`AUTO_INCREMENT` only) | Sequences are not entities; `supportsSequences=true`; the gateway never emits `NEXT VALUE FOR` |
| JSON | `JSON` is an alias of `LONGTEXT COLLATE utf8mb4_bin` with a `json_valid` check | native `JSON` type | MariaDB `JSON` is detected from `information_schema.CHECK_CONSTRAINTS` and mapped to Json; otherwise String |
| UUID | native `UUID` type (10.7+) | `char(36)` / `binary(16)` convention | MariaDB `uuid` maps to Guid; MySQL `char(36)` stays String (`GuidFormat=None`) |
| Row value / keyset | Row constructors compare correctly but a row-constructor `>` is not used for a range scan | Row value not index-friendly | Both use OR-expanded + leading bound ([05](../05-cursor-pagination.md#per-dialect-seek-form)) |
| Upsert | `ON DUPLICATE KEY UPDATE col = VALUE(col)` (`VALUES()` still accepted there) | `ON DUPLICATE KEY UPDATE` with row alias `AS new` (8.0.19+; `VALUES()` deprecated) | Different golden SQL; both refuse with `upsert-ambiguous-key` when another unique key exists |
| Tables | `SYSTEM VERSIONED`, `SEQUENCE`, `TEMPORARY` table types | `BASE TABLE`, `VIEW`, `SYSTEM VIEW` | MariaDB tables query reads `SYSTEM VERSIONED` as a table |
| Error numbers | CHECK 4025 `ER_CONSTRAINT_FAILED`; timeout 1969 `ER_STATEMENT_TIMEOUT` | CHECK 3819; timeout 3024; 4025 means something else | Separate data-plane tables in the two mappers |
| Identifier quoting | backtick; `"` only with `ANSI_QUOTES` | same | Backtick always |
| Minimum version | 10.5 | 8.0.19 | Below → 422 `server-version-unsupported` |

`Capabilities` from `DetectAsync`: the MySQL record (`UpsertMatchesAnyUniqueKey=true`, `MaxParameters=65535`, two-backtick `IdentifierQuote`, …) with `SupportsReturning=true`, `ReturningRows=Multiple`, `ReturningOn=["insert","delete"]` (`["insert","delete","update"]` on 13.0+), `SupportsSequences=true`, `ServerGeneration="10.5+"` or `"13.0+"`, `IdentityOverride=None` (an explicit `AUTO_INCREMENT` value is written as given, S1), `MaxLikePatternBytes=null`.

## Write forms and returned rows

| Shape | Condition | Statements | `ReturnStrategy` |
|---|---|---|---|
| Insert | `Returning` empty | one multi-row `INSERT` (as MySQL) | `None` |
| Insert | `Returning` set (any key) | one multi-row ``INSERT INTO t (cols) VALUES (…), (…) RETURNING `c1`, …``: an omitted `AUTO_INCREMENT` key comes back generated, a supplied one is written as given and comes back as written (Decision P3, S1); `ReturnsRows = true` | `Returning` |
| Update | 10.5–12.x | as MySQL | `ReselectByKey` when `Returning` is set, else `None` |
| Update | 13.0+, `Returning` set | ``UPDATE t SET c = p, … WHERE where RETURNING `c1`, …`` | `Returning` |
| Delete | `Returning` set | ``DELETE FROM t WHERE where RETURNING `c1`, …`` | `Returning` |
| Delete | `Returning` empty | as MySQL | `None` |
| Upsert | — | the `VALUE()` form; a supplied `AUTO_INCREMENT` key is written as given | `ReselectByKey` when `Returning` is set, else `None`; `SuppliedKeyQuery` = `SELECT IF(@p0, @p0, LAST_INSERT_ID())` when the PK is one identity column (Decision P5 item 2) |

Affected rows: as MySQL, an upsert reports 1 for an insert, 2 for an update and 0 for an unchanged row; the core executor reports 1 per upserted row. With `Returning`, the executor appends the returned rows and sums the counts.

## Error map

`MariaDbErrorMapper` keeps the MySQL connect-phase map unchanged. Data plane: as MySQL, except 4025 → `check-violation` and 1969 → `statement-timeout`; 3819 and 3024 are not mapped (→ `database-error`). `MapOther` and `SqlStateOf` keep the core defaults; `CommandTimeout` is advisory, as on MySQL.

## Generated SQL examples

Reads are byte-identical to the [MySQL examples](mysql.md#generated-sql-examples) for the same QueryIR, snapshot and capabilities. Writes on the MariaDB fixture (`sales.orders`, generated `id`):

```sql
INSERT INTO `sales`.`orders` (`customer_id`, `status`, `total`, `created_at`) VALUES (@p0, @p1, @p2, @p3) RETURNING `id`, `customer_id`, `status`, `total`, `created_at`, `shipped_at`
```

```sql
INSERT INTO `sales`.`orders` (`id`, `customer_id`, `status`, `total`, `created_at`, `shipped_at`) VALUES (@p0, @p1, @p2, @p3, @p4, @p5) ON DUPLICATE KEY UPDATE `customer_id` = VALUE(`customer_id`), `status` = VALUE(`status`), `total` = VALUE(`total`), `created_at` = VALUE(`created_at`), `shipped_at` = VALUE(`shipped_at`)
```

## Open questions

All questions of the skeleton are answered in the [digest](../../../research-data-gateway/digests/dialect-mariadb.md#answers-to-the-open-questions). The requests to shared documents are those of the [MySQL design](mysql.md#open-questions), resolved 2026-12-14 (P1 consolidation) apart from the M4 connect seam `IConnectionProvider.Complete`, which MariaDB inherits; MariaDB adds none. `GoldenSuite.Folder` sub-paths are allowed, so the MariaDB suite runs `mysql/sql-read` and `mysql/protocol-read`.

## Testing

Golden tests from QueryIR through the base SQL generator with this dialect pack to the exact MariaDB SQL and parameters, with mocked drivers, are the CI gate; protocol → QueryIR is tested once in the core translators ([13](../13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), Decision P1). The MariaDB suite runs the MySQL read goldens unchanged through its own pack (`GoldenSuite<MariaDbDialectPack>` with `Folder = "mysql/sql-read"` and `"mysql/protocol-read"`) and adds only the cases that differ in `gateway/tests/goldens/mariadb/` over `fixtures/mariadb-sales-snapshot.json` (relative to `gateway/tests/goldens/`; the MySQL fixture plus `sales.devices` with a `uuid` key). Write goldens are MariaDB's own, because every returning form differs. A designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test) checks the claims RDB-MA-1 … RDB-MA-4 of the [digest](../../../research-data-gateway/digests/dialect-mariadb.md#real-database-claims), plus RDB-MA-5 (an insert without the `AUTO_INCREMENT` key returns the generated key through `RETURNING`; an insert with a supplied key stores and returns it, and a later generated key is larger; an insert supplying `0` stores a generated key under the default `sql_mode` and `RETURNING` returns it, and an upsert supplying `0` returns the generated key through `SuppliedKeyQuery`, S1, Decision P5 item 2), which feed the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md); every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported ([testing policy](../../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)). The cleanup evidence is the MySQL query Q-MY-TAB with the `ESCAPE '|'` pattern ([MySQL testing](mysql.md#testing)), which also covers a MariaDB sequence.

## Pack contracts and test layout (moved from the stories, 2026-12-14)

Moved verbatim from the four MariaDB stories when they were reduced to verification contracts (Refined Story standard). The base classes are in the [MySQL pack contracts](mysql.md#pack-contracts-and-test-layout-moved-from-the-stories-2026-12-14).

### Connect contract

```csharp
// gateway/src/Beehexa.Rdbms.Dialects.MariaDb (references Beehexa.Rdbms.Dialects.MySql)
public sealed class MariaDbDialectPack : MySqlDialectPack {     // Id = DialectId.MariaDb
    public override ISqlSyntax SyntaxFor(ServerInfo server);      // story 7/8: two variants by ReturningOn
}
public sealed class MariaDbConnectionProvider : MySqlConnectionProvider {
    protected override void CheckIdentity(string version);        // requires "MariaDB" marker
    protected override Version MinimumVersion => new(10, 5, 0);
    protected override Capabilities CapabilitiesFor(Version v);
    // Complete, ClearPool: inherited from MySqlConnectionProvider
}
public sealed class MariaDbErrorMapper : MySqlErrorMapper { }    // Map inherited; MapExecution in story 8
```

### Analyze contract

```csharp
// gateway/src/Beehexa.Rdbms.Dialects.MariaDb
public static class MariaDbCatalogSql { public const string Tables, Columns, JsonChecks; }
public sealed class MariaDbSchemaReader : MySqlSchemaReader {
    protected override string TablesSql => MariaDbCatalogSql.Tables;
    protected override string ColumnsSql => MariaDbCatalogSql.Columns;
    protected override bool IsComputed(IDataRecord columnRow);                 // IS_GENERATED = 'ALWAYS'
    protected override TableKind? KindOf(string tableType);                    // adds SYSTEM VERSIONED → Table; SEQUENCE, TEMPORARY → null
    protected override Task<RawCatalog> CompleteAsync(DbConnection c, string schema, RawCatalog catalog, CancellationToken ct); // json checks
    internal static bool IsJsonCheck(string checkClause, string column);
}
public sealed class MariaDbTypeMapper : MySqlTypeMapper {
    public override bool Supports(NativeColumnType native);
    public override ScalarType ToScalar(NativeColumnType native);
    public override DbType ToDbType(ScalarType type, NativeColumnType native);
    public override void Bind(DbParameter parameter, SqlParameterValue value);  // Guid → "D" string; else core default
    public override object? Read(DbDataReader reader, int ordinal, ColumnRef column); // uuid text → Guid; else MySQL
}
```

### Read contract

```csharp
// gateway/src/Beehexa.Rdbms.Dialects.MariaDb
public sealed class MariaDbSyntax : MySqlSyntax {
    public static readonly MariaDbSyntax Standard;              // 10.5 – 12.x
    public static readonly MariaDbSyntax WithUpdateReturning;   // 13.0+
    // no read-member override; write members: story 8
}
public sealed class MariaDbDialectPack {                         // Parts |= Read
    public override ISqlSyntax SyntaxFor(ServerInfo server);    // by Capabilities.ReturningOn
}
```

### Write contract

```csharp
// gateway/src/Beehexa.Rdbms.Dialects.MariaDb
public sealed class MariaDbSyntax {                              // story 7 class
    public override WriteForm Insert(InsertShape s);              // multi-row [+ RETURNING]
    public override WriteForm Delete(DeleteShape s);              // [+ RETURNING]
    public override WriteForm Update(UpdateShape s);              // WithUpdateReturning only; Standard → base
    public override WriteForm Upsert(UpsertShape s);              // VALUE() form
}
public sealed class MariaDbErrorMapper : MySqlErrorMapper {
    protected internal static new string? CodeFor(int number, MySqlErrorCode errorCode);   // MySQL table with the 4025/1969/3819/3024 changes
}
```

### Analyze fixture changes

The MariaDB Analyze cases use the [MySQL fixture schema](mysql.md#analyze-fixture-schema) with these changes, given as scripted rows of `FakeDbConnection`:

- `type_zoo`: `c_json` is reported as `DATA_TYPE longtext`, `COLUMN_TYPE longtext`, with the check `c_json` = ``json_valid(`c_json`)``; added `c_uuid uuid` and `c_inet6 inet6` (38 columns); no functional unique index (MariaDB has none), so `uq_zoo_lower` is absent.
- `price_history`: `SYSTEM VERSIONED`, `id bigint` PK, `price decimal(12,2)`.
- `order_seq`: a `SEQUENCE` (not returned by the `Tables` statement; its columns are returned by `Columns` and must be dropped).

Analyze goldens live in `gateway/tests/Beehexa.Rdbms.Dialects.MariaDb.Tests/Goldens/`: `catalog/{tables,columns,json-checks}.sql` (the other four statements are reference-compared with `MySqlCatalogSql`), `analyze/fixture-rawcatalog.json`, `analyze/native-to-scalar.json` (the MySQL file plus `json`, `uuid`, `inet4`, `inet6`), `analyze/fixture.graphql`, `analyze/fixture.csdl.xml`; error golden `Goldens/errors.json`; capabilities golden `Goldens/capabilities.json` (12.3.2 and 13.0.2 records).

### Pipeline golden layout

Reused read goldens: `MariaDbOnMySqlReadGoldens : GoldenSuite<MariaDbDialectPack>` with `Folder = "mysql/sql-read"` and `MariaDbOnMySqlProtocolGoldens` with `Folder = "mysql/protocol-read"` run every MySQL read and protocol case unchanged; their `server` blocks carry MySQL capabilities, which select `MariaDbSyntax.Standard`. MariaDB goldens: `gateway/tests/goldens/mariadb/sql-read/`, `…/sql-write/` and `…/protocol-write/`, run by `MariaDbGoldens : GoldenSuite<MariaDbDialectPack>` (`Folder = "mariadb"`) over `"snapshot": "fixtures/mariadb-sales-snapshot.json"`: the MySQL fixture snapshot plus `sales.devices` (`id uuid` PK → Guid, `name varchar(40)`). The `server` is `{"productVersion":"12.3.2-MariaDB-ubu2404","version":"12.3.2","capabilities": <CA-1 capabilities>}` unless stated. The write protocol pairs are six golden files (one per request); the update pair is the MySQL MWP3/MWP4 pair.

### Test plan

| Story | Seam | File | Method |
|---|---|---|---|
| Analyze | Catalog SQL and reader | `gateway/tests/Beehexa.Rdbms.Dialects.MariaDb.Tests/Analyze/MariaDbSchemaReaderTests.cs` | `GoldenAssert`; `FakeDbConnection` scripts |
| Analyze | Type map, bind, read | `…/Analyze/MariaDbTypeMapperTests.cs` | `[Theory]` over `native-to-scalar.json`; `new MySqlParameter()` |
| Analyze | Permission errors, scope, fingerprint | Not repeated: the MySQL tests AN-6 … AN-8 cover the inherited code; one parametrized MySQL test class runs AN-7 over both readers | — |
| Analyze | SDL / CSDL | `…/Analyze/ProjectionGoldenTests.cs` | R4 builder and generators, when shipped |
| Read | Reused goldens | `gateway/tests/Beehexa.Rdbms.Dialects.MariaDb.Tests/Goldens/MariaDbOnMySqlGoldens.cs` | Two `GoldenSuite<MariaDbDialectPack>` classes over the MySQL folders |
| Read | MariaDB goldens | `…/Goldens/MariaDbGoldens.cs`; data `gateway/tests/goldens/mariadb/sql-read/*.json`; fixture `gateway/tests/goldens/fixtures/mariadb-sales-snapshot.json` | `GoldenSuite<MariaDbDialectPack>` |
| Read | Variants | `…/Read/MariaDbSyntaxTests.cs` | xUnit facts |
| Read | Paging, binding of MySQL types, dry run | Not repeated: identical code paths, covered by RM-5 … RM-8 of the MySQL story | — |
| Write | Goldens | `MariaDbGoldens.cs` (story 7); data `gateway/tests/goldens/mariadb/sql-write/*.json`, `…/protocol-write/*.json` | `GoldenSuite<MariaDbDialectPack>`, dry run |
| Write | Error map | `gateway/tests/Beehexa.Rdbms.Dialects.MariaDb.Tests/Write/MariaDbErrorMapperTests.cs` | `[Theory]` over `Goldens/errors.json`; `MySqlErrors.Create` helper from the MySQL tests |
| Write | Pipeline writes | `…/Write/MariaDbWritePipelineTests.cs` | Core story 7 scripted doubles |

## Notes

- Decision: 2026-12-14 (P1 consolidation). Aligned with the consolidated core contract through the MySQL base classes ([MySQL design notes](mysql.md#notes)): `ITypeMapper.Supports`, `IsLob`, comments and row estimate, `ServerInfo` for the reader, the `HealthCheckSql` default, `SchemaScopeMatcher` with `IncludeViews`, `CatalogFingerprint.Fold`, `ClearPool`, the `LiteralGuard` allowance for `ESCAPE '|'`, advisory `CommandTimeout`, upsert affected rows normalized to 1, `WriteStatement.ReturnsRows`, golden paths relative to `gateway/tests/goldens/` and `GoldenSuite.Folder` sub-paths for the reused MySQL read goldens.
- Decision: 2026-12-14 (Decision P3). `Capabilities.IdentityOverride = None`. An omitted `AUTO_INCREMENT` key is generated and returned by `INSERT … RETURNING`; a supplied key is written as given and returned the same way (S1). A supplied `0` or `NULL` generates a value unless `NO_AUTO_VALUE_ON_ZERO` is set (S1), and `RETURNING` then returns the generated key, so no read-back is lost on an insert. The validator refusal of a supplied `0` was reverted by Decision P4 (see below).
- Decision: 2026-12-14 (Decision M4). MariaDB inherits the MySQL handling: the pack sets `No Backslash Escapes` from the detected `sql_mode`.
- Decision: 2026-12-14 (Decision P4, user). The identity-zero capability flag and the validator refusal of a supplied `0` are removed. A supplied `0` follows the server's native behaviour (S1): an insert returns the generated key through `RETURNING`, and an upsert with returned rows captures it with `SuppliedKeyQuery` (Decision P5 item 2, see below) before the key-bound read-back.
- Decision: 2026-12-14 (Decision P5 item 2, user). `WriteForm.SuppliedKeyQuery` `SELECT IF(@p0, @p0, LAST_INSERT_ID())` is accepted for MariaDB upserts (as MySQL, [core story 6](../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md) W15). The `NO_AUTO_VALUE_ON_ZERO` case is the same as MySQL Real-DB claim RDB-MY-7 ([MySQL testing](mysql.md#testing)); the MariaDB designated test runs it for an upsert supplying `0`, and a confirmed defect gets the same guarded query.
- Decision: 2026-12-14 (Decision Y18, architect R&D; PR review finding 6). As MySQL: the tables statement reads `information_schema.ENGINES.TRANSACTIONS` ("Whether or not the engine supports transactions"), and writes to Aria, MyISAM, MEMORY or any other non-transactional table are refused by validator V3 before any SQL.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). MariaDB moved to the product roadmap (Decision Z3) at position 3; a roadmap banner was added under the title. The design content is unchanged and binds no release-1 slice. The `mariadb` system store provider moved to the roadmap with it.
