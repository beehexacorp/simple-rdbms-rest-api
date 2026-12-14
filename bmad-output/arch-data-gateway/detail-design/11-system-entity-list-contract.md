# 11 — Search, advanced filter and cursor pagination for system entities

**Answer first.** Every list endpoint of a system entity (connections, annotations, annotation history, snapshots, analyze runs, settings, job definitions, job runs; MCP keys are roadmap, Decision Z2) accepts one contract (decision 2026-12-12): `q` for full-text search, `filter` for an advanced AND/OR filter tree learned from dashboard-v2, `orderBy`, `first` (≤ 1,000) and `after` (opaque cursor). It returns `{ items, pageInfo: { hasNextPage, endCursor } }`. The backend implements it once in `Beehexa.Rdbms.Core` (`ListQuery`, `Page<T>`) over EF Core; the console implements it once in `shared/api/listContract.ts` and `widgets/entity-list`. This contract is for the **system store**; target-database data uses GraphQL/OData ([03](03-graphql.md), [05](05-cursor-pagination.md)).

## Request

`GET /api/v1/connections?q=erp&filter=<url-encoded JSON>&orderBy=name:asc&first=50&after=<cursor>`

Long filters may use `POST /api/v1/<entity>/search` with the same fields as a JSON body (same handler).

| Parameter | Type | Default | Rule |
|---|---|---|---|
| `q` | string ≤ 200 chars | none | Full-text over the entity's searchable fields (table below); tokens AND-ed; case- and accent-insensitive |
| `filter` | FilterNode JSON | none | Tree below; ≤ 50 leaves, depth ≤ 4 |
| `orderBy` | `field:asc\|desc[,field:dir]` | entity default | Only sortable fields; `id` appended as tie-breaker |
| `first` | int 1–1,000 | 50 | > 1,000 → 400 `page-size-exceeded` (rejected, never clamped) |
| `after` | string | none | HMAC-signed cursor bound to entity, `q`, `filter` and `orderBy` hash; mismatch → 400 `cursor-invalid`; older than 24 h → 400 `cursor-expired` |

## Advanced filter (learned from dashboard-v2)

The tree shape is copied from dashboard-v2, which already ships a builder and summary UI for it:

| dashboard-v2 source | What we reuse |
|---|---|
| `/config/workspaces/dashboard-v2/src/shared/ui/filters/types.ts` | `FilterLeaf { leftOp, condition, rightOp }`, `FilterGroupNode { condition: 'AND'\|'OR', rightOp: FilterNode[] }`, `FacetOption`, `FacetsResolver` for context-aware options |
| `/config/workspaces/dashboard-v2/src/shared/ui/filters/FilterGroup.vue` (operator lists by `displayType`, lines ~541–590) | Operator set per field type, default operator `eq()`, right-operand reset on field change |
| `/config/workspaces/dashboard-v2/src/shared/ui/filters/FilterSummary.vue`, `FilterSummaryItem.vue`, `lib/filterFormatters.ts` | Read-only chips summarizing the active filter |
| `/config/workspaces/dashboard-v2/src/shared/model/odata-types.ts` (`QueryDslFilter`, `QueryDslRequest`) | Wire shape `{ leftOp, condition, rightOp }` |
| `/config/workspaces/dashboard-v2/src/features/filter-jobs/model/useJobsFilters.ts`, `filterPresets.ts`, `ui/JobsFilterBuilder.vue` | Feature owns filter construction; writing the filter re-keys the list query; presets wrapped in an AND group |
| `/config/workspaces/dashboard-v2/src/entities/job/lib/jobsPagination.ts`, `api/useJobsListQuery.ts` | Cursor paging with a guard against a repeated cursor |

Differences from dashboard-v2 (deliberate): operators use the gateway names `eq neq gt gte lt lte contains notContains startsWith endsWith isNull in` (same list as GraphQL, decision 2026-12-12) instead of `eq()`/`gteq()`; pagination is cursor-only (dashboard-v2 `QueryDslRequest` still carries `offset`).

```json
{ "condition": "AND", "rightOp": [
  { "leftOp": "dialect", "condition": "in", "rightOp": ["postgresql", "firebird"] },
  { "condition": "OR", "rightOp": [
    { "leftOp": "health", "condition": "eq", "rightOp": "failing" },
    { "leftOp": "tags", "condition": "contains", "rightOp": "erp" } ] } ] }
```

| Field `displayType` | Operators |
|---|---|
| TEXT | `eq neq contains notContains startsWith endsWith isNull in` |
| SINGLE_CHOICE / MULTI_CHOICE (facets) | `eq neq in isNull` (`contains` for tag arrays) |
| DATETIME | `eq gt gte lt lte isNull` |
| NUMBER | `eq neq gt gte lt lte isNull in` |
| BOOLEAN | `eq` |

