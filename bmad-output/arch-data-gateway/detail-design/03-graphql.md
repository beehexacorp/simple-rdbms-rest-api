# 03 — GraphQL endpoint

**Answer first.** `POST /graphql` with header `X-Connection-Id` runs one root field per request against one table. The SDL is generated per connection from the schema snapshot. Reads use a Relay connection with a `filter` argument that uses Data API builder (DAB) operator names and parsing rules (decision 2026-12-11): `eq neq gt gte lt lte contains notContains startsWith endsWith isNull in`, combined with `and` / `or` lists, and an `orderBy` argument that is a **list of single-key objects** with `ASC` / `DESC`, so the sort order is explicit (decision L). Decision 2026-12-12: DAB-style `filter` / `orderBy` adopted; Hasura `where` / `_eq` rejected. Writes are `create<Entity>`, `update<Entity>`, `delete<Entity>` with a non-empty `filter`. The package `beehexa.graphql.query_parser` parses with GraphQL-Parser 9.5.1 and validates with our own code; no Hot Chocolate runtime. Basis: D2, D4, D5 in [ideas.md](../../brainstorm-data-gateway/ideas.md); [web-r1-1.md](../../research-data-gateway/digests/web-r1-1.md) C6–C8, C11–C12; [web-r2-1.md](../../research-data-gateway/digests/web-r2-1.md) C13; [dab-and-keyset-r3-1.md](../../research-data-gateway/digests/dab-and-keyset-r3-1.md) R10, R11, A6; AD-19 in the [spine](../arch-data-gateway.md).

## Naming decision (2026-12-12)

| Item | Adopted (DAB style) | Rejected (Hasura style) |
|---|---|---|
| Filter argument | `filter: <entity>_filter_input` | `where: <entity>_bool_exp` |
| Operators | `eq neq gt gte lt lte contains notContains startsWith endsWith isNull in` | `_eq _neq _gt _like _in _is_null` |
| Combinators | `and: [...]`, `or: [...]` | `_and`, `_or`, `_not` |
| Sort | `orderBy: [{ created_at: ASC }, { id: ASC }]` (list of single-key objects, decision L) | `order_by: { col: asc }` |
| Mutations | `createOrders`, `updateOrders(filter, item)`, `deleteOrders(filter)`, `upsertOrders(item)` (R6, Decision N 2026-12-14) | `insert_orders`, `update_orders(_set)`, `insert_orders(on_conflict)` |

