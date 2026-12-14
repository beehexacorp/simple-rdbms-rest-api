# 13a — Core pipeline contracts

**Answer first.** This companion of [13 — Core pipeline and dialect packs](13-core-pipeline-and-dialect-packs.md) holds the exact contracts of the core pipeline: the C# signatures, the records, the canonical JSON formats, the rendering and execution rules and the shared test seams that the [core pipeline epic](../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) builds and every dialect pack compiles against. 13 owns the pipeline shape, the dialect pack split and the reasons for each change (13 [Notes](13-core-pipeline-and-dialect-packs.md#notes)); [02 — QueryIR and dialects](02-query-ir-and-dialects.md) stays canonical for the validator rules, the binding rules, the upsert contract and execution; [05](05-cursor-pagination.md) stays canonical for the keyset and NULL rules. The content below was moved verbatim from the core stories on 2026-12-14 (validation finding "second spec"), with only the Decision P5 write limit and the Decision P3 clarification applied; the stories now keep only their EARS requirements and acceptance tables and link here. Error codes come from the [error-code registry](10-minimal-api-catalog.md#error-code-registry).

## Errors, results and limits

Owned by core story 1. All types are `public` in `Beehexa.Rdbms.Core`; the comments name their namespaces. Records with list members compare by reference, so tests compare them through the canonical JSON writers ([Canonical JSON and hashes](#canonical-json-and-hashes)).

```csharp
// Beehexa.Rdbms.Core.Errors
public sealed record GatewayError(string Code, string Message, string? Target = null,
    IReadOnlyDictionary<string, object?>? Extensions = null);           // Message is safe text: no value, no secret
public sealed class GatewayException(GatewayError error) : Exception(error.Message) { public GatewayError Error { get; } = error; }
public readonly record struct Result<T> {
    public bool IsSuccess { get; }  public T? Value { get; }  public GatewayError? Error { get; }
    public static Result<T> Ok(T value);  public static Result<T> Fail(GatewayError error);
    public static Result<T> Fail(string code, string message, string? target = null);
}
public static class ErrorCodes {                                       // one const per registry code that core, packs or endpoints emit
    public const string ValidationFailed = "validation-failed", DialectNotSupported = "dialect-not-supported",
        DialectReadNotAvailable = "dialect-read-not-available", DialectWriteNotAvailable = "dialect-write-not-available",
        UnknownTable = "unknown-table", UnknownColumn = "unknown-column", UnknownEntity = "unknown-entity",
        KeyNotFound = "key-not-found", TypeMismatch = "type-mismatch", UseIsNull = "use-is-null",
        EmptyInList = "empty-in-list", QueryTooComplex = "query-too-complex", TooManyParameters = "too-many-parameters",
        OneRootFieldOnly = "one-root-field-only", SyntaxError = "syntax-error", FilterNotSupported = "filter-not-supported",
        OptionNotSupported = "option-not-supported", SkipNotSupported = "skip-not-supported",
        PageSizeExceeded = "page-size-exceeded", CountDisabled = "count-disabled", CursorInvalid = "cursor-invalid",
        CursorOrderMismatch = "cursor-order-mismatch", CursorStaleSchema = "cursor-stale-schema",
        CursorExpired = "cursor-expired", CursorRequiresUniqueKey = "cursor-requires-unique-key",
        CursorColumnType = "cursor-column-type", OrderByInvalid = "orderby-invalid", TableReadOnly = "table-read-only",
        WritesDisabled = "writes-disabled", UnboundedWrite = "unbounded-write", UpsertNotSupported = "upsert-not-supported",
        UpsertAmbiguousKey = "upsert-ambiguous-key", SchemaDrift = "schema-drift", StatementTimeout = "statement-timeout",
        DatabaseError = "database-error", UniqueViolation = "unique-violation", ForeignKeyViolation = "foreign-key-violation",
        NotNullViolation = "not-null-violation", CheckViolation = "check-violation",
        IdentityOverrideDenied = "identity-override-denied", ConnectTimeout = "connect-timeout",
        ConnectDriverError = "connect-driver-error", IntrospectionPermissionDenied = "introspection-permission-denied",
        WriteLimitExceeded = "write-limit-exceeded";
    // Roadmap (Decision Z2): McpKeyNotFound = "mcp-key-not-found" returns with MCP agent access; release 1 does not declare it
    public static int? HttpStatus(string code);                        // the registry status of 10; null for run errors and condition reasons; unknown code → 500
}

// Beehexa.Rdbms.Core.Limits — R1 story 1 defines the shared request limits (GatewayLimits); core owns Limits.MaxWriteRows
public static class GatewayLimits { public const int MaxPageSize = 1000; public const int CommandTimeoutSeconds = 30;
    public const int ConnectTimeoutSeconds = 10;
    public const int DefaultPageSize = 50; public const int MaxFilterNodes = 100; public const int MaxInValues = 500; }
// Limits is owned by core story 1 (Decision P5; 01 write limit): one fixed limit for every insert, update, delete and upsert
public static class Limits { public const int MaxWriteRows = 1000; }
```

`ErrorCodes.HttpStatus` equals the registry status of [10](10-minimal-api-catalog.md#error-code-registry): `dialect-read-not-available` 501, `dialect-write-not-available` 501, `table-read-only` 405, `writes-disabled` 403, `identity-override-denied` 403, `statement-timeout` 504, `database-error` 502, `schema-drift` 409, `cursor-stale-schema` 409, `unique-violation` 409, `foreign-key-violation` 409, `unknown-entity` 404, `key-not-found` 404, `write-limit-exceeded` 400, `connect-timeout` 422, `connect-driver-error` 422, `introspection-permission-denied` null (run error), and 400 for every other listed code (`not-null-violation` and `check-violation` included). The roadmap code `mcp-key-not-found` (404) is not a release-1 constant; it joins this list when MCP agent access returns from the roadmap (Decision Z2).

## Schema read model and catalog types

Owned by core story 1. Building, hashing and storing snapshots stay in R4 story 3.

```csharp
// Beehexa.Rdbms.Core.Schema
public enum ScalarType { String, Int16, Int32, Int64, Decimal, BigDecimal, Single, Double, Boolean,
                         Date, DateTime, DateTimeOffset, Time, Guid, Binary, Json, Xml }
public sealed record NativeColumnType(string Name, int? Length, int? Precision, int? Scale, string Display,
    bool IsLob = false);                                                // pack data; core never interprets Name. IsLob: set by the pack (BLOB, text BLOB, CLOB, long varchar …); never an order or cursor column
public enum TableKind { Table, View }
public sealed record ColumnInfo(string Name, ScalarType Type, NativeColumnType Native, bool Nullable,
    bool IsIdentity, bool IsComputed, bool Hidden, bool Unsupported,
    bool IdentityAlways = false);                                       // IdentityAlways: GENERATED ALWAYS identity (PostgreSQL, Firebird 4+); false for BY DEFAULT, IDENTITY, AUTO_INCREMENT, AUTOINCREMENT
public sealed record UniqueKeyInfo(string Name, IReadOnlyList<string> Columns, bool AllColumnsNotNull);
public sealed record TableInfo(string Schema, string Name, bool IsDefaultSchema, TableKind Kind,
    IReadOnlyList<ColumnInfo> Columns, IReadOnlyList<string> PrimaryKey, IReadOnlyList<UniqueKeyInfo> UniqueKeys, bool Hidden,
    bool TransactionalWrites = true)                                    // false: the storage engine cannot roll back a write (MySQL/MariaDB MyISAM, Aria, MEMORY …; Decision Y18)
{ public string QualifiedName => Schema.Length == 0 ? Name : $"{Schema}.{Name}"; public ColumnInfo? Column(string name); }
public sealed record SchemaSnapshot(string ConnectionId, int Version, string Hash, IReadOnlyList<TableInfo> Tables)
{ public TableInfo? Table(string schema, string name); }
public sealed record SchemaScope(IReadOnlyList<string> Include, IReadOnlyList<string> Exclude, bool IncludeViews = true);
public static class SchemaScopeMatcher {                              // the one matcher for analyze (R4 story 3), every pack's ReadAsync/FingerprintAsync and drift
    public static bool Includes(SchemaScope scope, string schema, string name, TableKind kind);
}   // pattern "schema.name" or "name" (any schema); '*' matches any run of characters; ordinal ignore-case;
    // empty Include = everything; Exclude wins over Include; a View is dropped when IncludeViews is false
public static class CatalogFingerprint {                              // the 12 fold; packs fold inside FingerprintAsync with it
    public static string RowHash(string rowText);                     // lower-case hex SHA-256 of UTF-8(rowText), for packs that hash rows in the gateway
    public static string Fold(IEnumerable<string> rows);              // "sha256:" + lower-case hex SHA-256(UTF-8(string.Join("\n", rows))), rows in query order
}
public sealed record RawCatalog(IReadOnlyList<RawTable> Tables);
public sealed record RawTable(string Schema, string Name, bool IsDefaultSchema, TableKind Kind, IReadOnlyList<RawColumn> Columns,
    IReadOnlyList<string> PrimaryKey, IReadOnlyList<RawIndex> UniqueIndexes, IReadOnlyList<RawForeignKey> ForeignKeys,
    string? Comment = null, long? RowEstimate = null,                 // optional: catalog comment (MS_Description, COMMENT ON, RDB$DESCRIPTION, REMARKS) and row estimate; null when the engine has none
    bool TransactionalWrites = true);                                  // set by the pack from the catalog; analyze copies it to TableInfo (Decision Y18)
public sealed record RawColumn(string Name, int Ordinal, NativeColumnType Native, bool Nullable, bool IsIdentity, bool IsComputed,
    string? Comment = null, bool IdentityAlways = false);
public sealed record RawIndex(string Name, IReadOnlyList<string> Columns);
public sealed record RawForeignKey(string Name, IReadOnlyList<string> Columns, string RefSchema, string RefTable, IReadOnlyList<string> RefColumns);
```

`SchemaScopeMatcher.Includes` is the only include, exclude and views matcher: analyze (R4 story 3), every pack's `ReadAsync` and `FingerprintAsync`, and the drift job call it. `CatalogFingerprint.Fold` is the only fold of [12 fingerprint rules](12-background-jobs.md#cheap-queries-per-dialect): each pack folds inside `FingerprintAsync` and returns the `sha256:…` value, and R4 compares values without re-folding. Each pack's `ISchemaReader` sets `TableInfo.IsDefaultSchema` (`public`, `dbo`, or the connecting user's owner on SQL Anywhere); Firebird has no schema, so `Schema = ""`.

## QueryIR

Owned by core story 1. It refines the [02 QueryIR](02-query-ir-and-dialects.md#queryir-c-like-pseudocode) sketch: `KeyPredicate` is removed (an OData key-addressed write is a `Where` on the primary key, so equivalent GraphQL and OData requests give equal IR), `Operation.Upsert` is an operation (Decision N), and `PagingMode` and `TotalCap` are added.

```csharp
// Beehexa.Rdbms.Core.Query — QueryIR
public enum Operation { Select, Insert, Update, Delete, Upsert }
public enum SortDir { Asc, Desc }
public enum NullsOrder { First, Last }
public enum CmpOp { Eq, Ne, Gt, Ge, Lt, Le }
public enum LikeKind { Contains, StartsWith, EndsWith }
public enum PagingMode { Keyset, DeclaredKeyset, SinglePage }      // 05 rules 2–3, 4, 5
public sealed record TableRef(string Schema, string Name, string SnapshotHash);
public sealed record ColumnRef(string Name, ScalarType Type, NativeColumnType Native, bool Nullable);
public sealed record Value(object? Raw, ScalarType Type) { public override string ToString() => $"Value({Type})"; }
public sealed record OrderItem(ColumnRef Column, SortDir Dir, NullsOrder Nulls);
public sealed record CursorPosition(IReadOnlyList<Value> Values);   // aligned with QueryIR.OrderBy; Raw null = NULL key
public abstract record FilterNode;
public sealed record And(IReadOnlyList<FilterNode> Items) : FilterNode;
public sealed record Or(IReadOnlyList<FilterNode> Items) : FilterNode;
public sealed record Not(FilterNode Item) : FilterNode;
public sealed record Compare(ColumnRef Col, CmpOp Op, Value Val) : FilterNode;
public sealed record In(ColumnRef Col, IReadOnlyList<Value> Vals, bool Negate) : FilterNode;
public sealed record IsNull(ColumnRef Col, bool Negate) : FilterNode;
public sealed record Like(ColumnRef Col, LikeKind Kind, Value Val, bool Negate) : FilterNode; // Val = unescaped user text
public sealed record QueryIR(
    Operation Op, TableRef Table,
    IReadOnlyList<ColumnRef> Select,                                  // projection; RETURNING / read-back for writes; empty = none
    FilterNode? Where,                                                // normalized (FilterNormalizer)
    IReadOnlyList<OrderItem> OrderBy,                                 // final keyset order incl. tie-breaker; empty for writes
    CursorPosition? After, int Limit,                                 // Limit = page size; generator fetches min(Limit, TotalCap ?? Limit) + 1
    int? TotalCap, PagingMode Paging,                                 // TotalCap = OData $top (remaining); null for GraphQL
    IReadOnlyList<IReadOnlyDictionary<ColumnRef, Value>> Rows,       // Insert (≥ 1), Upsert (exactly 1); empty otherwise
    IReadOnlyDictionary<ColumnRef, Value>? Set,                       // Update
    bool IncludeTotalCount);
public static class FilterNormalizer { public static FilterNode? Normalize(FilterNode? node); } // flatten nested And/Or, unwrap single-item And/Or, keep order
```

## Entity naming

Owned by core story 1. `EntityNaming.Build(snapshot)` produces one `EntityNameMap`, used by both translators and by R4's SDL and CSDL ([03 SDL generation](03-graphql.md#sdl-generation-from-snapshot)). The SDL builder, the EDM builder and both translators take every entity, field and generated type name from this map, so generation and translation use the same mapping (Decision Y15).

```csharp
// Beehexa.Rdbms.Core.Naming
public sealed record EntityName(string Entity, string MutationSuffix, TableInfo Table, IReadOnlyDictionary<string, ColumnInfo> Fields);
public sealed class EntityNameMap {
    public EntityName? ByEntity(string entity);                       // ordinal, case-sensitive
    public EntityName? ByMutationSuffix(string suffix);
    public EntityName ByTable(TableInfo table);
    public string FieldOf(TableInfo table, string column);
}
public static class EntityNaming { public static EntityNameMap Build(SchemaSnapshot snapshot); }
```

| Rule | Result |
|---|---|
| Entity name | The lower-case `Name`, or `Schema_Name` when the engine has schemas and the table is not in the default schema |
| Characters | Every character outside `[a-z0-9_]` becomes `_`; a leading digit, or a leading `__` (reserved for introspection by the [GraphQL spec, October 2021, §2.1.9 Names](https://spec.graphql.org/October2021/#sec-Names)), gets the prefix `t_` (`2024data` → `t_2024data`, `__row_id` → `t___row_id`). Escaping runs before collision resolution |
| Generated type names | Each entity `e` also owns the generated GraphQL type names `e_edge`, `e_connection`, `e_filter_input`, `e_orderBy_input`, `e_create_input`, `e_update_input`, `e_upsert_input` and `e_mutation_result` ([03](03-graphql.md#sdl-generation-from-snapshot)). The shared names (`Query`, `Mutation`, `PageInfo`, `OrderBy`, the `…FilterInput` inputs and the custom scalars) contain an upper-case letter, so no entity name can equal them |
| Collisions | In snapshot order (tables ordered by schema, then name, using ordinal comparison), a candidate entity name is taken when it equals an entity or generated type name already allocated, or when one of its own generated type names does; a taken candidate gets the suffix `_2`, `_3`, … until neither holds (`orders` allocates `orders_edge`, so a later table `orders_edge` becomes `orders_edge_2`) |
| Columns | The same rules within their table; `and` and `or` are allocated first in every table, because the filter input type uses them as combinators, so a column named `or` becomes `or_2` |
| Mutation suffix | The PascalCase of the entity name split on `_` (`sales_order_lines` → `SalesOrderLines`); a collision gets the suffix `_2`. Mutation field names are `create`, `update`, `delete` or `upsert` followed by the suffix |
| Hidden | Hidden tables and hidden or unsupported columns get no name |

## Keyset order, values, cursor port and translation context

Owned by core story 1.

```csharp
// Beehexa.Rdbms.Core.Query — order, values, cursor port, translation context
public sealed record RequestedOrder(string Column, SortDir Dir);
public sealed record OrderResolution(IReadOnlyList<OrderItem> Order, PagingMode Mode);
public static class KeysetOrderResolver {
    public static Result<OrderResolution> Resolve(TableInfo table, IReadOnlyList<RequestedOrder> requested, bool declaredByHeader);
}
public static class ScalarValues { public static Result<Value> Convert(object? raw, ColumnInfo column); public static Type ClrTypeOf(ScalarType t); }
public sealed record CursorBinding(string ConnectionId, string Table, IReadOnlyList<OrderItem> Order, string FilterHash, string SnapshotHash);
public interface ICursorCodec {                                       // implemented by R5 story 3; test double here
    Result<CursorPosition> Decode(string token, CursorBinding expected); // cursor-invalid | cursor-stale-schema | cursor-expired
    string Encode(CursorBinding binding, IReadOnlyList<object?> lastRowOrderValues);
}
public sealed record RequestOptions(IReadOnlyList<string>? CursorColumnsHeader, int? PageSizeHeader, int DefaultPageSize);
public sealed record TranslationContext(SchemaSnapshot Snapshot, EntityNameMap Names, string ConnectionId,
    RequestOptions Options, ICursorCodec Cursors);
```

`KeysetOrderResolver.Resolve` applies [05 tie-breaker and uniqueness](05-cursor-pagination.md#tie-breaker-and-uniqueness) rules 1–6 and returns the final `OrderBy` and the `PagingMode`. A unique key with an empty column list (a functional or expression index) is skipped when choosing the tie-breaker. An order column whose type is Binary, Json or Xml, or whose `NativeColumnType.IsLob` is true, returns `cursor-column-type`. `NullsOrder` is `Last` for ASC and `First` for DESC ([05 NULL handling](05-cursor-pagination.md#null-handling)).

Cursor codec before U6 (architect r16, 2026-12-14). The signed codec of [05 token format](05-cursor-pagination.md#token-format) ships with U6 story 22.4. Until then the U5 composition root binds `ICursorCodec` to a codec whose `Decode` returns `cursor-invalid` for every token and whose `Encode` is never called, because a dry run issues no `endCursor` or `@odata.nextLink`. So a U5 dry run that carries `after` or `$skiptoken` answers 400 `cursor-invalid`, which is also what the signed codec answers for any token a client can hold before U6: no endpoint has issued one, so its signature cannot verify ([05 invalidation rules](05-cursor-pagination.md#invalidation-rules), first row). Story 22.4 replaces the binding; from then on a dry run with a valid cursor previews the seek SQL. No new registry code.

`ScalarValues.Convert(raw, column)` converts a protocol value to the canonical CLR type of the column's `ScalarType` ([CLR types](#canonical-clr-types)), or returns `type-mismatch`. Accepted inputs are string, long, double, decimal, bool, `DateTimeOffset`, `DateOnly`, `TimeOnly`, `Guid`, `byte[]` and null.

## Neutral service contracts

Owned by core story 1; they refine the [13 sketch](13-core-pipeline-and-dialect-packs.md#neutral-contracts).

```csharp
// Beehexa.Rdbms.Core.Pipeline — neutral service contracts
public interface IQueryTranslator<TRequest> { Result<QueryIR> Translate(TRequest request, TranslationContext context); }
public interface IQueryValidator { Result<QueryIR> Validate(QueryIR ir, SchemaSnapshot snapshot, ConnectionPolicy policy, Capabilities caps); }
public interface ISqlGenerator {                                     // table: the validated snapshot TableInfo of ir.Table (Decision Y16)
    Result<CompiledCommand> Generate(QueryIR ir, TableInfo table, ISqlSyntax syntax, Capabilities caps); } // too-many-parameters
public interface ICommandExecutor {
    Task<Result<ReadResult>>  QueryAsync(ConnectionHandle connection, CompiledCommand command, CancellationToken ct);
    Task<Result<WriteResult>> ExecuteAsync(ConnectionHandle connection, CompiledCommand command, CancellationToken ct);
}
public enum ReadStrategy { None, Returning, Output, ReselectByKey }
public enum StatementRole { Main, Count, CaptureKeys, ReadBefore, ReadBack }
public sealed record SqlParameterValue(string Name, object? Value, ScalarType Type, NativeColumnType Native)
{ public override string ToString() => $"{Name}:{Type}({Native.Display})"; }       // never prints Value (INV-19)
public sealed record CompiledStatement(StatementRole Role, string Sql, IReadOnlyList<SqlParameterValue> Parameters,
    IReadOnlyList<ColumnRef> ResultColumns, bool KeyBound = false,     // KeyBound: run once per captured key, binding it to the first k parameters
    IReadOnlyList<int>? KeyParameters = null);                         // KeyBound only: the parameter positions that receive the key values, in key order; null = the first k (Decision Y17)
public sealed record CompiledCommand(Operation Operation, string Table, IReadOnlyList<CompiledStatement> Statements,
    ReadStrategy ReturnStrategy, int? FetchRows, string StatementHash)
{
    public string Sql => Statements.First(s => s.Role == StatementRole.Main).Sql;                       // 13 compatibility
    public IReadOnlyList<SqlParameterValue> Parameters => Statements.First(s => s.Role == StatementRole.Main).Parameters;
}
public sealed record ReadResult(IReadOnlyList<ColumnRef> Columns, IReadOnlyList<object?[]> Rows, bool HasMore, long? TotalCount);
public sealed record WriteResult(int AffectedRows, IReadOnlyList<ColumnRef> Columns, IReadOnlyList<object?[]> Rows);
public sealed record ConnectionPolicy(int MaxPageSize, int TimeoutSeconds, bool AllowWrites, bool AllowCount); // ctor guards 1..1000 and 1..30 (INV-5, INV-7); no write-cap fields (Decision P5)
public sealed record ConnectionHandle(string ConnectionId, IDialectPack Pack, ConnectionPolicy Policy); // no connection string
public interface ITargetConnectionFactory {                           // implemented by R3 (decrypt in-process); fake in tests
    ValueTask<Result<DbConnection>> CreateAsync(string connectionId, IDialectPack pack, CancellationToken ct); // unopened; credentials-unreadable | connection-not-found
}
```

`SqlParameterValue.ToString()`, `Value.ToString()` and `ParsedConnectionString.ToString()` never print a value or a secret (INV-19).

## Dialect pack contract

Owned by core story 1; it refines the [13 sketch](13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code). Every member added after the 13 sketch has a default, so a pack that ships only its Connect story still compiles.

```csharp
// Beehexa.Rdbms.Core.Dialects — dialect pack contract
public readonly record struct DialectId(string Value) {
    public static readonly DialectId Firebird = new("firebird"), SqlAnywhere = new("sqlanywhere"), PostgreSql = new("postgresql"),
        MySql = new("mysql"), MariaDb = new("mariadb"), SqlServer = new("sqlserver"), Oracle = new("oracle");
    public static IReadOnlyList<DialectId> Scheduled { get; }          // release 1 in Decision Z3 order: PostgreSql, Firebird; the other ids are reserved for roadmap packs (Oracle set aside)
}
[Flags] public enum DialectParts { None = 0, Connect = 1, Analyze = 2, Read = 4, Write = 8 }
public enum PipelineOperation { Connect, Read, Write }
public enum LimitStyle { Limit, Top, FetchFirst, Rownum, First }
public enum SeekStyle { OrExpanded, RowValue }
public enum ReturningRows { None, Single, Multiple }
public sealed record Capabilities {                                   // JSON camelCase = connections.capabilities (01)
    public LimitStyle LimitStyle { get; init; }  public SeekStyle SeekStyle { get; init; }
    public bool SupportsReturning { get; init; } public ReturningRows ReturningRows { get; init; }
    public IReadOnlyList<string> ReturningOn { get; init; } = [];     // "insert", "update", "delete"
    public bool SupportsOutputClause { get; init; } public bool SupportsNullsOrdering { get; init; } public bool NullsSortLow { get; init; }
    public bool SupportsOffsetFetch { get; init; } public bool SupportsMerge { get; init; } public bool SupportsSequences { get; init; }
    public string IdentifierQuote { get; init; } = "\"\"";  public string ParameterPrefix { get; init; } = "@";
    public int MaxParameters { get; init; } = 2100;
    public string? ServerGeneration { get; init; }  public string? ServerNotice { get; init; }
    public IReadOnlyList<string> DisallowedFunctions { get; init; } = [];
    public bool? BindByName { get; init; }
    public bool UpsertMatchesAnyUniqueKey { get; init; }              // true on MySQL and MariaDB (02 upsert contract)
    public IdentityOverride IdentityOverride { get; init; }           // None: explicit identity values are accepted as written (MySQL, MariaDB, SQL Anywhere, Firebird 3);
                                                                      // OverridingSystemValue: PostgreSQL, Firebird 4+; IdentityInsert: SQL Server (Decision P3)
    public int? MaxLikePatternBytes { get; init; }                    // null = no limit; SQL Anywhere 126; checked by the base generator (story 5)
}
public sealed record ServerInfo(string ProductVersion, Version Version, Capabilities Capabilities);
public enum IdentityOverride { None, OverridingSystemValue, IdentityInsert } // how a supplied identity value is written (U1, Decision P3)
public sealed record ParsedConnectionString(string Canonical, string Redacted)
{ public override string ToString() => Redacted; }                    // Canonical holds the secret; never logged
public enum LimitPlacement { AfterSelectKeyword, End }                 // TOP n / FIRST n  vs  LIMIT n / FETCH FIRST n ROWS ONLY / ROWS n
public enum ParameterStyle { Named, Positional }
public sealed record LikeEscape(char EscapeChar, string EscapeClause, string SpecialChars); // SpecialChars includes EscapeChar
public sealed record RenderedParameter(int Index, string Marker);
public sealed record RenderedPredicate(string Sql, IReadOnlyList<int> ParameterIndexes); // indexes in text order
public sealed record SetClause(string Column, RenderedParameter Value);
// Returning: quoted names of QueryIR.Select; ReturningTypes[i] = QueryIR.Select[i].Native (same length; SQL Server DECLARE @out TABLE).
// SuppliedIdentity: quoted identity columns that the rows supply (the caller's value overrides generation, Decision P3);
// SuppliedIdentityAlways: one of them is GENERATED ALWAYS (IdentityAlways), so OverridingSystemValue packs must emit the clause.
public sealed record InsertShape(string Table, IReadOnlyList<string> Columns, IReadOnlyList<IReadOnlyList<RenderedParameter>> Rows,
    IReadOnlyList<string> Returning, IReadOnlyList<string> KeyColumns, bool KeyIsGenerated,
    IReadOnlyList<NativeColumnType> ReturningTypes, IReadOnlyList<string> SuppliedIdentity, bool SuppliedIdentityAlways);
public sealed record UpdateShape(string Table, IReadOnlyList<SetClause> Set, RenderedPredicate Where,
    IReadOnlyList<string> Returning, IReadOnlyList<string> KeyColumns, IReadOnlyList<NativeColumnType> ReturningTypes);
public sealed record DeleteShape(string Table, RenderedPredicate Where, IReadOnlyList<string> Returning, IReadOnlyList<string> KeyColumns,
    IReadOnlyList<NativeColumnType> ReturningTypes);
public sealed record UpsertShape(string Table, IReadOnlyList<string> Columns, IReadOnlyList<RenderedParameter> Values,
    IReadOnlyList<string> KeyColumns, IReadOnlyList<string> UpdateColumns, IReadOnlyList<string> Returning,
    IReadOnlyList<NativeColumnType> ReturningTypes, IReadOnlyList<string> SuppliedIdentity, bool SuppliedIdentityAlways);
public sealed record WriteStatement(string Sql, IReadOnlyList<int> ParameterOrder, // indexes into the shape's parameters, in text order
    bool ReturnsRows = true);                                          // for Returning/Output forms: false on a statement that returns no rows (e.g. a DECLARE)
public sealed record WriteForm(IReadOnlyList<WriteStatement> Statements, ReadStrategy ReturnStrategy, string? GeneratedKeyQuery = null,
    string? SuppliedKeyQuery = null);  // ReselectByKey only: SQL with the pack's marker for parameter 0, bound to a row's supplied single-column identity key;
                                       // returns the key actually stored (MySQL/MariaDB "SELECT IF(@p0, @p0, LAST_INSERT_ID())": a supplied 0 generates a key;
                                       // Decision P5 item 2 (2026-12-14), implementing P4 item 3)

public interface IDialectPack {
    DialectId Id { get; }
    DialectParts Parts { get; }                                        // what the pack has shipped; drives the registry codes
    IConnectionProvider Connections { get; }
    ISqlSyntax SyntaxFor(ServerInfo server);                           // version variants (SQL Server 2008 vs 2012+, Firebird 3/4 vs 5)
    ISchemaReader Schema { get; }
    ITypeMapper Types { get; }
    IErrorMapper Errors { get; }
}
public interface IConnectionProvider {
    DbProviderFactory Factory { get; }
    ParsedConnectionString Parse(string raw);                         // throws GatewayException(connection-string-invalid | connection-string-key-not-allowed)
    Task<ServerInfo> DetectAsync(DbConnection c, CancellationToken ct); // throws GatewayException(server-version-unsupported | server-dialect-mismatch)
    void ClearPool(DbConnection c) { }                                 // default no-op; R3 calls it once after a connect-category failure, then retries once
    ParsedConnectionString Complete(ParsedConnectionString parsed, DbConnection c, ServerInfo server) => parsed;
                                                                       // default unchanged; R3 calls it after DetectAsync, before the string is encrypted and stored
                                                                       // (MySQL sets "No Backslash Escapes" from the detected sql_mode)
}
public interface ISqlSyntax {
    string QuoteIdentifier(string name);
    string ParameterName(int index);                                   // SQL marker: "@p0", ":p0", "?"
    ParameterStyle ParameterStyle => ParameterStyle.Named;            // Positional: SqlParameterValue.Name = "p{index}", order = text order
    string LimitClause(int n, out LimitPlacement placement);
    string? NullsOrdering(SortDir dir, NullsOrder nulls);             // null → base generator emits a CASE sort key
    LikeEscape LikeEscape => new('\\', "ESCAPE '\\'", "\\%_");
    string? StartsWith(string column, string marker, bool negate) => null; // non-null (Firebird "col STARTING WITH p"): the base binds the raw text, no wildcard, no escape
    string CountExpression => "COUNT(*)";                             // SQL Server: "COUNT_BIG(*)"
    string ProjectColumn(string quoted, ColumnRef column) => quoted;  // result-column hook for reads, ReadBack and ReadBefore (e.g. a CAST for numeric beyond the driver's range); never used in WHERE or ORDER BY
    WriteForm Insert(InsertShape s);
    WriteForm Update(UpdateShape s);
    WriteForm Delete(DeleteShape s);
    WriteForm Upsert(UpsertShape s);
}
public interface ISchemaReader {
    Task<RawCatalog> ReadAsync(DbConnection c, ServerInfo server, SchemaScope scope, CancellationToken ct);       // version-specific catalog SQL; applies SchemaScopeMatcher
    Task<string> FingerprintAsync(DbConnection c, ServerInfo server, SchemaScope scope, CancellationToken ct);    // the pack runs its rows query, drops rows with SchemaScopeMatcher
                                                                                                                 // and returns CatalogFingerprint.Fold(rows): the pack folds, R4 only compares
    string HealthCheckSql => "SELECT 1";                               // the cheap query of the 12 health-check job; Firebird "SELECT 1 FROM RDB$DATABASE"
}
public interface ITypeMapper {
    bool Supports(NativeColumnType t) => true;                         // false → analyze marks the column Unsupported (R4 story 3, 06); ToScalar is then never called
    ScalarType ToScalar(NativeColumnType t);
    DbType ToDbType(ScalarType t, NativeColumnType t2);
    void Bind(DbParameter parameter, SqlParameterValue value)          // default: DbType = ToDbType, Size/Precision/Scale from Native, Value ?? DBNull
        => CoreTypeBinding.Bind(this, parameter, value);
    object? Read(DbDataReader reader, int ordinal, ColumnRef column)   // default: null for DBNull, BigDecimal as invariant string, else GetValue
        => CoreTypeBinding.Read(reader, ordinal, column);
    void PrepareCommand(DbCommand command, CompiledStatement statement) { } // default no-op; the executor calls it after binding, before execution
                                                                       // (PostgreSQL: NpgsqlCommand.UnknownResultTypeList for numeric beyond decimal)
}
public enum ErrorPhase { Connect, Execute }
public interface IErrorMapper {
    GatewayError Map(DbException e);                                   // connect phase (pack Connect story): connect-* codes
    GatewayError? MapExecution(DbException e) => null;                 // statements (pack Write SQL and errors story): schema-drift, unique-violation …; null → database-error
    GatewayError? MapOther(Exception e, ErrorPhase phase) => null;     // a provider exception that is not a DbException; null → connect-driver-error / database-error
    string? SqlStateOf(DbException e) => e.SqlState;                   // Firebird reads FbException.SQLSTATE (DbException.SqlState is not overridden)
}
```

| Optional member | Default |
|---|---|
| `ITypeMapper.Supports` | true |
| `ITypeMapper.PrepareCommand` | no-op |
| `IConnectionProvider.ClearPool` | no-op |
| `IConnectionProvider.Complete` | the parsed string unchanged |
| `ISqlSyntax.ParameterStyle`, `LikeEscape` | `Named`; `('\\', "ESCAPE '\\'", "\\%_")` |
| `ISqlSyntax.CountExpression` | `COUNT(*)` |
| `ISqlSyntax.StartsWith` | null (the base generator renders `LIKE`) |
| `ISqlSyntax.ProjectColumn` | the quoted name |
| `ISchemaReader.HealthCheckSql` | `SELECT 1` |
| `IErrorMapper.MapExecution`, `MapOther` | null |
| `IErrorMapper.SqlStateOf` | `DbException.SqlState` |
| `RawTable.Comment`, `RawTable.RowEstimate`, `RawColumn.Comment`, `NativeColumnType.IsLob`, `SchemaScope.IncludeViews`, `IdentityAlways`, `RawTable.TransactionalWrites` and `TableInfo.TransactionalWrites` | null, false or true as declared |

`Parse` and `DetectAsync` cannot return a `Result` under the 13 signatures, so a failure there throws `GatewayException` with a registry code, which the R3 endpoint turns into ProblemDetails. `IErrorMapper.Map` stays the connect-phase member that the Connect stories implement; `MapExecution` is implemented by each pack's Write SQL and errors story.

## Dialect registry

Owned by core story 1.

```csharp
public interface IDialectRegistry {
    Result<IDialectPack> Resolve(DialectId id, PipelineOperation operation);
    IReadOnlyList<IDialectPack> Registered { get; }
}
public sealed class DialectRegistry(IEnumerable<IDialectPack> packs) : IDialectRegistry; // duplicate Id → InvalidOperationException at construction
```

| Condition for `Resolve(id, operation)` | Result |
|---|---|
| A pack with the id is registered and its `Parts` hold the operation | The pack |
| No pack with the `Connect` part is registered for the id (in release 1 this includes the reserved roadmap ids `sqlanywhere`, `mysql`, `mariadb` and `sqlserver` until their packs return, `oracle` while Oracle is set aside, and unknown ids such as `db2`) | 400 `dialect-not-supported` |
| The pack lacks the `Read` part | 501 `dialect-read-not-available` |
| The pack lacks the `Write` part | 501 `dialect-write-not-available` |

When its roadmap pack returns, `sqlserver` serves both 2012+ and `serverGeneration=2008`, through `SyntaxFor(ServerInfo)`. A pack declares what it has shipped through `IDialectPack.Parts`, and the registry derives the three codes from it.

## Canonical JSON and hashes

Owned by core story 1.

```csharp
// Beehexa.Rdbms.Core.Json — canonical writers (golden format, hashes)
public static class QueryIrJson { public static string Write(QueryIR ir); public static string FilterHash(QueryIR ir); }
public static class CompiledCommandJson { public static string Write(CompiledCommand cmd, bool includeValues = true); } // dry run uses includeValues=false
```

- A statement's `keyParameters` array is written after `keyBound` only when `KeyParameters` is not null (Decision Y17).
- `QueryIrJson.FilterHash(ir)` is `"sha256:" + hex(SHA-256(UTF-8({"table":"<schema>.<name>","where":<where json or null>})))`.
- `CompiledCommand.StatementHash` is the lower-case hex SHA-256 of the UTF-8 SQL texts of all statements, joined with `\n`. It contains no parameter values.
- Core story 5 adds `QueryIrJson.Read` and core story 7 adds `CompiledCommandJson.Read` (test-only use) to load goldens.

### Canonical CLR types

The canonical CLR type per `ScalarType`, used by `ScalarValues`, the validator and the golden JSON:

| ScalarType | CLR | Accepted protocol inputs | Golden JSON |
|---|---|---|---|
| String, Json, Xml | `string` | string | string |
| Int16 / Int32 / Int64 | `short` / `int` / `long` | integer number or integer string; out of range → `type-mismatch` | number |
| Decimal | `decimal` | number or numeric string | string with trailing fractional zeros removed (`120.00` → `"120"`) |
| BigDecimal | `string` (validated numeric) | number or numeric string | string |
| Single / Double | `float` / `double` | number or numeric string | number (round-trip format) |
| Boolean | `bool` | `true` or `false` | `true` or `false` |
| Date | `DateOnly` | `yyyy-MM-dd` or `DateOnly` | `"2026-12-01"` |
| DateTime | `DateTime` (Kind Unspecified) | ISO 8601 without an offset, or with offset 0 (clock time kept); any other offset → `type-mismatch` | `"2026-12-01T00:00:00.0000000"` |
| DateTimeOffset | `DateTimeOffset` | ISO 8601 with an offset; no offset → `type-mismatch` | `"2026-12-01T00:00:00.0000000+00:00"` |
| Time | `TimeOnly` | `HH:mm:ss[.fffffff]` or `TimeOnly` | `"09:00:00.0000000"` |
| Guid | `Guid` | GUID string | `"D"` format |
| Binary | `byte[]` | base64 string | base64 |

### Canonical QueryIR JSON

The property order is fixed, columns appear by name, and each `Value` is written as `{"type":…,"value":…}`:

```json
{"op":"select","table":"sales.orders","snapshotHash":"sha256:fixture","select":["id","status","total","created_at"],
 "where":{"and":[{"in":{"col":"status","negate":false,"values":[{"type":"String","value":"open"},{"type":"String","value":"hold"}]}},
                 {"or":[{"cmp":{"col":"total","op":"gt","value":{"type":"Decimal","value":"100"}}},{"isNull":{"col":"customer_id","negate":false}}]}]},
 "orderBy":[{"col":"created_at","dir":"asc","nulls":"last"},{"col":"id","dir":"asc","nulls":"last"}],
 "after":null,"limit":2,"totalCap":null,"paging":"keyset","rows":[],"set":null,"includeTotalCount":false}
```

### Canonical CompiledCommand JSON

It is the golden expectation of every generator golden and every pack golden; `statementHash` is not part of goldens:

```json
{"operation":"select","table":"sales.orders","returnStrategy":"none","fetchRows":51,
 "statements":[{"role":"main","keyBound":false,"sql":"SELECT …",
   "parameters":[{"name":"$p0","type":"String","native":"varchar(20)","value":"open"}],
   "resultColumns":["id","status","total","created_at"]}]}
```

## Validator

Owned by core story 2. [02 validator rules](02-query-ir-and-dialects.md#validator-rules) and this table state the same rules V1–V15 in the same order (Decision Y5, user, 2026-12-14). The validator returns **one error per request**: the first failing rule, in this order, as one `GatewayError` (`Code`, a safe `Message`, `Target` = the column or table name); it never collects several errors.

```csharp
// Beehexa.Rdbms.Core.Pipeline
public sealed class QueryValidator : IQueryValidator
{
    public Result<QueryIR> Validate(QueryIR ir, SchemaSnapshot snapshot, ConnectionPolicy policy, Capabilities caps);
    public static int CountFilterNodes(FilterNode? node);   // every And, Or, Not, Compare, In, IsNull, Like counts 1
}
```

| # | Rule (applies to) | Code |
|---|---|---|
| V1 | `ir.Table` exists in the snapshot (schema + name) and is not hidden (all ops) | `unknown-table` |
| V2 | `ir.Op != Select` and `!policy.AllowWrites` | `writes-disabled` |
| V3 | Insert, Update or Delete on a view, a table without PK or a table whose `TransactionalWrites` is false → `table-read-only`; Upsert on any of them → `upsert-not-supported`. A write to a non-transactional table is refused before any SQL, because a rollback (P5 write limit, any failure) could not undo it (Decision Y18) | as named |
| V4 | Every column in `Select`, `Where`, `OrderBy`, `Rows`, `Set` exists in the table and is neither hidden nor unsupported; `ColumnRef.Type` equals the snapshot type | `unknown-column`; a type differing from the snapshot → `type-mismatch` |
| V5 | Write column rules: Insert has ≥ 1 row, rows are non-empty and all rows name the same columns; no computed column in Insert rows (an identity column may be supplied: its value overrides generation, Decision P3); Update `Set` is non-empty and holds no PK, identity or computed column; Upsert has exactly 1 row and no computed column, and holds every PK column with a non-null value, except a single-column identity PK, which it may omit (the generator then renders the Insert form; Decision P3 clarification, AD-28) | `validation-failed` |
| V6 | Every `Value.Type` equals its column type and `Value.Raw` is null or of the canonical CLR type ([CLR types](#canonical-clr-types)); Json or Xml columns only in `IsNull`; `Like` only on String columns (Decision Y6) | `type-mismatch` |
| V7 | `Compare` or an `In` item with a null value (Decision Y6) | `use-is-null` |
| V8 | `In` with zero values | `empty-in-list` |
| V9 | `CountFilterNodes(Where) > 100` or any `In` with more than 500 values | `query-too-complex` |
| V10 | Update or Delete with `Where == null`, from every QueryIR producer (GraphQL, and MCP when it returns from the roadmap; OData writes are key-addressed) | `unbounded-write` |
| V11 | Upsert, `caps.UpsertMatchesAnyUniqueKey` and the table has a unique key whose column set differs from the PK | `upsert-ambiguous-key` |
| V12 | Select: `Limit < 1` → `validation-failed`; `Limit > policy.MaxPageSize` (≤ 1,000 by construction) → `page-size-exceeded`; `TotalCap < 1` → `validation-failed` | as named |
| V13 | Select with `IncludeTotalCount` and `!policy.AllowCount` | `count-disabled` |
| V14 | Any `OrderBy` column of type Binary, Json or Xml, or with `NativeColumnType.IsLob` → `cursor-column-type`. Select with `After`: `Paging == SinglePage` → `cursor-requires-unique-key`; `After.Values.Count != OrderBy.Count` → `cursor-invalid` | as named |
| V15 | Insert with `Rows.Count > Limits.MaxWriteRows` (1,000; Decision P5); `Extensions` `limit` = 1,000 and `affected` = the number of rows | `write-limit-exceeded` |

The parameter count (`too-many-parameters`) and the LIKE pattern length (`query-too-complex` over `caps.MaxLikePatternBytes`) are checked by the base generator, because only the rendered statement knows them. The cursor signature and its binding to connection, filter and snapshot are checked by the cursor codec (R5 story 3), which the translators call. The validator is deterministic, opens no connection, reads only its inputs and never puts a value in `Message`.

## GraphQL translator

Owned by core story 3, in the project `Beehexa.Rdbms.GraphQL` (the package name `beehexa.graphql.query_parser` of [09](09-structure-fsd-ddd.md#monorepo-layout-decision-2026-12-12)). It supersedes `GraphQLQueryParser` of [03](03-graphql.md#package-api-beehexagraphqlquery_parser) for request translation.

```csharp
// Beehexa.Rdbms.GraphQL — references Beehexa.Rdbms.Core and GraphQL-Parser 9.5.1 only
public sealed record GraphQlRequest(string Query, JsonElement? Variables, string? OperationName);
public enum GraphQlRootKind { Query, Create, Update, Delete, Upsert }
public sealed record GraphQlField(string ResponseKey, string Column);   // alias or field name → snapshot column
public sealed record GraphQlShape(string RootResponseKey, GraphQlRootKind Kind, IReadOnlyList<GraphQlField> NodeFields,
    bool EdgeCursor, IReadOnlyList<string> PageInfoFields, bool TotalCount, bool AffectedRows);
public sealed record GraphQlTranslation(QueryIR Ir, GraphQlShape Shape);
public sealed class GraphQlTranslator : IQueryTranslator<GraphQlRequest>
{
    public Result<QueryIR> Translate(GraphQlRequest request, TranslationContext context);          // = TranslateWithShape(...).Ir
    public Result<GraphQlTranslation> TranslateWithShape(GraphQlRequest request, TranslationContext context);
}
```

### GraphQL to QueryIR mapping

| Input | QueryIR or error |
|---|---|
| Parse | `GraphQLParser.Parser.Parse(query, new ParserOptions { MaxDepth = 64 })`; `GraphQLSyntaxErrorException` → `syntax-error` with `Extensions` `line` and `column` from `Location`; `GraphQLMaxDepthExceededException` → `query-too-complex` |
| Operation | Selected by `OperationName`; several operations without a name, or an unknown name → `syntax-error`; a subscription → `validation-failed`; more than one root field after fragment expansion → `one-root-field-only`; a root field that is not an entity name (query) or `create\|update\|delete\|upsert` + `MutationSuffix` (mutation) → `unknown-table` (this includes `__schema` and `__type`; introspection is deferred by 03) |
| Variables and fragments | Variables from `GraphQlRequest.Variables`, falling back to the declared default; a missing variable → `validation-failed`. Named fragment spreads and inline fragments inside the root field are expanded. `@include`, `@skip` and every other directive → `validation-failed` (directives are not supported, Decision Y7). Aliases change the response shape only |
| `filter` | [03 filter grammar](03-graphql.md#filter-grammar-and-parsing-dab-approach). Several keys in one object form an AND in field order; several operators on one column form an AND in operator order; `and` and `or` take lists; the result is normalized by `FilterNormalizer` |
| Operators | `eq neq gt gte lt lte` → `Compare`; `in` → `In`; `isNull: true\|false` → `IsNull(Negate: false\|true)`; `contains\|notContains\|startsWith\|endsWith` → `Like` (`Negate` for `notContains`). `eq: null` or `neq: null` → `use-is-null`; `in: []` → `empty-in-list`; an unknown column → `unknown-column`; an unknown operator or argument → `validation-failed` |
| `orderBy` | A list of single-key objects; a single object is accepted as a one-item list (GraphQL input coercion). An item with zero or several keys, or a value other than `ASC` or `DESC` → `orderby-invalid`. With `X-Cursor-Columns` also given, its column names must equal the `orderBy` names in order, else `cursor-order-mismatch`; header-only columns are ASC. The final order comes from `KeysetOrderResolver.Resolve(table, requested, declaredByHeader: header given)` |
| `first` | `Limit`; otherwise `RequestOptions.PageSizeHeader`; otherwise `RequestOptions.DefaultPageSize` |
| `after` | `TranslationContext.Cursors.Decode(token, new CursorBinding(connectionId, table.QualifiedName, order, QueryIrJson.FilterHash(irWithoutAfter), snapshot.Hash))`; a codec failure is returned unchanged; `after` on a `SinglePage` table → `cursor-requires-unique-key` |
| Selection | `edges { node { … } }` fields → `Select`, first-seen order, deduplicated; `totalCount` → `IncludeTotalCount = true`; `edges.cursor` and `pageInfo` affect only the shape; any other nested selection → `validation-failed` |
| `createX(items: [...])` | `Insert`, one `Rows` entry per item |
| `updateX(filter, item)` | `Update` with `Where` = the filter (`{}` gives `null`, which the validator rejects with `unbounded-write`) and `Set` = the item |
| `deleteX(filter)` | `Delete` |
| `upsertX(item)` | `Upsert` with one row, holding the columns present in `item` |
| Write selection | `items { … }` → `Select` (empty when not selected); `affectedRows` affects only the shape. A write gets `OrderBy = []`, `Limit = 0` and `Paging = Keyset` |
| Values | Every literal and variable value is converted with `ScalarValues.Convert` against the target column: `IntValue` → `long`; `FloatValue` → `decimal` when it parses as decimal, else `double`; `StringValue` → `string`; JSON numbers in variables → `long` when integral, else `decimal`. A failed conversion → `type-mismatch`. Declared variable types are not checked against the SDL (parse only, AD-4) |
| Shape | `Translate` returns the IR; `TranslateWithShape` also returns `GraphQlShape`, which the R5 and R6 response writers read |

API facts used (verified 2026-12-14 by compiling a probe against GraphQL-Parser 9.5.1 on net10.0):

- `GraphQLParser.Parser.Parse(ROM source, ParserOptions options)` returns a `GraphQLDocument`.
- `ParserOptions.MaxDepth` is an `int?`; exceeding it raises `GraphQLMaxDepthExceededException`.
- `GraphQLSyntaxErrorException : GraphQLParserException` has `Description` and `Location`.
- `GraphQLOperationDefinition.Operation`, `.Variables` and `.SelectionSet` hold the operation; `GraphQLField.Alias`, `.Name`, `.Arguments` and `.SelectionSet` hold a field.
- Argument values are `GraphQLObjectValue`, `GraphQLListValue`, `GraphQLEnumValue`, `GraphQLVariable`, `GraphQLIntValue`, `GraphQLFloatValue`, `GraphQLStringValue`, `GraphQLBooleanValue` or `GraphQLNullValue`.

## OData translator

Owned by core story 4, in the project `Beehexa.Rdbms.OData` (the package name `beehexa.odata.query_parser` of [09](09-structure-fsd-ddd.md#monorepo-layout-decision-2026-12-12)). It uses `ODataUriParser`, which also resolves the entity set and the key path, and supersedes `ODataRequestParser` of [04](04-odata.md#package-api-beehexaodataquery_parser) for request translation.

```csharp
// Beehexa.Rdbms.OData — references Beehexa.Rdbms.Core and Microsoft.OData.Core 9.1.0 (net10.0) only
public sealed record ODataRequest(string Method, string Path, IReadOnlyDictionary<string, string> Query,
    JsonElement? Body, int? MaxPageSizePreference, bool ReturnMinimal);          // Path relative to /odata/, e.g. "orders(7)"
public sealed record ODataShape(string EntitySet, bool KeyAddressed, IReadOnlyList<string> SelectedProperties,
    bool Count, int? Top, IReadOnlyDictionary<string, string> NextLinkOptions);   // $filter/$orderby/$select text for @odata.nextLink (R5)
public sealed record ODataTranslation(QueryIR Ir, ODataShape Shape);
public sealed class EdmModelBuilder
{
    public IEdmModel Build(SchemaSnapshot snapshot, EntityNameMap names, IReadOnlyDictionary<string, string>? descriptions = null);
}
public interface IEdmModelProvider { IEdmModel Get(SchemaSnapshot snapshot, EntityNameMap names); }
public sealed class EdmModelCache(EdmModelBuilder builder, int capacity = 200) : IEdmModelProvider;   // LRU by (ConnectionId, Hash)
public sealed class ODataTranslator(IEdmModelProvider models) : IQueryTranslator<ODataRequest>
{
    public Result<QueryIR> Translate(ODataRequest request, TranslationContext context);
    public Result<ODataTranslation> TranslateWithShape(ODataRequest request, TranslationContext context);
}
internal sealed class RecordingUriResolver : ODataUriResolver                    // EnableCaseInsensitive = false
{ public string? MissingProperty { get; private set; } public override IEdmProperty ResolveProperty(IEdmStructuredType type, string propertyName); }
internal sealed class ODataFilterVisitor : QueryNodeVisitor<FilterNode>;         // allowlist; throws FilterNotSupported for other node kinds
```

### EdmModel build rules

`EdmModelBuilder.Build` follows [04 EdmModel from snapshot](04-odata.md#edmmodel-from-snapshot): the namespace and the container `Default`; one structural property per visible, supported column, with its EDM type from the [02 type map](02-query-ir-and-dialects.md#type-map-normalized-snapshot-types) plus nullability, `MaxLength`, `Precision` and `Scale` from `NativeColumnType`; `Core.Computed` on identity and computed columns; `Core.Description` from the optional `descriptions` map, which R4 passes from annotations. R4 story 2 serializes this model as CSDL.

| Visible table or view | EDM elements (names from `EntityNameMap`) |
|---|---|
| Has a key: the PK, else the smallest all-NOT-NULL unique key | One `EdmEntityType` keyed by it and one `EdmEntitySet`. `Capabilities.InsertRestrictions`, `UpdateRestrictions` and `DeleteRestrictions` = false on views, on tables without a PK and on tables whose `TransactionalWrites` is false |
| Keyless: no PK and no all-NOT-NULL unique key | No entity type and no entity set, because CSDL 4.01 requires a key for the type of an entity set ([CSDL XML 4.01 §6.5 Key](https://docs.oasis-open.org/odata/odata-csdl-xml/v4.01/odata-csdl-xml-v4.01.html#sec_Key): "the entity type MUST either specify a key or inherit its key from its base type"). Instead: one `EdmComplexType` with the entity name in the model namespace, one parameterless, non-bound, non-composable `EdmFunction` with the same name in the namespace `<model namespace>.Keyless` returning `Collection(<complex type>)` (not nullable), and one `EdmFunctionImport` with the entity name and `IncludeInServiceDocument = true` (Decision Y13) |

The keyless function lives in its own namespace because type names must be unique within a namespace (CSDL 4.01 §5); a function import name is unique within the container because entity names are unique. Verified 2026-12-14 with a probe compiled against Microsoft.OData.Core 9.1.0 on net10.0: a keyless `EdmEntitySet` fails `IEdmModel.Validate` with `NavigationSourceTypeHasNoKeys` while `CsdlWriter.TryWriteCsdl` still writes it (so the serializer alone would not catch the defect); the function-import model validates with no error; `ODataUriParser.ParsePath` resolves both `open_orders` and `open_orders()` to an `OperationImportSegment` (the 4.01 ABNF `functionImportCallNoParens`), and `ParseFilter`, `ParseOrderBy`, `ParseSelectAndExpand`, `ParseTop` and `ParseCount` bind against the complex type; `open_orders(7)` raises `ODataException` ("cannot include key predicates").

`EdmModelCache` returns the same `IEdmModel` instance for the same `(ConnectionId, snapshot Hash)` and keeps at most 200 models (LRU). It is the default `IEdmModelProvider` for core tests and hosts without annotations; the gateway host registers R4's `ProjectionEdmModelProvider` instead, keyed by `(connectionId, snapshotHash, annotationsVersion)`.

### OData to QueryIR mapping

| Input | QueryIR or error |
|---|---|
| Path | `ODataUnrecognizedPathException` → 404 `unknown-entity`; segments other than entity set and optional key → `validation-failed`; a key on an entity type without key → `table-read-only` for PATCH and DELETE, `upsert-not-supported` for PUT, `validation-failed` for GET; a GET by key → `Select` with `Where` = the key predicate and `Limit 1`. A keyless set (Decision Y13) is matched by its entity name in `EntityNameMap` before `ODataUriParser` runs: `GET` of the bare name or the name followed by `()` is a collection read through its function import, with the same options as an entity set; a key or any other parenthesized text → the key rules above; `POST` → `Insert` (rejected by V3 with `table-read-only`) |
| Options allowlist | Before parsing, `$skip` → `skip-not-supported`; any other `$`-option outside `$filter $orderby $select $top $count $skiptoken` → `option-not-supported`; non-`$` custom options are ignored |
| `$filter` | [04 `$filter` mapping](04-odata.md#filter-mapping): `BinaryOperatorNode` `eq ne gt ge lt le` → `Compare`; `eq null` / `ne null` → `IsNull(false/true)`; `and` / `or` → `And` / `Or`, flattened by `FilterNormalizer`; `not` → `Not`; `InNode` → `In`, with `in ()` → `empty-in-list`; `contains`, `startswith`, `endswith` → `Like`, and `not contains(...)` → `Not(Like)`; `ConvertNode` is unwrapped; constants go through `ScalarValues.Convert` (OData gives `long`, `decimal`, `DateOnly`, `TimeOnly`, `DateTimeOffset`, `Guid`, `string`); every other node kind (`has`, arithmetic, other functions, `any`/`all`) → `filter-not-supported`. An unknown or hidden property → `unknown-column` with `Target = "$filter"`; any other `ODataException` → `syntax-error` |
| `$orderby` | `RequestedOrder` (direction from `OrderByClause.Direction`); with `X-Cursor-Columns` also given, the names must match in order, else `cursor-order-mismatch`; the final order comes from `KeysetOrderResolver` |
| `$select` | `Select`; without `$select`, every visible column in snapshot order |
| Page size | `Limit` = `ODataRequest.MaxPageSizePreference` (`Prefer: odata.maxpagesize`), else `X-Page-Size`, else `DefaultPageSize` |
| `$top` | `TotalCap` (not the page size: the generator fetches `min(Limit, TotalCap) + 1`) |
| `$count=true` | `IncludeTotalCount` |
| `$skiptoken` | `Cursors.Decode` with the same `CursorBinding` rule as GraphQL `after`; on a `SinglePage` set → `cursor-requires-unique-key` |
| Key | `Where` = `Compare(pk, Eq, key)`, or an `And` of `Compare`s in PK order for a composite key, so the IR equals GraphQL's `filter:{pk:{eq:…}}` |
| `POST /odata/{set}` | `Insert` with one row (the body must be a JSON object) |
| `PATCH /odata/{set}({key})` | `Update` whose `Set` holds the body properties (merge) |
| `DELETE /odata/{set}({key})` | `Delete` |
| `PUT /odata/{set}({key})` | `Upsert` with replace semantics: the row holds the key values from the URL plus the body, and every visible, non-key, non-identity, non-computed column absent from the body is set to `null`; a body key value that differs from the URL → `validation-failed` |
| Write selection | Every visible column; with `ODataRequest.ReturnMinimal` (`Prefer: return=minimal`) only the PK columns for `POST` (R6 builds `Location`), and empty for `PATCH`, `PUT` and `DELETE` |
| Body errors | A body that is not a JSON object → `validation-failed`; an unknown body property → `unknown-column` |

API facts used, verified 2026-12-14 with a probe compiled against Microsoft.OData.Core 9.1.0 on net10.0:

- `new ODataUriParser(IEdmModel, Uri serviceRoot, Uri relativeUri)` has `Resolver`, `ParsePath()`, `ParseFilter()`, `ParseOrderBy()`, `ParseSelectAndExpand()`, `ParseTop()`, `ParseSkip()`, `ParseSkipToken()` and `ParseCount()`.
- `ODataUriResolver.ResolveProperty` is virtual.
- `KeySegment.Keys` yields `(name, value)` pairs, with `Int64` and `Int32` values for a composite key.
- An unknown property raises `ODataException` "Could not find a property named 'foo' on type …". A syntax error raises `ODataException` "Expression expected at position 9 …". An unknown entity set raises `ODataUnrecognizedPathException`.
- `status in ()` parses into an `InNode` whose `CollectionConstantNode.Items` is empty.
- `total gt 100` gives a `ConstantNode` of `Decimal` 100, and `customer_id eq null` a `ConvertNode` over a null `ConstantNode`.
- Operator and function names are accepted case-insensitively (`id EQ 7`, `Contains(...)`); property names are case-sensitive.

## Base SQL generator: reads

Owned by core story 5. The NULL-aware seek conditions are [05 NULL handling](05-cursor-pagination.md#null-handling); the OR-expanded form is [05 OR-expanded predicate](05-cursor-pagination.md#or-expanded-predicate-dab-algorithm); the leading bound is [05 leading bound](05-cursor-pagination.md#leading-bound).

```csharp
// Beehexa.Rdbms.Core.Sql
public sealed class SqlGenerator : ISqlGenerator
{
    public Result<CompiledCommand> Generate(QueryIR ir, TableInfo table, ISqlSyntax syntax, Capabilities caps); // Select here; writes in story 6
}
internal sealed class ParameterPool(ISqlSyntax syntax)              // per statement; text-order numbering
{ public RenderedParameter Add(Value value, ColumnRef column); public IReadOnlyList<SqlParameterValue> Values { get; } }
internal static class FilterRenderer                                 // shared with story 6
{ public static string Render(FilterNode node, ISqlSyntax syntax, ParameterPool pool); }
internal static class KeysetRenderer
{ public static string? Render(IReadOnlyList<OrderItem> order, CursorPosition after, ISqlSyntax syntax, Capabilities caps, ParameterPool pool); }
```

### Read statement rendering

| Part | Rule |
|---|---|
| `Main` | `SELECT ` + [limit + ` ` when the placement is `AfterSelectKeyword`] + projection + ` FROM ` + table + [` WHERE ` + conditions] + ` ORDER BY ` + order + [` ` + limit when the placement is `End`] |
| Projection | The `Select` columns, then every `OrderBy` column not already selected, each rendered as `ProjectColumn(Quote(name), column)` and joined with `, `; `ResultColumns` = the projection |
| Table | `Quote(schema).Quote(name)`, or `Quote(name)` when the schema is empty |
| Conditions | The rendered filter, the leading bound and the seek predicate, each present only when it applies, joined with ` AND ` |
| `Compare` | `col op p` with `= <> > >= < <=` |
| `In` | `col IN (p, …)`, or `NOT IN` |
| `IsNull` | `col IS NULL`, or `IS NOT NULL` |
| `Like` | `col LIKE p`, or `NOT LIKE`, followed by ` ` + `EscapeClause` only when `EscapeClause` is not empty (no trailing space otherwise). For `StartsWith`, a non-null `ISqlSyntax.StartsWith(col, p, negate)` replaces the whole predicate |
| `Not`, `And`, `Or` | `NOT (x)`; items joined with ` AND ` or ` OR ` and always wrapped in `( )` |
| LIKE value | The user text with `EscapeChar` placed before every character of `SpecialChars`, then `%v%` (contains), `v%` (startsWith) or `%v` (endsWith) ([03](03-graphql.md#filter-grammar-and-parsing-dab-approach), DAB R11). With the pack's `StartsWith` hook the value is the raw user text, with no escape and no wildcard |
| LIKE length | When `caps.MaxLikePatternBytes` is set and the UTF-8 length of a LIKE or `StartsWith` value exceeds it → `query-too-complex` (Target = the column) |
| Seek, OR-expanded | For `OrderBy` columns `c0…cn-1` with last key `x0…xn-1`, branch `i` = the equality conditions on `c0…ci-1` AND the strictly-after condition on `ci` (05 NULL table). One branch renders as itself; several render as `(` b0 ` OR ` b1 … `)`, and a branch with more than one condition is wrapped in `( )`. With one order column the seek is the strictly-after condition alone; when every branch is omitted the seek is `1 = 0` |
| Leading bound | With two or more order columns: `c0 >= p` (ASC) or `c0 <= p` (DESC) when `c0` is NOT NULL, or when `c0` is nullable, DESC and `x0` is not NULL; otherwise none |
| Row value | When `caps.SeekStyle == RowValue`, there are two or more order columns, all NOT NULL and all with the same direction: `(c0, c1, …) > (p0, p1, …)` (`<` for DESC) with no leading bound; otherwise OR-expanded |
| Order | A NOT NULL column renders as `col` or `col DESC`; a nullable column as `col[ DESC] ` + `NullsOrdering(dir, nulls)` when the pack returns text, else `CASE WHEN col IS NULL THEN 1 ELSE 0 END[ DESC], col[ DESC]` |
| Limit | `FetchRows = min(Limit, TotalCap ?? Limit) + 1`, written as `ISqlSyntax.LimitClause(FetchRows, out placement)`; it is the only request number in the SQL; offsets are never generated |
| Count | With `IncludeTotalCount`, a second statement with `Role = Count`: `SELECT ` + `CountExpression` + ` FROM ` + table + [` WHERE ` + rendered filter], numbered from 0, no seek |
| Parameters | Every value is a `SqlParameterValue`, numbered from 0 per statement in text order, one per occurrence (never reused, so positional `?` engines work). `Named`: `Name = ParameterName(i)`; `Positional`: `Name = "p" + i`, with `ParameterName(i)` as the marker. `Native` is the column's `NativeColumnType` |
| Parameter limit | Any statement with more parameters than `caps.MaxParameters` → `too-many-parameters` |

## Base SQL generator: writes

Owned by core story 6. The shape and `WriteForm` records are in [Dialect pack contract](#dialect-pack-contract).

```csharp
// Beehexa.Rdbms.Core.Sql — added to the story 5 classes
internal static class WriteShapeBuilder
{
    public static (InsertShape Shape, IReadOnlyList<SqlParameterValue> Values) Insert(QueryIR ir, TableInfo t, ISqlSyntax s);
    public static (UpdateShape Shape, IReadOnlyList<SqlParameterValue> Values) Update(QueryIR ir, TableInfo t, ISqlSyntax s);
    public static (DeleteShape Shape, IReadOnlyList<SqlParameterValue> Values) Delete(QueryIR ir, TableInfo t, ISqlSyntax s);
    public static (UpsertShape Shape, IReadOnlyList<SqlParameterValue> Values) Upsert(QueryIR ir, TableInfo t, ISqlSyntax s);
}
internal static class WriteFormBinder           // WriteForm + shape values → CompiledStatement[] (Named / Positional rules)
{ public static IReadOnlyList<CompiledStatement> Bind(WriteForm form, IReadOnlyList<SqlParameterValue> values, ISqlSyntax s, IReadOnlyList<ColumnRef> returning); }
internal static class ReselectPlanner           // the ReselectByKey plan below
{ public static IReadOnlyList<CompiledStatement> Plan(QueryIR ir, TableInfo t, WriteForm form, IReadOnlyList<CompiledStatement> main, ISqlSyntax s); }
```

### Write statement rendering

| Part | Rule |
|---|---|
| Column order | Insert and upsert columns, and `Set` entries, follow the table's snapshot column order. `Returning` is the IR `Select` in its own order, and `ReturningTypes[i]` is `Select[i].Native` (same length; empty when `Select` is empty). `KeyColumns` is the primary key in key order. Identifiers are quoted with `QuoteIdentifier`; the table renders as for reads |
| Supplied identity (Decision P3) | For Insert and Upsert, `SuppliedIdentity` lists, quoted and in column order, the identity columns that the rows supply, and `SuppliedIdentityAlways` is true when one of them has `IdentityAlways`. When none is supplied, both are empty/false and the database generates the key. The pack renders the override; the base generator adds no text |
| Upsert without its identity key (Decision P3 clarification, AD-28) | An upsert whose row omits a single-column identity PK is rendered with the pack's Insert form (`ISqlSyntax.Insert`), and the insert's return strategy applies; `ISqlSyntax.Upsert` is not called |
| Shape parameters | Numbered from 0: insert row by row, then column by column (row-major); update the `Set` values first, then the `Where` values in text order; delete the `Where` values; upsert the row values in column order. Each `RenderedParameter.Marker` is `ParameterName(index)`. A null value is a parameter holding null, never `NULL` text |
| WriteForm to statements | Each `WriteStatement` becomes a `CompiledStatement` with `Role = Main`; its `Sql` is used unchanged; its parameters come from `ParameterOrder`: `Named` uses the distinct indexes in first-occurrence order, each named `ParameterName(index)`; `Positional` uses one parameter per entry (repeats allowed), named `"p" + position`. An index outside the shape is a pack bug: `InvalidOperationException`. For a key-bound `Main` ([ReselectByKey plan](#reselectbykey-plan)), `KeyParameters` lists the statement positions bound to the key markers' shape indexes, in key order; a key index used twice in a `Positional` form is a pack bug (Decision Y17) |
| Returned rows | `Select` empty: `Returning = []`, `ReturnStrategy = None`, only `Main` statements. `Returning` or `Output`: every `Main` statement whose `WriteStatement.ReturnsRows` is true has `ResultColumns = Select`, and no other statement is added (one statement per row is allowed; `ReturnsRows = false` on a statement that returns nothing, such as a `DECLARE`) |
| Upsert shape | One `UpsertShape` per request: `KeyColumns` = the PK, `UpdateColumns` = the row columns minus the PK (empty when the row holds only the PK). The pack chooses its form ([13 dialect table](13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)) |
| Multi-row insert | The pack returns one statement with a multi-row `VALUES`, or one statement per row; the executor runs every statement in one transaction. An insert never exceeds 1,000 rows (validator V15, Decision P5) |
| Hash | `StatementHash` covers every statement; `FetchRows` is null for writes |

### ReselectByKey plan

When `Select` is not empty and the pack returns `ReselectByKey`, the generator adds these statements. Each is numbered from 0, with `ResultColumns` as listed. The `ReadBefore` and `ReadBack` projections use `ISqlSyntax.ProjectColumn`.

| Operation | Statements, in execution order |
|---|---|
| Insert, key supplied in the rows | The `Main` statements; then `ReadBack`: `SELECT ret FROM t WHERE keyFilter`. The key filter is `k = p` for 1 row with a 1-column key, `k IN (p, …)` for several rows with a 1-column key, and otherwise an `Or` of `And` equalities rendered by the read filter renderer |
| Insert, generated key (`KeyIsGenerated`: the PK is one identity column absent from the rows) | Per row: `Main` (row i), then `CaptureKeys` = `WriteForm.GeneratedKeyQuery` (`ResultColumns` = key); finally one `ReadBack` with `KeyBound = true`: `SELECT ret FROM t WHERE ⟦k⟧ = p0`, where `p0` holds null until bound |
| Update | `CaptureKeys`: `SELECT keys FROM t WHERE filter`; `Main` with `KeyBound = true`: the pack's update form over an `UpdateShape` whose `Where` is the key predicate followed by the filter (`And[k1 = p, …, filter]`, normalized and rendered by the read filter renderer), with `KeyParameters` = the positions of the key markers; `ReadBack` with `KeyBound = true`: `SELECT ret FROM t WHERE k1 = p0 [AND k2 = p1 …]` |
| Delete | `CaptureKeys`: `SELECT keys FROM t WHERE filter`; `ReadBefore` with `KeyBound = true`: `SELECT ret FROM t WHERE ` the key predicate followed by the filter; then `Main` with `KeyBound = true`: the pack's delete form over a `DeleteShape` with the same `Where` |
| Upsert | `Main`; `ReadBack`: `SELECT ret FROM t WHERE k1 = p0 [AND …]` with the row's key values |
| Insert or Upsert whose single-column identity key is in `SuppliedIdentity`, with `WriteForm.SuppliedKeyQuery` set (Decision P5 item 2 (2026-12-14), implementing P4 item 3) | Per row: `Main` (row i), then `CaptureKeys` = `SuppliedKeyQuery` with one parameter bound to row i's supplied key value (`ResultColumns` = key); finally one `ReadBack` with `KeyBound = true` as for a generated key. This replaces the rows above, so a supplied value that the engine replaces by a generated key (MySQL and MariaDB `0`) is still read back |

A generated-key insert with several rows needs one `WriteStatement` per row and a non-null `GeneratedKeyQuery`, and an insert of several rows with `SuppliedKeyQuery` set needs one `WriteStatement` per row; a `ReselectByKey` update or delete form needs exactly one `WriteStatement`; otherwise `InvalidOperationException` (a pack bug, not a client error).

Matched set (Decision Y17). A filtered update or delete with returned rows mutates exactly the captured keys that still match the filter, one key-bound `Main` per key, and returns exactly the rows it mutated. Without it, a separate `SELECT` and the `UPDATE` or `DELETE` can see different rows under the engines' default isolation (PostgreSQL 19 §13.2.1: "two successive SELECT commands can see different data, even though they are within a single transaction"; MySQL 8.4 §17.7.2.3: "The snapshot of the database state applies to SELECT statements within a transaction, not necessarily to DML statements"), so an update response could omit an updated row and a delete response could list a row it did not delete. A row that starts to match after the capture is not mutated; a captured row that stops matching is not mutated and not returned. The `Returning` and `Output` strategies return the rows of the statement itself and are unchanged; without returned rows (`ReturnStrategy = None`) the single filtered `Main` is unchanged.

## Command executor

Owned by core story 7, over raw ADO.NET (Decision P2; no Dapper).

```csharp
// Beehexa.Rdbms.Core.Execution
public sealed class CommandExecutor(
    ITargetConnectionFactory connections, TimeProvider time, ILogger<CommandExecutor> log) : ICommandExecutor
{
    public Task<Result<ReadResult>>  QueryAsync(ConnectionHandle connection, CompiledCommand command, CancellationToken ct);
    public Task<Result<WriteResult>> ExecuteAsync(ConnectionHandle connection, CompiledCommand command, CancellationToken ct);
}
```

### Open and statement classification

| Phase | Check order (first match wins) |
|---|---|
| Open | `ITargetConnectionFactory.CreateAsync(handle.ConnectionId, handle.Pack, ct)`; a failed `Result` passes through unchanged. `OpenAsync` runs with a token linked to the request token, the budget and a `GatewayLimits.ConnectTimeoutSeconds` (10 s) timer on the same `TimeProvider`. On an exception: (1) the request token is cancelled → rethrow `OperationCanceledException`; (2) a `DbException` → `handle.Pack.Errors.Map(e)` (a `connect-*` code); (3) an `OperationCanceledException` while the request token is not cancelled → `connect-timeout`; (4) any other exception → `Errors.MapOther(e, ErrorPhase.Connect)`, or `connect-driver-error` when that returns null. The connection is disposed on every path |
| Budget | When a command starts: `new CancellationTokenSource(TimeSpan.FromSeconds(policy.TimeoutSeconds), timeProvider)` linked with the request token. Every statement gets the linked token, which is authoritative; `CommandTimeout = max(1, ceil(remaining seconds))` is advisory only (SAP SQL Anywhere's `SACommand.CommandTimeout` is not supported) |
| Statement, `Bind`, `PrepareCommand` or `Read` exception | (1) the request token is cancelled → rethrow `OperationCanceledException`; (2) the budget token is cancelled → `statement-timeout`; (3) a `GatewayException` → its `Error`; (4) a `DbException` → `Errors.MapExecution(e)`, or `database-error` when that returns null; (5) an `OperationCanceledException` while neither token is cancelled (a server-side statement timeout, such as Firebird 4.0+) → `statement-timeout`; (6) any other exception → `Errors.MapOther(e, ErrorPhase.Execute)`, or `database-error` when that returns null. No exception escapes as an unhandled 500 |

### Read and write execution

| Rule | Detail |
|---|---|
| Read | `Main` runs with `ExecuteReaderAsync(CommandBehavior.SingleResult, token)` and no transaction; `Read` is called at most `FetchRows` times; each cell is read with `Types.Read(reader, i, ResultColumns[i])`; `HasMore = rowsRead == FetchRows` and the extra row is dropped ([05 n+1 fetch](05-cursor-pagination.md#n1-fetch)). A `Count` statement runs next with `ExecuteScalarAsync`; its value converted to `long` is `TotalCount` |
| Parameters | Each `SqlParameterValue` becomes `command.CreateParameter()` with `ParameterName = Name`, bound by `Types.Bind` and added in list order; after the last parameter, `Types.PrepareCommand(command, statement)` runs once, then the statement executes |
| Write | `BeginTransactionAsync(token)`, the statements in order by role (table below), then `CommitAsync(token)` |
| Upsert count | For an `Upsert` command, `AffectedRows` is normalized to the number of upserted rows (1), whatever the driver reported (MySQL and MariaDB report 2 for an update and 0 for an unchanged row) |
| Write limit (Decision P5) | When an `Update`, `Delete` or `Upsert` command's normalized `AffectedRows` exceeds `Limits.MaxWriteRows` (1,000): `RollbackAsync(CancellationToken.None)` instead of committing, every row read is discarded, and the result is `write-limit-exceeded` with `Extensions` `limit` = 1,000 and `affected` = the normalized count. An `Insert` is bounded by validator V15 before any SQL |
| Failure | On any exception: `RollbackAsync(CancellationToken.None)`, every row read is discarded, and the error is classified as above. A rollback that throws is logged (without its message) and the original error is returned |
| Errors | No error message, `Target` or extension contains a parameter value, SQL text, connection string or driver message. `database-error` carries the message `The database reported an error.` and the extension `sqlState` when `Errors.SqlStateOf(e)` is not null |
| Logs | One structured record per call, `gateway.command`, with `StatementHash`, `Table`, `Operation`, `Rows`, `DurationMs` (from `TimeProvider`), `ConnectionId` and `Outcome` (`ok`, the registry code, or `cancelled`), and nothing else |
| Misuse | `QueryAsync` with a write command, or `ExecuteAsync` with a `Select`, throws `ArgumentException` |

| Role | Execution | Effect |
|---|---|---|
| `Main` with `ResultColumns` | `ExecuteReaderAsync`, read every row | Rows are appended to the result (one returning statement per row is allowed); affected rows += `RecordsAffected` (or the row count when −1) |
| `Main` without `ResultColumns` | `ExecuteNonQueryAsync` | Affected rows += the returned count |
| `CaptureKeys` | `ExecuteReaderAsync`, read every row | Each row is appended to the captured keys |
| `ReadBefore`, `ReadBack` | `ExecuteReaderAsync`, read every row | Rows become the result |
| `ReadBack` with `KeyBound` | Once per captured key, in capture order, with the key values bound to the `KeyParameters` positions (the first k when null); when the command has a key-bound `Main`, only for the keys whose `Main` affected a row | Rows are appended to the result; no execution when no key was captured |
| `Main` with `KeyBound` (Decision Y17) | Before the first run: more captured keys than `Limits.MaxWriteRows` → the write-limit rule with `affected` = the number of captured keys, and no `Main` runs. Then once per captured key, in capture order, as `ExecuteNonQueryAsync` with the key bound to `KeyParameters` | Affected rows += the returned count; a key whose run affected a row is a mutated key |
| `ReadBefore` with `KeyBound` | Once per captured key, in capture order, before the key-bound `Main` | Each row is held with its key; after the key-bound `Main`, only the rows of mutated keys become the result |

## Query pipeline and golden harness

Owned by core story 8.

```csharp
// Beehexa.Rdbms.Core.Pipeline
public sealed record ConnectionContext(string ConnectionId, DialectId Dialect, ServerInfo Server, ConnectionPolicy Policy, SchemaSnapshot Snapshot);
public sealed record PipelineRequest<TRequest>(TRequest Input, ConnectionContext Connection, RequestOptions Options, bool DryRun);
public abstract record PipelineOutcome(QueryIR Ir, CompiledCommand Command)
{
    public sealed record DryRun(QueryIR Ir, CompiledCommand Command) : PipelineOutcome(Ir, Command);
    public sealed record Read(QueryIR Ir, CompiledCommand Command, ReadResult Result) : PipelineOutcome(Ir, Command);
    public sealed record Write(QueryIR Ir, CompiledCommand Command, WriteResult Result) : PipelineOutcome(Ir, Command);
}
public interface IQueryPipeline<TRequest>
{
    Task<Result<PipelineOutcome>> RunAsync(PipelineRequest<TRequest> request, CancellationToken ct);
    Task<Result<PipelineOutcome>> RunIrAsync(QueryIR ir, ConnectionContext connection, bool dryRun, CancellationToken ct);
}
public sealed class QueryPipeline<TRequest>(IQueryTranslator<TRequest> translator, IQueryValidator validator,
    IDialectRegistry registry, ISqlGenerator generator, ICommandExecutor executor, ICursorCodec cursors) : IQueryPipeline<TRequest>;

// Beehexa.Rdbms.Testing
public sealed class FakeDialectPack : IDialectPack;
public sealed record GoldenCase(string Name, JsonObject Input, ServerInfo Server, ConnectionPolicy Policy, SchemaSnapshot Snapshot,
    JsonObject? Expect, string? ExpectError, string Path)
{ public static GoldenCase Load(string path); }                         // path relative to the goldens root or absolute; snapshot resolved from the goldens root
public static class GoldenCaseRunner
{
    public static IEnumerable<object[]> Discover(string folder);          // xUnit MemberData: every *.json under goldens/<folder>/, sorted ordinally
    public static Task RunAsync(GoldenCase golden, IDialectPack pack, LiteralAllowance? allowance = null); // builds the input, dry-runs the pipeline, GoldenAssert + LiteralGuard
}
public abstract class GoldenSuite<TPack> where TPack : IDialectPack, new()
{
    protected abstract string Folder { get; }                              // "fake", "postgresql", "firebird", or a sub-path such as "postgresql/sql-read"
    protected virtual LiteralAllowance? Allowance => null;                 // the pack's EscapeClause and declared type texts (story 5)
    [Theory, MemberData(nameof(Cases))] public Task Golden(string path);  // Cases => GoldenCaseRunner.Discover(Folder)
}
```

### Pipeline steps

`RunAsync` runs these steps and returns the first failure unchanged, calling no later step. `RunIrAsync` starts at step 2, for callers that translate themselves (R5 GraphQL response shaping; MCP when it returns from the roadmap, Decision Z2).

1. `translator.Translate(input, TranslationContext(snapshot, EntityNaming.Build(snapshot), connectionId, options, cursors))`;
2. `validator.Validate(ir, snapshot, policy, server.Capabilities)`;
3. `registry.Resolve(dialect, ir.Op == Select ? Read : Write)`;
4. `pack.SyntaxFor(server)`;
5. `generator.Generate(ir, snapshot.Table(ir.Table.Schema, ir.Table.Name)!, syntax, server.Capabilities)`: the `TableInfo` that step 2 validated (V1 guarantees it exists), which the write shape builder and the `ReselectByKey` planner read for the primary key, the column order and the identity flags (Decision Y16);
6. a dry run returns `PipelineOutcome.DryRun(ir, command)` here, and the connection factory is never called ([03 dry run](03-graphql.md#dry-run-decision-2026-12-12)); its output form is `CompiledCommandJson.Write(command, includeValues: false)`: SQL, parameter names and types, no values;
7. `executor.QueryAsync` or `ExecuteAsync` with `ConnectionHandle(connectionId, pack, policy)`.

`FakeDialectPack` is a unit-test seam that isolates the core from every dialect; no UI-visible slice is accepted on it (Decision Z4). The core's end-to-end acceptance runs the same `GoldenSuite<TPack>` on the PostgreSQL reference pack inside slices U5 (dry run), U6 (reads) and U7 (writes), and on Firebird in U9. `FakeDialectPack` has `Id = new DialectId("fake")` and `Parts = Connect | Analyze | Read | Write`. `SyntaxFor` returns `FakeSqlSyntax`, or the variant named by `ServerInfo.ProductVersion` (`fake-top`, `fake-reselect`, `fake-case-nulls`, `fake-positional`). `Types` and `Errors` use the defaults. Its `Connections.Parse` and `DetectAsync` return fixed values, and `Schema.ReadAsync` returns the raw catalog behind the fixture snapshot.

### Golden case file

One JSON file per case. `GoldenCaseRunner` builds the input, runs the pipeline as a dry run, compares `CompiledCommandJson.Write(command)` (values included, `statementHash` excluded) with `expect` through `GoldenAssert`, and applies `LiteralGuard` to every statement with the suite's `LiteralAllowance`. Golden cases always run as a dry run, so a pack's goldens need no driver script.

```json
{
  "name": "orders-shared-graphql",
  "input": { "kind": "graphql", "query": "…", "variables": { "s": ["open", "hold"] },
             "headers": { "X-Cursor-Columns": "created_at,id", "X-Page-Size": "2" } },
  "server": { "productVersion": "fake", "version": "1.0", "capabilities": { "seekStyle": "OrExpanded" } },
  "policy": { "maxPageSize": 1000, "timeoutSeconds": 30, "allowWrites": true, "allowCount": true },
  "snapshot": "fixtures/sales-snapshot.json",
  "expect": { "operation": "Select", "table": "sales.orders", "returnStrategy": "None", "fetchRows": 3, "statements": [ … ] }
}
```

- `input.kind` is `graphql` (`query`, `variables`, `operationName`, `headers`), `odata` (`method`, `path`, `query`, `body`, `headers`) or `queryir` (`ir`, a canonical QueryIR JSON).
- `expectError` (a registry code) replaces `expect` for failure cases.
- `snapshot` and `policy` are optional; they default to the fixture and to the policy shown. A `snapshot` path is relative to the goldens root ([13 testing at the seams](13-core-pipeline-and-dialect-packs.md#testing-at-the-seams)), whatever folder the case file is in.
- A dialect pack adds goldens by adding a folder `goldens/<pack>/` and one test class deriving from `GoldenSuite<TPack>`, without changing the harness. `Folder` may be a sub-path (`mysql/sql-read`), so MariaDB runs `mysql/sql-read`. `GoldenCase.Load(path)` is public, so a pack test can rerun a case with another `ServerInfo` (`golden with { Server = … }`, SQL Server 2008 parity).

## Shared test seams

The test-support library `Beehexa.Rdbms.Testing` is referenced only by test projects ([13 testing at the seams](13-core-pipeline-and-dialect-packs.md#testing-at-the-seams)). Each seam is created by the named core story and reused by later stories and every dialect pack; this is why the core stories wait on each other in the epic's `after`.

| Seam | Created by | Contract |
|---|---|---|
| Fixture snapshot `fixtures/sales-snapshot.json`, `FixtureSnapshot.Load()` | Story 1 | Hash `sha256:fixture`, connection id `01JFFIXTURE0000000000000000`. Tables: `sales.orders` (default schema): `id` Int64 PK identity, `customer_id` Int64 null, `status` String varchar(20), `total` Decimal decimal(12,2), `created_at` DateTimeOffset timestamptz, `shipped_at` DateTimeOffset null, `internal_note` String hidden (6 visible columns); `sales.documents`: PK `id` Int64, `body` Binary null; `sales.order_lines`: PK `order_id` Int64 + `line_no` Int32, and `qty` Int32; `sales.customers`: no PK, unique `uq_email(email)` NOT NULL, columns `id` Int64 and `email` String; `sales.customers_pk`: PK `id`, unique `uq_cust_email(email)`; `sales.open_orders`: a view with `id` and `status`; `sales.audit_log`: no PK and no unique key, columns `at` DateTimeOffset and `msg` String; `archive.Order Lines`, `archive.orders`, `archive.ORDERS` and `archive.2024data`; `sales.secret_table`: hidden. The native type names are fake (`int8`, `varchar(20)`, …); the core never reads them |
| `GoldenAssert.Equal(path, actualJson)` | Story 1 | Byte-for-byte comparison; on a mismatch it writes `*.actual.json` beside the golden and never overwrites the golden |
| `QueryIrBuilder` | Story 2 | Fluent builder of QueryIR over the fixture snapshot, reused by stories 5, 6 and 8 |
| `FakeCursorCodec` | Story 3 | Decodes `"tok-42"` to `[2026-12-01T00:00:00Z, 42]`, returns `cursor-invalid` for `"bad"`, and records the `CursorBinding` it received; reused by stories 4 and 8 |
| QueryIR goldens `core/queryir/` | Story 3 | `orders-shared.json`, `orders-shared-after.json`, `orders-create.json`, `orders-update.json`, `orders-delete.json`, `orders-upsert.json`: the expected outputs of story 4's equivalent OData requests and the inputs of stories 6 and 8 |
| `FakeSqlSyntax` and its read variants | Story 5 | Marker syntax below; story 6 adds the write members and story 8 wraps them in `FakeDialectPack` |
| `LiteralGuard.Assert(CompiledCommand cmd, LiteralAllowance? allowance = null)` | Story 5 | `LiteralAllowance(IReadOnlyList<string> DeclaredTexts)` holds the pack's `LikeEscape.EscapeClause` and any declared type text with digits (SQL Server `DECLARE @out TABLE (… decimal(18,2))`); each declared text is removed before the checks, and nothing else is exempt. No parameter value occurs in the SQL text; the SQL contains no `'`; the only digits outside identifiers and markers are the limit and `THEN 1 ELSE 0` |
| Scripted ADO.NET doubles | Story 7 | Below; shared with story 8 and every dialect pack's driver tests |
| `FakeDialectPack`, `GoldenCase`, `GoldenCaseRunner`, `GoldenSuite<TPack>` | Story 8 | [Query pipeline and golden harness](#query-pipeline-and-golden-harness) |

```csharp
// Beehexa.Rdbms.Testing.Fakes — marker syntax used by every core golden (story 5)
public class FakeSqlSyntax : ISqlSyntax
{
    public string QuoteIdentifier(string name) => $"⟦{name}⟧";
    public string ParameterName(int index) => $"$p{index}";
    public virtual string LimitClause(int n, out LimitPlacement placement) { placement = LimitPlacement.End; return $"‹LIMIT {n}›"; }
    public virtual string? NullsOrdering(SortDir dir, NullsOrder nulls) => nulls == NullsOrder.Last ? "‹NULLS LAST›" : "‹NULLS FIRST›";
    public LikeEscape LikeEscape => new('\\', "‹ESCAPE›", "\\%_");
    // write members: story 6
}
public sealed class FakeTopSyntax : FakeSqlSyntax          { /* LimitClause → "‹TOP n›", AfterSelectKeyword */ }
public sealed class FakeHooksSyntax : FakeSqlSyntax        { /* LikeEscape ('\\', "", "\\%_"); StartsWith → "‹STARTS col WITH p›" ("‹NOT STARTS …›" when negated);
                                                               CountExpression → "‹COUNT›"; ProjectColumn → "‹CAST col›" for BigDecimal, else the quoted name */ }
public sealed class FakeCaseNullsSyntax : FakeSqlSyntax    { /* NullsOrdering → null */ }
public sealed class FakePositionalSyntax : FakeSqlSyntax   { /* ParameterName → "?", ParameterStyle.Positional */ }

// Beehexa.Rdbms.Testing.Fakes — write members of FakeSqlSyntax and variants (story 6)
//   Insert : "INSERT INTO {t} ({cols}) VALUES ({row}), ({row})[ ‹RETURNING {ret}›]"           → Returning (None when ret empty)
//   Update : "UPDATE {t} SET {c} = {p}, … WHERE {where}[ ‹RETURNING {ret}›]"
//   Delete : "DELETE FROM {t} WHERE {where}[ ‹RETURNING {ret}›]"
//   Upsert : "‹UPSERT› INTO {t} ({cols}) VALUES ({vals}) ‹MATCHING› ({keys}) ‹UPDATE› ({updateCols})[ ‹RETURNING {ret}›]"
public sealed class FakeReselectSyntax : FakeSqlSyntax   { /* no ‹RETURNING›; ReselectByKey; one Insert statement per row; GeneratedKeyQuery "‹LAST_ID›" */ }
public sealed class FakeSuppliedKeySyntax : FakeReselectSyntax { /* as FakeReselectSyntax, plus SuppliedKeyQuery "‹KEY_OR_LAST_ID $p0›" */ }

// Beehexa.Rdbms.Testing.Ado — scripted ADO.NET doubles, no database (story 7)
public sealed class FakeDbConnection : DbConnection          // records DriverEvent: Open, Begin, Execute(sql, params, timeout, behavior), Commit, Rollback, Dispose
{
    public FakeDbConnection Script(string sql, FakeResponse response); public IReadOnlyList<DriverEvent> Events { get; }
    public FakeDbConnection FailOpen(Exception e);           // OpenAsync throws e (a FakeDbException, an OperationCanceledException or any provider exception)
    public FakeDbConnection BlockOpenUntilCancelled();        // OpenAsync waits until its token is cancelled, then throws OperationCanceledException
}
public sealed class FakeDbCommand : DbCommand;
public sealed class FakeDbTransaction : DbTransaction;
public sealed class CountingDataReader(DbDataReader inner) : DbDataReader { public int ReadCalls { get; } public bool Disposed { get; } }
public abstract record FakeResponse
{   // Rows(columns, rows, recordsAffected) | Scalar(object) | NonQuery(int) | Throw(Exception) | BlockUntilCancelled | AdvanceClock(TimeSpan, FakeResponse then)
}
public sealed class FakeDbException(string message, string? sqlState, int number) : DbException(message);
public sealed class FakeTargetConnectionFactory(Func<FakeDbConnection> create) : ITargetConnectionFactory;
```

The executor tests use `FakeTimeProvider` (`Microsoft.Extensions.TimeProvider.Testing`) and `FakeLogger` (`Microsoft.Extensions.Diagnostics.Testing`).

## Architecture rules

An architecture test (created by core story 1, extended by stories 3, 4 and 8 and by each dialect pack) enforces these references:

| Assembly | Must not reference |
|---|---|
| `Beehexa.Rdbms.Core` | Any ADO.NET driver package (`FirebirdSql.*`, `Npgsql*`, `MySqlConnector*`, `Microsoft.Data.SqlClient*`, `Sap.Data.*`, `Oracle.*`), `GraphQLParser*`, `Microsoft.OData.*`, `Beehexa.Rdbms.GraphQL`, `Beehexa.Rdbms.OData`, `Beehexa.Rdbms.Dialects.*` |
| `Beehexa.Rdbms.GraphQL` | `Beehexa.Rdbms.Dialects.*`, `Microsoft.OData.*`, any driver package |
| `Beehexa.Rdbms.OData` | `Beehexa.Rdbms.Dialects.*`, `GraphQLParser*`, any driver package |
| `Beehexa.Rdbms.Dialects.*` | The translator projects |
| `Beehexa.Rdbms.Testing` | Referenced only by test projects |

## Notes

- Decision: 2026-12-14 (validation finding "second spec", product owner). This file was created by moving the contract content of the eight core pipeline stories here verbatim. Two edits were applied while moving, both from recorded decisions: `ConnectionPolicy` lost `MaxInsertRows`, `MaxAffectedRows` and `WriteRowsCeiling`, and `Limits.MaxWriteRows = 1000` was added (Decision P5); validator V5 lets an upsert omit a single-column identity PK, which the generator renders as an insert (Decision P3 clarification, AD-28).
- Decision: 2026-12-14 (Decision Y5, user; Decision Y11, architect; closes the open question on the 02 ↔ 13a validator divergences). The validator returns the first failing rule in the V1–V15 order (one error per request); [02 validator rules](02-query-ir-and-dialects.md#validator-rules) now states the same order. The 13a and PRD side was taken: (1) `writes-disabled` (V2) comes before `table-read-only` (V3); (2) the cursor codec called by the translators checks the cursor signature and binding, the validator only the value count and `SinglePage`; (3) `unbounded-write` (V10) applies to every QueryIR producer, MCP included; (4) an upsert on a view or keyless table returns `upsert-not-supported` (V3); (5) V4, V5, V7, V12, V13 and V14 are now in 02. Decision Y6 (user): a null inside `In` → `use-is-null` (V7); Json/Xml columns outside `IsNull` and `Like` on a non-String column → `type-mismatch` (V6). Decision Y7 (user): `@include` and `@skip` → `validation-failed` (GraphQL translator).
- Decision: 2026-12-14 (source: 13 Notes, P1 consolidation row on `GoldenCase.Load`). The core stories named different golden roots (core story 3 a root under the core test project, core story 1 the fixture snapshot inside the test-support library, core story 8 the shared root). 13 [Testing at the seams](13-core-pipeline-and-dialect-packs.md#testing-at-the-seams) now states the one shared root, and the fixture snapshot lives under it.
- Decision: 2026-12-14 (Decision Y11, architect). The `GatewayLimits` comment now reads "R1 story 1 defines the shared request limits; core owns `Limits.MaxWriteRows`".
- Decision: 2026-12-14 (Decision Y13, architect R&D; PR review finding 1). A visible table or view with no PK and no all-NOT-NULL unique key is no longer an entity set without a key, which CSDL 4.01 §6.5 forbids; it is a complex type returned by a parameterless function import with the same name, so `GET /odata/<name>` keeps working with the same options ([EdmModel build rules](#edmmodel-build-rules), [04](04-odata.md#edmmodel-from-snapshot)).
- Decision: 2026-12-14 (Decision Y15, architect R&D; PR review finding 3). Names that begin with `__` get the `t_` prefix before collision resolution (GraphQL October 2021 §2.1.9: any name in a type system "must not start with two underscores"); entity names are allocated against the generated GraphQL type names, and column names against the filter combinators `and` and `or` ([Entity naming](#entity-naming)).
- Decision: 2026-12-14 (Decision Y16, architect; PR review finding 4). `ISqlGenerator.Generate` takes the validated `TableInfo`; pipeline step 5 passes it, because the write shape builder and the `ReselectByKey` planner need the primary key, the column order and the identity flags, which `QueryIR` does not carry.
- Decision: 2026-12-14 (Decision Y17, architect R&D; PR review finding 5). A `ReselectByKey` update or delete runs one key-bound `Main` per captured key with the filter repeated, so the response lists exactly the mutated rows; `CompiledStatement.KeyParameters` names the key positions; more than 1,000 captured keys stop before any `Main` with `write-limit-exceeded` ([ReselectByKey plan](#reselectbykey-plan), [Read and write execution](#read-and-write-execution)).
- Decision: 2026-12-14 (Decision Y18, architect R&D; PR review finding 6). `RawTable` and `TableInfo` carry `TransactionalWrites` (default true); validator V3 refuses every write to a table whose storage engine cannot roll back (MySQL 8.4 §15.3.1: "Changes to transaction-safe tables are rolled back, but not changes to nontransaction-safe tables"), so the P5 rollback and the failure rollback hold for every accepted write.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). `ErrorCodes.McpKeyNotFound` is removed from the release-1 constants and kept as a roadmap comment (Decision Z2). `DialectId.Scheduled` holds the release-1 dialects in Decision Z3 order, PostgreSQL then Firebird; the other ids stay as reserved values and resolve to `dialect-not-supported` until their roadmap packs register. V10 and `RunIrAsync` name MCP only as a roadmap caller. `FakeDialectPack` stays a unit-test seam; end-to-end acceptance runs the golden suite on the PostgreSQL pack in slices U5–U7 and on Firebird in U9 (Decision Z4).
- Decision: 2026-12-14 (architect r16). (1) The `ErrorCodes.HttpStatus` sentence no longer lists the roadmap `mcp-key-not-found`, matching the code block (Decision Z2). (2) Before story 22.4 ships the signed cursor codec, a U5 dry run with `after` or `$skiptoken` answers 400 `cursor-invalid` through an interim codec that refuses every token ([cursor port](#keyset-order-values-cursor-port-and-translation-context)); no new code. (3) `database-error` carries the extension `sqlState` from `IErrorMapper.SqlStateOf` (PostgreSQL `PostgresException.SqlState`; Firebird `FbException.SQLSTATE`), never a provider or GDS error number; `providerErrorNumber` stays a connect-failure field of [01](01-connections.md#categorized-connect-failures). Design [03 error mapping](03-graphql.md#error-mapping) now says the same.