## Searchable and filterable fields per entity

| Entity | Endpoint | `q` searches | Filter fields | Default order |
|---|---|---|---|---|
| Connection | GET `/connections` | name, tags, dialect, host and database (from `redacted_preview`) | dialect, tags, health (`healthy`, `degraded`, `failing`, `unknown`), condition reason, serverVersion, createdAt, lastConnectedAt (`environment` is roadmap with MCP, Decision Z2) | `name:asc` |
| Annotation | GET `/connections/{id}/schema/annotations` | table, column, note, enum labels | kind (table/column), author (`user`/`agent`/`import`, [06](06-analyze-and-annotations.md#annotations-model); `agent` rows exist only once the roadmap MCP tools write them), hidden, updatedAt | `table:asc,column:asc` |
| Snapshot | GET `/connections/{id}/snapshots` | — (no text) | version, createdAt, hash | `version:desc` |
| Analyze run | GET `/connections/{id}/analyze-runs` ([06](06-analyze-and-annotations.md#analyze-api-data-plane)) | error code, error message | status, createdAt, finishedAt | `createdAt:desc` |
| Setting | GET `/system/settings` (catalog keys; `system.mode` excluded, [00](00-system-store-and-bootstrap.md#settings-key-catalog)) | key, description | key prefix, updatedAt, updatedBy | `key:asc` |
| MCP key (roadmap, Decision Z2) | GET `/system/mcp-keys` | name | revoked, createdAt, lastUsedAt | `createdAt:desc` |
| Job definition | GET `/system/jobs` | job key, description | enabled, scope, scheduleKind, lastOutcome, updatedAt | `jobKey:asc` |
| Job run | GET `/system/job-runs` | message, error code | jobKey, connectionId, outcome, trigger, startedAt, durationMs | `startedAt:desc` |
| Annotation version | GET `…/annotations/{id}/history` | note | author, createdAt | `createdAt:desc` |

## Response

```json
{ "items": [ { "id": "01JF…", "name": "ERP staging", "dialect": "postgresql", "tags": ["erp"] } ],
  "pageInfo": { "hasNextPage": true, "endCursor": "eyJ2IjoxLC…" } }
```

`totalCount` is not returned (count is deferred, as for target data).

## Full-text implementation per store provider

| Store | Mechanism |
|---|---|
| SQLite (default) | FTS5 virtual table `rdbms_search` (entity, id, text) maintained in the same `SaveChanges` transaction; query `MATCH` with prefix tokens |
| PostgreSQL | `tsvector` generated column + GIN index, `websearch_to_tsquery('simple', unaccent(q))` |
| SQL Server | `LIKE` over a normalized `search_text` column (Full-Text Search not assumed installed) |
| MySQL / MariaDB / Firebird (flagged) | `LIKE` over `search_text` |

All providers apply the same normalization (lower case, accents removed) when writing `search_text`, so results match across stores for ASCII and Vietnamese input.

## Cursor

Keyset on the `orderBy` fields + `id` (ULID), using the same token codec as [05](05-cursor-pagination.md) with the Data Protection purpose `rdbms.list-cursor.v1`, listed in the key purposes of [00](00-system-store-and-bootstrap.md#key-management-and-threat-model-d12). n+1 fetch decides `hasNextPage`.

## Errors

Defined in the [error-code registry](10-minimal-api-catalog.md#error-code-registry).

| Code | HTTP | Cause |
|---|---|---|
| `filter-invalid` | 400 | Unknown field, operator not allowed for the field type, depth or leaf limit |
| `orderby-invalid` | 400 | Field not sortable |
| `page-size-exceeded` | 400 | `first` > 1,000 |
| `cursor-invalid` | 400 | Tampered or bound to another query |
| `cursor-expired` | 400 | Cursor older than 24 h; restart from the first page |

## Console behavior

`widgets/entity-list` = search `Input` (debounced 300 ms) + "Advanced filter" `Dialog` with the filter builder (shadcn port of `FilterGroup`) + `FilterSummary` chips + TanStack `useInfiniteQuery` with "Load more". The query key contains `q`, `filter` and `orderBy`, so any change restarts from the first page (dashboard-v2 `useJobsFilters` pattern).

## Notes

- Decision: 2026-12-14 (Decision P4, user). The `sensitivity` annotation field is removed: data sensitivity and masking are deferred; `hidden` stays.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). The connection `environment` filter field and the MCP key list are marked roadmap; the filter and response examples use `dialect`, `health` and `tags` instead of `environment`, with the release-1 dialects PostgreSQL and Firebird.