Reason: the operator set maps 1:1 to QueryIR nodes ([02](02-query-ir-and-dialects.md)) and to the DAB source we learn cursor and filter algorithms from. The MCP tools and the query guide (roadmap, Decision Z2) use the same names ([07](07-mcp.md#query-language)).

## Headers

| Header | Required | Meaning |
|---|---|---|
| `X-Connection-Id` | yes | Managed connection id |
| `X-Cursor-Columns` | no | Comma list, e.g. `created_at,id`. Default: PK. PK appended as tie-breaker if missing. |
| `X-Page-Size` | no | Default 50. Over `policy.maxPageSize` (≤ 1,000) → 400 `page-size-exceeded` (never clamped). `first` argument overrides. |
| `X-Dry-Run` | no | `true` → dry run (parse, validate, compile; no target database call). Absent → real execution. The API has no default, warning or policy around it ([Dry run](#dry-run-decision-2026-12-12)) |

## SDL generation from snapshot

| Rule | Example |
|---|---|
| Entity name = `schema_table` lower snake, `public`/`dbo` schema omitted | `sales.Order Lines` → `sales_order_lines` |
| Invalid chars → `_`; leading digit or leading `__` (reserved for introspection, GraphQL October 2021 §2.1.9) → prefix `t_`, before collision resolution (Decision Y15) | `2024data` → `t_2024data`; `__row_id` → `t___row_id` |
| Collision → suffix `_2`, `_3` in snapshot order, counted against entity names and the generated type names of earlier entities (`_edge`, `_connection`, `_filter_input`, `_orderBy_input`, `_create_input`, `_update_input`, `_upsert_input`, `_mutation_result`) ([13a entity naming](13-core-pipeline-contracts.md#entity-naming)) | table `orders_edge` beside `orders` → `orders_edge_2` |
| Column names same rules, with `and` and `or` reserved for the filter combinators; original name in description | column `or` → `or_2` |
| Hidden columns and unsupported types omitted | |
| Annotations → `"""description"""` (see 06) | |
| Read-only tables (views, no PK, non-transactional storage per Decision Y18) get no mutation fields | |

Generated SDL for `orders`:

```graphql
"""Customer orders. Note: status 'hold' means awaiting payment. (annotation)"""
type orders {
  id: BigInt!
  customer_id: BigInt
  status: String!
  total: Decimal!
  created_at: DateTime!
}
type orders_edge { node: orders!  cursor: String! }
type orders_connection { edges: [orders_edge!]!  pageInfo: PageInfo!  totalCount: Int }
type PageInfo { hasNextPage: Boolean!  hasPreviousPage: Boolean!  startCursor: String  endCursor: String }

input orders_filter_input {
  and: [orders_filter_input!]  or: [orders_filter_input!]
  id: BigIntFilterInput  status: StringFilterInput  total: DecimalFilterInput
  customer_id: BigIntFilterInput  created_at: DateTimeFilterInput
}
"""Operator names follow DAB StandardQueryInputs (r3-1 R10); no extensions (decision 2026-12-12)."""
input StringFilterInput {
  eq: String neq: String gt: String gte: String lt: String lte: String
  in: [String!] isNull: Boolean
  contains: String notContains: String startsWith: String endsWith: String
}
"""Exactly one field per list item; the list order is the sort order (decision L)."""
input orders_orderBy_input { id: OrderBy  status: OrderBy  total: OrderBy  created_at: OrderBy }
enum OrderBy { ASC DESC }
input orders_create_input { customer_id: BigInt  status: String!  total: Decimal! }
input orders_update_input { customer_id: BigInt  status: String  total: Decimal }
"""Upsert input: the PK decides insert or update. A single-column identity PK (orders.id) is optional: omitted, the row is inserted and the database generates the key; supplied, the value overrides generation (Decision P3 and its clarification). Every other PK column is required (non-null)."""
input orders_upsert_input { id: BigInt  customer_id: BigInt  status: String!  total: Decimal! }
type orders_mutation_result { affectedRows: Int!  items: [orders!]! }

type Query {
  orders(filter: orders_filter_input, orderBy: [orders_orderBy_input!], first: Int, after: String): orders_connection!
}
type Mutation {
  createOrders(items: [orders_create_input!]!): orders_mutation_result!
  updateOrders(filter: orders_filter_input!, item: orders_update_input!): orders_mutation_result!
  deleteOrders(filter: orders_filter_input!): orders_mutation_result!
  upsertOrders(item: orders_upsert_input!): orders_mutation_result!
}
```

SDL is served at `GET /api/v1/connections/{id}/schema.graphql` and printed with `SDLPrinter`.

### Filter input types and custom scalars (R4)

Moved verbatim from [R4 story 2](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) on 2026-12-14 (Refined Story standard: the story keeps the acceptance, the design keeps the contract). The SDL builder gives each column the filter input of its `ScalarType`:

| GraphQL filter input | `ScalarType` | Operators |
|---|---|---|
| `StringFilterInput` | String | `eq neq gt gte lt lte in isNull contains notContains startsWith endsWith` |
| `IntFilterInput` / `BigIntFilterInput` | Int16, Int32 / Int64 | `eq neq gt gte lt lte in isNull` |
| `DecimalFilterInput` / `FloatFilterInput` | Decimal, BigDecimal / Single, Double | `eq neq gt gte lt lte in isNull` |
| `DateFilterInput` / `DateTimeFilterInput` / `TimeFilterInput` | Date / DateTime, DateTimeOffset / Time (String values) | `eq neq gt gte lt lte in isNull` |
| `BooleanFilterInput` | Boolean | `eq neq isNull` |
| `IdFilterInput` | Guid | `eq neq in isNull` |
| `NullFilterInput` | Binary, Json, Xml | `isNull` |

Custom scalars are declared only when used, with a description of their JSON form: `BigInt` (JSON number in responses, number or numeric string in input), `Decimal` (JSON string), `Date` (`yyyy-MM-dd`), `DateTime` (ISO 8601), `Base64` (base64). Shared declarations come first in the fixed order `scalar` → `PageInfo` → `OrderBy` → filter inputs (table order), then each entity in snapshot order, then `Query` and `Mutation`.

### Schema projection and data-plane wiring contracts (R4)

Moved verbatim from [R4 story 2](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) on 2026-12-14. One projection step merges the current snapshot with the annotations ([06 merge](06-analyze-and-annotations.md#merge-into-descriptions)) into a `SchemaProjection`: the effective snapshot (annotation `hidden` applied), the shared `EntityNameMap` and the descriptions. `ProjectionHash = "sha256:" + hex(SHA-256(snapshotHash + ":" + annotationsVersion))`; the effective snapshot keeps the snapshot `Hash`, so a note edit never invalidates a cursor. The OData side (CSDL serializer, `$metadata`, service document) is in [04 metadata and dry-run routes](04-odata.md#metadata-and-dry-run-routes-r4).

```csharp
// Beehexa.Rdbms.Gateway/Features/SchemaCatalog/Projection/ — consumed by Data Access (R5, R6); Agent Access (R7) is roadmap (Decision Z2)
public sealed record SchemaProjection(string ConnectionId, int SnapshotVersion, string SnapshotHash, long AnnotationsVersion,
    string ProjectionHash, SchemaSnapshot Effective, EntityNameMap Names,
    IReadOnlyDictionary<string, string> Descriptions);  // "schema.table" and "schema.table.column" → merged description
public interface ISchemaProjectionProvider             // read-through the data-plane read cache; invalidated with the snapshot and on annotation writes
{ ValueTask<Result<SchemaProjection>> GetAsync(string connectionId, CancellationToken ct); } // connection-not-found | not-analyzed | store-unavailable
public sealed class GraphQlSdlBuilder { public GraphQLDocument Build(SchemaProjection projection); public ValueTask<string> PrintAsync(GraphQLDocument document); } // SDLPrinter
public sealed class CsdlSerializer { public string Write(IEdmModel model); }                                                                 // IEdmModel.Validate, then CsdlWriter.TryWriteCsdl (Decision Y13)
public sealed class ProjectionEdmModelProvider : IEdmModelProvider;    // core story 4 port; returns the model built with descriptions for the projection that owns the effective snapshot

// Beehexa.Rdbms.Gateway/Features/DataAccess/
public sealed record DataAccessContext(ConnectionContext Connection, SchemaProjection Projection, bool CredentialsReadable); // release 1: no Environment (Decision Z2)
public interface IDataAccessContextResolver
{ ValueTask<Result<DataAccessContext>> ResolveAsync(string? connectionIdHeader, CancellationToken ct); } // connection-id-missing | connection-not-found | not-analyzed | store-unavailable
public sealed record DataAccessHeaders(bool DryRun, RequestOptions Options);
public static class DataAccessHeaderParser { public static Result<DataAccessHeaders> Parse(IHeaderDictionary headers); }

// Beehexa.Rdbms.Gateway/Features/DataAccess/DryRunQuery/ — shared by /graphql and /odata (and MCP rdbms_validate_query when MCP returns from the roadmap)
public sealed record DryRunParameter(string Name, string Type, string NativeType);       // Type = ScalarType; NativeType = NativeColumnType.Display
public sealed record DryRunStatement(string Role, string Sql, IReadOnlyList<DryRunParameter> Parameters);
public sealed record DryRunPreview(string Operation, string Table, string Sql, IReadOnlyList<DryRunParameter> Parameters,
    IReadOnlyList<DryRunStatement> Statements, IReadOnlyList<string> Warnings);         // Sql/Parameters = Main statement
public sealed class DryRunQuery
{
    public Task<Result<DryRunPreview>> RunAsync<TRequest>(IQueryPipeline<TRequest> pipeline, TRequest input,
        DataAccessContext context, RequestOptions options, CancellationToken ct);       // RunAsync with DryRun = true
    public static DryRunPreview From(QueryIR ir, CompiledCommand command);              // warnings: "<field> is nullable; NULLs sort last|first" per nullable order column
}
```

Header parsing: `X-Dry-Run` accepts `true` or `false` (case-insensitive); `X-Cursor-Columns` is a comma list of trimmed non-empty names; `X-Page-Size` is an integer ≥ 1. Any other value → 400 `validation-failed` naming the header (limits beyond that are the validator's `page-size-exceeded`).

| Route | Success | Errors |
|---|---|---|
| `GET /api/v1/connections/{id}/schema.graphql` | 200 `text/plain; charset=utf-8` | 404 `connection-not-found`, 409 `not-analyzed` (ProblemDetails) |
| `POST /graphql` + `X-Dry-Run: true` | 200 `{ "data": null, "extensions": { "dryRun": true, "operation", "table", "sql", "parameters": [ { "name", "type", "nativeType" } ], "statements": [ { "role", "sql", "parameters" } ], "warnings": [] } }` | ProblemDetails before parse; `errors[]` after |

The OData routes (`schema.csdl.xml`, `/odata/$metadata`, `/odata/`, `/odata/{**path}` dry run) are in [04](04-odata.md#metadata-and-dry-run-routes-r4).

```mermaid
flowchart LR
  H[Headers] --> P[DataAccessHeaderParser]
  P --> R[IDataAccessContextResolver: connection, policy, ServerInfo, projection]
  R --> T{Protocol}
  T -->|POST /graphql| G[GraphQlTranslator]
  T -->|GET /odata| O[ODataTranslator + ProjectionEdmModelProvider]
  G --> D[DryRunQuery: validate → registry → generate]
  O --> D
  D -->|X-Dry-Run: true| DR[200 DryRunPreview]
  D -->|no X-Dry-Run| X[R5 / R6 execution and shaping]
```

### SDL, CSDL and wiring tests (R4)

Moved from [R4 story 2](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) on 2026-12-14 (test-file paths dropped; golden roots kept as decisions). Fixtures: the core `sales-snapshot.json` ([core story 1](../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md)) and a new `scalars-snapshot.json` (`sales.all_types`: PK `id` Int64 identity plus one nullable column of each of the 17 `ScalarType` values), added to the core Testing library so each dialect's Analyze story reuses it for its SDL and CSDL fragment goldens. SDL goldens live under `goldens/r4/sdl/`, CSDL goldens under `goldens/r4/csdl/`, compared byte for byte. API cases run in-process (`WebApplicationFactory<Program>`) with a SQLite in-memory store seeded with an analyzed connection `01JFFIXTURE0000000000000000` (dialect `fake`, stored capabilities, policy 50/30/writes/count), the registry holding `FakeDialectPack` ([core story 8](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md)) and a driver spy on its connection factory. No database is involved. Package APIs used, confirmed 2026-12-14 on nuget.org and with a throw-away net10.0 probe: GraphQL-Parser 9.5.1 prints an AST with `new SDLPrinter(options).PrintAsync(ASTNode, TextWriter)`; Microsoft.OData.Edm 9.1.0 offers `CsdlWriter.TryWriteCsdl(IEdmModel, XmlWriter, out IEnumerable<EdmError>)` without the 7.x `CsdlTarget` argument.

## Filter grammar and parsing (DAB approach)

```
filter     := { (and: [filter]) | (or: [filter]) | column: comparison }*
             (multiple keys in one object = AND)
comparison := { op: value }*   (multiple ops = AND)
```

The parser walks the object fields as DAB's `GQLFilterParser` does (r3-1 R10). An `and` or `or` field builds a chain node from its list items. Any other field is a column: its operators become predicates, and they are joined with AND. Variables are resolved before mapping. Column names resolve only through the snapshot name map.

| GraphQL op (DAB name) | QueryIR | Note |
|---|---|---|
| `eq` `neq` `gt` `gte` `lt` `lte` | `Compare` | `eq: null` → error `use-is-null` |
| `in` | `In` | Empty list → 400 `empty-in-list` (decision 2026-12-12) |
| `isNull: true/false` | `IsNull` / `IsNull(negate)` | Same as DAB `IS` / `IS NOT` (R11) |
| `contains` / `notContains` | `Like(Contains)` / negated | `%v%`; value escaped first |
| `startsWith` / `endsWith` | `Like(StartsWith/EndsWith)` | `v%` / `%v` |

LIKE escaping follows DAB's `EscapeLikeString` (R11): the escape character is placed before every special character of the user text, then the wildcards are added. The escape character, its `ESCAPE` clause and the escaped set are each dialect pack's choice (`ISqlSyntax.LikeEscape`, [13 dialect table](13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)), confirmed against the engine reference: Firebird `ESCAPE '\'` with `\ % _` (`[` and `]` are not escaped); SAP SQL Anywhere `\ % _ [`, never `]` (the escape may precede only `%`, `_`, `[` or itself); PostgreSQL no clause (backslash is its default); MySQL and MariaDB `ESCAPE '|'`; SQL Server `\ % _ [`; Oracle `\ % _` only (an escape before `[` may raise ORA-01424). Firebird renders `startsWith` as `STARTING WITH` with the raw text (`ISqlSyntax.StartsWith`). Raw `_like` patterns are not offered.

## Upsert (R6, Decision N 2026-12-14)

`upsertX(item)` inserts the row, or updates it when a row with the same primary key exists. It is one statement per request in a transaction, generated per dialect from QueryIR ([02](02-query-ir-and-dialects.md)): PostgreSQL `INSERT … ON CONFLICT (pk) DO UPDATE`; MariaDB and MySQL `INSERT … ON DUPLICATE KEY UPDATE`; Firebird `UPDATE OR INSERT … MATCHING (pk)`; SQL Anywhere `INSERT … ON EXISTING UPDATE`; SQL Server (2008+) `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … SELECT … WHERE NOT EXISTS` (no `MERGE`); Oracle `MERGE`. An identity PK supplied in `item` overrides generation (Decision P3). An `item` that omits a single-column identity PK renders the Insert form, and the database generates the key (Decision P3 clarification). Rules:

| Rule | Error code |
|---|---|
| View or table without PK | `upsert-not-supported` |
| MariaDB/MySQL table with a unique key other than the PK (`ON DUPLICATE KEY UPDATE` could match it) | `upsert-ambiguous-key` |
| Missing PK column in `item`, unless the PK is one identity column | `validation-failed` |
| `policy.allowWrites=false` | `writes-disabled` |

Dry run previews the upsert SQL like any mutation. Upsert has no `filter`, so `unbounded-write` never applies.

## Query and mutation shapes

| Rule | Detail |
|---|---|
| One root field per operation | More → `one-root-field-only` |
| No nested selections except `edges.node`, `pageInfo`, `items` | |
| `first` + `after` only; `last`/`before` deferred | `hasPreviousPage` always false (Assumption, v1) |
| `orderBy` is a list of single-key objects (`[{created_at: ASC}, {id: ASC}]`); the list order forms the cursor columns, because GraphQL input-object field order is not a reliable sort order (decision L); PK appended. An item with zero or more than one key → `orderby-invalid`. When `X-Cursor-Columns` is also given it must match | else `cursor-order-mismatch` |
| `first` ≤ `policy.maxPageSize` and ≤ 1,000 (hard cap, decision 2026-12-12) | else `page-size-exceeded` (rejected, never clamped) |
| Variables supported; fragments supported inside the one root field | |
| `totalCount` selected → count query only if `policy.allowCount` | else `count-disabled` |

## Request / response examples

Read:

```http
POST /graphql
X-Connection-Id: 01JF...
X-Cursor-Columns: created_at,id
X-Page-Size: 2
Content-Type: application/json

{"query":"query($s:[String!]){ orders(filter:{and:[{status:{in:$s}},{or:[{total:{gt:100}},{customer_id:{isNull:true}}]}]}){ edges{ node{ id status total created_at } cursor } pageInfo{ hasNextPage endCursor } } }",
 "variables":{"s":["open","hold"]}}
```

```json
{ "data": { "orders": {
  "edges": [
    { "node": { "id": 41, "status": "open", "total": "120.00", "created_at": "2026-11-30T09:00:00Z" }, "cursor": "eyJ2IjoxLC..." },
    { "node": { "id": 42, "status": "hold", "total": "300.00", "created_at": "2026-12-01T00:00:00Z" }, "cursor": "eyJ2IjoxLC..." } ],
  "pageInfo": { "hasNextPage": true, "endCursor": "eyJ2IjoxLC..." } } },
  "extensions": { "compiledSqlHash": "b1f3...", "durationMs": 14 } }
```

Update:

```json
{"query":"mutation{ updateOrders(filter:{id:{in:[41,42]}}, item:{status:\"closed\"}){ affectedRows items{ id status } } }"}
```

```json
{ "data": { "updateOrders": { "affectedRows": 2, "items": [ {"id":41,"status":"closed"}, {"id":42,"status":"closed"} ] } } }
```

## Mutation endpoint contract (R6)

Moved unchanged from [R6 story 1](../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md) on 2026-12-14 (product owner; the story keeps the acceptance cases).

- A real mutation answers 200 `{ "data": { "<field>": { "affectedRows": n, "items": [...] } }, "extensions": { "durationMs": d, "compiledSqlHash": h } }`.
- `affectedRows` is the executor's affected-row count (sum of the `Main` counts), passed through unchanged; for `upsertX` the executor has already normalized it to 1 per upserted row, so the endpoint adds no per-dialect rule.
- `items` holds the rows returned by the pack's returned-row strategy (`Returning`, `Output` or `ReselectByKey`; deletes read the rows before deleting), with only the selected fields, shaped like query nodes. When `items` is not selected, the translator sends an empty `Select` and no returning statement is generated.
- An update or delete whose filter matches no row answers 200 with `affectedRows: 0` and `items: []`.
- The dry run returns the shared dry-run preview in `extensions` with `operation` `insert|update|delete|upsert` and every statement (`Main`, `CaptureKeys`, `ReadBefore`, `ReadBack`) with parameter names and types.
- `write-limit-exceeded` answers HTTP 400 with `errors[0].extensions` `code`, `limit` (1,000) and `affected` ([registry](10-minimal-api-catalog.md#error-code-registry)); nothing is written.
- Idempotency (Decision Y4): not supported in this phase. A mutation is sent with `POST`, which is not idempotent ([RFC 9110 §9.2.2](https://www.rfc-editor.org/rfc/rfc9110.html#name-idempotent-methods)); clients must not blindly retry `create…` after a timeout or a lost response, and should first read the row by its key. The gateway ignores an `Idempotency-Key` header ([04 idempotency of creates](04-odata.md#idempotency-of-creates)).

```csharp
// Beehexa.Rdbms.Gateway/Features/DataAccess/GraphQl/
public static class GraphQlMutationPayloadWriter
{
    public static void Write(Utf8JsonWriter json, GraphQlShape shape, PipelineOutcome.Write outcome);   // { "<RootResponseKey>": { affectedRows, items } }
}
public static class GraphQlErrorWriter                                   // shared with R5 story 2
{
    public static IResult Errors(GatewayError error, IReadOnlyList<object> path, string traceId);      // status from the registry
}
```

| Mutation | Request example | `data.<field>` |
|---|---|---|
| create | `createOrders(items:[{customer_id:7,status:"open",total:"55.5",created_at:"2026-12-14T09:00:00Z"}]){ affectedRows items{ id status } }` | `{ "affectedRows": 1, "items": [ { "id": 43, "status": "open" } ] }` |
| update | `updateOrders(filter:{id:{eq:7}}, item:{status:"closed"}){ affectedRows items{ id status } }` | `{ "affectedRows": 1, "items": [ { "id": 7, "status": "closed" } ] }` |
| delete | `deleteOrders(filter:{id:{eq:7}}){ affectedRows items{ id } }` | `{ "affectedRows": 1, "items": [ { "id": 7 } ] }` |
| upsert | `upsertOrders(item:{id:7,customer_id:7,status:"open",total:"55.5",created_at:"…"}){ affectedRows items{ id } }` | `{ "affectedRows": 1, "items": [ { "id": 7 } ] }` |

```mermaid
sequenceDiagram
  participant C as Client
  participant G as /graphql
  participant P as Core pipeline
  participant X as Executor (transaction)
  C->>G: POST mutation (X-Connection-Id)
  G->>P: RunAsync → translate, validate guards, generate W1/W3/W4/W5
  alt guard fails
    P-->>G: writes-disabled / unbounded-write / …
    G-->>C: 4xx errors[] (data null)
  else X-Dry-Run: true
    P-->>G: DryRun(ir, command)
    G-->>C: 200 data null, extensions.dryRun
  else execute
    P->>X: Begin, statements, Commit
    X-->>P: AffectedRows, rows
    G-->>C: 200 { affectedRows, items }
  end
```

## Dry run (decision 2026-12-12)

The API is neutral: header `X-Dry-Run: true` → dry run; header absent → real execution. No API-side default, warning, confirmation or policy. There is no separate validate endpoint. The console's "Dry run" toggle is off by default and is only a UI control ([08](08-bff-and-client.md#playground)); no confirmation exists for any write (Decision Y1).

| Step | Dry run | Real execution |
|---|---|---|
| Parse, validate, compile | ✅ | ✅ |
| Open target connection | ❌ never | ✅ |
| Response | `data: null`, `extensions.dryRun: true`, `extensions.sql`, `extensions.parameters: [{name, type, nativeType}]` (no values) | Rows or mutation result |
| Invalid query | HTTP 400 with `errors[].extensions.code` | Same |

```json
{ "data": null, "extensions": { "dryRun": true, "operation": "select", "table": "sales.orders",
  "sql": "SELECT \"id\", ... WHERE (\"status\" IN (@p0, @p1)) ... LIMIT 51",
  "parameters": [ { "name": "@p0", "type": "String", "nativeType": "varchar(20)" }, { "name": "@p1", "type": "String", "nativeType": "varchar(20)" } ] } }
```

Dry run applies to queries and mutations alike, so a mutation can be previewed without changing data. It is one use case (`DryRunQuery`) shared by `/graphql` and `/odata`; MCP `rdbms_validate_query` ([07](07-mcp.md)) reuses it when MCP returns from the roadmap (Decision Z2). Execution guards that need the target (`statement-timeout`, `database-error`, `schema-drift`) cannot occur in a dry run.

## Error mapping

Parse and validation errors return **HTTP 400** with `errors[]` and `extensions.code` (decision 2026-12-12: invalid queries are 400). A missing `X-Connection-Id` returns HTTP 400 `connection-id-missing` and an unknown one 404 `connection-not-found`, as ProblemDetails before parsing. Execution errors keep `errors[]` with the HTTP status listed in the [error-code registry](10-minimal-api-catalog.md#error-code-registry), which defines every code below.

| Code (`extensions.code`) | Cause |
|---|---|
| `syntax-error` | GraphQL-Parser exception, with line/column |
| `one-root-field-only` | More than one root field |
| `unknown-table`, `unknown-column` | Validator |
| `validation-failed` | Unsupported construct, for example a subscription, an unknown argument, a missing variable, or a directive: `@include` and `@skip` are not supported (Decision Y7) |
| `use-is-null`, `type-mismatch`, `empty-in-list`, `orderby-invalid` | Validator: `use-is-null` for `eq: null`, `neq: null` or a null inside `in`; `type-mismatch` also for a Json or Xml column outside `isNull` and for `contains`/`notContains`/`startsWith`/`endsWith` on a non-String column (Decision Y6) |
| `unbounded-write`, `table-read-only`, `writes-disabled` | Write guards (AD-9) |
| `upsert-not-supported`, `upsert-ambiguous-key` | Upsert guards ([Upsert](#upsert-r6-decision-n-2026-12-14)) |
| `write-limit-exceeded` | Over the 1,000-row write limit (Decision P5): an insert with more than 1,000 items (validator), or an update, delete or upsert affecting more than 1,000 rows (executor, rolled back); `extensions.limit` and `extensions.affected` |
| `cursor-invalid`, `cursor-order-mismatch`, `cursor-stale-schema`, `cursor-expired`, `cursor-requires-unique-key`, `cursor-column-type` | [05](05-cursor-pagination.md#invalidation-rules) |
| `page-size-exceeded`, `query-too-complex`, `count-disabled` | Policy |
| `credentials-unreadable` | Connection secret cannot be decrypted ([00](00-system-store-and-bootstrap.md#startup-sequence)) |
| `statement-timeout` | Executor |
| `schema-drift` | Driver says a table or column is missing: snapshot is behind the database; run analyze |
| `database-error` | Other driver error: fixed message `The database reported an error.` and the extension `sqlState` when the pack's `IErrorMapper.SqlStateOf` returns one (PostgreSQL SQLSTATE; Firebird `FbException.SQLSTATE`), as in [13a read and write execution](13-core-pipeline-contracts.md#read-and-write-execution); no driver message and no provider or GDS error number |

```json
{ "errors": [ { "message": "updateOrders requires a non-empty filter", "path": ["updateOrders"],
  "extensions": { "code": "unbounded-write", "traceId": "00-..." } } ] }
```

## Package API `beehexa.graphql.query_parser`

Note (2026-12-14): no package with this name is published on nuget.org or on the HexaSync private feed. It is our own project `Beehexa.Rdbms.GraphQL` ([09](09-structure-fsd-ddd.md)). The runtime translator contract is `GraphQlTranslator : IQueryTranslator<GraphQlRequest>` in [13a GraphQL translator](13-core-pipeline-contracts.md#graphql-translator), built by [core story 3](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-translate-graphql-to-queryir.md); it supersedes `GraphQLQueryParser` below for request translation ([13 Notes](13-core-pipeline-and-dialect-packs.md#notes)).

```csharp
public sealed class GraphQLSchemaBuilder {
    public GraphQLSchemaModel Build(SchemaSnapshot snapshot, AnnotationSet notes); // names, types
    public string PrintSdl(GraphQLSchemaModel model);                             // SDLPrinter
}
public sealed class GraphQLQueryParser {
    public GraphQLParseResult Parse(string query, JsonElement? variables, string? operationName,
                                    GraphQLSchemaModel model, QueryContext ctx); // ctx: cursor cols, page size, cursor codec
}
public sealed record GraphQLParseResult(QueryIR? Query, IReadOnlyList<GraphQLError> Errors, ResponseShape Shape);
public sealed class GraphQLResponseWriter {
    public void Write(Utf8JsonWriter w, ResponseShape shape, ExecutionResult result);
}
```

The package depends only on `beehexa.rdbms.core` and GraphQL-Parser. It does not open connections.

## Deferred

`last`/`before`, introspection queries (`__schema`), subscriptions, aggregates, multiple root fields. Introspection may be added if client tools need it; the SDL endpoint covers agents and the playground.

## Delivery and testing (Decision N, 2026-12-14)

Delivery (Decision P1, 2026-12-14, see [13](13-core-pipeline-and-dialect-packs.md#plan-impact-decision-p1)): the [core pipeline epic](../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) owns the GraphQL → QueryIR translator (reads, mutations and upsert), the validator and the base SQL generators; R4 generates the SDL; R5 ships the `/graphql` read endpoint, cursor pages and the playground, and R6 the `create`/`update`/`delete`/`upsert` mutation endpoint, both accepted first on PostgreSQL (the reference dialect, Decision Z3) in the UI-visible slices U5 (dry-run preview), U6 (reads) and U7 (writes) of the [spine](../arch-data-gateway.md#delivery-slices) (Decision Z4); each dialect's read and write SQL are the Read SQL and Write SQL and errors stories of its dialect pack, shared by GraphQL and OData: PostgreSQL, then Firebird in U9; the other packs are roadmap (Decision Z3; O3 story structure kept); MCP tools are roadmap (Decision Z2). Testing follows the [spine testing policy](../arch-data-gateway.md#testing-policy-decisions-n4-and-o2): golden SQL with mocked drivers by default; real-DB tests only when designated (`[Trait("Category","RealDb")]`), with mandatory cleanup.

## Notes

- Decision: 2026-12-14 (P1 consolidation). LIKE escaping is a pack choice; the text no longer says that every dialect emits `ESCAPE '\'` (Firebird and SQL Anywhere do not escape `]`, PostgreSQL writes no clause, MySQL and MariaDB use `ESCAPE '|'`). Dry-run parameters are `{name, type, nativeType}` (`type` = `ScalarType`, `nativeType` = the column's native type text), the same shape as MCP `rdbms_validate_query` ([07](07-mcp.md)). The SQL Server upsert form follows its pack design (no `MERGE`).
- Decision: 2026-12-14 (Decision P3, user). An upsert on an identity PK is allowed; the supplied key overrides generation.
- Decision: 2026-12-14 (Decisions Y1, Y4, Y6, Y7; user and architect R&D). No confirmation exists for any mutation; the console Dry run toggle is off by default. Create idempotency is not supported in this phase. `@include` and `@skip` return `validation-failed`; a null inside `in` returns `use-is-null`; Json/Xml filters other than `isNull` and string operators on non-String columns return `type-mismatch`.
- Decision: 2026-12-14 (Decision Y11, architect; divergences from the E07 refinement). `orders_upsert_input.id` is optional (a single-column identity PK, per the P3 clarification); the error mapping lists `write-limit-exceeded`.
- Decision: 2026-12-14 (Decision P3 clarification, user). An upsert whose `item` omits a single-column identity PK is rendered as an insert and the database generates the key; a missing non-identity PK column stays `validation-failed`.
- Decision: 2026-12-14 (Decision Y15, architect R&D; PR review finding 3). Generated names could break the SDL: a column `__id` gave a field that GraphQL reserves ([October 2021 §2.1.9 Names](https://spec.graphql.org/October2021/#sec-Names): any Name within a GraphQL type system "must not start with two underscores `__` unless it is part of the introspection system"), and a table `orders_edge` gave the same type name as the edge type of `orders`. `EntityNaming` now escapes a leading `__` before collision resolution and allocates names against the generated type names and the filter combinators; the SDL builder and the GraphQL translator read the same `EntityNameMap` ([13a entity naming](13-core-pipeline-contracts.md#entity-naming)).
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). `DataAccessContext` has no `Environment` in release 1 (the environment is roadmap with MCP and was read by no data-access decision; the playground shows the connection name from the connection DTO). The dry-run use case is shared by `/graphql` and `/odata`; the MCP `rdbms_validate_query` reuse and the MCP query-guide naming are marked roadmap. The dry-run example shows PostgreSQL SQL, and the delivery paragraph names PostgreSQL as the reference dialect and slices U5–U7 and U9.
- Decision: 2026-12-14 (architect r16). The `database-error` row follows 13a and the PostgreSQL and Firebird designs: the error carries the extension `sqlState` from `IErrorMapper.SqlStateOf`, not a provider error number. `providerErrorNumber` stays a field of the connect failures in [01](01-connections.md#categorized-connect-failures).
