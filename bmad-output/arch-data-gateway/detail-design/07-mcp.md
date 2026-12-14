# 07 — MCP server

> **Roadmap — not in this plan (Decisions Z2 and Z5, user, 2026-12-14).** This whole document is the design of the Product Roadmap item [MCP agent access](../../../docs/ProductRoadmap.md#mcp-agent-access): the MCP tools (learn, validate, annotate, sample, execute, mutate), MCP API keys, the MCP install page, and the system mode × connection environment execution rule with OKR-3 and INV-16. It is kept unchanged for when that item is scheduled and binds no release-1 slice (U1–U9 in the [spine delivery slices](../arch-data-gateway.md#delivery-slices)). Release 1 has no `/mcp` route, no system mode and no connection environment; the dry-run use case, annotations, the 1,000-row write limit and the query language this document reuses ship for humans and API callers. Every "R7" below means the former R7 epic (MCP and remaining), whose MCP stories moved to the roadmap.

**Answer first.** The gateway hosts a stateless streamable-HTTP MCP server at `/mcp` on the gateway's one port; ingress exposes only this path. It uses `ModelContextProtocol.AspNetCore` 2.4.1. Agents can learn schemas, read the query guide, validate queries (dry run: the compiled SQL is returned, nothing is executed) and write annotations on **any** connection. Agents can execute queries or read sample data only when the global **system mode** allows the connection's **environment** (decision 2026-12-11). System mode `sandbox` allows sandbox connections only. System mode `production` allows sandbox and production connections. Each execute handler checks this server-side; tool annotations are hints only. The purpose of the MCP in this phase is to let an AI agent read the analyzed schema, build GraphQL and OData requests and execute them to test the results; data sensitivity tagging and masking are deferred (Decision P4). Security hardening (IAM) is deferred because the tool is installed privately and used by authorized people. An API key from the console authenticates the agent until SSO exists. Basis: D7, D13 and the Role Storming ideas in [ideas.md](../../brainstorm-data-gateway/ideas.md); [web-r1-1.md](../../research-data-gateway/digests/web-r1-1.md) C17–C19; [web-r2-1.md](../../research-data-gateway/digests/web-r2-1.md) C10–C12; AD-11, AD-18 and AD-20 in the [spine](../arch-data-gateway.md).

## Hosting

```csharp
builder.Services.AddMcpServer()
    .WithHttpTransport(o => o.Stateless = true)          // C18
    .WithTools<RdbmsLearnTools>().WithTools<RdbmsExecuteTools>().WithTools<RdbmsAnnotateTools>()
    .WithResources<RdbmsSchemaResources>().WithPrompts<RdbmsPrompts>();
app.MapMcp("/mcp").AddEndpointFilter<McpApiKeyFilter>();   // one port; no RequireHost (decision 2026-12-12)
```

| Rule | Detail |
|---|---|
| Transport | Streamable HTTP; legacy SSE is not used (C18 MCP9004) |
| Hosts / CORS | Restrict `AllowedHosts`; no CORS for `/mcp` (C18) |
| Planes | Tools call the data-plane services and the annotation service in-process. They never call `/api/v1/system/*` or connection CRUD (D13). |
| Output | Every tool sets `UseStructuredContent=true` with an object `outputSchema`, and also returns the JSON as text (C11). Tool failures use `isError: true` (C11). |
| Naming | `rdbms_<tool>`, well under the 128-char client limit ([ideas.md](../../brainstorm-data-gateway/ideas.md)) |

## Authentication: API key until SSO

| Item | Rule |
|---|---|
| Header | `X-Mcp-Api-Key: rk_<26 ULID>_<32 random base62>` (format is an Assumption) |
| Storage | `rdbms_mcp_keys`: id, name, SHA-256 hash of the secret, created, lastUsed, revoked, optional connection allowlist |
| Issue | Console MCP page → control plane `POST /api/v1/system/mcp-keys`. The secret is shown once. |
| Failure | 401 with no MCP body |
| Revoke | `DELETE /api/v1/system/mcp-keys/{id}`; an unknown or already revoked id → 404 `mcp-key-not-found`. The revoke invalidates the key's [read-cache entry](00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l) before it answers, so the next call with that key gets 401 |
| Later | OAuth through SSO with S256 PKCE (C18) |

### Key contract and verification (R7 story 1)

Moved from [R7 story 1](../../initiative-data-gateway-roadmap/tickets/epic-gw-mcp-agent-access/tickets/story-issue-and-revoke-mcp-keys.md) on 2026-12-14; the story keeps the acceptance criteria.

| Item | Rule |
|---|---|
| Key value | `rk_<id>_<secret>`: `id` is a new ULID; `secret` is 32 characters drawn uniformly from `[0-9A-Za-z]` with `RandomNumberGenerator.GetString`. Header pattern `^rk_[0-9A-HJKMNP-TV-Z]{26}_[0-9A-Za-z]{32}$` |
| Stored hash | `secret_hash` = lowercase hex SHA-256 of the UTF-8 secret; no pepper and no Data Protection purpose ([00 key management](00-system-store-and-bootstrap.md#key-management-and-threat-model-d12)). Columns follow the [00 data model](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12); `connection_allowlist` is a JSON array or null; `search_text` is the normalized name; migration `R7_Mcp` |
| Issue body | `name` required, trimmed, 1–100 characters; `connectionAllowlist` is `null` (all connections) or 1–100 distinct existing connection ids. Violations → `ValidationProblem` (`validation-failed`, or `connection-not-found` on the offending list item) |
| Issue answer | 201 with `Location: /api/v1/system/mcp-keys/{id}` and `McpKeyIssuedDto`; its `key` is the only place the full value ever appears |
| List | The MCP key row of the [list contract](11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity); items are `McpKeyDto` with `prefix` `rk_<id>_…`, never the secret or its hash |
| Revoke | Sets `revoked_at` (soft delete); an unknown or already revoked id → 404 `mcp-key-not-found` (Revoke row above) |
| Verification | `McpApiKeyFilter` on `/mcp` answers 401 with an empty body, before the MCP SDK runs, when the header is missing or malformed, names an unknown key, carries a different secret, or names a revoked key. The lookup goes through the [read-cache](00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l) entry "MCP key", keyed by the secret hash; the filter checks that the entry's key id equals the id in the header and that the key is not revoked. Store down and key not cached → 503 `store-unavailable`. On success it stores `McpCaller(KeyId, Allowlist)` in `HttpContext.Items` |
| Last used | `last_used_at` is updated at most once per 60 s per key (`TimeProvider`); a failed write logs `mcp.key.touch-failed` with the key id and never fails the call |
| Allowlist | `McpAccess.RequireConnection` returns `connection-not-allowed` when the key's allowlist lacks the connection; `McpAccess.Filter` removes non-listed connections from listings. Every tool that takes a `connectionId` calls `RequireConnection` first |
| Server info | Name `beehexa-rdbms`; version = the gateway assembly version |
| Logs | The key id only; never the key value, the secret or its hash |

```csharp
// Beehexa.Rdbms.Gateway/Features/AgentAccess/ — IssueMcpKey/, ListMcpKeys/, RevokeMcpKey/, McpServer/
public sealed record IssueMcpKeyRequest(string? Name, IReadOnlyList<string>? ConnectionAllowlist);
public sealed record McpKeyIssuedDto(string Id, string Name, string Key, string Prefix, DateTimeOffset CreatedAt,
    IReadOnlyList<string>? ConnectionAllowlist);                                   // Key = "rk_<id>_<secret>", shown once
public sealed record McpKeyDto(string Id, string Name, string Prefix, DateTimeOffset CreatedAt, DateTimeOffset? LastUsedAt,
    DateTimeOffset? RevokedAt, IReadOnlyList<string>? ConnectionAllowlist);         // Prefix = "rk_<id>_…"
public sealed record McpCaller(string KeyId, IReadOnlySet<string>? Allowlist);
public sealed class McpApiKeyFilter : IEndpointFilter;                              // 401 empty body | 503 store-unavailable
public static class McpAccess
{
    public static GatewayError? RequireConnection(McpCaller caller, string connectionId);   // connection-not-allowed
    public static IReadOnlyList<T> Filter<T>(McpCaller caller, IReadOnlyList<T> items, Func<T, string> id);
}
public static class McpToolResult                                                    // shared by stories 2 and 3
{
    public static CallToolResult Error(GatewayError error, string message, object? details = null); // isError + text + structuredContent.code
}
```

```mermaid
sequenceDiagram
  participant A as Agent (MCP client)
  participant F as McpApiKeyFilter
  participant C as Read cache
  participant S as MCP SDK handler
  A->>F: POST /mcp, X-Mcp-Api-Key
  F->>F: format check
  F->>C: lookup by SHA-256(secret)
  C-->>F: key id, revoked, allowlist
  F->>F: key id equals header id, not revoked
  alt any check fails
    F-->>A: 401 (empty body)
  else ok
    F->>S: next() with McpCaller
    S-->>A: JSON-RPC response
  end
```

SDK note (probe 2026-12-14, `ModelContextProtocol.AspNetCore` 2.4.1): a handler that throws `McpException` reaches the client as `isError` text without `structuredContent`, so coded errors are returned as a `CallToolResult` through `McpToolResult.Error`.

## Tool catalog

| Tool | Purpose | Any connection | Execution rule applies | readOnly | destructive | idempotent |
|---|---|---|---|---|---|---|
| `rdbms_list_connections` | id, name, dialect, version, environment, `executable` (computed with the current system mode), tags | ✅ | | true | false | true |
| `rdbms_describe_connection` | capabilities, policy, snapshot version, environment, system mode | ✅ | | true | false | true |
| `rdbms_get_schema` | full SDL or CSDL (`format`) | ✅ | | true | false | true |
| `rdbms_search_schema` | keyword over table and column names and notes | ✅ | | true | false | true |
| `rdbms_get_table` | columns, keys, FKs, notes, enum values | ✅ | | true | false | true |
| `rdbms_get_query_guide` | how to write GraphQL or OData here, headers, examples | ✅ | | true | false | true |
| `rdbms_validate_query` | dry run: parse + validate + compile; returns SQL preview and errors | ✅ | | true | false | true |
| `rdbms_annotate_table` | upsert table note (author=agent) | ✅ | | false | false | true |
| `rdbms_annotate_column` | upsert column note, enum values | ✅ | | false | false | true |
| `rdbms_sample_rows` | ≤ 20 rows, hidden columns omitted | | ✅ | true | false | true |
| `rdbms_execute_graphql` | run a GraphQL query (read) | | ✅ | true | false | true |
| `rdbms_execute_odata` | run an OData GET | | ✅ | true | false | true |
| `rdbms_mutate_graphql` | run a GraphQL mutation: create, update, delete or upsert | | ✅ | false | true | false |
| `rdbms_mutate_odata` | OData POST, PATCH, PUT (upsert) or DELETE | | ✅ | false | true | false |

Delivery (Decision N, 2026-12-14, supersedes the 2026-12-12 split): the whole MCP surface — keys, learn/validate/annotate tools, read execute tools, both mutate tools under the system-mode rule, and the install page — ships in [R7](../../initiative-data-gateway-roadmap/tickets/epic-gw-mcp-agent-access/epic-gw-mcp-agent-access.md), after the read pipeline (R5) and the write pipeline with upsert (R6) exist.

**Why `rdbms_validate_query` stays** (decision 2026-12-12): the HTTP API has no validate endpoint; callers send `X-Dry-Run: true`. The MCP tool is kept because an agent cannot execute on a connection blocked by the system mode and still needs the compiled-SQL preview to write a correct query. It calls the same `DryRunQuery` use case as `X-Dry-Run: true` ([03](03-graphql.md#dry-run-decision-2026-12-12)), so there is one implementation.

Every tool sets `openWorld=false`. These hint names and defaults come from the MCP schema and the SDK attribute (C10, C12). Reads and writes are separate tools, so a client can approve them differently. A human SHOULD be able to deny a call (C11); that approval is the MCP client's own feature. The gateway adds no confirmation, elicitation or required dry run before any tool runs, a write included (Decision Y1): a write tool that the [execution rule](#execution-rule-system-mode--connection-environment) allows executes at once. The execution rule is a policy, not a confirmation, and is unchanged. Agents may not set `hidden`; they write notes, examples and enum values only. This rule is an Assumption chosen to keep the agent from changing what it can see.

## Input and output schemas (examples)

`rdbms_validate_query` input:

```json
{ "type": "object", "required": ["connectionId", "format", "query"],
  "properties": {
    "connectionId": { "type": "string" },
    "format": { "enum": ["graphql", "odata"] },
    "query": { "type": "string", "description": "GraphQL document, or OData relative URL such as orders?$filter=... or orders(7)" },
    "method": { "enum": ["GET", "POST", "PATCH", "PUT", "DELETE"], "default": "GET", "description": "OData only: the HTTP method of the request to validate" },
    "body": { "type": "object", "description": "OData only: the JSON body of a POST, PATCH or PUT" },
    "variables": { "type": "object" },
    "cursorColumns": { "type": "string", "description": "e.g. created_at,id" },
    "pageSize": { "type": "integer", "minimum": 1 } } }
```

Output:

```json
{ "valid": true, "operation": "select", "table": "sales.orders",
  "sql": "SELECT TOP (51) [id], ... WHERE ([status] IN (@p0, @p1)) ...",
  "parameters": [ { "name": "@p0", "type": "String", "nativeType": "nvarchar(20)" }, { "name": "@p1", "type": "String", "nativeType": "nvarchar(20)" } ],
  "errors": [], "warnings": ["customer_id is nullable; NULLs sort last"] }
```

Parameter **values** are omitted from the preview, so validation reveals no data. `rdbms_execute_graphql` takes the same input and returns `{ rows: [...], pageInfo: {hasNextPage, endCursor}, rowCount, durationMs }`. `rdbms_mutate_*` returns `{ affectedRows, items: [...] }`.

### Tool input and output schemas (R7 stories 2 and 3)

Moved from [R7 story 2](../../initiative-data-gateway-roadmap/tickets/epic-gw-mcp-agent-access/tickets/story-mcp-learn-validate-annotate.md) and [R7 story 3](../../initiative-data-gateway-roadmap/tickets/epic-gw-mcp-agent-access/tickets/story-mcp-execute-under-system-mode.md) on 2026-12-14; the stories keep the acceptance criteria. Access and state failures use `McpToolResult.Error` with `structuredContent { code, connectionId }`; execution-rule denials add `environment` and `systemMode`; pipeline errors carry `{ code, message, target? }` and never SQL, a parameter value or a driver message.

| Tool | Input (JSON schema essentials) | `structuredContent` |
|---|---|---|
| `rdbms_list_connections` | `{}` | `{ systemMode, connections: [ { id, name, dialect, serverVersion, environment, executable, analyzed, tags } ] }` |
| `rdbms_describe_connection` | `{ connectionId }` | `{ id, name, dialect, serverVersion, capabilities, policy: { maxPageSize, timeoutSeconds, allowWrites, allowCount }, snapshotVersion, environment, systemMode, executable, credentialsReadable }` |
| `rdbms_get_schema` | `{ connectionId, format: "graphql"\|"odata" }` | `{ connectionId, format, snapshotVersion, projectionHash, text }` |
| `rdbms_search_schema` | `{ connectionId, query (1–200 chars), limit? (1–50) }` | `{ matches: [ { table, entity, column, kind: "table"\|"column", matchedOn: "name"\|"description", snippet } ] }` |
| `rdbms_get_table` | `{ connectionId, table }` (entity name or `schema.table`) | `{ table, entity, kind: "table"\|"view", readOnly, primaryKey, uniqueKeys, foreignKeys, note, columns: [ { name, field, scalarType, nativeType, nullable, identity, computed, note, enumValues, examples } ] }` |
| `rdbms_get_query_guide` | `{ format }` | `{ format, markdown }` |
| `rdbms_validate_query` | `{ connectionId, format, query, variables?, method? ("GET"\|"POST"\|"PATCH"\|"PUT"\|"DELETE", OData only), body? (object), cursorColumns?, pageSize? }` | `{ valid, operation, table, sql, parameters: [ { name, type, nativeType } ], statements, errors: [ { code, message, target?, line?, column? } ], warnings }` |
| `rdbms_annotate_table` | `{ connectionId, table, note?, examples? }` | `{ annotationId, version, annotationsVersion, projectionHash }` |
| `rdbms_annotate_column` | `{ connectionId, table, column, note?, enumValues?, examples? }` | same |
| `rdbms_sample_rows` | `{ connectionId, table, limit? (1–20) }` | `{ table, columns, rows, rowCount }` |
| `rdbms_execute_graphql` | `{ connectionId, query, variables?, cursorColumns?, pageSize? }` | `{ rows, pageInfo, totalCount?, rowCount, durationMs }` |
| `rdbms_execute_odata` | `{ connectionId, path, cursorColumns?, pageSize? }` | `{ rows, nextPath?, count?, rowCount, durationMs }` |
| `rdbms_mutate_graphql` | `{ connectionId, query, variables? }` | `{ affectedRows, items, durationMs }` |
| `rdbms_mutate_odata` | `{ connectionId, method, path, body? }` | `{ status, affectedRows, entity?, location? }` |

```csharp
// Beehexa.Rdbms.Gateway/Features/AgentAccess/McpServer/
public sealed class RdbmsLearnTools;      // [McpServerToolType]; McpCaller from IHttpContextAccessor (story 1)
public sealed class RdbmsAnnotateTools;   // registered with McpServerTool.Create(MethodInfo, Func<RequestContext<CallToolRequestParams>, object>, options)
                                          // so the instance sees the raw Params.Arguments and rejects keys outside its schema
public sealed class RdbmsSchemaResources; public sealed class RdbmsPrompts;
public sealed class SchemaSearch { public IReadOnlyList<SchemaMatch> Find(SchemaProjection projection, string query, int limit); }
// Guides: Beehexa.Rdbms.Gateway/Features/AgentAccess/McpServer/Guides/graphql.md, odata.md (embedded resources)
public sealed class RdbmsExecuteTools;                         // [McpServerToolType]; hints per the catalog (mutate: ReadOnly false, Destructive true, Idempotent false)
public sealed class ExecutionGuard
{
    public ValueTask<GatewayError?> Require(string connectionId, CancellationToken ct);   // execution-not-allowed | store-unavailable
}
```

SDK note (`ModelContextProtocol.Core` 2.4.1 XML documentation, read 2026-12-14): tool parameters bind from `CallToolRequestParams.Arguments`, so a tool method cannot see arguments it does not declare; `McpServerTool.Create(MethodInfo, Func<RequestContext<CallToolRequestParams>, object>, McpServerToolCreateOptions)` exposes `Params.Arguments`. `HttpServerTransportOptions.PerSessionExecutionContext` defaults to false, so `IHttpContextAccessor` works in handlers.

## Query language

Agents write the same GraphQL as every other caller ([03](03-graphql.md#naming-decision-2026-12-12)). `rdbms_get_query_guide` returns this example, the operator list `eq neq gt gte lt lte contains notContains startsWith endsWith isNull in` with `and` / `or`, and the rule that `orderBy` is a list of single-key objects:

```graphql
query { orders(filter: { and: [ { status: { in: ["open", "hold"] } }, { or: [ { total: { gt: 100 } }, { customer_id: { isNull: true } } ] } ] },
               orderBy: [{ created_at: ASC }], first: 50) { edges { node { id status } cursor } pageInfo { hasNextPage endCursor } } }
```

Page size is capped at 1,000 rows and every statement at 30 s (decision 2026-12-12). Rate limiting, telemetry and audit are deferred to a later plan; security (IAM) is deferred too.

## Execution rule: system mode × connection environment

| System mode (`rdbms_settings`, [00](00-system-store-and-bootstrap.md#system-mode-decision-2026-12-11)) | Connection environment ([01](01-connections.md)) | Learn / validate / annotate | Sample / execute / mutate |
|---|---|---|---|
| `sandbox` | `sandbox` | ✅ allowed | ✅ allowed |
| `sandbox` | `production` | ✅ allowed | ❌ `execution-not-allowed` |
| `production` | `sandbox` | ✅ allowed | ✅ allowed |
| `production` | `production` | ✅ allowed | ✅ allowed |

Rule: `allowed = connection.environment == "sandbox" || systemMode == "production"`. Writes also need `policy.allowWrites` and stay within the fixed write limit of 1,000 rows (`Limits.MaxWriteRows`, Decision P5).

```mermaid
flowchart TD
  A[Tool call] --> B{API key valid and not revoked?}
  B -->|no| X1[401]
  B -->|yes| D{Key allowlist includes connection?}
  D -->|no| X3[isError: connection-not-allowed]
  D -->|yes| E{Tool kind}
  E -->|learn / validate / annotate| F[Run; no target rows read]
  E -->|sample / execute / mutate| G[Read connection.environment and system mode through the read-through cache that writes invalidate synchronously]
  G --> H{environment == sandbox OR systemMode == production?}
  H -->|no| X4[isError: execution-not-allowed]
  H -->|yes| I{Mutate and policy.allowWrites?}
  I -->|no| X5[isError: writes-disabled]
  I -->|yes or read| J[Same pipeline as /graphql or /odata, caller=mcp]
  J --> K[Return rows or affected count; a write over 1,000 rows is rejected or rolled back: write-limit-exceeded]
```

| Rule | Why |
|---|---|
| Check inside each handler through one `ExecutionGuard.Require(connectionId)` helper, which reads both values | Annotations are untrusted hints (C19, C10) |
| Read `environment` and the system mode on every execute call through the [data-plane read cache](00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l); `PUT /system/mode` and `PATCH …/environment` invalidate it synchronously before they answer (single instance) | A stale value could leave production open after the operator switches back to sandbox mode; synchronous invalidation in the one process prevents that, and a store outage does not stop execution on cached connections |
| `validate` compiles but never opens a target connection | Agents may write queries for production safely |
| `sample_rows` and execute results omit `hidden` columns | [06](06-analyze-and-annotations.md#hidden-rules) |
| Mutate tools use the fixed write limit: an insert with more than 1,000 rows and an update, delete or upsert that affects more than 1,000 rows return `isError` with `structuredContent.code = write-limit-exceeded`, `limit` and `affected`; the database is unchanged | Same pipeline and same rule as `/graphql` and `/odata` (Decision P5; [01 write limit](01-connections.md#write-limit-and-policy-limits-decision-p5)) |

Denied example:

```json
{ "isError": true, "content": [ { "type": "text", "text": "Connection 'ERP prod' is a production connection and the system mode is sandbox. Use rdbms_validate_query to check the query; an operator can switch the system mode to production in the console." } ],
  "structuredContent": { "code": "execution-not-allowed", "connectionId": "01JF…", "environment": "production", "systemMode": "sandbox" } }
```

## Resources and prompts

| Resource URI | Content |
|---|---|
| `schema://{connectionId}/graphql` | SDL with merged descriptions |
| `schema://{connectionId}/odata` | CSDL XML |
| `schema://{connectionId}/tables/{table}` | Table JSON as in `get_table` |
| `guide://query/graphql`, `guide://query/odata` | Grammar, headers, cursor rules, examples ([03](03-graphql.md), [04](04-odata.md), [05](05-cursor-pagination.md)) |

The server lists resources from the store. Stateless mode means no `listChanged` push; clients re-list (C19).

| Prompt | Arguments | Behavior |
|---|---|---|
| `write_query` | `connectionId`, `format` (graphql/odata), `goal` | Instructs: read schema → draft → `rdbms_validate_query` → if sandbox, `rdbms_execute_*` with page size ≤ 20 when `executable` is true → explain the result |
| `document_table` | `connectionId`, `table` | Instructs: inspect table and samples (only when `executable`) → propose notes → `rdbms_annotate_*` |

## Install page

The console page reuses the dashboard-v2 recipe pattern. Per-client tabs come from `/config/workspaces/dashboard-v2/src/entities/mcp4retail/lib/recipes.ts` (claude, chatgpt, gemini, grok, claude-code, codex, other), and the page pattern from `/config/workspaces/dashboard-v2/src/pages/monitoring/profiles/mcp/McpSetupPage.vue` ([codebase-r1-1.md](../../research-data-gateway/digests/codebase-r1-1.md)). Differences:

| Aspect | mcp4retail | RDBMS gateway |
|---|---|---|
| Auth | OAuth public client | API key header (until SSO) |
| Server name | `[A-Za-z0-9_-]{1,64}` + hash suffix | Same rule, default `beehexa-rdbms` |
| URL | per environment | `{RDBMS_PUBLIC_URL}/mcp` from `GET /api/v1/system/mcp-info` (`RDBMS_PUBLIC_URL` is the [bootstrap setting](00-system-store-and-bootstrap.md#bootstrap-configuration); without it, the request's own scheme and host) |

Example `claude-code` recipe:

```bash
claude mcp add --transport http beehexa-rdbms https://rdbms.example.internal/mcp \
  --header "X-Mcp-Api-Key: rk_01JF..._..."
```

Clients that cannot send custom headers (ChatGPT connectors) are flagged as "needs SSO, coming later" (Assumption; needs to be checked per client).

### MCP info and recipes (R7 story 4)

Moved from [R7 story 4](../../initiative-data-gateway-roadmap/tickets/epic-gw-mcp-agent-access/tickets/story-mcp-install-page.md) on 2026-12-14 and aligned with the URL rule above (no null URL); the story keeps the acceptance criteria. Screens and states are in [08 MCP install](08-bff-and-client.md#mcp-install).

`GET /api/v1/system/mcp-info` returns `McpInfoDto`:

| Field | Value |
|---|---|
| `mcpUrl` | `{RDBMS_PUBLIC_URL}/mcp` when the variable holds an absolute `http(s)` URL without a trailing slash; otherwise `{request scheme and host}/mcp` |
| `mcpUrlSource` | `env` or `request`; an invalid `RDBMS_PUBLIC_URL` logs a startup warning and gives `request` |
| `serverName` | `beehexa-rdbms` |
| `authHeader` | `X-Mcp-Api-Key` |
| `keyFormat` | `rk_<id>_<secret>` |
| `systemMode` | `sandbox` or `production` |

```csharp
// Beehexa.Rdbms.Gateway/Features/AgentAccess/GetMcpInfo/
public sealed record McpInfoDto(string McpUrl, string McpUrlSource, string ServerName, string AuthHeader, string KeyFormat, string SystemMode);
```

```ts
// console/src/entities/mcp-key/lib/recipes.ts
export interface McpRecipeInput { serverName: string; url: string; key: string | null }   // null → '<your-key>'
export interface McpRecipe { id: 'claude-code' | 'codex' | 'other' | 'claude' | 'chatgpt' | 'gemini' | 'grok'; name: string;
  docsUrl?: string; verifiedOn: string; needsSso: boolean; snippets: { id: string; labelKey: string; code: string }[] }
export function buildRecipes(input: McpRecipeInput): McpRecipe[]
// console/src/features/issue-mcp-key/ (sheet, mutation), console/src/pages/mcp/McpPage.vue
```

Tabs in this order: Claude Code, Codex, Other, Claude, ChatGPT, Gemini, Grok. The server name defaults to `serverName` and accepts `[A-Za-z0-9_-]{1,64}`.

| Client | Snippet (`<url>` = MCP URL, `<key>` = issued key or `<your-key>`) |
|---|---|
| Claude Code | `claude mcp add --transport http beehexa-rdbms <url> --header "X-Mcp-Api-Key: <key>"` |
| Codex | `~/.codex/config.toml`: `[mcp_servers.beehexa-rdbms]` / `url = "<url>"` / `http_headers = { "X-Mcp-Api-Key" = "<key>" }`; alternative without the key in the file: `env_http_headers = { "X-Mcp-Api-Key" = "BEEHEXA_RDBMS_MCP_KEY" }` |
| Other | `{ "mcpServers": { "beehexa-rdbms": { "type": "http", "url": "<url>", "headers": { "X-Mcp-Api-Key": "<key>" } } } }` (labelled "Generic JSON (check your client's documentation)") |
| Claude, ChatGPT, Gemini, Grok | none — "Needs SSO — coming later: this client connects remote servers with OAuth only and cannot send the X-Mcp-Api-Key header." |

Client sources (read 2026-12-14): [Claude Code MCP docs](https://code.claude.com/docs/en/mcp) (`claude mcp add --transport http <name> <url> --header "<Name>: <value>"`); [Codex MCP docs](https://learn.chatgpt.com/docs/extend/mcp) (`[mcp_servers.<name>]` with `url`, `http_headers` or `env_http_headers`; `codex mcp add` has no header option); dashboard-v2 `recipes.ts` configures Claude, ChatGPT, Gemini and Grok as OAuth web connectors only.

```mermaid
sequenceDiagram
  participant O as Operator
  participant P as Console /mcp
  participant B as BFF /proxy/rdbms
  participant G as Gateway
  O->>P: open page
  P->>B: GET v1/system/mcp-info, GET v1/system/mcp-keys
  B->>G: /api/v1/system/mcp-info, /mcp-keys
  O->>P: New key (name, connections)
  P->>B: POST v1/system/mcp-keys
  G-->>P: 201 McpKeyIssuedDto (key once)
  P-->>O: key + recipes filled (memory only)
  O->>P: reload
  P-->>O: recipes with <your-key>
```

## Notes

- Decision: 2026-12-14 (P1 consolidation). Dry-run parameters are `{name, type, nativeType}`, the same shape as `/graphql` and `/odata` dry runs ([03 dry run](03-graphql.md#dry-run-decision-2026-12-12)): `type` is the `ScalarType`, `nativeType` the column's `NativeColumnType.Display`; values are never returned. `rdbms_validate_query` gains `method` and `body` for OData writes, so an agent can validate `POST`, `PATCH`, `PUT` and `DELETE` as well as `GET`. The public MCP base URL comes from `RDBMS_PUBLIC_URL`. Revoking an unknown key returns `mcp-key-not-found` (404).
- Decision: 2026-12-14 (Decision P4, user). The MCP purpose in this phase is schema reading, request building and execution to test results. PII masking of results, the `sensitivity` annotation and the PII ordering restriction are removed; `hidden` columns stay omitted. The mutate tools follow the write limit and return `write-limit-exceeded` like the HTTP endpoints (the P4 per-connection caps are superseded by Decision P5).
- Decision: 2026-12-14 (Decision P5, user). The mutate tools use the fixed 1,000-row write limit (`Limits.MaxWriteRows`); per-connection caps are deferred.
- Decision: 2026-12-14 (product owner, R7 ticket fix). The contracts that existed only in the R7 stories moved here without a decision change: [key contract](#key-contract-and-verification-r7-story-1), [tool schemas](#tool-input-and-output-schemas-r7-stories-2-and-3) and [MCP info and recipes](#mcp-info-and-recipes-r7-story-4). Where a story differed from this design or 00, the design text was kept: re-revoking a key returns 404 `mcp-key-not-found`; an unset `RDBMS_PUBLIC_URL` falls back to the request host (no null `mcpUrl`); the MCP key cache entry is keyed by the secret hash; an uncached key during a store outage gives 503 `store-unavailable`.
- Decision: 2026-12-14 (Decision Y1, user). The gateway is an automation library: no MCP tool asks for a confirmation before a write. The execution rule (system mode × environment, OKR-3) stays the only gate and is a policy; a client-side approval prompt is outside the gateway.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). The whole document is marked roadmap (MCP agent access) by the banner under the title; its content is unchanged. OKR-3 and INV-16 move to the roadmap with it (Decision Z5).
