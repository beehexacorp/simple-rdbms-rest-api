# 06 — Analyze and annotations

**Answer first.** `POST /api/v1/analyze` with `X-Connection-Id` starts an analyze **run** (own `runId` and status, serialized per connection) that introspects a connected database. Analyze only analyzes: no other endpoint starts a run, and analyze never tests or saves a connection (decision 2026-12-12). The console chains test → save → analyze client-side ([08](08-bff-and-client.md#connect-flow-client-side-orchestration)). It reads tables, views, columns, keys, unique indexes, foreign keys, comments and row estimates into a versioned **schema snapshot** with a content hash. Each refresh stores a new snapshot and a diff. **Annotations** are notes keyed by connection, table and column. Release 1 keeps them for humans (Decision Z2): developers edit notes, enum values and `hidden` in the console schema explorer, with history and revert; they are merged into GraphQL SDL descriptions and OData `Core.Description`, which API consumers read; `hidden` columns disappear from validation, SDL, CSDL and select. Only the MCP tools that expose or write annotations (MCP resources, the annotate tools, `author=agent`) are roadmap with MCP. Data sensitivity tagging and masking are deferred (Decision P4). Basis: D6 and the SCAMPER ideas in [ideas.md](../../brainstorm-data-gateway/ideas.md); introspection sources in [web-r2-1.md](../../research-data-gateway/digests/web-r2-1.md); AD-10 in the [spine](../arch-data-gateway.md).

## Introspection per dialect

Analyze is dialect-specific end to end (Decision O3, 2026-12-14). Each dialect pack's Analyze story (`ISchemaReader`, `ITypeMapper`; Decision P1) owns that engine's catalog SQL (exact system tables and views), the native type → snapshot `ScalarType` mapping (from which SDL and CSDL are generated), and the drift-fingerprint query; the per-dialect rows formerly in this section moved to the dialect designs below. This file keeps the dialect-neutral analyze orchestration: run id and status, executor, versioned snapshot storage, diff, annotations. The schema-reader contract is `ISchemaReader` in the dialect pack of [13](13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code) (Decision P1; it replaces the `IIntrospector` of [02](02-query-ir-and-dialects.md#dialect-compiler-contract)).

Order and scope follow Decision Z3 (2026-12-14): PostgreSQL is the reference dialect (slice U4), Firebird second (slice U9); the other rows are roadmap packs, kept with their designs.

| Order | Dialect | Catalog queries, health check and fingerprint query |
|---|---|---|
| 1 (reference) | PostgreSQL | [dialects/postgresql.md](dialects/postgresql.md#analyze--catalog-queries) |
| 2 | Firebird | [dialects/firebird.md](dialects/firebird.md#analyze--catalog-queries) |
| Roadmap 1 | SAP SQL Anywhere | [dialects/sql-anywhere.md](dialects/sql-anywhere.md#analyze--catalog-queries) |
| Roadmap 2 | MySQL | [dialects/mysql.md](dialects/mysql.md#analyze--catalog-queries) |
| Roadmap 3 | MariaDB | [dialects/mariadb.md](dialects/mariadb.md#analyze--catalog-queries) |
| Roadmap 4 | SQL Server 2012+ | [dialects/sql-server.md](dialects/sql-server.md#analyze--catalog-queries) |
| Roadmap 5 | SQL Server 2008 / 2008 R2 | [dialects/sql-server-2008.md](dialects/sql-server-2008.md#analyze--catalog-queries) |
| Set aside | Oracle | [dialects/oracle.md](dialects/oracle.md#analyze--catalog-queries) |

All introspection SQL is static text with schema filters passed as parameters. The introspector uses the same connection and timeout as data queries.

## Analyze API (data plane)

```http
POST /api/v1/analyze
X-Connection-Id: 01JF…
Content-Type: application/json

{ "include": ["sales.*", "dbo.AR_*"], "exclude": ["*.tmp_*"], "includeViews": true, "importComments": true }
```

Response 202 `Accepted`, `Location: /api/v1/analyze/runs/01JH…`:

```json
{ "runId": "01JH…", "connectionId": "01JF…", "status": "pending" }
```

A second `POST` for the same connection while this run is active returns 409 `analyze-already-running` with `"runId": "01JH…"` in the ProblemDetails extensions. `GET /api/v1/analyze/runs/{runId}` reads `rdbms_analyze_runs` ([table](#analyze-run-record)); while running it returns `status: running`; when done, `succeeded` with the result below, or `failed` with `error: { code, detail }`:

```json
{ "runId": "01JH…", "status": "succeeded", "result": { "snapshotId": "01JG…", "version": 4, "hash": "sha256:5ab0…", "previousHash": "sha256:77c2…",
  "summary": { "tables": 212, "views": 18, "columns": 4310, "unsupportedColumns": 6, "tablesWithoutPk": 9 },
  "diff": { "addedTables": ["sales.returns"], "removedTables": [], "changedTables": [
      { "table": "sales.orders", "addedColumns": ["channel"], "removedColumns": [], "typeChanges": [] } ] },
  "orphanedAnnotations": [ { "table": "sales.legacy_orders", "column": null } ],
  "durationMs": 2380 } }
```

Include and exclude patterns exist for large ERP databases such as SQL Account ([ideas.md](../../brainstorm-data-gateway/ideas.md)). Each run uses the connection's `policy.timeoutSeconds` per statement and the table cap in setting `analyze.maxTables` (default 2,000, an Assumption; [settings catalog](00-system-store-and-bootstrap.md#settings-key-catalog)). The include/exclude/views options are stored on the snapshot so the drift fingerprint covers the same objects ([12](12-background-jobs.md#cheap-queries-per-dialect)).

`GET /api/v1/connections/{id}/analyze-runs` lists the runs of one connection under the [list contract](11-system-entity-list-contract.md) (`q` = error code and message; filters `status`, `createdAt`, `finishedAt`; default `createdAt:desc`), so the console can show "View run" and the history after a page reload.

| Error | Where | Status |
|---|---|---|
| `connection-id-missing` | `POST /analyze` without `X-Connection-Id` | 400 |
| `connection-not-found` | `POST /analyze`, `GET /connections/{id}/analyze-runs` | 404 |
| `credentials-unreadable` | `POST /analyze` | 409 |
| `analyze-already-running` | `POST /analyze` while a run is `pending` or `running` for the connection | 409; ProblemDetails extension `runId` names the active run |
| `analyze-run-not-found` | `GET /analyze/runs/{runId}` | 404 |
| `introspection-permission-denied` (catalog not readable) | run `error.code` | — |
| `too-many-tables` | run `error.code` | — |
| `statement-timeout` | run `error.code` | — |

Codes are defined in the [error-code registry](10-minimal-api-catalog.md#error-code-registry).

## Analyze runs (decision 2026-12-12)

| Rule | Behavior |
|---|---|
| Start | Only `POST /api/v1/analyze`. No server-side trigger from connect or create |
| Serialization | At most one active (`pending` or `running`) run per connection, enforced by a unique index in the system store ([executor](#analyze-executor-decision-l-2026-12-12)). Any `POST /analyze` while a run is active returns 409 `analyze-already-running` with the active `runId` in the ProblemDetails extensions; the console then follows that run. There is no coalescing |
| Connection health (advisory) | Run insert sets `Analyzed=unknown/analyze-running`; a `succeeded` run sets `Reachable`, `Analyzed`, `SchemaCurrent` = `true`, `AnnotationsValid` from `orphanedAnnotations`, and `last_connected_at` = finish time; a failed run sets `Analyzed=false` with its error code and, for a connect code, `Reachable=false` ([01](01-connections.md#connection-health-conditions-decision-2026-12-12)). The `Analyzed` condition stores the `runId` that set it, so **View run** opens that run. Health is display only and never gates a run. A failed run keeps the previous current snapshot |
| Status storage | Persisted in the system store table `rdbms_analyze_runs` ([data model](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12)) through EF Core and the `R4_SchemaCatalog` migration per provider. `GET /api/v1/analyze/runs/{runId}` reads the row, so status survives a restart. Statuses: `pending`, `running`, `succeeded`, `failed` |
| Restart | At startup, after migrations, every run left `running` (or `pending`) is set `failed` with `error_code = interrupted-by-restart`, which also frees the per-connection slot |
| Retention | One rule, applied by `retention-cleanup` ([12](12-background-jobs.md#job-catalog-seeded-defaults)): delete finished runs older than 30 days, but always keep the newest 5 runs per connection. Nothing is deleted on insert |
| Same schema | Hash equal to the current snapshot → run `succeeded` with `unchanged: true`, no new version |
| Schema drift | Data-plane queries that hit a missing table or column return 409 `schema-drift` ([02](02-query-ir-and-dialects.md#execution)) and set `SchemaCurrent=false/schema-drift`; the console offers "Refresh schema". Drift is also visible in each succeeded run as `hash` ≠ `previousHash` plus `diff` |

## Analyze run record

Columns, keys and indexes of `rdbms_analyze_runs` are in the [authoritative data model](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12). Each field serves a console or API decision: `status` and timestamps drive the Connect stepper and the elapsed time, `error_*` the failure reason and retry, `snapshot_id`/`snapshot_version` the link to the result, `options` the scope that the snapshot and drift fingerprint cover.

## Analyze executor (decision L, 2026-12-12)

| Rule | Behavior |
|---|---|
| Queue | `POST /analyze` inserts the run as `pending`, then writes its id to a hosted **bounded `Channel`** (capacity 1,000). Because each connection has at most one active run, the queue never holds more entries than there are connections; a `pending` row that never reaches the channel is reaped (below). One `AnalyzeExecutor` hosted service reads the channel |
| Global cap | At most `analyze.maxConcurrentRuns` (setting, default 2) runs execute at once across all connections; the executor starts a worker only when a slot is free |
| Cancellation registry | The executor keeps a `ConcurrentDictionary<runId, CancellationTokenSource>` for every started worker; the token is linked to host shutdown |
| Finishing writes | Every status change from the worker is `UPDATE rdbms_analyze_runs SET … WHERE id = @id AND status = 'running'` (start: `WHERE status = 'pending'`). Zero rows affected means the run was reaped, interrupted or deleted; the worker then discards its result and writes no snapshot or condition |
| Reaper | `analyze-run-stall-reaper` ([12](12-background-jobs.md#job-catalog-seeded-defaults)) first cancels the worker's token through the registry, then marks the run `failed/analyze-run-stalled` with the same conditional `UPDATE`. It reaps runs `running` longer than `stallAfterSeconds` and runs still `pending` longer than `pendingAfterSeconds` (for example lost from the channel) |
| Delete connection | `DELETE /connections/{id}` cancels that connection's active worker through the registry before the cascade delete removes its runs |
| Restart | Startup sweep marks `pending`/`running` rows `failed/interrupted-by-restart`; the channel starts empty |

**One active run per connection, per store provider.** The insert fails with a unique violation when a second active run is inserted; the handler maps each provider's unique-violation error to 409 `analyze-already-running` and reads the active `runId` for the ProblemDetails extension.

| Store provider | Index (EF Core 10 DDL verified offline 2026-12-12, [r6 probe](../../research-data-gateway/digests/ef-store-probe-r6-1.md)) | Unique-violation error mapped |
|---|---|---|
| SQLite | Partial unique index via EF `HasFilter`: `CREATE UNIQUE INDEX … (connection_id) WHERE status IN ('pending','running')`. **Live-verified:** a second active run is rejected with 2067 | `SQLITE_CONSTRAINT_UNIQUE` (2067) |
| PostgreSQL | Partial unique index via EF `HasFilter` (DDL verified) | SQLSTATE `23505` |
| SQL Server | Filtered unique index via EF `HasFilter` (DDL verified) | 2601 / 2627 |
| MySQL (flagged) | ⚠️ EF `HasFilter` is **silently dropped** (emits a plain unique index on `connection_id`, which would allow only one run per connection ever). Use the generated column `active_conn_id = CASE WHEN status IN ('pending','running') THEN connection_id END` via `HasComputedColumnSql` + unique index (DDL verified; virtual generated column, NULLs do not collide) | 1062 |
| Firebird (flagged) | ⚠️ Provider 13.0.0 turns `HasFilter` into `CREATE UNIQUE INDEX … COMPUTED BY (status IN (…))`, a unique index on a boolean (at most one active and one finished run in the whole table), and **drops** `HasComputedColumnSql` (emits a plain `BIGINT`). Neither EF mapping is usable. Use raw SQL in the Firebird migrations assembly: `CREATE UNIQUE INDEX ux_analyze_runs_active ON rdbms_analyze_runs COMPUTED BY (CASE WHEN status IN ('pending','running') THEN connection_id END)`; the model ignores the index for Firebird. Engine behavior is not live-verified (no Firebird server in the probe) | `-803` (unique key violation) |

**Rule for the model configuration:** configure the index per provider (`Database.ProviderName`) because one fluent call does not produce the same constraint on all six providers. Every provider's migrations assembly carries a DDL snapshot test that asserts the generated `CREATE INDEX` text.

## Snapshot model

```csharp
record SchemaSnapshot(string Id, string ConnectionId, int Version, string Hash, DateTimeOffset CreatedAt,
                      string ServerVersion, IReadOnlyList<TableInfo> Tables);
record TableInfo(string Schema, string Name, TableKind Kind /*Table|View*/, long? RowEstimate,
                 IReadOnlyList<ColumnInfo> Columns, KeyInfo? PrimaryKey, IReadOnlyList<KeyInfo> UniqueKeys,
                 IReadOnlyList<ForeignKeyInfo> ForeignKeys, string? DbComment, bool ReadOnly);
record ColumnInfo(string Name, int Ordinal, string NativeType, ScalarType? Type, bool Nullable,
                  int? Length, int? Precision, int? Scale, bool Identity, bool Computed, string? DbComment);
```

| Rule | Detail |
|---|---|
| Hash | SHA-256 over canonical JSON of tables and columns (sorted by schema, name and ordinal), excluding comments and row estimates. Comment-only changes therefore do not invalidate cursors. |
| Sources | `DbComment` and `RowEstimate` come from the optional `RawTable.Comment`, `RawTable.RowEstimate` and `RawColumn.Comment` of the pack's `ISchemaReader` (core story 1): SQL Server `MS_Description` extended properties and `sys.partitions` row counts, PostgreSQL `COMMENT ON` and `reltuples`, Firebird `RDB$DESCRIPTION`, SQL Anywhere `REMARKS`, MySQL `TABLE_COMMENT`/`COLUMN_COMMENT` and `TABLE_ROWS`; null when the engine has none. `importComments=false` drops them |
| Unsupported | `ITypeMapper.Supports(native) == false` → the column is kept with `Type = null` and `Unsupported = true`, counted in `summary.unsupportedColumns`, listed in the run result, and treated like `hidden` in SDL, CSDL, queries and MCP |
| ReadOnly | `Kind=View`, no PK (AD-9), or non-transactional storage (`TransactionalWrites` false, Decision Y18) |
| Storage | `rdbms_snapshots` in the system store ([data model](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12)); JSON as text; also stores the run `options` and `live_fingerprint`; `retention-cleanup` keeps the current one plus the newest 10 non-current versions (Assumption) |
| Current | One `is_current` snapshot per connection; projections cached by hash |
| Diff | Computed against the previous current snapshot and stored with the new one |

## Annotations model

| Field | Type | Meaning |
|---|---|---|
| `id` | ULID | |
| `connectionId`, `table`, `column?` | key | `column` is null for table-level notes |
| `note` | text ≤ 4,000 chars | Free text for humans and API consumers (and agents, when MCP returns from the roadmap) |
| `examples` | string[] | Sample values or query hints |
| `enumValues` | `{value, label}[]` | Known codes, for example `status` |
| `hidden` | bool | Removed from SDL, CSDL, select (and MCP, when it returns) |
| `author` | `user` \| `agent` \| `import` | The one author enum (decision 2026-12-12), used by the API, list filters ([11](11-system-entity-list-contract.md)) and the console. `import` = DB comment. Release 1 writes only `user` and `import`; `agent` is written by the MCP annotate tools, roadmap (Decision Z2), and stays in the enum so the store needs no change when MCP returns |
| `updatedAt`, `rowVersion` | | Optimistic concurrency |

`rdbms_annot_history` keeps every prior version with its author for revert. The connection's `annotations_version` increases on every change and is the ETag of the annotation set. Table-level notes store `column_name = ''` so the unique key behaves the same on every provider ([data model](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12)); the API shows `column: null`.

## Annotations API (control plane, plus MCP in-process)

Release 1 serves these endpoints to the console and API callers; the MCP in-process callers are roadmap (Decision Z2).

Both reads return the annotation-set ETag, so a client can PATCH without an extra call.

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/connections/{id}/schema` | Merged view: snapshot + annotations; response header `ETag: "<annotationsVersion>"` |
| GET | `/api/v1/connections/{id}/schema/annotations` | Annotations only (list contract); response header `ETag: "<annotationsVersion>"` |
| PATCH | `/api/v1/connections/{id}/schema/annotations` | Bulk upsert; `If-Match: "<annotationsVersion>"` required (428 `if-match-required`, 412 `precondition-failed`) |
| DELETE | `/api/v1/connections/{id}/schema/annotations/{annotationId}` | Remove |
| GET | `/api/v1/connections/{id}/schema/annotations/{annotationId}/history` | Versions |
| POST | `/api/v1/connections/{id}/schema/annotations/{annotationId}/revert` | Body `{ "version": 2 }`; re-applies that version as a new version (author = caller); `If-Match` required; unknown version → 404 `annotation-version-not-found` |
| GET | `/api/v1/connections/{id}/schema.graphql` / `schema.csdl.xml` | Projections |

```json
PATCH /api/v1/connections/01JF…/schema/annotations
{ "items": [
  { "table": "sales.orders", "note": "One row per customer order. Use created_at for paging.", "author": "user" },
  { "table": "sales.orders", "column": "status", "enumValues": [ {"value":"open","label":"Open"}, {"value":"hold","label":"Awaiting payment"} ] },
  { "table": "sales.customers", "column": "phone", "note": "Customer contact number, digits only." },
  { "table": "sales.customers", "column": "password_hash", "hidden": true } ] }
```

Response 200: `{ "upserted": 4, "projectionHash": "sha256:…" }` with the new `ETag`. The MCP annotate tools (roadmap, Decision Z2) run in-process and use the same use case with the current version (no stale-write window beyond one call). An unknown table fails with 400 `unknown-table`, an unknown column with 400 `unknown-column`. Annotations whose target disappears after an analyze are kept and listed as `orphanedAnnotations`.

## Merge into descriptions

```mermaid
flowchart LR
  S[Current snapshot] --> M[Merge]
  A[Annotations] --> M
  M --> P[Projection model: names, types, descriptions, hidden filtered]
  P --> G[GraphQL SDL descriptions]
  P --> O[OData Core.Description]
  P -.roadmap, Decision Z2.-> R[MCP resources and get_table]
  P --> U[UI schema explorer]
```

Description text = `note` + `Values: open=Open, hold=Awaiting payment` + `Examples: …` + `Original name: "Order Lines"`. The DB comment is used when no user note exists. The projection cache key is `snapshotHash + annotationsVersion`, so editing a note does not invalidate cursors.

## Hidden rules

| Flag | SDL / CSDL | Select / filter | MCP results | UI |
|---|---|---|---|---|
| `hidden` | omitted | rejected `unknown-column` | omitted (roadmap with MCP) | shown greyed in explorer only |

Data sensitivity tagging and masking of MCP results are deferred (Decision P4); this phase has no sensitivity flag.

## Notes

- Decision: 2026-12-14 (P1 consolidation). SQL Server comments (`MS_Description`) and row estimates, and the same fields of the other packs, are now met through the optional `RawTable.Comment`, `RawTable.RowEstimate` and `RawColumn.Comment` of core story 1. Unsupported native types are reported through `ITypeMapper.Supports` (default true). The include/exclude/views options are applied by the shared `SchemaScopeMatcher` (`SchemaScope.IncludeViews`), the same matcher the drift fingerprint uses.
- Decision: 2026-12-14 (Decision P4, user). Data sensitivity is out of scope for this phase: the `sensitivity` annotation field (`none`/`pii`/`secret`), the MCP masking rule and the `PII` description tag are removed. `hidden` stays and is the only visibility flag; the validator rejects hidden columns with `unknown-column`.
- Decision: 2026-12-14 (Decision Y18, architect R&D; PR review finding 6). A table whose storage engine cannot roll back is read-only: analyze copies `RawTable.TransactionalWrites` to the snapshot and validator V3 refuses writes to it.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). Annotations stay in release 1 because humans use them: the schema explorer edits notes, enum values and `hidden` with history and revert, notes become SDL and CSDL descriptions, and `hidden` removes columns from validation, SDL, CSDL and select. Only the MCP resources, the MCP annotate tools and the `agent` author value are marked roadmap. The introspection table lists PostgreSQL (reference, U4) first and Firebird (U9) second; the other dialects are marked roadmap and Oracle set aside.
