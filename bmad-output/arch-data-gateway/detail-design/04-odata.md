# 04 — OData endpoint

**Answer first.** `/odata/{entitySet}` with header `X-Connection-Id` supports `GET` (collection, by key), `POST` (create), `PATCH`, `PUT` (upsert, R6) and `DELETE` by key. An `EdmModel` is built at runtime from the schema snapshot and cached by snapshot hash. `ODataQueryOptionParser` (Microsoft.OData.Core 9.1.0) parses `$filter`, `$orderby`, `$select`, `$top`, `$count`; our code maps the AST to QueryIR with an allowlisting `QueryNodeVisitor`, the same pattern as Data API builder (DAB) ([dab-and-keyset-r3-1.md](../../research-data-gateway/digests/dab-and-keyset-r3-1.md) R12, R13, A7, A8; AD-19). `$skiptoken` is our opaque keyset cursor inside `@odata.nextLink`. No AspNetCore.OData routing. Basis: D2, D5 in [ideas.md](../../brainstorm-data-gateway/ideas.md); [web-r1-1.md](../../research-data-gateway/digests/web-r1-1.md) C1–C5; [web-r2-1.md](../../research-data-gateway/digests/web-r2-1.md) C1–C9.

## Endpoints

| Method | Path | Result |
|---|---|---|
| GET | `/odata/$metadata` | CSDL XML for the connection (header required) |
| GET | `/odata/` | Service document |
| GET | `/odata/orders?$filter=…&$orderby=…&$select=…&$top=…` | Page + `@odata.nextLink` |
| GET | `/odata/orders(42)` or `/odata/order_lines(order_id=1,line_no=2)` | One entity or 404 `key-not-found` |
| POST | `/odata/orders` | 201 + `Location` + entity, or 204 + `Location` with `Prefer: return=minimal` (C4); with `return=minimal` the statement still returns the PK columns, so `Location` names a generated key |
| PATCH | `/odata/orders(42)` | Merge update; 204 or 200 with `Prefer: return=representation` (C5) |
| PUT | `/odata/orders(42)` | Upsert by key (R6, Decision N 2026-12-14): replaces the row, or inserts it when the key does not exist (OData 4.01 upsert); 201 + `Location` + entity whether it inserted or replaced (Decision Y12, user), or 204 + `Location` + `OData-EntityId` with `Prefer: return=minimal`; an identity key in the URL overrides generation (Decision P3). Same per-dialect SQL and errors (`upsert-not-supported`, `upsert-ambiguous-key`) as GraphQL `upsertX` ([03](03-graphql.md#upsert-r6-decision-n-2026-12-14)) |
| DELETE | `/odata/orders(42)` | 204 |

No update or delete by filter (non-standard; AD-9). Entity sets for views or tables without PK expose GET only; a keyless table or view is read through a function import of the same name (`GET /odata/open_orders`, see [EdmModel from snapshot](#edmmodel-from-snapshot)).

Delivery (Decision N, 2026-12-14; revised by Decision P1, see [13](13-core-pipeline-and-dialect-packs.md#plan-impact-decision-p1)): the [core pipeline epic](../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) owns the OData → QueryIR translator and the EdmModel builder (core story 4), the validator and the base SQL generators; R4 serializes the CSDL; R5 ships the `/odata` read endpoint and `$skiptoken` pages with the playground OData mode, and R6 the POST, PATCH, PUT (upsert) and DELETE endpoint, both accepted first on PostgreSQL (the reference dialect, Decision Z3); each dialect's read and write SQL are the Read SQL and Write SQL and errors stories of its dialect pack, shared by OData and GraphQL (Decision O3), in the release-1 order PostgreSQL → Firebird; SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and SQL Server 2008 / 2008 R2 are on the product roadmap and Oracle is set aside. In the UI-visible slices (Decision Z4) the OData dry run ships in U5, `/odata` reads and `$skiptoken` pages in U6 and the OData writes in U7, all on PostgreSQL; Firebird follows in U9. Testing follows the [spine testing policy](../arch-data-gateway.md#testing-policy-decisions-n4-and-o2): golden SQL with mocked drivers by default; real-DB tests only when designated (`[Trait("Category","RealDb")]`), with mandatory cleanup.

Every request accepts `X-Dry-Run: true` (decision 2026-12-12): the gateway parses and compiles, returns `{ "@beehexa.dryRun": true, "sql": "…", "parameters": [{"name","type","nativeType"}] }` (the shared dry-run preview of [03](03-graphql.md#dry-run-decision-2026-12-12)) and never touches the target database; without the header it executes. The API sets no default and adds no warning; same use case as GraphQL ([03](03-graphql.md#dry-run-decision-2026-12-12)).

Because the model differs per connection, `$metadata` without the header is impossible from a plain browser URL. The console sends the header (MCP, which would also send it, is on the product roadmap, Decision Z2). Also offered: `GET /api/v1/connections/{id}/schema.csdl.xml` for tools that cannot set headers.

## EdmModel from snapshot

The build follows DAB's `EdmModelBuilder` (r3-1 R12). Each table gets an `EdmEntityType`, each column an `AddStructuralProperty` with the EDM type from the column's scalar type, and the PK columns become keys. All entity sets go in one `EdmEntityContainer`. Our source is the schema snapshot, not a runtime config file.

| Snapshot | EDM |
|---|---|
| Namespace | `Beehexa.Rdbms.C<connectionId>`: the letter `C` followed by the full 26-character ULID of the connection, for example `Beehexa.Rdbms.C01JF8ZQ3K4V7N2M9X5T6R1W0YBD`. The `C` makes the segment a valid CSDL `SimpleIdentifier` (a ULID may start with a digit); the full id keeps namespaces unique (no shortened form) |
| Table | `EdmEntityType` + `EdmEntitySet`, name rules same as GraphQL (03) |
| PK | `AddKeys`; composite allowed |
| Table without PK, view | Entity type keyed by a unique NOT NULL index if one exists. Otherwise (keyless) no entity type or entity set, because CSDL 4.01 §6.5 requires the type of an entity set to have a key: the rows are a `ComplexType` with the entity name, returned as `Collection(…)` by a parameterless, non-composable function in the namespace `Beehexa.Rdbms.C<connectionId>.Keyless` and its `FunctionImport` with the entity name and `IncludeInServiceDocument="true"` (Decision Y13). `GET /odata/open_orders` (or `open_orders()`) reads it with the same query options as an entity set; there is no key-addressed GET and no write. Paging follows [05](05-cursor-pagination.md#tie-breaker-and-uniqueness): views page with caller-declared unique `X-Cursor-Columns`, otherwise one page only. The EDM model does not depend on request headers ([05](05-cursor-pagination.md#tie-breaker-and-uniqueness)) |
| Column | `EdmStructuralProperty` with type from the map in 02, nullability, `MaxLength`, `Precision`, `Scale` |
| Annotation note | `Org.OData.Core.V1.Description` |
| Read-only | `Org.OData.Capabilities.V1.InsertRestrictions/UpdateRestrictions/DeleteRestrictions` = false on keyed sets of views, tables without PK and non-transactional tables (Decision Y18) |
| Computed / identity | `Org.OData.Core.V1.Computed` |

Model build cost runs once per snapshot hash and annotations version: the gateway host uses R4's `ProjectionEdmModelProvider`, keyed by `(connectionId, snapshotHash, annotationsVersion)`, so annotation edits refresh descriptions and hidden columns; the core `EdmModelCache` (LRU, 200 models, keyed by snapshot hash) is the default for core tests ([core story 4](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-translate-odata-to-queryir.md)).

## Metadata and dry-run routes (R4)

Moved verbatim from [R4 story 2](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) on 2026-12-14. R4 serializes the `EdmModel` of the schema projection with `CsdlSerializer` (`IEdmModel.Validate`, then `CsdlWriter.TryWriteCsdl`; a non-empty `errors` from either is a 500 and a logged defect, because the writer alone serializes a keyless entity set without error, Decision Y13) and wires these routes; the projection, header parser and `DryRunQuery` contracts are in [03](03-graphql.md#schema-projection-and-data-plane-wiring-contracts-r4).

| Route | Success | Errors |
|---|---|---|
| `GET /api/v1/connections/{id}/schema.csdl.xml` | 200 `application/xml` | 404 `connection-not-found`, 409 `not-analyzed` (ProblemDetails) |
| `GET /odata/$metadata` + `X-Connection-Id` | 200 `application/xml`, `OData-Version: 4.0` | 400 `connection-id-missing`, 404 `connection-not-found`, 409 `not-analyzed` (OData error body) |
| `GET /odata/` + `X-Connection-Id` | 200 `{ "@odata.context": "<root>/odata/$metadata", "value": [ { "name": "orders", "kind": "EntitySet", "url": "orders" }, { "name": "open_orders", "kind": "FunctionImport", "url": "open_orders" } … ] }`; a keyless set is listed as a `FunctionImport` ([OData JSON Format 4.01 §5](https://docs.oasis-open.org/odata/odata-json-format/v4.01/odata-json-format-v4.01.html#sec_ServiceDocument)) | same |
| `GET /odata/{**path}` + `X-Dry-Run: true` | 200 `{ "@beehexa.dryRun": true, "operation", "table", "sql", "parameters", "statements", "warnings" }` | OData error body |

`/odata/$metadata` returns the same bytes as `schema.csdl.xml`. Tests and the `goldens/r4/csdl/` golden root: [03 SDL, CSDL and wiring tests](03-graphql.md#sdl-csdl-and-wiring-tests-r4).

## Supported query options

| Option | Support | Note |
|---|---|---|
| `$filter` | Yes | See mapping |
| `$orderby` | Yes | Must equal cursor columns when `X-Cursor-Columns` given |
| `$select` | Yes | Hidden columns rejected |
| `$top` | Yes | Total cap across all pages (OData semantics, decision 2026-12-12): the client receives at most `$top` rows in total; each next link carries the remaining count. Not the page size |
| `$skip` | No | 400 `skip-not-supported`; use `@odata.nextLink` |
| `$skiptoken` | Yes | Our keyset token; parsed by us, not by OData lib (C3) |
| `$count=true` | If `policy.allowCount` | Total across pages, ignores `$top` (C2) |
| `$expand`, `$apply`, `$search`, `$compute` | No | 400 `option-not-supported` |
| `Prefer: odata.maxpagesize=n` | Yes | Page size; else `X-Page-Size`; else 50. Over `policy.maxPageSize` (≤ 1,000) → 400 `page-size-exceeded`; the gateway rejects rather than clamps, the same rule as GraphQL and the list contract (decision L). Response echoes `Preference-Applied` |

## `$filter` mapping

`ODataFilterVisitor : QueryNodeVisitor<FilterNode>` follows DAB's `ODataASTVisitor` (r3-1 R13). DAB overrides only BinaryOperator, UnaryOperator, SingleValuePropertyAccess, Constant and Convert nodes, and every node kind it does not override is rejected. We add `InNode` and the three string functions. Constants always become `Value` parameters, as DAB parameterizes `ConstantNode`. The result is the same QueryIR operator set as GraphQL (03), so `contains` uses the same LIKE escaping.

| OData node | QueryIR |
|---|---|
| `BinaryOperatorNode` eq ne gt ge lt le | `Compare` |
| `eq null` / `ne null` | `IsNull` / `IsNull(negate)` |
| `and` / `or` | `And` / `Or` (flattened) |
| `UnaryOperatorNode not` | `Not` |
| `InNode` (`status in ('open','hold')`) | `In`; empty list `in ()` → 400 `empty-in-list` |
| `contains(col,'x')`, `startswith`, `endswith` | `Like` |
| `ConvertNode` | Unwrapped; constant converted to column type |
| `has`, arithmetic, other functions, lambda `any/all` | 400 `filter-not-supported` |

Operator and function names are case-insensitive in 4.01 (C3).

## Keyset via `$skiptoken`

1. First request: no token. Server orders by cursor columns + PK, fetches `min(pageSize, remaining $top)+1`.
2. If the extra row exists and the `$top` total is not reached, add `@odata.nextLink` = same path + original `$filter`, `$orderby`, `$select` + remaining `$top` + `$skiptoken=<token>`.
3. Final page: no `@odata.nextLink` (C1).
4. Clients treat the link as opaque and must not append options (C1). If the server sees a token with different `$filter`/`$orderby`, it returns 400 `cursor-invalid`.

Token format is shared with GraphQL (05). The filter hash is included for OData to detect changed queries.

## Example

```http
GET /odata/orders?$filter=status in ('open','hold') and (total gt 100 or customer_id eq null)&$orderby=created_at,id&$select=id,status,total,created_at
X-Connection-Id: 01JF...
Prefer: odata.maxpagesize=2
```

```json
{ "@odata.context": "https://gw/odata/$metadata#orders(id,status,total,created_at)",
  "value": [
    { "id": 41, "status": "open", "total": 120.00, "created_at": "2026-11-30T09:00:00Z" },
    { "id": 42, "status": "hold", "total": 300.00, "created_at": "2026-12-01T00:00:00Z" } ],
  "@odata.nextLink": "https://gw/odata/orders?$filter=...&$orderby=created_at,id&$select=id,status,total,created_at&$skiptoken=eyJ2IjoxLC..." }
```

Compiled SQL is identical to the example in [02](02-query-ir-and-dialects.md).

Create:

```http
POST /odata/orders
X-Connection-Id: 01JF...
Content-Type: application/json

{ "customer_id": 7, "status": "open", "total": 55.5 }
```

201, `Location: https://gw/odata/orders(43)`, body = created entity (re-read by PK where the dialect lacks `RETURNING`).

PATCH `/odata/orders(43)` body `{ "status": "closed" }` → `UPDATE … SET status=@p0 WHERE id=@p1`; 0 rows → 404 `key-not-found`.

Conditional headers (`If-Match`, `If-None-Match`): see [Conditional requests](#conditional-requests-if-match-and-if-none-match). The gateway sends no ETags.

## Conditional requests (`If-Match` and `If-None-Match`)

Decision Y2 (2026-12-14, R&D; replaces the former Assumption "`If-Match` other than `*` → 412"). The gateway has no ETags: no response carries an `ETag` header or `@odata.etag`, and the model declares no `Core.OptimisticConcurrency`, because there is no row-version concept across dialects. A 428 `if-match-required` therefore never occurs on `/odata`: OData requires it only for a resource that requires optimistic concurrency ([OData 4.01 Part 1 §8.2.4 and §11.4.1.1](https://docs.oasis-open.org/odata/odata/v4.01/odata-v4.01-part1-protocol.html#sec_HeaderIfMatch)). The headers are still evaluated, because with no entity tag every condition has a defined value ([RFC 9110 §13.1.1, §13.1.2](https://www.rfc-editor.org/rfc/rfc9110.html#name-if-match)).

| Rule | Behavior | Source |
|---|---|---|
| When | After the normal checks (connection, parse, translate, validate, existence of the entity set) and just before the statement runs. Any error of those checks wins. A request that would answer 404 without the headers still answers 404 (`unknown-entity`; `key-not-found` for GET, PATCH and DELETE on a missing key) | RFC 9110 §13.2.1: "A server MUST ignore all received preconditions if its response to the same request without those conditions … would have been a status code other than a 2xx (Successful) or 412" |
| Order | `If-Match` first, then `If-None-Match` | RFC 9110 §13.2.2 |
| `If-Match: *` | True when the target exists. An entity set always exists; a key-addressed entity exists when a row has that key | RFC 9110 §13.1.1, step 1 |
| `If-Match: "<etag>"` (any list of entity tags) | Always false, because no representation has an entity tag; the method is not performed | RFC 9110 §13.1.1, steps 2–3 ("MUST NOT perform the requested method if the condition evaluates to false") |
| `If-None-Match: *` | False when the target exists: GET answers 304 Not Modified with no body, every other method 412 | RFC 9110 §13.1.2, step 1 and "MUST respond with … 304 … GET or HEAD or … 412 … for all other request methods"; OData 4.01 Part 1 §8.2.5 |
| `If-None-Match: "<etag>"` | Always true (no tag can match); the header has no effect | RFC 9110 §13.1.2, step 3 |
| `*` mixed with entity tags in one header | 400 `validation-failed` | RFC 9110 §13.1.1 and §13.1.2: "syntactically invalid" |
| PUT with `If-Match: *` | Processed as an update, never as an insert: the endpoint sends an `Update` QueryIR by key; success → 201 with `Location` like every successful PUT (Decision Y12); 0 rows → 412 | OData 4.01 Part 1 §8.2.4 ("processed as an update and not an insert"; "if the addressed entity does not exist the provided ETag value is considered not to match"), §11.4.4 |
| PUT with `If-None-Match: *` | Processed as an insert, never as an update: the endpoint sends an `Insert` QueryIR with the key from the URL; success → 201 Created with `Location` | OData 4.01 Part 1 §8.2.5 and §11.4.4 ("MUST NOT be treated as an update"); RFC 9110 §9.3.4 (201 when PUT creates) |
| Dry run | Preconditions are not evaluated (no target call); the preview shows the statement form the headers select (`Update` or `Insert` for PUT) and adds the warning "preconditions are evaluated only on execution" | Decision D (no target call in a dry run) |

| Request | `If-Match: *` | `If-Match: "<etag>"` | `If-None-Match: *` | `If-None-Match: "<etag>"` |
|---|---|---|---|---|
| GET entity set | 200 | 412 `precondition-failed` | 304, no body | 200 |
| GET by key, row exists | 200 | 412 | 304, no body | 200 |
| POST to the entity set | 201 / 204 | 412 | 412 | 201 / 204 |
| PATCH, row exists | 204 / 200 | 412 | 412 | 204 / 200 |
| PUT, row exists | `Update` → 201 / 204 | 412 | 412 | upsert → 201 / 204 |
| PUT, no row | 412 | 412 | `Insert` → 201 / 204 | upsert → 201 / 204 |
| DELETE, row exists | 204 | 412 | 412 | 204 |
| GET, PATCH or DELETE by key, no row | 404 `key-not-found` | 404 `key-not-found` | 404 `key-not-found` | 404 `key-not-found` |

Every successful PUT, whichever statement the headers select, answers 201 with `Location` (204 with `Location` and `OData-EntityId` under `return=minimal`); the status does not depend on whether the row was inserted or replaced (Decision Y12, user; supersedes the 200 cells of Decision Y2 for PUT).

Existence test: the outcome comes from the statement itself where it can (GET reads the row; PUT with `If-Match: *` gets 0 affected rows; PATCH and DELETE with `If-Match: *` keep their 0-row → 404 rule). Only PATCH and DELETE with `If-Match: "<etag>"` or `If-None-Match: *`, and PUT with `If-None-Match: *`, run a key-existence read first: the core key-addressed `Select` of the PK columns with `Limit 1`, through the read pipeline, just before the write. It is not inside the write's transaction, so a concurrent change between the two surfaces as the write's own error (`unique-violation` 409 or `key-not-found` 404). Every 412 leaves no observable change (OData 4.01 Part 1 §8.2.4, §8.2.5).

## Idempotency of creates

Decision Y4 (2026-12-14, R&D): not supported in this phase. `POST` is not idempotent ([RFC 9110 §9.2.2](https://www.rfc-editor.org/rfc/rfc9110.html#name-idempotent-methods): "A client SHOULD NOT automatically retry a request with a non-idempotent method unless it has some means to know that the request semantics are actually idempotent … or some means to detect that the original request was never applied"), so clients must not blindly retry a create (`POST`, GraphQL `create…`): after a timeout or a lost response, read the row by its key first. The OData 4.01 Protocol defines no idempotency mechanism for Create (§11.4.2); its `continue-on-error` preference (§8.2.8.3) only controls batch processing. The `Idempotency-Key` header ([draft-ietf-httpapi-idempotency-key-header-09](https://datatracker.ietf.org/doc/draft-ietf-httpapi-idempotency-key-header/), an Internet-Draft, 2026-11-21) is opt-in per resource, and "without a priori knowledge, a general client cannot assume the server will respect this request" (§2.5.1); the gateway does not document it, ignores the header and stores no keys. `PUT` and `DELETE` by key are idempotent methods (RFC 9110 §9.2.2); a repeated `DELETE` answers 404 `key-not-found`.

## Read endpoint contract (R5)

Moved unchanged from [R5 story 5](../../initiative-data-gateway/tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-odata.md) on 2026-12-14 (product owner; the story keeps the acceptance cases).

- Response annotations use the OData 4.0 names `@odata.context`, `@odata.count`, `@odata.nextLink` with `OData-Version: 4.0` and `Content-Type: application/json;odata.metadata=minimal`; the 4.01 short names are not emitted.
- Page size: `Prefer: odata.maxpagesize=n`, else `X-Page-Size`, else the connection's default page size (policy, else `defaults.pageSize` 50). When `odata.maxpagesize` was sent and accepted, the response carries `Preference-Applied: odata.maxpagesize=<n>`.
- `$top=N` caps rows across all pages: each page returns `min(pageSize, remaining)` rows at most; the next link carries `$top=<remaining − rowsReturned>`; when that remaining count is 0 or the executor reports `HasMore = false`, there is no `@odata.nextLink`.
- `@odata.nextLink` is the absolute URL `<scheme>://<host><pathBase>/odata/<entitySet>?` followed by the original `$filter`, `$orderby`, `$select` (re-encoded), the remaining `$top` when `$top` was sent, and `$skiptoken=<token>` over the last returned row ([05 token format](05-cursor-pagination.md#token-format)). `$count` is not carried; page size and `X-Cursor-Columns` are headers that the client resends.
- `@odata.count` appears on the first page only (the total across pages, ignoring `$top`).
- Key-addressed GET returns the entity object with `@odata.context` `…#<entitySet>/$entity`.
- A keyless set (Decision Y13) answers with `@odata.context` `<root>/odata/$metadata#Collection(<namespace>.<entity>)` ([OData JSON Format 4.01 §10](https://docs.oasis-open.org/odata/odata-json-format/v4.01/odata-json-format-v4.01.html#sec_ContextURL)); its `@odata.nextLink` uses the same path `<entity>`.
- Every failure is the OData error body with the registry status and the `traceId` in the `X-Trace-Id` response header.

```csharp
// Beehexa.Rdbms.Gateway/Features/DataAccess/OData/
public sealed class ODataReadEndpoint;                                   // GET /odata/{**path}; dry run delegates to R4 DryRunQuery
public sealed record ODataPageInput(ODataShape Shape, PipelineOutcome.Read Outcome, int PageSize, Uri RequestUri,
    bool Ieee754Compatible, CursorBinding? Binding);                     // Binding null on SinglePage sets and key-addressed reads
public static class ODataPageWriter
{
    public static void Write(Utf8JsonWriter json, ODataPageInput input, ICursorCodec cursors);    // collection page
    public static void WriteEntity(Utf8JsonWriter json, ODataPageInput input);                    // key-addressed; caller checks 0 rows → key-not-found
    public static string? NextLink(ODataPageInput input, ICursorCodec cursors);                   // null when no next page
}
public static class ODataErrorWriter { public static IResult Problem(GatewayError error, string? target); } // shared with R6 story 2
```

Response (the [example](#example), `$top=3`, `Prefer: odata.maxpagesize=2`, `$count=true`):

```json
{ "@odata.context": "https://gw/odata/$metadata#orders(id,status,total,created_at)",
  "@odata.count": 5,
  "value": [ { "id": 41, "status": "open", "total": 120.00, "created_at": "2026-11-30T09:00:00Z" },
             { "id": 42, "status": "hold", "total": 300.00, "created_at": "2026-12-01T00:00:00Z" } ],
  "@odata.nextLink": "https://gw/odata/orders?$filter=status%20in%20('open','hold')%20and%20(total%20gt%20100%20or%20customer_id%20eq%20null)&$orderby=created_at,id&$select=id,status,total,created_at&$top=1&$skiptoken=tok-42" }
```

| `ScalarType` | JSON value | `IEEE754Compatible=true` |
|---|---|---|
| Int16, Int32, Single, Double, Boolean | number / boolean | unchanged |
| Int64 | number | string |
| Decimal, BigDecimal | number, scale kept (`120.00`) | string |
| String, Guid, Json, Xml | string | unchanged |
| Date / Time | `yyyy-MM-dd` / `HH:mm:ss[.fffffff]` | unchanged |
| DateTime, DateTimeOffset | ISO 8601 with offset; DateTime without zone is written as UTC `Z` ([02 type map](02-query-ir-and-dialects.md#type-map-normalized-snapshot-types)) | unchanged |
| Binary | base64url without padding (OData ABNF `binaryValue`) | unchanged |
| NULL | `null` | unchanged |

```mermaid
sequenceDiagram
  participant C as Client
  participant E as ODataReadEndpoint
  participant P as Core pipeline
  participant W as ODataPageWriter
  C->>E: GET /odata/orders?$top=120 (Prefer maxpagesize=50)
  E->>P: RunAsync(ODataRequest) → Limit 50, TotalCap 120, fetch 51
  P-->>E: Read(rows 50, HasMore true)
  E->>W: Write page, remaining = 70
  W-->>C: 200 value[50] + nextLink ($top=70&$skiptoken=…)
  C->>E: GET nextLink → … → third page TotalCap 20, fetch 21
  E-->>C: 200 value[20], no nextLink
```

## Write endpoint contract (R6)

Moved unchanged from [R6 story 2](../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-odata-key-writes.md) on 2026-12-14 (product owner; the story keeps the acceptance cases).

- `Location` and `OData-EntityId` keys are written from the returned row in OData URL literal form: single key `orders(43)`; composite `order_lines(order_id=1,line_no=2)` in PK order; strings in single quotes with `'` doubled (`customers_pk('O''Brien')`) and percent-encoded; Guid bare; dates in ISO form.
- POST with `Prefer: return=minimal` builds both headers from the PK columns the translator selects (`Select` = PK only), so a generated key is named without a second query.
- DELETE sends `ReturnMinimal = true`, so no read-before statement is generated.
- Preconditions: evaluated after translation and validation, per [Conditional requests](#conditional-requests-if-match-and-if-none-match) (Decision Y2); PUT with `If-Match: *` sends an `Update`, PUT with `If-None-Match: *` sends an `Insert` (201 + `Location`).
- PUT and POST status (Decision Y12, user): every successful PUT answers 201 with `Location` and the entity, whether the row was inserted or replaced, as every successful POST does. No key-existence read or insert detection is added for it: the status does not depend on what the statement did. `Location` (and `OData-EntityId` on a 204) names the URL key in the literal form above.
- `Prefer: return=minimal` keeps 204 for POST and PUT: the client asked for no content, and OData 4.01 Part 1 §8.2.8.7 says "The service MAY apply this preference by returning 204 No Content" (§11.4.2 gives the same 204 for a create); §8.3.4 requires `OData-EntityId` on a 204 to a create or upsert.

```csharp
// Beehexa.Rdbms.Gateway/Features/DataAccess/OData/
public sealed class ODataWriteEndpoint;                                // POST/PATCH/PUT/DELETE /odata/{**path}
public static class ODataKeyLiteral
{
    public static string Format(IReadOnlyList<(ColumnInfo Column, object? Value)> key);   // "43" | "order_id=1,line_no=2" | "'O''Brien'"
}
public sealed record Preconditions(bool IfMatchAny, bool IfMatchTags, bool IfNoneMatchAny);           // If-None-Match with tags has no effect
public enum PreconditionResult { Proceed, NotModified, Failed }                                          // 304 | 412 precondition-failed
public static class ODataPreconditions
{
    public static Result<Preconditions> Parse(IHeaderDictionary headers);                               // "*" mixed with tags → validation-failed
    public static bool NeedsExistenceRead(Preconditions p, string method);                              // PATCH/DELETE with tags or If-None-Match *, PUT with If-None-Match *
    public static PreconditionResult Evaluate(Preconditions p, string method, bool targetExists);      // RFC 9110 §13.2.2 order
}
```

| Method | Default | `Prefer: return=minimal` | `Prefer: return=representation` | 0 rows affected |
|---|---|---|---|---|
| POST `/odata/orders` | 201, `Location`, entity | 204, `Location`, `OData-EntityId`, `Preference-Applied` | 201, entity (same as default) | not applicable |
| PATCH `/odata/orders(7)` | 204 | 204 | 200, entity, `Preference-Applied` | 404 `key-not-found` |
| PUT `/odata/orders(7)` | 201, `Location`, entity (inserted or replaced, Decision Y12) | 204, `Location`, `OData-EntityId`, `Preference-Applied` | 201, `Location`, entity | not applicable (inserts) |
| DELETE `/odata/orders(7)` | 204 | 204 | 204 (preference ignored, no `Preference-Applied`) | 404 `key-not-found` |

```mermaid
flowchart LR
  R[Request] --> T[ODataRequest → translate and validate]
  T -->|guard or error| EB[OData error body, registry status]
  T --> PC{Preconditions, RFC 9110 §13.2}
  PC -->|false| E412[412 precondition-failed, or 304 on GET]
  PC -->|true or absent| X[Core pipeline: generate and execute]
  T -->|X-Dry-Run| DR[200 @beehexa.dryRun]
  X -->|Write outcome| A{AffectedRows = 0 and PATCH/DELETE?}
  A -->|yes| E404[404 key-not-found]
  A -->|no| S[Status per table + Location + Preference-Applied]
```

The conditional branches follow [Conditional requests](#conditional-requests-if-match-and-if-none-match); the `write-limit-exceeded` fields follow [Errors](#errors).

## Errors

OData error body with required `code` and `message` (C6). `innererror` omitted in production.

Error extensions (Decision Y3, 2026-12-14, R&D). The values that ProblemDetails carries as extensions are written as **instance annotations on the error object**, named `@beehexa.<extension>`. For `write-limit-exceeded` they are `@beehexa.limit` (1,000) and `@beehexa.affected`; `target` is null. Basis: [OData JSON Format 4.01 §21.1 Error Response](https://docs.oasis-open.org/odata/odata-json-format/v4.01/odata-json-format-v4.01.html#sec_ErrorResponse): the error object holds `code`, `message`, optional `target`, `details` (objects with only `code`, `message`, `target`) and `innererror`, whose content is service-defined debug information that services "SHOULD carefully consider … in production environments"; "Error responses MAY contain annotations in any of its JSON objects"; §20 and §22 name instance annotations `@namespace.termname` with a namespace that does not start with `odata`. So `details` has no slot for numbers and `innererror` is the debug slot that 04 omits in production; an annotation is the specified place for structured, machine-readable values. It works with Microsoft.OData.Core: `ODataError.InstanceAnnotations` exists, and its JSON writer writes error annotations with the `include-annotations` filter ignored (`JsonInstanceAnnotationWriter.WriteInstanceAnnotationsForError`, odata.net `main`, read 2026-12-14), so a client gets them without a `Prefer` header.

```json
{ "error": { "code": "write-limit-exceeded", "target": null,
  "message": "The write affects 1,234 rows; the limit is 1,000. Nothing was changed.",
  "@beehexa.limit": 1000, "@beehexa.affected": 1234 } }
```

```json
{ "error": { "code": "unknown-column", "message": "Column 'totl' does not exist on 'orders'.", "target": "$filter",
  "details": [ { "code": "hint", "message": "Did you mean 'total'?" } ] } }
```

HTTP status mapping comes from the [error-code registry](10-minimal-api-catalog.md#error-code-registry): validation 400 (`connection-id-missing` for a missing header; `unknown-column` in `$filter`/`$select`), unknown entity set in the path 404 `unknown-entity`, key-addressed row missing 404 `key-not-found`, read-only/writes disabled 405/403, `schema-drift` 409, `credentials-unreadable` 409, timeout 504, driver error 502.

## Package API `beehexa.odata.query_parser`

Note (2026-12-14): no package with this name is published on nuget.org or on the HexaSync private feed. It is our own project `Beehexa.Rdbms.OData` ([09](09-structure-fsd-ddd.md)). The runtime translator contract is `ODataTranslator : IQueryTranslator<ODataRequest>` in [13a OData translator](13-core-pipeline-contracts.md#odata-translator), built by [core story 4](../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-translate-odata-to-queryir.md); it uses `ODataUriParser` (which also resolves the entity set and key path) rather than `ODataQueryOptionParser`, and supersedes `ODataRequestParser` below for request translation ([13 Notes](13-core-pipeline-and-dialect-packs.md#notes)).

```csharp
public sealed class EdmModelBuilder {
    public IEdmModel Build(SchemaSnapshot snapshot, AnnotationSet notes, out EdmNameMap names);
    public string WriteCsdlXml(IEdmModel model);
}
public sealed class ODataRequestParser {
    // path: "orders", "orders(42)"; query: raw options dictionary
    public ODataParseResult Parse(string method, string path, IDictionary<string,string> query,
                                  JsonElement? body, IEdmModel model, EdmNameMap names, QueryContext ctx);
}
public sealed record ODataParseResult(QueryIR? Query, ODataError? Error, ODataResponseShape Shape);
public sealed class ODataResponseWriter {
    public void Write(Utf8JsonWriter w, ODataResponseShape shape, ExecutionResult result, Uri serviceRoot);
}
```

Internally it uses `ODataQueryOptionParser(model, entityType, entitySet, options)` with `ParseFilter`, `ParseOrderBy`, `ParseSelectAndExpand`, `ParseTop`, `ParseCount` (C2, C8). The package depends on `beehexa.rdbms.core` and Microsoft.OData.Core 9.1.0 (net10.0 only, C9).

## Notes

- Decision: 2026-12-14 (Decisions Y2, Y3 and Y4, architect R&D; sources read 2026-12-14: [OData 4.01 Part 1 Protocol](https://docs.oasis-open.org/odata/odata/v4.01/odata-v4.01-part1-protocol.html) §8.2.4 Header If-Match, §8.2.5 Header If-None-Match, §8.2.8.3 continue-on-error, §11.4.1.1 Use of ETags for Avoiding Update Conflicts, §11.4.2 Create an Entity, §11.4.4 Upsert an Entity; [RFC 9110](https://www.rfc-editor.org/rfc/rfc9110.html) §9.2.2, §9.3.4, §13.1.1, §13.1.2, §13.2.1, §13.2.2; [OData JSON Format 4.01](https://docs.oasis-open.org/odata/odata-json-format/v4.01/odata-json-format-v4.01.html) §21.1 Error Response, §22 Extensibility; [draft-ietf-httpapi-idempotency-key-header-09](https://www.ietf.org/archive/id/draft-ietf-httpapi-idempotency-key-header-09.txt) §1, §2.5.1, §2.6). Conditional headers are evaluated as a service without ETags ([Conditional requests](#conditional-requests-if-match-and-if-none-match)); `write-limit-exceeded` carries `limit` and `affected` as error instance annotations ([Errors](#errors)); create idempotency is not supported ([Idempotency of creates](#idempotency-of-creates)). No registry code was added: 412 `precondition-failed` and 400 `validation-failed` exist, and 304 has no body.
- Decision: 2026-12-14 (Decision Y11, architect). Dry-run parameters are `{name, type, nativeType}` as in 03; the EDM namespace uses the full connection id after `C`.
- Decision: 2026-12-14 (P1 consolidation; its `PUT` status part is superseded by Decision Y12 below). ~~`PUT` returns 200 whether it inserted or replaced (the gateway does not tell the two apart across dialects), or 204 with `return=minimal`.~~ `POST` with `return=minimal` selects the PK columns so `Location` can be built. The EDM model provider is R4's projection provider in the gateway host.
- Decision: 2026-12-14 (Decision Y12, user: "put/post là 201 để thể hiện là đã làm gì đó", that is, PUT and POST answer 201 to show that something was done; supersedes the `PUT` status part of the P1 consolidation and the PUT 200 cells of Decision Y2; closes the spine open question on the OData `PUT` status). Every successful OData `PUT` and `POST` answers 201 with `Location` and the entity, whether the row was inserted or replaced; `Prefer: return=minimal` keeps 204 with `Location` and `OData-EntityId` ([OData 4.01 Part 1](https://docs.oasis-open.org/odata/odata/v4.01/odata-v4.01-part1-protocol.html) §8.2.8.7, §8.3.4, §11.4.2). PATCH and DELETE are unchanged. Sources read 2026-12-14: [RFC 9110](https://www.rfc-editor.org/rfc/rfc9110.html#name-put) §9.3.4 requires 201 on create ("If the target resource does not have a current representation and the PUT successfully creates one, then the origin server MUST inform the user agent by sending a 201 (Created) response"), so the insert case complies. For a replace the same section says "the origin server MUST send either a 200 (OK) or a 204 (No Content) response", and OData §11.4.3 answers an update with "either 200 OK … or 204 No Content"; RFC 9110 §15.3.2 defines 201 as "the request has been fulfilled and has resulted in one or more new resources being created". Answering 201 on a replace departs from these, by user choice. A client that must tell insert from replace cannot use the status; it can send `If-None-Match: *` (insert only) or `If-Match: *` (update only). No key-existence read, insert detection, core contract, registry code, P3 identity rule or P5 limit changes; GraphQL `upsertX` is unchanged.
- Decision: 2026-12-14 (Decision Y13, architect R&D; PR review finding 1). A keyless table or view (no PK, no all-NOT-NULL unique key) was an entity set without a key, which [CSDL XML 4.01 §6.5 Key](https://docs.oasis-open.org/odata/odata-csdl-xml/v4.01/odata-csdl-xml-v4.01.html#sec_Key) forbids ("the entity type MUST either specify a key or inherit its key from its base type"), so `$metadata` was invalid; no stable model-level key exists without new configuration. It is now a complex type read through a parameterless function import of the same name ([EdmModel from snapshot](#edmmodel-from-snapshot); [13a EdmModel build rules](13-core-pipeline-contracts.md#edmmodel-build-rules)): the URL `GET /odata/open_orders`, the query options and the paging rules are unchanged; the service document lists it as `FunctionImport` and the context URL is `#Collection(<type>)`. Probe facts (Microsoft.OData.Core 9.1.0, net10.0) are in 13a.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). Delivery: the OData endpoints are accepted first on PostgreSQL, the reference dialect (Decision Z3), inside slices U5 (dry run), U6 (reads, pages) and U7 (writes) (Decision Z4); Firebird follows in U9; the other dialects are roadmap. MCP is no longer named as a caller that sends `X-Connection-Id` (Decision Z2). No OData contract changed.
