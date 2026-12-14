# 02 — QueryIR and dialects

**Answer first.** Both parsers emit one `QueryIR` for exactly one table. A validator checks it against the schema snapshot and policy. A dialect-neutral base SQL generator turns it into SQL text plus `DbParameter`s, asking only a small per-engine dialect pack for syntax, types and errors (Decision P1, [13](13-core-pipeline-and-dialect-packs.md); this replaces the one-`IDialect`-per-engine compiler kept below for history). This file holds only the dialect-neutral contract; each engine's syntax, catalog queries, type map and SQL examples live in its own [dialect design](#dialect-index-decisions-o1-and-o3) (Decision O3, 2026-12-14). Values are always parameters; identifiers come only from the snapshot and are quoted. Basis: D2, D3 in [ideas.md](../../brainstorm-data-gateway/ideas.md); AD-3, AD-6, AD-7, AD-8 in the [spine](../arch-data-gateway.md).

## QueryIR (C#-like pseudocode)

Refined 2026-12-14 by [core story 1](../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md); the exact C# records are in [13a QueryIR](13-core-pipeline-contracts.md#queryir): `KeyPredicate` was removed (an OData key write becomes an equality `Where` on the primary key), `Upsert` became an operation, and `TotalCap`, `Paging` and `ColumnRef.Native` were added ([13 Notes](13-core-pipeline-and-dialect-packs.md#notes)).

```csharp
enum Operation { Select, Insert, Update, Delete, Upsert }

record QueryIR(
    Operation Op,
    TableRef Table,                       // from snapshot only
    IReadOnlyList<ColumnRef> Select,      // projection; Returning for writes
    FilterNode? Where,
    IReadOnlyList<OrderItem> OrderBy,     // cursor columns + PK tie-breaker
    CursorPosition? After,                // decoded, verified token
    int Limit,                            // page size; generator fetches min(Limit, TotalCap ?? Limit)+1
    int? TotalCap, PagingMode Paging,     // OData $top remaining; keyset mode (05)
    IReadOnlyList<IReadOnlyDictionary<ColumnRef, Value>> Rows, // Insert (≥ 1), Upsert (exactly 1)
    IReadOnlyDictionary<ColumnRef, Value>? Set,               // Update
    bool IncludeTotalCount);

record TableRef(string Schema, string Name, string SnapshotHash);
record ColumnRef(string Name, ScalarType Type, NativeColumnType Native, bool Nullable);
record OrderItem(ColumnRef Column, SortDir Dir, NullsOrder Nulls);
record CursorPosition(IReadOnlyList<Value> Values);
record Value(object? Raw, ScalarType Type);

abstract record FilterNode;
record And(IReadOnlyList<FilterNode> Items) : FilterNode;
record Or(IReadOnlyList<FilterNode> Items) : FilterNode;
record Not(FilterNode Item) : FilterNode;
record Compare(ColumnRef Col, CmpOp Op, Value Val) : FilterNode;   // eq ne gt ge lt le
record In(ColumnRef Col, IReadOnlyList<Value> Vals, bool Negate) : FilterNode;
record IsNull(ColumnRef Col, bool Negate) : FilterNode;
record Like(ColumnRef Col, LikeKind Kind, Value Val, bool Negate) : FilterNode; // contains, startsWith, endsWith

enum ScalarType { String, Int16, Int32, Int64, Decimal, BigDecimal /* read as string */, Single, Double, Boolean,
                  Date, DateTime, DateTimeOffset, Time, Guid, Binary, Json, Xml }
// Value.Raw keeps the CLR value; ColumnRef also carries the native type, precision and scale
// so the dialect binds by native type (see Binding rules).
```

## Validator rules

