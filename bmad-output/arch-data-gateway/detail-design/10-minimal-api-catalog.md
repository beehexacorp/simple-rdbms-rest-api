# 10 — Minimal API catalog

**Answer first.** Every gateway HTTP endpoint is a Minimal API in one capability slice ([09](09-structure-fsd-ddd.md#backend-fsd--ddd)) and returns `TypedResults`. Errors are RFC 9457 ProblemDetails (AD-15). List endpoints of system entities use the search + advanced filter + cursor contract in [11](11-system-entity-list-contract.md). Audit endpoints are removed (Audit deferred, decision 2026-12-12). Limits: page size ≤ 1,000, command timeout 30 s. The gateway is one service on one port; the control and data planes below are route groups in code only (decision 2026-12-12). Every error code is defined once in the [error-code registry](#error-code-registry). The last column names the delivery slice (Decision N, 2026-12-14: R1 shell → R2 store, with the core pipeline after R1 story 1, in parallel with R2 → R3 connections → R4 schema and monitoring → R5 query → R6 mutations → dialect packs → R7 MCP (Decision P1); [spine](../arch-data-gateway.md#delivery-slices)).

Slice ids (Decision Z4, 2026-12-14). The Slice columns keep the former R-slice ids that the epic files use; the [spine capability map](../arch-data-gateway.md#capability-map) maps each to the UI-visible slices U1–U9. A row whose Slice reads "roadmap" is not in this plan (Decisions Z2 and Z3): it stays as the design of its roadmap item.

## Control plane (route group `/api/v1`)

| Context | Slice | Method + path | Success `TypedResults` | Errors | Slice |
|---|---|---|---|---|---|
| System Administration | GetHealth | GET `/system/health` | `Ok<HealthDto>` (R1: `gateway.version`, `gateway.uptimeSeconds`, `gateway.startedAt`, `store.state = not-configured`; R2 adds the store section `store.provider`, `store.source` (`default`, `system.env` or `env`), `store.state` (`ready`, `unavailable`), the latest migration id, and the key ring section ([00](00-system-store-and-bootstrap.md#startup-sequence))) | — | R1 |
| System Administration | GetStore | GET `/system/store` | `Ok<StoreDto>` | — | R2 |
| System Administration | TestStore | POST `/system/store/test` | `Ok<StoreTestDto>` | `ValidationProblem`, `Problem(422 store-test-failed)` | R2 |
| System Administration | SaveStore | PUT `/system/store` | `Ok<StoreSaveDto>` (`migrated`, `previousSavedTo`, `restartRequired`; restart-only, decision L) | `ValidationProblem`, `Problem(422 store-test-failed)`, `Problem(422 store-migration-failed)` | R2 |
| System Administration | Restart | POST `/system/restart` | `Accepted` | `Problem(409 not-service-mode)` | R2 |
| System Administration | GetSystemMode | GET `/system/mode` | `Ok<SystemModeDto>` + `ETag` | — | roadmap (Z2; former R2) |
| System Administration | SetSystemMode | PUT `/system/mode` | `Ok<SystemModeDto>` + `ETag` | `ValidationProblem` (`invalid-system-mode`), `Problem(428 if-match-required)`, `Problem(412 precondition-failed)` | roadmap (Z2; former R2) |
| System Administration | ListSettings | GET `/system/settings` (catalog keys only; `system.mode` excluded) | `Ok<Page<SettingDto>>` | `ValidationProblem` (list query) | R2 |
| System Administration | UpdateSetting | PUT `/system/settings/{key}` (`If-Match`) | `Ok<SettingDto>` + `ETag` | `ValidationProblem` (catalog validator), `Problem(404 setting-not-found)` (also for `system.mode`), `Problem(428)`, `Problem(412)` | R2 |
| System Administration | ListJobs | GET `/system/jobs` | `Ok<Page<JobDefinitionDto>>` | `ValidationProblem` | R4 |
| System Administration | GetJob | GET `/system/jobs/{jobKey}` | `Ok<JobDefinitionDto>` + `ETag` | `Problem(404 job-not-found)` | R4 |
| System Administration | UpdateJob | PUT `/system/jobs/{jobKey}` (`If-Match`) | `Ok<JobDefinitionDto>` + `ETag` | `ValidationProblem` (`invalid-schedule`), `Problem(404 job-not-found)`, `Problem(428)`, `Problem(412)` | R4 |
| System Administration | EnableJob / DisableJob | POST `/system/jobs/{jobKey}/enable`, `/disable` (`If-Match`) | `Ok<JobDefinitionDto>` | `Problem(404 job-not-found)`, `Problem(428)`, `Problem(412)` | R4 |
| System Administration | RunJobNow | POST `/system/jobs/{jobKey}/run` | `Accepted<JobRunDto>` | `Problem(404 job-not-found)`, `Problem(409 job-run-in-progress)`, `Problem(409 skipped-capacity)`, `ValidationProblem` | R4 |
| System Administration | ListJobRuns | GET `/system/job-runs` | `Ok<Page<JobRunDto>>` | `ValidationProblem` | R4 |
| Connection Management | ListConnectionChecks | GET `/connections/{id}/checks` | `Ok<ConnectionCheckDto[]>` | `Problem(404 connection-not-found)` | R4 |
| Connection Management | PutCheckOverride | PUT `/connections/{id}/checks/{jobKey}` | `Ok<ConnectionCheckDto>` | `ValidationProblem`, `Problem(404 connection-not-found / job-not-found)`, `Problem(412)` | R4 |
| Connection Management | DeleteCheckOverride | DELETE `/connections/{id}/checks/{jobKey}` | `NoContent` | `Problem(404 connection-not-found / job-not-found)` | R4 |
| Connection Management | ListConnections | GET `/connections` | `Ok<Page<ConnectionDto>>` | `ValidationProblem` | R3 |
| Connection Management | GetConnection | GET `/connections/{id}` | `Ok<ConnectionDto>` (incl. advisory `health`, `conditions[]`, `lastConnectedAt`) + `ETag` | `NotFound` | R3 |
| Connection Management | CreateConnection | POST `/connections` | `Created<ConnectionDto>` (save only, conditions `unknown`) | `ValidationProblem`, `Problem(409 connection-name-taken)` | R3 |
| Connection Management | ReplaceConnection | PUT `/connections/{id}` | `Ok<ConnectionDto>` (new string sets `CredentialsReadable=true`, `Reachable=unknown`) | `NotFound`, `Problem(409 connection-name-taken)`, `Problem(428)`, `Problem(412)` | R3 |
| Connection Management | DeleteConnection | DELETE `/connections/{id}` | `NoContent` | `NotFound` | R3 |
| Connection Management | RetestConnection | POST `/connections/{id}/test` | `Ok<ConnectionTestDto>` | `NotFound`, `Problem(409 credentials-unreadable)`, `Problem(422 connect-*)` | R3 |
| Connection Management | SetEnvironment | PATCH `/connections/{id}/environment` | `Ok<ConnectionDto>` | `ValidationProblem`, `NotFound` | roadmap (Z2; former R3) |
| Connection Management | UpdatePolicy | PATCH `/connections/{id}/policy` | `Ok<ConnectionDto>` | `ValidationProblem` (`maxPageSize` ≤ 1,000, `timeoutSeconds` ≤ 30), `Problem(404 connection-not-found)` | R3 |
| Schema Catalog | ListSnapshots | GET `/connections/{id}/snapshots` | `Ok<Page<SnapshotSummaryDto>>` | `NotFound` | R4 |
| Schema Catalog | ListAnalyzeRuns | GET `/connections/{id}/analyze-runs` (list contract) | `Ok<Page<AnalyzeRunDto>>` | `ValidationProblem`, `Problem(404 connection-not-found)` | R4 |
| Schema Catalog | GetSchema | GET `/connections/{id}/schema` | `Ok<SchemaDto>` + `ETag` (annotations version) | `NotFound`, `Problem(409 not-analyzed)` | R4 |
| Schema Catalog | ListAnnotations | GET `/connections/{id}/schema/annotations` | `Ok<Page<AnnotationDto>>` + `ETag` (annotations version) | `ValidationProblem` | R4 |
| Schema Catalog | UpsertAnnotations | PATCH `/connections/{id}/schema/annotations` (`If-Match`) | `Ok<AnnotationUpsertDto>` + `ETag` | `ValidationProblem` (`unknown-table`, `unknown-column`), `Problem(428)`, `Problem(412)` | R4 |
| Schema Catalog | DeleteAnnotation | DELETE `/connections/{id}/schema/annotations/{annotationId}` | `NoContent` | `NotFound` | R4 |
| Schema Catalog | GetAnnotationHistory | GET `/connections/{id}/schema/annotations/{annotationId}/history` | `Ok<Page<AnnotationVersionDto>>` | `NotFound` | R4 |
| Schema Catalog | RevertAnnotation | POST `/connections/{id}/schema/annotations/{annotationId}/revert` (`If-Match`) | `Ok<AnnotationDto>` + `ETag` | `NotFound` (`annotation-version-not-found`), `Problem(428)`, `Problem(412)` | R4 |
| Schema Catalog | GetSdl / GetCsdl | GET `/connections/{id}/schema.graphql`, `/schema.csdl.xml` | `Text` (`text/plain`, `application/xml`) | `Problem(409 not-analyzed)` | R4 |
| Agent Access | ListMcpKeys | GET `/system/mcp-keys` | `Ok<Page<McpKeyDto>>` | `ValidationProblem` | roadmap (Z2; former R7) |
| Agent Access | IssueMcpKey | POST `/system/mcp-keys` | `Created<McpKeyIssuedDto>` (secret once) | `ValidationProblem` | roadmap (Z2; former R7) |
| Agent Access | RevokeMcpKey | DELETE `/system/mcp-keys/{id}` | `NoContent` | `Problem(404 mcp-key-not-found)` | roadmap (Z2; former R7) |
| Agent Access | GetMcpInfo | GET `/system/mcp-info` | `Ok<McpInfoDto>` | — | roadmap (Z2; former R7) |

## Data plane (route group)

| Context | Slice | Method + path | Success | Errors | Slice |
|---|---|---|---|---|---|
| Connection Management | TestConnectionString | POST `/api/v1/connect` | `Ok<ConnectResultDto>` (test only) | `ValidationProblem`, `Problem(422 connect-network-unreachable / connect-timeout / connect-auth-failed / connect-tls-failed / connect-database-not-found / server-version-unsupported / connect-driver-error)` | R3 (endpoint, PostgreSQL first, Decision Z3), each release-1 dialect pack's Connect story (Decision P1) |
| Schema Catalog | Analyze | POST `/api/v1/analyze` | `Accepted<AnalyzeRunDto>` | `Problem(400 connection-id-missing)`, `Problem(404 connection-not-found)`, `Problem(409 credentials-unreadable)`, `Problem(409 analyze-already-running)` (extension `runId`) | R4 |
| Schema Catalog | GetAnalyzeRun | GET `/api/v1/analyze/runs/{runId}` (reads `rdbms_analyze_runs`) | `Ok<AnalyzeRunDto>` | `Problem(404 analyze-run-not-found)` | R4 |
| Data Access | GraphQL | POST `/graphql` (optional `X-Dry-Run: true`; mutations `createX`, `updateX`, `deleteX`, `upsertX(item)` in R6) | GraphQL JSON; dry run returns `extensions.sql` | HTTP 400 `errors[]` for invalid queries; `Problem(400 connection-id-missing)` / `Problem(404 connection-not-found)` before parse | R4 (wired), R5 (read), R6 (mutations, upsert) |
| Data Access | OData | GET/POST/PATCH/PUT/DELETE `/odata/{**path}` (`PUT /odata/{entitySet}({key})` = upsert, R6) (optional `X-Dry-Run: true`) | OData JSON; dry run returns `sql` | OData error body (`connection-id-missing` 400, `unknown-entity` 404, `key-not-found` 404, …) | R4 (wired), R5 (read), R6 (writes, upsert) |
| Agent Access | McpServer | POST `/mcp` (`MapMcp`) | MCP streamable HTTP | 401 | roadmap (Z2; former R7) |
| — | Probes | GET `/healthz`, `/readyz` | `Ok` / `Problem(503)` (R1: `/readyz` 200 while no store is configured; from R2, 503 while the store is unavailable and 200 on a canary mismatch, [00](00-system-store-and-bootstrap.md#startup-sequence)) | — | R1 |

## Common rules

| Rule | Value |
|---|---|
| Content type | `application/json`; errors `application/problem+json` with `code` and `traceId` |
| Concurrency | `ETag` on single-entity GET and on the annotation-set reads (`GET …/schema`, `GET …/schema/annotations`); `If-Match` required on PUT of connections, PUT of settings (and PUT of system mode, roadmap), PUT/enable/disable of jobs, PATCH of annotations and annotation revert (428 when missing, 412 when stale) |
| Dry run | `X-Dry-Run: true` on `/graphql` and `/odata` (reads and writes) → parse + compile only, zero target database calls; absent → execute. No API default, warning or policy; no validate endpoint |
| No confirmation (Decision Y1) | No endpoint or console page asks for a confirmation before a data write; a request that passes its checks runs. The same holds for the roadmap MCP tools, connection environment change and system-mode switch (Decision Z2); the MCP execution rule is a policy, not a confirmation |
| Conditional requests on `/odata` | No ETags; `If-Match` and `If-None-Match` follow [04 conditional requests](04-odata.md#conditional-requests-if-match-and-if-none-match) (412 `precondition-failed`, 304 on GET; never 428) |
| Idempotency | Not supported in this phase (Decision Y4): creates (`POST /odata/…`, GraphQL `create…`) are not idempotent (RFC 9110 §9.2.2) and clients must not blindly retry them; an `Idempotency-Key` header is ignored |
| Limits | Request body ≤ 256 KB; page size default 50, max 1,000 (over the cap or over `policy.maxPageSize` → 400 `page-size-exceeded`, never clamped); every write ≤ 1,000 rows (`Limits.MaxWriteRows`, a core constant, not a policy field; over → 400 `write-limit-exceeded`, Decision P5); connect timeout 10 s; command timeout 30 s (decisions 2026-12-12, L) |
| Not present | Audit, telemetry export, rate limiting, blacklist, IAM (all deferred to a later plan) |

`ConnectionDto` carries `health` (`healthy`, `degraded`, `failing`, `unknown`), `conditions[]` (`type`, `status`, `reason`, `message`, `lastTransitionAt`, `lastCheckedAt`, and `runId` on `Analyzed`) and `lastConnectedAt` ([01](01-connections.md#connection-health-conditions-decision-2026-12-12)); it has no `status` field. Condition reasons are codes from this registry.

## Error-code registry

Decision 2026-12-12: this table is the **only** definition of gateway error codes. Detail designs and stories cite codes from here and must not invent new ones; a new code is added here first. Envelope per surface follows AD-15 (ProblemDetails on `/api/v1`, `errors[].extensions.code` on GraphQL, OData error body, `structuredContent.code` on MCP).

| Code | HTTP | Meaning | Defined in |
|---|---|---|---|
| `validation-failed` | 400 | Generic `ValidationProblem` (field errors); on GraphQL also an unsupported construct, including the directives `@include` and `@skip` (Decision Y7); on OData also a conditional header that mixes `*` with entity tags | 10, 03, 04 |
| `route-not-found` | 404 | Unknown route under `/api/v1` (R1) | 10 |
| `if-match-required` | 428 | `If-Match` missing on a guarded write | 10 |
| `precondition-failed` | 412 | `If-Match` stale on a guarded system-entity write; on `/odata`, an `If-Match` or `If-None-Match` condition that evaluates to false on a request other than GET (the gateway has no ETags, so `If-Match` with entity tags is always false; [04 conditional requests](04-odata.md#conditional-requests-if-match-and-if-none-match), Decision Y2) | 10, 04 |
| `invalid-system-mode` | 400 | Roadmap (Decision Z2). Mode not `sandbox`/`production` | 00 |
| `provider-experimental` | 400 | Store provider behind `RDBMS_STORE_EXPERIMENTAL` | 00 |
| `store-test-failed` | 422 | Candidate store in `POST /system/store/test` or `PUT /system/store` cannot be reached or opened (replaces `store-unreachable`) | 00 |
| `store-migration-failed` | 422 | `PUT /system/store` could not migrate the candidate store; `system.env` unchanged | 00 |
| `setting-not-found` | 404 | Key not in the settings catalog (includes `system.mode`, which has its own endpoint when the system mode returns from the roadmap) | 00 |
| `store-unavailable` | 503 | The running system store is down (after `SQLITE_BUSY` retries, or at boot while retrying) and the request needs an uncached entry | 00 |
| `store-connection-unreadable` | health only | `system.env` store connection cannot be decrypted; setup routes only | 00 |
| `master-key-required` | startup exit | Container without mounted master key | 00 |
| `not-service-mode` | 409 | Restart requested outside a service install | 00 |
| `connection-string-invalid` | 400 | Builder cannot parse | 01 |
| `connection-string-key-not-allowed` | 400 | Key outside the allowlist | 01 |
| `connect-network-unreachable` | 422 | Host not resolved or not reachable | 01 |
| `connect-timeout` | 422 | Server did not answer within the 10 s connect timeout | 01 |
| `connect-auth-failed` | 422 | Login rejected | 01 |
| `connect-tls-failed` | 422 | TLS handshake failed | 01 |
| `connect-database-not-found` | 422 | Database missing or not accessible | 01 |
| `connect-driver-error` | 422 | Other driver error (number kept, message sanitized) | 01 |
| `server-version-unsupported` | 422 | Server below the dialect minimum (release 1: PostgreSQL 12, Firebird 3; roadmap packs: SQL Anywhere 17, MySQL 8.0.19, MariaDB 10.5, SQL Server 2008 / major 10; Oracle 12c while Oracle is set aside; Decisions N1, O1, Z3 2026-12-14). A SQL Server major 10 also gets this code until the SQL Server 2008 pack's Connect story ships (Decision Y10) | 01 |
| `server-dialect-mismatch` | 422 | The server belongs to the other MySQL family (MariaDB chosen for a MySQL server or the reverse) (MySQL and MariaDB pack Connect stories, Decisions N2 and P1), or a Firebird database uses SQL dialect 1 or 2 (reason "Firebird SQL dialect 1 is not supported; dialect 3 required"; Firebird pack Connect story, P1 consolidation) | 01 |
| `driver-not-installed` | 422 | The dialect's driver cannot be loaded (SQL Anywhere client missing from `RDBMS_SQLANYWHERE_CLIENT_DIR`); other dialects unaffected (SQL Anywhere pack Connect story, Decision P1) | 01 |
| `dialect-not-supported` | 400 | `dialect` names a dialect whose dialect pack Connect story has not shipped yet (Decision P1) | 01 |
| `dialect-read-not-available` | 501 | The connection's dialect has no read SQL yet (its pack's `ISqlSyntax` read members ship in the pack's Read SQL story; Decision P1) | 02 |
| `dialect-write-not-available` | 501 | The connection's dialect has no write SQL yet (its pack's write forms ship in the pack's Write SQL and errors story; Decision P1) | 02 |
| `connection-id-missing` | 400 | `X-Connection-Id` header missing on `/graphql`, `/odata` or `/api/v1/analyze` | 01, 03, 04, 06 |
| `connection-not-found` | 404 | Unknown connection id | 01 |
| `connection-name-taken` | 409 | Duplicate connection name on create or replace | 01 |
| `credentials-unreadable` | 409 | The current key ring cannot decrypt this connection; re-enter it | 00, 01 |
| `analyze-already-running` | 409 | A run is `pending` or `running` for the connection (unique-index violation); ProblemDetails extension `runId` names it (replaces `analyze-in-progress`) | 06 |
| `analyze-run-not-found` | 404 | Unknown or pruned run id | 06 |
| `never-tested` | condition reason | Connection not tested since create or new string | 01 |
| `never-analyzed` | condition reason | No succeeded analyze run yet | 01 |
| `analyze-running` | condition reason | An analyze run is pending or running | 01, 06 |
| `annotations-orphaned` | condition reason | Annotations refer to tables or columns missing from the current snapshot | 01, 06 |
| `interrupted-by-restart` | run error | The gateway restarted while the run was active | 06 |
| `introspection-permission-denied` | run error | Catalog not readable | 06 |
| `too-many-tables` | run error | Over the table cap | 06 |
| `not-analyzed` | 409 | No snapshot yet | 06 |
| `annotation-version-not-found` | 404 | Revert to an unknown version | 06 |
| `unknown-table`, `unknown-column` | 400 | Table or column named in a query body, filter, `orderBy` or annotation PATCH is not in the current snapshot, or is hidden (same code on GraphQL, OData `$filter`/`$select`, MCP and annotations) | 02, 06 |
| `unknown-entity` | 404 | OData entity set in the URL path is not in the current snapshot | 04 |
| `key-not-found` | 404 | OData key-addressed GET, PATCH or DELETE matched no row | 04 |
| `type-mismatch` | 400 | Value does not convert to the column's native type; also a Json or Xml column in a filter other than `isNull`, and a `contains`/`startsWith`/`endsWith` (OData `contains`, `startswith`, `endswith`) on a non-String column (Decision Y6) | 02 |
| `use-is-null` | 400 | A comparison with a null value (`eq: null`, `neq: null`) or a null inside an `in` list; use `isNull` (Decision Y6) | 02, 03 |
| `empty-in-list` | 400 | `in` with no values | 02 |
| `query-too-complex` | 400 | Filter nodes > 100, `in` > 500, or a LIKE pattern longer than the pack's `maxLikePatternBytes` (SAP SQL Anywhere 126 bytes; checked by the base generator, P1 consolidation) | 02 |
| `too-many-parameters` | 400 | Over the driver parameter limit | 02 |
| `one-root-field-only` | 400 | More than one GraphQL root field | 03 |
| `syntax-error` | 400 | GraphQL or OData parse error | 03, 04 |
| `filter-not-supported`, `option-not-supported`, `skip-not-supported` | 400 | OData feature outside the allowlist | 04 |
| `page-size-exceeded` | 400 | Requested page size (`first`, `X-Page-Size`, `Prefer: odata.maxpagesize`) > `policy.maxPageSize` or > 1,000; rejected, never clamped | 02, 03, 04, 05, 11 |
| `count-disabled` | 400 | `totalCount`/`$count` without `policy.allowCount` | 03 |
| `cursor-invalid` | 400 | Bad signature or encoding, or bound to another connection, table, order or filter | 05, 11 |
| `cursor-order-mismatch` | 400 | Header order differs from protocol order | 05 |
| `cursor-stale-schema` | 409 | Snapshot hash changed; restart from page 1 | 05 |
| `cursor-expired` | 400 | Token older than 24 h (target-data and system-entity list cursors) | 05, 11 |
| `cursor-requires-unique-key` | 400 | `after` on a table with no PK, unique index or declared cursor columns | 05 |
| `cursor-column-type` | 400 | Binary, LOB (`NativeColumnType.IsLob`, e.g. Firebird text BLOB, SQL Server `text`), Json or Xml order or cursor column | 05 |
| `filter-invalid` | 400 | System-entity list filter invalid | 11 |
| `orderby-invalid` | 400 | System-entity list order invalid, or a GraphQL `orderBy` list item with zero or more than one key | 03, 11 |
| `table-read-only` | 405 | Write on a view or a table without PK | 02 |
| `writes-disabled` | 403 | `policy.allowWrites = false` | 02 |
| `unbounded-write` | 400 | GraphQL update/delete with empty filter | 03 |
| `write-limit-exceeded` | 400 | A write is over the 1,000-row write limit (Decision P5): an insert with more than 1,000 rows (validator, before SQL), or an update, delete or upsert whose normalized affected-row count exceeds 1,000 (executor, after rollback). ProblemDetails extensions `limit` (1,000) and `affected` (rows in the insert request, or the affected-row count reported by the database); GraphQL `errors[].extensions` and MCP `structuredContent` carry the same two fields; the OData error object carries them as the instance annotations `@beehexa.limit` and `@beehexa.affected` ([04 errors](04-odata.md#errors), Decision Y3) | 01, 02, 04, 13 |
| `upsert-not-supported` | 400 | Upsert on a view or a table without PK (R6, Decision N 2026-12-14). An identity or generated-always PK is not a reason: a supplied key overrides generation (Decision P3) | 02, 03, 04 |
| `upsert-ambiguous-key` | 400 | MariaDB/MySQL upsert refused because `ON DUPLICATE KEY UPDATE` would match a unique key other than the PK (R6) | 02, 03 |
| `schema-drift` | 409 | Driver reports a missing table or column, or a column whose type no longer matches the snapshot (PostgreSQL `42P01`, `42703`, `42804`; `42883` is `database-error`, Decision Y11; each pack's `MapExecution` lists its equivalent numbers); run analyze | 02 |
| `statement-timeout` | 504 | Over the command timeout | 02 |
| `unique-violation` | 409 | Write violates a primary key or unique constraint (ISO SQLSTATE class 23, PostgreSQL 23505); each pack's `IErrorMapper.MapExecution` lists its driver numbers (Decision P1) | 02, 13 |
| `foreign-key-violation` | 409 | Write violates a foreign key (PostgreSQL 23503) | 02, 13 |
| `not-null-violation` | 400 | Write sets NULL into a NOT NULL column that the snapshot could not catch, e.g. a default or trigger (PostgreSQL 23502) | 02, 13 |
| `check-violation` | 400 | Write violates a CHECK constraint (PostgreSQL 23514) | 02, 13 |
| `identity-override-denied` | 403 | A write supplied an identity key value and the database refused the override (SQL Server `SET IDENTITY_INSERT` needs `ALTER` permission or table ownership; Decision P3) | 02, 13 |
| `database-error` | 502 | Other driver error (sanitized) | 02 |
| `execution-not-allowed` | MCP `isError` | Roadmap (Decision Z2). System mode forbids executing on this environment | 07 |
| `connection-not-allowed` | MCP `isError` | Roadmap (Decision Z2). MCP key allowlist excludes the connection | 07 |
| `mcp-key-not-found` | 404 | Roadmap (Decision Z2). `DELETE /system/mcp-keys/{id}` names an unknown or already revoked key | 07 |
| `job-not-found` | 404 | Unknown job key | 12 |
| `invalid-schedule` | 400 | Interval/cron/caps outside bounds or cron period < 60 s | 12 |
| `job-run-in-progress` | 409 | Run now on a target whose run is still running | 12 |
| `skipped-capacity` | run outcome; 409 on Run now | The job's `max_concurrency` was full when the fire tried to acquire a slot; the fire was skipped | 12 |
| `job-timeout` | run error | Job run exceeded its `timeout_seconds` | 12 |
| `interrupted-by-shutdown` | run error | Gateway stopped while the job run was open | 12 |
| `analyze-run-stalled` | run error / condition reason | Analyze run `running` longer than `stallAfterSeconds` or `pending` longer than `pendingAfterSeconds`; worker cancelled, run reaped | 06, 12 |
| `schema-fingerprint-mismatch` | condition reason | Background drift check: live catalog fingerprint differs from the current snapshot | 12 |
| `check-stale` | display reason | `lastCheckedAt` older than 2× effective interval of an enabled job (derived, never stored) | 12 |

## Notes

- Decision: 2026-12-14 (P1 consolidation). Added `mcp-key-not-found` (404, R7 revoke) and widened four meanings: `server-dialect-mismatch` also covers a Firebird SQL dialect 1 database (the server answers, but in an incompatible SQL dialect, which is closer to a dialect mismatch than to an unsupported version); `query-too-complex` covers the pack's LIKE pattern limit; `cursor-column-type` names `NativeColumnType.IsLob`; `schema-drift` covers type changes.
- Decision: 2026-12-14 (P1 consolidation), "column type changed" errors (42883 part superseded by Decision Y11, below). PostgreSQL `42804` (`datatype_mismatch`) and `42883` (`undefined_function`, e.g. "operator does not exist: integer = text") map to `schema-drift`. Reason: the gateway builds every statement from snapshot column names and types, so a type error from a statement it generated means the snapshot type no longer matches the database, and "run analyze" is the correct hint. A `42883` that the generator can cause on an unchanged schema (the PostgreSQL pack notes a LIKE on an enum column) stays `database-error`; the pack decides per case. Other packs map their equivalent numbers in `MapExecution` (SQL Server 544 and 8106 after an identity change; see each pack's Write SQL and errors story).
- Decision: 2026-12-14 (Decision P3, user). Added `identity-override-denied` (403). `upsert-not-supported` keeps its meaning; an identity primary key no longer refuses an upsert.
- Decision: 2026-12-14 (Decision P4, user). Added `write-limit-exceeded` (400, extensions `limit` and `affected`) for the policy write caps (superseded by Decision P5, see below).
- Decision: 2026-12-14 (Decision P5, user). `write-limit-exceeded` now means "over the 1,000-row write limit" (`Limits.MaxWriteRows`); `UpdatePolicy` no longer validates write-cap fields ([01 write limit](01-connections.md#write-limit-and-policy-limits-decision-p5)).
- Decision: 2026-12-14 (Decisions Y1–Y4, Y6, Y7, Y10; user decisions and architect R&D). Meanings widened, no new code: `validation-failed` (GraphQL directives, OData mixed conditional header), `precondition-failed` (OData conditional requests without ETags), `use-is-null` (null inside `in`), `type-mismatch` (Json/Xml filters, string operators on non-String columns), `server-version-unsupported` (SQL Server major 10 until the 2008 pack ships), `write-limit-exceeded` (OData instance annotations). Common rules state that no confirmation exists and that create idempotency is not supported. No spec read for Decisions Y2–Y4 requires a new code.
- Decision: 2026-12-14 (Decision Y11, architect). PostgreSQL `42883` maps to `database-error`, as the [PostgreSQL design](dialects/postgresql.md#errors) and its Write SQL and errors story already say: the same SQLSTATE also answers a `Like` on an enum column on an unchanged schema, so it is not evidence of drift.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). Endpoints GetSystemMode, SetSystemMode, SetEnvironment, ListMcpKeys, IssueMcpKey, RevokeMcpKey, GetMcpInfo and McpServer (`/mcp`) are marked roadmap; registry codes used only by MCP or the system mode (`invalid-system-mode`, `execution-not-allowed`, `connection-not-allowed`, `mcp-key-not-found`) are marked roadmap and kept. No `invalid-environment` code exists (the environment endpoint answers a plain `ValidationProblem`). `server-version-unsupported` lists the release-1 minimums first (PostgreSQL 12, Firebird 3). Slice ids stay R-ids, mapped to U1–U9 by the spine capability map.
- Decision: 2026-12-14 (architect r16). `UpdatePolicy` lists `Problem(404 connection-not-found)` for an unknown connection id, as every other `/connections/{id}` endpoint and [01 API contract](01-connections.md#api-contract) error codes already state; no new code. The `mcp-key-not-found` status stays in this registry as roadmap and is not part of the release-1 `ErrorCodes.HttpStatus` list in [13a](13-core-pipeline-contracts.md#errors-results-and-limits). `database-error` carries the extension `sqlState` from `IErrorMapper.SqlStateOf`, never a provider error number ([13a read and write execution](13-core-pipeline-contracts.md#read-and-write-execution)); `providerErrorNumber` belongs to the connect failures of [01](01-connections.md#categorized-connect-failures).
