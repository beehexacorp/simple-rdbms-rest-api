# 13 — Core pipeline and dialect packs

Status: **approved by the user 2026-12-14 (Decision P1).** It replaces the single `IDialect` interface in [02](02-query-ir-and-dialects.md#dialect-compiler-contract) and makes the dialect epics small.

**Answer first.** Every data request follows one dialect-neutral pipeline: **GraphQL or OData request → QueryIR → validate → generate SQL → query or execute.** A dialect contributes only a small **dialect pack**: SQL syntax differences, catalog reading, type mapping, error mapping and the driver. The protocol does not reach the SQL generator, so a dialect is written and tested once for reads and once for writes, whichever protocol sent the request. SQL generation uses our own base generator with per-dialect syntax overrides, following the Data API Builder pattern; SqlKata is not adopted (see [Decision: base generator](#decision-own-base-generator-not-sqlkata)).

## Why this document exists

| Problem in the plan before this document | Consequence | Fixed by |
|---|---|---|
| One `IDialect` held the driver, version detection, quoting, parameter names, the whole `Compile`, introspection and type mapping ([02](02-query-ir-and-dialects.md#dialect-compiler-contract)) | Each dialect re-implemented the full SQL generator instead of only its differences | Split into neutral services plus a [dialect pack](#dialect-pack-the-only-per-dialect-code) |
| Dialect epics were split per protocol: read/write via GraphQL, read/write via OData (5 stories × 8 dialects) | After the request becomes QueryIR the generator cannot see the protocol, so the GraphQL and OData stories of one dialect repeat the same SQL work | One read story and one write story per dialect; protocol golden tests run through each pack ([Testing at the seams](#testing-at-the-seams)) |
| Research collected dialect facts but no prior art for the layering | The layering was not checked against working systems | [Prior art](#prior-art-verified-2026-12-14) |

## Pipeline

```mermaid
flowchart LR
  G[GraphQL request] --> TG[GraphQlTranslator]
  O[OData request] --> TO[ODataTranslator]
  TG --> IR[QueryIR]
  TO --> IR
  IR --> V[QueryValidator]
  SN[Schema snapshot] --> V
  V --> GEN[SqlGenerator base]
  GEN --> CMD[CompiledCommand: SQL + parameters]
  CMD --> EX[CommandExecutor]
  EX --> RES[Rows or affected count + RETURNING]
  RES --> SH[Protocol response shaper]
  subgraph pack[Dialect pack]
    SY[ISqlSyntax]
    CP[IConnectionProvider]
    EM[IErrorMapper]
    SR[ISchemaReader]
    TM[ITypeMapper]
  end
  SY -.renders dialect parts.-> GEN
  CP -.opens connection.-> EX
  EM -.maps driver errors.-> EX
  SR --> SN
  TM --> SN
```

```mermaid
sequenceDiagram
  participant C as Caller (API or console; MCP on the roadmap)
  participant T as Translator (GraphQL or OData)
  participant V as QueryValidator
  participant G as SqlGenerator + ISqlSyntax
  participant X as CommandExecutor + IConnectionProvider
  C->>T: request + connectionId
  T->>T: parse with GraphQL-Parser 9.5.1 / Microsoft.OData.Core 9.1.0 (see Notes)
  T-->>V: QueryIR (one table)
  V->>V: check snapshot, policy, limits
  V-->>G: valid QueryIR or 400 problem
  G-->>C: CompiledCommand (stop here when X-Dry-Run: true)
  G->>X: CompiledCommand
  X->>X: open connection, run with timeout, read Limit+1 rows
  X-->>C: rows / affected count, or mapped error code
```

| Step | Component | Input → output | Code per dialect? |
|---|---|---|---|
| 1 Translate | `GraphQlTranslator`, `ODataTranslator` | Protocol request + snapshot → `QueryIR` | No |
| 2 Validate | `QueryValidator` | `QueryIR` + snapshot + policy + `Capabilities` → valid IR or error codes ([02 rules](02-query-ir-and-dialects.md#validator-rules); an insert with more than `Limits.MaxWriteRows` (1,000) rows → `write-limit-exceeded`, Decision P5) | No |
| 3 Generate | `SqlGenerator` | `QueryIR` + validated `TableInfo` + `ISqlSyntax` → `CompiledCommand` | Syntax only |
| 4 Execute | `CommandExecutor` | `CompiledCommand` + connection → rows or affected count; an update, delete or upsert that affects more than `Limits.MaxWriteRows` (1,000) rows is rolled back with `write-limit-exceeded` (Decision P5) | Driver and error map only |
| 5 Shape | GraphQL / OData response shaper | Rows + cursor → protocol response | No |
| Analyze | `AnalyzeService` | `ISchemaReader` + `ITypeMapper` → normalized snapshot → SDL and CSDL | Catalog SQL and type map only |

## Neutral contracts

```csharp
// Step 1 — one implementation per protocol, shared by every dialect
interface IQueryTranslator<TRequest> {
    Result<QueryIR> Translate(TRequest request, TranslationContext context); // snapshot, entity names, options, cursor codec
}

// Step 2 — one implementation
interface IQueryValidator {
    Result<QueryIR> Validate(QueryIR ir, SchemaSnapshot snapshot, ConnectionPolicy policy, Capabilities caps);
}

// Step 3 — one base implementation; dialects differ only through ISqlSyntax
interface ISqlGenerator {
    Result<CompiledCommand> Generate(QueryIR ir, TableInfo table, ISqlSyntax syntax, Capabilities caps); // table = the validated TableInfo (Decision Y16); fails with too-many-parameters
}
enum StatementRole { Main, Count, CaptureKeys, ReadBefore, ReadBack }
record CompiledStatement(StatementRole Role, string Sql, IReadOnlyList<SqlParameterValue> Parameters,
    IReadOnlyList<ColumnRef> ResultColumns, bool KeyBound = false, IReadOnlyList<int>? KeyParameters = null); // Decision Y17
record CompiledCommand(Operation Operation, string Table, IReadOnlyList<CompiledStatement> Statements,
    ReadStrategy ReturnStrategy, int? FetchRows, string StatementHash) {
    string Sql { get; }                                   // the Main statement (compatibility)
    IReadOnlyList<SqlParameterValue> Parameters { get; }
}
record SqlParameterValue(string Name, object? Value, ScalarType Type, NativeColumnType Native); // ToString never prints Value

// Step 4 — one implementation over raw ADO.NET
interface ICommandExecutor {
    Task<Result<ReadResult>>  QueryAsync(ConnectionHandle c, CompiledCommand cmd, CancellationToken ct);   // reads at most FetchRows
    Task<Result<WriteResult>> ExecuteAsync(ConnectionHandle c, CompiledCommand cmd, CancellationToken ct); // one transaction
}
record ConnectionHandle(string ConnectionId, IDialectPack Pack, ConnectionPolicy Policy); // no connection string
```

The full signatures, records, canonical formats and test seams are owned by this design and written out in its companion [13a — Core pipeline contracts](13-core-pipeline-contracts.md); the [core pipeline stories](../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) build them and link there. The changes against the first version of this section are explained in [Notes](#notes).

The base `SqlGenerator` owns everything that is the same in every engine: the `SELECT … FROM … WHERE … ORDER BY` skeleton, the filter tree (`And`/`Or`/`Not`/`Compare`/`In`/`IsNull`/`Like`), the NULL-aware OR-expanded keyset predicate and leading bound, or a row-value seek when `Capabilities.SeekStyle` allows it ([05](05-cursor-pagination.md#or-expanded-predicate-dab-algorithm)), the CASE sort key when the pack has no NULLS clause, LIKE escaping, the `Limit+1` fetch, the optional `COUNT(*)` statement, parameter numbering, the `ReselectByKey` statements for writes and the statement hash. It asks `ISqlSyntax` only for the pieces that differ.

## Dialect pack: the only per-dialect code

```csharp
interface IDialectPack {
    DialectId Id { get; }                       // release 1: postgresql, firebird (Decision Z3); reserved for roadmap packs: sqlanywhere, mysql, mariadb, sqlserver
    DialectParts Parts { get; }                 // Connect | Analyze | Read | Write shipped; drives dialect-*-not-available
    IConnectionProvider Connections { get; }
    ISqlSyntax SyntaxFor(ServerInfo server);    // version variants, e.g. SQL Server 2008 vs 2012+
    ISchemaReader Schema { get; }
    ITypeMapper Types { get; }
    IErrorMapper Errors { get; }
}

interface IConnectionProvider {
    DbProviderFactory Factory { get; }
    ParsedConnectionString Parse(string raw);   // allowlist, forced settings, redaction (01)
    Task<ServerInfo> DetectAsync(DbConnection c, CancellationToken ct); // version → Capabilities
    void ClearPool(DbConnection c) { }          // R3 retries a connect-category failure once after clearing the pool
    ParsedConnectionString Complete(ParsedConnectionString p, DbConnection c, ServerInfo s) => p; // after DetectAsync, before storing (MySQL sql_mode)
}

interface ISqlSyntax {
    string QuoteIdentifier(string name);        // "x", [x], `x`
    string ParameterName(int index);            // @p0, :p0, ?
    ParameterStyle ParameterStyle => ParameterStyle.Named; // Positional for ? markers
    string LimitClause(int n, out LimitPlacement placement); // TOP n | FIRST n | LIMIT n | FETCH FIRST n ROWS ONLY | ROWS n
    string? NullsOrdering(SortDir dir, NullsOrder nulls);    // null when the engine needs a CASE sort key
    LikeEscape LikeEscape => new('\\', "ESCAPE '\\'", "\\%_"); // escape char, clause, special characters: a pack choice
    string? StartsWith(string column, string marker, bool negate) => null; // optional, e.g. Firebird STARTING WITH
    string CountExpression => "COUNT(*)";       // SQL Server COUNT_BIG(*)
    string ProjectColumn(string quoted, ColumnRef c) => quoted; // result-column CAST when the driver cannot read a value
    WriteForm Insert(InsertShape s);            // multi-row VALUES or batch; RETURNING / OUTPUT … INTO / re-select by PK; identity override
    WriteForm Update(UpdateShape s);
    WriteForm Delete(DeleteShape s);
    WriteForm Upsert(UpsertShape s);            // ON CONFLICT | UPDATE OR INSERT … MATCHING | UPDATE + INSERT … WHERE NOT EXISTS | ON DUPLICATE KEY UPDATE
}

interface ISchemaReader {
    Task<RawCatalog> ReadAsync(DbConnection c, ServerInfo server, SchemaScope scope, CancellationToken ct); // catalog SQL per version: tables, columns, PK, FK, indexes, views
    Task<string> FingerprintAsync(DbConnection c, ServerInfo server, SchemaScope scope, CancellationToken ct); // drift: rows → SchemaScopeMatcher → CatalogFingerprint.Fold
    string HealthCheckSql => "SELECT 1";        // health-check job (12)
}

interface ITypeMapper {
    bool Supports(NativeColumnType t) => true;  // false → Unsupported column in the snapshot (06)
    ScalarType ToScalar(NativeColumnType t);    // native → normalized type; SDL and EDM derive from ScalarType once, in neutral code
    DbType ToDbType(ScalarType t, NativeColumnType t2);
    void Bind(DbParameter p, SqlParameterValue v) => …;          // default: DbType, size/precision/scale, DBNull
    object? Read(DbDataReader r, int ordinal, ColumnRef c) => …; // default: DBNull → null, BigDecimal → invariant string
    void PrepareCommand(DbCommand cmd, CompiledStatement s) { }  // after binding; PostgreSQL UnknownResultTypeList
}

interface IErrorMapper {
    GatewayError Map(DbException e);            // connect phase: connect-* registry codes
    GatewayError? MapExecution(DbException e) => null; // statements: schema-drift, unique-violation …; null → database-error
    GatewayError? MapOther(Exception e, ErrorPhase phase) => null; // provider exceptions that are not DbException
    string? SqlStateOf(DbException e) => e.SqlState;
}
```

Each pack is data plus small methods. Keyset paging never uses `OFFSET` (OData `$skip` returns 400 `skip-not-supported`, [04](04-odata.md)), so the pagination difference is only how the engine writes "first n rows".

| Pack member | PostgreSQL (release 1, reference) | Firebird (release 1) | SQL Anywhere (roadmap) | MySQL / MariaDB (roadmap) | SQL Server 2012+ / 2008 (roadmap) |
|---|---|---|---|---|---|
| `QuoteIdentifier` | `"x"` | `"x"` | `"x"` | `` `x` `` | `[x]` |
| `LimitClause` | `LIMIT n` | `FETCH FIRST n ROWS ONLY` (3.0+, the language reference's recommended form) | `TOP n` | `LIMIT n` | `TOP (n)` (both versions; keyset needs no `OFFSET`) |
| NULL ordering | `NULLS FIRST` / `NULLS LAST` | explicit `NULLS FIRST` / `NULLS LAST` | CASE sort key (NULLs sort low) | CASE sort key | CASE sort key |
| Parameters | `@p0` | `@p0` | positional `?` | `@p0` | `@p0` |
| LIKE escape (a pack choice) | no clause (backslash is the default escape), escapes `\ % _` | `ESCAPE '\'`, escapes `\ % _`; `[` and `]` not escaped | `ESCAPE '\\'` (one backslash in the value), escapes `\ % _ [`; `]` not escaped (the escape may precede only `%`, `_`, `[` or itself) | `ESCAPE '\|'`, escapes `\| % _`; backslash is ordinary | `ESCAPE '\'`, escapes `\ % _ [`; `]` alone is a literal |
| Write result | `RETURNING` | `RETURNING`: singleton on 3.0/4.0 (one statement per inserted row; update and delete by `ReselectByKey`), multi-row on 5.0 (`UPDATE`, `DELETE`, `UPDATE OR INSERT`); no multi-row `VALUES` | re-select by PK | MariaDB `RETURNING` on insert/delete (10.5+) and on update (13.0+); MySQL re-select by PK (`LAST_INSERT_ID()` per row) | `OUTPUT … INTO @out` table variable, then `SELECT … FROM @out` (never plain `OUTPUT`, which fails on tables with enabled triggers) |
| `Upsert` | `INSERT … ON CONFLICT … DO UPDATE` | `UPDATE OR INSERT … MATCHING` | `INSERT … ON EXISTING UPDATE` | `ON DUPLICATE KEY UPDATE` | `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … SELECT … WHERE NOT EXISTS`; no `MERGE` |
| Supplied identity value (Decision P3) | `OVERRIDING SYSTEM VALUE` for `GENERATED ALWAYS` | 3.0: accepted as written (`BY DEFAULT` only); 4.0+: `OVERRIDING SYSTEM VALUE` for `GENERATED ALWAYS` | accepted as written (`DEFAULT AUTOINCREMENT`) | accepted as written (`AUTO_INCREMENT`); a supplied `0` follows the server's native behaviour (a new key is generated unless `sql_mode` has `NO_AUTO_VALUE_ON_ZERO`) and the generated key is returned through `WriteForm.SuppliedKeyQuery` `SELECT IF(@p0, @p0, LAST_INSERT_ID())` (MySQL inserts and upserts, MariaDB upserts; MariaDB inserts use `RETURNING`; Decision P5 item 2) | `SET IDENTITY_INSERT t ON; …; SET IDENTITY_INSERT t OFF` in the same batch; refused → `identity-override-denied` (403) |
| `COUNT` | `COUNT(*)` | `COUNT(*)` | `COUNT(*)` | `COUNT(*)` | `COUNT_BIG(*)` |
| `ISchemaReader` | `pg_catalog` / `information_schema` | `RDB$` system tables | `SYS` catalog views | `information_schema` | `sys` catalog views |

The values in this table restate the per-dialect designs and [01 capabilities](01-connections.md); each dialect pack story verifies them against the official reference before acceptance. Columns are in plan order (Decision Z3): PostgreSQL is the reference pack and Firebird the second release-1 pack; the roadmap columns are kept as design input for the [Further dialect adapters](../../../docs/ProductRoadmap.md#further-dialect-adapters) roadmap item and bind no release-1 story.

## Prior art (verified 2026-12-14)

| System | Shared part | Per-database part | What we take | What we avoid |
|---|---|---|---|---|
| Microsoft Data API Builder v2.1.7 (release 2026-11-20; source `src/Core/Resolvers`, `src/Core/Services/MetadataProviders`) | `BaseSqlQueryBuilder` (580 lines) renders columns, predicates, order by and the keyset predicate; `SqlQueryEngine` and `SqlMutationEngine` run GraphQL and REST through shared query structures | Per database 4 classes: `PostgresQueryBuilder` (351 lines), `MySqlQueryBuilder` (425), `MsSqlQueryBuilder` (783), plus `*QueryExecutor`, `*DbExceptionParser`, `*MetadataProvider` | Shared base builder with per-database statement builders; separate exception parser per database; keyset algorithm (already in [05](05-cursor-pagination.md)) | `ISqlMetadataProvider` mixes catalog reading with GraphQL field names and the OData parser; we keep `ISchemaReader` free of protocol names. Per-database builders are large because DAB shapes JSON in SQL and joins related entities; we are single-table and shape responses in code |
| SqlKata QueryBuilder (MIT; NuGet 4.0.1 published 2025-02-01; `main` refactored 2026-10-20, not released; 181 open issues; targets net8.0) | `Compiler.cs` (1094 lines) builds SQL from a fluent `Query` object | `FirebirdCompiler` 146 lines, `PostgresCompiler` 68, `MySqlCompiler` 119, `SqlServerCompiler` 188, `OracleCompiler` 205 | Confirms that the per-dialect delta is small; Firebird facts such as `RDB$DATABASE` as the dummy table | See the decision below |

## Decision: own base generator, not SqlKata

| Criterion | Own base generator + `ISqlSyntax` | SqlKata 4.0.1 |
|---|---|---|
| RETURNING / OUTPUT for writes | Designed in (`WriteForm`) | Not supported; only a second statement for the last id (`LastId`) |
| Upsert | Designed in | Not supported |
| Keyset predicate | Base generator (DAB algorithm) | Not provided; would be hand-built in raw SQL |
| SQL Anywhere | One small pack | No compiler; a custom one is needed anyway |
| Firebird multi-row insert | Explicit form per version | Rewrites generated SQL with `Regex.Replace` into `SELECT … FROM RDB$DATABASE UNION ALL` |
| Release state | Ours | Last release Feb 2025; the October 2026 refactor is unreleased |
| Extra layer | QueryIR → SQL | QueryIR → SqlKata `Query` → SQL, a second query model to keep in sync |

**Recommendation:** write the base generator ourselves. The IR is one table with a bounded filter tree, so the base generator is small, and each dialect pack holds only the rows of the table above. SqlKata and DAB remain references for dialect facts.

## Testing at the seams

| Seam | Test | Database needed |
|---|---|---|
| Translator | GraphQL / OData request → expected `QueryIR` (once, not per dialect) | No |
| Validator | `QueryIR` + snapshot + policy → valid or exact error code | No |
| Base generator | `QueryIR` → SQL with a fake `ISqlSyntax` (shows which parts come from the pack) | No |
| Dialect pack | Golden: `QueryIR` → exact SQL + parameters for this dialect, per version variant; catalog SQL text; native type → `ScalarType`; driver error number → gateway code | No |
| Protocol through pack | A small set per dialect: GraphQL and OData request → exact SQL, proving the pieces fit | No |
| Executor | Scripted `DbConnection` / `DbCommand` doubles and `FakeTimeProvider`: request budget, `Limit+1`, transaction by statement role, error mapping | No |
| Pipeline | `QueryPipeline` with `FakeDialectPack`; golden cases discovered by folder (`goldens/<pack>/`) through `GoldenSuite<TPack>` | No |
| Real database | Opt-in `[Trait("Category","RealDb")]`, only on a DevOps-provided database the user designates, with cleanup ([spine testing policy](../arch-data-gateway.md#testing-policy-decisions-n4-and-o2)) | Yes, opt-in |

Golden root (one for the whole gateway, 2026-12-14): every golden file lives under `gateway/tests/goldens/`, which each test project copies to its output. Core goldens use `core/queryir/`, `core/sql-read/` and `core/sql-write/`; the fake pack uses `fake/`; each dialect pack uses `<pack>/`; shared snapshots use `fixtures/` (the core fixture is `fixtures/sales-snapshot.json`). A golden case's `snapshot` path is relative to this root. The file formats and the shared test seams are in [13a](13-core-pipeline-contracts.md#shared-test-seams).

## Plan impact (Decision P1)

| Today | After approval |
|---|---|
| R4 story 1 "QueryIR + validator + registry", R5 story 1 "read-compiler contract", R6 stories 1–3 pipelines, spread over three epics | One **core pipeline** epic, first: neutral contracts above, translators, validator, base generator, executor, golden harness, a fake dialect pack that runs the pipeline end to end |
| 8 dialect epics × 5 stories split by protocol (40 stories) | One **dialect pack** epic per dialect (release 1: PostgreSQL, the reference, then Firebird, Decision Z3; the other packs are roadmap), about 4 stories each: connect (`IConnectionProvider`, `DetectAsync`), Analyze (`ISchemaReader`, `ITypeMapper`), reads (`ISqlSyntax` read parts), writes (`ISqlSyntax` write and upsert forms, `IErrorMapper`) |
| `IDialect` in [02](02-query-ir-and-dialects.md#dialect-compiler-contract) | Replaced by this document; 02 keeps QueryIR, validator rules, binding and upsert contract |
| `Beehexa.Rdbms.Dialects.*` projects ([09](09-structure-fsd-ddd.md)) | Unchanged layout; each project implements one `IDialectPack` |

Applied to the plan on 2026-12-14: the [core pipeline epic](../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) (8 stories) took R4 story 1, R5 story 1, R6 story 3 and the contract parts of R6 stories 1–2; R4–R6 keep the endpoint and feature stories; each dialect epic is now a dialect pack epic with Connect, Analyze, Read SQL, and Write SQL and errors stories; the former R3.1 epic was folded into the packs' Connect stories, and R3 story 1 became the neutral "Test a connection string" ([spine delivery slices](../arch-data-gateway.md#delivery-slices)).

Revised 2026-12-14 by Decision Z4 (UI/UX and functionality first) and Decision Z3 (architecture first, then dialects). This document and [13a](13-core-pipeline-contracts.md) are the design that comes first: the neutral contracts and the dialect pack extension contract are settled here before any dialect work (contracts-first, Decision P6). The code of the core pipeline is then built inside the UI-visible slices that first use it, each on the PostgreSQL reference pack: U3 (contracts, dialect pack interfaces, registry, connection open and classification, with the PostgreSQL Connect sheet), U5 (validator, GraphQL and OData translators, base read generator, golden harness, with the playground's dry-run SQL preview), U6 (read execution, with real reads and Next page) and U7 (base write and upsert generator, write execution, with playground writes). `FakeDialectPack` and the fake `ISqlSyntax` stay unit-test seams that isolate the core from any dialect; no slice is accepted on the fake pack. Firebird is the second pack on the same contracts (U9). Slice list: [spine delivery slices](../arch-data-gateway.md#delivery-slices).

## Open items

- `ISqlSyntax.SyntaxFor(ServerInfo)` covers version variants (SQL Server 2008 vs 2012+, Firebird 3/4 vs 5, MariaDB vs MySQL). Each dialect pack story lists its variants from the official reference.
- Response shaping for writes when the engine has no `RETURNING`: the base generator emits key-capture and read-back statements that the executor runs in the same transaction (`ReadStrategy.ReselectByKey`, core story 6); each pack's Write SQL story confirms its strategy. SQL Server always uses `OUTPUT … INTO @out` (table above), which also works on tables with enabled triggers.

## Notes

Contract changes made while refining the [core pipeline epic](../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) (2026-12-14). Each change is owned by the named story.

| Change | Why | Story |
|---|---|---|
| `IQueryTranslator.Translate` takes a `TranslationContext` (snapshot, entity name map, connection id, request options, cursor codec) instead of the snapshot alone | Translation needs the GraphQL/OData entity names, the page-size and cursor-column headers and the cursor codec to decode `after` / `$skiptoken` | 1, 3, 4 |
| `ISqlGenerator.Generate` returns `Result<CompiledCommand>` | `too-many-parameters` depends on the rendered statement, so the generator reports it (02 validator rule moved) | 1, 5, 6 |
| `CompiledCommand` holds `Statements` with roles, `Operation`, `Table` and `FetchRows`; `Sql` and `Parameters` stay as the Main statement | Count, `ReselectByKey` and per-row inserts need more than one statement; `FetchRows` replaces the executor's `limit` argument | 1, 5, 6 |
| `SqlParameterValue.Native` is a `NativeColumnType` instead of a `NativeType` string | Binding needs length, precision and scale, not only the name | 1 |
| `ICommandExecutor` returns `Result<…>` and has no `limit` parameter; `ConnectionHandle` carries id, pack and policy, never a connection string | Driver errors become registry codes without exceptions; the row cap is in the command; INV-2 | 1, 7 |
| `ISqlSyntax` gains `ParameterStyle` and `LikeEscape`, both with defaults | SQL Anywhere uses positional `?`; LIKE escape characters differ per engine (SQL Server `[`, MySQL backslash in literals) | 1, 5 |
| `ITypeMapper` gains `Bind` and `Read` with defaults | Big decimals and engine-specific types must bind and read correctly without a second mapping layer | 1, 7 |
| `IErrorMapper` gains `MapExecution` (default `null` → `database-error`); `Map` stays connect phase. The comment no longer names `unique-violation`, which is not a registry code | The refined Connect stories already implement `Map`; execution errors arrive with each pack's Write SQL and errors story | 1, 7 |
| `IDialectPack` gains `Parts` | The registry answers `dialect-read-not-available` / `dialect-write-not-available` from what the pack has shipped | 1 |
| `KeyPredicate` removed from QueryIR (02); `Operation` gains `Upsert` | OData key writes become an equality `Where`; upsert is its own operation | 1, 4 |
| The parser packages `beehexa.graphql.query_parser` and `beehexa.odata.query_parser` are not published (nuget.org and the HexaSync feed searched 2026-12-14) | The translators are our own projects `Beehexa.Rdbms.GraphQL` (GraphQL-Parser 9.5.1) and `Beehexa.Rdbms.OData` (Microsoft.OData.Core 9.1.0, `ODataUriParser`) | 3, 4 |
| New: `IQueryPipeline<TRequest>` / `QueryPipeline`, `FakeDialectPack`, `GoldenSuite<TPack>` | One place wires the steps and the dry-run stop; packs add goldens by folder | 7, 8 |

Decision: 2026-12-14 (P1 consolidation). Changes requested by the dialect pack refinements and the R3–R7 refinements, applied in one pass. Every member added here has a default, so a pack overrides only what its engine needs.

| Change | Why | Story |
|---|---|---|
| `ITypeMapper.Supports(NativeColumnType)`, default true | An unmapped native type becomes an `Unsupported` snapshot column (hidden from SDL, CSDL and queries, listed by analyze; [06](06-analyze-and-annotations.md#hidden-rules)) instead of an exception | 1; R4 story 3 |
| `ITypeMapper.PrepareCommand(DbCommand, CompiledStatement)`, default no-op, called after binding | PostgreSQL reads big `numeric` as text through `NpgsqlCommand.UnknownResultTypeList` | 1, 7 |
| `ISqlSyntax.ProjectColumn`, default the quoted name | SQL-side cast for a value no driver getter can read (SQL Anywhere `numeric(p > 28)` if `GetValue` overflows). Packs try a `Read` override with driver getters first (Firebird `INT128`, `DECFLOAT`) | 1, 5 |
| Optional `RawTable.Comment`, `RawTable.RowEstimate`, `RawColumn.Comment` | 06 `DbComment` and `RowEstimate` (SQL Server `MS_Description`, PostgreSQL comments, Firebird `RDB$DESCRIPTION`, SQL Anywhere `REMARKS`) | 1; R4 story 3 |
| `ErrorCodes` for `unique-violation`, `foreign-key-violation`, `not-null-violation`, `check-violation`, `identity-override-denied`, `connect-timeout`, `connect-driver-error`, `introspection-permission-denied` (`mcp-key-not-found` is roadmap with MCP, Decision Z2, and not a release-1 constant); `HttpStatus` returns `int?` | The registry ([10](10-minimal-api-catalog.md#error-code-registry)) already had the violation codes; the packs need the constants | 1 |
| `ReturningTypes` on the four write shapes, from `QueryIR.Select[i].Native`; `WriteStatement.ReturnsRows` | SQL Server declares `@out` with native types; Firebird 3/4 singleton `RETURNING` and SQL Anywhere need one row-returning statement per inserted row | 1, 6, 7 |
| `IConnectionProvider.ClearPool`, default no-op | R3 retries a connect-category failure once after clearing the pool (PostgreSQL) | 1; R3 |
| `IConnectionProvider.Complete`, default unchanged | MySqlConnector does not read `sql_mode`; the MySQL pack sets `No Backslash Escapes` from the detected `NO_BACKSLASH_ESCAPES`, so no blocking registry code is needed | 1; R3 |
| `ISqlSyntax.CountExpression`, default `COUNT(*)` | SQL Server `COUNT_BIG(*)` above 2,147,483,647 rows | 1, 5 |
| `ISqlSyntax.StartsWith`, default null | Optional Firebird `STARTING WITH` (index use) | 1, 5 |
| Fingerprint: the pack folds with the shared `CatalogFingerprint.Fold` after `SchemaScopeMatcher`; `FingerprintAsync` returns the `sha256:…` string | One fold and one matcher for analyze, drift and every pack ([12](12-background-jobs.md#cheap-queries-per-dialect)) | 1; R4 |
| `ISchemaReader` takes `ServerInfo`; `HealthCheckSql` (default `SELECT 1`); `SchemaScope.IncludeViews` | Version-specific catalog SQL (Firebird 5 `RDB$CONDITION_BLR`, `CRYPT_HASH` from 4.0); the 12 health check; views on or off | 1; R4 |
| `IErrorMapper.MapOther(Exception, ErrorPhase)` and `SqlStateOf(DbException)` | SAP SQL Anywhere Core v2.1 `SAException` may not derive from `DbException`; Firebird exposes `FbException.SQLSTATE` | 1, 7 |
| `NativeColumnType.IsLob` | A LOB or text BLOB order column returns `cursor-column-type`, as the registry meaning already says | 1, 2 |
| `Capabilities.MaxLikePatternBytes` | SQL Anywhere documents LIKE patterns up to 126 bytes; the generator returns `query-too-complex` | 1, 5 |
| `KeysetOrderResolver` skips a unique key with no columns | MySQL functional indexes have no column list ([05](05-cursor-pagination.md#tie-breaker-and-uniqueness)) | 1 |
| Executor: `DbCommand.CommandTimeout` is advisory; the per-statement budget token is authoritative | SAP SQL Anywhere `SACommand.CommandTimeout` is "not supported"; cancellation always goes through the token | 7 |
| Executor classification adds: `OperationCanceledException` from `OpenAsync` with the request token alive → `connect-timeout`; from a statement with neither token cancelled → `statement-timeout` (Firebird 4.0+ server statement timeout); a `GatewayException` from `Bind`/`Read` → its error; any other exception → `MapOther`, else `connect-driver-error` / `database-error` | Never an unhandled 500 from a driver decode overflow or a provider exception type | 7 |
| Upsert affected rows are normalized to 1 per upserted row by the executor | MySQL and MariaDB report 2 for an update and 0 for an unchanged row | 7 |
| `LiteralGuard` accepts the pack's declared `LikeEscape.EscapeClause` and a per-pack digit allowance inside declared type text | `ESCAPE '\'`, `ESCAPE '|'`; SQL Server `DECLARE @out TABLE (… decimal(18,2))` | 5, 8 |
| `GoldenCase.Load(path)` public; golden `snapshot` paths relative to `gateway/tests/goldens/`; `GoldenSuite.Folder` accepts sub-paths | SQL Server 2008 parity reruns; MariaDB reuses MySQL goldens | 8 |
| An empty `LikeEscape.EscapeClause` renders nothing after the LIKE parameter | PostgreSQL needs no `ESCAPE` clause | 5 |

Decision: 2026-12-14 (Decision P3, user). Identity and generated primary keys in insert and upsert, every dialect: an omitted key is generated by the database; a supplied key is used as given. `ColumnInfo.IdentityAlways`, `Capabilities.IdentityOverride` (`None`, `OverridingSystemValue`, `IdentityInsert`) and `SuppliedIdentity` / `SuppliedIdentityAlways` on `InsertShape` and `UpsertShape` carry it (stories 1, 2, 6); the pack renders the override (dialect table above). A refused SQL Server `IDENTITY_INSERT` returns `identity-override-denied` (403). This replaces the proposal to answer `upsert-not-supported` for an identity primary key.

Decision: 2026-12-14 (Decision P4, user). Changes owned by core stories 1, 2 and 7 (the three write-cap rows are superseded by Decision P5 below; the `SuppliedKeyQuery` row is Decision P5 item 2):

| Change | Why | Story |
|---|---|---|
| `ConnectionPolicy` write caps `MaxInsertRows` and `MaxAffectedRows` (removed by P5, replaced by `Limits.MaxWriteRows`); `ErrorCodes.WriteLimitExceeded` (`write-limit-exceeded`, 400) | Write limit ([01 write limit](01-connections.md#write-limit-and-policy-limits-decision-p5)) | 1 |
| Validator rule V15: an insert with more rows than `Limits.MaxWriteRows` → `write-limit-exceeded`, extensions `limit` and `affected` (P5) | Rejected before any SQL is generated | 2 |
| Executor: for update, delete and upsert, the normalized affected-row count above `Limits.MaxWriteRows` → rollback, then `write-limit-exceeded`, extensions `limit` and `affected` (P5) | The count is known only inside the transaction; rollback keeps the database unchanged | 7 |
| `Capabilities.IdentityZeroGenerates` and the V5 zero check removed | A supplied `0` on MySQL and MariaDB follows the server's native behaviour; the generated key is returned as usual | 1, 2 |
| `WriteForm.SuppliedKeyQuery` (default null; accepted by Decision P5 item 2): with `ReselectByKey`, a per-row `CaptureKeys` bound to the supplied single-column identity key, then a key-bound `ReadBack` | A read-back by the supplied value misses the row when the engine generated a key for it (MySQL and MariaDB `0`) | 1, 6 |
| `ICompiledSqlInspector` removed from the pipeline | It served only the SQL Safety plan, which is a separate plan for the legacy SQL endpoints (Decision Z1) | 7 |

Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). Changes owned by core stories 1, 2, 6 and 7:

| Change | Why | Story |
|---|---|---|
| `Limits.MaxWriteRows = 1000`, a core constant; `ConnectionPolicy` has no `MaxInsertRows` / `MaxAffectedRows` and no 10,000 `WriteRowsCeiling` | One fixed limit for every write; configurable caps and a ceiling are deferred | 1 |
| Validator rule V15 and the executor rollback compare with `Limits.MaxWriteRows`; ProblemDetails `limit` = 1,000 | Same behaviour as P4, without a policy lookup | 2, 7 |
| No pack needs a branch for more than 1,000 `VALUES` rows (`MaxValuesRows`); the SQL Server derived-table insert form is removed | An insert over 1,000 rows never reaches the generator | 6; SQL Server packs |
| `WriteForm.SuppliedKeyQuery` accepted (P5 item 2) | See the P4 table above | 1, 6 |

Decision: 2026-12-14 (Decision P3 clarification, user). An `UpsertShape` that omits a single-column identity primary key is rendered by the base generator with the pack's Insert form (`ISqlSyntax.Insert`), so the database generates the key and the insert's return strategy applies; the validator does not refuse it. An upsert that omits a non-identity primary key column stays `validation-failed` (stories 2 and 6).

Decision: 2026-12-14 (Decision P6, user; follows P1). This epic is sliced contracts-first: story 1 (neutral contracts, dialect pack interfaces, registry) comes before every story that needs dialect detail, and dialect detail arrives only through the dialect pack epics.

Decision: 2026-12-14 (Decisions Y16 and Y17, architect; PR review findings 4 and 5). `ISqlGenerator.Generate` receives the validated `TableInfo`, and `CompiledStatement` gains `KeyParameters` for the key-bound `Main` of a `ReselectByKey` update or delete; the contracts and reasons are in [13a](13-core-pipeline-contracts.md#notes).

Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). The core pipeline is still designed first and contracts-first; its code is built inside the visible slices U3, U5, U6 and U7 on the PostgreSQL reference pack, and the fake pack is a unit-test seam, never an acceptance surface (Decision Z4; see [Plan impact](#plan-impact-decision-p1)). The dialect pack table lists PostgreSQL (reference) and Firebird first as release 1; SQL Anywhere, MySQL / MariaDB and SQL Server columns are marked roadmap (Decision Z3); `DialectId` keeps the roadmap ids as reserved values. The `mcp-key-not-found` registry code added by the P1 consolidation is roadmap with MCP (Decision Z2); the pipeline sequence names MCP only as a roadmap caller. No pipeline contract changed.