Decision Y5 (user, 2026-12-14): the validator returns **one error per request: the first failing rule in the fixed order below** (V1 first). It does not collect several errors. The rule numbers are the ones [13a Validator](13-core-pipeline-contracts.md#validator) and core story 2 cite; this table and 13a state the same rules in the same order.

| # | Rule (applies to) | Error code |
|---|---|---|
| V1 | Table exists in the current snapshot and is not hidden (all operations) | `unknown-table` |
| V2 | Operation is not Select and `policy.allowWrites=false` | `writes-disabled` |
| V3 | Insert, Update or Delete on a view, a table without PK or a table whose `TransactionalWrites` is false (Decision Y18) → `table-read-only`; Upsert on any of them → `upsert-not-supported` ([upsert contract](#upsert-contract-decision-n-2026-12-14)) | as named |
| V4 | Every column in select, filter, order, rows and set exists, is not hidden and is not `unsupported`; the column type in the IR equals the snapshot type | `unknown-column`; a different type → `type-mismatch` |
| V5 | Write column rules: Insert has at least one row, no empty row, every row names the same columns, no computed column (a supplied identity value overrides generation, Decision P3); Update `Set` is non-empty and has no PK, identity or computed column; Upsert has exactly one row, no computed column and every PK column with a non-null value, except a single-column identity PK, which may be omitted (Insert form; Decision P3 clarification) | `validation-failed` |
| V6 | Every value converts to its column's type (canonical CLR type, [13a](13-core-pipeline-contracts.md#canonical-clr-types)); a Json or Xml column only in `IsNull`; `Like` (contains, startsWith, endsWith and their negations) only on String columns (Decision Y6) | `type-mismatch` |
| V7 | A comparison with a null value, or a null inside an `In` list (Decision Y6) | `use-is-null` |
| V8 | `In` list is empty (GraphQL `in: []`, OData `in ()`) | `empty-in-list` (400; decision 2026-12-12: reject rather than add a constant node) |
| V9 | Filter node count ≤ 100; each `In` ≤ 500 values | `query-too-complex` |
| V10 | Update or Delete without a filter, from any producer of QueryIR (GraphQL; MCP when it returns from the roadmap, Decision Z2); OData writes are key-addressed, so their filter is never empty | `unbounded-write` |
| V11 | Upsert on MySQL or MariaDB (`caps.upsertMatchesAnyUniqueKey`) where the table has a unique key other than the PK | `upsert-ambiguous-key` |
| V12 | Select: `Limit` < 1 or `TotalCap` < 1 → `validation-failed`; `Limit` > `policy.maxPageSize` (≤ 1,000) → `page-size-exceeded` | as named |
| V13 | Select with total count and `policy.allowCount=false` | `count-disabled` |
| V14 | An order column of type Binary, Json or Xml, or a LOB native type → `cursor-column-type`; `after` on a table that pages as a single page → `cursor-requires-unique-key`; cursor value count ≠ order column count → `cursor-invalid` | as named |
| V15 | Insert with more than 1,000 rows (the core constant `Limits.MaxWriteRows`, not a policy field; Decision P5), before any SQL is generated | `write-limit-exceeded` (400; extensions `limit` = 1,000, `affected` = rows in the request) |

Checked outside the validator, because the validator cannot see them:

| Check | Owner | Error code |
|---|---|---|
| Total parameters ≤ `capabilities.maxParameters` per statement; LIKE pattern ≤ `capabilities.maxLikePatternBytes` | Base SQL generator (core story 5), which renders the statements | `too-many-parameters`; `query-too-complex` |
| Cursor signature, encoding, expiry and binding to connection, table, order, filter and snapshot hash | Cursor codec (`ICursorCodec.Decode`), called by the translators before validation ([05](05-cursor-pagination.md#invalidation-rules)) | `cursor-invalid`, `cursor-stale-schema`, `cursor-expired` |
| Affected rows of an update, delete or upsert ≤ 1,000 | Executor, rolled back ([13a](13-core-pipeline-contracts.md#read-and-write-execution)) | `write-limit-exceeded` |

All codes are defined once in the [error-code registry](10-minimal-api-catalog.md#error-code-registry).

## Dialect compiler contract

> Superseded by Decision P1 (2026-12-14, approved): [13 — Core pipeline and dialect packs](13-core-pipeline-and-dialect-packs.md) splits this interface into neutral services and a small dialect pack.

```csharp
interface IDialect {
    string Name { get; }                                   // "sqlserver"
    DbProviderFactory Factory { get; }
    DbConnectionStringBuilder ParseConnectionString(string raw); // see 01
    Task<ServerInfo> DetectAsync(DbConnection c, CancellationToken ct);
    string QuoteIdentifier(string name);                   // rejects names with NUL
    string ParameterName(int index);                       // "@p0", ":p0"
    CompiledCommand Compile(QueryIR ir, Capabilities caps);
    IIntrospector Introspector { get; }                    // see 06
    ScalarType MapType(string nativeType, int? precision, int? scale);
    DbType ToDbType(ScalarType t);
}
record CompiledCommand(string Sql, IReadOnlyList<DbParameter> Parameters, string StatementHash);
```

Under Decision P1 no dialect implements this interface. Each dialect pack epic implements the pack members instead ([13](13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)): `IConnectionProvider` in its Connect story, `ISchemaReader` and `ITypeMapper` in its Analyze story, the `ISqlSyntax` read members in its Read SQL story, and the `ISqlSyntax` write and upsert forms plus the data-plane `IErrorMapper` codes in its Write SQL and errors story. The dialect-pack registry is [core story 1](../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md). A dialect whose pack has not shipped an operation answers `dialect-read-not-available` / `dialect-write-not-available`.

## Dialect index (Decisions O1 and O3)

Each delivery epic is a dialect pack epic (Decision P1) with four stories: Connect, Analyze, Read SQL, Write SQL and errors. Release-1 order (Decision Z3, 2026-12-14; supersedes the order of Decision O1): **PostgreSQL (epic E11) is the reference dialect** of every slice (Connect in U3, Analyze in U4, Read SQL in U5–U6, Write SQL and errors in U7), then **Firebird** (epic E09) in U9. The other packs are on the [Product Roadmap](../../../docs/ProductRoadmap.md#further-dialect-adapters) in the roadmap order below; their designs and epics are kept and bind no release-1 slice. The former slot 7 (other Linux-installable engines) is removed. Oracle stays set aside.

| Order | Dialect id | Detail design | Delivery epic (dialect pack) | Connect story |
|---|---|---|---|---|
| 1 (release 1, reference) | `postgresql` | [PostgreSQL](dialects/postgresql.md) | [epic-gw-dialect-postgresql](../../initiative-data-gateway/tickets/epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md) | [Connect to PostgreSQL](../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) |
| 2 (release 1) | `firebird` | [Firebird](dialects/firebird.md) | [epic-gw-dialect-firebird](../../initiative-data-gateway/tickets/epic-gw-dialect-firebird/epic-gw-dialect-firebird.md) | [Connect to Firebird](../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md) |
| Roadmap 1 | `sqlanywhere` | [SAP SQL Anywhere](dialects/sql-anywhere.md) | [epic-gw-dialect-sql-anywhere](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md) | [Connect to SAP SQL Anywhere](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/tickets/story-connect-sql-anywhere.md) |
| Roadmap 2 | `mysql` | [MySQL](dialects/mysql.md) | [epic-gw-dialect-mysql](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/epic-gw-dialect-mysql.md) | [Connect to MySQL](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-connect-mysql.md) |
| Roadmap 3 | `mariadb` | [MariaDB](dialects/mariadb.md) | [epic-gw-dialect-mariadb](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md) | [Connect to MariaDB](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-connect-mariadb.md) |
| Roadmap 4 | `sqlserver` (2012+) | [SQL Server 2012+](dialects/sql-server.md) | [epic-gw-dialect-sql-server](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/epic-gw-dialect-sql-server.md) | [Connect to SQL Server 2012 and later](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/tickets/story-connect-sql-server.md) |
| Roadmap 5 | `sqlserver` (`serverGeneration=2008`) | [SQL Server 2008 / 2008 R2](dialects/sql-server-2008.md) | [epic-gw-dialect-sql-server-2008](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md) | [Connect to SQL Server 2008 and 2008 R2](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/tickets/story-connect-sql-server-2008.md) |
| Set aside | `oracle` (set aside) | [Oracle](dialects/oracle.md) | [epic-gw-dialect-oracle](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-oracle/epic-gw-dialect-oracle.md) | [Connect to Oracle (placeholder)](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-oracle/tickets/story-connect-oracle.md) |

Rules shared by every dialect: values are always parameters; the page row count `n` is the validated `Limit + 1` integer, emitted as a literal (DAB r3-1 R9) and never taken from caller text; offsets are never used (keyset only, [05](05-cursor-pagination.md)); identifiers keep the exact catalog case and are quoted by the dialect.

## Type map (normalized snapshot types)

The snapshot stores one normalized `ScalarType` per column. SDL and CSDL generation (R4) read only this normalized type, never a native type name. Each dialect's Analyze story maps its native types to `ScalarType` in its [dialect design](#dialect-index-decisions-o1-and-o3).

| ScalarType | GraphQL scalar (SDL) | EDM type (CSDL) |
|---|---|---|
| String | String | Edm.String |
| Int16 | Int | Edm.Int16 |
| Int32 | Int | Edm.Int32 |
| Int64 | BigInt (custom scalar) | Edm.Int64 |
| Decimal | Decimal (string) | Edm.Decimal |
| BigDecimal | Decimal (string) | Edm.Decimal |
| Single | Float | Edm.Single |
| Double | Float | Edm.Double |
| Boolean | Boolean | Edm.Boolean |
| Date | Date | Edm.Date |
| Time | String (ISO `HH:mm:ss.fffffff`) | Edm.TimeOfDay |
| DateTime | DateTime (no offset) | Edm.DateTimeOffset (offset `Z`, value not converted) |
| DateTimeOffset | DateTime | Edm.DateTimeOffset |
| Guid | ID | Edm.Guid |
| Binary | Base64 | Edm.Binary |
| Json | String | Edm.String |
| Xml | String | Edm.String |

Unmapped native types → column marked `unsupported`, hidden from projections, reported by analyze. Json and Xml columns are readable and writable as text but not allowed in `filter` comparisons other than `isNull`, nor as cursor columns.

## Binding rules (decision 2026-12-12)

| Rule | Detail |
|---|---|
| Bind by native type | Every parameter is created from the target column's **native** type, precision and scale in the snapshot, never inferred from the CLR value. This keeps index use and avoids implicit conversions. Each dialect design lists its native binding rules (for example PostgreSQL `timestamp` vs `timestamptz`, SQL Server `datetime` vs `datetime2(n)`) |
| Values without time zone | `DateTime` columns are returned without an offset in GraphQL and as written (not converted) in OData |
| Decimals beyond .NET `decimal` | `BigDecimal` columns (precision > 28) are returned as strings. Reading and binding are pack-specific (`ITypeMapper.Read`, `Bind`, `PrepareCommand`, `ISqlSyntax.ProjectColumn`; core story 1): PostgreSQL binds the string with `NpgsqlDbType.Unknown` and reads text through `UnknownResultTypeList`; Firebird binds `BigInteger`, `decimal` or `FbDecFloat` with no cast and reads `INT128`/`DECFLOAT` with the `FbDataReader` getters (a `CAST(… AS VARCHAR(40))` projection for precision 29–38); SQL Anywhere reads through a `Read` override with a `CAST` projection as fallback. Each pack's design lists its rule |
| `char(n)` | Compared as the engine does; the gateway does not trim |

## Upsert contract (Decision N, 2026-12-14)

Upsert inserts the row or updates it when a row with the same primary key exists: one statement per request in a transaction ([03](03-graphql.md#upsert-r6-decision-n-2026-12-14), [04](04-odata.md)). The upsert QueryIR mapping, guards and base statement are built in the [core pipeline](../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) (stories 2, 3, 4 and 6) and the `upsertX` / `PUT` endpoints in [R6](../../initiative-data-gateway/tickets/epic-gw-r6-mutations/epic-gw-r6-mutations.md) (Decision P1); each dialect's statement form (`ISqlSyntax.Upsert` → `WriteForm`) and returned row are in its [dialect design](#dialect-index-decisions-o1-and-o3) and built by its pack's Write SQL and errors story.

Guards for every dialect: view, table without PK or non-transactional table → `upsert-not-supported`; a missing PK column that is not a single-column identity → `validation-failed` (an upsert needs the key to match); an omitted single-column identity PK → the generator renders the Insert form and the database generates the key (Decision P3 clarification, AD-28); `policy.allowWrites=false` → `writes-disabled`; more than 1,000 affected rows (`Limits.MaxWriteRows`) → rollback and `write-limit-exceeded` (Decision P5); a dialect whose upsert matches on any unique key (MySQL, MariaDB) refuses a table with another unique key with `upsert-ambiguous-key`.

## Generated SQL examples

Shared input for every dialect's goldens (both protocols): `orders` where `status in ('open','hold') and (total > 100 or customer_id is null)`, cursor columns `created_at,id` (both NOT NULL, ASC), after `(2026-12-01T00:00:00Z, 42)`, page size 50 → limit 51. The expected SQL per engine is in each [dialect design](#dialect-index-decisions-o1-and-o3). When a cursor column is nullable, the predicate and the NULL sort key follow [05](05-cursor-pagination.md#null-handling).

## Execution

| Rule | Value |
|---|---|
| Transaction | One statement per request; writes run in a transaction, committed on success |
| Write limit (Decision P5) | Update, delete and upsert: when the affected-row count, after the executor's normalization (upsert counts 1 per row), exceeds 1,000 (`Limits.MaxWriteRows`), the executor rolls back and returns 400 `write-limit-exceeded` with extensions `limit` and `affected`. A dry run never executes, so it reports nothing about affected rows |
| Multi-row insert | At most 1,000 rows (Decision P5). One statement, or a batch in one transaction if the dialect lacks multi-row `VALUES` (per dialect design) |
| Timeout | The executor's per-statement budget token (`policy.timeoutSeconds`, linked to the request `CancellationToken`) is authoritative and cancels the command; `DbCommand.CommandTimeout` is set as advisory only ([13 Notes](13-core-pipeline-and-dialect-packs.md#notes)) |
| Rows | Read `Limit+1` rows; stop reading after |
| Dry run | With `X-Dry-Run: true` the pipeline stops after `Compile`: it returns the SQL text and parameter names and types, and opens no target connection ([03](03-graphql.md#dry-run-decision-2026-12-12)) |
| Schema drift | A driver error that shows the snapshot is behind the live database maps to 409 `schema-drift` with the hint "run analyze" instead of `database-error`; each dialect design lists its error numbers |

## Testing

Golden tests (Decision P1 splits them at the seams, see [13](13-core-pipeline-and-dialect-packs.md#testing-at-the-seams)): `(protocol input) → QueryIR` once in the core translators, and `(QueryIR, dialect pack, server info) → (sql, parameters)` per dialect pack, no database, written from each engine's SQL reference; drivers are mocked. This is the CI gate. A designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test) checks the claims a golden cannot; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported ([spine testing policy](../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)). A missing environment never blocks a dialect story.

## Notes

- Decision: 2026-12-14 (P1 consolidation). BigDecimal binding and reading are pack-specific (Firebird `BigInteger`/`decimal`/`FbDecFloat`; PostgreSQL `NpgsqlDbType.Unknown`); the binding rules row points to the pack hooks. The LIKE pattern length limit is a generator check that returns `query-too-complex`.
- Decision: 2026-12-14 (Decision P3, user). Identity and generated primary keys in insert and upsert: when the caller omits the key, the database generates it; when the caller supplies it, the supplied value is used. An identity PK is not an upsert guard; the pack writes the override (`OVERRIDING SYSTEM VALUE`, `SET IDENTITY_INSERT … ON/OFF`, or nothing; [13 dialect table](13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)). A refused SQL Server override returns `identity-override-denied` (403). This replaces the P1 consolidation proposal to extend `upsert-not-supported` to identity PKs.
- Decision: 2026-12-14 (Decision P4, user). Write caps as policy fields (item 1, superseded by Decision P5, see below). The MySQL/MariaDB identity `0` validator rule is removed: a supplied `0` follows the server's native behaviour and the generated key is returned. The optional SQL Safety inspector hook is removed from execution (SQL Safety is deferred and ignored).
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). One fixed write limit of 1,000 rows (`Limits.MaxWriteRows`) for insert, update, delete and upsert: an insert with more rows is a validator rule; an update, delete or upsert whose normalized affected-row count exceeds 1,000 is rolled back by the executor; both return `write-limit-exceeded`. Per-connection caps and a ceiling are deferred.
- Decision: 2026-12-14 (Decision P3 clarification, user). An upsert that omits a single-column identity PK renders the Insert form and the database generates the key; an omitted non-identity PK column stays `validation-failed`.
- Decision: 2026-12-14 (validation finding 13). The Timeout row follows 13: the budget token is authoritative and `CommandTimeout` is advisory.
- Decision: 2026-12-14 (Decisions Y5 and Y6, user; Decision Y11, architect). The validator returns the first failing rule in the V1–V15 order, one error per request. The 02 and 13a tables now agree, taking the 13a and PRD side: the cursor codec owns the cursor binding check; `unbounded-write` applies to every QueryIR producer; an upsert on a view or keyless table returns `upsert-not-supported`; V4, V5, V7, V12, V13 and V14 are listed here. A null inside `in` returns `use-is-null`; Json/Xml columns and `Like` on a non-String column return `type-mismatch`.
- Decision: 2026-12-14 (Decision Y18, architect R&D; PR review finding 6). V3 also refuses writes to a table whose storage engine cannot roll back (`TableInfo.TransactionalWrites` false, set by the MySQL and MariaDB packs from `information_schema.ENGINES`), so the P5 rollback guarantee holds for every accepted write ([13a validator](13-core-pipeline-contracts.md#validator)).
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). The dialect index lists PostgreSQL (reference, E11) then Firebird (E09) as the release-1 packs (Decision Z3); SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and SQL Server 2008 / 2008 R2 are roadmap positions 1–5, Oracle is set aside and the empty slot 7 is removed. Validator rule V10 names MCP as a QueryIR producer only when MCP returns from the roadmap (Decision Z2); the rule itself is unchanged.
